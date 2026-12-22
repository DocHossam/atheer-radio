import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/media_models.dart';

/// Manages radio alarm scheduling (local notifications + in-app playback trigger).
///
/// Pure date/time, formatting, and payload helpers are static so they can be
/// unit-tested without initializing platform plugins.
class AlarmService {
  static const String channelId = 'com.atheer.radio.channel.alarm';
  static const String channelName = 'Radio Alarms';
  static const String channelDescription =
      'Scheduled alarms to start playing your selected radio station';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _tzInitialized = false;

  Timer? _nextAlarmTimer;
  List<RadioAlarm> _trackedAlarms = const [];
  String? _pendingLaunchPayload;

  /// Fired when an alarm reaches its scheduled time while the app is running
  /// ([fromTap] is `false`) or when the user taps an alarm notification
  /// ([fromTap] is `true`).
  void Function(String alarmId, String stationId, {required bool fromTap})? onAlarmTriggered;

  AlarmService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  bool get isInitialized => _initialized;

  // ---------------------------------------------------------------------------
  // Pure helpers (unit-testable)
  // ---------------------------------------------------------------------------

  /// Returns the next local [DateTime] strictly after [now] matching [hour]:[minute].
  static DateTime computeNextOccurrence({
    required int hour,
    required int minute,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    var candidate = DateTime(current.year, current.month, current.day, hour, minute);
    if (!candidate.isAfter(current)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  /// Returns the duration remaining from [now] until the next [hour]:[minute].
  static Duration timeUntilNext({
    required int hour,
    required int minute,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final next = computeNextOccurrence(hour: hour, minute: minute, now: current);
    return next.difference(current);
  }

  /// Deterministic positive 31-bit notification ID derived from [alarmId].
  static int notificationIdForAlarm(String alarmId) {
    var hash = 0x811c9dc5;
    for (final unit in alarmId.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  /// Encodes alarm metadata into a notification payload string.
  static String encodePayload(String alarmId, String stationId) =>
      jsonEncode({'type': 'radio_alarm', 'alarmId': alarmId, 'stationId': stationId});

  /// Decodes a notification payload string produced by [encodePayload].
  static Map<String, String>? decodePayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['type'] != 'radio_alarm') return null;
      final alarmId = decoded['alarmId']?.toString() ?? '';
      final stationId = decoded['stationId']?.toString() ?? '';
      if (alarmId.isEmpty && stationId.isEmpty) return null;
      return {'alarmId': alarmId, 'stationId': stationId};
    } catch (_) {
      return null;
    }
  }

  /// Formats [hour]:[minute] in 12-hour clock with localized AM/PM marker.
  static String formatTime12h(int hour, int minute, {required bool isArabic}) {
    final isPm = hour >= 12;
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mStr = minute.toString().padLeft(2, '0');
    final period = isArabic ? (isPm ? 'م' : 'ص') : (isPm ? 'PM' : 'AM');
    return '$h12:$mStr $period';
  }

  /// Formats a countdown [Duration] for compact display.
  static String formatRemaining(Duration d, {required bool isArabic}) {
    if (d.inSeconds <= 0) return isArabic ? 'أقل من دقيقة' : '< 1m';
    final totalMinutes = (d.inSeconds / 60).ceil();
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (hours > 0 && mins > 0) {
      return isArabic ? '$hours س $mins د' : '${hours}h ${mins}m';
    }
    if (hours > 0) {
      return isArabic ? '$hours س' : '${hours}h';
    }
    return isArabic ? '$mins د' : '${mins}m';
  }

  // ---------------------------------------------------------------------------
  // Platform plugin lifecycle
  // ---------------------------------------------------------------------------

  Future<void> init() async {
    if (_initialized) return;
    _ensureTimeZones();

    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);

      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: _handleNotificationResponse,
      );

      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
        _pendingLaunchPayload = launchDetails.notificationResponse?.payload;
      }

      _initialized = true;
    } catch (e) {
      debugPrint('AlarmService init fallback: $e');
      _initialized = false;
    }
  }

  void _ensureTimeZones() {
    if (_tzInitialized) return;
    tz_data.initializeTimeZones();
    _tzInitialized = true;
  }

  /// Consumes any notification payload that launched the app from cold start.
  void consumePendingLaunchPayload() {
    final payload = _pendingLaunchPayload;
    _pendingLaunchPayload = null;
    final data = decodePayload(payload);
    if (data != null) {
      onAlarmTriggered?.call(data['alarmId'] ?? '', data['stationId'] ?? '', fromTap: true);
    }
  }

  void _handleNotificationResponse(NotificationResponse response) {
    final data = decodePayload(response.payload);
    if (data != null) {
      onAlarmTriggered?.call(data['alarmId'] ?? '', data['stationId'] ?? '', fromTap: true);
    }
  }

  Future<void> requestPermissions() async {
    if (!_initialized) return;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      final canExact = await android?.canScheduleExactNotifications();
      if (canExact == false) {
        await android?.requestExactAlarmsPermission();
      }
    } catch (e) {
      debugPrint('AlarmService permission request skipped: $e');
    }
  }

  NotificationDetails _alarmNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: true,
        playSound: true,
        enableVibration: true,
        visibility: NotificationVisibility.public,
      ),
    );
  }

  Future<void> scheduleAlarmNotification(
    RadioAlarm alarm, {
    required String title,
    required String body,
  }) async {
    if (!_initialized) return;
    _ensureTimeZones();

    final notifId = notificationIdForAlarm(alarm.id);
    final nextLocal = computeNextOccurrence(hour: alarm.hour, minute: alarm.minute);
    final scheduledDate = tz.TZDateTime.from(nextLocal.toUtc(), tz.UTC);
    final details = _alarmNotificationDetails();
    final payload = encodePayload(alarm.id, alarm.stationId);

    AndroidScheduleMode mode = AndroidScheduleMode.exactAllowWhileIdle;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final canExact = await android?.canScheduleExactNotifications();
      if (canExact == false) {
        mode = AndroidScheduleMode.inexactAllowWhileIdle;
      }
    } catch (_) {
      mode = AndroidScheduleMode.inexactAllowWhileIdle;
    }

    try {
      await _plugin.zonedSchedule(
        id: notifId,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: mode,
        matchDateTimeComponents: alarm.repeatDaily ? DateTimeComponents.time : null,
        payload: payload,
      );
    } catch (_) {
      // Fallback to inexact scheduling if exact alarm is rejected by the OS.
      try {
        await _plugin.zonedSchedule(
          id: notifId,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: alarm.repeatDaily ? DateTimeComponents.time : null,
          payload: payload,
        );
      } catch (inner) {
        debugPrint('AlarmService schedule error: $inner');
      }
    }
  }

  Future<void> showAlarmNowNotification(
    RadioAlarm alarm, {
    required String title,
    required String body,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        id: notificationIdForAlarm(alarm.id),
        title: title,
        body: body,
        notificationDetails: _alarmNotificationDetails(),
        payload: encodePayload(alarm.id, alarm.stationId),
      );
    } catch (e) {
      debugPrint('AlarmService show error: $e');
    }
  }

  Future<void> cancelAlarmNotification(String alarmId) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: notificationIdForAlarm(alarmId));
    } catch (e) {
      debugPrint('AlarmService cancel error: $e');
    }
  }

  /// Syncs the in-app foreground timer to fire for the earliest enabled alarm.
  void syncInAppTimers(List<RadioAlarm> alarms) {
    _nextAlarmTimer?.cancel();
    _nextAlarmTimer = null;
    _trackedAlarms = List.unmodifiable(alarms);

    final enabled = _trackedAlarms.where((a) => a.enabled).toList();
    if (enabled.isEmpty) return;

    final now = DateTime.now();
    RadioAlarm? nextAlarm;
    DateTime? nextFire;
    for (final alarm in enabled) {
      final candidate = computeNextOccurrence(
        hour: alarm.hour,
        minute: alarm.minute,
        now: now,
      );
      if (nextFire == null || candidate.isBefore(nextFire)) {
        nextFire = candidate;
        nextAlarm = alarm;
      }
    }

    if (nextAlarm == null || nextFire == null) return;
    final delay = nextFire.difference(now);
    final firingAlarm = nextAlarm;

    _nextAlarmTimer = Timer(delay, () {
      onAlarmTriggered?.call(firingAlarm.id, firingAlarm.stationId, fromTap: false);
      // Re-arm for the next occurrence after a short cushion to avoid double-firing.
      _nextAlarmTimer = Timer(const Duration(seconds: 2), () {
        syncInAppTimers(_trackedAlarms);
      });
    });
  }

  void dispose() {
    _nextAlarmTimer?.cancel();
    _nextAlarmTimer = null;
  }
}

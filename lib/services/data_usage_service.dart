import 'dart:async';
import 'package:flutter/foundation.dart';

/// Origin of the active bitrate used for live data-usage metering.
enum BitrateSource {
  /// Reported live by the stream server via just_audio `IcyHeaders.bitrate`.
  icyHeader,

  /// Read from station metadata (`RadioStation.bitrate`).
  stationInfo,

  /// Fallback assumed bitrate for remote podcast streams when unknown.
  podcastDefault,

  /// Fallback assumed bitrate for live radio streams when unknown.
  fallbackDefault,

  /// Playing a local file (downloaded episode or saved recording) — 0 network bytes.
  localFile,
}

/// Callback used to persist daily and all-time usage counters to StorageService.
typedef DataUsagePersistCallback = Future<void> Function(
  String dailyDate,
  double dailyBytes,
  double totalBytes,
);

/// Tracks live streaming data usage for radio and podcast playback.
///
/// Metering prefers live stream bitrate from `just_audio`'s `icyMetadataStream`
/// (`IcyHeaders.bitrate`) whenever available, falling back to station metadata
/// bitrate or conservative defaults (`128 kbps` radio, `96 kbps` podcast).
///
/// Because `just_audio` does not expose raw socket/TCP byte counters in Dart,
/// consumed bytes are computed from `bitrate × active streaming time` (with
/// playback speed factored in for streamed podcasts). Local offline files and
/// saved recordings count as `0` network bytes.
class DataUsageService extends ChangeNotifier {
  static const int defaultRadioBitrateKbps = 128;
  static const int defaultPodcastBitrateKbps = 96;
  static const int minValidAudioBitrateKbps = 8;
  static const int maxValidAudioBitrateKbps = 512;
  static const double _bytesPerMb = 1024.0 * 1024.0;
  static const int _persistIntervalSeconds = 10;

  final DateTime Function() _clock;
  DataUsagePersistCallback? onPersist;

  // Active item state
  String? _activeItemId;
  bool _isPodcast = false;
  double _speed = 1.0;
  int _stationBitrateKbps = 0;
  int _icyBitrateKbps = 0;
  BitrateSource _bitrateSource = BitrateSource.fallbackDefault;

  // Playback / timer state
  bool _isPlaying = false;
  bool _isBuffering = false;
  bool _hasError = false;
  DateTime? _lastTickAt;
  Timer? _tickTimer;
  int _secondsSincePersist = 0;
  Duration _bufferedPosition = Duration.zero;
  Duration _playbackPosition = Duration.zero;

  // Counters
  double _currentItemBytes = 0.0;
  Duration _currentItemElapsed = Duration.zero;
  double _sessionBytes = 0.0;
  Duration _sessionElapsed = Duration.zero;

  // Persisted daily & all-time counters
  String _dailyDate = '';
  double _dailyBytes = 0.0;
  double _totalBytes = 0.0;

  DataUsageService({
    DateTime Function()? clock,
    this.onPersist,
  }) : _clock = clock ?? DateTime.now {
    _dailyDate = dateKeyFor(_clock());
  }

  // ---------------------------------------------------------------------------
  // Pure helpers (unit-testable)
  // ---------------------------------------------------------------------------

  /// Normalizes a raw bitrate value (bps or kbps) into plausible audio kbps.
  /// Returns `0` when missing or outside `[8, 512]` kbps (e.g. corrupt values).
  static int normalizeBitrateToKbps(int? raw) {
    if (raw == null || raw <= 0) return 0;
    // ExoPlayer IcyHeaders.bitrate reports bits per second (e.g. 128000),
    // while RadioStation metadata and some servers report kbps (e.g. 128).
    final int kbps = raw >= 1000 ? (raw / 1000.0).round() : raw;
    if (kbps < minValidAudioBitrateKbps || kbps > maxValidAudioBitrateKbps) {
      return 0;
    }
    return kbps;
  }

  /// Normalizes station metadata bitrate without treating HLS video bitrates
  /// (e.g. 6324 kbps in Radio Browser seed entries) as audio bps.
  static int normalizeStationBitrateKbps(int? raw) {
    if (raw == null || raw <= 0) return 0;
    if (raw < minValidAudioBitrateKbps || raw > maxValidAudioBitrateKbps) {
      return 0;
    }
    return raw;
  }

  static double bytesPerSecondForBitrate(int kbps, {double speed = 1.0}) {
    if (kbps <= 0) return 0.0;
    return (kbps * 1000.0 / 8.0) * speed.clamp(0.5, 3.0);
  }

  static double estimatedMbPerHourForBitrate(int kbps, {double speed = 1.0}) {
    final bps = bytesPerSecondForBitrate(kbps, speed: speed);
    return (bps * 3600.0) / _bytesPerMb;
  }

  static String dateKeyFor(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Formats bytes in MB with adaptive precision so live updates are visible
  /// every second even at low bitrates.
  static String formatMb(double bytes) {
    if (bytes <= 0) return '0.00 MB';
    final mb = bytes / _bytesPerMb;
    if (mb < 10.0) return '${mb.toStringAsFixed(2)} MB';
    if (mb < 100.0) return '${mb.toStringAsFixed(1)} MB';
    return '${mb.toStringAsFixed(0)} MB';
  }

  /// Compact MB format for mini player pills and media notifications.
  static String formatMbCompact(double bytes) {
    if (bytes <= 0) return '0.0 MB';
    final mb = bytes / _bytesPerMb;
    if (mb < 1.0) return '${mb.toStringAsFixed(2)} MB';
    if (mb < 100.0) return '${mb.toStringAsFixed(1)} MB';
    return '${mb.toStringAsFixed(0)} MB';
  }

  /// Formats MB/h rate cleanly.
  static String formatMbPerHour(double mbPerHour) {
    if (mbPerHour <= 0) return '0 MB/h';
    if (mbPerHour < 10.0) return '${mbPerHour.toStringAsFixed(1)} MB/h';
    return '${mbPerHour.toStringAsFixed(0)} MB/h';
  }

  /// Formats bytes into MB or GB for long-term Library totals.
  static String formatTotalUsage(double bytes) {
    if (bytes <= 0) return '0.0 MB';
    final mb = bytes / _bytesPerMb;
    if (mb >= 1024.0) {
      return '${(mb / 1024.0).toStringAsFixed(2)} GB';
    }
    if (mb < 10.0) return '${mb.toStringAsFixed(2)} MB';
    return '${mb.toStringAsFixed(1)} MB';
  }

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  String? get activeItemId => _activeItemId;
  bool get isCounting =>
      _activeItemId != null &&
      _isPlaying &&
      !_isBuffering &&
      !_hasError &&
      !isLocalPlayback;

  bool get isLocalPlayback => _bitrateSource == BitrateSource.localFile;
  bool get isBitrateFromStream => _bitrateSource == BitrateSource.icyHeader;
  bool get isEstimated => !isLocalPlayback;
  BitrateSource get bitrateSource => _bitrateSource;

  int get currentBitrateKbps {
    if (isLocalPlayback) return 0;
    if (_icyBitrateKbps > 0) return _icyBitrateKbps;
    if (_stationBitrateKbps > 0) return _stationBitrateKbps;
    return _isPodcast ? defaultPodcastBitrateKbps : defaultRadioBitrateKbps;
  }

  double get effectiveBytesPerSecond {
    if (isLocalPlayback) return 0.0;
    return bytesPerSecondForBitrate(
      currentBitrateKbps,
      speed: _isPodcast ? _speed : 1.0,
    );
  }

  double get estimatedMbPerHour {
    if (isLocalPlayback) return 0.0;
    return estimatedMbPerHourForBitrate(
      currentBitrateKbps,
      speed: _isPodcast ? _speed : 1.0,
    );
  }

  double get currentItemBytes => _currentItemBytes;
  Duration get currentItemElapsed => _currentItemElapsed;
  double get sessionBytes => _sessionBytes;
  Duration get sessionElapsed => _sessionElapsed;
  String get dailyDate => _dailyDate;
  double get dailyBytes => _dailyBytes;
  double get totalBytes => _totalBytes;
  Duration get bufferedPosition => _bufferedPosition;
  Duration get bufferedAhead {
    final diff = _bufferedPosition - _playbackPosition;
    return diff > Duration.zero ? diff : Duration.zero;
  }

  /// Builds a concise lock-screen/notification subtitle showing live MB + kbps.
  String formatNotificationSubtitle({required String baseSubtitle}) {
    if (_activeItemId == null || isLocalPlayback || currentBitrateKbps <= 0) {
      return baseSubtitle;
    }
    final prefix = isEstimated ? '≈ ' : '';
    final usagePart = '$prefix${formatMbCompact(_sessionBytes)} • $currentBitrateKbps kbps';
    if (baseSubtitle.trim().isEmpty) return usagePart;
    return '$baseSubtitle • $usagePart';
  }

  // ---------------------------------------------------------------------------
  // Lifecycle & persistence
  // ---------------------------------------------------------------------------

  void loadPersisted({
    required String dailyDate,
    required double dailyBytes,
    required double totalBytes,
  }) {
    final todayKey = dateKeyFor(_clock());
    _dailyDate = todayKey;
    _dailyBytes = dailyDate == todayKey && dailyBytes > 0 ? dailyBytes : 0.0;
    _totalBytes = totalBytes > 0 ? totalBytes : 0.0;
    notifyListeners();
  }

  void _ensureCurrentDay(DateTime now) {
    final todayKey = dateKeyFor(now);
    if (_dailyDate != todayKey) {
      _dailyDate = todayKey;
      _dailyBytes = 0.0;
    }
  }

  void _persistNow() {
    _secondsSincePersist = 0;
    final cb = onPersist;
    if (cb != null) {
      unawaited(cb(_dailyDate, _dailyBytes, _totalBytes));
    }
  }

  /// Starts tracking a radio station or podcast episode.
  ///
  /// Switching to a different [itemId] resets the per-item counter while
  /// continuing to accumulate [sessionBytes], [dailyBytes], and [totalBytes].
  /// Retrying the same [itemId] preserves its counter.
  void startItem({
    required String itemId,
    required bool isPodcast,
    int stationBitrateKbps = 0,
    bool isLocalFile = false,
    double speed = 1.0,
  }) {
    final wasSameItem = _activeItemId == itemId;
    final hadActive = _activeItemId != null;

    flush();
    if (hadActive && !wasSameItem) {
      _persistNow();
    }

    _activeItemId = itemId;
    _isPodcast = isPodcast;
    _speed = speed;
    _stationBitrateKbps = isLocalFile ? 0 : normalizeStationBitrateKbps(stationBitrateKbps);
    if (!wasSameItem) {
      _icyBitrateKbps = 0;
      _currentItemBytes = 0.0;
      _currentItemElapsed = Duration.zero;
      _bufferedPosition = Duration.zero;
      _playbackPosition = Duration.zero;
    }
    _hasError = false;
    _recomputeBitrateSource(isLocalFile: isLocalFile);
    _syncTimer();
    notifyListeners();
  }

  void _recomputeBitrateSource({bool? isLocalFile}) {
    final local = isLocalFile ?? (_bitrateSource == BitrateSource.localFile);
    if (local) {
      _bitrateSource = BitrateSource.localFile;
    } else if (_icyBitrateKbps > 0) {
      _bitrateSource = BitrateSource.icyHeader;
    } else if (_stationBitrateKbps > 0) {
      _bitrateSource = BitrateSource.stationInfo;
    } else if (_isPodcast) {
      _bitrateSource = BitrateSource.podcastDefault;
    } else {
      _bitrateSource = BitrateSource.fallbackDefault;
    }
  }

  /// Updates live bitrate from `just_audio` `icyMetadataStream`.
  void updateIcyBitrate(int? rawBitrate) {
    if (isLocalPlayback || _activeItemId == null) return;
    final normalized = normalizeBitrateToKbps(rawBitrate);
    if (normalized <= 0 || normalized == _icyBitrateKbps) return;
    flush();
    _icyBitrateKbps = normalized;
    _recomputeBitrateSource(isLocalFile: false);
    notifyListeners();
  }

  void updateSpeed(double newSpeed) {
    if ((newSpeed - _speed).abs() < 0.001) return;
    flush();
    _speed = newSpeed;
    notifyListeners();
  }

  void updatePositions({
    Duration? position,
    Duration? bufferedPosition,
  }) {
    if (position != null) _playbackPosition = position;
    if (bufferedPosition != null) _bufferedPosition = bufferedPosition;
    // Also flush on player events so background playback keeps metering
    // accurately even if Dart periodic timers are throttled by the OS.
    if (isCounting) {
      flush();
    }
  }

  void updatePlaybackState({
    required bool playing,
    required bool buffering,
    bool hasError = false,
  }) {
    final wasCounting = isCounting;
    if (wasCounting) {
      flush();
    }

    _isPlaying = playing;
    _isBuffering = buffering;
    _hasError = hasError;

    final nowCounting = isCounting;
    if (nowCounting && !wasCounting) {
      _lastTickAt = _clock();
    } else if (!nowCounting && wasCounting) {
      _lastTickAt = null;
      _persistNow();
    }

    _syncTimer();
    notifyListeners();
  }

  void stopTracking() {
    if (isCounting) {
      flush();
    }
    _isPlaying = false;
    _isBuffering = false;
    _hasError = false;
    _lastTickAt = null;
    _activeItemId = null;
    _icyBitrateKbps = 0;
    _stationBitrateKbps = 0;
    _currentItemBytes = 0.0;
    _currentItemElapsed = Duration.zero;
    _bufferedPosition = Duration.zero;
    _playbackPosition = Duration.zero;
    _syncTimer();
    _persistNow();
    notifyListeners();
  }

  /// Accumulates elapsed streaming time since the previous tick.
  void flush({bool notify = false}) {
    if (!isCounting) {
      _lastTickAt = null;
      return;
    }

    final now = _clock();
    final prev = _lastTickAt;
    _lastTickAt = now;
    if (prev == null) return;

    final deltaMs = now.difference(prev).inMilliseconds;
    if (deltaMs <= 0) return;

    _ensureCurrentDay(now);
    final deltaSec = deltaMs / 1000.0;
    final addedBytes = deltaSec * effectiveBytesPerSecond;
    final addedDuration = Duration(milliseconds: deltaMs);

    _currentItemBytes += addedBytes;
    _currentItemElapsed += addedDuration;
    _sessionBytes += addedBytes;
    _sessionElapsed += addedDuration;
    _dailyBytes += addedBytes;
    _totalBytes += addedBytes;

    if (notify) {
      notifyListeners();
    }
  }

  void _syncTimer() {
    if (isCounting) {
      if (_tickTimer != null) return;
      _lastTickAt ??= _clock();
      _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        flush(notify: true);
        _secondsSincePersist++;
        if (_secondsSincePersist >= _persistIntervalSeconds) {
          _persistNow();
        }
      });
    } else {
      _tickTimer?.cancel();
      _tickTimer = null;
    }
  }

  /// Resets the per-station/episode counter while keeping session/daily/total.
  void resetCurrentItemUsage() {
    flush();
    _currentItemBytes = 0.0;
    _currentItemElapsed = Duration.zero;
    notifyListeners();
  }

  /// Resets the current app session counters while keeping persisted daily/total.
  void resetSessionUsage() {
    flush();
    _sessionBytes = 0.0;
    _sessionElapsed = Duration.zero;
    _currentItemBytes = 0.0;
    _currentItemElapsed = Duration.zero;
    notifyListeners();
  }

  /// Resets daily, total, session, and per-item counters and persists immediately.
  void resetAllUsage() {
    _ensureCurrentDay(_clock());
    _dailyBytes = 0.0;
    _totalBytes = 0.0;
    _sessionBytes = 0.0;
    _sessionElapsed = Duration.zero;
    _currentItemBytes = 0.0;
    _currentItemElapsed = Duration.zero;
    if (isCounting) {
      _lastTickAt = _clock();
    }
    _persistNow();
    notifyListeners();
  }

  @override
  void dispose() {
    if (isCounting) {
      flush();
    }
    _persistNow();
    _tickTimer?.cancel();
    _tickTimer = null;
    super.dispose();
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:atheer_radio/core/l10n.dart';
import 'package:atheer_radio/models/media_models.dart';
import 'package:atheer_radio/services/alarm_service.dart';
import 'package:atheer_radio/services/api_service.dart';
import 'package:atheer_radio/services/backup_share_service.dart';
import 'package:atheer_radio/services/data_usage_service.dart';
import 'package:atheer_radio/services/download_service.dart';
import 'package:atheer_radio/services/recording_service.dart';

void main() {
  test('M3U parser extracts TV channels correctly', () {
    const sample = '''
#EXTM3U
#EXTINF:-1 tvg-logo="https://example.com/logo.png" group-title="News",Test News TV
https://example.com/live/news.m3u8
#EXTINF:-1 group-title="Quran",Quran Channel
https://example.com/live/quran.m3u8
''';
    final api = ApiService();
    final channels = api.parseM3uContent(sample);
    expect(channels.length, 2);
    expect(channels[0].name, 'Test News TV');
    expect(channels[0].category, 'news');
    expect(channels[0].logoUrl, 'https://example.com/logo.png');
    expect(channels[1].category, 'quran');
  });

  test('Localization switches between Arabic and English', () {
    const ar = AppStrings(true);
    const en = AppStrings(false);
    expect(ar.appName, 'أثير');
    expect(en.appName, 'Atheer');
    expect(ar.downloads, 'التنزيلات (أوفلاين)');
    expect(en.downloads, 'Offline Downloads');
  });

  test('DownloadedEpisode JSON round-trip and file size formatting', () {
    const item = DownloadedEpisode(
      episodeId: 'ep_1',
      podcastId: 'pod_1',
      podcastTitle: 'Test Podcast',
      podcastArtwork: 'https://example.com/art.png',
      title: 'Episode 1',
      audioUrl: 'https://example.com/ep1.mp3',
      localPath: '/data/ep_1.mp3',
      fileSizeBytes: 5 * 1024 * 1024,
      durationSeconds: 1800,
      downloadedAtMs: 123456,
    );
    final restored = DownloadedEpisode.fromJson(item.toJson());
    expect(restored.episodeId, 'ep_1');
    expect(restored.localPath, '/data/ep_1.mp3');
    expect(restored.toEpisode().duration.inMinutes, 30);
    expect(DownloadService.formatBytes(item.fileSizeBytes), '5.0 MB');
  });

  test('RadioAlarm JSON round-trip and station conversion', () {
    const alarm = RadioAlarm(
      id: 'alarm_1',
      stationId: 'st_quran',
      stationName: 'Quran Radio',
      streamUrl: 'https://example.com/quran.mp3',
      logoUrl: 'https://example.com/logo.png',
      country: 'Egypt',
      hour: 6,
      minute: 30,
      enabled: true,
      repeatDaily: true,
    );
    final restored = RadioAlarm.fromJson(alarm.toJson());
    expect(restored.id, 'alarm_1');
    expect(restored.stationId, 'st_quran');
    expect(restored.formattedTime24, '06:30');
    expect(restored.enabled, isTrue);
    expect(restored.repeatDaily, isTrue);
    expect(restored.toStation().streamUrl, 'https://example.com/quran.mp3');
  });

  test('AlarmService computes next occurrence accurately', () {
    final morning = DateTime(2026, 12, 22, 6, 0);
    final sameDay = AlarmService.computeNextOccurrence(hour: 7, minute: 30, now: morning);
    expect(sameDay, DateTime(2026, 12, 22, 7, 30));

    final passed = DateTime(2026, 12, 22, 8, 0);
    final nextDay = AlarmService.computeNextOccurrence(hour: 7, minute: 30, now: passed);
    expect(nextDay, DateTime(2026, 12, 23, 7, 30));

    final exact = DateTime(2026, 12, 22, 7, 30);
    final nextAfterExact = AlarmService.computeNextOccurrence(hour: 7, minute: 30, now: exact);
    expect(nextAfterExact, DateTime(2026, 12, 23, 7, 30));
  });

  test('AlarmService payload, notification ID, and time formatting', () {
    final encoded = AlarmService.encodePayload('alarm_42', 'st_99');
    final decoded = AlarmService.decodePayload(encoded);
    expect(decoded, {'alarmId': 'alarm_42', 'stationId': 'st_99'});
    expect(AlarmService.decodePayload('invalid'), isNull);
    expect(AlarmService.decodePayload('{"type":"other"}'), isNull);

    final idA = AlarmService.notificationIdForAlarm('alarm_42');
    final idB = AlarmService.notificationIdForAlarm('alarm_42');
    expect(idA, idB);
    expect(idA, greaterThan(0));

    expect(AlarmService.formatTime12h(0, 5, isArabic: false), '12:05 AM');
    expect(AlarmService.formatTime12h(13, 30, isArabic: false), '1:30 PM');
    expect(AlarmService.formatTime12h(6, 15, isArabic: true), '6:15 ص');
    expect(AlarmService.formatTime12h(19, 0, isArabic: true), '7:00 م');

    expect(AlarmService.formatRemaining(const Duration(minutes: 45), isArabic: false), '45m');
    expect(AlarmService.formatRemaining(const Duration(hours: 2, minutes: 10), isArabic: false), '2h 10m');
    expect(AlarmService.formatRemaining(const Duration(hours: 1), isArabic: true), '1 س');
  });

  test('RadioRecording JSON round-trip and episode conversion', () {
    const rec = RadioRecording(
      id: '1001',
      stationId: 'st_1',
      stationName: 'Nogoum FM',
      stationLogo: 'https://example.com/n.png',
      filePath: '/docs/atheer_recordings/rec.mp3',
      fileSizeBytes: 2 * 1024 * 1024,
      durationSeconds: 125,
      recordedAtMs: 1700000000000,
    );
    final restored = RadioRecording.fromJson(rec.toJson());
    expect(restored.id, '1001');
    expect(restored.filePath, '/docs/atheer_recordings/rec.mp3');
    expect(restored.durationSeconds, 125);
    final ep = restored.toEpisode(subtitle: 'Local Recording');
    expect(ep.id, 'rec_1001');
    expect(ep.title, 'Nogoum FM');
    expect(ep.duration.inSeconds, 125);
  });

  test('RecordingService pure filename, extension, and duration helpers', () {
    expect(RecordingService.sanitizeFileName('Nogoum FM / 100.6!'), 'Nogoum_FM_100_6');
    expect(RecordingService.sanitizeFileName('   '), 'radio');
    expect(RecordingService.inferExtensionFromContentType('audio/aacp', 'http://x'), 'aac');
    expect(RecordingService.inferExtensionFromContentType('audio/mpeg', 'http://x'), 'mp3');
    expect(RecordingService.inferExtensionFromContentType(null, 'http://x/stream.ogg'), 'ogg');

    final name = RecordingService.buildRecordingFileName(
      'Quran Radio',
      DateTime(2026, 12, 22, 8, 5, 9),
      ext: 'aac',
    );
    expect(name, 'rec_Quran_Radio_20261222_080509.aac');
    expect(RecordingService.formatDuration(const Duration(seconds: 75)), '01:15');
    expect(RecordingService.formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)), '1:02:03');
  });

  test('BackupShareService builds timestamped JSON filename', () {
    final name = BackupShareService.buildBackupFileName(DateTime(2026, 12, 22, 9, 4, 7));
    expect(name, 'atheer_backup_20261222_090407.json');
  });

  test('New localization strings exist in Arabic and English', () {
    const ar = AppStrings(true);
    const en = AppStrings(false);
    expect(ar.alarmClock, isNot(en.alarmClock));
    expect(ar.record, isNot(en.record));
    expect(ar.recordings, isNot(en.recordings));
    expect(ar.exportBackup, isNot(en.exportBackup));
    expect(ar.copyBackupJson, isNot(en.copyBackupJson));
    expect(ar.splashLoading, isNot(en.splashLoading));
  });

  test('DataUsageService normalizes bitrates and calculates rates accurately', () {
    expect(DataUsageService.normalizeBitrateToKbps(null), 0);
    expect(DataUsageService.normalizeBitrateToKbps(-1), 0);
    expect(DataUsageService.normalizeBitrateToKbps(128), 128);
    expect(DataUsageService.normalizeBitrateToKbps(128000), 128);
    expect(DataUsageService.normalizeBitrateToKbps(64000), 64);
    expect(DataUsageService.normalizeBitrateToKbps(6324), 0);
    expect(DataUsageService.normalizeStationBitrateKbps(6324), 0);
    expect(DataUsageService.normalizeStationBitrateKbps(192), 192);
    expect(DataUsageService.bytesPerSecondForBitrate(128), 16000.0);
    expect(
      DataUsageService.estimatedMbPerHourForBitrate(128),
      closeTo(54.93, 0.05),
    );
    expect(DataUsageService.formatMb(0), '0.00 MB');
    expect(DataUsageService.formatMb(1024 * 1024 * 1.5), '1.50 MB');
    expect(DataUsageService.formatTotalUsage(1024 * 1024 * 1536), '1.50 GB');
    expect(DataUsageService.dateKeyFor(DateTime(2026, 12, 22)), '2026-12-22');
  });

  test('DataUsageService tracks playing, pause, switch, ICY, local, and rollover', () {
    var now = DateTime(2026, 12, 22, 10, 0, 0);
    final persisted = <Map<String, Object>>[];
    final service = DataUsageService(
      clock: () => now,
      onPersist: (date, daily, total) async {
        persisted.add({'date': date, 'daily': daily, 'total': total});
      },
    );

    service.startItem(itemId: 'st_1', isPodcast: false, stationBitrateKbps: 128);
    expect(service.bitrateSource, BitrateSource.stationInfo);
    expect(service.currentBitrateKbps, 128);

    // Not playing yet: advancing clock adds 0 bytes
    now = now.add(const Duration(seconds: 10));
    service.flush();
    expect(service.sessionBytes, 0.0);

    // Start playing for 10s at 128 kbps = 160,000 bytes
    service.updatePlaybackState(playing: true, buffering: false);
    now = now.add(const Duration(seconds: 10));
    service.flush();
    expect(service.sessionBytes, closeTo(160000.0, 1.0));
    expect(service.currentItemBytes, closeTo(160000.0, 1.0));

    // Pause stops counting
    service.updatePlaybackState(playing: false, buffering: false);
    now = now.add(const Duration(seconds: 30));
    service.flush();
    expect(service.sessionBytes, closeTo(160000.0, 1.0));

    // Live ICY header overrides station bitrate
    service.updateIcyBitrate(64000);
    expect(service.bitrateSource, BitrateSource.icyHeader);
    expect(service.currentBitrateKbps, 64);

    // Resume for 10s at 64 kbps = 80,000 bytes
    service.updatePlaybackState(playing: true, buffering: false);
    now = now.add(const Duration(seconds: 10));
    service.flush();
    expect(service.sessionBytes, closeTo(240000.0, 1.0));
    expect(service.currentItemBytes, closeTo(240000.0, 1.0));

    // Switch station: resets per-item, keeps session/daily/total
    service.updatePlaybackState(playing: false, buffering: true);
    service.startItem(itemId: 'st_2', isPodcast: false, stationBitrateKbps: 0);
    expect(service.currentItemBytes, 0.0);
    expect(service.sessionBytes, closeTo(240000.0, 1.0));
    expect(service.bitrateSource, BitrateSource.fallbackDefault);
    expect(service.currentBitrateKbps, 128);

    // Rollover across midnight resets dailyBytes, preserves totalBytes
    service.updatePlaybackState(playing: true, buffering: false);
    now = DateTime(2026, 12, 23, 0, 0, 5);
    service.flush();
    expect(service.dailyDate, '2026-12-23');
    expect(service.totalBytes, greaterThan(service.dailyBytes));

    // Local offline playback counts 0 bytes
    final totalBeforeLocal = service.totalBytes;
    service.updatePlaybackState(playing: false, buffering: true);
    service.startItem(itemId: 'dl_1', isPodcast: true, isLocalFile: true);
    service.updatePlaybackState(playing: true, buffering: false);
    now = now.add(const Duration(seconds: 60));
    service.flush();
    expect(service.isLocalPlayback, isTrue);
    expect(service.totalBytes, closeTo(totalBeforeLocal, 1.0));

    // Reset all persists zeroes
    service.resetAllUsage();
    expect(service.sessionBytes, 0.0);
    expect(service.dailyBytes, 0.0);
    expect(service.totalBytes, 0.0);
    expect(persisted, isNotEmpty);

    service.dispose();
  });

  test('Data usage localization strings exist in Arabic and English', () {
    const ar = AppStrings(true);
    const en = AppStrings(false);
    expect(ar.dataUsage, isNot(en.dataUsage));
    expect(ar.dataUsageToday, isNot(en.dataUsageToday));
    expect(ar.dataUsageTotal, isNot(en.dataUsageTotal));
    expect(ar.dataUsageOffline, isNot(en.dataUsageOffline));
    expect(ar.dataUsageResetStation, isNot(en.dataUsageResetStation));
  });
}

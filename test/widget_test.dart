import 'package:flutter_test/flutter_test.dart';
import 'package:atheer_radio/core/l10n.dart';
import 'package:atheer_radio/models/media_models.dart';
import 'package:atheer_radio/services/api_service.dart';
import 'package:atheer_radio/services/download_service.dart';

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
}

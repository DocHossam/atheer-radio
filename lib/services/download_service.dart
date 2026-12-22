import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/media_models.dart';

class DownloadService extends ChangeNotifier {
  final Map<String, double> _progress = {};
  final Set<String> _activeIds = {};

  Map<String, double> get progress => Map.unmodifiable(_progress);
  bool isDownloading(String episodeId) => _activeIds.contains(episodeId);
  double progressOf(String episodeId) => _progress[episodeId] ?? 0.0;

  Future<Directory> _downloadsDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/atheer_episodes');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<DownloadedEpisode> downloadEpisode(PodcastEpisode episode) async {
    if (_activeIds.contains(episode.id)) {
      throw Exception('Already downloading');
    }

    _activeIds.add(episode.id);
    _progress[episode.id] = 0.0;
    notifyListeners();

    final client = http.Client();
    IOSink? sink;
    File? targetFile;

    try {
      final req = http.Request('GET', Uri.parse(episode.audioUrl));
      req.headers['User-Agent'] = 'AtheerRadioApp/1.0 (Flutter; Android)';
      final response = await client.send(req);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final dir = await _downloadsDir();
      final safeName = episode.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      targetFile = File('${dir.path}/ep_$safeName.mp3');
      sink = targetFile.openWrite();

      final total = response.contentLength ?? 0;
      int received = 0;

      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) {
          _progress[episode.id] = (received / total).clamp(0.0, 1.0);
          notifyListeners();
        }
      }

      await sink.flush();
      await sink.close();
      sink = null;

      final size = await targetFile.length();
      return DownloadedEpisode(
        episodeId: episode.id,
        podcastId: episode.podcastId,
        podcastTitle: episode.podcastTitle,
        podcastArtwork: episode.podcastArtwork,
        title: episode.title,
        audioUrl: episode.audioUrl,
        localPath: targetFile.path,
        fileSizeBytes: size,
        durationSeconds: episode.duration.inSeconds,
        downloadedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      await sink?.close();
      if (targetFile != null && await targetFile.exists()) {
        await targetFile.delete();
      }
      rethrow;
    } finally {
      client.close();
      _activeIds.remove(episode.id);
      _progress.remove(episode.id);
      notifyListeners();
    }
  }

  Future<void> deleteFile(String localPath) async {
    try {
      final f = File(localPath);
      if (await f.exists()) {
        await f.delete();
      }
    } catch (_) {}
  }

  bool fileExists(String localPath) {
    try {
      return localPath.isNotEmpty && File(localPath).existsSync();
    } catch (_) {
      return false;
    }
  }

  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }
}

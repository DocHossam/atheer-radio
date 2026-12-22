import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/media_models.dart';

/// Records a live radio HTTP audio stream directly into local app storage.
class RecordingService extends ChangeNotifier {
  bool _isRecording = false;
  RadioStation? _activeStation;
  DateTime? _startedAt;
  Duration _elapsed = Duration.zero;
  int _bytesWritten = 0;
  String? _activeFilePath;

  http.Client? _client;
  StreamSubscription<List<int>>? _streamSub;
  IOSink? _sink;
  Timer? _elapsedTimer;

  bool get isRecording => _isRecording;
  RadioStation? get activeStation => _activeStation;
  Duration get elapsed => _elapsed;
  int get bytesWritten => _bytesWritten;

  bool isRecordingStation(String stationId) =>
      _isRecording && _activeStation?.id == stationId;

  // ---------------------------------------------------------------------------
  // Pure helpers (unit-testable)
  // ---------------------------------------------------------------------------

  static String sanitizeFileName(String name) {
    final cleaned = name
        .trim()
        .replaceAll(RegExp(r'[^\w\u0600-\u06FF-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    if (cleaned.isEmpty) return 'radio';
    return cleaned.length > 40 ? cleaned.substring(0, 40) : cleaned;
  }

  static String inferExtensionFromContentType(String? contentType, String url) {
    final ct = (contentType ?? '').toLowerCase();
    if (ct.contains('aac') || ct.contains('mp4')) return 'aac';
    if (ct.contains('ogg')) return 'ogg';
    if (ct.contains('flac')) return 'flac';
    if (ct.contains('mpeg') || ct.contains('mp3')) return 'mp3';

    final lowerUrl = url.toLowerCase();
    if (lowerUrl.contains('.aac')) return 'aac';
    if (lowerUrl.contains('.ogg')) return 'ogg';
    if (lowerUrl.contains('.m4a')) return 'm4a';
    return 'mp3';
  }

  static String buildRecordingFileName(
    String stationName,
    DateTime timestamp, {
    String ext = 'mp3',
  }) {
    final safe = sanitizeFileName(stationName);
    final stamp =
        '${timestamp.year}${timestamp.month.toString().padLeft(2, '0')}${timestamp.day.toString().padLeft(2, '0')}_'
        '${timestamp.hour.toString().padLeft(2, '0')}${timestamp.minute.toString().padLeft(2, '0')}${timestamp.second.toString().padLeft(2, '0')}';
    final cleanExt = ext.replaceAll('.', '').trim();
    return 'rec_${safe}_$stamp.${cleanExt.isEmpty ? 'mp3' : cleanExt}';
  }

  static String formatDuration(Duration d) {
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$mins:$secs';
    return '$mins:$secs';
  }

  // ---------------------------------------------------------------------------
  // Recording lifecycle
  // ---------------------------------------------------------------------------

  Future<Directory> _recordingsDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/atheer_recordings');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Starts capturing the live HTTP stream for [station].
  ///
  /// Throws if already recording or if the stream returns a non-2xx response.
  Future<void> startRecording(
    RadioStation station, {
    void Function(RadioRecording recording)? onUnexpectedFinish,
    void Function(Object error)? onError,
  }) async {
    if (_isRecording) {
      throw StateError('Already recording');
    }

    final client = http.Client();
    IOSink? sink;
    File? targetFile;

    try {
      final request = http.Request('GET', Uri.parse(station.streamUrl));
      request.headers['User-Agent'] = 'AtheerRadioApp/1.0 (Flutter; Android)';
      // Ask Icecast/Shoutcast servers not to interleave raw metadata bytes.
      request.headers['Icy-MetaData'] = '0';

      final response = await client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('HTTP ${response.statusCode}');
      }

      final dir = await _recordingsDir();
      final ext = inferExtensionFromContentType(
        response.headers['content-type'],
        station.streamUrl,
      );
      final now = DateTime.now();
      final fileName = buildRecordingFileName(station.name, now, ext: ext);
      targetFile = File('${dir.path}/$fileName');
      sink = targetFile.openWrite();

      _client = client;
      _sink = sink;
      _activeFilePath = targetFile.path;
      _activeStation = station;
      _startedAt = now;
      _elapsed = Duration.zero;
      _bytesWritten = 0;
      _isRecording = true;

      _elapsedTimer?.cancel();
      _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_startedAt != null) {
          _elapsed = DateTime.now().difference(_startedAt!);
          notifyListeners();
        }
      });

      _streamSub = response.stream.listen(
        (chunk) {
          _sink?.add(chunk);
          _bytesWritten += chunk.length;
        },
        onError: (Object err) async {
          final saved = await stopRecording(discardIfEmpty: true);
          if (saved != null) {
            onUnexpectedFinish?.call(saved);
          } else {
            onError?.call(err);
          }
        },
        onDone: () async {
          if (_isRecording) {
            final saved = await stopRecording(discardIfEmpty: true);
            if (saved != null) {
              onUnexpectedFinish?.call(saved);
            }
          }
        },
        cancelOnError: true,
      );

      notifyListeners();
    } catch (_) {
      await sink?.close();
      if (targetFile != null && await targetFile.exists()) {
        try {
          await targetFile.delete();
        } catch (_) {}
      }
      client.close();
      _resetState();
      rethrow;
    }
  }

  /// Stops the active recording, flushes the file to disk, and returns its metadata.
  Future<RadioRecording?> stopRecording({bool discardIfEmpty = true}) async {
    if (!_isRecording) return null;

    final station = _activeStation;
    final path = _activeFilePath;
    final startedAt = _startedAt ?? DateTime.now();
    final duration = DateTime.now().difference(startedAt);
    final sub = _streamSub;
    final sink = _sink;
    final client = _client;

    _resetState();
    notifyListeners();

    await sub?.cancel();
    try {
      await sink?.flush();
    } catch (_) {}
    try {
      await sink?.close();
    } catch (_) {}
    client?.close();

    if (station == null || path == null) return null;

    try {
      final file = File(path);
      if (!await file.exists()) return null;
      final size = await file.length();
      if (discardIfEmpty && size == 0) {
        await file.delete();
        return null;
      }
      return RadioRecording(
        id: startedAt.millisecondsSinceEpoch.toString(),
        stationId: station.id,
        stationName: station.name,
        stationLogo: station.logoUrl,
        filePath: path,
        fileSizeBytes: size,
        durationSeconds: duration.inSeconds,
        recordedAtMs: startedAt.millisecondsSinceEpoch,
      );
    } catch (_) {
      return null;
    }
  }

  void _resetState() {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _streamSub = null;
    _sink = null;
    _client = null;
    _activeFilePath = null;
    _activeStation = null;
    _startedAt = null;
    _elapsed = Duration.zero;
    _bytesWritten = 0;
    _isRecording = false;
  }

  Future<void> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  bool fileExists(String filePath) {
    try {
      return filePath.isNotEmpty && File(filePath).existsSync();
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    _streamSub?.cancel();
    _sink?.close();
    _client?.close();
    super.dispose();
  }
}

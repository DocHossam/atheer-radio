import 'dart:io';
import 'dart:ui';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Writes backup JSON to a temporary file and shares it via the OS share sheet.
class BackupShareService {
  /// Builds a timestamped filename for the exported JSON backup file.
  static String buildBackupFileName(DateTime timestamp) {
    final y = timestamp.year.toString().padLeft(4, '0');
    final m = timestamp.month.toString().padLeft(2, '0');
    final d = timestamp.day.toString().padLeft(2, '0');
    final hh = timestamp.hour.toString().padLeft(2, '0');
    final mm = timestamp.minute.toString().padLeft(2, '0');
    final ss = timestamp.second.toString().padLeft(2, '0');
    return 'atheer_backup_$y$m${d}_$hh$mm$ss.json';
  }

  Future<ShareResult> shareBackupJson(
    String jsonContent, {
    required String subject,
    Rect? sharePositionOrigin,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final fileName = buildBackupFileName(DateTime.now());
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsString(jsonContent);

    return SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: subject,
        text: subject,
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }
}

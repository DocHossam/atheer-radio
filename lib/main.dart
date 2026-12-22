import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'providers/app_provider.dart';
import 'screens/splash_screen.dart';
import 'services/alarm_service.dart';
import 'services/api_service.dart';
import 'services/audio_controller.dart';
import 'services/background_audio_handler.dart';
import 'services/backup_share_service.dart';
import 'services/download_service.dart';
import 'services/recording_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = StorageService();
  await storage.init();

  AtheerAudioHandler? audioHandler;
  try {
    audioHandler = await AudioService.init(
      builder: () => AtheerAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.atheer.radio.channel.audio',
        androidNotificationChannelName: 'Atheer Radio Playback',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    );
  } catch (_) {
    // Fallback gracefully to in-app AudioPlayer if platform service init fails
    audioHandler = null;
  }

  final api = ApiService();
  final downloads = DownloadService();
  final audio = AudioController(handler: audioHandler);
  final alarmService = AlarmService();
  await alarmService.init();
  final recording = RecordingService();
  final backupShare = BackupShareService();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(
        storage: storage,
        api: api,
        audio: audio,
        downloads: downloads,
        alarmService: alarmService,
        recording: recording,
        backupShare: backupShare,
      ),
      child: const AtheerApp(),
    ),
  );
}

class AtheerApp extends StatelessWidget {
  const AtheerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return MaterialApp(
      title: app.s.appName,
      debugShowCheckedModeBanner: false,
      themeMode: app.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      builder: (context, child) {
        return Directionality(
          textDirection: app.isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SplashScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/media_models.dart';
import '../providers/app_provider.dart';
import '../services/data_usage_service.dart';
import '../services/download_service.dart';
import '../services/recording_service.dart';
import '../widgets/equalizer_bars.dart';
import '../widgets/media_artwork.dart';
import '../widgets/ui_kit.dart';
import 'alarm_screen.dart';

class FullPlayerSheet extends StatelessWidget {
  const FullPlayerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FullPlayerSheet(),
    );
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$mins:$secs';
    return '$mins:$secs';
  }

  void _showSleepTimerSheet(BuildContext context, AppProvider app) {
    const options = [0, 5, 15, 30, 45, 60, 90];
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(
              app.s.sleepTimer,
              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            ...options.map((m) {
              return ListTile(
                leading: Icon(
                  m == 0 ? Icons.timer_off_outlined : Icons.bedtime_outlined,
                  color: AppColors.accent,
                ),
                title: Text(m == 0 ? app.s.off : app.s.minutes(m)),
                onTap: () {
                  app.audio.setSleepTimer(m);
                  Navigator.pop(ctx);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleRecording(
    BuildContext context,
    AppProvider app,
    RadioStation radio,
  ) async {
    final rec = app.recording;
    if (rec.isRecording) {
      final saved = await app.stopRecording();
      if (context.mounted && saved != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(app.s.recordingSaved)),
        );
      }
      return;
    }

    try {
      await app.startRecordingStation(radio);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(app.s.recordingFailed),
            backgroundColor: AppColors.liveRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final audio = app.audio;
    final usage = audio.dataUsage;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!audio.hasActiveMedia) {
      return const SizedBox(height: 120);
    }

    final isRadio = audio.isLiveRadio;
    final radio = audio.currentRadio;
    final category = radio?.category;
    final tint = (category != null && category.isNotEmpty)
        ? AppColors.categoryAccent(category)
        : AppColors.accent;
    final grad = (category != null && category.isNotEmpty)
        ? AppColors.categoryGradient(category)
        : const [AppColors.accent, Color(0xFFFF4D6D)];
    final isFav = isRadio && radio != null ? app.isRadioFavorite(radio.id) : false;
    final langLabel = radio != null ? app.s.languageLabel(radio.language) : '';

    final maxMs = audio.duration.inMilliseconds > 0 ? audio.duration.inMilliseconds.toDouble() : 1.0;
    final currentMs = audio.position.inMilliseconds.toDouble().clamp(0.0, maxMs);

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 26),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  Color.alphaBlend(tint.withValues(alpha: 0.24), AppColors.darkBg),
                  AppColors.darkBg,
                ]
              : [
                  Color.alphaBlend(tint.withValues(alpha: 0.14), Colors.white),
                  AppColors.lightBg,
                ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
        border: Border(
          top: BorderSide(color: tint.withValues(alpha: 0.35), width: 1.2),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.42),
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        audio.isPlaying ? app.s.playing : app.s.paused,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                      if (isRadio) ...[
                        const SizedBox(height: 3),
                        LiveBadge(label: app.s.live, fontSize: 10),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AlarmScreen(initialStation: radio),
                    ),
                  ),
                  tooltip: app.s.alarmClock,
                  icon: Badge(
                    isLabelVisible: app.nextEnabledAlarm != null,
                    backgroundColor: AppColors.accent,
                    child: const Icon(Icons.alarm_rounded),
                  ),
                ),
                IconButton(
                  onPressed: () => _showSleepTimerSheet(context, app),
                  tooltip: app.s.sleepTimer,
                  icon: Badge(
                    isLabelVisible: audio.sleepRemaining != null,
                    backgroundColor: AppColors.teal,
                    child: const Icon(Icons.bedtime_outlined),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            AnimatedScale(
              scale: audio.isPlaying && !audio.isBuffering ? 1.0 : 0.92,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: tint.withValues(alpha: isDark ? 0.36 : 0.24),
                      blurRadius: 40,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: MediaArtwork(
                  imageUrl: audio.currentArtwork,
                  fallbackLabel: audio.currentTitle,
                  size: 216,
                  borderRadius: 30,
                  category: category,
                  fallbackIcon: isRadio ? Icons.radio_rounded : Icons.podcasts_rounded,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        audio.currentTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      if (radio != null)
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            MetaPill(label: app.s.categoryLabel(radio.category), color: tint),
                            MetaPill(
                              label: app.s.countryLabel(radio.countryCode),
                              color: AppColors.teal,
                            ),
                            if (langLabel.isNotEmpty)
                              MetaPill(label: langLabel, color: AppColors.indigo),
                          ],
                        )
                      else
                        Text(
                          audio.currentSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                ),
                if (radio != null)
                  IconButton(
                    onPressed: () => app.toggleRadioFavorite(radio),
                    icon: Icon(
                      isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isFav ? AppColors.liveRed : null,
                      size: 29,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            if (audio.hasError)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.liveRed.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.liveRed.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, color: AppColors.liveRed),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        app.s.streamError,
                        style: const TextStyle(fontSize: 12.5, color: AppColors.liveRed),
                      ),
                    ),
                    TextButton(
                      onPressed: () => audio.retry(),
                      child: Text(app.s.retry),
                    ),
                  ],
                ),
              ),
            if (isRadio) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(
                    color: tint.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    EqualizerBars(
                      isPlaying: audio.isPlaying && !audio.isBuffering,
                      color: tint,
                      height: 22,
                      barCount: 5,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      audio.isBuffering
                          ? app.s.buffering
                          : (usage.currentBitrateKbps > 0
                              ? '${usage.currentBitrateKbps} kbps • ${app.s.live}'
                              : app.s.live),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (radio != null) ...[
                const SizedBox(height: 12),
                _buildRecordButton(context, app, radio),
              ],
              const SizedBox(height: 14),
            ] else ...[
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4.5,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                  activeTrackColor: tint,
                  thumbColor: tint,
                  inactiveTrackColor: tint.withValues(alpha: 0.2),
                ),
                child: Slider(
                  value: currentMs,
                  min: 0,
                  max: maxMs,
                  onChanged: (v) => audio.seek(Duration(milliseconds: v.toInt())),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(audio.position),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      _formatDuration(audio.duration),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            _buildDataUsageCard(context, app, usage, tint, isDark),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!isRadio)
                  IconButton(
                    onPressed: () => audio.skipBy(const Duration(seconds: -15)),
                    icon: const Icon(Icons.replay_10_rounded, size: 34),
                  )
                else
                  const SizedBox(width: 48),
                const SizedBox(width: 18),
                PressScale(
                  onTap: () => audio.togglePlayPause(),
                  child: Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: grad,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: tint.withValues(alpha: 0.45),
                          blurRadius: 22,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: audio.isBuffering
                        ? const Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            ),
                          )
                        : Icon(
                            audio.hasError
                                ? Icons.refresh_rounded
                                : (audio.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded),
                            color: Colors.white,
                            size: 40,
                          ),
                  ),
                ),
                const SizedBox(width: 18),
                if (!isRadio)
                  IconButton(
                    onPressed: () => audio.skipBy(const Duration(seconds: 30)),
                    icon: const Icon(Icons.forward_30_rounded, size: 34),
                  )
                else
                  const SizedBox(width: 48),
              ],
            ),
            if (!isRadio) ...[
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [0.75, 1.0, 1.25, 1.5, 2.0].map((spd) {
                  final selected = (audio.speed - spd).abs() < 0.01;
                  return AtheerCategoryChip(
                    label: '${spd}x',
                    selected: selected,
                    activeColor: tint,
                    onTap: () => audio.setSpeed(spd),
                  );
                }).toList(),
              ),
            ],
            if (audio.sleepRemaining != null) ...[
              const SizedBox(height: 16),
              Chip(
                avatar: const Icon(Icons.bedtime_rounded, size: 16, color: AppColors.teal),
                label: Text('${app.s.sleepTimer}: ${_formatDuration(audio.sleepRemaining!)}'),
                onDeleted: () => audio.cancelSleepTimer(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecordButton(
    BuildContext context,
    AppProvider app,
    RadioStation radio,
  ) {
    final rec = app.recording;
    final isRecordingThis = rec.isRecordingStation(radio.id);
    final isRecordingOther = rec.isRecording && !isRecordingThis;

    if (isRecordingThis) {
      return FilledButton.icon(
        onPressed: () => _toggleRecording(context, app, radio),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.liveRed,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
        ),
        icon: const Icon(Icons.stop_circle_rounded, size: 20),
        label: Text(
          '${app.s.stopRecording} • ${RecordingService.formatDuration(rec.elapsed)} • ${DownloadService.formatBytes(rec.bytesWritten)}',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
        ),
      );
    }

    return OutlinedButton.icon(
      onPressed: () {
        if (isRecordingOther) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(app.s.recordingStopFirst)),
          );
          return;
        }
        _toggleRecording(context, app, radio);
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.liveRed,
        side: BorderSide(color: AppColors.liveRed.withValues(alpha: 0.55)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
      ),
      icon: const Icon(Icons.fiber_manual_record_rounded, size: 18),
      label: Text(
        app.s.record,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
    );
  }

  Widget _buildDataUsageCard(
    BuildContext context,
    AppProvider app,
    DataUsageService usage,
    Color tint,
    bool isDark,
  ) {
    final isLocal = usage.isLocalPlayback;
    final badgeColor = usage.isBitrateFromStream ? AppColors.teal : AppColors.gold;
    final showPerStation =
        !isLocal && (usage.sessionBytes - usage.currentItemBytes).abs() > 1024;

    if (isLocal) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.teal.withValues(alpha: isDark ? 0.14 : 0.1),
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: AppColors.teal.withValues(alpha: isDark ? 0.34 : 0.25),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.offline_pin_rounded, size: 16, color: AppColors.teal),
            const SizedBox(width: 8),
            Text(
              app.s.dataUsageOffline,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.teal,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.data_usage_rounded, size: 16, color: badgeColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  app.s.dataUsage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                ),
              ),
              MetaPill(
                label: usage.isBitrateFromStream
                    ? 'ICY • ≈ ${app.s.dataUsageEstimated}'
                    : '≈ ${app.s.dataUsageEstimated}',
                color: badgeColor,
              ),
              if (usage.currentItemBytes > 0) ...[
                const SizedBox(width: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  onTap: () => usage.resetCurrentItemUsage(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.restart_alt_rounded,
                          size: 14,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          app.s.dataUsageResetStation,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _usageStatCell(
                label: app.s.dataUsageBitrate,
                value: '${usage.currentBitrateKbps} ${app.s.kbpsUnit}',
                color: tint,
                isDark: isDark,
              ),
              const SizedBox(width: 8),
              _usageStatCell(
                label: app.s.dataUsageSession,
                value: '≈ ${DataUsageService.formatMb(usage.sessionBytes)}',
                color: AppColors.teal,
                isDark: isDark,
              ),
              const SizedBox(width: 8),
              _usageStatCell(
                label: app.s.dataUsagePerHour,
                value: '≈ ${DataUsageService.formatMbPerHour(usage.estimatedMbPerHour)}',
                color: AppColors.gold,
                isDark: isDark,
              ),
            ],
          ),
          if (showPerStation) ...[
            const SizedBox(height: 7),
            Row(
              children: [
                Text(
                  '${app.s.dataUsageStation}: ',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '≈ ${DataUsageService.formatMb(usage.currentItemBytes)}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Text(
            usage.isBitrateFromStream
                ? app.s.dataUsageIcyNote
                : app.s.dataUsageEstimatedNote,
            style: TextStyle(
              fontSize: 10.5,
              height: 1.3,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _usageStatCell({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.12 : 0.08),
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: color.withValues(alpha: isDark ? 0.24 : 0.18),
          ),
        ),
        child: Column(
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.2,
                  fontWeight: FontWeight.w900,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

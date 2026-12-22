import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../screens/full_player_sheet.dart';
import '../services/data_usage_service.dart';
import '../services/recording_service.dart';
import 'equalizer_bars.dart';
import 'media_artwork.dart';
import 'ui_kit.dart';

class MiniPlayerBar extends StatelessWidget {
  const MiniPlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final audio = app.audio;
    final usage = audio.dataUsage;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasMedia = audio.hasActiveMedia;

    final category = audio.currentRadio?.category;
    final tint = (category != null && category.isNotEmpty)
        ? AppColors.categoryAccent(category)
        : AppColors.accent;
    final progress = (audio.isPodcast && audio.duration.inMilliseconds > 0)
        ? (audio.position.inMilliseconds / audio.duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.35),
          end: Offset.zero,
        ).animate(anim),
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: !hasMedia
          ? const SizedBox.shrink(key: ValueKey('mini_empty'))
          : GestureDetector(
              key: const ValueKey('mini_active'),
              onTap: () => FullPlayerSheet.show(context),
              child: Container(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: isDark
                        ? [
                            Color.alphaBlend(
                              tint.withValues(alpha: 0.14),
                              AppColors.darkElevated,
                            ),
                            AppColors.darkSurface,
                          ]
                        : [
                            Color.alphaBlend(
                              tint.withValues(alpha: 0.08),
                              Colors.white,
                            ),
                            Colors.white,
                          ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: tint.withValues(alpha: isDark ? 0.38 : 0.28),
                    width: 1.1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: tint.withValues(alpha: isDark ? 0.18 : 0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                      child: Row(
                        children: [
                          MediaArtwork(
                            imageUrl: audio.currentArtwork,
                            fallbackLabel: audio.currentTitle,
                            size: 48,
                            borderRadius: 13,
                            category: category,
                            fallbackIcon: audio.isLiveRadio
                                ? Icons.radio_rounded
                                : Icons.podcasts_rounded,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  audio.currentTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    if (audio.isLiveRadio && !audio.hasError) ...[
                                      LiveBadge(label: app.s.live, fontSize: 9.2),
                                      const SizedBox(width: 6),
                                    ],
                                    Expanded(
                                      child: Text(
                                        audio.hasError
                                            ? app.s.streamError
                                            : (audio.isBuffering
                                                ? app.s.buffering
                                                : audio.currentSubtitle),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: audio.hasError
                                              ? AppColors.liveRed
                                              : (isDark
                                                  ? AppColors.darkTextSecondary
                                                  : AppColors.lightTextSecondary),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (!audio.hasError) ...[
                                  const SizedBox(height: 4),
                                  _buildUsagePill(app, usage, isDark),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (app.recording.isRecording)
                            Padding(
                              padding: const EdgeInsets.only(left: 2, right: 4),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.liveRed.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(AppRadii.pill),
                                  border: Border.all(
                                    color: AppColors.liveRed.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.fiber_manual_record_rounded,
                                      size: 9,
                                      color: AppColors.liveRed,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      RecordingService.formatDuration(app.recording.elapsed),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.liveRed,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else if (audio.isPlaying && !audio.isBuffering)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: EqualizerBars(
                                isPlaying: true,
                                color: tint,
                                height: 16,
                                barCount: 3,
                              ),
                            ),
                          Material(
                            color: tint.withValues(alpha: 0.16),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => audio.togglePlayPause(),
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: Center(
                                  child: audio.isBuffering
                                      ? SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: tint,
                                          ),
                                        )
                                      : Icon(
                                          audio.hasError
                                              ? Icons.refresh_rounded
                                              : (audio.isPlaying
                                                  ? Icons.pause_rounded
                                                  : Icons.play_arrow_rounded),
                                          size: 24,
                                          color: tint,
                                        ),
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => audio.stop(),
                            icon: Icon(
                              Icons.close_rounded,
                              size: 19,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                          ),
                        ],
                      ),
                    ),
                    if (audio.isPodcast && progress > 0)
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 2.8,
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(tint),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildUsagePill(
    AppProvider app,
    DataUsageService usage,
    bool isDark,
  ) {
    final isLocal = usage.isLocalPlayback;
    final pillColor = isLocal
        ? AppColors.teal
        : (usage.isBitrateFromStream ? AppColors.teal : AppColors.gold);

    final text = isLocal
        ? app.s.dataUsageOffline
        : '${usage.currentBitrateKbps} ${app.s.kbpsUnit} • '
            '≈ ${DataUsageService.formatMbCompact(usage.sessionBytes)} • '
            '${DataUsageService.formatMbPerHour(usage.estimatedMbPerHour)}';

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2),
        decoration: BoxDecoration(
          color: pillColor.withValues(alpha: isDark ? 0.16 : 0.12),
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(
            color: pillColor.withValues(alpha: isDark ? 0.34 : 0.28),
            width: 0.7,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isLocal ? Icons.offline_pin_rounded : Icons.data_usage_rounded,
              size: 10.5,
              color: pillColor,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Directionality(
                textDirection: isLocal && app.isArabic
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.8,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

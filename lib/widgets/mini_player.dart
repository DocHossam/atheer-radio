import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../screens/full_player_sheet.dart';
import 'equalizer_bars.dart';
import 'media_artwork.dart';

class MiniPlayerBar extends StatelessWidget {
  const MiniPlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final audio = app.audio;
    if (!audio.hasActiveMedia) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = (audio.isPodcast && audio.duration.inMilliseconds > 0)
        ? (audio.position.inMilliseconds / audio.duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return GestureDetector(
      onTap: () => FullPlayerSheet.show(context),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkElevated : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.accent.withValues(alpha: isDark ? 0.35 : 0.25),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.38 : 0.12),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  MediaArtwork(
                    imageUrl: audio.currentArtwork,
                    fallbackLabel: audio.currentTitle,
                    size: 46,
                    borderRadius: 12,
                    fallbackIcon: audio.isLiveRadio ? Icons.radio_rounded : Icons.podcasts_rounded,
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
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (audio.isLiveRadio && !audio.hasError) ...[
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.liveRed,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                app.s.live,
                                style: const TextStyle(
                                  color: AppColors.liveRed,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Expanded(
                              child: Text(
                                audio.hasError
                                    ? app.s.streamError
                                    : (audio.isBuffering ? app.s.buffering : audio.currentSubtitle),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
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
                      ],
                    ),
                  ),
                  if (audio.isPlaying && !audio.isBuffering) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: EqualizerBars(isPlaying: true, height: 16, barCount: 3),
                    ),
                  ],
                  if (audio.isBuffering)
                    const Padding(
                      padding: EdgeInsets.all(10),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      ),
                    )
                  else
                    IconButton(
                      onPressed: () => audio.togglePlayPause(),
                      icon: Icon(
                        audio.hasError
                            ? Icons.refresh_rounded
                            : (audio.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                        size: 28,
                      ),
                      color: AppColors.accent,
                      visualDensity: VisualDensity.compact,
                    ),
                  IconButton(
                    onPressed: () => audio.stop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            if (audio.isPodcast && progress > 0)
              LinearProgressIndicator(
                value: progress,
                minHeight: 2.5,
                backgroundColor: Colors.transparent,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
              ),
          ],
        ),
      ),
    );
  }
}

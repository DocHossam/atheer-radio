import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../widgets/equalizer_bars.dart';
import '../widgets/media_artwork.dart';

class FullPlayerSheet extends StatelessWidget {
  const FullPlayerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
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

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final audio = app.audio;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!audio.hasActiveMedia) {
      return const SizedBox(height: 120);
    }

    final isRadio = audio.isLiveRadio;
    final radio = audio.currentRadio;
    final isFav = isRadio && radio != null ? app.isRadioFavorite(radio.id) : false;

    final maxMs = audio.duration.inMilliseconds > 0 ? audio.duration.inMilliseconds.toDouble() : 1.0;
    final currentMs = audio.position.inMilliseconds.toDouble().clamp(0.0, maxMs);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [const Color(0xFF1A2238), AppColors.darkBg]
              : [const Color(0xFFFFF4EE), AppColors.lightBg],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 14),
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
                    if (isRadio)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.liveRed,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            app.s.live,
                            style: const TextStyle(
                              color: AppColors.liveRed,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _showSleepTimerSheet(context, app),
                icon: Badge(
                  isLabelVisible: audio.sleepRemaining != null,
                  backgroundColor: AppColors.teal,
                  child: const Icon(Icons.bedtime_outlined),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Hero(
            tag: 'player_artwork',
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: isDark ? 0.28 : 0.2),
                    blurRadius: 36,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: MediaArtwork(
                imageUrl: audio.currentArtwork,
                fallbackLabel: audio.currentTitle,
                size: 210,
                borderRadius: 28,
                fallbackIcon: isRadio ? Icons.radio_rounded : Icons.podcasts_rounded,
              ),
            ),
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      audio.currentTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      audio.currentSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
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
                    size: 28,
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
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EqualizerBars(isPlaying: audio.isPlaying && !audio.isBuffering, height: 22, barCount: 5),
                  const SizedBox(width: 12),
                  Text(
                    audio.isBuffering
                        ? app.s.buffering
                        : (radio != null && radio.bitrate > 0
                            ? '${radio.bitrate} kbps • ${app.s.live}'
                            : app.s.live),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ] else ...[
            Slider(
              value: currentMs,
              min: 0,
              max: maxMs,
              activeColor: AppColors.accent,
              onChanged: (v) => audio.seek(Duration(milliseconds: v.toInt())),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatDuration(audio.position), style: const TextStyle(fontSize: 12)),
                  Text(_formatDuration(audio.duration), style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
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
              GestureDetector(
                onTap: () => audio.togglePlayPause(),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.accent, Color(0xFFFF4D6D)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.45),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: audio.isBuffering
                      ? const Center(
                          child: SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                          ),
                        )
                      : Icon(
                          audio.hasError
                              ? Icons.refresh_rounded
                              : (audio.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                          color: Colors.white,
                          size: 38,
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
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [0.75, 1.0, 1.25, 1.5, 2.0].map((spd) {
                final selected = (audio.speed - spd).abs() < 0.01;
                return ChoiceChip(
                  label: Text('${spd}x'),
                  selected: selected,
                  selectedColor: AppColors.accent,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : null,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  onSelected: (_) => audio.setSpeed(spd),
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
    );
  }
}

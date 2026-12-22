import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/media_models.dart';
import '../providers/app_provider.dart';
import '../services/alarm_service.dart';
import '../services/data_usage_service.dart';
import '../services/download_service.dart';
import '../services/recording_service.dart';
import '../widgets/add_media_sheet.dart';
import '../widgets/media_artwork.dart';
import '../widgets/ui_kit.dart';
import 'alarm_screen.dart';
import 'podcast_detail_screen.dart';
import 'tv_player_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  Future<void> _showRestoreDialog(BuildContext context, AppProvider app) async {
    final ctrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(app.s.importBackup),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            hintText: app.s.pasteBackupHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(app.s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
            child: Text(app.s.importBtn),
          ),
        ],
      ),
    );
    if (confirmed != true || ctrl.text.trim().isEmpty) return;
    try {
      await app.importBackupJson(ctrl.text.trim());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(app.s.backupRestored)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(app.s.backupInvalid),
            backgroundColor: AppColors.liveRed,
          ),
        );
      }
    }
  }

  Future<void> _confirmResetDataUsage(BuildContext context, AppProvider app) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(app.s.dataUsageResetAll),
        content: Text(app.s.dataUsageResetConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(app.s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.liveRed),
            child: Text(app.s.reset),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    app.audio.dataUsage.resetAllUsage();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(app.s.dataUsageResetDone)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final usage = app.audio.dataUsage;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favRadios = app.favoriteRadios;
    final favTv = app.favoriteTvChannels;
    final followedPods = app.followedPodcasts;
    final downloaded = app.downloadedEpisodes;
    final recordings = app.recordings;
    final nextAlarm = app.nextEnabledAlarm;
    final customCount =
        app.customRadios.length + app.customTvChannels.length + app.customPodcasts.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(app.s.navLibrary),
        actions: [
          IconButton(
            onPressed: () => AddMediaSheet.show(context),
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: app.s.quickAdd,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 122),
        children: [
          // Stats row with soft tinted gradient cards
          Row(
            children: [
              _statCard(context, Icons.favorite_rounded, AppColors.liveRed,
                  '${favRadios.length + favTv.length}', app.s.favorites),
              const SizedBox(width: 8),
              _statCard(context, Icons.mic_rounded, AppColors.accent,
                  '${recordings.length}', app.s.recordingsShort),
              const SizedBox(width: 8),
              _statCard(context, Icons.offline_pin_rounded, AppColors.teal,
                  '${downloaded.length}', app.s.downloaded),
              const SizedBox(width: 8),
              _statCard(context, Icons.add_box_rounded, AppColors.indigo,
                  '$customCount', app.s.customItems),
            ],
          ),
          const SizedBox(height: 16),

          // Alarm Clock shortcut card
          PressScale(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AlarmScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.accent.withValues(alpha: isDark ? 0.18 : 0.1),
                    isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  ],
                ),
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: isDark ? 0.42 : 0.28),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.accent, Color(0xFFFF4D6D)],
                      ),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(Icons.alarm_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.s.alarmClock,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          nextAlarm != null
                              ? '${AlarmService.formatTime12h(nextAlarm.hour, nextAlarm.minute, isArabic: app.isArabic)} • ${nextAlarm.stationName}'
                              : app.s.alarmSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.accent),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),
          _buildDataUsageCard(context, app, usage, isDark),

          // Saved Radio Recordings
          AtheerSectionHeader(
            title: app.s.recordings,
            accentColor: AppColors.accent,
            badgeText: '${recordings.length}',
            padding: const EdgeInsets.fromLTRB(0, 22, 0, 10),
          ),
          if (recordings.isEmpty)
            AtheerEmptyState(
              icon: Icons.mic_none_rounded,
              title: app.s.noRecordings,
              color: AppColors.accent,
              compact: true,
            )
          else
            ...recordings.map((rec) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    onTap: () => app.playRecording(rec),
                    leading: MediaArtwork(
                      imageUrl: rec.stationLogo,
                      fallbackLabel: rec.stationName,
                      size: 46,
                      borderRadius: 12,
                      fallbackIcon: Icons.graphic_eq_rounded,
                    ),
                    title: Text(
                      rec.stationName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${RecordingService.formatDuration(Duration(seconds: rec.durationSeconds))} • ${DownloadService.formatBytes(rec.fileSizeBytes)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.play_circle_outline_rounded,
                            color: AppColors.teal,
                          ),
                          onPressed: () => app.playRecording(rec),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.liveRed,
                          ),
                          onPressed: () async {
                            await app.deleteRecording(rec.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(app.s.recordingDeleted)),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                )),

          // Offline Downloads
          if (downloaded.isNotEmpty) ...[
            AtheerSectionHeader(
              title: app.s.downloads,
              accentColor: AppColors.teal,
              badgeText: '${downloaded.length}',
              padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
            ),
            ...downloaded.map((dl) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    onTap: () => app.audio.playEpisode(
                      dl.toEpisode(),
                      startSeconds: app.getEpisodeProgress(dl.episodeId),
                      localPath: dl.localPath,
                    ),
                    leading: MediaArtwork(
                      imageUrl: dl.podcastArtwork,
                      fallbackLabel: dl.title,
                      size: 46,
                      borderRadius: 12,
                      fallbackIcon: Icons.offline_pin_rounded,
                    ),
                    title: Text(
                      dl.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${dl.podcastTitle} • ${DownloadService.formatBytes(dl.fileSizeBytes)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.liveRed),
                      onPressed: () => app.deleteDownloadedEpisode(dl.episodeId),
                    ),
                  ),
                )),
          ],

          // Favorite Radio
          AtheerSectionHeader(
            title: app.s.savedRadio,
            accentColor: AppColors.liveRed,
            badgeText: '${favRadios.length}',
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
          ),
          if (favRadios.isEmpty)
            AtheerEmptyState(
              icon: Icons.radio_rounded,
              title: app.s.emptyLibrary,
              color: AppColors.liveRed,
              compact: true,
            )
          else
            ...favRadios.map((st) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    onTap: () => app.audio.playRadio(st),
                    leading: MediaArtwork(
                      imageUrl: st.logoUrl,
                      fallbackLabel: st.name,
                      size: 46,
                      borderRadius: 12,
                      category: st.category,
                    ),
                    title: Text(
                      st.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${app.s.categoryLabel(st.category)} • ${app.s.countryLabel(st.countryCode)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite_rounded, color: AppColors.liveRed),
                      onPressed: () => app.toggleRadioFavorite(st),
                    ),
                  ),
                )),

          // Favorite TV
          AtheerSectionHeader(
            title: app.s.savedTv,
            accentColor: AppColors.sky,
            badgeText: '${favTv.length}',
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
          ),
          if (favTv.isEmpty)
            AtheerEmptyState(
              icon: Icons.live_tv_rounded,
              title: app.s.emptyLibrary,
              color: AppColors.sky,
              compact: true,
            )
          else
            ...favTv.map((ch) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => TvPlayerScreen(channel: ch)),
                    ),
                    leading: MediaArtwork(
                      imageUrl: ch.logoUrl,
                      fallbackLabel: ch.name,
                      size: 46,
                      borderRadius: 12,
                      category: ch.category,
                      fallbackIcon: Icons.live_tv_rounded,
                    ),
                    title: Text(
                      ch.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      app.s.categoryLabel(ch.category),
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite_rounded, color: AppColors.liveRed),
                      onPressed: () => app.toggleTvFavorite(ch.id),
                    ),
                  ),
                )),

          // Followed Podcasts
          AtheerSectionHeader(
            title: app.s.savedPodcasts,
            accentColor: AppColors.indigo,
            badgeText: '${followedPods.length}',
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
          ),
          if (followedPods.isEmpty)
            AtheerEmptyState(
              icon: Icons.podcasts_rounded,
              title: app.s.emptyLibrary,
              color: AppColors.indigo,
              compact: true,
            )
          else
            ...followedPods.map((pod) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => PodcastDetailScreen(show: pod)),
                    ),
                    leading: MediaArtwork(
                      imageUrl: pod.artworkUrl,
                      fallbackLabel: pod.title,
                      size: 46,
                      borderRadius: 12,
                      category: pod.genre,
                      fallbackIcon: Icons.podcasts_rounded,
                    ),
                    title: Text(
                      pod.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(pod.author, style: const TextStyle(fontSize: 12)),
                    trailing: IconButton(
                      icon: const Icon(Icons.bookmark_rounded, color: AppColors.teal),
                      onPressed: () => app.togglePodcastFollow(pod),
                    ),
                  ),
                )),

          if (app.recents.isNotEmpty) ...[
            AtheerSectionHeader(
              title: app.s.recentlyPlayed,
              accentColor: AppColors.gold,
              badgeText: '${app.recents.length}',
              padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
            ),
            ...app.recents.take(8).map((item) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: MediaArtwork(
                      imageUrl: item.artworkUrl,
                      fallbackLabel: item.title,
                      size: 44,
                      borderRadius: 11,
                      fallbackIcon: item.kind == MediaKind.tv
                          ? Icons.live_tv_rounded
                          : (item.kind == MediaKind.podcastEpisode
                              ? Icons.podcasts_rounded
                              : Icons.radio_rounded),
                    ),
                    title: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      item.subtitle,
                      maxLines: 1,
                      style: const TextStyle(fontSize: 12),
                    ),
                    onTap: () {
                      if (item.kind == MediaKind.radio) {
                        app.audio.playRadio(
                          RadioStation(
                            id: item.id,
                            name: item.title,
                            streamUrl: item.streamUrl,
                            logoUrl: item.artworkUrl,
                            country: item.subtitle,
                          ),
                        );
                      } else if (item.kind == MediaKind.tv) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TvPlayerScreen(
                              channel: TvChannel(
                                id: item.id,
                                name: item.title,
                                streamUrl: item.streamUrl,
                                logoUrl: item.artworkUrl,
                                country: item.subtitle,
                              ),
                            ),
                          ),
                        );
                      } else {
                        app.playEpisodeSmart(
                          PodcastEpisode(
                            id: item.id,
                            podcastId: item.extraId ?? '',
                            podcastTitle: item.subtitle,
                            podcastArtwork: item.artworkUrl,
                            title: item.title,
                            audioUrl: item.streamUrl,
                          ),
                        );
                      }
                    },
                  ),
                )),
          ],

          AtheerSectionHeader(
            title: app.s.backupRestore,
            accentColor: AppColors.teal,
            padding: const EdgeInsets.fromLTRB(0, 22, 0, 10),
          ),
          Card(
            child: Column(
              children: [
                Builder(
                  builder: (tileCtx) => ListTile(
                    leading: const Icon(Icons.share_rounded, color: AppColors.teal),
                    title: Text(app.s.exportBackup),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                    onTap: () async {
                      try {
                        final box = tileCtx.findRenderObject() as RenderBox?;
                        final origin = box != null
                            ? (box.localToGlobal(Offset.zero) & box.size)
                            : null;
                        await app.shareBackupJson(sharePositionOrigin: origin);
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(app.s.backupShareFailed),
                              backgroundColor: AppColors.liveRed,
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.copy_rounded, color: AppColors.indigo),
                  title: Text(app.s.copyBackupJson),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                  onTap: () async {
                    final jsonStr = app.exportBackupJson();
                    await Clipboard.setData(ClipboardData(text: jsonStr));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(app.s.backupCopied)),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_rounded, color: AppColors.accent),
                  title: Text(app.s.importBackup),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                  onTap: () => _showRestoreDialog(context, app),
                ),
              ],
            ),
          ),

          AtheerSectionHeader(
            title: app.s.settings,
            accentColor: AppColors.indigo,
            padding: const EdgeInsets.fromLTRB(0, 22, 0, 10),
          ),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language_rounded, color: AppColors.accent),
                  title: Text(app.s.language),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'ar', label: Text('عربي')),
                      ButtonSegment(value: 'en', label: Text('EN')),
                    ],
                    selected: {app.language},
                    onSelectionChanged: (val) => app.setLanguage(val.first),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: Icon(
                    app.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: AppColors.indigo,
                  ),
                  title: Text(app.s.appearance),
                  subtitle: Text(app.isDarkMode ? app.s.darkMode : app.s.lightMode),
                  value: app.isDarkMode,
                  onChanged: (_) => app.toggleDarkMode(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined, color: AppColors.liveRed),
                  title: Text(app.s.clearHistory),
                  onTap: () async {
                    await app.clearRecents();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(app.s.historyCleared)),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    BuildContext context,
    IconData icon,
    Color color,
    String count,
    String label,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: isDark ? 0.18 : 0.1),
              isDark ? AppColors.darkSurface : AppColors.lightSurface,
            ],
          ),
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(
            color: color.withValues(alpha: isDark ? 0.3 : 0.2),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              count,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, height: 1.1),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.2,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataUsageCard(
    BuildContext context,
    AppProvider app,
    DataUsageService usage,
    bool isDark,
  ) {
    final hasAnyUsage = usage.totalBytes > 0 || usage.dailyBytes > 0 || usage.sessionBytes > 0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            AppColors.teal.withValues(alpha: isDark ? 0.14 : 0.08),
            isDark ? AppColors.darkSurface : AppColors.lightSurface,
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: AppColors.teal.withValues(alpha: isDark ? 0.34 : 0.24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: isDark ? 0.2 : 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.data_usage_rounded,
                  color: AppColors.teal,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        app.s.dataUsage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    MetaPill(
                      label: '≈ ${app.s.dataUsageEstimated}',
                      color: AppColors.gold,
                    ),
                  ],
                ),
              ),
              if (hasAnyUsage)
                TextButton.icon(
                  onPressed: () => _confirmResetDataUsage(context, app),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.liveRed,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.restart_alt_rounded, size: 15),
                  label: Text(
                    app.s.reset,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _usageMetricTile(
                label: app.s.dataUsageToday,
                value: DataUsageService.formatTotalUsage(usage.dailyBytes),
                color: AppColors.teal,
                isDark: isDark,
              ),
              const SizedBox(width: 8),
              _usageMetricTile(
                label: app.s.dataUsageTotal,
                value: DataUsageService.formatTotalUsage(usage.totalBytes),
                color: AppColors.indigo,
                isDark: isDark,
              ),
              const SizedBox(width: 8),
              _usageMetricTile(
                label: app.s.dataUsageSession,
                value: DataUsageService.formatMb(usage.sessionBytes),
                color: AppColors.gold,
                isDark: isDark,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            app.s.dataUsageEstimatedNote,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _usageMetricTile({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.12 : 0.08),
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: color.withValues(alpha: isDark ? 0.25 : 0.18),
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
                  fontSize: 13.5,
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
                fontSize: 10.2,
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

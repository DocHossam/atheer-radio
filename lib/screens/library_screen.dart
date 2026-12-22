import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/media_models.dart';
import '../providers/app_provider.dart';
import '../services/download_service.dart';
import '../widgets/add_media_sheet.dart';
import '../widgets/media_artwork.dart';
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

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final favRadios = app.favoriteRadios;
    final favTv = app.favoriteTvChannels;
    final followedPods = app.followedPodcasts;
    final downloaded = app.downloadedEpisodes;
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
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          // Stats row
          Row(
            children: [
              _statCard(context, Icons.favorite_rounded, AppColors.liveRed,
                  '${favRadios.length + favTv.length}', app.s.favorites),
              const SizedBox(width: 10),
              _statCard(context, Icons.offline_pin_rounded, AppColors.teal,
                  '${downloaded.length}', app.s.downloaded),
              const SizedBox(width: 10),
              _statCard(context, Icons.add_box_rounded, AppColors.accent,
                  '$customCount', app.s.customItems),
            ],
          ),
          const SizedBox(height: 22),

          // Offline Downloads
          if (downloaded.isNotEmpty) ...[
            _sectionTitle(context, app.s.downloads),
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
                      size: 44,
                      borderRadius: 10,
                      fallbackIcon: Icons.offline_pin_rounded,
                    ),
                    title: Text(dl.title, maxLines: 1, overflow: TextOverflow.ellipsis),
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
            const SizedBox(height: 18),
          ],

          // Favorite Radio
          _sectionTitle(context, app.s.savedRadio),
          if (favRadios.isEmpty)
            _emptyTile(app.s.emptyLibrary)
          else
            ...favRadios.map((st) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    onTap: () => app.audio.playRadio(st),
                    leading: MediaArtwork(
                      imageUrl: st.logoUrl,
                      fallbackLabel: st.name,
                      size: 44,
                      borderRadius: 10,
                    ),
                    title: Text(st.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(app.s.categoryLabel(st.category), style: const TextStyle(fontSize: 12)),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite_rounded, color: AppColors.liveRed),
                      onPressed: () => app.toggleRadioFavorite(st),
                    ),
                  ),
                )),

          const SizedBox(height: 18),
          _sectionTitle(context, app.s.savedTv),
          if (favTv.isEmpty)
            _emptyTile(app.s.emptyLibrary)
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
                      size: 44,
                      borderRadius: 10,
                      fallbackIcon: Icons.live_tv_rounded,
                    ),
                    title: Text(ch.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(app.s.categoryLabel(ch.category), style: const TextStyle(fontSize: 12)),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite_rounded, color: AppColors.liveRed),
                      onPressed: () => app.toggleTvFavorite(ch.id),
                    ),
                  ),
                )),

          const SizedBox(height: 18),
          _sectionTitle(context, app.s.savedPodcasts),
          if (followedPods.isEmpty)
            _emptyTile(app.s.emptyLibrary)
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
                      size: 44,
                      borderRadius: 10,
                      fallbackIcon: Icons.podcasts_rounded,
                    ),
                    title: Text(pod.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(pod.author, style: const TextStyle(fontSize: 12)),
                    trailing: IconButton(
                      icon: const Icon(Icons.bookmark_rounded, color: AppColors.teal),
                      onPressed: () => app.togglePodcastFollow(pod),
                    ),
                  ),
                )),

          if (app.recents.isNotEmpty) ...[
            const SizedBox(height: 18),
            _sectionTitle(context, app.s.recentlyPlayed),
            ...app.recents.take(8).map((item) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: MediaArtwork(
                      imageUrl: item.artworkUrl,
                      fallbackLabel: item.title,
                      size: 42,
                      borderRadius: 10,
                      fallbackIcon: item.kind == MediaKind.tv
                          ? Icons.live_tv_rounded
                          : (item.kind == MediaKind.podcastEpisode
                              ? Icons.podcasts_rounded
                              : Icons.radio_rounded),
                    ),
                    title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(item.subtitle, maxLines: 1, style: const TextStyle(fontSize: 12)),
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

          const SizedBox(height: 22),
          _sectionTitle(context, app.s.backupRestore),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.upload_file_rounded, color: AppColors.teal),
                  title: Text(app.s.exportBackup),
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
                  onTap: () => _showRestoreDialog(context, app),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          _sectionTitle(context, app.s.settings),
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

  Widget _statCard(BuildContext context, IconData icon, Color color, String count, String label) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(count, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _emptyTile(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        text,
        style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 13),
      ),
    );
  }
}

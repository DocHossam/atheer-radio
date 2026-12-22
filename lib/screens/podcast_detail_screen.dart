import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/media_models.dart';
import '../providers/app_provider.dart';
import '../widgets/media_artwork.dart';

class PodcastDetailScreen extends StatefulWidget {
  final PodcastShow show;

  const PodcastDetailScreen({super.key, required this.show});

  @override
  State<PodcastDetailScreen> createState() => _PodcastDetailScreenState();
}

class _PodcastDetailScreenState extends State<PodcastDetailScreen> {
  late PodcastShow _show;
  List<PodcastEpisode> _episodes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _show = widget.show;
    _loadFeed();
  }

  Future<void> _loadFeed() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final api = context.read<AppProvider>().api;
      final res = await api.fetchPodcastFeed(_show.feedUrl, existingShow: _show);
      if (!mounted) return;
      setState(() {
        _show = res.show;
        _episodes = res.episodes;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = context.read<AppProvider>().s.podcastFeedError;
      });
    }
  }

  String _formatDuration(Duration d) {
    if (d <= Duration.zero) return '';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isFollowed = app.isPodcastFollowed(_show.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_show.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (_show.isCustom)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.liveRed),
              onPressed: () async {
                await app.removeCustomPodcast(_show.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadFeed,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MediaArtwork(
                          imageUrl: _show.artworkUrl,
                          fallbackLabel: _show.title,
                          size: 112,
                          borderRadius: 20,
                          fallbackIcon: Icons.podcasts_rounded,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _show.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              if (_show.author.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  _show.author,
                                  style: const TextStyle(
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: () => app.togglePodcastFollow(_show),
                                icon: Icon(isFollowed ? Icons.check_rounded : Icons.add_rounded, size: 18),
                                label: Text(isFollowed ? app.s.followed : app.s.follow),
                                style: FilledButton.styleFrom(
                                  backgroundColor: isFollowed ? AppColors.teal : AppColors.accent,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_show.description.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        _show.description,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.5,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    Text(
                      '${app.s.episodes} (${_episodes.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
            if (_isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator(color: AppColors.accent)),
              )
            else if (_error != null)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.rss_feed_rounded, size: 48, color: AppColors.liveRed),
                      const SizedBox(height: 10),
                      Text(_error!),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _loadFeed,
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(app.s.retry),
                      ),
                    ],
                  ),
                ),
              )
            else if (_episodes.isEmpty)
              SliverFillRemaining(child: Center(child: Text(app.s.noEpisodes)))
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, idx) {
                      final ep = _episodes[idx];
                      final isPlaying = app.audio.currentId == ep.id && app.audio.isPlaying;
                      final savedSec = app.getEpisodeProgress(ep.id);
                      final done = app.isEpisodeCompleted(ep.id);
                      final durLabel = _formatDuration(ep.duration);
                      final isDownloaded = app.isEpisodeDownloaded(ep.id);
                      final isDownloading = app.downloads.isDownloading(ep.id);
                      final dlProgress = app.downloads.progressOf(ep.id);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            if (app.audio.currentId == ep.id) {
                              app.audio.togglePlayPause();
                            } else {
                              app.playEpisodeSmart(ep, startSeconds: done ? 0 : savedSec);
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: isPlaying
                                        ? AppColors.accent
                                        : AppColors.accent.withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                    color: isPlaying ? Colors.white : AppColors.accent,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ep.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                      ),
                                      if (ep.description.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          ep.description,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isDark
                                                ? AppColors.darkTextSecondary
                                                : AppColors.lightTextSecondary,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          if (durLabel.isNotEmpty) ...[
                                            const Icon(Icons.schedule_rounded, size: 13),
                                            const SizedBox(width: 4),
                                            Text(durLabel, style: const TextStyle(fontSize: 11.5)),
                                            const SizedBox(width: 10),
                                          ],
                                          if (isDownloaded) ...[
                                            const Icon(Icons.offline_pin_rounded,
                                                size: 14, color: AppColors.teal),
                                            const SizedBox(width: 4),
                                            Text(
                                              app.s.downloaded,
                                              style: const TextStyle(
                                                color: AppColors.teal,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                          ],
                                          if (done)
                                            Row(
                                              children: [
                                                const Icon(Icons.check_circle_rounded,
                                                    size: 14, color: AppColors.indigo),
                                                const SizedBox(width: 4),
                                                Text(
                                                  app.s.completed,
                                                  style: const TextStyle(
                                                    color: AppColors.indigo,
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                if (isDownloading)
                                  SizedBox(
                                    width: 36,
                                    height: 36,
                                    child: Center(
                                      child: SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          value: dlProgress > 0 ? dlProgress : null,
                                          strokeWidth: 2.5,
                                          color: AppColors.teal,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  IconButton(
                                    tooltip: isDownloaded ? app.s.delete : app.s.download,
                                    icon: Icon(
                                      isDownloaded
                                          ? Icons.delete_outline_rounded
                                          : Icons.download_for_offline_outlined,
                                      color: isDownloaded ? AppColors.liveRed : AppColors.teal,
                                    ),
                                    onPressed: () async {
                                      if (isDownloaded) {
                                        await app.deleteDownloadedEpisode(ep.id);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(app.s.downloadDeleted)),
                                          );
                                        }
                                      } else {
                                        try {
                                          await app.downloadEpisode(ep);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text(app.s.offlineReady)),
                                            );
                                          }
                                        } catch (_) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(app.s.downloadFailed),
                                                backgroundColor: AppColors.liveRed,
                                              ),
                                            );
                                          }
                                        }
                                      }
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: _episodes.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

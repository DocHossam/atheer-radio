import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/media_models.dart';
import '../providers/app_provider.dart';
import '../widgets/media_artwork.dart';
import '../widgets/ui_kit.dart';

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
    final tint = AppColors.categoryAccent(_show.genre);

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
        color: tint,
        onRefresh: _loadFeed,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      tint.withValues(alpha: isDark ? 0.22 : 0.12),
                      isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(
                    color: tint.withValues(alpha: isDark ? 0.35 : 0.22),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: tint.withValues(alpha: 0.28),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: MediaArtwork(
                            imageUrl: _show.artworkUrl,
                            fallbackLabel: _show.title,
                            size: 112,
                            borderRadius: 20,
                            category: _show.genre,
                            fallbackIcon: Icons.podcasts_rounded,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MetaPill(label: app.s.categoryLabel(_show.genre), color: tint),
                              const SizedBox(height: 8),
                              Text(
                                _show.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                              if (_show.author.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  _show.author,
                                  style: TextStyle(
                                    color: tint,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: () => app.togglePodcastFollow(_show),
                                icon: Icon(
                                  isFollowed ? Icons.check_rounded : Icons.add_rounded,
                                  size: 18,
                                ),
                                label: Text(isFollowed ? app.s.followed : app.s.follow),
                                style: FilledButton.styleFrom(
                                  backgroundColor: isFollowed ? AppColors.teal : AppColors.accent,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppRadii.md),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_show.description.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        _show.description,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.55,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: AtheerSectionHeader(
                title: app.s.episodes,
                accentColor: tint,
                badgeText: '${_episodes.length}',
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              ),
            ),
            if (_isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator(color: AppColors.accent)),
              )
            else if (_error != null)
              SliverFillRemaining(
                child: AtheerEmptyState(
                  icon: Icons.rss_feed_rounded,
                  title: _error!,
                  color: AppColors.liveRed,
                  actionLabel: app.s.retry,
                  onAction: _loadFeed,
                ),
              )
            else if (_episodes.isEmpty)
              SliverFillRemaining(
                child: AtheerEmptyState(
                  icon: Icons.podcasts_rounded,
                  title: app.s.noEpisodes,
                  color: tint,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 108),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, idx) {
                      final ep = _episodes[idx];
                      final isCurrent = app.audio.currentId == ep.id;
                      final isPlaying = isCurrent && app.audio.isPlaying;
                      final savedSec = app.getEpisodeProgress(ep.id);
                      final done = app.isEpisodeCompleted(ep.id);
                      final durLabel = _formatDuration(ep.duration);
                      final isDownloaded = app.isEpisodeDownloaded(ep.id);
                      final isDownloading = app.downloads.isDownloading(ep.id);
                      final dlProgress = app.downloads.progressOf(ep.id);
                      final epRatio = (!done && savedSec > 0 && ep.duration.inSeconds > 0)
                          ? (savedSec / ep.duration.inSeconds).clamp(0.0, 1.0)
                          : 0.0;

                      return PressScale(
                        onTap: () {
                          if (isCurrent) {
                            app.audio.togglePlayPause();
                          } else {
                            app.playEpisodeSmart(ep, startSeconds: done ? 0 : savedSec);
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                            border: Border.all(
                              color: isCurrent
                                  ? tint.withValues(alpha: 0.7)
                                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                              width: isCurrent ? 1.5 : 1,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        gradient: isPlaying
                                            ? LinearGradient(
                                                colors: AppColors.categoryGradient(_show.genre),
                                              )
                                            : null,
                                        color: isPlaying ? null : tint.withValues(alpha: 0.14),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                        color: isPlaying ? Colors.white : tint,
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
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.8,
                                              color: isCurrent ? tint : null,
                                            ),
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
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 4,
                                            crossAxisAlignment: WrapCrossAlignment.center,
                                            children: [
                                              if (durLabel.isNotEmpty)
                                                Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.schedule_rounded,
                                                      size: 13,
                                                      color: isDark
                                                          ? AppColors.darkTextSecondary
                                                          : AppColors.lightTextSecondary,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      durLabel,
                                                      style: const TextStyle(
                                                        fontSize: 11.2,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              if (isDownloaded)
                                                MetaPill(
                                                  label: app.s.downloaded,
                                                  color: AppColors.teal,
                                                ),
                                              if (done)
                                                MetaPill(
                                                  label: app.s.completed,
                                                  color: AppColors.indigo,
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 4),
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
                              if (epRatio > 0)
                                LinearProgressIndicator(
                                  value: epRatio,
                                  minHeight: 3,
                                  backgroundColor: Colors.transparent,
                                  valueColor: AlwaysStoppedAnimation<Color>(tint),
                                ),
                            ],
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

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../data/seed_data.dart';
import '../providers/app_provider.dart';
import '../widgets/add_media_sheet.dart';
import '../widgets/media_artwork.dart';
import '../widgets/ui_kit.dart';
import 'podcast_detail_screen.dart';

class PodcastsScreen extends StatefulWidget {
  const PodcastsScreen({super.key});

  @override
  State<PodcastsScreen> createState() => _PodcastsScreenState();
}

class _PodcastsScreenState extends State<PodcastsScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allPodcasts = app.allPodcasts;

    final baseList = app.hasSearchedPodcasts ? app.searchedPodcasts : allPodcasts;
    final shows = baseList.where((p) {
      if (app.hasSearchedPodcasts || _selectedCategory == 'all') return true;
      return p.genre == _selectedCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(app.s.navPodcasts),
            const SizedBox(width: 8),
            MetaPill(label: '${shows.length}', color: AppColors.indigo),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => AddMediaSheet.show(context, initialTab: 3),
            icon: const Icon(Icons.rss_feed_rounded, size: 18),
            label: Text(app.s.addRss, style: const TextStyle(fontWeight: FontWeight.w800)),
            style: TextButton.styleFrom(foregroundColor: AppColors.accent),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              onSubmitted: (q) => app.searchPodcasts(q),
              decoration: InputDecoration(
                hintText: app.s.searchPodcastHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_searchCtrl.text.isNotEmpty || app.hasSearchedPodcasts)
                      IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          app.searchPodcasts('');
                        },
                      ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_rounded, color: AppColors.accent),
                      onPressed: () => app.searchPodcasts(_searchCtrl.text),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (!app.hasSearchedPodcasts) ...[
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: SeedData.podcastCategories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final cat = SeedData.podcastCategories[i];
                  final selected = _selectedCategory == cat;
                  final count = cat == 'all'
                      ? allPodcasts.length
                      : allPodcasts.where((p) => p.genre == cat).length;
                  return AtheerCategoryChip(
                    label: app.s.categoryLabel(cat),
                    icon: AppColors.categoryIcon(cat),
                    selected: selected,
                    activeColor: cat == 'all' ? AppColors.indigo : AppColors.categoryAccent(cat),
                    count: count,
                    onTap: () => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
          Expanded(
            child: app.isSearchingPodcasts
                ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                : app.podcastSearchError != null
                    ? AtheerEmptyState(
                        icon: Icons.rss_feed_rounded,
                        title: app.podcastSearchError!,
                        color: AppColors.liveRed,
                        actionLabel: app.s.retry,
                        onAction: () => app.searchPodcasts(_searchCtrl.text),
                      )
                    : shows.isEmpty
                        ? AtheerEmptyState(
                            icon: Icons.podcasts_rounded,
                            title: app.s.noResults,
                            subtitle: app.s.noResultsHint,
                            color: AppColors.indigo,
                            actionLabel: app.s.clearFilters,
                            onAction: () {
                              _searchCtrl.clear();
                              setState(() => _selectedCategory = 'all');
                              app.searchPodcasts('');
                            },
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              16,
                              4,
                              16,
                              AppSpacing.bottomPlayerClearance,
                            ),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.76,
                            ),
                            itemCount: shows.length,
                            itemBuilder: (context, i) {
                              final pod = shows[i];
                              final followed = app.isPodcastFollowed(pod.id);
                              final tint = AppColors.categoryAccent(pod.genre);
                              return PressScale(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PodcastDetailScreen(show: pod),
                                  ),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                                    borderRadius: BorderRadius.circular(AppRadii.lg),
                                    border: Border.all(
                                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Stack(
                                          children: [
                                            Center(
                                              child: MediaArtwork(
                                                imageUrl: pod.artworkUrl,
                                                fallbackLabel: pod.title,
                                                size: 142,
                                                borderRadius: 15,
                                                category: pod.genre,
                                                fallbackIcon: Icons.podcasts_rounded,
                                              ),
                                            ),
                                            Positioned(
                                              left: 6,
                                              bottom: 6,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 7,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.black.withValues(alpha: 0.65),
                                                  borderRadius:
                                                      BorderRadius.circular(AppRadii.pill),
                                                ),
                                                child: Text(
                                                  app.s.categoryLabel(pod.genre),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (followed)
                                              Positioned(
                                                right: 6,
                                                top: 6,
                                                child: Container(
                                                  padding: const EdgeInsets.all(5),
                                                  decoration: const BoxDecoration(
                                                    color: AppColors.teal,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.bookmark_rounded,
                                                    size: 13,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        pod.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                          height: 1.25,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        pod.author,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: tint,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

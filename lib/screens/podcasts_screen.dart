import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../data/seed_data.dart';
import '../providers/app_provider.dart';
import '../widgets/add_media_sheet.dart';
import '../widgets/media_artwork.dart';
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

    final baseList = app.hasSearchedPodcasts ? app.searchedPodcasts : app.allPodcasts;
    final shows = baseList.where((p) {
      if (app.hasSearchedPodcasts || _selectedCategory == 'all') return true;
      return p.genre == _selectedCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(app.s.navPodcasts),
        actions: [
          TextButton.icon(
            onPressed: () => AddMediaSheet.show(context, initialTab: 3),
            icon: const Icon(Icons.rss_feed_rounded, size: 18),
            label: Text(app.s.addRss, style: const TextStyle(fontWeight: FontWeight.w700)),
            style: TextButton.styleFrom(foregroundColor: AppColors.accent),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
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
              height: 42,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: SeedData.podcastCategories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final cat = SeedData.podcastCategories[i];
                  final selected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(app.s.categoryLabel(cat)),
                    selected: selected,
                    labelStyle: TextStyle(color: selected ? Colors.white : null, fontSize: 12),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
          ],
          Expanded(
            child: app.isSearchingPodcasts
                ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                : app.podcastSearchError != null
                    ? Center(child: Text(app.podcastSearchError!))
                    : shows.isEmpty
                        ? Center(child: Text(app.s.noResults))
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.78,
                            ),
                            itemCount: shows.length,
                            itemBuilder: (context, i) {
                              final pod = shows[i];
                              final followed = app.isPodcastFollowed(pod.id);
                              return Card(
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PodcastDetailScreen(show: pod),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Center(
                                            child: MediaArtwork(
                                              imageUrl: pod.artworkUrl,
                                              fallbackLabel: pod.title,
                                              size: 136,
                                              borderRadius: 16,
                                              fallbackIcon: Icons.podcasts_rounded,
                                            ),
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
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                pod.author,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: isDark
                                                      ? AppColors.darkTextSecondary
                                                      : AppColors.lightTextSecondary,
                                                ),
                                              ),
                                            ),
                                            if (followed)
                                              const Icon(
                                                Icons.bookmark_rounded,
                                                size: 16,
                                                color: AppColors.teal,
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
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

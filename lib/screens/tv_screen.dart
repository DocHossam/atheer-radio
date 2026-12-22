import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../data/seed_data.dart';
import '../providers/app_provider.dart';
import '../widgets/add_media_sheet.dart';
import '../widgets/media_artwork.dart';
import '../widgets/ui_kit.dart';
import 'tv_player_screen.dart';

class TvScreen extends StatefulWidget {
  const TvScreen({super.key});

  @override
  State<TvScreen> createState() => _TvScreenState();
}

class _TvScreenState extends State<TvScreen> {
  String _selectedCategory = 'all';

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allChannels = app.allTvChannels;

    final channels = allChannels.where((ch) {
      if (_selectedCategory == 'all') return true;
      return ch.category == _selectedCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(app.s.navTv),
            const SizedBox(width: 8),
            MetaPill(label: '${channels.length}', color: AppColors.liveRed),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => AddMediaSheet.show(context, initialTab: 2),
            icon: const Icon(Icons.playlist_add_rounded, size: 19),
            label: Text(app.s.importM3u, style: const TextStyle(fontWeight: FontWeight.w800)),
            style: TextButton.styleFrom(foregroundColor: AppColors.teal),
          ),
          IconButton(
            onPressed: () => AddMediaSheet.show(context, initialTab: 1),
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: app.s.addChannel,
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: SeedData.tvCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final cat = SeedData.tvCategories[i];
                final selected = _selectedCategory == cat;
                final count = cat == 'all'
                    ? allChannels.length
                    : allChannels.where((c) => c.category == cat).length;
                return AtheerCategoryChip(
                  label: app.s.categoryLabel(cat),
                  icon: AppColors.categoryIcon(cat),
                  selected: selected,
                  activeColor: cat == 'all' ? AppColors.liveRed : AppColors.categoryAccent(cat),
                  count: count,
                  onTap: () => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: channels.isEmpty
                ? AtheerEmptyState(
                    icon: Icons.live_tv_rounded,
                    title: app.s.noResults,
                    subtitle: app.s.noResultsHint,
                    color: AppColors.liveRed,
                    actionLabel: app.s.clearFilters,
                    onAction: () => setState(() => _selectedCategory = 'all'),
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
                      childAspectRatio: 0.96,
                    ),
                    itemCount: channels.length,
                    itemBuilder: (context, idx) {
                      final ch = channels[idx];
                      final isFav = app.isTvFavorite(ch.id);
                      final grad = AppColors.categoryGradient(ch.category);

                      return PressScale(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => TvPlayerScreen(channel: ch)),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                            border: Border.all(
                              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 96,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: grad,
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    Positioned(
                                      top: -18,
                                      right: -18,
                                      child: Container(
                                        width: 72,
                                        height: 72,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white.withValues(alpha: 0.14),
                                        ),
                                      ),
                                    ),
                                    Center(
                                      child: MediaArtwork(
                                        imageUrl: ch.logoUrl,
                                        fallbackLabel: ch.name,
                                        size: 52,
                                        borderRadius: 14,
                                        category: ch.category,
                                        fallbackIcon: Icons.live_tv_rounded,
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: LiveBadge(label: app.s.live, solid: true, fontSize: 9),
                                    ),
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: Material(
                                        color: Colors.black.withValues(alpha: 0.38),
                                        shape: const CircleBorder(),
                                        child: InkWell(
                                          customBorder: const CircleBorder(),
                                          onTap: () => app.toggleTvFavorite(ch.id),
                                          child: Padding(
                                            padding: const EdgeInsets.all(6),
                                            child: Icon(
                                              isFav
                                                  ? Icons.favorite_rounded
                                                  : Icons.favorite_border_rounded,
                                              color: isFav ? AppColors.liveRed : Colors.white,
                                              size: 16,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ch.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13.2,
                                          height: 1.25,
                                        ),
                                      ),
                                      const Spacer(),
                                      Row(
                                        children: [
                                          MetaPill(
                                            label: ch.quality,
                                            color: AppColors.indigo,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              app.s.countryLabel(ch.countryCode),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: isDark
                                                    ? AppColors.darkTextSecondary
                                                    : AppColors.lightTextSecondary,
                                              ),
                                            ),
                                          ),
                                          if (ch.isCustom)
                                            InkWell(
                                              onTap: () => app.removeCustomTvChannel(ch.id),
                                              child: const Icon(
                                                Icons.delete_outline_rounded,
                                                size: 18,
                                                color: AppColors.liveRed,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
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

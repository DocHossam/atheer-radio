import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../data/seed_data.dart';
import '../providers/app_provider.dart';
import '../widgets/add_media_sheet.dart';
import '../widgets/media_artwork.dart';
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

    final channels = app.allTvChannels.where((ch) {
      if (_selectedCategory == 'all') return true;
      return ch.category == _selectedCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(app.s.navTv),
        actions: [
          TextButton.icon(
            onPressed: () => AddMediaSheet.show(context, initialTab: 2),
            icon: const Icon(Icons.playlist_add_rounded, size: 19),
            label: Text(app.s.importM3u, style: const TextStyle(fontWeight: FontWeight.w700)),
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
                return ChoiceChip(
                  label: Text(app.s.categoryLabel(cat)),
                  selected: selected,
                  labelStyle: TextStyle(color: selected ? Colors.white : null, fontSize: 12),
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: channels.isEmpty
                ? Center(child: Text(app.s.noResults))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.05,
                    ),
                    itemCount: channels.length,
                    itemBuilder: (context, idx) {
                      final ch = channels[idx];
                      final isFav = app.isTvFavorite(ch.id);
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => TvPlayerScreen(channel: ch)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    MediaArtwork(
                                      imageUrl: ch.logoUrl,
                                      fallbackLabel: ch.name,
                                      size: 52,
                                      borderRadius: 14,
                                      fallbackIcon: Icons.live_tv_rounded,
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () => app.toggleTvFavorite(ch.id),
                                      icon: Icon(
                                        isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                        color: isFav ? AppColors.liveRed : null,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  ch.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.liveRed.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        app.s.live,
                                        style: const TextStyle(
                                          color: AppColors.liveRed,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        ch.quality,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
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
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

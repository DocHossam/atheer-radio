import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../widgets/add_media_sheet.dart';
import '../widgets/equalizer_bars.dart';
import '../widgets/media_artwork.dart';
import 'global_search_screen.dart';
import 'podcast_detail_screen.dart';
import 'tv_player_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favRadios = app.favoriteRadios;
    final featuredRadios = app.allRadios.take(10).toList();
    final tvChannels = app.allTvChannels.take(8).toList();
    final podcasts = app.allPodcasts;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.accent, Color(0xFFFF4D6D)],
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.s.appName,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19, height: 1.1),
                  ),
                  Text(
                    app.s.appTagline,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GlobalSearchScreen()),
              ),
              icon: const Icon(Icons.search_rounded),
              tooltip: app.s.globalSearch,
            ),
            TextButton.icon(
              onPressed: () => app.toggleLanguage(),
              icon: const Icon(Icons.language_rounded, size: 18),
              label: Text(
                app.isArabic ? 'EN' : 'عربي',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              style: TextButton.styleFrom(foregroundColor: AppColors.accent),
            ),
            IconButton(
              onPressed: () => AddMediaSheet.show(context),
              icon: const Icon(Icons.add_circle_outline_rounded),
              tooltip: app.s.quickAdd,
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: _HeroBanner(app: app),
          ),
        ),
        if (favRadios.isNotEmpty) ...[
          _sectionHeader(context, app.s.favorites, onSeeAll: () => app.setNavIndex(4), seeAllText: app.s.seeAll),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 146,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: favRadios.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final st = favRadios[i];
                  final active = app.audio.currentId == st.id && app.audio.isPlaying;
                  return SizedBox(
                    width: 112,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => app.audio.playRadio(st),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              MediaArtwork(
                                imageUrl: st.logoUrl,
                                fallbackLabel: st.name,
                                size: 102,
                                borderRadius: 18,
                                fallbackIcon: Icons.radio_rounded,
                              ),
                              if (active)
                                Positioned(
                                  right: 8,
                                  bottom: 8,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.7),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const EqualizerBars(isPlaying: true, height: 12, barCount: 3),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            st.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
        _sectionHeader(context, app.s.topRadio, onSeeAll: () => app.setNavIndex(1), seeAllText: app.s.seeAll),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final st = featuredRadios[i];
                final isCurrent = app.audio.currentId == st.id;
                final isPlaying = isCurrent && app.audio.isPlaying;
                final isFav = app.isRadioFavorite(st.id);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isCurrent ? AppColors.accent : Theme.of(context).dividerColor,
                      width: isCurrent ? 1.5 : 1,
                    ),
                  ),
                  child: ListTile(
                    onTap: () => isCurrent ? app.audio.togglePlayPause() : app.audio.playRadio(st),
                    leading: MediaArtwork(
                      imageUrl: st.logoUrl,
                      fallbackLabel: st.name,
                      size: 48,
                      borderRadius: 12,
                    ),
                    title: Text(
                      st.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: isCurrent ? AppColors.accent : null,
                      ),
                    ),
                    subtitle: Text(
                      '${app.s.categoryLabel(st.category)} • ${app.s.countryLabel(st.countryCode)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isPlaying) const EqualizerBars(isPlaying: true, height: 16, barCount: 3),
                        IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: isFav ? AppColors.liveRed : null,
                            size: 20,
                          ),
                          onPressed: () => app.toggleRadioFavorite(st),
                        ),
                      ],
                    ),
                  ),
                );
              },
              childCount: featuredRadios.length > 5 ? 5 : featuredRadios.length,
            ),
          ),
        ),
        _sectionHeader(context, app.s.liveTv, onSeeAll: () => app.setNavIndex(2), seeAllText: app.s.seeAll),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 150,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: tvChannels.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final ch = tvChannels[i];
                return SizedBox(
                  width: 170,
                  child: Card(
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
                              children: [
                                MediaArtwork(
                                  imageUrl: ch.logoUrl,
                                  fallbackLabel: ch.name,
                                  size: 46,
                                  borderRadius: 12,
                                  fallbackIcon: Icons.live_tv_rounded,
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.liveRed.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    app.s.live,
                                    style: const TextStyle(
                                      color: AppColors.liveRed,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              ch.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${app.s.categoryLabel(ch.category)} • ${ch.quality}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        _sectionHeader(context, app.s.trendingPodcasts, onSeeAll: () => app.setNavIndex(3), seeAllText: app.s.seeAll),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 186,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: podcasts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final pod = podcasts[i];
                return SizedBox(
                  width: 130,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => PodcastDetailScreen(show: pod)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MediaArtwork(
                          imageUrl: pod.artworkUrl,
                          fallbackLabel: pod.title,
                          size: 126,
                          borderRadius: 18,
                          fallbackIcon: Icons.podcasts_rounded,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          pod.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                        ),
                        Text(
                          pod.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 110)),
      ],
    );
  }

  SliverToBoxAdapter _sectionHeader(
    BuildContext context,
    String title, {
    required VoidCallback onSeeAll,
    required String seeAllText,
  }) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 12, 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              child: Text(
                seeAllText,
                style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final AppProvider app;

  const _HeroBanner({required this.app});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFD63E6C), Color(0xFF4F46E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.32),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            app.s.goodEvening,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            app.s.heroSubtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  if (app.allRadios.isNotEmpty) {
                    app.audio.playRadio(app.allRadios.first);
                  }
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 20),
                label: Text(app.s.navRadio),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0F172A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => AddMediaSheet.show(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(app.s.quickAdd),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.65)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

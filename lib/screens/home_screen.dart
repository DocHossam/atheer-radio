import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../data/seed_data.dart';
import '../providers/app_provider.dart';
import '../widgets/add_media_sheet.dart';
import '../widgets/equalizer_bars.dart';
import '../widgets/media_artwork.dart';
import '../widgets/ui_kit.dart';
import 'alarm_screen.dart';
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
    final allRadios = app.allRadios;
    final featuredList = allRadios.where((r) => r.isFeatured).toList();
    final featuredRadios =
        (featuredList.isNotEmpty ? featuredList : allRadios).take(8).toList();
    final tvChannels = app.allTvChannels.take(8).toList();
    final podcasts = app.allPodcasts;
    final browseCats = SeedData.radioCategories.where((c) => c != 'all').toList();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          snap: true,
          titleSpacing: 16,
          title: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.accent, Color(0xFFFF4D6D)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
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
            _HeaderIconButton(
              icon: Icons.search_rounded,
              tooltip: app.s.globalSearch,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GlobalSearchScreen()),
              ),
            ),
            const SizedBox(width: 6),
            _HeaderPillButton(
              label: app.isArabic ? 'EN' : 'عربي',
              onTap: () => app.toggleLanguage(),
            ),
            const SizedBox(width: 6),
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AlarmScreen()),
              ),
              icon: Badge(
                isLabelVisible: app.nextEnabledAlarm != null,
                backgroundColor: AppColors.accent,
                child: const Icon(Icons.alarm_rounded),
              ),
              tooltip: app.s.alarmClock,
              visualDensity: VisualDensity.compact,
            ),
            IconButton(
              onPressed: () => AddMediaSheet.show(context),
              icon: const Icon(Icons.add_circle_outline_rounded),
              tooltip: app.s.quickAdd,
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 6),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: _HeroBanner(app: app, stationCount: allRadios.length),
          ),
        ),
        // Quick browse by category strip
        SliverToBoxAdapter(
          child: AtheerSectionHeader(
            title: app.s.exploreByCategory,
            accentColor: AppColors.teal,
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: browseCats.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final cat = browseCats[i];
                final count = allRadios.where((r) => r.category == cat).length;
                return AtheerCategoryChip(
                  label: app.s.categoryLabel(cat),
                  icon: AppColors.categoryIcon(cat),
                  selected: false,
                  activeColor: AppColors.categoryAccent(cat),
                  count: count > 0 ? count : null,
                  onTap: () => app.openRadioCategory(cat),
                );
              },
            ),
          ),
        ),
        if (favRadios.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: AtheerSectionHeader(
              title: app.s.favorites,
              accentColor: AppColors.liveRed,
              badgeText: '${favRadios.length}',
              actionLabel: app.s.seeAll,
              onAction: () => app.setNavIndex(4),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 152,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: favRadios.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final st = favRadios[i];
                  final active = app.audio.currentId == st.id && app.audio.isPlaying;
                  final tint = AppColors.categoryAccent(st.category);
                  return PressScale(
                    onTap: () => app.audio.playRadio(st),
                    child: SizedBox(
                      width: 112,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(19),
                              border: active
                                  ? Border.all(color: tint, width: 2)
                                  : null,
                              boxShadow: [
                                BoxShadow(
                                  color: tint.withValues(alpha: active ? 0.35 : 0.16),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                MediaArtwork(
                                  imageUrl: st.logoUrl,
                                  fallbackLabel: st.name,
                                  size: 108,
                                  borderRadius: 18,
                                  category: st.category,
                                  fallbackIcon: Icons.radio_rounded,
                                ),
                                if (active)
                                  Positioned(
                                    right: 8,
                                    bottom: 8,
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.72),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const EqualizerBars(
                                        isPlaying: true,
                                        height: 12,
                                        barCount: 3,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            st.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: active ? tint : null,
                            ),
                          ),
                          Text(
                            app.s.categoryLabel(st.category),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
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
        ],
        SliverToBoxAdapter(
          child: AtheerSectionHeader(
            title: app.s.topRadio,
            accentColor: AppColors.accent,
            badgeText: app.s.stationsCount(allRadios.length),
            actionLabel: app.s.seeAll,
            onAction: () => app.openRadioCategory('all'),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final st = featuredRadios[i];
                final isCurrent = app.audio.currentId == st.id;
                final isPlaying = isCurrent && app.audio.isPlaying;
                final isFav = app.isRadioFavorite(st.id);
                final tint = AppColors.categoryAccent(st.category);
                final langLabel = app.s.languageLabel(st.language);

                return PressScale(
                  onTap: () => isCurrent ? app.audio.togglePlayPause() : app.audio.playRadio(st),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: isCurrent
                          ? LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                tint.withValues(alpha: isDark ? 0.16 : 0.08),
                                isDark ? AppColors.darkSurface : AppColors.lightSurface,
                              ],
                            )
                          : null,
                      color: isCurrent
                          ? null
                          : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(
                        color: isCurrent
                            ? tint.withValues(alpha: 0.7)
                            : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        width: isCurrent ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        MediaArtwork(
                          imageUrl: st.logoUrl,
                          fallbackLabel: st.name,
                          size: 52,
                          borderRadius: 14,
                          category: st.category,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                st.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.8,
                                  color: isCurrent ? tint : null,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  MetaPill(label: app.s.categoryLabel(st.category), color: tint),
                                  Text(
                                    app.s.countryLabel(st.countryCode),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                  if (langLabel.isNotEmpty)
                                    MetaPill(label: langLabel, color: AppColors.indigo),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (isPlaying)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: EqualizerBars(
                              isPlaying: true,
                              color: tint,
                              height: 16,
                              barCount: 3,
                            ),
                          ),
                        IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: isFav
                                ? AppColors.liveRed
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                            size: 21,
                          ),
                          onPressed: () => app.toggleRadioFavorite(st),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                );
              },
              childCount: featuredRadios.length,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: AtheerSectionHeader(
            title: app.s.liveTv,
            accentColor: AppColors.liveRed,
            badgeText: app.s.channelsCount(app.allTvChannels.length),
            actionLabel: app.s.seeAll,
            onAction: () => app.setNavIndex(2),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 158,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: tvChannels.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final ch = tvChannels[i];
                final grad = AppColors.categoryGradient(ch.category);
                return PressScale(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TvPlayerScreen(channel: ch)),
                  ),
                  child: Container(
                    width: 178,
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
                          height: 82,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: grad,
                            ),
                          ),
                          padding: const EdgeInsets.all(10),
                          child: Stack(
                            children: [
                              Center(
                                child: MediaArtwork(
                                  imageUrl: ch.logoUrl,
                                  fallbackLabel: ch.name,
                                  size: 46,
                                  borderRadius: 12,
                                  category: ch.category,
                                  fallbackIcon: Icons.live_tv_rounded,
                                  showBorder: true,
                                ),
                              ),
                              Positioned(
                                top: 0,
                                left: 0,
                                child: LiveBadge(label: app.s.live, solid: true, fontSize: 9),
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    ch.quality,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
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
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                                ),
                                const Spacer(),
                                Text(
                                  '${app.s.categoryLabel(ch.category)} • ${app.s.countryLabel(ch.countryCode)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary,
                                  ),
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
        ),
        SliverToBoxAdapter(
          child: AtheerSectionHeader(
            title: app.s.trendingPodcasts,
            accentColor: AppColors.indigo,
            badgeText: app.s.showsCount(podcasts.length),
            actionLabel: app.s.seeAll,
            onAction: () => app.setNavIndex(3),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 196,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: podcasts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final pod = podcasts[i];
                final tint = AppColors.categoryAccent(pod.genre);
                return PressScale(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PodcastDetailScreen(show: pod)),
                  ),
                  child: SizedBox(
                    width: 136,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            MediaArtwork(
                              imageUrl: pod.artworkUrl,
                              fallbackLabel: pod.title,
                              size: 134,
                              borderRadius: 18,
                              category: pod.genre,
                              fallbackIcon: Icons.podcasts_rounded,
                            ),
                            Positioned(
                              left: 8,
                              bottom: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.62),
                                  borderRadius: BorderRadius.circular(AppRadii.pill),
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
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          pod.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.8),
                        ),
                        Text(
                          pod.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: tint,
                            fontWeight: FontWeight.w600,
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
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.bottomPlayerClearance)),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: Icon(icon, size: 20),
    );
  }
}

class _HeaderPillButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _HeaderPillButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.accent,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final AppProvider app;
  final int stationCount;

  const _HeroBanner({required this.app, required this.stationCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFD63E6C), Color(0xFF4F46E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.34),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Decorative broadcast rings
          Positioned(
            right: -46,
            top: -46,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.14), width: 16),
              ),
            ),
          ),
          Positioned(
            right: -12,
            bottom: -58,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF6EE7B7),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${app.s.stationsCount(stationCount)} • ${app.s.liveNowBadge}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  app.s.goodEvening,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  app.s.heroSubtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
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
                      label: Text(
                        app.s.quickPlay,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF0F172A),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => AddMediaSheet.show(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        app.s.quickAdd,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.7)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

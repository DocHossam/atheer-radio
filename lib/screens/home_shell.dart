import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../widgets/mini_player.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'podcasts_screen.dart';
import 'radio_screen.dart';
import 'tv_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pages = const [
      HomeScreen(),
      RadioScreen(),
      TvScreen(),
      PodcastsScreen(),
      LibraryScreen(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: app.currentNavIndex,
            children: pages,
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: MiniPlayerBar(),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: app.currentNavIndex,
          onDestinationSelected: app.setNavIndex,
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          indicatorColor: AppColors.accent.withValues(alpha: 0.18),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded, color: AppColors.accent),
              label: app.s.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.radio_outlined),
              selectedIcon: const Icon(Icons.radio_rounded, color: AppColors.accent),
              label: app.s.navRadio,
            ),
            NavigationDestination(
              icon: const Icon(Icons.live_tv_outlined),
              selectedIcon: const Icon(Icons.live_tv_rounded, color: AppColors.accent),
              label: app.s.navTv,
            ),
            NavigationDestination(
              icon: const Icon(Icons.podcasts_outlined),
              selectedIcon: const Icon(Icons.podcasts_rounded, color: AppColors.accent),
              label: app.s.navPodcasts,
            ),
            NavigationDestination(
              icon: const Icon(Icons.library_music_outlined),
              selectedIcon: const Icon(Icons.library_music_rounded, color: AppColors.accent),
              label: app.s.navLibrary,
            ),
          ],
        ),
      ),
    );
  }
}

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

    const pages = [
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
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: app.currentNavIndex,
          onDestinationSelected: app.setNavIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: app.s.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.radio_outlined),
              selectedIcon: const Icon(Icons.radio_rounded),
              label: app.s.navRadio,
            ),
            NavigationDestination(
              icon: const Icon(Icons.live_tv_outlined),
              selectedIcon: const Icon(Icons.live_tv_rounded),
              label: app.s.navTv,
            ),
            NavigationDestination(
              icon: const Icon(Icons.podcasts_outlined),
              selectedIcon: const Icon(Icons.podcasts_rounded),
              label: app.s.navPodcasts,
            ),
            NavigationDestination(
              icon: const Icon(Icons.library_music_outlined),
              selectedIcon: const Icon(Icons.library_music_rounded),
              label: app.s.navLibrary,
            ),
          ],
        ),
      ),
    );
  }
}

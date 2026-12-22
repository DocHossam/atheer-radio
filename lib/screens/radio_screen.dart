import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../data/seed_data.dart';
import '../models/media_models.dart';
import '../providers/app_provider.dart';
import '../widgets/add_media_sheet.dart';
import '../widgets/equalizer_bars.dart';
import '../widgets/media_artwork.dart';
import '../widgets/ui_kit.dart';

class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchCtrl = TextEditingController();
  String _selectedCountry = 'ALL';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.index == 1) {
        context.read<AppProvider>().ensureDirectoryLoaded();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _triggerDirectorySearch(AppProvider app) {
    app.loadRadioDirectory(
      query: _searchCtrl.text,
      countryCode: _selectedCountry,
      tag: app.selectedRadioCategory,
    );
  }

  void _clearFilters(AppProvider app) {
    _searchCtrl.clear();
    setState(() => _selectedCountry = 'ALL');
    app.setSelectedRadioCategory('all');
    if (_tabController.index == 1) {
      _triggerDirectorySearch(app);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedCategory = app.selectedRadioCategory;
    final allRadios = app.allRadios;

    final query = _searchCtrl.text.trim().toLowerCase();
    final filteredFeatured = allRadios.where((st) {
      if (selectedCategory != 'all' && st.category != selectedCategory) return false;
      if (_selectedCountry != 'ALL' && st.countryCode.toUpperCase() != _selectedCountry) {
        return false;
      }
      if (query.isNotEmpty) {
        return st.name.toLowerCase().contains(query) ||
            st.country.toLowerCase().contains(query) ||
            st.tags.toLowerCase().contains(query) ||
            st.language.toLowerCase().contains(query) ||
            app.s.categoryLabel(st.category).toLowerCase().contains(query);
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(app.s.navRadio),
            const SizedBox(width: 8),
            MetaPill(
              label: '${filteredFeatured.length}',
              color: AppColors.accent,
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => AddMediaSheet.show(context, initialTab: 0),
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: app.s.quickAdd,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              labelColor: Colors.white,
              unselectedLabelColor:
                  isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              dividerColor: Colors.transparent,
              tabs: [
                Tab(height: 36, text: app.s.featuredTab),
                Tab(height: 36, text: app.s.discoverTab),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (_tabController.index == 1) _triggerDirectorySearch(app);
              },
              decoration: InputDecoration(
                hintText: app.s.searchRadioHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_searchCtrl.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                          if (_tabController.index == 1) _triggerDirectorySearch(app);
                        },
                      ),
                    if (_tabController.index == 1)
                      IconButton(
                        icon: const Icon(Icons.travel_explore_rounded, color: AppColors.accent),
                        onPressed: () => _triggerDirectorySearch(app),
                      ),
                  ],
                ),
              ),
            ),
          ),
          // Category chips with icons and counts
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: SeedData.radioCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final cat = SeedData.radioCategories[i];
                final selected = selectedCategory == cat;
                final count = cat == 'all'
                    ? allRadios.length
                    : allRadios.where((s) => s.category == cat).length;
                return AtheerCategoryChip(
                  label: app.s.categoryLabel(cat),
                  icon: AppColors.categoryIcon(cat),
                  selected: selected,
                  activeColor: cat == 'all' ? AppColors.accent : AppColors.categoryAccent(cat),
                  count: _tabController.index == 0 ? count : null,
                  onTap: () {
                    app.setSelectedRadioCategory(cat);
                    if (_tabController.index == 1) _triggerDirectorySearch(app);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Country filter chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: SeedData.radioCountries.length,
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemBuilder: (context, i) {
                final code = SeedData.radioCountries[i];
                final selected = _selectedCountry == code;
                return AtheerCategoryChip(
                  label: app.s.countryLabel(code),
                  selected: selected,
                  activeColor: AppColors.teal,
                  onTap: () {
                    setState(() => _selectedCountry = code);
                    if (_tabController.index == 1) _triggerDirectorySearch(app);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildStationList(context, app, filteredFeatured, isDirectory: false),
                _buildDirectoryList(context, app),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectoryList(BuildContext context, AppProvider app) {
    if (app.isLoadingDirectory && app.directoryStations.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.accent));
    }
    if (app.directoryError != null && app.directoryStations.isEmpty) {
      return AtheerEmptyState(
        icon: Icons.wifi_off_rounded,
        title: app.directoryError!,
        color: AppColors.liveRed,
        actionLabel: app.s.retry,
        onAction: () => _triggerDirectorySearch(app),
      );
    }
    return _buildStationList(context, app, app.directoryStations, isDirectory: true);
  }

  Widget _buildStationList(
    BuildContext context,
    AppProvider app,
    List<RadioStation> stations, {
    required bool isDirectory,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (stations.isEmpty) {
      return AtheerEmptyState(
        icon: Icons.radio_rounded,
        title: app.s.noResults,
        subtitle: app.s.noResultsHint,
        color: AppColors.accent,
        actionLabel: app.s.clearFilters,
        onAction: () => _clearFilters(app),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, AppSpacing.bottomPlayerClearance),
      itemCount: stations.length + (isDirectory ? 1 : 0),
      itemBuilder: (context, idx) {
        if (isDirectory && idx == stations.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Center(
              child: app.isLoadingDirectory
                  ? const CircularProgressIndicator(color: AppColors.accent)
                  : OutlinedButton.icon(
                      onPressed: () => app.loadRadioDirectory(
                        query: _searchCtrl.text,
                        countryCode: _selectedCountry,
                        tag: app.selectedRadioCategory,
                        append: true,
                      ),
                      icon: const Icon(Icons.expand_more_rounded),
                      label: Text(app.s.loadMore),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        side: BorderSide(color: AppColors.accent.withValues(alpha: 0.5)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                      ),
                    ),
            ),
          );
        }
        final st = stations[idx];
        final isCurrent = app.audio.currentId == st.id;
        final isPlaying = isCurrent && app.audio.isPlaying;
        final isFav = app.isRadioFavorite(st.id);
        final tint = AppColors.categoryAccent(st.category);
        final langLabel = app.s.languageLabel(st.language);

        return PressScale(
          onTap: () => isCurrent ? app.audio.togglePlayPause() : app.audio.playRadio(st),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              gradient: isCurrent
                  ? LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        tint.withValues(alpha: isDark ? 0.17 : 0.09),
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
                    ? tint.withValues(alpha: 0.72)
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                width: isCurrent ? 1.5 : 1,
              ),
              boxShadow: isCurrent
                  ? [
                      BoxShadow(
                        color: tint.withValues(alpha: isDark ? 0.18 : 0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              st.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.8,
                                color: isCurrent ? tint : null,
                              ),
                            ),
                          ),
                          if (st.isCustom) ...[
                            const SizedBox(width: 6),
                            MetaPill(label: app.s.customBadge, color: AppColors.teal),
                          ],
                        ],
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          MetaPill(label: app.s.categoryLabel(st.category), color: tint),
                          Text(
                            st.country.isNotEmpty
                                ? app.s.countryLabel(st.countryCode)
                                : app.s.countryLabel('INT'),
                            style: TextStyle(
                              fontSize: 11.2,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                          if (langLabel.isNotEmpty)
                            MetaPill(label: langLabel, color: AppColors.indigo),
                          if (st.bitrate > 0)
                            Text(
                              '${st.bitrate}k',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                if (isPlaying)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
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
                  visualDensity: VisualDensity.compact,
                  onPressed: () => app.toggleRadioFavorite(st),
                ),
                if (st.isCustom)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 19,
                      color: AppColors.liveRed,
                    ),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => app.removeCustomRadio(st.id),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../data/seed_data.dart';
import '../models/media_models.dart';
import '../providers/app_provider.dart';
import '../widgets/add_media_sheet.dart';
import '../widgets/equalizer_bars.dart';
import '../widgets/media_artwork.dart';

class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'all';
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
      tag: _selectedCategory,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    final query = _searchCtrl.text.trim().toLowerCase();
    final filteredFeatured = app.allRadios.where((st) {
      if (_selectedCategory != 'all' && st.category != _selectedCategory) return false;
      if (_selectedCountry != 'ALL' && st.countryCode.toUpperCase() != _selectedCountry) return false;
      if (query.isNotEmpty) {
        return st.name.toLowerCase().contains(query) ||
            st.country.toLowerCase().contains(query) ||
            st.tags.toLowerCase().contains(query);
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(app.s.navRadio),
        actions: [
          IconButton(
            onPressed: () => AddMediaSheet.show(context, initialTab: 0),
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: app.s.quickAdd,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accent,
          labelColor: AppColors.accent,
          tabs: [
            Tab(text: app.s.featuredTab),
            Tab(text: app.s.discoverTab),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: SeedData.radioCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final cat = SeedData.radioCategories[i];
                final selected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(app.s.categoryLabel(cat)),
                  selected: selected,
                  labelStyle: TextStyle(color: selected ? Colors.white : null, fontSize: 12),
                  onSelected: (_) {
                    setState(() => _selectedCategory = cat);
                    if (_tabController.index == 1) _triggerDirectorySearch(app);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: SeedData.radioCountries.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final code = SeedData.radioCountries[i];
                final selected = _selectedCountry == code;
                return FilterChip(
                  label: Text(app.s.countryLabel(code)),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.teal,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : null,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) {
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
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 46, color: AppColors.liveRed),
              const SizedBox(height: 12),
              Text(app.directoryError!, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => _triggerDirectorySearch(app),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(app.s.retry),
              ),
            ],
          ),
        ),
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
    if (stations.isEmpty) {
      return Center(child: Text(app.s.noResults));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
      itemCount: stations.length + (isDirectory ? 1 : 0),
      itemBuilder: (context, idx) {
        if (isDirectory && idx == stations.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: app.isLoadingDirectory
                  ? const CircularProgressIndicator(color: AppColors.accent)
                  : OutlinedButton.icon(
                      onPressed: () => app.loadRadioDirectory(
                        query: _searchCtrl.text,
                        countryCode: _selectedCountry,
                        tag: _selectedCategory,
                        append: true,
                      ),
                      icon: const Icon(Icons.expand_more_rounded),
                      label: Text(app.s.loadMore),
                    ),
            ),
          );
        }
        final st = stations[idx];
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
              size: 50,
              borderRadius: 12,
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    st.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isCurrent ? AppColors.accent : null,
                    ),
                  ),
                ),
                if (st.isCustom)
                  Container(
                    margin: const EdgeInsets.only(left: 6, right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.teal.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      app.s.customBadge,
                      style: const TextStyle(
                        color: AppColors.teal,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            subtitle: Text(
              [
                app.s.categoryLabel(st.category),
                if (st.country.isNotEmpty) st.country else app.s.countryLabel(st.countryCode),
                if (st.bitrate > 0) '${st.bitrate}k',
              ].join(' • '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isPlaying)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: EqualizerBars(isPlaying: true, height: 16, barCount: 3),
                  ),
                IconButton(
                  icon: Icon(
                    isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: isFav ? AppColors.liveRed : null,
                  ),
                  onPressed: () => app.toggleRadioFavorite(st),
                ),
                if (st.isCustom)
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.liveRed),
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

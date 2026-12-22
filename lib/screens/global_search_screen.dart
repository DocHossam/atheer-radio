import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../widgets/media_artwork.dart';
import '../widgets/ui_kit.dart';
import 'podcast_detail_screen.dart';
import 'tv_player_screen.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _ctrl.text.trim().toLowerCase();

    final radios = q.isEmpty
        ? app.allRadios.take(8).toList()
        : app.allRadios
            .where((r) =>
                r.name.toLowerCase().contains(q) ||
                r.country.toLowerCase().contains(q) ||
                r.tags.toLowerCase().contains(q) ||
                r.language.toLowerCase().contains(q) ||
                app.s.categoryLabel(r.category).toLowerCase().contains(q))
            .toList();

    final tvs = q.isEmpty
        ? app.allTvChannels.take(4).toList()
        : app.allTvChannels
            .where((c) =>
                c.name.toLowerCase().contains(q) ||
                c.country.toLowerCase().contains(q) ||
                app.s.categoryLabel(c.category).toLowerCase().contains(q))
            .toList();

    final pods = q.isEmpty
        ? app.allPodcasts.take(4).toList()
        : app.allPodcasts
            .where((p) =>
                p.title.toLowerCase().contains(q) ||
                p.author.toLowerCase().contains(q) ||
                p.description.toLowerCase().contains(q))
            .toList();

    final hasNothing = radios.isEmpty && tvs.isEmpty && pods.isEmpty;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _ctrl,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: app.s.searchAllHint,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              fillColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _ctrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _ctrl.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
          ),
        ),
      ),
      body: hasNothing
          ? AtheerEmptyState(
              icon: Icons.search_off_rounded,
              title: app.s.noResults,
              subtitle: app.s.noResultsHint,
              color: AppColors.accent,
              actionLabel: app.s.clearFilters,
              onAction: () {
                _ctrl.clear();
                setState(() {});
              },
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
              children: [
                if (radios.isNotEmpty) ...[
                  AtheerSectionHeader(
                    title: app.s.navRadio,
                    icon: Icons.radio_rounded,
                    badgeText: '${radios.length}',
                    accentColor: AppColors.accent,
                    padding: const EdgeInsets.fromLTRB(0, 6, 0, 10),
                  ),
                  ...radios.map((st) {
                    final tint = AppColors.categoryAccent(st.category);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: MediaArtwork(
                          imageUrl: st.logoUrl,
                          fallbackLabel: st.name,
                          size: 46,
                          borderRadius: 12,
                          category: st.category,
                        ),
                        title: Text(
                          st.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Wrap(
                          spacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            MetaPill(label: app.s.categoryLabel(st.category), color: tint),
                            Text(
                              app.s.countryLabel(st.countryCode),
                              style: const TextStyle(fontSize: 11.5),
                            ),
                          ],
                        ),
                        trailing: Icon(Icons.play_arrow_rounded, color: tint),
                        onTap: () {
                          app.audio.playRadio(st);
                          Navigator.pop(context);
                        },
                      ),
                    );
                  }),
                ],
                if (tvs.isNotEmpty) ...[
                  AtheerSectionHeader(
                    title: app.s.navTv,
                    icon: Icons.live_tv_rounded,
                    badgeText: '${tvs.length}',
                    accentColor: AppColors.liveRed,
                    padding: const EdgeInsets.fromLTRB(0, 16, 0, 10),
                  ),
                  ...tvs.map((ch) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: MediaArtwork(
                            imageUrl: ch.logoUrl,
                            fallbackLabel: ch.name,
                            size: 46,
                            borderRadius: 12,
                            category: ch.category,
                            fallbackIcon: Icons.live_tv_rounded,
                          ),
                          title: Text(
                            ch.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${app.s.categoryLabel(ch.category)} • ${ch.quality}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: LiveBadge(label: app.s.live, fontSize: 9),
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => TvPlayerScreen(channel: ch)),
                          ),
                        ),
                      )),
                ],
                if (pods.isNotEmpty) ...[
                  AtheerSectionHeader(
                    title: app.s.navPodcasts,
                    icon: Icons.podcasts_rounded,
                    badgeText: '${pods.length}',
                    accentColor: AppColors.indigo,
                    padding: const EdgeInsets.fromLTRB(0, 16, 0, 10),
                  ),
                  ...pods.map((pod) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: MediaArtwork(
                            imageUrl: pod.artworkUrl,
                            fallbackLabel: pod.title,
                            size: 46,
                            borderRadius: 12,
                            category: pod.genre,
                            fallbackIcon: Icons.podcasts_rounded,
                          ),
                          title: Text(
                            pod.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(pod.author, style: const TextStyle(fontSize: 12)),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => PodcastDetailScreen(show: pod)),
                          ),
                        ),
                      )),
                ],
              ],
            ),
    );
  }
}

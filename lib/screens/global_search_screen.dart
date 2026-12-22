import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/app_provider.dart';
import '../widgets/media_artwork.dart';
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
    final q = _ctrl.text.trim().toLowerCase();

    final radios = q.isEmpty
        ? app.allRadios.take(6).toList()
        : app.allRadios
            .where((r) =>
                r.name.toLowerCase().contains(q) ||
                r.country.toLowerCase().contains(q) ||
                r.tags.toLowerCase().contains(q) ||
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
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: app.s.searchAllHint,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            suffixIcon: _ctrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _ctrl.clear();
                      setState(() {});
                    },
                  )
                : null,
          ),
        ),
      ),
      body: hasNothing
          ? Center(child: Text(app.s.noResults))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              children: [
                if (radios.isNotEmpty) ...[
                  _header(context, Icons.radio_rounded, app.s.navRadio),
                  ...radios.map((st) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: MediaArtwork(
                            imageUrl: st.logoUrl,
                            fallbackLabel: st.name,
                            size: 44,
                            borderRadius: 10,
                          ),
                          title: Text(st.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(app.s.categoryLabel(st.category), style: const TextStyle(fontSize: 12)),
                          trailing: const Icon(Icons.play_arrow_rounded, color: AppColors.accent),
                          onTap: () {
                            app.audio.playRadio(st);
                            Navigator.pop(context);
                          },
                        ),
                      )),
                  const SizedBox(height: 16),
                ],
                if (tvs.isNotEmpty) ...[
                  _header(context, Icons.live_tv_rounded, app.s.navTv),
                  ...tvs.map((ch) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: MediaArtwork(
                            imageUrl: ch.logoUrl,
                            fallbackLabel: ch.name,
                            size: 44,
                            borderRadius: 10,
                            fallbackIcon: Icons.live_tv_rounded,
                          ),
                          title: Text(ch.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text('${app.s.categoryLabel(ch.category)} • ${ch.quality}',
                              style: const TextStyle(fontSize: 12)),
                          trailing: const Icon(Icons.tv_rounded, color: AppColors.liveRed),
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => TvPlayerScreen(channel: ch)),
                          ),
                        ),
                      )),
                  const SizedBox(height: 16),
                ],
                if (pods.isNotEmpty) ...[
                  _header(context, Icons.podcasts_rounded, app.s.navPodcasts),
                  ...pods.map((pod) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: MediaArtwork(
                            imageUrl: pod.artworkUrl,
                            fallbackLabel: pod.title,
                            size: 44,
                            borderRadius: 10,
                            fallbackIcon: Icons.podcasts_rounded,
                          ),
                          title: Text(pod.title, maxLines: 1, overflow: TextOverflow.ellipsis),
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

  Widget _header(BuildContext context, IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.accent),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

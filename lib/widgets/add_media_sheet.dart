import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../data/seed_data.dart';
import '../models/media_models.dart';
import '../providers/app_provider.dart';

class AddMediaSheet extends StatefulWidget {
  final int initialTab;

  const AddMediaSheet({super.key, this.initialTab = 0});

  static Future<void> show(BuildContext context, {int initialTab = 0}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddMediaSheet(initialTab: initialTab),
    );
  }

  @override
  State<AddMediaSheet> createState() => _AddMediaSheetState();
}

class _AddMediaSheetState extends State<AddMediaSheet> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _isBusy = false;

  // Radio controllers
  final _radioFormKey = GlobalKey<FormState>();
  final _radioName = TextEditingController();
  final _radioUrl = TextEditingController();
  final _radioLogo = TextEditingController();
  String _radioCountry = 'EG';
  String _radioCategory = 'music';

  // TV controllers
  final _tvFormKey = GlobalKey<FormState>();
  final _tvName = TextEditingController();
  final _tvUrl = TextEditingController();
  final _tvLogo = TextEditingController();
  String _tvCountry = 'EG';
  String _tvCategory = 'news';

  // M3U controllers
  final _m3uUrl = TextEditingController();
  final _m3uText = TextEditingController();

  // Podcast controllers
  final _podFormKey = GlobalKey<FormState>();
  final _podRss = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _radioName.dispose();
    _radioUrl.dispose();
    _radioLogo.dispose();
    _tvName.dispose();
    _tvUrl.dispose();
    _tvLogo.dispose();
    _m3uUrl.dispose();
    _m3uText.dispose();
    _podRss.dispose();
    super.dispose();
  }

  String? _validateUrl(String? value, AppProvider app) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return app.s.requiredField;
    if (!v.startsWith('http://') && !v.startsWith('https://')) {
      return app.s.invalidUrl;
    }
    return null;
  }

  void _showMsg(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.liveRed : null,
      ),
    );
  }

  Future<void> _saveRadio(AppProvider app) async {
    if (!(_radioFormKey.currentState?.validate() ?? false)) return;
    final station = RadioStation(
      id: 'custom_r_${DateTime.now().millisecondsSinceEpoch}',
      name: _radioName.text.trim(),
      streamUrl: _radioUrl.text.trim(),
      logoUrl: _radioLogo.text.trim(),
      country: app.s.countryLabel(_radioCountry),
      countryCode: _radioCountry,
      category: _radioCategory,
      bitrate: 128,
      isCustom: true,
    );
    await app.addCustomRadio(station);
    if (!mounted) return;
    Navigator.pop(context);
    _showMsg(app.s.addedSuccessfully);
  }

  Future<void> _saveTv(AppProvider app) async {
    if (!(_tvFormKey.currentState?.validate() ?? false)) return;
    final channel = TvChannel(
      id: 'custom_tv_${DateTime.now().millisecondsSinceEpoch}',
      name: _tvName.text.trim(),
      streamUrl: _tvUrl.text.trim(),
      logoUrl: _tvLogo.text.trim(),
      country: app.s.countryLabel(_tvCountry),
      countryCode: _tvCountry,
      category: _tvCategory,
      quality: 'HD',
      isCustom: true,
    );
    await app.addCustomTvChannel(channel);
    if (!mounted) return;
    Navigator.pop(context);
    _showMsg(app.s.addedSuccessfully);
  }

  Future<void> _importM3u(AppProvider app) async {
    final url = _m3uUrl.text.trim();
    final raw = _m3uText.text.trim();
    if (url.isEmpty && raw.isEmpty) {
      _showMsg(app.s.requiredField, isError: true);
      return;
    }

    setState(() => _isBusy = true);
    try {
      List<TvChannel> parsed;
      if (url.isNotEmpty) {
        parsed = await app.api.fetchAndParseM3u(url);
      } else {
        parsed = app.api.parseM3uContent(raw);
      }

      if (parsed.isEmpty) {
        _showMsg(app.s.noM3uEntries, isError: true);
        return;
      }

      final count = await app.addCustomTvChannelsBulk(parsed);
      if (!mounted) return;
      Navigator.pop(context);
      _showMsg(app.s.importedCount(count));
    } catch (e) {
      _showMsg(app.s.streamError, isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _savePodcast(AppProvider app) async {
    if (!(_podFormKey.currentState?.validate() ?? false)) return;
    setState(() => _isBusy = true);
    try {
      await app.addCustomPodcastFromRss(_podRss.text.trim());
      if (!mounted) return;
      Navigator.pop(context);
      _showMsg(app.s.addedSuccessfully);
    } catch (_) {
      _showMsg(app.s.podcastFeedError, isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.78,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Icon(Icons.add_circle_rounded, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Text(
                    app.s.addMediaTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: AppColors.accent,
              labelColor: AppColors.accent,
              tabs: [
                Tab(text: app.s.tabRadio, icon: const Icon(Icons.radio_rounded, size: 18)),
                Tab(text: app.s.tabTv, icon: const Icon(Icons.live_tv_rounded, size: 18)),
                Tab(text: app.s.tabM3u, icon: const Icon(Icons.playlist_add_rounded, size: 18)),
                Tab(text: app.s.tabPodcast, icon: const Icon(Icons.podcasts_rounded, size: 18)),
              ],
            ),
            const Divider(height: 1),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildRadioForm(app),
                  _buildTvForm(app),
                  _buildM3uForm(app),
                  _buildPodcastForm(app),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioForm(AppProvider app) {
    return Form(
      key: _radioFormKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _radioName,
            decoration: InputDecoration(
              labelText: app.s.nameLabel,
              prefixIcon: const Icon(Icons.radio_rounded),
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? app.s.requiredField : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _radioUrl,
            keyboardType: TextInputType.url,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: app.s.streamUrlLabel,
              hintText: 'https://example.com/stream.mp3',
              prefixIcon: const Icon(Icons.link_rounded),
            ),
            validator: (v) => _validateUrl(v, app),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _radioLogo,
            keyboardType: TextInputType.url,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: app.s.logoUrlLabel,
              prefixIcon: const Icon(Icons.image_outlined),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _radioCategory,
                  decoration: InputDecoration(labelText: app.s.categoryLabelField),
                  items: SeedData.radioCategories
                      .where((c) => c != 'all')
                      .map((c) => DropdownMenuItem(value: c, child: Text(app.s.categoryLabel(c))))
                      .toList(),
                  onChanged: (v) => setState(() => _radioCategory = v ?? 'music'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _radioCountry,
                  decoration: InputDecoration(labelText: app.s.countryLabelField),
                  items: SeedData.radioCountries
                      .where((c) => c != 'ALL')
                      .map((c) => DropdownMenuItem(value: c, child: Text(app.s.countryLabel(c))))
                      .toList(),
                  onChanged: (v) => setState(() => _radioCountry = v ?? 'EG'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _isBusy ? null : () => _saveRadio(app),
            icon: const Icon(Icons.save_rounded),
            label: Text(app.s.save),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTvForm(AppProvider app) {
    return Form(
      key: _tvFormKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _tvName,
            decoration: InputDecoration(
              labelText: app.s.nameLabel,
              prefixIcon: const Icon(Icons.live_tv_rounded),
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? app.s.requiredField : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _tvUrl,
            keyboardType: TextInputType.url,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: app.s.streamUrlLabel,
              hintText: 'https://example.com/live/index.m3u8',
              prefixIcon: const Icon(Icons.link_rounded),
            ),
            validator: (v) => _validateUrl(v, app),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _tvLogo,
            keyboardType: TextInputType.url,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: app.s.logoUrlLabel,
              prefixIcon: const Icon(Icons.image_outlined),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _tvCategory,
                  decoration: InputDecoration(labelText: app.s.categoryLabelField),
                  items: SeedData.tvCategories
                      .where((c) => c != 'all')
                      .map((c) => DropdownMenuItem(value: c, child: Text(app.s.categoryLabel(c))))
                      .toList(),
                  onChanged: (v) => setState(() => _tvCategory = v ?? 'news'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _tvCountry,
                  decoration: InputDecoration(labelText: app.s.countryLabelField),
                  items: SeedData.radioCountries
                      .where((c) => c != 'ALL')
                      .map((c) => DropdownMenuItem(value: c, child: Text(app.s.countryLabel(c))))
                      .toList(),
                  onChanged: (v) => setState(() => _tvCountry = v ?? 'EG'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _isBusy ? null : () => _saveTv(app),
            icon: const Icon(Icons.save_rounded),
            label: Text(app.s.save),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildM3uForm(AppProvider app) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextFormField(
          controller: _m3uUrl,
          keyboardType: TextInputType.url,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: app.s.m3uUrlLabel,
            hintText: 'https://example.com/playlist.m3u',
            prefixIcon: const Icon(Icons.cloud_download_outlined),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _m3uText,
          maxLines: 6,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: app.s.m3uTextLabel,
            alignLabelWithHint: true,
            hintText: '#EXTM3U\n#EXTINF:-1,My Channel\nhttps://example.com/live.m3u8',
          ),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: _isBusy ? null : () => _importM3u(app),
          icon: _isBusy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.playlist_add_check_rounded),
          label: Text(app.s.importBtn),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ],
    );
  }

  Widget _buildPodcastForm(AppProvider app) {
    return Form(
      key: _podFormKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _podRss,
            keyboardType: TextInputType.url,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: app.s.rssUrlLabel,
              hintText: 'https://feeds.megaphone.fm/THM8632746273',
              prefixIcon: const Icon(Icons.rss_feed_rounded),
            ),
            validator: (v) => _validateUrl(v, app),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: _isBusy ? null : () => _savePodcast(app),
            icon: _isBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.add_rounded),
            label: Text(app.s.add),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }
}

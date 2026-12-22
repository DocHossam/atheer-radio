import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../core/app_theme.dart';
import '../models/media_models.dart';
import '../providers/app_provider.dart';
import '../widgets/media_artwork.dart';
import '../widgets/ui_kit.dart';

class TvPlayerScreen extends StatefulWidget {
  final TvChannel channel;

  const TvPlayerScreen({super.key, required this.channel});

  @override
  State<TvPlayerScreen> createState() => _TvPlayerScreenState();
}

class _TvPlayerScreenState extends State<TvPlayerScreen> {
  late TvChannel _currentChannel;
  VideoPlayerController? _controller;
  bool _isLoading = true;
  bool _hasError = false;
  bool _isMuted = false;
  bool _isFullscreen = false;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _currentChannel = widget.channel;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = context.read<AppProvider>();
      app.audio.pause();
      app.recordTvRecent(_currentChannel);
    });
    _initPlayer(_currentChannel.streamUrl);
  }

  Future<void> _initPlayer(String url) async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    final old = _controller;
    _controller = null;
    await old?.dispose();

    try {
      final ctrl = VideoPlayerController.networkUrl(
        Uri.parse(url),
        httpHeaders: const {'User-Agent': 'AtheerRadioApp/1.0 (Flutter; Android)'},
      );
      _controller = ctrl;
      await ctrl.initialize().timeout(const Duration(seconds: 15));
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      ctrl.setVolume(_isMuted ? 0 : 1);
      await ctrl.play();
      setState(() => _isLoading = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  void _switchChannel(TvChannel ch) {
    if (ch.id == _currentChannel.id) return;
    setState(() => _currentChannel = ch);
    context.read<AppProvider>().recordTvRecent(ch);
    _initPlayer(ch.streamUrl);
  }

  void _toggleFullscreen() {
    setState(() => _isFullscreen = !_isFullscreen);
    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFav = app.isTvFavorite(_currentChannel.id);
    final channels = app.allTvChannels;
    final tint = AppColors.categoryAccent(_currentChannel.category);

    final videoWidget = GestureDetector(
      onTap: () => setState(() => _showControls = !_showControls),
      child: Container(
        color: Colors.black,
        child: AspectRatio(
          aspectRatio: _isFullscreen ? MediaQuery.of(context).size.aspectRatio : 16 / 9,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (_controller != null && _controller!.value.isInitialized)
                Center(
                  child: AspectRatio(
                    aspectRatio: _controller!.value.aspectRatio > 0
                        ? _controller!.value.aspectRatio
                        : 16 / 9,
                    child: VideoPlayer(_controller!),
                  ),
                ),
              if (_isLoading)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: AppColors.accent),
                    const SizedBox(height: 12),
                    Text(
                      app.s.buffering,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              if (_hasError)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.tv_off_rounded, color: AppColors.liveRed, size: 42),
                      const SizedBox(height: 10),
                      Text(
                        app.s.streamError,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => _initPlayer(_currentChannel.streamUrl),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(app.s.retry),
                        style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
                      ),
                    ],
                  ),
                ),
              if (_showControls && !_isLoading)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black87, Colors.transparent],
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          color: Colors.white,
                          onPressed: () {
                            final c = _controller;
                            if (c == null || !c.value.isInitialized) return;
                            setState(() {
                              if (c.value.isPlaying) {
                                c.pause();
                              } else {
                                c.play();
                              }
                            });
                          },
                          icon: Icon(
                            (_controller?.value.isPlaying ?? false)
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                        ),
                        IconButton(
                          color: Colors.white,
                          onPressed: () {
                            setState(() => _isMuted = !_isMuted);
                            _controller?.setVolume(_isMuted ? 0 : 1);
                          },
                          icon: Icon(_isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
                        ),
                        const SizedBox(width: 4),
                        LiveBadge(label: app.s.live, solid: true, fontSize: 9.5),
                        const Spacer(),
                        IconButton(
                          color: Colors.white,
                          onPressed: _toggleFullscreen,
                          icon: Icon(
                            _isFullscreen ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (_isFullscreen) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: videoWidget),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentChannel.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            onPressed: () => app.toggleTvFavorite(_currentChannel.id),
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? AppColors.liveRed : null,
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          videoWidget,
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  tint.withValues(alpha: isDark ? 0.14 : 0.08),
                  isDark ? AppColors.darkSurface : AppColors.lightSurface,
                ],
              ),
              border: Border(
                bottom: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
            ),
            child: Row(
              children: [
                MediaArtwork(
                  imageUrl: _currentChannel.logoUrl,
                  fallbackLabel: _currentChannel.name,
                  size: 50,
                  borderRadius: 13,
                  category: _currentChannel.category,
                  fallbackIcon: Icons.live_tv_rounded,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentChannel.name,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          LiveBadge(label: app.s.live, fontSize: 9.5),
                          MetaPill(
                            label: app.s.categoryLabel(_currentChannel.category),
                            color: tint,
                          ),
                          MetaPill(label: _currentChannel.quality, color: AppColors.indigo),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          AtheerSectionHeader(
            title: app.s.channelList,
            accentColor: AppColors.liveRed,
            badgeText: '${channels.length}',
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              itemCount: channels.length,
              itemBuilder: (context, idx) {
                final ch = channels[idx];
                final active = ch.id == _currentChannel.id;
                final chTint = AppColors.categoryAccent(ch.category);
                return PressScale(
                  onTap: () => _switchChannel(ch),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(
                        color: active
                            ? chTint.withValues(alpha: 0.7)
                            : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        width: active ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        MediaArtwork(
                          imageUrl: ch.logoUrl,
                          fallbackLabel: ch.name,
                          size: 44,
                          borderRadius: 11,
                          category: ch.category,
                          fallbackIcon: Icons.tv_rounded,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ch.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: active ? chTint : null,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${app.s.categoryLabel(ch.category)} • ${app.s.countryLabel(ch.countryCode)}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (active)
                          LiveBadge(label: app.s.live, fontSize: 9.5)
                        else
                          Icon(
                            Icons.play_circle_outline_rounded,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                      ],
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

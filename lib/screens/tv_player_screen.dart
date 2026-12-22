import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../core/app_theme.dart';
import '../models/media_models.dart';
import '../providers/app_provider.dart';
import '../widgets/media_artwork.dart';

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
    final isFav = app.isTvFavorite(_currentChannel.id);
    final channels = app.allTvChannels;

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
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.liveRed,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            app.s.live,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Row(
              children: [
                MediaArtwork(
                  imageUrl: _currentChannel.logoUrl,
                  fallbackLabel: _currentChannel.name,
                  size: 48,
                  borderRadius: 12,
                  fallbackIcon: Icons.live_tv_rounded,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentChannel.name,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${app.s.categoryLabel(_currentChannel.category)} • ${_currentChannel.quality}',
                        style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(
              app.s.channelList,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: channels.length,
              itemBuilder: (context, idx) {
                final ch = channels[idx];
                final active = ch.id == _currentChannel.id;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: active ? AppColors.accent : Theme.of(context).dividerColor,
                      width: active ? 1.5 : 1,
                    ),
                  ),
                  child: ListTile(
                    onTap: () => _switchChannel(ch),
                    leading: MediaArtwork(
                      imageUrl: ch.logoUrl,
                      fallbackLabel: ch.name,
                      size: 42,
                      borderRadius: 10,
                      fallbackIcon: Icons.tv_rounded,
                    ),
                    title: Text(
                      ch.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: active ? AppColors.accent : null,
                      ),
                    ),
                    subtitle: Text(
                      app.s.categoryLabel(ch.category),
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: active
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.liveRed.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              app.s.live,
                              style: const TextStyle(
                                color: AppColors.liveRed,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                        : const Icon(Icons.play_circle_outline_rounded),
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

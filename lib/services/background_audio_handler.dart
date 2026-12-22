import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

/// Background audio handler integrating just_audio with Android media
/// notifications, lock screen controls, and Bluetooth/headset buttons.
class AtheerAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer player = AudioPlayer();
  MediaItem? _currentMediaItem;

  AtheerAudioHandler() {
    player.playbackEventStream.map(_transformEvent).pipe(playbackState);
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.rewind,
        if (player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
        MediaControl.fastForward,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[player.processingState]!,
      playing: player.playing,
      updatePosition: player.position,
      bufferedPosition: player.bufferedPosition,
      speed: player.speed,
      queueIndex: event.currentIndex,
    );
  }

  Future<void> setNowPlayingMetadata({
    required String id,
    required String title,
    required String subtitle,
    String artworkUrl = '',
    Duration? duration,
  }) async {
    final item = MediaItem(
      id: id,
      title: title,
      artist: subtitle,
      displaySubtitle: subtitle,
      duration: duration,
      artUri: artworkUrl.startsWith('http') ? Uri.tryParse(artworkUrl) : null,
    );
    _currentMediaItem = item;
    mediaItem.add(item);
  }

  /// Updates the notification/lock-screen subtitle (e.g. live MB + kbps)
  /// without replacing artwork or duration.
  Future<void> updateNowPlayingSubtitle(String subtitle) async {
    final current = _currentMediaItem;
    if (current == null) return;
    if (current.artist == subtitle && current.displaySubtitle == subtitle) return;
    final updated = current.copyWith(
      artist: subtitle,
      displaySubtitle: subtitle,
    );
    _currentMediaItem = updated;
    mediaItem.add(updated);
  }

  @override
  Future<void> play() => player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> stop() async {
    _currentMediaItem = null;
    await player.stop();
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> rewind() async {
    final target = player.position - const Duration(seconds: 15);
    await player.seek(target < Duration.zero ? Duration.zero : target);
  }

  @override
  Future<void> fastForward() async {
    var target = player.position + const Duration(seconds: 30);
    final dur = player.duration;
    if (dur != null && target > dur) target = dur;
    await player.seek(target);
  }
}

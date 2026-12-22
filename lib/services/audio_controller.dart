import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/media_models.dart';
import 'background_audio_handler.dart';

class AudioController extends ChangeNotifier {
  final AtheerAudioHandler? _handler;
  late final AudioPlayer _player;

  RadioStation? _currentRadio;
  PodcastEpisode? _currentEpisode;
  bool _isBuffering = false;
  bool _isPlaying = false;
  bool _hasError = false;
  String _errorMessage = '';
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _speed = 1.0;

  // Sleep timer
  Timer? _sleepTimer;
  Timer? _sleepCountdown;
  Duration? _sleepRemaining;

  // Callbacks
  void Function(PodcastEpisode episode, int positionSeconds, bool completed)? onEpisodeProgress;
  void Function(RadioStation station)? onRadioPlayed;
  void Function(PodcastEpisode episode)? onEpisodePlayed;

  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;
  int _lastSavedSec = -1;

  RadioStation? get currentRadio => _currentRadio;
  PodcastEpisode? get currentEpisode => _currentEpisode;
  bool get hasActiveMedia => _currentRadio != null || _currentEpisode != null;
  bool get isLiveRadio => _currentRadio != null;
  bool get isPodcast => _currentEpisode != null;
  bool get isBuffering => _isBuffering;
  bool get isPlaying => _isPlaying;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;
  Duration get position => _position;
  Duration get duration => _duration;
  double get speed => _speed;
  Duration? get sleepRemaining => _sleepRemaining;

  String get currentTitle => _currentRadio?.name ?? _currentEpisode?.title ?? '';
  String get currentSubtitle => _currentRadio != null
      ? (_currentRadio!.country.isNotEmpty ? _currentRadio!.country : 'Live Radio')
      : (_currentEpisode?.podcastTitle ?? '');
  String get currentArtwork => _currentRadio?.logoUrl ?? _currentEpisode?.podcastArtwork ?? '';
  String get currentId => _currentRadio?.id ?? _currentEpisode?.id ?? '';

  AudioController({AtheerAudioHandler? handler}) : _handler = handler {
    _player = handler?.player ?? AudioPlayer();

    _playerStateSub = _player.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isBuffering = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;

      if (state.processingState == ProcessingState.completed && _currentEpisode != null) {
        onEpisodeProgress?.call(_currentEpisode!, _duration.inSeconds, true);
      }
      notifyListeners();
    });

    _posSub = _player.positionStream.listen((pos) {
      _position = pos;
      if (_currentEpisode != null && (pos.inSeconds - _lastSavedSec).abs() >= 5) {
        _lastSavedSec = pos.inSeconds;
        final completed = _duration.inSeconds > 0 && pos.inSeconds >= _duration.inSeconds - 10;
        onEpisodeProgress?.call(_currentEpisode!, pos.inSeconds, completed);
      }
      notifyListeners();
    });

    _durSub = _player.durationStream.listen((dur) {
      _duration = dur ?? Duration.zero;
      notifyListeners();
    });
  }

  Future<void> playRadio(RadioStation station) async {
    _hasError = false;
    _errorMessage = '';
    _currentEpisode = null;
    _currentRadio = station;
    _position = Duration.zero;
    _duration = Duration.zero;
    _isBuffering = true;
    notifyListeners();

    try {
      await _handler?.setNowPlayingMetadata(
        id: station.id,
        title: station.name,
        subtitle: station.country.isNotEmpty ? station.country : 'Atheer Live Radio',
        artworkUrl: station.logoUrl,
      );
      await _player.setSpeed(1.0);
      await _player.setUrl(station.streamUrl);
      await _player.play();
      onRadioPlayed?.call(station);
    } catch (e) {
      _hasError = true;
      _errorMessage = e.toString();
      _isBuffering = false;
      _isPlaying = false;
      notifyListeners();
    }
  }

  Future<void> playEpisode(
    PodcastEpisode episode, {
    int startSeconds = 0,
    String? localPath,
  }) async {
    _hasError = false;
    _errorMessage = '';
    _currentRadio = null;
    _currentEpisode = episode;
    _position = Duration(seconds: startSeconds);
    _duration = episode.duration;
    _lastSavedSec = startSeconds;
    _isBuffering = true;
    notifyListeners();

    try {
      await _handler?.setNowPlayingMetadata(
        id: episode.id,
        title: episode.title,
        subtitle: episode.podcastTitle,
        artworkUrl: episode.podcastArtwork,
        duration: episode.duration > Duration.zero ? episode.duration : null,
      );

      if (localPath != null && localPath.isNotEmpty) {
        await _player.setFilePath(localPath);
      } else {
        await _player.setUrl(episode.audioUrl);
      }

      await _player.setSpeed(_speed);
      if (startSeconds > 5) {
        await _player.seek(Duration(seconds: startSeconds));
      }
      await _player.play();
      onEpisodePlayed?.call(episode);
    } catch (e) {
      _hasError = true;
      _errorMessage = e.toString();
      _isBuffering = false;
      _isPlaying = false;
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    if (!hasActiveMedia) return;
    if (_hasError) {
      await retry();
      return;
    }
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> retry() async {
    if (_currentRadio != null) {
      await playRadio(_currentRadio!);
    } else if (_currentEpisode != null) {
      await playEpisode(_currentEpisode!, startSeconds: _position.inSeconds);
    }
  }

  Future<void> pause() async {
    if (_player.playing) {
      await _player.pause();
    }
  }

  Future<void> stop() async {
    if (_handler != null) {
      await _handler.stop();
    } else {
      await _player.stop();
    }
    _currentRadio = null;
    _currentEpisode = null;
    _hasError = false;
    _isPlaying = false;
    _isBuffering = false;
    _position = Duration.zero;
    _duration = Duration.zero;
    notifyListeners();
  }

  Future<void> seek(Duration position) async {
    if (!isPodcast) return;
    await _player.seek(position);
  }

  Future<void> skipBy(Duration offset) async {
    if (!isPodcast) return;
    var target = _position + offset;
    if (target < Duration.zero) target = Duration.zero;
    if (_duration > Duration.zero && target > _duration) target = _duration;
    await _player.seek(target);
  }

  Future<void> setSpeed(double newSpeed) async {
    _speed = newSpeed;
    if (isPodcast) {
      await _player.setSpeed(newSpeed);
    }
    notifyListeners();
  }

  void setSleepTimer(int minutes) {
    cancelSleepTimer();
    if (minutes <= 0) return;

    _sleepRemaining = Duration(minutes: minutes);
    _sleepTimer = Timer(Duration(minutes: minutes), () {
      pause();
      cancelSleepTimer();
    });

    _sleepCountdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sleepRemaining == null) {
        timer.cancel();
        return;
      }
      final next = _sleepRemaining! - const Duration(seconds: 1);
      if (next <= Duration.zero) {
        _sleepRemaining = null;
        timer.cancel();
      } else {
        _sleepRemaining = next;
      }
      notifyListeners();
    });
    notifyListeners();
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepCountdown?.cancel();
    _sleepTimer = null;
    _sleepCountdown = null;
    _sleepRemaining = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _sleepCountdown?.cancel();
    _playerStateSub?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    if (_handler == null) {
      _player.dispose();
    }
    super.dispose();
  }
}

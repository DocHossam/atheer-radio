import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/media_models.dart';
import 'background_audio_handler.dart';
import 'data_usage_service.dart';

class AudioController extends ChangeNotifier {
  final AtheerAudioHandler? _handler;
  late final AudioPlayer _player;
  final DataUsageService _dataUsage;
  final bool _ownsDataUsage;

  RadioStation? _currentRadio;
  PodcastEpisode? _currentEpisode;
  bool _isBuffering = false;
  bool _isPlaying = false;
  bool _hasError = false;
  bool _isLocalPlayback = false;
  bool _preparingMedia = false;
  String _errorMessage = '';
  String _baseMetadataSubtitle = '';
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _speed = 1.0;

  // Background notification subtitle throttle
  DateTime? _lastNotifUpdateAt;
  String _lastNotifSubtitle = '';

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
  StreamSubscription<IcyMetadata?>? _icySub;
  StreamSubscription<PlaybackEvent>? _eventSub;
  int _lastSavedSec = -1;

  DataUsageService get dataUsage => _dataUsage;
  RadioStation? get currentRadio => _currentRadio;
  PodcastEpisode? get currentEpisode => _currentEpisode;
  bool get hasActiveMedia => _currentRadio != null || _currentEpisode != null;
  bool get isLiveRadio => _currentRadio != null;
  bool get isPodcast => _currentEpisode != null;
  bool get isLocalPlayback => _isLocalPlayback;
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

  AudioController({
    AtheerAudioHandler? handler,
    DataUsageService? dataUsage,
  })  : _handler = handler,
        _dataUsage = dataUsage ?? DataUsageService(),
        _ownsDataUsage = dataUsage == null {
    _player = handler?.player ?? AudioPlayer();
    _dataUsage.addListener(_onDataUsageChanged);

    _playerStateSub = _player.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isBuffering = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;

      _dataUsage.updatePlaybackState(
        playing: _isPlaying,
        buffering: _isBuffering,
        hasError: _hasError,
      );

      if (!_isPlaying && hasActiveMedia) {
        _maybeUpdateNotificationSubtitle(force: true);
      }

      if (state.processingState == ProcessingState.completed && _currentEpisode != null) {
        onEpisodeProgress?.call(_currentEpisode!, _duration.inSeconds, true);
      }
      notifyListeners();
    });

    _posSub = _player.positionStream.listen((pos) {
      _position = pos;
      _dataUsage.updatePositions(
        position: pos,
        bufferedPosition: _player.bufferedPosition,
      );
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

    _eventSub = _player.playbackEventStream.listen((event) {
      _dataUsage.updatePositions(
        position: _player.position,
        bufferedPosition: event.bufferedPosition,
      );
      if (_dataUsage.isCounting) {
        _maybeUpdateNotificationSubtitle();
      }
    });

    _icySub = _player.icyMetadataStream.listen((icy) {
      final rawBitrate = icy?.headers?.bitrate;
      if (rawBitrate != null && rawBitrate > 0) {
        _dataUsage.updateIcyBitrate(rawBitrate);
        _maybeUpdateNotificationSubtitle(force: true);
      }
    });
  }

  void _onDataUsageChanged() {
    _maybeUpdateNotificationSubtitle();
    notifyListeners();
  }

  void _maybeUpdateNotificationSubtitle({bool force = false}) {
    if (_handler == null || !hasActiveMedia || _isLocalPlayback || _preparingMedia) {
      return;
    }

    final nextSubtitle = _dataUsage.formatNotificationSubtitle(
      baseSubtitle: _baseMetadataSubtitle,
    );
    if (nextSubtitle.isEmpty || nextSubtitle == _lastNotifSubtitle) return;

    final now = DateTime.now();
    if (!force &&
        _lastNotifUpdateAt != null &&
        now.difference(_lastNotifUpdateAt!).inSeconds < 5) {
      return;
    }

    _lastNotifUpdateAt = now;
    _lastNotifSubtitle = nextSubtitle;
    unawaited(_handler.updateNowPlayingSubtitle(nextSubtitle));
  }

  Future<void> playRadio(RadioStation station) async {
    _hasError = false;
    _errorMessage = '';
    _isLocalPlayback = false;
    _currentEpisode = null;
    _currentRadio = station;
    _position = Duration.zero;
    _duration = Duration.zero;
    _isBuffering = true;
    _baseMetadataSubtitle = station.country.isNotEmpty ? station.country : 'Atheer Live Radio';
    _lastNotifSubtitle = '';
    _lastNotifUpdateAt = null;
    _preparingMedia = true;
    _dataUsage.updatePlaybackState(playing: false, buffering: true);
    _dataUsage.startItem(
      itemId: station.id,
      isPodcast: false,
      stationBitrateKbps: station.bitrate,
      isLocalFile: false,
    );
    notifyListeners();

    try {
      final initialSubtitle = _dataUsage.formatNotificationSubtitle(
        baseSubtitle: _baseMetadataSubtitle,
      );
      _lastNotifSubtitle = initialSubtitle;
      _lastNotifUpdateAt = DateTime.now();
      await _handler?.setNowPlayingMetadata(
        id: station.id,
        title: station.name,
        subtitle: initialSubtitle,
        artworkUrl: station.logoUrl,
      );
      _preparingMedia = false;
      await _player.setSpeed(1.0);
      await _player.setUrl(station.streamUrl);
      await _player.play();
      onRadioPlayed?.call(station);
    } catch (e) {
      _preparingMedia = false;
      _hasError = true;
      _errorMessage = e.toString();
      _isBuffering = false;
      _isPlaying = false;
      _dataUsage.updatePlaybackState(playing: false, buffering: false, hasError: true);
      notifyListeners();
    }
  }

  Future<void> playEpisode(
    PodcastEpisode episode, {
    int startSeconds = 0,
    String? localPath,
  }) async {
    final isLocal = localPath != null && localPath.isNotEmpty;
    _hasError = false;
    _errorMessage = '';
    _isLocalPlayback = isLocal;
    _currentRadio = null;
    _currentEpisode = episode;
    _position = Duration(seconds: startSeconds);
    _duration = episode.duration;
    _lastSavedSec = startSeconds;
    _isBuffering = true;
    _baseMetadataSubtitle = episode.podcastTitle;
    _lastNotifSubtitle = '';
    _lastNotifUpdateAt = null;
    _preparingMedia = true;
    _dataUsage.updatePlaybackState(playing: false, buffering: true);
    _dataUsage.startItem(
      itemId: episode.id,
      isPodcast: true,
      stationBitrateKbps: 0,
      isLocalFile: isLocal,
      speed: _speed,
    );
    notifyListeners();

    try {
      final initialSubtitle = isLocal
          ? _baseMetadataSubtitle
          : _dataUsage.formatNotificationSubtitle(baseSubtitle: _baseMetadataSubtitle);
      _lastNotifSubtitle = initialSubtitle;
      _lastNotifUpdateAt = DateTime.now();
      await _handler?.setNowPlayingMetadata(
        id: episode.id,
        title: episode.title,
        subtitle: initialSubtitle,
        artworkUrl: episode.podcastArtwork,
        duration: episode.duration > Duration.zero ? episode.duration : null,
      );
      _preparingMedia = false;

      if (isLocal) {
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
      _preparingMedia = false;
      _hasError = true;
      _errorMessage = e.toString();
      _isBuffering = false;
      _isPlaying = false;
      _dataUsage.updatePlaybackState(playing: false, buffering: false, hasError: true);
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
    _dataUsage.stopTracking();
    _currentRadio = null;
    _currentEpisode = null;
    _hasError = false;
    _isLocalPlayback = false;
    _preparingMedia = false;
    _isPlaying = false;
    _isBuffering = false;
    _baseMetadataSubtitle = '';
    _lastNotifSubtitle = '';
    _lastNotifUpdateAt = null;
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
    _dataUsage.updateSpeed(newSpeed);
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
    _eventSub?.cancel();
    _icySub?.cancel();
    _dataUsage.removeListener(_onDataUsageChanged);
    if (_ownsDataUsage) {
      _dataUsage.dispose();
    }
    if (_handler == null) {
      _player.dispose();
    }
    super.dispose();
  }
}

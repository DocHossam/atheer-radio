import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../data/seed_data.dart';
import '../models/media_models.dart';
import '../services/alarm_service.dart';
import '../services/api_service.dart';
import '../services/audio_controller.dart';
import '../services/backup_share_service.dart';
import '../services/download_service.dart';
import '../services/recording_service.dart';
import '../services/storage_service.dart';

class AppProvider extends ChangeNotifier {
  final StorageService storage;
  final ApiService api;
  final AudioController audio;
  final DownloadService downloads;
  final AlarmService alarmService;
  final RecordingService recording;
  final BackupShareService backupShare;

  String _language = 'ar';
  bool _isDarkMode = true;
  int _currentNavIndex = 0;
  String _selectedRadioCategory = 'all';

  // Favorites & saved IDs
  Set<String> _favoriteRadioIds = {};
  Set<String> _favoriteTvIds = {};
  Set<String> _followedPodcastIds = {};

  // Custom added media
  List<RadioStation> _customRadios = [];
  List<TvChannel> _customTvChannels = [];
  List<PodcastShow> _customPodcasts = [];

  // Recents, progress, offline downloads, alarms & recordings
  List<RecentItem> _recents = [];
  Map<String, int> _episodeProgress = {};
  Set<String> _completedEpisodes = {};
  List<DownloadedEpisode> _downloads = [];
  List<RadioAlarm> _alarms = [];
  List<RadioRecording> _recordings = [];

  // Radio Browser directory state
  List<RadioStation> _directoryStations = [];
  bool _isLoadingDirectory = false;
  String? _directoryError;
  bool _directoryLoadedOnce = false;

  // Podcast search state
  List<PodcastShow> _searchedPodcasts = [];
  bool _isSearchingPodcasts = false;
  String? _podcastSearchError;
  bool _hasSearchedPodcasts = false;

  AppProvider({
    required this.storage,
    required this.api,
    required this.audio,
    required this.downloads,
    AlarmService? alarmService,
    RecordingService? recording,
    BackupShareService? backupShare,
  })  : alarmService = alarmService ?? AlarmService(),
        recording = recording ?? RecordingService(),
        backupShare = backupShare ?? BackupShareService() {
    _loadInitial();
    audio.dataUsage.onPersist = (dailyDate, dailyBytes, totalBytes) =>
        storage.saveDataUsage(
          dailyDate: dailyDate,
          dailyBytes: dailyBytes,
          totalBytes: totalBytes,
        );
    audio.addListener(notifyListeners);
    downloads.addListener(notifyListeners);
    this.recording.addListener(notifyListeners);
    audio.onRadioPlayed = _recordRadioRecent;
    audio.onEpisodePlayed = _recordEpisodeRecent;
    audio.onEpisodeProgress = _saveEpisodeProgress;
    this.alarmService.onAlarmTriggered = _handleAlarmTriggered;
    this.alarmService.syncInAppTimers(_alarms);
    this.alarmService.consumePendingLaunchPayload();
  }

  @override
  void dispose() {
    audio.removeListener(notifyListeners);
    downloads.removeListener(notifyListeners);
    recording.removeListener(notifyListeners);
    alarmService.dispose();
    super.dispose();
  }

  void _loadInitial() {
    _language = storage.getLanguage();
    _isDarkMode = storage.isDarkMode();
    _favoriteRadioIds = storage.getFavoriteRadioIds();
    _favoriteTvIds = storage.getFavoriteTvIds();
    _followedPodcastIds = storage.getFollowedPodcastIds();
    _customRadios = storage.getCustomRadios();
    _customTvChannels = storage.getCustomTvChannels();
    _customPodcasts = storage.getCustomPodcasts();
    _recents = storage.getRecents();
    _episodeProgress = storage.getEpisodeProgress();
    _completedEpisodes = storage.getCompletedEpisodes();
    _downloads = storage.getDownloads().where((d) => downloads.fileExists(d.localPath)).toList();
    _alarms = storage.getAlarms();
    _recordings =
        storage.getRecordings().where((r) => recording.fileExists(r.filePath)).toList();
    audio.dataUsage.loadPersisted(
      dailyDate: storage.getDataUsageDailyDate(),
      dailyBytes: storage.getDataUsageDailyBytes(),
      totalBytes: storage.getDataUsageTotalBytes(),
    );
  }

  // Getters
  String get language => _language;
  bool get isArabic => _language == 'ar';
  AppStrings get s => AppStrings(isArabic);
  bool get isDarkMode => _isDarkMode;
  int get currentNavIndex => _currentNavIndex;
  String get selectedRadioCategory => _selectedRadioCategory;

  List<RadioStation> get allRadios => [..._customRadios, ...SeedData.radioStations];
  List<RadioStation> get customRadios => List.unmodifiable(_customRadios);
  List<RadioStation> get directoryStations => List.unmodifiable(_directoryStations);
  bool get isLoadingDirectory => _isLoadingDirectory;
  String? get directoryError => _directoryError;

  List<TvChannel> get allTvChannels => [..._customTvChannels, ...SeedData.tvChannels];
  List<TvChannel> get customTvChannels => List.unmodifiable(_customTvChannels);

  List<PodcastShow> get allPodcasts => [..._customPodcasts, ...SeedData.podcasts];
  List<PodcastShow> get customPodcasts => List.unmodifiable(_customPodcasts);
  List<PodcastShow> get searchedPodcasts => List.unmodifiable(_searchedPodcasts);
  bool get isSearchingPodcasts => _isSearchingPodcasts;
  String? get podcastSearchError => _podcastSearchError;
  bool get hasSearchedPodcasts => _hasSearchedPodcasts;

  List<RecentItem> get recents => List.unmodifiable(_recents);
  Set<String> get favoriteRadioIds => _favoriteRadioIds;
  Set<String> get favoriteTvIds => _favoriteTvIds;
  Set<String> get followedPodcastIds => _followedPodcastIds;

  List<RadioStation> get favoriteRadios {
    final map = <String, RadioStation>{};
    for (final st in [...allRadios, ..._directoryStations]) {
      map[st.id] = st;
    }
    return _favoriteRadioIds.map((id) => map[id]).whereType<RadioStation>().toList();
  }

  List<TvChannel> get favoriteTvChannels {
    final map = {for (final ch in allTvChannels) ch.id: ch};
    return _favoriteTvIds.map((id) => map[id]).whereType<TvChannel>().toList();
  }

  List<PodcastShow> get followedPodcasts {
    final map = <String, PodcastShow>{};
    for (final p in [...allPodcasts, ..._searchedPodcasts]) {
      map[p.id] = p;
    }
    return _followedPodcastIds.map((id) => map[id]).whereType<PodcastShow>().toList();
  }

  bool isRadioFavorite(String id) => _favoriteRadioIds.contains(id);
  bool isTvFavorite(String id) => _favoriteTvIds.contains(id);
  bool isPodcastFollowed(String id) => _followedPodcastIds.contains(id);

  int getEpisodeProgress(String episodeId) => _episodeProgress[episodeId] ?? 0;
  bool isEpisodeCompleted(String episodeId) => _completedEpisodes.contains(episodeId);

  // Navigation
  void setNavIndex(int idx) {
    if (_currentNavIndex == idx) return;
    _currentNavIndex = idx;
    notifyListeners();
  }

  void setSelectedRadioCategory(String category) {
    if (_selectedRadioCategory == category) return;
    _selectedRadioCategory = category;
    notifyListeners();
  }

  void openRadioCategory(String category) {
    _selectedRadioCategory = category;
    _currentNavIndex = 1;
    notifyListeners();
  }

  // Settings
  Future<void> toggleLanguage() async {
    _language = isArabic ? 'en' : 'ar';
    await storage.setLanguage(_language);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (_language == code) return;
    _language = code;
    await storage.setLanguage(_language);
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    await storage.setDarkMode(_isDarkMode);
    notifyListeners();
  }

  // Favorites toggles
  Future<void> toggleRadioFavorite(RadioStation station) async {
    if (_favoriteRadioIds.contains(station.id)) {
      _favoriteRadioIds.remove(station.id);
    } else {
      _favoriteRadioIds.add(station.id);
      // If it came from Radio Browser and isn't saved locally, keep it available
      final exists = allRadios.any((r) => r.id == station.id);
      if (!exists && !_directoryStations.any((r) => r.id == station.id)) {
        _directoryStations.add(station);
      }
    }
    await storage.saveFavoriteRadioIds(_favoriteRadioIds);
    notifyListeners();
  }

  Future<void> toggleTvFavorite(String id) async {
    if (_favoriteTvIds.contains(id)) {
      _favoriteTvIds.remove(id);
    } else {
      _favoriteTvIds.add(id);
    }
    await storage.saveFavoriteTvIds(_favoriteTvIds);
    notifyListeners();
  }

  Future<void> togglePodcastFollow(PodcastShow show) async {
    if (_followedPodcastIds.contains(show.id)) {
      _followedPodcastIds.remove(show.id);
    } else {
      _followedPodcastIds.add(show.id);
    }
    await storage.saveFollowedPodcastIds(_followedPodcastIds);
    notifyListeners();
  }

  // Custom Media CRUD
  Future<void> addCustomRadio(RadioStation station) async {
    _customRadios.insert(0, station);
    _favoriteRadioIds.add(station.id);
    await storage.saveCustomRadios(_customRadios);
    await storage.saveFavoriteRadioIds(_favoriteRadioIds);
    notifyListeners();
  }

  Future<void> removeCustomRadio(String id) async {
    _customRadios.removeWhere((e) => e.id == id);
    _favoriteRadioIds.remove(id);
    await storage.saveCustomRadios(_customRadios);
    await storage.saveFavoriteRadioIds(_favoriteRadioIds);
    notifyListeners();
  }

  Future<void> addCustomTvChannel(TvChannel channel) async {
    _customTvChannels.insert(0, channel);
    _favoriteTvIds.add(channel.id);
    await storage.saveCustomTvChannels(_customTvChannels);
    await storage.saveFavoriteTvIds(_favoriteTvIds);
    notifyListeners();
  }

  Future<int> addCustomTvChannelsBulk(List<TvChannel> channels) async {
    if (channels.isEmpty) return 0;
    final existingUrls = _customTvChannels.map((c) => c.streamUrl).toSet();
    final unique = channels.where((c) => !existingUrls.contains(c.streamUrl)).toList();
    _customTvChannels.insertAll(0, unique);
    await storage.saveCustomTvChannels(_customTvChannels);
    notifyListeners();
    return unique.length;
  }

  Future<void> removeCustomTvChannel(String id) async {
    _customTvChannels.removeWhere((e) => e.id == id);
    _favoriteTvIds.remove(id);
    await storage.saveCustomTvChannels(_customTvChannels);
    await storage.saveFavoriteTvIds(_favoriteTvIds);
    notifyListeners();
  }

  Future<PodcastShow> addCustomPodcastFromRss(String feedUrl) async {
    final result = await api.fetchPodcastFeed(feedUrl);
    final show = result.show;
    _customPodcasts.removeWhere((p) => p.feedUrl == show.feedUrl);
    _customPodcasts.insert(0, show);
    _followedPodcastIds.add(show.id);
    await storage.saveCustomPodcasts(_customPodcasts);
    await storage.saveFollowedPodcastIds(_followedPodcastIds);
    notifyListeners();
    return show;
  }

  Future<void> removeCustomPodcast(String id) async {
    _customPodcasts.removeWhere((e) => e.id == id);
    _followedPodcastIds.remove(id);
    await storage.saveCustomPodcasts(_customPodcasts);
    await storage.saveFollowedPodcastIds(_followedPodcastIds);
    notifyListeners();
  }

  // Radio Browser directory
  Future<void> ensureDirectoryLoaded() async {
    if (_directoryLoadedOnce) return;
    await loadRadioDirectory(countryCode: 'EG');
  }

  Future<void> loadRadioDirectory({
    String query = '',
    String countryCode = 'ALL',
    String tag = 'all',
    bool append = false,
  }) async {
    _isLoadingDirectory = true;
    _directoryError = null;
    notifyListeners();

    try {
      final offset = append ? _directoryStations.length : 0;
      final fetched = await api.fetchRadioBrowserStations(
        query: query,
        countryCode: countryCode,
        tag: tag,
        limit: 35,
        offset: offset,
      );
      if (append) {
        final seen = _directoryStations.map((e) => e.id).toSet();
        _directoryStations.addAll(fetched.where((e) => !seen.contains(e.id)));
      } else {
        _directoryStations = fetched;
      }
      _directoryLoadedOnce = true;
    } catch (_) {
      _directoryError = s.radioApiError;
    } finally {
      _isLoadingDirectory = false;
      notifyListeners();
    }
  }

  // Podcast search
  Future<void> searchPodcasts(String term) async {
    if (term.trim().isEmpty) {
      _hasSearchedPodcasts = false;
      _searchedPodcasts = [];
      _podcastSearchError = null;
      notifyListeners();
      return;
    }
    _isSearchingPodcasts = true;
    _podcastSearchError = null;
    _hasSearchedPodcasts = true;
    notifyListeners();

    try {
      _searchedPodcasts = await api.searchPodcasts(term);
    } catch (_) {
      _podcastSearchError = s.podcastFeedError;
      _searchedPodcasts = [];
    } finally {
      _isSearchingPodcasts = false;
      notifyListeners();
    }
  }

  // Recents
  void _recordRadioRecent(RadioStation station) {
    _pushRecent(
      RecentItem(
        id: station.id,
        kind: MediaKind.radio,
        title: station.name,
        subtitle: station.country,
        artworkUrl: station.logoUrl,
        streamUrl: station.streamUrl,
        playedAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  void recordTvRecent(TvChannel channel) {
    _pushRecent(
      RecentItem(
        id: channel.id,
        kind: MediaKind.tv,
        title: channel.name,
        subtitle: channel.country,
        artworkUrl: channel.logoUrl,
        streamUrl: channel.streamUrl,
        playedAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  void _recordEpisodeRecent(PodcastEpisode ep) {
    _pushRecent(
      RecentItem(
        id: ep.id,
        kind: MediaKind.podcastEpisode,
        title: ep.title,
        subtitle: ep.podcastTitle,
        artworkUrl: ep.podcastArtwork,
        streamUrl: ep.audioUrl,
        extraId: ep.podcastId,
        playedAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  void _pushRecent(RecentItem item) {
    _recents.removeWhere((r) => r.id == item.id && r.kind == item.kind);
    _recents.insert(0, item);
    if (_recents.length > 25) {
      _recents = _recents.take(25).toList();
    }
    storage.saveRecents(_recents);
    notifyListeners();
  }

  Future<void> clearRecents() async {
    _recents.clear();
    await storage.saveRecents(_recents);
    notifyListeners();
  }

  void _saveEpisodeProgress(PodcastEpisode ep, int seconds, bool completed) {
    _episodeProgress[ep.id] = seconds;
    storage.saveEpisodeProgress(_episodeProgress);
    if (completed) {
      _completedEpisodes.add(ep.id);
      storage.saveCompletedEpisodes(_completedEpisodes);
    }
    notifyListeners();
  }

  // Offline downloads
  List<DownloadedEpisode> get downloadedEpisodes => List.unmodifiable(_downloads);

  DownloadedEpisode? getDownload(String episodeId) {
    for (final d in _downloads) {
      if (d.episodeId == episodeId) return d;
    }
    return null;
  }

  bool isEpisodeDownloaded(String episodeId) => getDownload(episodeId) != null;

  Future<void> downloadEpisode(PodcastEpisode episode) async {
    final saved = await downloads.downloadEpisode(episode);
    _downloads.removeWhere((d) => d.episodeId == episode.id);
    _downloads.insert(0, saved);
    await storage.saveDownloads(_downloads);
    notifyListeners();
  }

  Future<void> deleteDownloadedEpisode(String episodeId) async {
    final item = getDownload(episodeId);
    if (item != null) {
      await downloads.deleteFile(item.localPath);
      _downloads.removeWhere((d) => d.episodeId == episodeId);
      await storage.saveDownloads(_downloads);
      notifyListeners();
    }
  }

  Future<void> playEpisodeSmart(PodcastEpisode ep, {int startSeconds = 0}) async {
    final dl = getDownload(ep.id);
    final local = (dl != null && downloads.fileExists(dl.localPath)) ? dl.localPath : null;
    await audio.playEpisode(ep, startSeconds: startSeconds, localPath: local);
  }

  // Backup & Restore
  String exportBackupJson() => storage.exportBackupJson();

  Future<void> shareBackupJson({Rect? sharePositionOrigin}) async {
    await backupShare.shareBackupJson(
      exportBackupJson(),
      subject: s.backupShareSubject,
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  Future<void> importBackupJson(String jsonString) async {
    await storage.importBackupJson(jsonString);
    _loadInitial();
    await _rescheduleAllAlarms();
    notifyListeners();
  }

  // Radio Alarms
  List<RadioAlarm> get alarms => List.unmodifiable(_alarms);

  RadioAlarm? get nextEnabledAlarm {
    final enabled = _alarms.where((a) => a.enabled).toList();
    if (enabled.isEmpty) return null;
    final now = DateTime.now();
    enabled.sort((a, b) {
      final na = AlarmService.computeNextOccurrence(hour: a.hour, minute: a.minute, now: now);
      final nb = AlarmService.computeNextOccurrence(hour: b.hour, minute: b.minute, now: now);
      return na.compareTo(nb);
    });
    return enabled.first;
  }

  List<RadioStation> get alarmSelectableStations {
    final favs = favoriteRadios;
    final favIds = favs.map((e) => e.id).toSet();
    final others = allRadios.where((r) => !favIds.contains(r.id)).toList();
    return [...favs, ...others];
  }

  Future<void> addOrUpdateAlarm(RadioAlarm alarm) async {
    await alarmService.requestPermissions();
    final idx = _alarms.indexWhere((a) => a.id == alarm.id);
    if (idx >= 0) {
      _alarms[idx] = alarm;
    } else {
      _alarms.add(alarm);
    }
    await storage.saveAlarms(_alarms);
    if (alarm.enabled) {
      await alarmService.scheduleAlarmNotification(
        alarm,
        title: s.alarmNotifTitle,
        body: s.alarmNotifBody(alarm.stationName),
      );
    } else {
      await alarmService.cancelAlarmNotification(alarm.id);
    }
    alarmService.syncInAppTimers(_alarms);
    notifyListeners();
  }

  Future<void> toggleAlarmEnabled(String alarmId, bool enabled) async {
    final idx = _alarms.indexWhere((a) => a.id == alarmId);
    if (idx < 0) return;
    final updated = _alarms[idx].copyWith(enabled: enabled);
    await addOrUpdateAlarm(updated);
  }

  Future<void> deleteAlarm(String alarmId) async {
    _alarms.removeWhere((a) => a.id == alarmId);
    await storage.saveAlarms(_alarms);
    await alarmService.cancelAlarmNotification(alarmId);
    alarmService.syncInAppTimers(_alarms);
    notifyListeners();
  }

  Future<void> _rescheduleAllAlarms() async {
    for (final alarm in _alarms) {
      if (alarm.enabled) {
        await alarmService.scheduleAlarmNotification(
          alarm,
          title: s.alarmNotifTitle,
          body: s.alarmNotifBody(alarm.stationName),
        );
      } else {
        await alarmService.cancelAlarmNotification(alarm.id);
      }
    }
    alarmService.syncInAppTimers(_alarms);
  }

  Future<void> _handleAlarmTriggered(
    String alarmId,
    String stationId, {
    required bool fromTap,
  }) async {
    RadioAlarm? matchedAlarm;
    for (final a in _alarms) {
      if (a.id == alarmId) {
        matchedAlarm = a;
        break;
      }
    }

    RadioStation? station;
    if (matchedAlarm != null) {
      station = matchedAlarm.toStation();
    } else {
      for (final r in [...allRadios, ..._directoryStations]) {
        if (r.id == stationId) {
          station = r;
          break;
        }
      }
    }

    if (matchedAlarm != null && !fromTap) {
      await alarmService.showAlarmNowNotification(
        matchedAlarm,
        title: s.alarmNotifTitle,
        body: s.alarmNotifBody(matchedAlarm.stationName),
      );
    }

    if (matchedAlarm != null && !matchedAlarm.repeatDaily && matchedAlarm.enabled) {
      final idx = _alarms.indexWhere((a) => a.id == matchedAlarm!.id);
      if (idx >= 0) {
        _alarms[idx] = matchedAlarm.copyWith(enabled: false);
        await storage.saveAlarms(_alarms);
        await alarmService.cancelAlarmNotification(matchedAlarm.id);
        alarmService.syncInAppTimers(_alarms);
        notifyListeners();
      }
    }

    if (station != null) {
      await audio.playRadio(station);
    }
  }

  // Live Radio Recordings
  List<RadioRecording> get recordings => List.unmodifiable(_recordings);

  Future<void> startRecordingStation(RadioStation station) async {
    await recording.startRecording(
      station,
      onUnexpectedFinish: (saved) async {
        _recordings.insert(0, saved);
        await storage.saveRecordings(_recordings);
        notifyListeners();
      },
    );
  }

  Future<RadioRecording?> stopRecording() async {
    final saved = await recording.stopRecording();
    if (saved != null) {
      _recordings.insert(0, saved);
      await storage.saveRecordings(_recordings);
      notifyListeners();
    }
    return saved;
  }

  Future<void> deleteRecording(String recordingId) async {
    RadioRecording? target;
    for (final r in _recordings) {
      if (r.id == recordingId) {
        target = r;
        break;
      }
    }
    if (target == null) return;
    await recording.deleteFile(target.filePath);
    _recordings.removeWhere((r) => r.id == recordingId);
    await storage.saveRecordings(_recordings);
    notifyListeners();
  }

  Future<void> playRecording(RadioRecording rec) async {
    await audio.playEpisode(
      rec.toEpisode(subtitle: s.localRecording),
      localPath: rec.filePath,
    );
  }
}

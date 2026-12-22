import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/media_models.dart';

class StorageService {
  static const _kLang = 'atheer_lang';
  static const _kDarkMode = 'atheer_dark_mode';
  static const _kFavRadio = 'atheer_fav_radio';
  static const _kFavTv = 'atheer_fav_tv';
  static const _kFavPodcast = 'atheer_fav_podcast';
  static const _kCustomRadio = 'atheer_custom_radio';
  static const _kCustomTv = 'atheer_custom_tv';
  static const _kCustomPodcast = 'atheer_custom_podcast';
  static const _kRecents = 'atheer_recents';
  static const _kEpisodeProgress = 'atheer_episode_progress';
  static const _kCompletedEpisodes = 'atheer_completed_episodes';

  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String getLanguage() => _prefs.getString(_kLang) ?? 'ar';
  Future<void> setLanguage(String code) => _prefs.setString(_kLang, code);

  bool isDarkMode() => _prefs.getBool(_kDarkMode) ?? true;
  Future<void> setDarkMode(bool dark) => _prefs.setBool(_kDarkMode, dark);

  Set<String> getFavoriteRadioIds() => (_prefs.getStringList(_kFavRadio) ?? []).toSet();
  Future<void> saveFavoriteRadioIds(Set<String> ids) => _prefs.setStringList(_kFavRadio, ids.toList());

  Set<String> getFavoriteTvIds() => (_prefs.getStringList(_kFavTv) ?? []).toSet();
  Future<void> saveFavoriteTvIds(Set<String> ids) => _prefs.setStringList(_kFavTv, ids.toList());

  Set<String> getFollowedPodcastIds() => (_prefs.getStringList(_kFavPodcast) ?? []).toSet();
  Future<void> saveFollowedPodcastIds(Set<String> ids) => _prefs.setStringList(_kFavPodcast, ids.toList());

  List<RadioStation> getCustomRadios() {
    final raw = _prefs.getStringList(_kCustomRadio) ?? [];
    return raw.map((e) => RadioStation.fromJson(jsonDecode(e) as Map<String, dynamic>)).toList();
  }

  Future<void> saveCustomRadios(List<RadioStation> items) =>
      _prefs.setStringList(_kCustomRadio, items.map((e) => jsonEncode(e.toJson())).toList());

  List<TvChannel> getCustomTvChannels() {
    final raw = _prefs.getStringList(_kCustomTv) ?? [];
    return raw.map((e) => TvChannel.fromJson(jsonDecode(e) as Map<String, dynamic>)).toList();
  }

  Future<void> saveCustomTvChannels(List<TvChannel> items) =>
      _prefs.setStringList(_kCustomTv, items.map((e) => jsonEncode(e.toJson())).toList());

  List<PodcastShow> getCustomPodcasts() {
    final raw = _prefs.getStringList(_kCustomPodcast) ?? [];
    return raw.map((e) => PodcastShow.fromJson(jsonDecode(e) as Map<String, dynamic>)).toList();
  }

  Future<void> saveCustomPodcasts(List<PodcastShow> items) =>
      _prefs.setStringList(_kCustomPodcast, items.map((e) => jsonEncode(e.toJson())).toList());

  List<RecentItem> getRecents() {
    final raw = _prefs.getStringList(_kRecents) ?? [];
    return raw.map((e) => RecentItem.fromJson(jsonDecode(e) as Map<String, dynamic>)).toList();
  }

  Future<void> saveRecents(List<RecentItem> items) =>
      _prefs.setStringList(_kRecents, items.map((e) => jsonEncode(e.toJson())).toList());

  Map<String, int> getEpisodeProgress() {
    final raw = _prefs.getString(_kEpisodeProgress);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  Future<void> saveEpisodeProgress(Map<String, int> progress) =>
      _prefs.setString(_kEpisodeProgress, jsonEncode(progress));

  Set<String> getCompletedEpisodes() => (_prefs.getStringList(_kCompletedEpisodes) ?? []).toSet();
  Future<void> saveCompletedEpisodes(Set<String> ids) =>
      _prefs.setStringList(_kCompletedEpisodes, ids.toList());

  static const _kDownloads = 'atheer_downloads';
  static const _kAlarms = 'atheer_alarms';
  static const _kRecordings = 'atheer_recordings';
  static const _kDataUsageDailyDate = 'atheer_usage_daily_date';
  static const _kDataUsageDailyBytes = 'atheer_usage_daily_bytes';
  static const _kDataUsageTotalBytes = 'atheer_usage_total_bytes';

  String getDataUsageDailyDate() => _prefs.getString(_kDataUsageDailyDate) ?? '';
  double getDataUsageDailyBytes() => _prefs.getDouble(_kDataUsageDailyBytes) ?? 0.0;
  double getDataUsageTotalBytes() => _prefs.getDouble(_kDataUsageTotalBytes) ?? 0.0;

  Future<void> saveDataUsage({
    required String dailyDate,
    required double dailyBytes,
    required double totalBytes,
  }) async {
    await _prefs.setString(_kDataUsageDailyDate, dailyDate);
    await _prefs.setDouble(_kDataUsageDailyBytes, dailyBytes);
    await _prefs.setDouble(_kDataUsageTotalBytes, totalBytes);
  }

  List<DownloadedEpisode> getDownloads() {
    final raw = _prefs.getStringList(_kDownloads) ?? [];
    return raw
        .map((e) => DownloadedEpisode.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveDownloads(List<DownloadedEpisode> items) =>
      _prefs.setStringList(_kDownloads, items.map((e) => jsonEncode(e.toJson())).toList());

  List<RadioAlarm> getAlarms() {
    final raw = _prefs.getStringList(_kAlarms) ?? [];
    return raw
        .map((e) => RadioAlarm.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAlarms(List<RadioAlarm> items) =>
      _prefs.setStringList(_kAlarms, items.map((e) => jsonEncode(e.toJson())).toList());

  List<RadioRecording> getRecordings() {
    final raw = _prefs.getStringList(_kRecordings) ?? [];
    return raw
        .map((e) => RadioRecording.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveRecordings(List<RadioRecording> items) =>
      _prefs.setStringList(_kRecordings, items.map((e) => jsonEncode(e.toJson())).toList());

  String exportBackupJson() {
    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'language': getLanguage(),
      'darkMode': isDarkMode(),
      'favoriteRadioIds': getFavoriteRadioIds().toList(),
      'favoriteTvIds': getFavoriteTvIds().toList(),
      'followedPodcastIds': getFollowedPodcastIds().toList(),
      'customRadios': getCustomRadios().map((e) => e.toJson()).toList(),
      'customTvChannels': getCustomTvChannels().map((e) => e.toJson()).toList(),
      'customPodcasts': getCustomPodcasts().map((e) => e.toJson()).toList(),
      'alarms': getAlarms().map((e) => e.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<void> importBackupJson(String jsonString) async {
    final data = jsonDecode(jsonString) as Map<String, dynamic>;
    if (data['language'] is String) {
      await setLanguage(data['language'] as String);
    }
    if (data['darkMode'] is bool) {
      await setDarkMode(data['darkMode'] as bool);
    }
    if (data['favoriteRadioIds'] is List) {
      await saveFavoriteRadioIds((data['favoriteRadioIds'] as List).map((e) => e.toString()).toSet());
    }
    if (data['favoriteTvIds'] is List) {
      await saveFavoriteTvIds((data['favoriteTvIds'] as List).map((e) => e.toString()).toSet());
    }
    if (data['followedPodcastIds'] is List) {
      await saveFollowedPodcastIds((data['followedPodcastIds'] as List).map((e) => e.toString()).toSet());
    }
    if (data['customRadios'] is List) {
      final list = (data['customRadios'] as List)
          .map((e) => RadioStation.fromJson(e as Map<String, dynamic>))
          .toList();
      await saveCustomRadios(list);
    }
    if (data['customTvChannels'] is List) {
      final list = (data['customTvChannels'] as List)
          .map((e) => TvChannel.fromJson(e as Map<String, dynamic>))
          .toList();
      await saveCustomTvChannels(list);
    }
    if (data['customPodcasts'] is List) {
      final list = (data['customPodcasts'] as List)
          .map((e) => PodcastShow.fromJson(e as Map<String, dynamic>))
          .toList();
      await saveCustomPodcasts(list);
    }
    if (data['alarms'] is List) {
      final list = (data['alarms'] as List)
          .map((e) => RadioAlarm.fromJson(e as Map<String, dynamic>))
          .toList();
      await saveAlarms(list);
    }
  }
}

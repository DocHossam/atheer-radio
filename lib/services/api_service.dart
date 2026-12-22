import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';
import '../models/media_models.dart';

class PodcastFeedResult {
  final PodcastShow show;
  final List<PodcastEpisode> episodes;

  const PodcastFeedResult({required this.show, required this.episodes});
}

class ApiService {
  static const _headers = {
    'User-Agent': 'AtheerRadioApp/1.0 (Flutter; Android)',
    'Accept': 'application/json, text/xml, application/xml, text/plain, */*',
  };

  /// Fetch stations from Radio Browser API with mirror fallback
  Future<List<RadioStation>> fetchRadioBrowserStations({
    String query = '',
    String countryCode = 'ALL',
    String tag = 'all',
    int limit = 40,
    int offset = 0,
  }) async {
    final mirrors = [
      'https://de1.api.radio-browser.info',
      'https://nl1.api.radio-browser.info',
      'https://at1.api.radio-browser.info',
    ];

    final params = <String, String>{
      'limit': '$limit',
      'offset': '$offset',
      'hidebroken': 'true',
      'order': 'clickcount',
      'reverse': 'true',
    };
    if (query.trim().isNotEmpty) {
      params['name'] = query.trim();
    }
    if (countryCode != 'ALL') {
      params['countrycode'] = countryCode.toUpperCase();
    }
    if (tag != 'all') {
      params['tag'] = tag.toLowerCase();
    }

    Object? lastError;
    for (final base in mirrors) {
      try {
        final uri = Uri.parse('$base/json/stations/search').replace(queryParameters: params);
        final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 8));
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
          return list
              .map((e) => RadioStation.fromRadioBrowser(e as Map<String, dynamic>))
              .where((s) => s.streamUrl.startsWith('http'))
              .toList();
        }
      } catch (e) {
        lastError = e;
      }
    }
    throw Exception(lastError?.toString() ?? 'Radio Browser unavailable');
  }

  /// Search podcasts via iTunes Search API
  Future<List<PodcastShow>> searchPodcasts(String term) async {
    final q = term.trim().isEmpty ? 'arabic podcast' : term.trim();
    final uri = Uri.parse('https://itunes.apple.com/search').replace(
      queryParameters: {
        'media': 'podcast',
        'term': q,
        'limit': '25',
      },
    );
    final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('iTunes Search failed (${res.statusCode})');
    }
    final Map<String, dynamic> data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final List<dynamic> results = data['results'] as List<dynamic>? ?? [];
    return results
        .map((e) => PodcastShow.fromItunes(e as Map<String, dynamic>))
        .where((p) => p.feedUrl.startsWith('http'))
        .toList();
  }

  /// Fetch and parse a Podcast RSS XML feed
  Future<PodcastFeedResult> fetchPodcastFeed(String feedUrl, {PodcastShow? existingShow}) async {
    final res = await http.get(Uri.parse(feedUrl), headers: _headers).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw Exception('RSS feed returned ${res.statusCode}');
    }
    final body = utf8.decode(res.bodyBytes, allowMalformed: true);
    final doc = XmlDocument.parse(body);
    final channel = doc.findAllElements('channel').firstOrNull;
    if (channel == null) {
      throw Exception('Invalid RSS feed');
    }

    String textOf(XmlElement parent, String tag) {
      return parent.findElements(tag).firstOrNull?.innerText.trim() ?? '';
    }

    String attrOf(XmlElement parent, String tag, String attr) {
      return parent.findElements(tag).firstOrNull?.getAttribute(attr)?.trim() ?? '';
    }

    final title = _cleanHtml(textOf(channel, 'title'));
    final author = _cleanHtml(
      textOf(channel, 'itunes:author').isNotEmpty
          ? textOf(channel, 'itunes:author')
          : textOf(channel, 'managingEditor'),
    );
    final description = _cleanHtml(
      textOf(channel, 'description').isNotEmpty
          ? textOf(channel, 'description')
          : textOf(channel, 'itunes:summary'),
    );

    String artwork = attrOf(channel, 'itunes:image', 'href');
    if (artwork.isEmpty) {
      final imageEl = channel.findElements('image').firstOrNull;
      if (imageEl != null) artwork = textOf(imageEl, 'url');
    }

    final show = existingShow ??
        PodcastShow(
          id: 'rss_${feedUrl.hashCode}',
          title: title.isNotEmpty ? title : 'Podcast',
          author: author,
          artworkUrl: artwork,
          feedUrl: feedUrl,
          genre: 'culture',
          description: description,
          isCustom: true,
        );

    final updatedShow = PodcastShow(
      id: show.id,
      title: show.title.isNotEmpty ? show.title : (title.isNotEmpty ? title : 'Podcast'),
      author: show.author.isNotEmpty ? show.author : author,
      artworkUrl: show.artworkUrl.isNotEmpty ? show.artworkUrl : artwork,
      feedUrl: show.feedUrl,
      genre: show.genre,
      description: show.description.isNotEmpty ? show.description : description,
      isCustom: show.isCustom,
    );

    final episodes = <PodcastEpisode>[];
    final items = channel.findElements('item').take(60);
    for (final item in items) {
      final enclosureUrl = attrOf(item, 'enclosure', 'url');
      if (enclosureUrl.isEmpty || !enclosureUrl.startsWith('http')) continue;

      final epTitle = _cleanHtml(textOf(item, 'title'));
      final epDesc = _cleanHtml(
        textOf(item, 'description').isNotEmpty
            ? textOf(item, 'description')
            : textOf(item, 'itunes:summary'),
      );
      final epArt = attrOf(item, 'itunes:image', 'href');
      final durationStr = textOf(item, 'itunes:duration');
      final pubDateStr = textOf(item, 'pubDate');
      final guid = textOf(item, 'guid');

      episodes.add(
        PodcastEpisode(
          id: guid.isNotEmpty ? guid : '${updatedShow.id}_${enclosureUrl.hashCode}',
          podcastId: updatedShow.id,
          podcastTitle: updatedShow.title,
          podcastArtwork: epArt.isNotEmpty ? epArt : updatedShow.artworkUrl,
          title: epTitle.isNotEmpty ? epTitle : 'Episode',
          audioUrl: enclosureUrl,
          description: epDesc,
          duration: _parseDuration(durationStr),
          pubDate: _tryParseRssDate(pubDateStr),
        ),
      );
    }

    return PodcastFeedResult(show: updatedShow, episodes: episodes);
  }

  /// Fetch M3U playlist from URL and parse TV channels
  Future<List<TvChannel>> fetchAndParseM3u(String url) async {
    final res = await http.get(Uri.parse(url), headers: _headers).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw Exception('Failed to load M3U playlist (${res.statusCode})');
    }
    final content = utf8.decode(res.bodyBytes, allowMalformed: true);
    return parseM3uContent(content);
  }

  /// Parse raw #EXTM3U / #EXTINF playlist content into TvChannel items
  List<TvChannel> parseM3uContent(String content) {
    final lines = const LineSplitter().convert(content);
    final channels = <TvChannel>[];

    String? currentName;
    String currentLogo = '';
    String currentGroup = 'general';

    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('#EXTINF')) {
        final logoMatch = RegExp(r'tvg-logo="([^"]*)"', caseSensitive: false).firstMatch(line);
        if (logoMatch != null) currentLogo = logoMatch.group(1)?.trim() ?? '';

        final groupMatch = RegExp(r'group-title="([^"]*)"', caseSensitive: false).firstMatch(line);
        if (groupMatch != null) {
          final g = (groupMatch.group(1) ?? '').toLowerCase();
          if (g.contains('news') || g.contains('أخبار')) {
            currentGroup = 'news';
          } else if (g.contains('sport') || g.contains('رياضة')) {
            currentGroup = 'sports';
          } else if (g.contains('quran') || g.contains('relig') || g.contains('قرآن')) {
            currentGroup = 'quran';
          } else if (g.contains('doc') || g.contains('وثائقي')) {
            currentGroup = 'documentary';
          } else if (g.contains('music') || g.contains('موسيقى')) {
            currentGroup = 'music';
          } else {
            currentGroup = 'general';
          }
        }

        final commaIdx = line.lastIndexOf(',');
        if (commaIdx != -1 && commaIdx + 1 < line.length) {
          currentName = line.substring(commaIdx + 1).trim();
        }
      } else if (!line.startsWith('#') && (line.startsWith('http://') || line.startsWith('https://'))) {
        final name = (currentName != null && currentName.isNotEmpty)
            ? currentName
            : 'Channel ${channels.length + 1}';
        channels.add(
          TvChannel(
            id: 'm3u_${line.hashCode}_${channels.length}',
            name: name,
            streamUrl: line,
            logoUrl: currentLogo,
            country: 'Custom',
            countryCode: 'INT',
            category: currentGroup,
            quality: line.contains('1080') ? 'FHD' : 'HD',
            isCustom: true,
          ),
        );
        currentName = null;
        currentLogo = '';
        currentGroup = 'general';
      }
    }

    return channels;
  }

  String _cleanHtml(String input) {
    return input
        .replaceAll(RegExp(r'<!\[CDATA\[|\]\]>'), '')
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Duration _parseDuration(String value) {
    final cleaned = value.trim();
    if (cleaned.isEmpty) return Duration.zero;
    if (!cleaned.contains(':')) {
      final secs = int.tryParse(cleaned);
      return secs != null ? Duration(seconds: secs) : Duration.zero;
    }
    final parts = cleaned.split(':').map((e) => int.tryParse(e.trim()) ?? 0).toList();
    if (parts.length == 3) {
      return Duration(hours: parts[0], minutes: parts[1], seconds: parts[2]);
    } else if (parts.length == 2) {
      return Duration(minutes: parts[0], seconds: parts[1]);
    }
    return Duration.zero;
  }

  DateTime? _tryParseRssDate(String value) {
    if (value.isEmpty) return null;
    try {
      return DateTime.tryParse(value);
    } catch (_) {
      return null;
    }
  }
}

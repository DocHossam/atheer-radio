enum MediaKind { radio, tv, podcastEpisode }

class RadioStation {
  final String id;
  final String name;
  final String streamUrl;
  final String logoUrl;
  final String country;
  final String countryCode;
  final String category;
  final int bitrate;
  final String tags;
  final bool isCustom;
  final bool isFeatured;

  const RadioStation({
    required this.id,
    required this.name,
    required this.streamUrl,
    this.logoUrl = '',
    this.country = 'Egypt',
    this.countryCode = 'EG',
    this.category = 'general',
    this.bitrate = 128,
    this.tags = '',
    this.isCustom = false,
    this.isFeatured = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'streamUrl': streamUrl,
        'logoUrl': logoUrl,
        'country': country,
        'countryCode': countryCode,
        'category': category,
        'bitrate': bitrate,
        'tags': tags,
        'isCustom': isCustom,
        'isFeatured': isFeatured,
      };

  factory RadioStation.fromJson(Map<String, dynamic> json) => RadioStation(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Unknown Station',
        streamUrl: json['streamUrl'] as String? ?? '',
        logoUrl: json['logoUrl'] as String? ?? '',
        country: json['country'] as String? ?? '',
        countryCode: json['countryCode'] as String? ?? 'INT',
        category: json['category'] as String? ?? 'general',
        bitrate: (json['bitrate'] as num?)?.toInt() ?? 0,
        tags: json['tags'] as String? ?? '',
        isCustom: json['isCustom'] as bool? ?? false,
        isFeatured: json['isFeatured'] as bool? ?? false,
      );

  factory RadioStation.fromRadioBrowser(Map<String, dynamic> json) {
    final rawTags = (json['tags'] as String? ?? '').toLowerCase();
    String inferredCategory = 'general';
    if (rawTags.contains('quran') || rawTags.contains('islam') || rawTags.contains('قرآن')) {
      inferredCategory = 'quran';
    } else if (rawTags.contains('news') || rawTags.contains('أخبار')) {
      inferredCategory = 'news';
    } else if (rawTags.contains('sport')) {
      inferredCategory = 'sports';
    } else if (rawTags.contains('music') || rawTags.contains('pop') || rawTags.contains('arabic')) {
      inferredCategory = 'music';
    } else if (rawTags.contains('talk')) {
      inferredCategory = 'talk';
    }

    final resolvedUrl = (json['url_resolved'] as String? ?? '').trim();
    final fallbackUrl = (json['url'] as String? ?? '').trim();

    return RadioStation(
      id: 'rb_${json['stationuuid'] ?? fallbackUrl.hashCode}',
      name: (json['name'] as String? ?? 'Radio Station').trim(),
      streamUrl: resolvedUrl.isNotEmpty ? resolvedUrl : fallbackUrl,
      logoUrl: (json['favicon'] as String? ?? '').trim(),
      country: (json['country'] as String? ?? '').trim(),
      countryCode: (json['countrycode'] as String? ?? 'INT').toUpperCase(),
      category: inferredCategory,
      bitrate: (json['bitrate'] as num?)?.toInt() ?? 0,
      tags: rawTags,
      isCustom: false,
      isFeatured: false,
    );
  }
}

class TvChannel {
  final String id;
  final String name;
  final String streamUrl;
  final String logoUrl;
  final String country;
  final String countryCode;
  final String category;
  final String quality;
  final bool isCustom;

  const TvChannel({
    required this.id,
    required this.name,
    required this.streamUrl,
    this.logoUrl = '',
    this.country = 'International',
    this.countryCode = 'INT',
    this.category = 'news',
    this.quality = 'HD',
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'streamUrl': streamUrl,
        'logoUrl': logoUrl,
        'country': country,
        'countryCode': countryCode,
        'category': category,
        'quality': quality,
        'isCustom': isCustom,
      };

  factory TvChannel.fromJson(Map<String, dynamic> json) => TvChannel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'TV Channel',
        streamUrl: json['streamUrl'] as String? ?? '',
        logoUrl: json['logoUrl'] as String? ?? '',
        country: json['country'] as String? ?? '',
        countryCode: json['countryCode'] as String? ?? 'INT',
        category: json['category'] as String? ?? 'general',
        quality: json['quality'] as String? ?? 'HD',
        isCustom: json['isCustom'] as bool? ?? false,
      );
}

class PodcastShow {
  final String id;
  final String title;
  final String author;
  final String artworkUrl;
  final String feedUrl;
  final String genre;
  final String description;
  final bool isCustom;

  const PodcastShow({
    required this.id,
    required this.title,
    required this.author,
    this.artworkUrl = '',
    required this.feedUrl,
    this.genre = 'culture',
    this.description = '',
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'artworkUrl': artworkUrl,
        'feedUrl': feedUrl,
        'genre': genre,
        'description': description,
        'isCustom': isCustom,
      };

  factory PodcastShow.fromJson(Map<String, dynamic> json) => PodcastShow(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? 'Podcast',
        author: json['author'] as String? ?? '',
        artworkUrl: json['artworkUrl'] as String? ?? '',
        feedUrl: json['feedUrl'] as String? ?? '',
        genre: json['genre'] as String? ?? 'culture',
        description: json['description'] as String? ?? '',
        isCustom: json['isCustom'] as bool? ?? false,
      );

  factory PodcastShow.fromItunes(Map<String, dynamic> json) {
    final rawGenre = (json['primaryGenreName'] as String? ?? '').toLowerCase();
    String mappedGenre = 'culture';
    if (rawGenre.contains('tech')) {
      mappedGenre = 'tech';
    } else if (rawGenre.contains('news')) {
      mappedGenre = 'news';
    } else if (rawGenre.contains('business') || rawGenre.contains('money')) {
      mappedGenre = 'business';
    } else if (rawGenre.contains('sport')) {
      mappedGenre = 'sports';
    } else if (rawGenre.contains('relig') || rawGenre.contains('spirit')) {
      mappedGenre = 'religion';
    }
    return PodcastShow(
      id: 'it_${json['collectionId'] ?? json['feedUrl'].hashCode}',
      title: (json['collectionName'] as String? ?? 'Podcast').trim(),
      author: (json['artistName'] as String? ?? '').trim(),
      artworkUrl: (json['artworkUrl600'] as String? ?? json['artworkUrl100'] as String? ?? '').trim(),
      feedUrl: (json['feedUrl'] as String? ?? '').trim(),
      genre: mappedGenre,
      description: '',
      isCustom: false,
    );
  }
}

class PodcastEpisode {
  final String id;
  final String podcastId;
  final String podcastTitle;
  final String podcastArtwork;
  final String title;
  final String audioUrl;
  final String description;
  final Duration duration;
  final DateTime? pubDate;

  const PodcastEpisode({
    required this.id,
    required this.podcastId,
    required this.podcastTitle,
    required this.podcastArtwork,
    required this.title,
    required this.audioUrl,
    this.description = '',
    this.duration = Duration.zero,
    this.pubDate,
  });
}

class RecentItem {
  final String id;
  final MediaKind kind;
  final String title;
  final String subtitle;
  final String artworkUrl;
  final String streamUrl;
  final String? extraId;
  final int playedAtMs;

  const RecentItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.artworkUrl,
    required this.streamUrl,
    this.extraId,
    required this.playedAtMs,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'title': title,
        'subtitle': subtitle,
        'artworkUrl': artworkUrl,
        'streamUrl': streamUrl,
        'extraId': extraId,
        'playedAtMs': playedAtMs,
      };

  factory RecentItem.fromJson(Map<String, dynamic> json) {
    final kindStr = json['kind'] as String? ?? 'radio';
    final kind = MediaKind.values.firstWhere(
      (k) => k.name == kindStr,
      orElse: () => MediaKind.radio,
    );
    return RecentItem(
      id: json['id'] as String? ?? '',
      kind: kind,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      artworkUrl: json['artworkUrl'] as String? ?? '',
      streamUrl: json['streamUrl'] as String? ?? '',
      extraId: json['extraId'] as String?,
      playedAtMs: (json['playedAtMs'] as num?)?.toInt() ?? 0,
    );
  }
}

class DownloadedEpisode {
  final String episodeId;
  final String podcastId;
  final String podcastTitle;
  final String podcastArtwork;
  final String title;
  final String audioUrl;
  final String localPath;
  final int fileSizeBytes;
  final int durationSeconds;
  final int downloadedAtMs;

  const DownloadedEpisode({
    required this.episodeId,
    required this.podcastId,
    required this.podcastTitle,
    required this.podcastArtwork,
    required this.title,
    required this.audioUrl,
    required this.localPath,
    required this.fileSizeBytes,
    this.durationSeconds = 0,
    required this.downloadedAtMs,
  });

  PodcastEpisode toEpisode() => PodcastEpisode(
        id: episodeId,
        podcastId: podcastId,
        podcastTitle: podcastTitle,
        podcastArtwork: podcastArtwork,
        title: title,
        audioUrl: audioUrl,
        duration: Duration(seconds: durationSeconds),
      );

  Map<String, dynamic> toJson() => {
        'episodeId': episodeId,
        'podcastId': podcastId,
        'podcastTitle': podcastTitle,
        'podcastArtwork': podcastArtwork,
        'title': title,
        'audioUrl': audioUrl,
        'localPath': localPath,
        'fileSizeBytes': fileSizeBytes,
        'durationSeconds': durationSeconds,
        'downloadedAtMs': downloadedAtMs,
      };

  factory DownloadedEpisode.fromJson(Map<String, dynamic> json) => DownloadedEpisode(
        episodeId: json['episodeId'] as String? ?? '',
        podcastId: json['podcastId'] as String? ?? '',
        podcastTitle: json['podcastTitle'] as String? ?? '',
        podcastArtwork: json['podcastArtwork'] as String? ?? '',
        title: json['title'] as String? ?? '',
        audioUrl: json['audioUrl'] as String? ?? '',
        localPath: json['localPath'] as String? ?? '',
        fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt() ?? 0,
        durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
        downloadedAtMs: (json['downloadedAtMs'] as num?)?.toInt() ?? 0,
      );
}


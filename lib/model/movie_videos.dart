import 'package:equatable/equatable.dart';
import 'package:tmdbb/model/json_helpers.dart';

/// Hosting platform for a TMDB movie video with safe [VideoSite.unknown] fallback.
enum VideoSite {
  youtube('YouTube'),
  vimeo('Vimeo'),
  unknown('Unknown');

  const VideoSite(this.label);

  final String label;

  static VideoSite fromString(String? value) {
    final normalized = value?.toLowerCase().trim() ?? '';
    switch (normalized) {
      case 'youtube':
        return VideoSite.youtube;
      case 'vimeo':
        return VideoSite.vimeo;
      default:
        return VideoSite.unknown;
    }
  }
}

/// Video category returned by TMDB with safe [VideoType.unknown] fallback.
enum VideoType {
  trailer('Trailer'),
  teaser('Teaser'),
  clip('Clip'),
  featurette('Featurette'),
  behindTheScenes('Behind the Scenes'),
  bloopers('Bloopers'),
  unknown('Unknown');

  const VideoType(this.label);

  final String label;

  static VideoType fromString(String? value) {
    final normalized = value?.toLowerCase().trim() ?? '';
    switch (normalized) {
      case 'trailer':
        return VideoType.trailer;
      case 'teaser':
        return VideoType.teaser;
      case 'clip':
        return VideoType.clip;
      case 'featurette':
        return VideoType.featurette;
      case 'behind the scenes':
        return VideoType.behindTheScenes;
      case 'bloopers':
        return VideoType.bloopers;
      default:
        return VideoType.unknown;
    }
  }
}

/// Response model for `GET /movie/{movie_id}/videos`.
class MovieVideos extends Equatable {
  const MovieVideos({required this.id, required this.results});

  factory MovieVideos.fromJson(Map<String, dynamic> json) {
    return MovieVideos(
      id: JsonHelpers.asInt(json['id']),
      results: JsonHelpers.asModelList(json['results'], VideoItem.fromJson),
    );
  }

  final int id;
  final List<VideoItem> results;

  Map<String, dynamic> toJson() => {
        'id': id,
        'results': results.map((v) => v.toJson()).toList(growable: false),
      };

  @override
  List<Object?> get props => [id, results];
}

class VideoItem extends Equatable {
  const VideoItem({
    required this.iso6391,
    required this.iso31661,
    required this.name,
    required this.key,
    required this.site,
    required this.siteRaw,
    required this.size,
    required this.type,
    required this.typeRaw,
    required this.official,
    this.publishedAt,
    required this.id,
  });

  factory VideoItem.fromJson(Map<String, dynamic> json) {
    final rawSite = JsonHelpers.asString(json['site']);
    final rawType = JsonHelpers.asString(json['type']);
    return VideoItem(
      iso6391: JsonHelpers.asString(json['iso_639_1']),
      iso31661: JsonHelpers.asString(json['iso_3166_1']),
      name: JsonHelpers.asString(json['name'], fallback: 'Untitled Video'),
      key: JsonHelpers.asString(json['key']),
      site: VideoSite.fromString(rawSite),
      siteRaw: rawSite,
      size: JsonHelpers.asInt(json['size'], fallback: 1080),
      type: VideoType.fromString(rawType),
      typeRaw: rawType,
      official: JsonHelpers.asBool(json['official']),
      publishedAt: JsonHelpers.parseDate(json['published_at']),
      id: JsonHelpers.asString(json['id']),
    );
  }

  final String iso6391;
  final String iso31661;
  final String name;
  final String key;
  final VideoSite site;
  final String siteRaw;
  final int size;
  final VideoType type;
  final String typeRaw;
  final bool official;
  final DateTime? publishedAt;
  final String id;

  bool get isYouTube => site == VideoSite.youtube && key.isNotEmpty;

  String? get youtubeUrl =>
      isYouTube ? 'https://www.youtube.com/watch?v=$key' : null;

  String? get youtubeThumbnailUrl =>
      isYouTube ? 'https://img.youtube.com/vi/$key/hqdefault.jpg' : null;

  Map<String, dynamic> toJson() => {
        'iso_639_1': iso6391,
        'iso_3166_1': iso31661,
        'name': name,
        'key': key,
        'site': siteRaw.isEmpty ? site.label : siteRaw,
        'size': size,
        'type': typeRaw.isEmpty ? type.label : typeRaw,
        'official': official,
        'published_at': publishedAt?.toIso8601String(),
        'id': id,
      };

  @override
  List<Object?> get props => [
        iso6391,
        iso31661,
        name,
        key,
        site,
        siteRaw,
        size,
        type,
        typeRaw,
        official,
        publishedAt,
        id,
      ];
}

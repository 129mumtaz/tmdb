import 'package:equatable/equatable.dart';
import 'package:tmdbb/model/json_helpers.dart';

/// Enum representing common TMDB `original_language` ISO-639-1 codes with
/// a safe [OriginalLanguage.unknown] fallback.
enum OriginalLanguage {
  en('en'),
  ja('ja'),
  ko('ko'),
  id('id'),
  fr('fr'),
  es('es'),
  zh('zh'),
  hi('hi'),
  de('de'),
  it('it'),
  unknown('unknown');

  const OriginalLanguage(this.code);

  final String code;

  static OriginalLanguage fromString(String? value) {
    final normalized = value?.toLowerCase().trim() ?? '';
    for (final lang in OriginalLanguage.values) {
      if (lang.code == normalized && lang != OriginalLanguage.unknown) {
        return lang;
      }
    }
    return OriginalLanguage.unknown;
  }
}

/// Date range metadata returned by `NowPlaying` and `Upcoming` endpoints.
class Dates extends Equatable {
  const Dates({this.maximum, this.minimum});

  factory Dates.fromJson(Map<String, dynamic> json) {
    return Dates(
      maximum: JsonHelpers.parseDate(json['maximum']),
      minimum: JsonHelpers.parseDate(json['minimum']),
    );
  }

  final DateTime? maximum;
  final DateTime? minimum;

  Map<String, dynamic> toJson() => {
        'maximum': maximum?.toIso8601String().split('T').first,
        'minimum': minimum?.toIso8601String().split('T').first,
      };

  @override
  List<Object?> get props => [maximum, minimum];
}

/// Shared paginated movie item returned by TMDB list, search, and discover APIs.
class MovieResult extends Equatable {
  const MovieResult({
    required this.adult,
    this.backdropPath,
    required this.genreIds,
    required this.id,
    required this.originalLanguage,
    required this.originalLanguageCode,
    required this.originalTitle,
    required this.overview,
    required this.popularity,
    this.posterPath,
    this.releaseDate,
    this.releaseDateRaw,
    required this.title,
    required this.video,
    required this.voteAverage,
    required this.voteCount,
  });

  factory MovieResult.fromJson(Map<String, dynamic> json) {
    final rawLang = JsonHelpers.asNullableString(json['original_language']);
    final rawDate = JsonHelpers.asNullableString(json['release_date']);
    return MovieResult(
      adult: JsonHelpers.asBool(json['adult']),
      backdropPath: JsonHelpers.asNullableString(json['backdrop_path']),
      genreIds: JsonHelpers.asIntList(json['genre_ids']),
      id: JsonHelpers.asInt(json['id']),
      originalLanguage: OriginalLanguage.fromString(rawLang),
      originalLanguageCode: rawLang ?? '',
      originalTitle: JsonHelpers.asString(json['original_title']),
      overview: JsonHelpers.asString(json['overview']),
      popularity: JsonHelpers.asDouble(json['popularity']),
      posterPath: JsonHelpers.asNullableString(json['poster_path']),
      releaseDate: JsonHelpers.parseDate(rawDate),
      releaseDateRaw: rawDate,
      title: JsonHelpers.asString(
        json['title'],
        fallback: JsonHelpers.asString(json['original_title'], fallback: 'Untitled'),
      ),
      video: JsonHelpers.asBool(json['video']),
      voteAverage: JsonHelpers.asDouble(json['vote_average']),
      voteCount: JsonHelpers.asInt(json['vote_count']),
    );
  }

  final bool adult;
  final String? backdropPath;
  final List<int> genreIds;
  final int id;
  final OriginalLanguage originalLanguage;
  final String originalLanguageCode;
  final String originalTitle;
  final String overview;
  final double popularity;
  final String? posterPath;
  final DateTime? releaseDate;
  final String? releaseDateRaw;
  final String title;
  final bool video;
  final double voteAverage;
  final int voteCount;

  String get releaseYear =>
      releaseDate != null ? releaseDate!.year.toString() : 'TBA';

  Map<String, dynamic> toJson() => {
        'adult': adult,
        'backdrop_path': backdropPath,
        'genre_ids': genreIds,
        'id': id,
        'original_language': originalLanguageCode.isEmpty
            ? originalLanguage.code
            : originalLanguageCode,
        'original_title': originalTitle,
        'overview': overview,
        'popularity': popularity,
        'poster_path': posterPath,
        'release_date': releaseDateRaw,
        'title': title,
        'video': video,
        'vote_average': voteAverage,
        'vote_count': voteCount,
      };

  @override
  List<Object?> get props => [
        adult,
        backdropPath,
        genreIds,
        id,
        originalLanguage,
        originalLanguageCode,
        originalTitle,
        overview,
        popularity,
        posterPath,
        releaseDate,
        releaseDateRaw,
        title,
        video,
        voteAverage,
        voteCount,
      ];
}

typedef Result = MovieResult;

/// Response model for `GET /search/movie` and `GET /discover/movie`.
class Movie extends Equatable {
  const Movie({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      page: JsonHelpers.asInt(json['page'], fallback: 1),
      results: JsonHelpers.asModelList(json['results'], MovieResult.fromJson),
      totalPages: JsonHelpers.asInt(json['total_pages'], fallback: 1),
      totalResults: JsonHelpers.asInt(json['total_results']),
    );
  }

  final int page;
  final List<MovieResult> results;
  final int totalPages;
  final int totalResults;

  bool get hasMore => page < totalPages;

  Map<String, dynamic> toJson() => {
        'page': page,
        'results': results.map((m) => m.toJson()).toList(growable: false),
        'total_pages': totalPages,
        'total_results': totalResults,
      };

  @override
  List<Object?> get props => [page, results, totalPages, totalResults];
}

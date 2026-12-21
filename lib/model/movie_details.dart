import 'package:equatable/equatable.dart';
import 'package:tmdbb/model/json_helpers.dart';
import 'package:tmdbb/model/movie_list.dart';

/// Response model for `GET /movie/{movie_id}`.
class MovieDetails extends Equatable {
  const MovieDetails({
    required this.adult,
    this.backdropPath,
    this.belongsToCollection,
    required this.budget,
    required this.genres,
    this.homepage,
    required this.id,
    this.imdbId,
    required this.originCountry,
    required this.originalLanguage,
    required this.originalTitle,
    required this.overview,
    required this.popularity,
    this.posterPath,
    required this.productionCompanies,
    required this.productionCountries,
    this.releaseDate,
    this.releaseDateRaw,
    required this.revenue,
    required this.runtime,
    required this.spokenLanguages,
    required this.status,
    required this.tagline,
    required this.title,
    required this.video,
    required this.voteAverage,
    required this.voteCount,
  });

  factory MovieDetails.fromJson(Map<String, dynamic> json) {
    final rawDate = JsonHelpers.asNullableString(json['release_date']);
    final collectionJson = json['belongs_to_collection'];
    return MovieDetails(
      adult: JsonHelpers.asBool(json['adult']),
      backdropPath: JsonHelpers.asNullableString(json['backdrop_path']),
      belongsToCollection: collectionJson is Map<String, dynamic>
          ? BelongsToCollection.fromJson(collectionJson)
          : null,
      budget: JsonHelpers.asInt(json['budget']),
      genres: JsonHelpers.asModelList(json['genres'], Genre.fromJson),
      homepage: JsonHelpers.asNullableString(json['homepage']),
      id: JsonHelpers.asInt(json['id']),
      imdbId: JsonHelpers.asNullableString(json['imdb_id']),
      originCountry: JsonHelpers.asStringList(json['origin_country']),
      originalLanguage: JsonHelpers.asString(json['original_language']),
      originalTitle: JsonHelpers.asString(json['original_title']),
      overview: JsonHelpers.asString(json['overview']),
      popularity: JsonHelpers.asDouble(json['popularity']),
      posterPath: JsonHelpers.asNullableString(json['poster_path']),
      productionCompanies: JsonHelpers.asModelList(
        json['production_companies'],
        ProductionCompany.fromJson,
      ),
      productionCountries: JsonHelpers.asModelList(
        json['production_countries'],
        ProductionCountry.fromJson,
      ),
      releaseDate: JsonHelpers.parseDate(rawDate),
      releaseDateRaw: rawDate,
      revenue: JsonHelpers.asInt(json['revenue']),
      runtime: JsonHelpers.asInt(json['runtime']),
      spokenLanguages: JsonHelpers.asModelList(
        json['spoken_languages'],
        SpokenLanguage.fromJson,
      ),
      status: JsonHelpers.asString(json['status'], fallback: 'Unknown'),
      tagline: JsonHelpers.asString(json['tagline']),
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
  final BelongsToCollection? belongsToCollection;
  final int budget;
  final List<Genre> genres;
  final String? homepage;
  final int id;
  final String? imdbId;
  final List<String> originCountry;
  final String originalLanguage;
  final String originalTitle;
  final String overview;
  final double popularity;
  final String? posterPath;
  final List<ProductionCompany> productionCompanies;
  final List<ProductionCountry> productionCountries;
  final DateTime? releaseDate;
  final String? releaseDateRaw;
  final int revenue;
  final int runtime;
  final List<SpokenLanguage> spokenLanguages;
  final String status;
  final String tagline;
  final String title;
  final bool video;
  final double voteAverage;
  final int voteCount;

  String get releaseYear =>
      releaseDate != null ? releaseDate!.year.toString() : 'TBA';

  String get formattedRuntime {
    if (runtime <= 0) return 'N/A';
    final hours = runtime ~/ 60;
    final minutes = runtime % 60;
    if (hours == 0) return '${minutes}m';
    if (minutes == 0) return '${hours}h';
    return '${hours}h ${minutes}m';
  }

  Map<String, dynamic> toJson() => {
        'adult': adult,
        'backdrop_path': backdropPath,
        'belongs_to_collection': belongsToCollection?.toJson(),
        'budget': budget,
        'genres': genres.map((g) => g.toJson()).toList(growable: false),
        'homepage': homepage,
        'id': id,
        'imdb_id': imdbId,
        'origin_country': originCountry,
        'original_language': originalLanguage,
        'original_title': originalTitle,
        'overview': overview,
        'popularity': popularity,
        'poster_path': posterPath,
        'production_companies':
            productionCompanies.map((c) => c.toJson()).toList(growable: false),
        'production_countries':
            productionCountries.map((c) => c.toJson()).toList(growable: false),
        'release_date': releaseDateRaw,
        'revenue': revenue,
        'runtime': runtime,
        'spoken_languages':
            spokenLanguages.map((l) => l.toJson()).toList(growable: false),
        'status': status,
        'tagline': tagline,
        'title': title,
        'video': video,
        'vote_average': voteAverage,
        'vote_count': voteCount,
      };

  @override
  List<Object?> get props => [
        adult,
        backdropPath,
        belongsToCollection,
        budget,
        genres,
        homepage,
        id,
        imdbId,
        originCountry,
        originalLanguage,
        originalTitle,
        overview,
        popularity,
        posterPath,
        productionCompanies,
        productionCountries,
        releaseDate,
        releaseDateRaw,
        revenue,
        runtime,
        spokenLanguages,
        status,
        tagline,
        title,
        video,
        voteAverage,
        voteCount,
      ];
}

class BelongsToCollection extends Equatable {
  const BelongsToCollection({
    required this.id,
    required this.name,
    this.posterPath,
    this.backdropPath,
  });

  factory BelongsToCollection.fromJson(Map<String, dynamic> json) {
    return BelongsToCollection(
      id: JsonHelpers.asInt(json['id']),
      name: JsonHelpers.asString(json['name']),
      posterPath: JsonHelpers.asNullableString(json['poster_path']),
      backdropPath: JsonHelpers.asNullableString(json['backdrop_path']),
    );
  }

  final int id;
  final String name;
  final String? posterPath;
  final String? backdropPath;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'poster_path': posterPath,
        'backdrop_path': backdropPath,
      };

  @override
  List<Object?> get props => [id, name, posterPath, backdropPath];
}

class ProductionCompany extends Equatable {
  const ProductionCompany({
    required this.id,
    this.logoPath,
    required this.name,
    required this.originCountry,
  });

  factory ProductionCompany.fromJson(Map<String, dynamic> json) {
    return ProductionCompany(
      id: JsonHelpers.asInt(json['id']),
      logoPath: JsonHelpers.asNullableString(json['logo_path']),
      name: JsonHelpers.asString(json['name'], fallback: 'Unknown Studio'),
      originCountry: JsonHelpers.asString(json['origin_country']),
    );
  }

  final int id;
  final String? logoPath;
  final String name;
  final String originCountry;

  Map<String, dynamic> toJson() => {
        'id': id,
        'logo_path': logoPath,
        'name': name,
        'origin_country': originCountry,
      };

  @override
  List<Object?> get props => [id, logoPath, name, originCountry];
}

class ProductionCountry extends Equatable {
  const ProductionCountry({required this.iso31661, required this.name});

  factory ProductionCountry.fromJson(Map<String, dynamic> json) {
    return ProductionCountry(
      iso31661: JsonHelpers.asString(json['iso_3166_1']),
      name: JsonHelpers.asString(json['name']),
    );
  }

  final String iso31661;
  final String name;

  Map<String, dynamic> toJson() => {'iso_3166_1': iso31661, 'name': name};

  @override
  List<Object?> get props => [iso31661, name];
}

class SpokenLanguage extends Equatable {
  const SpokenLanguage({
    required this.englishName,
    required this.iso6391,
    required this.name,
  });

  factory SpokenLanguage.fromJson(Map<String, dynamic> json) {
    return SpokenLanguage(
      englishName: JsonHelpers.asString(json['english_name']),
      iso6391: JsonHelpers.asString(json['iso_639_1']),
      name: JsonHelpers.asString(json['name']),
    );
  }

  final String englishName;
  final String iso6391;
  final String name;

  Map<String, dynamic> toJson() => {
        'english_name': englishName,
        'iso_639_1': iso6391,
        'name': name,
      };

  @override
  List<Object?> get props => [englishName, iso6391, name];
}

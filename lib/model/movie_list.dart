import 'package:equatable/equatable.dart';
import 'package:tmdbb/model/json_helpers.dart';

/// Response model for `GET /genre/movie/list`.
class MovieList extends Equatable {
  const MovieList({required this.genres});

  factory MovieList.fromJson(Map<String, dynamic> json) {
    return MovieList(
      genres: JsonHelpers.asModelList(json['genres'], Genre.fromJson),
    );
  }

  final List<Genre> genres;

  Map<String, dynamic> toJson() => {
        'genres': genres.map((g) => g.toJson()).toList(growable: false),
      };

  @override
  List<Object?> get props => [genres];
}

/// Represents a TMDB movie genre.
class Genre extends Equatable {
  const Genre({required this.id, required this.name});

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(
      id: JsonHelpers.asInt(json['id']),
      name: JsonHelpers.asString(json['name'], fallback: 'Unknown'),
    );
  }

  final int id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  @override
  List<Object?> get props => [id, name];
}

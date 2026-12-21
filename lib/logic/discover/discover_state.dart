import 'package:equatable/equatable.dart';
import 'package:tmdbb/model/movie.dart';
import 'package:tmdbb/model/movie_list.dart';

enum DiscoverStatus { initial, loading, loaded, loadingMore, error }

class DiscoverState extends Equatable {
  const DiscoverState({
    this.status = DiscoverStatus.initial,
    this.movies = const [],
    this.genres = const [],
    this.selectedGenreId,
    this.query = '',
    this.currentPage = 1,
    this.totalPages = 1,
    this.errorMessage,
  });

  final DiscoverStatus status;
  final List<MovieResult> movies;
  final List<Genre> genres;
  final int? selectedGenreId;
  final String query;
  final int currentPage;
  final int totalPages;
  final String? errorMessage;

  bool get hasMore => currentPage < totalPages;

  DiscoverState copyWith({
    DiscoverStatus? status,
    List<MovieResult>? movies,
    List<Genre>? genres,
    int? selectedGenreId,
    bool clearSelectedGenreId = false,
    String? query,
    int? currentPage,
    int? totalPages,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DiscoverState(
      status: status ?? this.status,
      movies: movies ?? this.movies,
      genres: genres ?? this.genres,
      selectedGenreId: clearSelectedGenreId
          ? null
          : (selectedGenreId ?? this.selectedGenreId),
      query: query ?? this.query,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        movies,
        genres,
        selectedGenreId,
        query,
        currentPage,
        totalPages,
        errorMessage,
      ];
}

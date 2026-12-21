import 'package:equatable/equatable.dart';
import 'package:tmdbb/model/movie.dart';
import 'package:tmdbb/model/movie_list.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.nowPlaying = const [],
    this.popular = const [],
    this.topRated = const [],
    this.upcoming = const [],
    this.genres = const [],
    this.selectedGenre,
    this.filteredMovies = const [],
    this.isFiltering = false,
    this.filterErrorMessage,
    this.errorMessage,
  });

  final HomeStatus status;
  final List<MovieResult> nowPlaying;
  final List<MovieResult> popular;
  final List<MovieResult> topRated;
  final List<MovieResult> upcoming;
  final List<Genre> genres;
  final Genre? selectedGenre;
  final List<MovieResult> filteredMovies;
  final bool isFiltering;
  final String? filterErrorMessage;
  final String? errorMessage;

  HomeState copyWith({
    HomeStatus? status,
    List<MovieResult>? nowPlaying,
    List<MovieResult>? popular,
    List<MovieResult>? topRated,
    List<MovieResult>? upcoming,
    List<Genre>? genres,
    Genre? selectedGenre,
    bool clearSelectedGenre = false,
    List<MovieResult>? filteredMovies,
    bool? isFiltering,
    String? filterErrorMessage,
    bool clearFilterError = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      nowPlaying: nowPlaying ?? this.nowPlaying,
      popular: popular ?? this.popular,
      topRated: topRated ?? this.topRated,
      upcoming: upcoming ?? this.upcoming,
      genres: genres ?? this.genres,
      selectedGenre:
          clearSelectedGenre ? null : (selectedGenre ?? this.selectedGenre),
      filteredMovies: filteredMovies ?? this.filteredMovies,
      isFiltering: isFiltering ?? this.isFiltering,
      filterErrorMessage: clearFilterError
          ? null
          : (filterErrorMessage ?? this.filterErrorMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        nowPlaying,
        popular,
        topRated,
        upcoming,
        genres,
        selectedGenre,
        filteredMovies,
        isFiltering,
        filterErrorMessage,
        errorMessage,
      ];
}

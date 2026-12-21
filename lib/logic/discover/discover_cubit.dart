import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tmdbb/data/network/tmdb_api_exception.dart';
import 'package:tmdbb/data/repositories/movie_repository.dart';
import 'package:tmdbb/logic/discover/discover_state.dart';
import 'package:tmdbb/model/movie.dart';

class DiscoverCubit extends Cubit<DiscoverState> {
  DiscoverCubit(this._repository) : super(const DiscoverState());

  final MovieRepository _repository;

  Future<void> initialize({
    int? initialGenreId,
    String? initialQuery,
  }) async {
    emit(
      state.copyWith(
        status: DiscoverStatus.loading,
        selectedGenreId: initialGenreId,
        clearSelectedGenreId: initialGenreId == null,
        query: (initialQuery ?? '').trim(),
        clearError: true,
      ),
    );

    try {
      final genresFuture = _repository.getGenres();
      final trimmedQuery = (initialQuery ?? '').trim();
      final moviesFuture = trimmedQuery.isNotEmpty
          ? _repository.searchMovies(query: trimmedQuery, page: 1)
          : _repository.discoverMovies(
              page: 1,
              withGenres: initialGenreId != null ? [initialGenreId] : null,
            );

      final results = await Future.wait<Object>([genresFuture, moviesFuture]);
      final genreList = results[0] as dynamic;
      final moviePage = results[1] as Movie;

      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          genres: genreList.genres,
          movies: moviePage.results,
          currentPage: moviePage.page,
          totalPages: moviePage.totalPages,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: DiscoverStatus.error,
          errorMessage: _formatError(error),
        ),
      );
    }
  }

  Future<void> searchMovies(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      await discoverMovies(genreId: state.selectedGenreId);
      return;
    }

    emit(
      state.copyWith(
        status: DiscoverStatus.loading,
        query: trimmed,
        clearSelectedGenreId: true,
        movies: const [],
        currentPage: 1,
        totalPages: 1,
        clearError: true,
      ),
    );

    try {
      final response = await _repository.searchMovies(
        query: trimmed,
        page: 1,
      );
      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          movies: response.results,
          currentPage: response.page,
          totalPages: response.totalPages,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: DiscoverStatus.error,
          errorMessage: _formatError(error),
        ),
      );
    }
  }

  Future<void> discoverMovies({int? genreId}) async {
    emit(
      state.copyWith(
        status: DiscoverStatus.loading,
        query: '',
        selectedGenreId: genreId,
        clearSelectedGenreId: genreId == null,
        movies: const [],
        currentPage: 1,
        totalPages: 1,
        clearError: true,
      ),
    );

    try {
      final response = await _repository.discoverMovies(
        page: 1,
        withGenres: genreId != null ? [genreId] : null,
      );
      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          movies: response.results,
          currentPage: response.page,
          totalPages: response.totalPages,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: DiscoverStatus.error,
          errorMessage: _formatError(error),
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.status == DiscoverStatus.loading ||
        state.status == DiscoverStatus.loadingMore ||
        !state.hasMore) {
      return;
    }

    final nextPage = state.currentPage + 1;
    emit(
      state.copyWith(
        status: DiscoverStatus.loadingMore,
        clearError: true,
      ),
    );

    try {
      final response = state.query.isNotEmpty
          ? await _repository.searchMovies(query: state.query, page: nextPage)
          : await _repository.discoverMovies(
              page: nextPage,
              withGenres: state.selectedGenreId != null
                  ? [state.selectedGenreId!]
                  : null,
            );

      final existingIds = state.movies.map((m) => m.id).toSet();
      final combined = [
        ...state.movies,
        ...response.results.where((m) => !existingIds.contains(m.id)),
      ];

      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          movies: combined,
          currentPage: response.page,
          totalPages: response.totalPages,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: DiscoverStatus.loaded,
          errorMessage: _formatError(error),
        ),
      );
    }
  }

  String _formatError(Object error) {
    if (error is TmdbApiException) return error.message;
    return error.toString();
  }
}

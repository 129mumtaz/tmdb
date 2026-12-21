import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tmdbb/data/network/tmdb_api_exception.dart';
import 'package:tmdbb/data/repositories/movie_repository.dart';
import 'package:tmdbb/logic/home/home_state.dart';
import 'package:tmdbb/model/movie_list.dart';
import 'package:tmdbb/model/now_playing.dart';
import 'package:tmdbb/model/popular.dart';
import 'package:tmdbb/model/top_rated.dart';
import 'package:tmdbb/model/upcoming.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeState());

  final MovieRepository _repository;

  Future<void> loadHome() async {
    emit(state.copyWith(status: HomeStatus.loading, clearError: true));
    try {
      final results = await Future.wait<Object>([
        _repository.getNowPlaying(),
        _repository.getPopular(),
        _repository.getTopRated(),
        _repository.getUpcoming(),
        _repository.getGenres(),
      ]);

      final nowPlaying = results[0] as NowPlaying;
      final popular = results[1] as Popular;
      final topRated = results[2] as TopRated;
      final upcoming = results[3] as Upcoming;
      final genreList = results[4] as MovieList;

      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          nowPlaying: nowPlaying.results,
          popular: popular.results,
          topRated: topRated.results,
          upcoming: upcoming.results,
          genres: genreList.genres,
          clearSelectedGenre: true,
          filteredMovies: const [],
          isFiltering: false,
          clearFilterError: true,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: HomeStatus.error,
          errorMessage: _formatError(error),
        ),
      );
    }
  }

  Future<void> selectGenre(Genre? genre) async {
    if (genre == null) {
      emit(
        state.copyWith(
          clearSelectedGenre: true,
          filteredMovies: const [],
          isFiltering: false,
          clearFilterError: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        selectedGenre: genre,
        isFiltering: true,
        clearFilterError: true,
      ),
    );

    try {
      final discovered = await _repository.discoverMovies(
        withGenres: [genre.id],
      );
      emit(
        state.copyWith(
          selectedGenre: genre,
          filteredMovies: discovered.results,
          isFiltering: false,
          clearFilterError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isFiltering: false,
          filterErrorMessage: _formatError(error),
        ),
      );
    }
  }

  String _formatError(Object error) {
    if (error is TmdbApiException) return error.message;
    return error.toString();
  }
}

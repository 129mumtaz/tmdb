import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tmdbb/data/network/tmdb_api_exception.dart';
import 'package:tmdbb/data/repositories/movie_repository.dart';
import 'package:tmdbb/logic/movie_detail/movie_detail_state.dart';
import 'package:tmdbb/model/movie_details.dart';
import 'package:tmdbb/model/movie_images.dart';
import 'package:tmdbb/model/movie_videos.dart';

class MovieDetailCubit extends Cubit<MovieDetailState> {
  MovieDetailCubit(this._repository) : super(const MovieDetailState());

  final MovieRepository _repository;

  Future<void> loadMovieDetail(int movieId) async {
    emit(state.copyWith(status: MovieDetailStatus.loading, clearError: true));
    try {
      final results = await Future.wait<Object>([
        _repository.getMovieDetails(movieId),
        _repository.getMovieImages(movieId),
        _repository.getMovieVideos(movieId),
      ]);

      emit(
        state.copyWith(
          status: MovieDetailStatus.loaded,
          details: results[0] as MovieDetails,
          images: results[1] as MovieImages,
          videos: results[2] as MovieVideos,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: MovieDetailStatus.error,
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

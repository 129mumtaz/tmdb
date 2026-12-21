import 'package:tmdbb/data/network/tmdb_api_client.dart';
import 'package:tmdbb/model/movie.dart';
import 'package:tmdbb/model/movie_details.dart';
import 'package:tmdbb/model/movie_images.dart';
import 'package:tmdbb/model/movie_list.dart';
import 'package:tmdbb/model/movie_videos.dart';
import 'package:tmdbb/model/now_playing.dart';
import 'package:tmdbb/model/popular.dart';
import 'package:tmdbb/model/top_rated.dart';
import 'package:tmdbb/model/upcoming.dart';

/// Repository abstracting TMDB movie data access for Cubits.
class MovieRepository {
  MovieRepository({TmdbApiClient? apiClient})
      : _apiClient = apiClient ?? TmdbApiClient();

  final TmdbApiClient _apiClient;

  Future<NowPlaying> getNowPlaying({int page = 1}) =>
      _apiClient.getNowPlaying(page: page);

  Future<Popular> getPopular({int page = 1}) =>
      _apiClient.getPopular(page: page);

  Future<TopRated> getTopRated({int page = 1}) =>
      _apiClient.getTopRated(page: page);

  Future<Upcoming> getUpcoming({int page = 1}) =>
      _apiClient.getUpcoming(page: page);

  Future<MovieList> getGenres() => _apiClient.getMovieGenres();

  Future<Movie> searchMovies({
    required String query,
    int page = 1,
  }) =>
      _apiClient.searchMovies(query: query, page: page);

  Future<Movie> discoverMovies({
    int page = 1,
    List<int>? withGenres,
    String sortBy = 'popularity.desc',
  }) =>
      _apiClient.discoverMovies(
        page: page,
        withGenres: withGenres,
        sortBy: sortBy,
      );

  Future<MovieDetails> getMovieDetails(int movieId) =>
      _apiClient.getMovieDetails(movieId);

  Future<MovieImages> getMovieImages(int movieId) =>
      _apiClient.getMovieImages(movieId);

  Future<MovieVideos> getMovieVideos(int movieId) =>
      _apiClient.getMovieVideos(movieId);
}

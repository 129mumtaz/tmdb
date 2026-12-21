import 'package:dio/dio.dart';
import 'package:tmdbb/core/config/env_config.dart';
import 'package:tmdbb/data/network/tmdb_api_exception.dart';
import 'package:tmdbb/model/movie.dart';
import 'package:tmdbb/model/movie_details.dart';
import 'package:tmdbb/model/movie_images.dart';
import 'package:tmdbb/model/movie_list.dart';
import 'package:tmdbb/model/movie_videos.dart';
import 'package:tmdbb/model/now_playing.dart';
import 'package:tmdbb/model/popular.dart';
import 'package:tmdbb/model/top_rated.dart';
import 'package:tmdbb/model/upcoming.dart';

/// Dio-based TMDB API v3 client supporting Bearer token auth with `api_key` fallback.
class TmdbApiClient {
  TmdbApiClient({
    Dio? dio,
    EnvConfig? envConfig,
  })  : _envConfig = envConfig ?? EnvConfig.fromDotEnv(),
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: (envConfig ?? EnvConfig.fromDotEnv()).tmdbBaseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {'Accept': 'application/json'},
              ),
            ) {
    if (_dio.options.baseUrl.isEmpty) {
      _dio.options.baseUrl = _envConfig.tmdbBaseUrl;
    }
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_envConfig.hasReadAccessToken) {
            options.headers['Authorization'] =
                'Bearer ${_envConfig.tmdbReadAccessToken}';
          } else if (_envConfig.hasApiKey) {
            options.queryParameters = {
              ...options.queryParameters,
              'api_key': _envConfig.tmdbApiKey,
            };
          } else {
            handler.reject(
              DioException(
                requestOptions: options,
                error: const TmdbApiException(
                  message:
                      'TMDB credentials missing in .env (TMDB_READ_ACCESS_TOKEN or TMDB_API_KEY).',
                ),
                type: DioExceptionType.unknown,
              ),
            );
            return;
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  final EnvConfig _envConfig;

  Dio get dio => _dio;

  Future<T> _get<T>(
    String path,
    T Function(Map<String, dynamic>) parser, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return parser(data);
      }
      throw const TmdbApiException(
        message: 'Unexpected response format from TMDB.',
      );
    } on DioException catch (error) {
      if (error.error is TmdbApiException) {
        throw error.error! as TmdbApiException;
      }
      throw TmdbApiException.fromDioException(error);
    } on TmdbApiException {
      rethrow;
    } catch (error) {
      throw TmdbApiException(message: 'Failed to parse TMDB response: $error');
    }
  }

  /// 1. `GET /movie/now_playing`
  Future<NowPlaying> getNowPlaying({
    int page = 1,
    String language = 'en-US',
  }) {
    return _get(
      '/movie/now_playing',
      NowPlaying.fromJson,
      queryParameters: {'page': page, 'language': language},
    );
  }

  /// 2. `GET /movie/popular`
  Future<Popular> getPopular({
    int page = 1,
    String language = 'en-US',
  }) {
    return _get(
      '/movie/popular',
      Popular.fromJson,
      queryParameters: {'page': page, 'language': language},
    );
  }

  /// 3. `GET /movie/top_rated`
  Future<TopRated> getTopRated({
    int page = 1,
    String language = 'en-US',
  }) {
    return _get(
      '/movie/top_rated',
      TopRated.fromJson,
      queryParameters: {'page': page, 'language': language},
    );
  }

  /// 4. `GET /movie/upcoming`
  Future<Upcoming> getUpcoming({
    int page = 1,
    String language = 'en-US',
  }) {
    return _get(
      '/movie/upcoming',
      Upcoming.fromJson,
      queryParameters: {'page': page, 'language': language},
    );
  }

  /// 5. `GET /genre/movie/list`
  Future<MovieList> getMovieGenres({String language = 'en-US'}) {
    return _get(
      '/genre/movie/list',
      MovieList.fromJson,
      queryParameters: {'language': language},
    );
  }

  /// 6. `GET /search/movie`
  Future<Movie> searchMovies({
    required String query,
    int page = 1,
    bool includeAdult = false,
    String language = 'en-US',
  }) {
    return _get(
      '/search/movie',
      Movie.fromJson,
      queryParameters: {
        'query': query,
        'page': page,
        'include_adult': includeAdult,
        'language': language,
      },
    );
  }

  /// 7. `GET /discover/movie`
  Future<Movie> discoverMovies({
    int page = 1,
    List<int>? withGenres,
    String sortBy = 'popularity.desc',
    bool includeAdult = false,
    String language = 'en-US',
  }) {
    final params = <String, dynamic>{
      'page': page,
      'sort_by': sortBy,
      'include_adult': includeAdult,
      'language': language,
    };
    if (withGenres != null && withGenres.isNotEmpty) {
      params['with_genres'] = withGenres.join(',');
    }
    return _get(
      '/discover/movie',
      Movie.fromJson,
      queryParameters: params,
    );
  }

  /// 8. `GET /movie/{movie_id}`
  Future<MovieDetails> getMovieDetails(
    int movieId, {
    String language = 'en-US',
  }) {
    return _get(
      '/movie/$movieId',
      MovieDetails.fromJson,
      queryParameters: {'language': language},
    );
  }

  /// 9. `GET /movie/{movie_id}/images`
  Future<MovieImages> getMovieImages(int movieId) {
    return _get(
      '/movie/$movieId/images',
      MovieImages.fromJson,
    );
  }

  /// 10. `GET /movie/{movie_id}/videos`
  Future<MovieVideos> getMovieVideos(
    int movieId, {
    String language = 'en-US',
  }) {
    return _get(
      '/movie/$movieId/videos',
      MovieVideos.fromJson,
      queryParameters: {'language': language},
    );
  }
}

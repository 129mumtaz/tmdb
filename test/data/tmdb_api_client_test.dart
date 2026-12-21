import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tmdbb/core/config/env_config.dart';
import 'package:tmdbb/data/network/tmdb_api_client.dart';
import 'package:tmdbb/data/network/tmdb_api_exception.dart';

class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

class FakeRequestOptions extends Fake implements RequestOptions {}

ResponseBody _jsonResponse(Map<String, dynamic> body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeRequestOptions());
  });

  group('EnvConfig', () {
    test('reads credentials exclusively from dotenv without hardcoding', () {
      dotenv.testLoad(
        fileInput: '''
TMDB_READ_ACCESS_TOKEN=test_bearer_token
TMDB_API_KEY=test_api_key
TMDB_BASE_URL=https://api.themoviedb.org/3/
TMDB_IMAGE_BASE_URL=https://image.tmdb.org/t/p/
''',
      );

      final config = EnvConfig.fromDotEnv();
      expect(config.tmdbReadAccessToken, 'test_bearer_token');
      expect(config.tmdbApiKey, 'test_api_key');
      expect(config.tmdbBaseUrl, 'https://api.themoviedb.org/3');
      expect(config.tmdbImageBaseUrl, 'https://image.tmdb.org/t/p');
      expect(
        config.posterUrl('/abc.jpg'),
        'https://image.tmdb.org/t/p/w500/abc.jpg',
      );
      expect(
        config.backdropUrl('xyz.jpg', size: 'original'),
        'https://image.tmdb.org/t/p/original/xyz.jpg',
      );
      expect(config.posterUrl(null), isNull);
      expect(config.backdropUrl('  '), isNull);
    });

    test('returns empty credentials when .env has no secrets', () {
      dotenv.testLoad(fileInput: '');
      final config = EnvConfig.fromDotEnv();
      expect(config.tmdbReadAccessToken, isEmpty);
      expect(config.tmdbApiKey, isEmpty);
      expect(config.hasCredentials, isFalse);
    });
  });

  group('TmdbApiClient', () {
    late MockHttpClientAdapter adapter;

    setUp(() {
      adapter = MockHttpClientAdapter();
    });

    TmdbApiClient createClient(Map<String, String> env) {
      final config = EnvConfig.fromMap(env);
      final dio = Dio(BaseOptions(baseUrl: config.tmdbBaseUrl))
        ..httpClientAdapter = adapter;
      return TmdbApiClient(dio: dio, envConfig: config);
    }

    test('sends Authorization Bearer header when TMDB_READ_ACCESS_TOKEN is set',
        () async {
      RequestOptions? captured;
      when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
        captured = invocation.positionalArguments[0] as RequestOptions;
        return _jsonResponse({'genres': []});
      });

      final client = createClient({
        'TMDB_READ_ACCESS_TOKEN': 'my_token',
        'TMDB_API_KEY': 'my_key',
      });

      await client.getMovieGenres();

      expect(captured?.headers['Authorization'], 'Bearer my_token');
      expect(captured?.queryParameters.containsKey('api_key'), isFalse);
    });

    test('falls back to api_key query parameter when Bearer token is missing',
        () async {
      RequestOptions? captured;
      when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
        captured = invocation.positionalArguments[0] as RequestOptions;
        return _jsonResponse({'genres': []});
      });

      final client = createClient({'TMDB_API_KEY': 'fallback_key'});

      await client.getMovieGenres();

      expect(captured?.headers['Authorization'], isNull);
      expect(captured?.queryParameters['api_key'], 'fallback_key');
    });

    test('throws TmdbApiException when both credentials are missing', () async {
      final client = createClient({});

      await expectLater(
        () => client.getMovieGenres(),
        throwsA(isA<TmdbApiException>()),
      );
      verifyNever(() => adapter.fetch(any(), any(), any()));
    });

    test('integrates all 10 TMDB endpoints with expected paths and parameters',
        () async {
      final paths = <String>[];
      final queries = <Map<String, dynamic>>[];

      when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
        final req = invocation.positionalArguments[0] as RequestOptions;
        paths.add(req.path);
        queries.add(Map<String, dynamic>.from(req.queryParameters));

        if (req.path == '/genre/movie/list') {
          return _jsonResponse({
            'genres': [
              {'id': 28, 'name': 'Action'},
            ],
          });
        }
        if (req.path == '/movie/42') {
          return _jsonResponse({
            'id': 42,
            'title': 'Blade Runner',
            'genres': [],
            'production_companies': [],
            'production_countries': [],
            'spoken_languages': [],
          });
        }
        if (req.path == '/movie/42/images') {
          return _jsonResponse({
            'id': 42,
            'backdrops': [],
            'logos': [],
            'posters': [],
          });
        }
        if (req.path == '/movie/42/videos') {
          return _jsonResponse({'id': 42, 'results': []});
        }
        return _jsonResponse({
          'page': 1,
          'results': [
            {'id': 42, 'title': 'Blade Runner'},
          ],
          'total_pages': 2,
          'total_results': 20,
        });
      });

      final client = createClient({'TMDB_READ_ACCESS_TOKEN': 'tok'});

      final nowPlaying = await client.getNowPlaying(page: 1);
      final popular = await client.getPopular(page: 2);
      final topRated = await client.getTopRated(page: 1);
      final upcoming = await client.getUpcoming(page: 1);
      final genres = await client.getMovieGenres();
      final searched = await client.searchMovies(query: 'Blade', page: 1);
      final discovered = await client.discoverMovies(
        page: 3,
        withGenres: [28, 878],
      );
      final details = await client.getMovieDetails(42);
      final images = await client.getMovieImages(42);
      final videos = await client.getMovieVideos(42);

      expect(paths, [
        '/movie/now_playing',
        '/movie/popular',
        '/movie/top_rated',
        '/movie/upcoming',
        '/genre/movie/list',
        '/search/movie',
        '/discover/movie',
        '/movie/42',
        '/movie/42/images',
        '/movie/42/videos',
      ]);

      expect(nowPlaying.results.single.title, 'Blade Runner');
      expect(popular.results.single.id, 42);
      expect(topRated.results.single.id, 42);
      expect(upcoming.results.single.id, 42);
      expect(genres.genres.single.name, 'Action');
      expect(searched.results.single.id, 42);
      expect(queries[5]['query'], 'Blade');
      expect(discovered.results.single.id, 42);
      expect(queries[6]['with_genres'], '28,878');
      expect(queries[6]['page'], 3);
      expect(details.title, 'Blade Runner');
      expect(images.id, 42);
      expect(videos.id, 42);
    });

    test('parses TMDB server error message into TmdbApiException', () async {
      when(() => adapter.fetch(any(), any(), any())).thenAnswer(
        (_) async => _jsonResponse(
          {'status_code': 7, 'status_message': 'Invalid API key.'},
          statusCode: 401,
        ),
      );

      final client = createClient({'TMDB_READ_ACCESS_TOKEN': 'bad_token'});

      await expectLater(
        () => client.getPopular(),
        throwsA(
          isA<TmdbApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.message, 'message', 'Invalid API key.'),
        ),
      );
    });

    test('handles stream cancellation / connection errors as TmdbApiException',
        () async {
      when(() => adapter.fetch(any(), Stream<Uint8List>.empty(), any()))
          .thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/movie/popular'),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      when(() => adapter.fetch(any(), any(), any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/movie/popular'),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final client = createClient({'TMDB_READ_ACCESS_TOKEN': 'tok'});

      await expectLater(
        () => client.getPopular(),
        throwsA(
          isA<TmdbApiException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.connectionTimeout,
          ),
        ),
      );
    });
  });
}

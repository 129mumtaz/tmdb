import 'package:flutter_test/flutter_test.dart';
import 'package:tmdbb/model/movie.dart';
import 'package:tmdbb/model/movie_details.dart';
import 'package:tmdbb/model/movie_images.dart';
import 'package:tmdbb/model/movie_list.dart';
import 'package:tmdbb/model/movie_videos.dart';
import 'package:tmdbb/model/now_playing.dart';
import 'package:tmdbb/model/popular.dart';
import 'package:tmdbb/model/top_rated.dart';
import 'package:tmdbb/model/upcoming.dart';

void main() {
  Map<String, dynamic> sampleMovieJson({
    int id = 101,
    String title = 'Dune: Part Two',
    String? posterPath = '/poster.jpg',
    String? backdropPath = '/backdrop.jpg',
    String? releaseDate = '2024-02-27',
    String originalLanguage = 'en',
  }) {
    return {
      'adult': false,
      'backdrop_path': backdropPath,
      'genre_ids': [878, 12],
      'id': id,
      'original_language': originalLanguage,
      'original_title': title,
      'overview': 'Paul Atreides unites with the Fremen.',
      'popularity': 1234.5,
      'poster_path': posterPath,
      'release_date': releaseDate,
      'title': title,
      'video': false,
      'vote_average': 8.3,
      'vote_count': 4200,
    };
  }

  group('TMDB 9 Models JSON parsing & edge cases', () {
    test('NowPlaying parses dates and movie results safely', () {
      final model = NowPlaying.fromJson({
        'dates': {'maximum': '2024-04-10', 'minimum': '2024-03-01'},
        'page': 1,
        'results': [sampleMovieJson()],
        'total_pages': 3,
        'total_results': 60,
      });

      expect(model.page, 1);
      expect(model.totalPages, 3);
      expect(model.dates?.maximum, DateTime(2024, 4, 10));
      expect(model.results.single.title, 'Dune: Part Two');
      expect(model.results.single.originalLanguage, OriginalLanguage.en);
      expect(model.results.single.releaseYear, '2024');
    });

    test('Popular, TopRated, and Upcoming parse paginated lists', () {
      final popular = Popular.fromJson({
        'page': 2,
        'results': [sampleMovieJson(id: 1)],
        'total_pages': 10,
        'total_results': 200,
      });
      final topRated = TopRated.fromJson({
        'page': 1,
        'results': [sampleMovieJson(id: 2)],
        'total_pages': 5,
        'total_results': 100,
      });
      final upcoming = Upcoming.fromJson({
        'dates': {'maximum': '', 'minimum': null},
        'page': 1,
        'results': [sampleMovieJson(id: 3)],
        'total_pages': 2,
        'total_results': 40,
      });

      expect(popular.page, 2);
      expect(popular.results.single.id, 1);
      expect(topRated.results.single.id, 2);
      expect(upcoming.dates?.maximum, isNull);
      expect(upcoming.dates?.minimum, isNull);
      expect(upcoming.results.single.id, 3);
    });

    test('MovieList parses genres and handles missing fields safely', () {
      final list = MovieList.fromJson({
        'genres': [
          {'id': 28, 'name': 'Action'},
          {'id': 878, 'name': null},
        ],
      });

      expect(list.genres.length, 2);
      expect(list.genres.first, const Genre(id: 28, name: 'Action'));
      expect(list.genres.last.name, 'Unknown');
    });

    test('Movie handles null paths, empty release_date, and enum fallback', () {
      final movie = Movie.fromJson({
        'page': 1,
        'results': [
          sampleMovieJson(
            posterPath: null,
            backdropPath: null,
            releaseDate: '',
            originalLanguage: 'tlh', // unknown Klingon code
          ),
        ],
        'total_pages': 2,
        'total_results': 25,
      });

      final item = movie.results.single;
      expect(movie.hasMore, isTrue);
      expect(item.posterPath, isNull);
      expect(item.backdropPath, isNull);
      expect(item.releaseDate, isNull);
      expect(item.releaseYear, 'TBA');
      expect(item.originalLanguage, OriginalLanguage.unknown);
      expect(item.originalLanguageCode, 'tlh');
    });

    test('MovieDetails parses production stats and handles empty runtime/date', () {
      final details = MovieDetails.fromJson({
        'adult': false,
        'backdrop_path': '/bd.jpg',
        'belongs_to_collection': {
          'id': 726871,
          'name': 'Dune Collection',
          'poster_path': null,
          'backdrop_path': null,
        },
        'budget': 190000000,
        'genres': [
          {'id': 878, 'name': 'Science Fiction'},
        ],
        'id': 693134,
        'origin_country': ['US'],
        'original_language': 'en',
        'original_title': 'Dune: Part Two',
        'overview': 'Epic sequel.',
        'popularity': 900.1,
        'poster_path': '/ps.jpg',
        'production_companies': [
          {
            'id': 923,
            'logo_path': null,
            'name': 'Legendary Pictures',
            'origin_country': 'US',
          },
        ],
        'production_countries': [
          {'iso_3166_1': 'US', 'name': 'United States of America'},
        ],
        'release_date': '',
        'revenue': 714000000,
        'runtime': 166,
        'spoken_languages': [
          {'english_name': 'English', 'iso_639_1': 'en', 'name': 'English'},
        ],
        'status': 'Released',
        'tagline': 'Long live the fighters.',
        'title': 'Dune: Part Two',
        'video': false,
        'vote_average': 8.4,
        'vote_count': 5100,
      });

      expect(details.id, 693134);
      expect(details.releaseDate, isNull);
      expect(details.releaseYear, 'TBA');
      expect(details.formattedRuntime, '2h 46m');
      expect(details.belongsToCollection?.name, 'Dune Collection');
      expect(details.productionCompanies.single.name, 'Legendary Pictures');
      expect(details.productionCompanies.single.logoPath, isNull);
    });

    test('MovieImages parses backdrops, logos, and posters with null file_path', () {
      final images = MovieImages.fromJson({
        'id': 693134,
        'backdrops': [
          {
            'aspect_ratio': 1.778,
            'height': 1080,
            'iso_639_1': null,
            'file_path': '/backdrop1.jpg',
            'vote_average': 5.3,
            'vote_count': 12,
            'width': 1920,
          },
        ],
        'logos': [],
        'posters': [
          {
            'aspect_ratio': 0.667,
            'height': 1500,
            'iso_639_1': 'en',
            'file_path': null,
            'vote_average': 0,
            'vote_count': 0,
            'width': 1000,
          },
        ],
      });

      expect(images.id, 693134);
      expect(images.backdrops.single.filePath, '/backdrop1.jpg');
      expect(images.posters.single.filePath, isNull);
      expect(images.isEmpty, isFalse);
    });

    test('MovieVideos parses YouTube trailers and falls back for unknown enums', () {
      final videos = MovieVideos.fromJson({
        'id': 693134,
        'results': [
          {
            'iso_639_1': 'en',
            'iso_3166_1': 'US',
            'name': 'Official Trailer',
            'key': 'Way9Dexny3w',
            'site': 'YouTube',
            'size': 1080,
            'type': 'Trailer',
            'official': true,
            'published_at': '2023-12-12T17:00:00.000Z',
            'id': 'v1',
          },
          {
            'iso_639_1': 'en',
            'iso_3166_1': 'US',
            'name': 'Special Clip',
            'key': 'abc123',
            'site': 'CustomHost',
            'size': 720,
            'type': 'SpecialPromo',
            'official': false,
            'published_at': '',
            'id': 'v2',
          },
        ],
      });

      final yt = videos.results.first;
      expect(yt.site, VideoSite.youtube);
      expect(yt.type, VideoType.trailer);
      expect(yt.isYouTube, isTrue);
      expect(yt.youtubeUrl, 'https://www.youtube.com/watch?v=Way9Dexny3w');

      final fallback = videos.results.last;
      expect(fallback.site, VideoSite.unknown);
      expect(fallback.type, VideoType.unknown);
      expect(fallback.publishedAt, isNull);
      expect(fallback.isYouTube, isFalse);
      expect(fallback.youtubeUrl, isNull);
    });
  });
}

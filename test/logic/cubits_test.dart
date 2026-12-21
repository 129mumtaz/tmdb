import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tmdbb/data/network/tmdb_api_exception.dart';
import 'package:tmdbb/data/repositories/movie_repository.dart';
import 'package:tmdbb/logic/discover/discover_cubit.dart';
import 'package:tmdbb/logic/discover/discover_state.dart';
import 'package:tmdbb/logic/home/home_cubit.dart';
import 'package:tmdbb/logic/home/home_state.dart';
import 'package:tmdbb/logic/movie_detail/movie_detail_cubit.dart';
import 'package:tmdbb/logic/movie_detail/movie_detail_state.dart';
import 'package:tmdbb/model/movie.dart';
import 'package:tmdbb/model/movie_details.dart';
import 'package:tmdbb/model/movie_images.dart';
import 'package:tmdbb/model/movie_list.dart';
import 'package:tmdbb/model/movie_videos.dart';
import 'package:tmdbb/model/now_playing.dart';
import 'package:tmdbb/model/popular.dart';
import 'package:tmdbb/model/top_rated.dart';
import 'package:tmdbb/model/upcoming.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

MovieResult _movie(int id, String title) => MovieResult(
      adult: false,
      backdropPath: '/bd_$id.jpg',
      genreIds: const [28],
      id: id,
      originalLanguage: OriginalLanguage.en,
      originalLanguageCode: 'en',
      originalTitle: title,
      overview: 'Overview for $title',
      popularity: 100,
      posterPath: '/ps_$id.jpg',
      releaseDate: DateTime(2024, 5, 1),
      releaseDateRaw: '2024-05-01',
      title: title,
      video: false,
      voteAverage: 8.2,
      voteCount: 500,
    );

void main() {
  late MockMovieRepository repository;

  setUp(() {
    repository = MockMovieRepository();
  });

  group('HomeCubit', () {
    const actionGenre = Genre(id: 28, name: 'Action');
    final movieA = _movie(1, 'Mad Max');
    final movieB = _movie(2, 'Interstellar');

    blocTest<HomeCubit, HomeState>(
      'loadHome emits loading then loaded with all 5 parallel datasets',
      build: () {
        when(() => repository.getNowPlaying()).thenAnswer(
          (_) async => NowPlaying(
            page: 1,
            results: [movieA],
            totalPages: 1,
            totalResults: 1,
          ),
        );
        when(() => repository.getPopular()).thenAnswer(
          (_) async => Popular(
            page: 1,
            results: [movieB],
            totalPages: 1,
            totalResults: 1,
          ),
        );
        when(() => repository.getTopRated()).thenAnswer(
          (_) async => TopRated(
            page: 1,
            results: [movieB],
            totalPages: 1,
            totalResults: 1,
          ),
        );
        when(() => repository.getUpcoming()).thenAnswer(
          (_) async => Upcoming(
            page: 1,
            results: [movieA],
            totalPages: 1,
            totalResults: 1,
          ),
        );
        when(() => repository.getGenres()).thenAnswer(
          (_) async => const MovieList(genres: [actionGenre]),
        );
        return HomeCubit(repository);
      },
      act: (cubit) => cubit.loadHome(),
      expect: () => [
        const HomeState(status: HomeStatus.loading),
        HomeState(
          status: HomeStatus.loaded,
          nowPlaying: [movieA],
          popular: [movieB],
          topRated: [movieB],
          upcoming: [movieA],
          genres: const [actionGenre],
        ),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'loadHome emits error when repository fails',
      build: () {
        when(() => repository.getNowPlaying()).thenThrow(
          const TmdbApiException(message: 'Network down'),
        );
        when(() => repository.getPopular()).thenAnswer(
          (_) async => const Popular(
            page: 1,
            results: [],
            totalPages: 1,
            totalResults: 0,
          ),
        );
        when(() => repository.getTopRated()).thenAnswer(
          (_) async => const TopRated(
            page: 1,
            results: [],
            totalPages: 1,
            totalResults: 0,
          ),
        );
        when(() => repository.getUpcoming()).thenAnswer(
          (_) async => const Upcoming(
            page: 1,
            results: [],
            totalPages: 1,
            totalResults: 0,
          ),
        );
        when(() => repository.getGenres()).thenAnswer(
          (_) async => const MovieList(genres: []),
        );
        return HomeCubit(repository);
      },
      act: (cubit) => cubit.loadHome(),
      expect: () => [
        const HomeState(status: HomeStatus.loading),
        const HomeState(
          status: HomeStatus.error,
          errorMessage: 'Network down',
        ),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'selectGenre fetches discoverMovies and null clears filter',
      build: () {
        when(() => repository.discoverMovies(withGenres: [28])).thenAnswer(
          (_) async => Movie(
            page: 1,
            results: [movieA],
            totalPages: 1,
            totalResults: 1,
          ),
        );
        return HomeCubit(repository);
      },
      seed: () => HomeState(
        status: HomeStatus.loaded,
        genres: const [actionGenre],
        nowPlaying: [movieB],
      ),
      act: (cubit) async {
        await cubit.selectGenre(actionGenre);
        await cubit.selectGenre(null);
      },
      expect: () => [
        HomeState(
          status: HomeStatus.loaded,
          genres: const [actionGenre],
          nowPlaying: [movieB],
          selectedGenre: actionGenre,
          isFiltering: true,
        ),
        HomeState(
          status: HomeStatus.loaded,
          genres: const [actionGenre],
          nowPlaying: [movieB],
          selectedGenre: actionGenre,
          filteredMovies: [movieA],
          isFiltering: false,
        ),
        HomeState(
          status: HomeStatus.loaded,
          genres: const [actionGenre],
          nowPlaying: [movieB],
          selectedGenre: null,
          filteredMovies: const [],
          isFiltering: false,
        ),
      ],
    );
  });

  group('DiscoverCubit', () {
    final movie1 = _movie(10, 'Arrival');
    final movie2 = _movie(20, 'Blade Runner 2049');
    const scifiGenre = Genre(id: 878, name: 'Sci-Fi');

    blocTest<DiscoverCubit, DiscoverState>(
      'searchMovies fetches matching movies and loadMore appends next page',
      build: () {
        when(() => repository.searchMovies(query: 'Blade', page: 1)).thenAnswer(
          (_) async => Movie(
            page: 1,
            results: [movie1],
            totalPages: 2,
            totalResults: 2,
          ),
        );
        when(() => repository.searchMovies(query: 'Blade', page: 2)).thenAnswer(
          (_) async => Movie(
            page: 2,
            results: [movie1, movie2],
            totalPages: 2,
            totalResults: 2,
          ),
        );
        return DiscoverCubit(repository);
      },
      act: (cubit) async {
        await cubit.searchMovies('Blade');
        await cubit.loadMore();
      },
      expect: () => [
        const DiscoverState(
          status: DiscoverStatus.loading,
          query: 'Blade',
        ),
        DiscoverState(
          status: DiscoverStatus.loaded,
          query: 'Blade',
          movies: [movie1],
          currentPage: 1,
          totalPages: 2,
        ),
        DiscoverState(
          status: DiscoverStatus.loadingMore,
          query: 'Blade',
          movies: [movie1],
          currentPage: 1,
          totalPages: 2,
        ),
        DiscoverState(
          status: DiscoverStatus.loaded,
          query: 'Blade',
          movies: [movie1, movie2],
          currentPage: 2,
          totalPages: 2,
        ),
      ],
    );

    blocTest<DiscoverCubit, DiscoverState>(
      'initialize loads genres and discoverMovies',
      build: () {
        when(() => repository.getGenres()).thenAnswer(
          (_) async => const MovieList(genres: [scifiGenre]),
        );
        when(() => repository.discoverMovies(page: 1, withGenres: [878]))
            .thenAnswer(
          (_) async => Movie(
            page: 1,
            results: [movie2],
            totalPages: 1,
            totalResults: 1,
          ),
        );
        return DiscoverCubit(repository);
      },
      act: (cubit) => cubit.initialize(initialGenreId: 878),
      expect: () => [
        const DiscoverState(
          status: DiscoverStatus.loading,
          selectedGenreId: 878,
        ),
        DiscoverState(
          status: DiscoverStatus.loaded,
          selectedGenreId: 878,
          genres: const [scifiGenre],
          movies: [movie2],
          currentPage: 1,
          totalPages: 1,
        ),
      ],
    );
  });

  group('MovieDetailCubit', () {
    final details = MovieDetails(
      adult: false,
      backdropPath: '/bd.jpg',
      budget: 165000000,
      genres: const [Genre(id: 878, name: 'Sci-Fi')],
      id: 157336,
      originCountry: const ['US'],
      originalLanguage: 'en',
      originalTitle: 'Interstellar',
      overview: 'A team of explorers travel through a wormhole in space.',
      popularity: 180.0,
      posterPath: '/ps.jpg',
      productionCompanies: const [
        ProductionCompany(
          id: 923,
          name: 'Syncopy',
          originCountry: 'GB',
        ),
      ],
      productionCountries: const [],
      releaseDate: DateTime(2014, 11, 5),
      releaseDateRaw: '2014-11-05',
      revenue: 701729206,
      runtime: 169,
      spokenLanguages: const [],
      status: 'Released',
      tagline: 'Mankind was born on Earth. It was never meant to die here.',
      title: 'Interstellar',
      video: false,
      voteAverage: 8.6,
      voteCount: 34000,
    );

    const images = MovieImages(
      id: 157336,
      backdrops: [],
      logos: [],
      posters: [],
    );

    const videos = MovieVideos(
      id: 157336,
      results: [
        VideoItem(
          iso6391: 'en',
          iso31661: 'US',
          name: 'Main Trailer',
          key: 'zSWdZVtXT7E',
          site: VideoSite.youtube,
          siteRaw: 'YouTube',
          size: 1080,
          type: VideoType.trailer,
          typeRaw: 'Trailer',
          official: true,
          id: 'vid1',
        ),
      ],
    );

    blocTest<MovieDetailCubit, MovieDetailState>(
      'loadMovieDetail emits loading then loaded on success',
      build: () {
        when(() => repository.getMovieDetails(157336))
            .thenAnswer((_) async => details);
        when(() => repository.getMovieImages(157336))
            .thenAnswer((_) async => images);
        when(() => repository.getMovieVideos(157336))
            .thenAnswer((_) async => videos);
        return MovieDetailCubit(repository);
      },
      act: (cubit) => cubit.loadMovieDetail(157336),
      expect: () => [
        const MovieDetailState(status: MovieDetailStatus.loading),
        MovieDetailState(
          status: MovieDetailStatus.loaded,
          details: details,
          images: images,
          videos: videos,
        ),
      ],
    );

    blocTest<MovieDetailCubit, MovieDetailState>(
      'loadMovieDetail emits error when fetching fails',
      build: () {
        when(() => repository.getMovieDetails(157336)).thenThrow(
          const TmdbApiException(message: 'Movie not found', statusCode: 404),
        );
        when(() => repository.getMovieImages(157336))
            .thenAnswer((_) async => images);
        when(() => repository.getMovieVideos(157336))
            .thenAnswer((_) async => videos);
        return MovieDetailCubit(repository);
      },
      act: (cubit) => cubit.loadMovieDetail(157336),
      expect: () => [
        const MovieDetailState(status: MovieDetailStatus.loading),
        const MovieDetailState(
          status: MovieDetailStatus.error,
          errorMessage: 'Movie not found',
        ),
      ],
    );
  });
}

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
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
import 'package:tmdbb/ui/screens/discover_screen.dart';
import 'package:tmdbb/ui/screens/home_screen.dart';
import 'package:tmdbb/ui/screens/movie_detail_screen.dart';
import 'package:tmdbb/ui/theme/vodex_theme.dart';

class MockHomeCubit extends MockCubit<HomeState> implements HomeCubit {}

class MockDiscoverCubit extends MockCubit<DiscoverState>
    implements DiscoverCubit {}

class MockMovieDetailCubit extends MockCubit<MovieDetailState>
    implements MovieDetailCubit {}

MovieResult _sampleMovie(int id, String title) => MovieResult(
      adult: false,
      backdropPath: null,
      genreIds: const [28],
      id: id,
      originalLanguage: OriginalLanguage.en,
      originalLanguageCode: 'en',
      originalTitle: title,
      overview: 'An exciting cinematic journey.',
      popularity: 100,
      posterPath: null,
      releaseDate: DateTime(2024, 6, 1),
      releaseDateRaw: '2024-06-01',
      title: title,
      video: false,
      voteAverage: 8.5,
      voteCount: 900,
    );

Widget _wrapWithTheme(Widget child) {
  return MaterialApp(
    theme: VodexTheme.dark(allowRuntimeFontFetching: false),
    home: child,
  );
}

void main() {
  setUpAll(() {
    dotenv.testLoad(
      fileInput: 'TMDB_IMAGE_BASE_URL=https://image.tmdb.org/t/p',
    );
  });

  group('HomeScreen widget tests', () {
    late MockHomeCubit homeCubit;

    setUp(() {
      homeCubit = MockHomeCubit();
    });

    testWidgets('renders VODEX branding, sections, and filters by genre',
        (tester) async {
      const action = Genre(id: 28, name: 'Action');
      final movie = _sampleMovie(1, 'Oppenheimer');

      when(() => homeCubit.state).thenReturn(
        HomeState(
          status: HomeStatus.loaded,
          nowPlaying: [movie],
          popular: [movie],
          topRated: [movie],
          upcoming: [movie],
          genres: const [action],
        ),
      );
      when(() => homeCubit.selectGenre(action)).thenAnswer((_) async {});

      await tester.pumpWidget(
        _wrapWithTheme(
          BlocProvider<HomeCubit>.value(
            value: homeCubit,
            child: const HomeScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('VODEX'), findsOneWidget);
      expect(find.text('Now Playing'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);

      await tester.tap(find.text('Action'));
      await tester.pump();

      verify(() => homeCubit.selectGenre(action)).called(1);

      final mainScrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Popular'),
        300,
        scrollable: mainScrollable,
      );
      expect(find.text('Popular'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Top Rated'),
        300,
        scrollable: mainScrollable,
      );
      expect(find.text('Top Rated'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Upcoming'),
        300,
        scrollable: mainScrollable,
      );
      expect(find.text('Upcoming'), findsOneWidget);
    });

    testWidgets('renders error state and triggers Retry on tap',
        (tester) async {
      when(() => homeCubit.state).thenReturn(
        const HomeState(
          status: HomeStatus.error,
          errorMessage: 'API unreachable',
        ),
      );
      when(() => homeCubit.loadHome()).thenAnswer((_) async {});

      await tester.pumpWidget(
        _wrapWithTheme(
          BlocProvider<HomeCubit>.value(
            value: homeCubit,
            child: const HomeScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('API unreachable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();

      verify(() => homeCubit.loadHome()).called(1);
    });
  });

  group('DiscoverScreen widget tests', () {
    late MockDiscoverCubit discoverCubit;

    setUp(() {
      discoverCubit = MockDiscoverCubit();
    });

    testWidgets('submits search query and triggers Load More Movies',
        (tester) async {
      final movie = _sampleMovie(5, 'The Batman');
      when(() => discoverCubit.state).thenReturn(
        DiscoverState(
          status: DiscoverStatus.loaded,
          movies: [movie],
          genres: const [Genre(id: 28, name: 'Action')],
          currentPage: 1,
          totalPages: 3,
        ),
      );
      when(() => discoverCubit.searchMovies(any())).thenAnswer((_) async {});
      when(() => discoverCubit.loadMore()).thenAnswer((_) async {});

      await tester.pumpWidget(
        _wrapWithTheme(
          BlocProvider<DiscoverCubit>.value(
            value: discoverCubit,
            child: const DiscoverScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('The Batman'), findsOneWidget);
      expect(find.text('Load More Movies'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Batman');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      verify(() => discoverCubit.searchMovies('Batman')).called(1);

      await tester.ensureVisible(find.text('Load More Movies'));
      await tester.tap(find.text('Load More Movies'));
      await tester.pump();

      verify(() => discoverCubit.loadMore()).called(1);
    });
  });

  group('MovieDetailScreen widget tests', () {
    late MockMovieDetailCubit detailCubit;

    setUp(() {
      detailCubit = MockMovieDetailCubit();
    });

    testWidgets('renders movie details, studio, and launches trailer on tap',
        (tester) async {
      Uri? launchedUri;
      final details = MovieDetails(
        adult: false,
        backdropPath: null,
        budget: 150000000,
        genres: const [Genre(id: 878, name: 'Science Fiction')],
        id: 77,
        originCountry: const ['US'],
        originalLanguage: 'en',
        originalTitle: 'Inception',
        overview: 'A thief who steals corporate secrets through dream-sharing.',
        popularity: 200,
        posterPath: null,
        productionCompanies: const [
          ProductionCompany(
            id: 923,
            name: 'Legendary Entertainment',
            originCountry: 'US',
          ),
        ],
        productionCountries: const [],
        releaseDate: DateTime(2010, 7, 16),
        releaseDateRaw: '2010-07-16',
        revenue: 829000000,
        runtime: 148,
        spokenLanguages: const [],
        status: 'Released',
        tagline: 'Your mind is the scene of the crime.',
        title: 'Inception',
        video: false,
        voteAverage: 8.8,
        voteCount: 35000,
      );

      const videos = MovieVideos(
        id: 77,
        results: [
          VideoItem(
            iso6391: 'en',
            iso31661: 'US',
            name: 'Official Inception Trailer',
            key: 'YoHD9XEInc0',
            site: VideoSite.youtube,
            siteRaw: 'YouTube',
            size: 1080,
            type: VideoType.trailer,
            typeRaw: 'Trailer',
            official: true,
            id: 'v1',
          ),
        ],
      );

      const images = MovieImages(
        id: 77,
        backdrops: [],
        logos: [],
        posters: [],
      );

      when(() => detailCubit.state).thenReturn(
        MovieDetailState(
          status: MovieDetailStatus.loaded,
          details: details,
          videos: videos,
          images: images,
        ),
      );

      await tester.pumpWidget(
        _wrapWithTheme(
          BlocProvider<MovieDetailCubit>.value(
            value: detailCubit,
            child: MovieDetailScreen(
              movieId: 77,
              videoLauncher: (uri) async {
                launchedUri = uri;
                return true;
              },
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Inception'), findsOneWidget);
      expect(find.text('"Your mind is the scene of the crime."'), findsOneWidget);
      expect(find.text('2h 28m'), findsOneWidget);
      expect(find.text('2010'), findsOneWidget);
      expect(find.text('Science Fiction'), findsOneWidget);

      final detailScrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Legendary Entertainment'),
        250,
        scrollable: detailScrollable,
      );
      expect(find.text('Legendary Entertainment'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Official Inception Trailer'),
        250,
        scrollable: detailScrollable,
      );
      expect(find.text('Official Inception Trailer'), findsOneWidget);

      await tester.tap(find.text('Official Inception Trailer'));
      await tester.pump();

      expect(
        launchedUri,
        Uri.parse('https://www.youtube.com/watch?v=YoHD9XEInc0'),
      );
    });
  });
}

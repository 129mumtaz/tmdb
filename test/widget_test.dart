import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tmdbb/data/repositories/movie_repository.dart';
import 'package:tmdbb/main.dart';
import 'package:tmdbb/model/movie_list.dart';
import 'package:tmdbb/model/now_playing.dart';
import 'package:tmdbb/model/popular.dart';
import 'package:tmdbb/model/top_rated.dart';
import 'package:tmdbb/model/upcoming.dart';

class _MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  testWidgets('VodexApp smoke test displays VODEX home header', (tester) async {
    final repo = _MockMovieRepository();
    when(() => repo.getNowPlaying()).thenAnswer(
      (_) async => const NowPlaying(
        page: 1,
        results: [],
        totalPages: 1,
        totalResults: 0,
      ),
    );
    when(() => repo.getPopular()).thenAnswer(
      (_) async => const Popular(
        page: 1,
        results: [],
        totalPages: 1,
        totalResults: 0,
      ),
    );
    when(() => repo.getTopRated()).thenAnswer(
      (_) async => const TopRated(
        page: 1,
        results: [],
        totalPages: 1,
        totalResults: 0,
      ),
    );
    when(() => repo.getUpcoming()).thenAnswer(
      (_) async => const Upcoming(
        page: 1,
        results: [],
        totalPages: 1,
        totalResults: 0,
      ),
    );
    when(() => repo.getGenres()).thenAnswer(
      (_) async => const MovieList(genres: []),
    );

    await tester.pumpWidget(
      VodexApp(
        repository: repo,
        allowRuntimeFontFetching: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('VODEX'), findsOneWidget);
  });
}

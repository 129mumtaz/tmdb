import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:tmdbb/data/repositories/movie_repository.dart';
import 'package:tmdbb/logic/home/home_cubit.dart';
import 'package:tmdbb/ui/screens/home_screen.dart';
import 'package:tmdbb/ui/theme/vodex_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  runApp(VodexApp(repository: MovieRepository()));
}

class VodexApp extends StatelessWidget {
  const VodexApp({
    super.key,
    this.repository,
    this.allowRuntimeFontFetching = true,
  });

  final MovieRepository? repository;
  final bool allowRuntimeFontFetching;

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? MovieRepository();

    return RepositoryProvider<MovieRepository>.value(
      value: repo,
      child: MaterialApp(
        title: 'Vodex — Video Online Desktop X',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const VodexScrollBehavior(),
        theme: VodexTheme.dark(
          allowRuntimeFontFetching: allowRuntimeFontFetching,
        ),
        home: BlocProvider<HomeCubit>(
          create: (_) => HomeCubit(repo)..loadHome(),
          child: const HomeScreen(),
        ),
      ),
    );
  }
}

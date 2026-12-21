import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tmdbb/data/repositories/movie_repository.dart';
import 'package:tmdbb/logic/discover/discover_cubit.dart';
import 'package:tmdbb/logic/home/home_cubit.dart';
import 'package:tmdbb/logic/home/home_state.dart';
import 'package:tmdbb/logic/movie_detail/movie_detail_cubit.dart';
import 'package:tmdbb/model/movie.dart';
import 'package:tmdbb/ui/screens/discover_screen.dart';
import 'package:tmdbb/ui/screens/movie_detail_screen.dart';
import 'package:tmdbb/ui/theme/vodex_theme.dart';
import 'package:tmdbb/ui/widgets/genre_filter_bar.dart';
import 'package:tmdbb/ui/widgets/hero_backdrop_carousel.dart';
import 'package:tmdbb/ui/widgets/movie_poster_card.dart';
import 'package:tmdbb/ui/widgets/movie_section_carousel.dart';
import 'package:tmdbb/ui/widgets/vodex_shared_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    this.onOpenDiscover,
    this.onOpenMovieDetail,
  });

  final VoidCallback? onOpenDiscover;
  final ValueChanged<int>? onOpenMovieDetail;

  void _navigateToDiscover(BuildContext context, {int? genreId}) {
    if (onOpenDiscover != null) {
      onOpenDiscover!();
      return;
    }
    final repository = _resolveRepository(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              DiscoverCubit(repository)..initialize(initialGenreId: genreId),
          child: const DiscoverScreen(),
        ),
      ),
    );
  }

  void _navigateToDetail(BuildContext context, MovieResult movie) {
    if (onOpenMovieDetail != null) {
      onOpenMovieDetail!(movie.id);
      return;
    }
    final repository = _resolveRepository(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => MovieDetailCubit(repository)..loadMovieDetail(movie.id),
          child: MovieDetailScreen(movieId: movie.id),
        ),
      ),
    );
  }

  MovieRepository _resolveRepository(BuildContext context) {
    try {
      return context.read<MovieRepository>();
    } catch (_) {
      return MovieRepository();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width >= 900 ? 32.0 : 16.0;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  16,
                  horizontalPadding,
                  12,
                ),
                child: _VodexHeader(
                  onSearchTap: () => _navigateToDiscover(context),
                  onRefreshTap: () => context.read<HomeCubit>().loadHome(),
                ),
              ),
            ),
            BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                if (state.status == HomeStatus.initial ||
                    state.status == HomeStatus.loading) {
                  return SliverToBoxAdapter(
                    child: _HomeLoadingSkeleton(
                      horizontalPadding: horizontalPadding,
                    ),
                  );
                }

                if (state.status == HomeStatus.error) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: VodexErrorView(
                      title: 'Unable to load Vodex catalog',
                      message: state.errorMessage ??
                          'Please verify your TMDB credentials and network connection.',
                      onRetry: () => context.read<HomeCubit>().loadHome(),
                    ),
                  );
                }

                return SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      if (state.genres.isNotEmpty) ...[
                        GenreFilterBar(
                          genres: state.genres,
                          selectedGenreId: state.selectedGenre?.id,
                          onGenreSelected: (genre) =>
                              context.read<HomeCubit>().selectGenre(genre),
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (state.selectedGenre != null)
                        _FilteredGenreSection(
                          genreName: state.selectedGenre!.name,
                          isFiltering: state.isFiltering,
                          errorMessage: state.filterErrorMessage,
                          movies: state.filteredMovies,
                          onRetry: () => context
                              .read<HomeCubit>()
                              .selectGenre(state.selectedGenre),
                          onClearGenre: () =>
                              context.read<HomeCubit>().selectGenre(null),
                          onMovieTap: (movie) =>
                              _navigateToDetail(context, movie),
                        )
                      else ...[
                        if (state.nowPlaying.isNotEmpty) ...[
                          HeroBackdropCarousel(
                            movies: state.nowPlaying,
                            onMovieTap: (movie) =>
                                _navigateToDetail(context, movie),
                          ),
                          const SizedBox(height: 28),
                        ],
                        MovieSectionCarousel(
                          title: 'Now Playing',
                          subtitle: 'Currently screening in theaters',
                          movies: state.nowPlaying,
                          onMovieTap: (movie) =>
                              _navigateToDetail(context, movie),
                        ),
                        const SizedBox(height: 28),
                        MovieSectionCarousel(
                          title: 'Popular',
                          subtitle: 'Trending across Vodex',
                          movies: state.popular,
                          onMovieTap: (movie) =>
                              _navigateToDetail(context, movie),
                        ),
                        const SizedBox(height: 28),
                        MovieSectionCarousel(
                          title: 'Top Rated',
                          subtitle: 'Critically acclaimed cinema',
                          movies: state.topRated,
                          onMovieTap: (movie) =>
                              _navigateToDetail(context, movie),
                        ),
                        const SizedBox(height: 28),
                        MovieSectionCarousel(
                          title: 'Upcoming',
                          subtitle: 'Arriving soon on the big screen',
                          movies: state.upcoming,
                          onMovieTap: (movie) =>
                              _navigateToDetail(context, movie),
                        ),
                      ],
                      const SizedBox(height: 36),
                    ]),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _VodexHeader extends StatelessWidget {
  const _VodexHeader({
    required this.onSearchTap,
    required this.onRefreshTap,
  });

  final VoidCallback onSearchTap;
  final VoidCallback onRefreshTap;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 600;

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [VodexColors.crimson, VodexColors.crimsonDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: VodexColors.crimson.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.play_arrow_rounded,
            color: Colors.white,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'VODEX',
                style: TextStyle(
                  color: VodexColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.2,
                ),
              ),
              if (isWide)
                const Text(
                  'Video Online Desktop X',
                  style: TextStyle(
                    color: VodexColors.textSecondary,
                    fontSize: 12,
                    letterSpacing: 0.4,
                  ),
                ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Search & Discover',
          onPressed: onSearchTap,
          style: IconButton.styleFrom(
            backgroundColor: VodexColors.surface,
            foregroundColor: VodexColors.textPrimary,
            side: const BorderSide(color: VodexColors.border),
          ),
          icon: const Icon(Icons.search_rounded),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'Refresh',
          onPressed: onRefreshTap,
          style: IconButton.styleFrom(
            backgroundColor: VodexColors.surface,
            foregroundColor: VodexColors.textPrimary,
            side: const BorderSide(color: VodexColors.border),
          ),
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }
}

class _FilteredGenreSection extends StatelessWidget {
  const _FilteredGenreSection({
    required this.genreName,
    required this.isFiltering,
    required this.errorMessage,
    required this.movies,
    required this.onRetry,
    required this.onClearGenre,
    required this.onMovieTap,
  });

  final String genreName;
  final bool isFiltering;
  final String? errorMessage;
  final List<MovieResult> movies;
  final VoidCallback onRetry;
  final VoidCallback onClearGenre;
  final ValueChanged<MovieResult> onMovieTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 22,
              decoration: BoxDecoration(
                color: VodexColors.crimson,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$genreName Movies',
                style: const TextStyle(
                  color: VodexColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onClearGenre,
              icon: const Icon(Icons.close_rounded, size: 18),
              label: const Text('Clear Filter'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (isFiltering)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 8,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: ResponsiveMovieGrid.crossAxisCountForWidth(
                MediaQuery.sizeOf(context).width,
              ),
              mainAxisSpacing: 16,
              crossAxisSpacing: 14,
              childAspectRatio: 0.56,
            ),
            itemBuilder: (_, _) => const MoviePosterCardSkeleton(),
          )
        else if (errorMessage != null)
          VodexErrorView(
            title: 'Failed to filter $genreName',
            message: errorMessage!,
            onRetry: onRetry,
          )
        else if (movies.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Text(
                'No movies found for this genre.',
                style: TextStyle(color: VodexColors.textSecondary),
              ),
            ),
          )
        else
          ResponsiveMovieGrid(
            movies: movies,
            onMovieTap: onMovieTap,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
          ),
      ],
    );
  }
}

class _HomeLoadingSkeleton extends StatelessWidget {
  const _HomeLoadingSkeleton({required this.horizontalPadding});

  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final heroHeight = width >= 900 ? 440.0 : 320.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Row(
            children: List.generate(
              4,
              (_) => const Padding(
                padding: EdgeInsets.only(right: 8),
                child: VodexShimmerBox(width: 84, height: 34, borderRadius: 999),
              ),
            ),
          ),
          const SizedBox(height: 20),
          VodexShimmerBox(height: heroHeight, borderRadius: 20),
          const SizedBox(height: 28),
          const VodexShimmerBox(width: 150, height: 22, borderRadius: 8),
          const SizedBox(height: 14),
          SizedBox(
            height: 252,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 6,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (_, _) => const MoviePosterCardSkeleton(),
            ),
          ),
        ],
      ),
    );
  }
}

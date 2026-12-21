import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tmdbb/data/repositories/movie_repository.dart';
import 'package:tmdbb/logic/discover/discover_cubit.dart';
import 'package:tmdbb/logic/discover/discover_state.dart';
import 'package:tmdbb/logic/movie_detail/movie_detail_cubit.dart';
import 'package:tmdbb/model/movie.dart';
import 'package:tmdbb/ui/screens/movie_detail_screen.dart';
import 'package:tmdbb/ui/theme/vodex_theme.dart';
import 'package:tmdbb/ui/widgets/genre_filter_bar.dart';
import 'package:tmdbb/ui/widgets/movie_poster_card.dart';
import 'package:tmdbb/ui/widgets/movie_section_carousel.dart';
import 'package:tmdbb/ui/widgets/vodex_shared_widgets.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key, this.onOpenMovieDetail});

  final ValueChanged<int>? onOpenMovieDetail;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      context.read<DiscoverCubit>().searchMovies(value);
    });
  }

  void _submitSearch(String value) {
    _debounce?.cancel();
    context.read<DiscoverCubit>().searchMovies(value);
  }

  void _openMovieDetail(BuildContext context, MovieResult movie) {
    if (widget.onOpenMovieDetail != null) {
      widget.onOpenMovieDetail!(movie.id);
      return;
    }
    MovieRepository repository;
    try {
      repository = context.read<MovieRepository>();
    } catch (_) {
      repository = MovieRepository();
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => MovieDetailCubit(repository)..loadMovieDetail(movie.id),
          child: MovieDetailScreen(movieId: movie.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width >= 900 ? 32.0 : 16.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Discover & Search',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: _onSearchChanged,
              onSubmitted: _submitSearch,
              decoration: InputDecoration(
                hintText: 'Search movies by title...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, _) {
                    if (value.text.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchController.clear();
                        _submitSearch('');
                      },
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),
            BlocBuilder<DiscoverCubit, DiscoverState>(
              builder: (context, state) {
                return Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (state.genres.isNotEmpty) ...[
                        GenreFilterBar(
                          genres: state.genres,
                          selectedGenreId: state.selectedGenreId,
                          onGenreSelected: (genre) {
                            _searchController.clear();
                            context
                                .read<DiscoverCubit>()
                                .discoverMovies(genreId: genre?.id);
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      Expanded(
                        child: _buildBody(context, state),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, DiscoverState state) {
    if (state.status == DiscoverStatus.initial ||
        state.status == DiscoverStatus.loading) {
      return GridView.builder(
        itemCount: 10,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: ResponsiveMovieGrid.crossAxisCountForWidth(
            MediaQuery.sizeOf(context).width,
          ),
          mainAxisSpacing: 16,
          crossAxisSpacing: 14,
          childAspectRatio: 0.56,
        ),
        itemBuilder: (_, _) => const MoviePosterCardSkeleton(),
      );
    }

    if (state.status == DiscoverStatus.error && state.movies.isEmpty) {
      return VodexErrorView(
        title: 'Search unavailable',
        message: state.errorMessage ?? 'Unable to load movies from TMDB.',
        onRetry: () {
          if (state.query.isNotEmpty) {
            context.read<DiscoverCubit>().searchMovies(state.query);
          } else {
            context
                .read<DiscoverCubit>()
                .discoverMovies(genreId: state.selectedGenreId);
          }
        },
      );
    }

    if (state.movies.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.movie_filter_outlined,
              size: 48,
              color: VodexColors.textMuted,
            ),
            const SizedBox(height: 12),
            Text(
              state.query.isNotEmpty
                  ? 'No results found for "${state.query}"'
                  : 'No movies available for this filter.',
              style: const TextStyle(
                color: VodexColors.textSecondary,
                fontSize: 15,
              ),
            ),
          ],
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ResponsiveMovieGrid(
            movies: state.movies,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            onMovieTap: (movie) => _openMovieDetail(context, movie),
          ),
        ),
        if (state.hasMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: state.status == DiscoverStatus.loadingMore
                    ? const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: VodexColors.crimson,
                        ),
                      )
                    : FilledButton.icon(
                        onPressed: () =>
                            context.read<DiscoverCubit>().loadMore(),
                        icon: const Icon(Icons.expand_more_rounded),
                        label: const Text('Load More Movies'),
                      ),
              ),
            ),
          )
        else
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

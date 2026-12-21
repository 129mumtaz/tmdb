import 'package:material_ui/material_ui.dart';
import 'package:tmdbb/model/movie.dart';
import 'package:tmdbb/ui/theme/vodex_theme.dart';
import 'package:tmdbb/ui/widgets/movie_poster_card.dart';

/// Horizontal movie carousel section with desktop navigation controls.
class MovieSectionCarousel extends StatefulWidget {
  const MovieSectionCarousel({
    super.key,
    required this.title,
    required this.movies,
    required this.onMovieTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<MovieResult> movies;
  final ValueChanged<MovieResult> onMovieTap;

  @override
  State<MovieSectionCarousel> createState() => _MovieSectionCarouselState();
}

class _MovieSectionCarouselState extends State<MovieSectionCarousel> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollBy(double offset) {
    if (!_scrollController.hasClients) return;
    final target = (_scrollController.offset + offset).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.movies.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;
    final cardWidth = isDesktop ? 168.0 : 140.0;
    final listHeight = isDesktop ? 296.0 : 252.0;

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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: VodexColors.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (widget.subtitle != null)
                    Text(
                      widget.subtitle!,
                      style: const TextStyle(
                        color: VodexColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                ],
              ),
            ),
            if (isDesktop) ...[
              IconButton(
                tooltip: 'Scroll left',
                onPressed: () => _scrollBy(-(cardWidth * 3)),
                icon: const Icon(Icons.chevron_left_rounded),
                color: VodexColors.textSecondary,
              ),
              IconButton(
                tooltip: 'Scroll right',
                onPressed: () => _scrollBy(cardWidth * 3),
                icon: const Icon(Icons.chevron_right_rounded),
                color: VodexColors.textSecondary,
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: listHeight,
          child: ListView.separated(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            itemCount: widget.movies.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final movie = widget.movies[index];
              return MoviePosterCard(
                movie: movie,
                width: cardWidth,
                onTap: () => widget.onMovieTap(movie),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Responsive movie grid used for filtered genre results and Discover screen.
class ResponsiveMovieGrid extends StatelessWidget {
  const ResponsiveMovieGrid({
    super.key,
    required this.movies,
    required this.onMovieTap,
    this.shrinkWrap = false,
    this.physics,
  });

  final List<MovieResult> movies;
  final ValueChanged<MovieResult> onMovieTap;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  static int crossAxisCountForWidth(double width) {
    if (width >= 1280) return 6;
    if (width >= 960) return 5;
    if (width >= 700) return 4;
    if (width >= 480) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = crossAxisCountForWidth(constraints.maxWidth);
        return GridView.builder(
          shrinkWrap: shrinkWrap,
          physics: physics,
          itemCount: movies.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 16,
            crossAxisSpacing: 14,
            childAspectRatio: 0.56,
          ),
          itemBuilder: (context, index) {
            final movie = movies[index];
            return MoviePosterCard(
              movie: movie,
              onTap: () => onMovieTap(movie),
            );
          },
        );
      },
    );
  }
}

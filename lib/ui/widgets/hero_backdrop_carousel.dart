import 'package:material_ui/material_ui.dart';
import 'package:tmdbb/core/config/env_config.dart';
import 'package:tmdbb/model/movie.dart';
import 'package:tmdbb/ui/theme/vodex_theme.dart';
import 'package:tmdbb/ui/widgets/vodex_shared_widgets.dart';

/// Cinematic hero backdrop slider built from `Now Playing` movies.
class HeroBackdropCarousel extends StatefulWidget {
  const HeroBackdropCarousel({
    super.key,
    required this.movies,
    required this.onMovieTap,
  });

  final List<MovieResult> movies;
  final ValueChanged<MovieResult> onMovieTap;

  @override
  State<HeroBackdropCarousel> createState() => _HeroBackdropCarouselState();
}

class _HeroBackdropCarouselState extends State<HeroBackdropCarousel> {
  late final PageController _pageController;
  int _currentIndex = 0;

  List<MovieResult> get _featured =>
      widget.movies.take(6).toList(growable: false);

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void didUpdateWidget(covariant HeroBackdropCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_currentIndex >= _featured.length && _featured.isNotEmpty) {
      _currentIndex = 0;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (_featured.isEmpty) return;
    final target = index.clamp(0, _featured.length - 1);
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _featured;
    if (items.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;
    final height = isDesktop ? 440.0 : (width >= 600 ? 360.0 : 320.0);

    return SizedBox(
      height: height,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: PageView.builder(
              controller: _pageController,
              itemCount: items.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                final movie = items[index];
                return _HeroSlide(
                  movie: movie,
                  isDesktop: isDesktop,
                  onTap: () => widget.onMovieTap(movie),
                );
              },
            ),
          ),
          if (isDesktop && items.length > 1) ...[
            Positioned(
              left: 14,
              top: 0,
              bottom: 0,
              child: Center(
                child: _CarouselArrowButton(
                  icon: Icons.chevron_left_rounded,
                  onPressed: _currentIndex > 0
                      ? () => _goToPage(_currentIndex - 1)
                      : null,
                ),
              ),
            ),
            Positioned(
              right: 14,
              top: 0,
              bottom: 0,
              child: Center(
                child: _CarouselArrowButton(
                  icon: Icons.chevron_right_rounded,
                  onPressed: _currentIndex < items.length - 1
                      ? () => _goToPage(_currentIndex + 1)
                      : null,
                ),
              ),
            ),
          ],
          if (items.length > 1)
            Positioned(
              right: 20,
              bottom: 18,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(items.length, (index) {
                  final active = index == _currentIndex;
                  return GestureDetector(
                    onTap: () => _goToPage(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: active ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? VodexColors.crimson
                            : Colors.white.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroSlide extends StatelessWidget {
  const _HeroSlide({
    required this.movie,
    required this.isDesktop,
    required this.onTap,
  });

  final MovieResult movie;
  final bool isDesktop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final backdropUrl = EnvConfig.buildBackdropUrl(
      movie.backdropPath ?? movie.posterPath,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        VodexNetworkImage(
          imageUrl: backdropUrl,
          fit: BoxFit.cover,
        ),
        // Cinematic vignette gradient overlay.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                VodexColors.obsidian.withValues(alpha: 0.18),
                VodexColors.obsidian.withValues(alpha: 0.45),
                VodexColors.obsidian.withValues(alpha: 0.96),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                VodexColors.obsidian.withValues(alpha: 0.85),
                Colors.transparent,
              ],
              stops: const [0.0, 0.7],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(isDesktop ? 32 : 20),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isDesktop ? 580 : 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: VodexColors.crimson,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'NOW PLAYING',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      VodexRatingBadge(rating: movie.voteAverage),
                      const SizedBox(width: 10),
                      Text(
                        movie.releaseYear,
                        style: const TextStyle(
                          color: VodexColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: VodexColors.textPrimary,
                      fontSize: isDesktop ? 32 : 22,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  if (movie.overview.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      movie.overview,
                      maxLines: isDesktop ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: VodexColors.textSecondary,
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.play_arrow_rounded, size: 20),
                    label: const Text('Explore Movie'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CarouselArrowButton extends StatelessWidget {
  const _CarouselArrowButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: VodexColors.obsidian.withValues(alpha: 0.72),
      shape: const CircleBorder(
        side: BorderSide(color: VodexColors.border),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: onPressed != null
              ? VodexColors.textPrimary
              : VodexColors.textMuted,
        ),
      ),
    );
  }
}

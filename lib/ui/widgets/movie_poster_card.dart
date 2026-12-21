import 'package:material_ui/material_ui.dart';
import 'package:tmdbb/core/config/env_config.dart';
import 'package:tmdbb/model/movie.dart';
import 'package:tmdbb/ui/theme/vodex_theme.dart';
import 'package:tmdbb/ui/widgets/vodex_shared_widgets.dart';

/// Cinematic poster card for horizontal carousels and responsive grids.
class MoviePosterCard extends StatefulWidget {
  const MoviePosterCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.width,
  });

  final MovieResult movie;
  final VoidCallback onTap;
  final double? width;

  @override
  State<MoviePosterCard> createState() => _MoviePosterCardState();
}

class _MoviePosterCardState extends State<MoviePosterCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final posterUrl = EnvConfig.buildPosterUrl(widget.movie.posterPath);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _hovered ? 1.03 : 1.0,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          child: SizedBox(
            width: widget.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      color: VodexColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _hovered
                            ? VodexColors.crimson.withValues(alpha: 0.75)
                            : VodexColors.border,
                        width: _hovered ? 1.5 : 1,
                      ),
                      boxShadow: _hovered
                          ? [
                              BoxShadow(
                                color: VodexColors.crimson.withValues(alpha: 0.2),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ]
                          : null,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        VodexNetworkImage(
                          imageUrl: posterUrl,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 54,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  VodexColors.obsidian.withValues(alpha: 0.75),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: VodexRatingBadge(
                            rating: widget.movie.voteAverage,
                            compact: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: VodexColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.movie.releaseYear,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: VodexColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shimmer skeleton matching [MoviePosterCard] proportions.
class MoviePosterCardSkeleton extends StatelessWidget {
  const MoviePosterCardSkeleton({super.key, this.width = 152});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: VodexShimmerBox(borderRadius: 14),
          ),
          SizedBox(height: 8),
          VodexShimmerBox(width: 112, height: 14, borderRadius: 6),
          SizedBox(height: 6),
          VodexShimmerBox(width: 56, height: 12, borderRadius: 6),
        ],
      ),
    );
  }
}

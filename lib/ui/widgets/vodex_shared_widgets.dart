import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';
import 'package:tmdbb/ui/theme/vodex_theme.dart';

/// Shimmer placeholder block matching the Vodex dark palette.
class VodexShimmerBox extends StatelessWidget {
  const VodexShimmerBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 12,
  });

  final double? width;
  final double? height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: VodexColors.surface,
      highlightColor: VodexColors.card,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: VodexColors.surface,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// Cached network image with shimmer loading and graceful fallback UI.
class VodexNetworkImage extends StatelessWidget {
  const VodexNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.borderRadius = 0,
    this.placeholderIcon = Icons.movie_creation_outlined,
  });

  final String? imageUrl;
  final BoxFit fit;
  final double borderRadius;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim() ?? '';
    final child = url.isEmpty
        ? _FallbackPlaceholder(icon: placeholderIcon)
        : CachedNetworkImage(
            imageUrl: url,
            fit: fit,
            placeholder: (context, _) => VodexShimmerBox(
              borderRadius: borderRadius,
            ),
            errorWidget: (context, _, _) =>
                _FallbackPlaceholder(icon: placeholderIcon),
          );

    if (borderRadius <= 0) return child;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: child,
    );
  }
}

class _FallbackPlaceholder extends StatelessWidget {
  const _FallbackPlaceholder({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: VodexColors.card,
      alignment: Alignment.center,
      child: Icon(
        icon,
        color: VodexColors.textMuted,
        size: 32,
      ),
    );
  }
}

/// Amber star rating badge used across cards, carousels, and detail headers.
class VodexRatingBadge extends StatelessWidget {
  const VodexRatingBadge({
    super.key,
    required this.rating,
    this.compact = false,
  });

  final double rating;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: VodexColors.obsidian.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: VodexColors.amber.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            color: VodexColors.amber,
            size: compact ? 14 : 16,
          ),
          const SizedBox(width: 4),
          Text(
            rating > 0 ? rating.toStringAsFixed(1) : 'NR',
            style: TextStyle(
              color: VodexColors.textPrimary,
              fontSize: compact ? 11 : 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable centered error banner with a Retry CTA button.
class VodexErrorView extends StatelessWidget {
  const VodexErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.title = 'Something went wrong',
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: VodexColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: VodexColors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: VodexColors.crimson.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    color: VodexColors.crimson,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: VodexColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: VodexColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

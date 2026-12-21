import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tmdbb/core/config/env_config.dart';
import 'package:tmdbb/logic/movie_detail/movie_detail_cubit.dart';
import 'package:tmdbb/logic/movie_detail/movie_detail_state.dart';
import 'package:tmdbb/model/movie_details.dart';
import 'package:tmdbb/model/movie_images.dart';
import 'package:tmdbb/model/movie_videos.dart';
import 'package:tmdbb/ui/theme/vodex_theme.dart';
import 'package:tmdbb/ui/widgets/vodex_shared_widgets.dart';
import 'package:url_launcher/url_launcher.dart';

typedef VideoLauncher = Future<bool> Function(Uri uri);

class MovieDetailScreen extends StatelessWidget {
  const MovieDetailScreen({
    super.key,
    required this.movieId,
    this.videoLauncher,
  });

  final int movieId;
  final VideoLauncher? videoLauncher;

  Future<void> _openVideo(BuildContext context, VideoItem video) async {
    final url = video.youtubeUrl;
    if (url == null) return;
    final uri = Uri.parse(url);
    final launcher = videoLauncher ??
        (Uri target) => launchUrl(target, mode: LaunchMode.externalApplication);
    final launched = await launcher(uri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open video link.')),
      );
    }
  }

  void _openLightbox(
    BuildContext context,
    List<String> imageUrls,
    int initialIndex,
  ) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (_) => _MediaLightboxDialog(
        imageUrls: imageUrls,
        initialIndex: initialIndex,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<MovieDetailCubit, MovieDetailState>(
        builder: (context, state) {
          if (state.status == MovieDetailStatus.initial ||
              state.status == MovieDetailStatus.loading) {
            return const _DetailLoadingSkeleton();
          }

          if (state.status == MovieDetailStatus.error ||
              state.details == null) {
            return SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BackButton(),
                  Expanded(
                    child: VodexErrorView(
                      title: 'Unable to load movie details',
                      message: state.errorMessage ?? 'Please try again later.',
                      onRetry: () => context
                          .read<MovieDetailCubit>()
                          .loadMovieDetail(movieId),
                    ),
                  ),
                ],
              ),
            );
          }

          final details = state.details!;
          final images = state.images;
          final videos = state.videos?.results ?? const <VideoItem>[];

          return _MovieDetailBody(
            details: details,
            images: images,
            videos: videos,
            onVideoTap: (video) => _openVideo(context, video),
            onImageTap: (urls, index) => _openLightbox(context, urls, index),
          );
        },
      ),
    );
  }
}

class _MovieDetailBody extends StatelessWidget {
  const _MovieDetailBody({
    required this.details,
    required this.images,
    required this.videos,
    required this.onVideoTap,
    required this.onImageTap,
  });

  final MovieDetails details;
  final MovieImages? images;
  final List<VideoItem> videos;
  final ValueChanged<VideoItem> onVideoTap;
  final void Function(List<String> urls, int index) onImageTap;

  String _formatCurrency(int amount) {
    if (amount <= 0) return 'N/A';
    return NumberFormat.currency(
      locale: 'en_US',
      symbol: r'$',
      decimalDigits: 0,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;
    final horizontalPadding = isDesktop ? 36.0 : 16.0;
    final backdropUrl = EnvConfig.buildBackdropUrl(
      details.backdropPath ?? details.posterPath,
    );
    final posterUrl = EnvConfig.buildPosterUrl(details.posterPath);

    final galleryUrls = <String>[
      ...(images?.backdrops ?? const <ImageItem>[])
          .map((e) => EnvConfig.buildBackdropUrl(e.filePath))
          .whereType<String>(),
      ...(images?.posters ?? const <ImageItem>[])
          .map((e) => EnvConfig.buildPosterUrl(e.filePath))
          .whereType<String>(),
    ];

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: isDesktop ? 420 : 320,
          pinned: true,
          backgroundColor: VodexColors.obsidian,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                VodexNetworkImage(imageUrl: backdropUrl, fit: BoxFit.cover),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        VodexColors.obsidian.withValues(alpha: 0.35),
                        VodexColors.obsidian.withValues(alpha: 0.55),
                        VodexColors.obsidian,
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: horizontalPadding,
                  right: horizontalPadding,
                  bottom: 20,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SizedBox(
                        width: isDesktop ? 140 : 104,
                        height: isDesktop ? 210 : 156,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: VodexColors.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.5),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: VodexNetworkImage(
                            imageUrl: posterUrl,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              details.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: VodexColors.textPrimary,
                                fontSize: isDesktop ? 30 : 21,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                            if (details.tagline.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                '"${details.tagline}"',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: VodexColors.textSecondary,
                                  fontStyle: FontStyle.italic,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                VodexRatingBadge(rating: details.voteAverage),
                                _MetaPill(
                                  icon: Icons.schedule_rounded,
                                  label: details.formattedRuntime,
                                ),
                                _MetaPill(
                                  icon: Icons.calendar_today_rounded,
                                  label: details.releaseYear,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            20,
            horizontalPadding,
            40,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (details.genres.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: details.genres
                      .map(
                        (genre) => Chip(
                          label: Text(genre.name),
                          backgroundColor: VodexColors.surface,
                        ),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: 22),
              ],
              const _SectionHeading(title: 'Synopsis'),
              const SizedBox(height: 8),
              Text(
                details.overview.isNotEmpty
                    ? details.overview
                    : 'No synopsis available for this title.',
                style: const TextStyle(
                  color: VodexColors.textSecondary,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 26),
              const _SectionHeading(title: 'Production'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _StatCard(label: 'Status', value: details.status),
                  _StatCard(
                    label: 'Budget',
                    value: _formatCurrency(details.budget),
                  ),
                  _StatCard(
                    label: 'Revenue',
                    value: _formatCurrency(details.revenue),
                  ),
                  _StatCard(
                    label: 'Studio',
                    value: details.productionCompanies.isNotEmpty
                        ? details.productionCompanies
                            .map((c) => c.name)
                            .take(2)
                            .join(', ')
                        : 'N/A',
                  ),
                ],
              ),
              if (videos.isNotEmpty) ...[
                const SizedBox(height: 28),
                const _SectionHeading(title: 'Trailers & Videos'),
                const SizedBox(height: 12),
                SizedBox(
                  height: 196,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: videos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final video = videos[index];
                      return _VideoCard(
                        video: video,
                        onTap: () => onVideoTap(video),
                      );
                    },
                  ),
                ),
              ],
              if (galleryUrls.isNotEmpty) ...[
                const SizedBox(height: 28),
                const _SectionHeading(title: 'Media Gallery'),
                const SizedBox(height: 12),
                SizedBox(
                  height: 148,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: galleryUrls.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final url = galleryUrls[index];
                      return GestureDetector(
                        onTap: () => onImageTap(galleryUrls, index),
                        child: Container(
                          width: 240,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: VodexColors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: VodexNetworkImage(
                            imageUrl: url,
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: VodexColors.crimson,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: VodexColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: VodexColors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: VodexColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: VodexColors.textSecondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: VodexColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 155),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: VodexColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VodexColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: VodexColors.textMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: VodexColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.video, required this.onTap});

  final VideoItem video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: video.isYouTube ? onTap : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 252,
        decoration: BoxDecoration(
          color: VodexColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: VodexColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  VodexNetworkImage(
                    imageUrl: video.youtubeThumbnailUrl,
                    fit: BoxFit.cover,
                    placeholderIcon: Icons.ondemand_video_rounded,
                  ),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: VodexColors.crimson.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: VodexColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${video.type.label} • ${video.site.label}',
                    style: const TextStyle(
                      color: VodexColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaLightboxDialog extends StatefulWidget {
  const _MediaLightboxDialog({
    required this.imageUrls,
    required this.initialIndex,
  });

  final List<String> imageUrls;
  final int initialIndex;

  @override
  State<_MediaLightboxDialog> createState() => _MediaLightboxDialogState();
}

class _MediaLightboxDialogState extends State<_MediaLightboxDialog> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.imageUrls.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (_, index) {
              return InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: VodexNetworkImage(
                      imageUrl: widget.imageUrls[index],
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: VodexColors.surface,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: VodexColors.surface.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_currentIndex + 1} / ${widget.imageUrls.length}',
                  style: const TextStyle(
                    color: VodexColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLoadingSkeleton extends StatelessWidget {
  const _DetailLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            VodexShimmerBox(height: 260, borderRadius: 18),
            SizedBox(height: 20),
            VodexShimmerBox(width: 240, height: 28, borderRadius: 8),
            SizedBox(height: 12),
            VodexShimmerBox(width: 180, height: 18, borderRadius: 8),
            SizedBox(height: 20),
            VodexShimmerBox(height: 110, borderRadius: 12),
          ],
        ),
      ),
    );
  }
}

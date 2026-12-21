import 'package:equatable/equatable.dart';
import 'package:tmdbb/model/movie_details.dart';
import 'package:tmdbb/model/movie_images.dart';
import 'package:tmdbb/model/movie_videos.dart';

enum MovieDetailStatus { initial, loading, loaded, error }

class MovieDetailState extends Equatable {
  const MovieDetailState({
    this.status = MovieDetailStatus.initial,
    this.details,
    this.images,
    this.videos,
    this.errorMessage,
  });

  final MovieDetailStatus status;
  final MovieDetails? details;
  final MovieImages? images;
  final MovieVideos? videos;
  final String? errorMessage;

  MovieDetailState copyWith({
    MovieDetailStatus? status,
    MovieDetails? details,
    MovieImages? images,
    MovieVideos? videos,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MovieDetailState(
      status: status ?? this.status,
      details: details ?? this.details,
      images: images ?? this.images,
      videos: videos ?? this.videos,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, details, images, videos, errorMessage];
}

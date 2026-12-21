import 'package:equatable/equatable.dart';
import 'package:tmdbb/model/json_helpers.dart';

/// Response model for `GET /movie/{movie_id}/images`.
class MovieImages extends Equatable {
  const MovieImages({
    required this.id,
    required this.backdrops,
    required this.logos,
    required this.posters,
  });

  factory MovieImages.fromJson(Map<String, dynamic> json) {
    return MovieImages(
      id: JsonHelpers.asInt(json['id']),
      backdrops: JsonHelpers.asModelList(json['backdrops'], ImageItem.fromJson),
      logos: JsonHelpers.asModelList(json['logos'], ImageItem.fromJson),
      posters: JsonHelpers.asModelList(json['posters'], ImageItem.fromJson),
    );
  }

  final int id;
  final List<ImageItem> backdrops;
  final List<ImageItem> logos;
  final List<ImageItem> posters;

  bool get isEmpty => backdrops.isEmpty && logos.isEmpty && posters.isEmpty;

  Map<String, dynamic> toJson() => {
        'id': id,
        'backdrops': backdrops.map((e) => e.toJson()).toList(growable: false),
        'logos': logos.map((e) => e.toJson()).toList(growable: false),
        'posters': posters.map((e) => e.toJson()).toList(growable: false),
      };

  @override
  List<Object?> get props => [id, backdrops, logos, posters];
}

class ImageItem extends Equatable {
  const ImageItem({
    required this.aspectRatio,
    required this.height,
    this.iso6391,
    this.filePath,
    required this.voteAverage,
    required this.voteCount,
    required this.width,
  });

  factory ImageItem.fromJson(Map<String, dynamic> json) {
    return ImageItem(
      aspectRatio: JsonHelpers.asDouble(json['aspect_ratio']),
      height: JsonHelpers.asInt(json['height']),
      iso6391: JsonHelpers.asNullableString(json['iso_639_1']),
      filePath: JsonHelpers.asNullableString(json['file_path']),
      voteAverage: JsonHelpers.asDouble(json['vote_average']),
      voteCount: JsonHelpers.asInt(json['vote_count']),
      width: JsonHelpers.asInt(json['width']),
    );
  }

  final double aspectRatio;
  final int height;
  final String? iso6391;
  final String? filePath;
  final double voteAverage;
  final int voteCount;
  final int width;

  Map<String, dynamic> toJson() => {
        'aspect_ratio': aspectRatio,
        'height': height,
        'iso_639_1': iso6391,
        'file_path': filePath,
        'vote_average': voteAverage,
        'vote_count': voteCount,
        'width': width,
      };

  @override
  List<Object?> get props => [
        aspectRatio,
        height,
        iso6391,
        filePath,
        voteAverage,
        voteCount,
        width,
      ];
}

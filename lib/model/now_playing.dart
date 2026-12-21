import 'package:equatable/equatable.dart';
import 'package:tmdbb/model/json_helpers.dart';
import 'package:tmdbb/model/movie.dart';

/// Response model for `GET /movie/now_playing`.
class NowPlaying extends Equatable {
  const NowPlaying({
    this.dates,
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  factory NowPlaying.fromJson(Map<String, dynamic> json) {
    final datesJson = json['dates'];
    return NowPlaying(
      dates: datesJson is Map<String, dynamic> ? Dates.fromJson(datesJson) : null,
      page: JsonHelpers.asInt(json['page'], fallback: 1),
      results: JsonHelpers.asModelList(json['results'], MovieResult.fromJson),
      totalPages: JsonHelpers.asInt(json['total_pages'], fallback: 1),
      totalResults: JsonHelpers.asInt(json['total_results']),
    );
  }

  final Dates? dates;
  final int page;
  final List<MovieResult> results;
  final int totalPages;
  final int totalResults;

  Map<String, dynamic> toJson() => {
        'dates': dates?.toJson(),
        'page': page,
        'results': results.map((m) => m.toJson()).toList(growable: false),
        'total_pages': totalPages,
        'total_results': totalResults,
      };

  @override
  List<Object?> get props => [dates, page, results, totalPages, totalResults];
}

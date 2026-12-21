import 'package:equatable/equatable.dart';
import 'package:tmdbb/model/json_helpers.dart';
import 'package:tmdbb/model/movie.dart';

/// Response model for `GET /movie/popular`.
class Popular extends Equatable {
  const Popular({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  factory Popular.fromJson(Map<String, dynamic> json) {
    return Popular(
      page: JsonHelpers.asInt(json['page'], fallback: 1),
      results: JsonHelpers.asModelList(json['results'], MovieResult.fromJson),
      totalPages: JsonHelpers.asInt(json['total_pages'], fallback: 1),
      totalResults: JsonHelpers.asInt(json['total_results']),
    );
  }

  final int page;
  final List<MovieResult> results;
  final int totalPages;
  final int totalResults;

  Map<String, dynamic> toJson() => {
        'page': page,
        'results': results.map((m) => m.toJson()).toList(growable: false),
        'total_pages': totalPages,
        'total_results': totalResults,
      };

  @override
  List<Object?> get props => [page, results, totalPages, totalResults];
}

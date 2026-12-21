import 'package:dio/dio.dart';

/// Exception thrown by [TmdbApiClient] when TMDB requests fail or credentials are missing.
class TmdbApiException implements Exception {
  const TmdbApiException({
    required this.message,
    this.statusCode,
    this.type,
  });

  factory TmdbApiException.fromDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final serverMessage = data['status_message']?.toString().trim();
      if (serverMessage != null && serverMessage.isNotEmpty) {
        return TmdbApiException(
          message: serverMessage,
          statusCode: statusCode,
          type: error.type,
        );
      }
    }

    final message = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout =>
        'Request to TMDB timed out. Please check your connection and try again.',
      DioExceptionType.connectionError =>
        'Unable to reach TMDB servers. Check your internet connection.',
      DioExceptionType.cancel => 'Request was cancelled.',
      DioExceptionType.badCertificate =>
        'SSL certificate verification failed for TMDB.',
      DioExceptionType.badResponse =>
        'TMDB returned an unexpected error (${statusCode ?? 'unknown'}).',
      DioExceptionType.unknown =>
        error.message ?? 'An unexpected network error occurred.',
    };

    return TmdbApiException(
      message: message,
      statusCode: statusCode,
      type: error.type,
    );
  }

  final String message;
  final int? statusCode;
  final DioExceptionType? type;

  @override
  String toString() =>
      'TmdbApiException(statusCode: $statusCode, message: $message)';
}

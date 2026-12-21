import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuration loaded exclusively from `.env` via `flutter_dotenv`.
///
/// Never hardcodes `TMDB_READ_ACCESS_TOKEN` or `TMDB_API_KEY` in Dart source.
class EnvConfig {
  EnvConfig._(this._env);

  /// Creates an [EnvConfig] backed by the global [dotenv.env] map.
  factory EnvConfig.fromDotEnv() => EnvConfig._(
        dotenv.isInitialized ? dotenv.env : const <String, String>{},
      );

  /// Creates an [EnvConfig] backed by a custom environment map (useful in tests).
  factory EnvConfig.fromMap(Map<String, String> env) => EnvConfig._(env);

  static const String defaultBaseUrl = 'https://api.themoviedb.org/3';
  static const String defaultImageBaseUrl = 'https://image.tmdb.org/t/p';

  final Map<String, String> _env;

  String _read(String key) => (_env[key] ?? '').trim();

  /// TMDB v4 Read Access Token used as `Authorization: Bearer <token>`.
  String get tmdbReadAccessToken => _read('TMDB_READ_ACCESS_TOKEN');

  /// TMDB v3 API Key used as fallback query parameter `api_key`.
  String get tmdbApiKey => _read('TMDB_API_KEY');

  /// Base URL for TMDB v3 REST API.
  String get tmdbBaseUrl {
    final configured = _read('TMDB_BASE_URL');
    if (configured.isEmpty) return defaultBaseUrl;
    return configured.endsWith('/')
        ? configured.substring(0, configured.length - 1)
        : configured;
  }

  /// Base URL for TMDB image CDN.
  String get tmdbImageBaseUrl {
    final configured = _read('TMDB_IMAGE_BASE_URL');
    if (configured.isEmpty) return defaultImageBaseUrl;
    return configured.endsWith('/')
        ? configured.substring(0, configured.length - 1)
        : configured;
  }

  bool get hasReadAccessToken => tmdbReadAccessToken.isNotEmpty;

  bool get hasApiKey => tmdbApiKey.isNotEmpty;

  bool get hasCredentials => hasReadAccessToken || hasApiKey;

  /// Builds a full TMDB poster URL for [path], or `null` if [path] is empty.
  String? posterUrl(String? path, {String size = 'w500'}) =>
      _buildImageUrl(path, size: size);

  /// Builds a full TMDB backdrop URL for [path], or `null` if [path] is empty.
  String? backdropUrl(String? path, {String size = 'w1280'}) =>
      _buildImageUrl(path, size: size);

  String? _buildImageUrl(String? path, {required String size}) {
    final trimmed = path?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$tmdbImageBaseUrl/$size$normalizedPath';
  }

  // Static convenience accessors reading from `dotenv.env`.
  static String get readAccessToken => EnvConfig.fromDotEnv().tmdbReadAccessToken;
  static String get apiKey => EnvConfig.fromDotEnv().tmdbApiKey;
  static String get baseUrl => EnvConfig.fromDotEnv().tmdbBaseUrl;
  static String get imageBaseUrl => EnvConfig.fromDotEnv().tmdbImageBaseUrl;

  static String? buildPosterUrl(String? path, {String size = 'w500'}) =>
      EnvConfig.fromDotEnv().posterUrl(path, size: size);

  static String? buildBackdropUrl(String? path, {String size = 'w1280'}) =>
      EnvConfig.fromDotEnv().backdropUrl(path, size: size);
}

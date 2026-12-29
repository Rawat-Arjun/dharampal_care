/// Build-time configuration for the Dharampal Care patient app.
///
/// The backend base URL is supplied with
/// `--dart-define=API_BASE_URL=https://...`. When it is omitted, the app still
/// starts and authentication UI remains usable, but API requests fail fast
/// with a configuration error until a base URL is provided.
class AppConfig {
  AppConfig({required String apiBaseUrl})
    : apiBaseUrl = _normalizeBaseUrl(apiBaseUrl);

  factory AppConfig.fromEnvironment() {
    const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');
    return AppConfig(apiBaseUrl: apiBaseUrl);
  }

  /// Normalized base URL without a trailing slash, or an empty string when
  /// `API_BASE_URL` was not provided.
  final String apiBaseUrl;

  bool get hasApiBaseUrl => apiBaseUrl.isNotEmpty;

  static String _normalizeBaseUrl(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    final Uri? uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw ArgumentError.value(
        raw,
        'apiBaseUrl',
        'API_BASE_URL must be an absolute http(s) URL',
      );
    }

    return trimmed.replaceFirst(RegExp(r'/+$'), '');
  }
}

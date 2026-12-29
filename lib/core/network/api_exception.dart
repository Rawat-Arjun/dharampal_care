/// Stable failure categories exposed by the API client.
///
/// Screens and feature services map these codes to localized messages instead
/// of depending on HTTP status codes or raw backend error bodies.
enum ApiErrorCode {
  configuration,
  network,
  timeout,
  unauthorized,
  forbidden,
  validation,
  notFound,
  server,
  invalidResponse,
  unknown,
}

/// Typed failure raised by [ApiClient] for transport, HTTP and parsing errors.
///
/// The optional [cause] and [statusCode] are kept for diagnostics and tests.
/// They must never be shown directly to patients and must not contain tokens
/// or patient data in logs.
class ApiException implements Exception {
  const ApiException(this.code, {this.statusCode, this.cause});

  final ApiErrorCode code;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() =>
      'ApiException(${code.name}${statusCode == null ? '' : ', $statusCode'})';
}

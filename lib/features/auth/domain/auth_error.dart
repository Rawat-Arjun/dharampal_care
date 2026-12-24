/// Authentication failures exposed by the authentication layer.
///
/// Services translate provider-specific errors into these stable codes so UI
/// code and session logic never depend on Firebase exception messages.
enum AuthErrorCode {
  configurationMissing,
  invalidCredentials,
  emailAlreadyInUse,
  weakPassword,
  invalidEmail,
  tooManyRequests,
  network,
  userDisabled,
  userNotFound,
  sessionExpired,
  invalidVerificationCode,
  invalidVerificationId,
  verificationExpired,
  verificationTimeout,
  quotaExceeded,
  invalidPhoneNumber,
  credentialAlreadyInUse,
  providerAlreadyLinked,
  requiresRecentLogin,
  operationNotAllowed,
  notAuthenticated,
  operationInProgress,
  unknown,
}

/// Typed authentication failure.
///
/// The optional [cause] is kept for diagnostics and tests only. Its contents
/// are never shown to patients or written to logs because provider errors can
/// contain account identifiers.
class AuthException implements Exception {
  const AuthException(this.code, {this.cause});

  final AuthErrorCode code;
  final Object? cause;

  @override
  String toString() => 'AuthException(${code.name})';
}

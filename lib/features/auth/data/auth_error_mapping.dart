import 'package:dharampal_care/features/auth/domain/auth_error.dart';

/// Maps Firebase Authentication error codes to stable app error codes.
///
/// Kept as a pure function so the mapping is easy to unit test without a
/// Firebase project. Unrecognised codes fall back to [AuthErrorCode.unknown]
/// instead of exposing provider messages to the patient.
AuthErrorCode mapFirebaseAuthErrorCode(String code) {
  return switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'invalid-login-credentials' => AuthErrorCode.invalidCredentials,
    'user-not-found' => AuthErrorCode.userNotFound,
    'email-already-in-use' => AuthErrorCode.emailAlreadyInUse,
    'weak-password' => AuthErrorCode.weakPassword,
    'invalid-email' => AuthErrorCode.invalidEmail,
    'too-many-requests' => AuthErrorCode.tooManyRequests,
    'network-request-failed' => AuthErrorCode.network,
    'user-disabled' => AuthErrorCode.userDisabled,
    'user-token-expired' ||
    'invalid-user-token' ||
    'token-expired' => AuthErrorCode.sessionExpired,
    'invalid-verification-code' => AuthErrorCode.invalidVerificationCode,
    'missing-verification-code' => AuthErrorCode.invalidVerificationCode,
    'invalid-verification-id' => AuthErrorCode.invalidVerificationId,
    'session-expired' || 'code-expired' => AuthErrorCode.verificationExpired,
    'quota-exceeded' => AuthErrorCode.quotaExceeded,
    'invalid-phone-number' ||
    'missing-phone-number' => AuthErrorCode.invalidPhoneNumber,
    'credential-already-in-use' => AuthErrorCode.credentialAlreadyInUse,
    'provider-already-linked' => AuthErrorCode.providerAlreadyLinked,
    'requires-recent-login' => AuthErrorCode.requiresRecentLogin,
    'operation-not-allowed' => AuthErrorCode.operationNotAllowed,
    'app-not-authorized' ||
    'missing-app-credential' ||
    'invalid-app-credential' => AuthErrorCode.configurationMissing,
    _ => AuthErrorCode.unknown,
  };
}

/// Converts any thrown Firebase error into an [AuthException].
AuthException authExceptionFromFirebaseCode(String code) {
  return AuthException(mapFirebaseAuthErrorCode(code), cause: code);
}

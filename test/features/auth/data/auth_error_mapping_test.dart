import 'package:dharampal_care/features/auth/data/auth_error_mapping.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Firebase auth error mapping', () {
    test('maps email and password failures to stable codes', () {
      expect(
        mapFirebaseAuthErrorCode('invalid-credential'),
        AuthErrorCode.invalidCredentials,
      );
      expect(
        mapFirebaseAuthErrorCode('wrong-password'),
        AuthErrorCode.invalidCredentials,
      );
      expect(
        mapFirebaseAuthErrorCode('invalid-login-credentials'),
        AuthErrorCode.invalidCredentials,
      );
      expect(
        mapFirebaseAuthErrorCode('email-already-in-use'),
        AuthErrorCode.emailAlreadyInUse,
      );
      expect(
        mapFirebaseAuthErrorCode('weak-password'),
        AuthErrorCode.weakPassword,
      );
      expect(
        mapFirebaseAuthErrorCode('invalid-email'),
        AuthErrorCode.invalidEmail,
      );
      expect(
        mapFirebaseAuthErrorCode('user-not-found'),
        AuthErrorCode.userNotFound,
      );
      expect(
        mapFirebaseAuthErrorCode('user-disabled'),
        AuthErrorCode.userDisabled,
      );
      expect(
        mapFirebaseAuthErrorCode('too-many-requests'),
        AuthErrorCode.tooManyRequests,
      );
      expect(
        mapFirebaseAuthErrorCode('network-request-failed'),
        AuthErrorCode.network,
      );
      expect(
        mapFirebaseAuthErrorCode('operation-not-allowed'),
        AuthErrorCode.operationNotAllowed,
      );
    });

    test('maps phone verification and linking failures', () {
      expect(
        mapFirebaseAuthErrorCode('invalid-verification-code'),
        AuthErrorCode.invalidVerificationCode,
      );
      expect(
        mapFirebaseAuthErrorCode('invalid-verification-id'),
        AuthErrorCode.invalidVerificationId,
      );
      expect(
        mapFirebaseAuthErrorCode('session-expired'),
        AuthErrorCode.verificationExpired,
      );
      expect(
        mapFirebaseAuthErrorCode('missing-verification-code'),
        AuthErrorCode.invalidVerificationCode,
      );
      expect(
        mapFirebaseAuthErrorCode('quota-exceeded'),
        AuthErrorCode.quotaExceeded,
      );
      expect(
        mapFirebaseAuthErrorCode('invalid-phone-number'),
        AuthErrorCode.invalidPhoneNumber,
      );
      expect(
        mapFirebaseAuthErrorCode('credential-already-in-use'),
        AuthErrorCode.credentialAlreadyInUse,
      );
      expect(
        mapFirebaseAuthErrorCode('email-already-in-use'),
        AuthErrorCode.emailAlreadyInUse,
      );
      expect(
        mapFirebaseAuthErrorCode('provider-already-linked'),
        AuthErrorCode.providerAlreadyLinked,
      );
      expect(
        mapFirebaseAuthErrorCode('requires-recent-login'),
        AuthErrorCode.requiresRecentLogin,
      );
    });

    test('maps missing configuration and session errors', () {
      expect(
        mapFirebaseAuthErrorCode('app-not-authorized'),
        AuthErrorCode.configurationMissing,
      );
      expect(
        mapFirebaseAuthErrorCode('missing-app-credential'),
        AuthErrorCode.configurationMissing,
      );
      expect(
        mapFirebaseAuthErrorCode('user-token-expired'),
        AuthErrorCode.sessionExpired,
      );
      expect(
        mapFirebaseAuthErrorCode('invalid-user-token'),
        AuthErrorCode.sessionExpired,
      );
    });

    test('unknown provider codes never leak provider messages', () {
      expect(
        mapFirebaseAuthErrorCode('some-future-error-code'),
        AuthErrorCode.unknown,
      );
      final AuthException exception = authExceptionFromFirebaseCode(
        'some-future-error-code',
      );
      expect(exception.code, AuthErrorCode.unknown);
      expect(exception.toString(), 'AuthException(unknown)');
    });
  });
}

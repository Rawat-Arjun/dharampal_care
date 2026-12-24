import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/auth_service.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/domain/phone_verification.dart';

/// Authentication service used when Firebase has no valid project
/// configuration in the current build.
///
/// It fails closed: nobody is signed in, no auth state is emitted and every
/// operation reports a configuration error. The app remains usable enough to
/// show a clear setup message instead of crashing at launch.
class UnavailableAuthService implements AuthService {
  const UnavailableAuthService();

  static const AuthException _error = AuthException(
    AuthErrorCode.configurationMissing,
  );

  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> authStateChanges() => const Stream<AuthUser?>.empty();

  @override
  Future<AuthUser> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) => Future<AuthUser>.error(_error);

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) => Future<AuthUser>.error(_error);

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      Future<void>.error(_error);

  @override
  Future<String> getIdToken({bool forceRefresh = false}) =>
      Future<String>.error(_error);

  @override
  Future<AuthUser> linkEmail({
    required String email,
    required String password,
  }) => Future<AuthUser>.error(_error);

  @override
  Future<PhoneVerificationStart> startPhoneVerification({
    required String phoneNumber,
    int? forceResendingToken,
    bool linkToCurrentUser = false,
    String? displayName,
  }) => Future<PhoneVerificationStart>.error(_error);

  @override
  Future<AuthUser> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
    bool linkToCurrentUser = false,
    String? displayName,
  }) => Future<AuthUser>.error(_error);

  @override
  Future<void> signOut() async {}
}

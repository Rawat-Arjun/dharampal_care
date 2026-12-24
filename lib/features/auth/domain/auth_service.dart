import 'dart:async';

import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/domain/phone_verification.dart';

/// Authentication operations used by the application session.
///
/// The production implementation wraps Firebase Authentication. Tests use
/// in-memory implementations of this interface instead of real Firebase SDKs.
abstract interface class AuthService {
  /// The currently signed-in user, if any.
  AuthUser? get currentUser;

  /// Emits when the user signs in or signs out.
  Stream<AuthUser?> authStateChanges();

  /// Creates an account with email and password and signs it in.
  Future<AuthUser> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  });

  /// Signs in an existing account with email and password.
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });

  /// Sends a Firebase password reset email.
  Future<void> sendPasswordResetEmail(String email);

  /// Returns a fresh Firebase ID token for backend authentication.
  ///
  /// Throws [AuthException] with [AuthErrorCode.notAuthenticated] when there
  /// is no signed-in user.
  Future<String> getIdToken({bool forceRefresh = false});

  /// Links an email/password credential to the currently signed-in user.
  Future<AuthUser> linkEmail({required String email, required String password});

  /// Sends an SMS OTP to [phoneNumber] in E.164 format.
  ///
  /// When [linkToCurrentUser] is true, automatic verification links the phone
  /// to the signed-in user instead of signing in. [displayName] is applied
  /// only to newly created phone accounts.
  Future<PhoneVerificationStart> startPhoneVerification({
    required String phoneNumber,
    int? forceResendingToken,
    bool linkToCurrentUser = false,
    String? displayName,
  });

  /// Verifies [smsCode] for [verificationId].
  ///
  /// When [linkToCurrentUser] is true, uses Firebase credential linking on the
  /// current user. Otherwise signs in (creating the Firebase user when
  /// needed). [displayName] is applied only to newly created accounts.
  Future<AuthUser> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
    bool linkToCurrentUser = false,
    String? displayName,
  });

  /// Signs out from Firebase Authentication.
  Future<void> signOut();
}

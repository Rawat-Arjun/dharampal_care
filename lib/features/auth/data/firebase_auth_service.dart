import 'dart:async';

import 'package:dharampal_care/features/auth/data/auth_error_mapping.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/auth_service.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/domain/phone_verification.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase Authentication implementation of [AuthService].
///
/// This is the only class in the patient authentication feature that talks to
/// the Firebase Auth SDK. It never logs credentials, OTPs or tokens and keeps
/// verification IDs in memory only for the lifetime of a verification flow.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService(
    this._firebaseAuth, {
    this.autoVerificationTimeout = const Duration(seconds: 30),
  });

  final FirebaseAuth _firebaseAuth;

  /// Firebase's SMS auto-retrieval timeout.
  final Duration autoVerificationTimeout;

  @override
  AuthUser? get currentUser => _toAuthUser(_firebaseAuth.currentUser);

  @override
  Stream<AuthUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map(_toAuthUser);
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _run(() async {
      final UserCredential credential = await _firebaseAuth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
      final User? created = credential.user;
      if (created == null) {
        throw const AuthException(AuthErrorCode.unknown);
      }

      final String name = fullName.trim();
      if (name.isNotEmpty) {
        await _tryUpdateDisplayName(created, name);
      }
      return _requireUser(_firebaseAuth.currentUser ?? created);
    });
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _run(() async {
      final UserCredential credential = await _firebaseAuth
          .signInWithEmailAndPassword(email: email.trim(), password: password);
      return _requireUser(credential.user);
    });
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _run(() async {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    });
  }

  @override
  Future<String> getIdToken({bool forceRefresh = false}) {
    return _run(() async {
      final User? user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthException(AuthErrorCode.notAuthenticated);
      }
      final String? token = await user.getIdToken(forceRefresh);
      if (token == null || token.isEmpty) {
        throw const AuthException(AuthErrorCode.sessionExpired);
      }
      return token;
    });
  }

  @override
  Future<AuthUser> linkEmail({
    required String email,
    required String password,
  }) {
    return _run(() async {
      final User current = _requireCurrentUser();
      final UserCredential credential = await current.linkWithCredential(
        EmailAuthProvider.credential(email: email.trim(), password: password),
      );
      return _requireUser(credential.user ?? _firebaseAuth.currentUser);
    });
  }

  @override
  Future<PhoneVerificationStart> startPhoneVerification({
    required String phoneNumber,
    int? forceResendingToken,
    bool linkToCurrentUser = false,
    String? displayName,
  }) {
    return _run(() async {
      final Completer<PhoneVerificationStart> completer =
          Completer<PhoneVerificationStart>();

      void completeError(AuthException error) {
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
      }

      Future<void> completeWithCredential(AuthCredential credential) async {
        if (completer.isCompleted) {
          return;
        }
        try {
          final AuthUser user;
          if (linkToCurrentUser) {
            final User current = _requireCurrentUser();
            final UserCredential linked = await current.linkWithCredential(
              credential,
            );
            user = _requireUser(linked.user ?? _firebaseAuth.currentUser);
          } else {
            final UserCredential signedIn = await _firebaseAuth
                .signInWithCredential(credential);
            final User? account = signedIn.user;
            if (account == null) {
              throw const AuthException(AuthErrorCode.unknown);
            }
            user = await _applyNameForNewAccount(
              account,
              isNewUser: signedIn.additionalUserInfo?.isNewUser ?? false,
              displayName: displayName,
            );
          }
          if (!completer.isCompleted) {
            completer.complete(PhoneVerificationStart.completed(user));
          }
        } catch (error) {
          completeError(_asAuthException(error));
        }
      }

      try {
        await _firebaseAuth.verifyPhoneNumber(
          phoneNumber: phoneNumber,
          forceResendingToken: forceResendingToken,
          timeout: autoVerificationTimeout,
          verificationCompleted: (PhoneAuthCredential credential) {
            unawaited(completeWithCredential(credential));
          },
          verificationFailed: (FirebaseAuthException exception) {
            completeError(authExceptionFromFirebaseCode(exception.code));
          },
          codeSent: (String verificationId, int? resendToken) {
            if (!completer.isCompleted) {
              completer.complete(
                PhoneVerificationStart.codeSent(
                  verificationId: verificationId,
                  resendToken: resendToken,
                ),
              );
            }
          },
          codeAutoRetrievalTimeout: (String verificationId) {
            if (!completer.isCompleted) {
              completeError(
                const AuthException(AuthErrorCode.verificationTimeout),
              );
            }
          },
        );
      } catch (error) {
        completeError(_asAuthException(error));
      }

      return completer.future;
    });
  }

  @override
  Future<AuthUser> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
    bool linkToCurrentUser = false,
    String? displayName,
  }) {
    return _run(() async {
      final PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      if (linkToCurrentUser) {
        final User current = _requireCurrentUser();
        final UserCredential linked = await current.linkWithCredential(
          credential,
        );
        return _requireUser(linked.user ?? _firebaseAuth.currentUser);
      }

      final UserCredential signedIn = await _firebaseAuth.signInWithCredential(
        credential,
      );
      final User? account = signedIn.user;
      if (account == null) {
        throw const AuthException(AuthErrorCode.unknown);
      }
      return _applyNameForNewAccount(
        account,
        isNewUser: signedIn.additionalUserInfo?.isNewUser ?? false,
        displayName: displayName,
      );
    });
  }

  @override
  Future<void> signOut() {
    return _run(_firebaseAuth.signOut);
  }

  User _requireCurrentUser() {
    final User? user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthException(AuthErrorCode.notAuthenticated);
    }
    return user;
  }

  AuthUser _requireUser(User? user) {
    if (user == null) {
      throw const AuthException(AuthErrorCode.unknown);
    }
    return _toAuthUser(user)!;
  }

  /// Best-effort display name update for newly created accounts.
  ///
  /// The account already exists at this point, so a profile metadata failure
  /// must not make registration look failed or leave the new user signed in
  /// without a completed session.
  Future<void> _tryUpdateDisplayName(User user, String name) async {
    try {
      await user.updateDisplayName(name);
    } on FirebaseAuthException {
      // The account is still valid; the backend profile remains authoritative.
    }
  }

  Future<AuthUser> _applyNameForNewAccount(
    User account, {
    required bool isNewUser,
    required String? displayName,
  }) async {
    final String name = displayName?.trim() ?? '';
    if (isNewUser && name.isNotEmpty) {
      await _tryUpdateDisplayName(account, name);
    }
    return _requireUser(_firebaseAuth.currentUser ?? account);
  }

  AuthUser? _toAuthUser(User? user) {
    if (user == null) {
      return null;
    }
    return AuthUser(
      uid: user.uid,
      email: user.email,
      phoneNumber: user.phoneNumber,
      displayName: user.displayName,
      providerIds: user.providerData
          .map((UserInfo info) => info.providerId)
          .toSet(),
    );
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw _asAuthException(error);
    }
  }

  AuthException _asAuthException(Object error) {
    if (error is AuthException) {
      return error;
    }
    if (error is FirebaseAuthException) {
      return authExceptionFromFirebaseCode(error.code);
    }
    return AuthException(AuthErrorCode.unknown, cause: error);
  }
}

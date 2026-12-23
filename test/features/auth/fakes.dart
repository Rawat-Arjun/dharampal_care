import 'dart:async';

import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/auth_service.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile_service.dart';
import 'package:dharampal_care/features/auth/domain/phone_verification.dart';

/// In-memory [AuthService] for tests.
///
/// No Firebase SDK, network or real SMS is involved. Tests can configure
/// results, errors and gates (completers) to observe loading states.
class FakeAuthService implements AuthService {
  // ignore: prefer_initializing_formals
  FakeAuthService({AuthUser? currentUser}) : _currentUser = currentUser {
    _controller = StreamController<AuthUser?>.broadcast();
  }

  AuthUser? _currentUser;
  late final StreamController<AuthUser?> _controller;

  final List<String> calls = <String>[];
  final List<String> registeredEmails = <String>[];
  final List<String> signedInEmails = <String>[];
  final List<String> resetEmails = <String>[];
  final List<String> linkedEmails = <String>[];
  final List<
    ({String phoneNumber, int? resendToken, bool link, String? displayName})
  >
  phoneStartCalls =
      <
        ({String phoneNumber, int? resendToken, bool link, String? displayName})
      >[];
  final List<
    ({String verificationId, String smsCode, bool link, String? displayName})
  >
  phoneVerifyCalls =
      <
        ({
          String verificationId,
          String smsCode,
          bool link,
          String? displayName,
        })
      >[];

  String idToken = 'fake-firebase-id-token';
  int getIdTokenCalls = 0;
  bool forceRefreshRequested = false;

  // Configurable errors.
  Object? registerError;
  Object? signInError;
  Object? resetError;
  Object? idTokenError;
  Object? phoneStartError;
  Object? phoneVerifyError;
  Object? linkEmailError;
  Object? signOutError;

  // Configurable gates for observing loading/disabled states.
  Completer<void>? registerGate;
  Completer<void>? signInGate;
  Completer<void>? resetGate;
  Completer<void>? phoneStartGate;
  Completer<void>? phoneVerifyGate;
  Completer<void>? linkEmailGate;
  Completer<void>? signOutGate;

  // Configurable results.
  AuthUser? registerUserOverride;
  AuthUser? signInUserOverride;
  AuthUser? phoneVerifyUserOverride;
  AuthUser? phoneAutoVerifyUser;
  String expectedOtp = '123456';
  String verificationId = 'fake-verification-id';
  int resendToken = 501;
  int _phoneStartCount = 0;
  String? _lastPhoneNumber;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> authStateChanges() => _controller.stream;

  /// Simulates an external Firebase auth state change.
  void emitAuthState(AuthUser? user) {
    _currentUser = user;
    _controller.add(user);
  }

  void _setUser(AuthUser? user) {
    _currentUser = user;
    _controller.add(user);
  }

  Future<void> _wait(Completer<void>? gate) async {
    if (gate != null) {
      await gate.future;
    }
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    calls.add('registerWithEmail');
    registeredEmails.add(email);
    await _wait(registerGate);
    if (registerError != null) {
      throw registerError!;
    }
    final AuthUser user =
        registerUserOverride ??
        AuthUser(
          uid: 'email-uid',
          email: email,
          displayName: fullName,
          providerIds: const <String>{'password'},
        );
    _setUser(user);
    return user;
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    calls.add('signInWithEmail');
    signedInEmails.add(email);
    await _wait(signInGate);
    if (signInError != null) {
      throw signInError!;
    }
    final AuthUser user =
        signInUserOverride ??
        AuthUser(
          uid: 'email-uid',
          email: email,
          displayName: 'Existing Patient',
          providerIds: const <String>{'password'},
        );
    _setUser(user);
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    calls.add('sendPasswordResetEmail');
    resetEmails.add(email);
    await _wait(resetGate);
    if (resetError != null) {
      throw resetError!;
    }
  }

  @override
  Future<String> getIdToken({bool forceRefresh = false}) async {
    calls.add('getIdToken');
    getIdTokenCalls++;
    forceRefreshRequested = forceRefresh;
    if (idTokenError != null) {
      throw idTokenError!;
    }
    if (_currentUser == null) {
      throw const AuthException(AuthErrorCode.notAuthenticated);
    }
    return idToken;
  }

  @override
  Future<AuthUser> linkEmail({
    required String email,
    required String password,
  }) async {
    calls.add('linkEmail');
    linkedEmails.add(email);
    await _wait(linkEmailGate);
    if (linkEmailError != null) {
      throw linkEmailError!;
    }
    final AuthUser? current = _currentUser;
    if (current == null) {
      throw const AuthException(AuthErrorCode.notAuthenticated);
    }
    final AuthUser linked = current.copyWith(
      email: email,
      providerIds: <String>{...current.providerIds, 'password'},
    );
    _setUser(linked);
    return linked;
  }

  @override
  Future<PhoneVerificationStart> startPhoneVerification({
    required String phoneNumber,
    int? forceResendingToken,
    bool linkToCurrentUser = false,
    String? displayName,
  }) async {
    calls.add('startPhoneVerification');
    phoneStartCalls.add((
      phoneNumber: phoneNumber,
      resendToken: forceResendingToken,
      link: linkToCurrentUser,
      displayName: displayName,
    ));
    _lastPhoneNumber = phoneNumber;
    await _wait(phoneStartGate);
    if (phoneStartError != null) {
      throw phoneStartError!;
    }
    _phoneStartCount++;
    if (phoneAutoVerifyUser != null) {
      final AuthUser autoUser = phoneAutoVerifyUser!;
      if (linkToCurrentUser) {
        final AuthUser? current = _currentUser;
        if (current == null) {
          throw const AuthException(AuthErrorCode.notAuthenticated);
        }
        final AuthUser linked = current.copyWith(
          phoneNumber: phoneNumber,
          providerIds: <String>{...current.providerIds, 'phone'},
        );
        _setUser(linked);
        return PhoneVerificationStart.completed(linked);
      }
      _setUser(autoUser);
      return PhoneVerificationStart.completed(autoUser);
    }
    return PhoneVerificationStart.codeSent(
      verificationId: _phoneStartCount == 1
          ? verificationId
          : '$verificationId-$_phoneStartCount',
      resendToken: resendToken,
    );
  }

  @override
  Future<AuthUser> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
    bool linkToCurrentUser = false,
    String? displayName,
  }) async {
    calls.add('verifyPhoneCode');
    phoneVerifyCalls.add((
      verificationId: verificationId,
      smsCode: smsCode,
      link: linkToCurrentUser,
      displayName: displayName,
    ));
    await _wait(phoneVerifyGate);
    if (phoneVerifyError != null) {
      throw phoneVerifyError!;
    }
    if (smsCode != expectedOtp) {
      throw const AuthException(AuthErrorCode.invalidVerificationCode);
    }
    if (linkToCurrentUser) {
      final AuthUser? current = _currentUser;
      if (current == null) {
        throw const AuthException(AuthErrorCode.notAuthenticated);
      }
      final AuthUser linked = current.copyWith(
        phoneNumber: _lastPhoneNumber,
        providerIds: <String>{...current.providerIds, 'phone'},
      );
      _setUser(linked);
      return linked;
    }
    final AuthUser user =
        phoneVerifyUserOverride ??
        AuthUser(
          uid: 'phone-uid',
          phoneNumber: _lastPhoneNumber,
          displayName: displayName,
          providerIds: const <String>{'phone'},
        );
    _setUser(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    await _wait(signOutGate);
    if (signOutError != null) {
      throw signOutError!;
    }
    _setUser(null);
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}

/// In-memory [PatientProfileService] for tests.
class FakePatientProfileService implements PatientProfileService {
  FakePatientProfileService({PatientProfile? profile})
    : profile = profile ?? const PatientProfile();

  final List<String> idTokens = <String>[];
  PatientProfile profile;
  Object? error;
  Completer<void>? gate;

  int get callCount => idTokens.length;

  @override
  Future<PatientProfile> getOrCreateProfile({required String idToken}) async {
    idTokens.add(idToken);
    if (gate != null) {
      await gate!.future;
    }
    if (error != null) {
      throw error!;
    }
    return profile;
  }
}

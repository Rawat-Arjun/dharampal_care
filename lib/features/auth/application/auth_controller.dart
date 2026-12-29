// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/auth_service.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/domain/auth_validators.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile_service.dart';
import 'package:dharampal_care/features/auth/domain/phone_verification.dart';
import 'package:flutter/foundation.dart';

/// High-level authentication state of the patient application.
enum AuthStatus {
  /// Reading the existing Firebase session on app launch.
  initializing,

  /// No Firebase user is signed in; onboarding is shown.
  unauthenticated,

  /// Firebase sign-in succeeded and the patient profile is being loaded.
  loadingProfile,

  /// Firebase sign-in succeeded, but the patient has no backend profile yet
  /// and must complete the profile creation form.
  profileCreationRequired,

  /// Both Firebase authentication and the backend patient profile are valid.
  authenticated,

  /// Firebase sign-in exists, but the patient profile could not be retrieved.
  profileError,
}

/// Cross-screen notice shown on the welcome screen after a forced sign-out.
enum SessionNotice { sessionExpired }

/// Coordinates Firebase authentication, backend patient profile retrieval and
/// the in-memory patient session.
///
/// This is the only state holder for authentication. UI screens call its
/// methods and render its status; they never call Firebase or networking code
/// directly. The patient is considered authenticated only while both a
/// Firebase user and a backend [PatientProfile] are present.
class AuthController extends ChangeNotifier {
  AuthController({
    required AuthService authService,
    required PatientProfileService patientProfileService,
    this.phoneResendCooldown = const Duration(seconds: 30),
  }) : _authService = authService,
       _patientProfileService = patientProfileService;

  final AuthService _authService;
  final PatientProfileService _patientProfileService;

  /// Minimum wait before another OTP SMS may be requested.
  final Duration phoneResendCooldown;

  AuthStatus _status = AuthStatus.initializing;
  AuthUser? _user;
  PatientProfile? _profile;
  PatientProfileErrorCode? _profileError;
  SessionNotice? _sessionNotice;
  StreamSubscription<AuthUser?>? _authSubscription;
  Future<void>? _initializeFuture;
  bool _mutationInProgress = false;
  bool _disposed = false;
  int _profileLoadToken = 0;

  AuthStatus get status => _status;
  AuthUser? get user => _user;
  PatientProfile? get profile => _profile;
  PatientProfileErrorCode? get profileError => _profileError;
  SessionNotice? get sessionNotice => _sessionNotice;

  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _user != null && _profile != null;

  /// Starts listening for external auth changes and restores an existing
  /// Firebase session once.
  Future<void> initialize() {
    return _initializeFuture ??= _initialize();
  }

  Future<void> _initialize() async {
    _mutationInProgress = true;
    _authSubscription = _authService.authStateChanges().listen(
      _onExternalAuthStateChanged,
      onError: (Object _) {
        // Authentication stream failures must not crash the app. The current
        // state is kept and can be retried or signed out from the UI.
      },
    );

    try {
      final AuthUser? user = _authService.currentUser;
      if (user == null) {
        _profileLoadToken++;
        _clearSession();
        _status = AuthStatus.unauthenticated;
        _notify();
      } else {
        await _loadProfile(user);
      }
    } finally {
      _mutationInProgress = false;
    }
  }

  void _onExternalAuthStateChanged(AuthUser? user) {
    if (_disposed || _mutationInProgress) {
      return;
    }

    if (user == null) {
      if (_status == AuthStatus.unauthenticated ||
          _status == AuthStatus.initializing) {
        return;
      }
      _profileLoadToken++;
      _clearSession();
      _status = AuthStatus.unauthenticated;
      _notify();
      return;
    }

    // Reconcile only when the signed-in account actually changes. This avoids
    // duplicate profile requests from repeated Firebase auth events and from
    // the stream event triggered by our own sign-in.
    if (_user?.uid == user.uid) {
      return;
    }
    unawaited(_loadProfile(user));
  }

  /// Loads the patient profile for the current Firebase user.
  ///
  /// The patient shell is shown only after the backend profile service returns
  /// a valid profile. Invalid/expired sessions sign out and return to Welcome;
  /// recoverable failures stay on the profile error screen.
  Future<void> _loadProfile(AuthUser user) async {
    final int token = ++_profileLoadToken;
    _user = user;
    _profile = null;
    _profileError = null;
    _status = AuthStatus.loadingProfile;
    _notify();

    try {
      final PatientProfile profile = await _patientProfileService.getProfile();
      if (!_isActiveProfileLoad(token)) {
        return;
      }

      _profile = profile;
      _profileError = null;
      _status = AuthStatus.authenticated;
      _notify();
    } on PatientProfileException catch (error) {
      if (!_isActiveProfileLoad(token)) {
        return;
      }
      switch (error.code) {
        case PatientProfileErrorCode.unauthorized:
          await _expireSession(token);
          return;
        case PatientProfileErrorCode.notFound:
          _setProfileCreationRequired(token);
          return;
        case PatientProfileErrorCode.backendNotConfigured:
        case PatientProfileErrorCode.network:
        case PatientProfileErrorCode.validation:
        case PatientProfileErrorCode.server:
        case PatientProfileErrorCode.invalidResponse:
        case PatientProfileErrorCode.unknown:
          _setProfileError(error.code, token);
          return;
      }
    } catch (error) {
      if (!_isActiveProfileLoad(token)) {
        return;
      }
      _setProfileError(PatientProfileErrorCode.unknown, token);
    }
  }

  bool _isActiveProfileLoad(int token) {
    return !_disposed &&
        token == _profileLoadToken &&
        _status == AuthStatus.loadingProfile;
  }

  bool _isActiveProfileCreation(int token) {
    return !_disposed &&
        token == _profileLoadToken &&
        _status == AuthStatus.profileCreationRequired;
  }

  void _setProfileCreationRequired(int token) {
    if (!_isActiveProfileLoad(token)) {
      return;
    }
    _profile = null;
    _profileError = null;
    _status = AuthStatus.profileCreationRequired;
    _notify();
  }

  bool _isInvalidSessionError(AuthErrorCode code) {
    return code == AuthErrorCode.sessionExpired ||
        code == AuthErrorCode.userDisabled ||
        code == AuthErrorCode.notAuthenticated ||
        code == AuthErrorCode.userNotFound;
  }

  void _setProfileError(PatientProfileErrorCode code, int token) {
    if (!_isActiveProfileLoad(token)) {
      return;
    }
    _profile = null;
    _profileError = code;
    _status = AuthStatus.profileError;
    _notify();
  }

  Future<void> _expireSession(int token) async {
    if (_disposed || token != _profileLoadToken) {
      return;
    }
    await expireSession();
  }

  /// Safely expires the current patient session after the API layer determines
  /// that the Firebase ID token is no longer accepted.
  ///
  /// Clears all in-memory session data, shows the session-expired notice on
  /// onboarding and signs out from Firebase. Calls while already signed out or
  /// while the app is still initializing are ignored, and concurrent calls are
  /// idempotent so only one sign-out is performed.
  Future<void> expireSession() async {
    if (_disposed ||
        _status == AuthStatus.unauthenticated ||
        _status == AuthStatus.initializing) {
      return;
    }

    _profileLoadToken++;
    final bool previousMutationState = _mutationInProgress;
    _mutationInProgress = true;
    _clearSession();
    _sessionNotice = SessionNotice.sessionExpired;
    _status = AuthStatus.unauthenticated;
    _notify();

    try {
      await _authService.signOut();
    } catch (_) {
      // The local session is already cleared. The invalid Firebase session is
      // not trusted even if remote sign-out failed.
    } finally {
      _mutationInProgress = previousMutationState;
    }
  }

  /// Retries patient profile retrieval after a recoverable failure.
  Future<void> retryProfile() async {
    if (_status != AuthStatus.profileError) {
      return;
    }
    final AuthUser? user = _authService.currentUser ?? _user;
    if (user == null) {
      _profileLoadToken++;
      _clearSession();
      _status = AuthStatus.unauthenticated;
      _notify();
      return;
    }
    await _loadProfile(user);
  }

  /// Creates the missing backend patient profile for the signed-in Firebase
  /// user and opens the patient shell on success.
  ///
  /// Recoverable failures are rethrown as [PatientProfileException] so the
  /// profile creation screen can show a localized error and let the patient
  /// retry without losing the entered form details. Invalid sessions clear the
  /// session and return to onboarding.
  Future<void> createProfile({
    required String fullName,
    required DateTime dateOfBirth,
    required PatientGender gender,
  }) async {
    if (_status != AuthStatus.profileCreationRequired) {
      throw const AuthException(AuthErrorCode.notAuthenticated);
    }
    if (_mutationInProgress) {
      throw const AuthException(AuthErrorCode.operationInProgress);
    }

    final int token = _profileLoadToken;
    final bool previousMutationState = _mutationInProgress;
    _mutationInProgress = true;
    try {
      final PatientProfile profile = await _patientProfileService.createProfile(
        fullName: fullName,
        dateOfBirth: dateOfBirth,
        gender: gender,
      );
      if (!_isActiveProfileCreation(token)) {
        return;
      }
      _profile = profile;
      _profileError = null;
      _status = AuthStatus.authenticated;
      _notify();
    } on PatientProfileException catch (error) {
      if (!_isActiveProfileCreation(token)) {
        return;
      }
      if (error.code == PatientProfileErrorCode.unauthorized) {
        await expireSession();
        return;
      }
      rethrow;
    } on AuthException catch (error) {
      if (!_isActiveProfileCreation(token)) {
        return;
      }
      if (_isInvalidSessionError(error.code)) {
        await expireSession();
        return;
      }
      rethrow;
    } finally {
      _mutationInProgress = previousMutationState;
    }
  }

  /// Signs out from Firebase and clears all in-memory patient session data.
  Future<void> signOut() async {
    _profileLoadToken++;
    final bool previousMutationState = _mutationInProgress;
    _mutationInProgress = true;
    _clearSession();
    _sessionNotice = null;
    _status = AuthStatus.unauthenticated;
    _notify();

    try {
      await _authService.signOut();
    } catch (_) {
      // Local state is cleared regardless, so logged-in screens are no longer
      // accessible after logout.
    } finally {
      _mutationInProgress = previousMutationState;
    }
  }

  /// Clears a session notice once the patient starts a new authentication
  /// attempt from Welcome.
  void clearSessionNotice() {
    if (_sessionNotice == null) {
      return;
    }
    _sessionNotice = null;
    _notify();
  }

  /// Creates a new email account and then loads its patient profile.
  Future<void> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _runAuthenticatedAction(
      () => _authService.registerWithEmail(
        fullName: fullName.trim(),
        email: email.trim(),
        password: password,
      ),
    );
  }

  /// Signs in with email and password and then loads the patient profile.
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _runAuthenticatedAction(
      () =>
          _authService.signInWithEmail(email: email.trim(), password: password),
    );
  }

  Future<void> _runAuthenticatedAction(
    Future<AuthUser> Function() action,
  ) async {
    if (_mutationInProgress) {
      throw const AuthException(AuthErrorCode.operationInProgress);
    }
    _mutationInProgress = true;
    try {
      final AuthUser user = await action();
      await _loadProfile(user);
    } finally {
      _mutationInProgress = false;
    }
  }

  /// Requests a password reset email.
  ///
  /// A missing Firebase user is treated as success so the UI cannot be used to
  /// discover whether an email address has an account.
  Future<void> requestPasswordReset(String email) async {
    try {
      await _authService.sendPasswordResetEmail(email.trim());
    } on AuthException catch (error) {
      if (error.code != AuthErrorCode.userNotFound) {
        rethrow;
      }
    }
  }

  /// Starts (or resends) phone verification.
  ///
  /// Only a valid 10-digit Indian mobile number is sent to Firebase, formatted
  /// as `+91XXXXXXXXXX`. The verification ID stays in memory and is returned to
  /// the OTP screen.
  Future<PhoneVerificationStart> startPhoneVerification({
    required String mobileNumber,
    int? resendToken,
    bool linkToCurrentUser = false,
    String? fullName,
  }) async {
    if (_mutationInProgress) {
      throw const AuthException(AuthErrorCode.operationInProgress);
    }
    final String phoneNumber = _toE164IndianMobile(mobileNumber);
    if (linkToCurrentUser && _status != AuthStatus.authenticated) {
      throw const AuthException(AuthErrorCode.notAuthenticated);
    }

    final bool previousMutationState = _mutationInProgress;
    _mutationInProgress = true;
    try {
      final PhoneVerificationStart result = await _authService
          .startPhoneVerification(
            phoneNumber: phoneNumber,
            forceResendingToken: resendToken,
            linkToCurrentUser: linkToCurrentUser,
            displayName: linkToCurrentUser ? null : fullName?.trim(),
          );

      final AuthUser? completedUser = result.completedUser;
      if (completedUser == null) {
        return result;
      }

      if (linkToCurrentUser) {
        _user = completedUser;
        _notify();
        return result;
      }

      await _loadProfile(completedUser);
      return result;
    } finally {
      _mutationInProgress = previousMutationState;
    }
  }

  /// Verifies the six-digit OTP.
  ///
  /// Login creates/opens the Firebase account for the phone number and loads
  /// its profile. Linking attaches the phone credential to the existing user
  /// without loading a second profile.
  Future<void> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
    bool linkToCurrentUser = false,
    String? fullName,
  }) async {
    if (_mutationInProgress) {
      throw const AuthException(AuthErrorCode.operationInProgress);
    }
    if (linkToCurrentUser && _status != AuthStatus.authenticated) {
      throw const AuthException(AuthErrorCode.notAuthenticated);
    }

    final bool previousMutationState = _mutationInProgress;
    _mutationInProgress = true;
    try {
      final AuthUser user = await _authService.verifyPhoneCode(
        verificationId: verificationId,
        smsCode: smsCode,
        linkToCurrentUser: linkToCurrentUser,
        displayName: linkToCurrentUser ? null : fullName?.trim(),
      );
      if (linkToCurrentUser) {
        _user = user;
        _notify();
        return;
      }
      await _loadProfile(user);
    } finally {
      _mutationInProgress = previousMutationState;
    }
  }

  /// Links an email/password credential to the currently signed-in patient.
  Future<void> linkEmail({
    required String email,
    required String password,
  }) async {
    if (_mutationInProgress) {
      throw const AuthException(AuthErrorCode.operationInProgress);
    }
    if (_status != AuthStatus.authenticated) {
      throw const AuthException(AuthErrorCode.notAuthenticated);
    }

    final bool previousMutationState = _mutationInProgress;
    _mutationInProgress = true;
    try {
      final AuthUser user = await _authService.linkEmail(
        email: email.trim(),
        password: password,
      );
      _user = user;
      _notify();
    } finally {
      _mutationInProgress = previousMutationState;
    }
  }

  String _toE164IndianMobile(String mobileNumber) {
    final String mobile = mobileNumber.trim();
    if (!AuthValidators.isValidIndianMobile(mobile)) {
      throw const AuthException(AuthErrorCode.invalidPhoneNumber);
    }
    return '${AuthValidators.countryCode}$mobile';
  }

  void _clearSession() {
    _user = null;
    _profile = null;
    _profileError = null;
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _profileLoadToken++;
    _authSubscription?.cancel();
    super.dispose();
  }
}

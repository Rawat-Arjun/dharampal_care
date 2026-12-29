import 'dart:async';

import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

const AuthUser _patient = AuthUser(
  uid: 'patient-1',
  email: 'anita@example.com',
  providerIds: <String>{'password'},
);

({
  AuthController controller,
  FakeAuthService auth,
  FakePatientProfileService profiles,
})
_createHarness({AuthUser? currentUser}) {
  final FakeAuthService auth = FakeAuthService(currentUser: currentUser);
  final FakePatientProfileService profiles = FakePatientProfileService();
  final AuthController controller = AuthController(
    authService: auth,
    patientProfileService: profiles,
  );
  addTearDown(() async {
    controller.dispose();
    await auth.dispose();
  });
  return (controller: controller, auth: auth, profiles: profiles);
}

void main() {
  group('AuthController.expireSession', () {
    test(
      'clears an authenticated session and sets the expired notice',
      () async {
        final harness = _createHarness(currentUser: _patient);
        await harness.controller.initialize();
        expect(harness.controller.status, AuthStatus.authenticated);

        await harness.controller.expireSession();

        expect(harness.controller.status, AuthStatus.unauthenticated);
        expect(harness.controller.user, isNull);
        expect(harness.controller.profile, isNull);
        expect(harness.controller.isAuthenticated, isFalse);
        expect(harness.controller.sessionNotice, SessionNotice.sessionExpired);
        expect(harness.auth.currentUser, isNull);
        expect(
          harness.auth.calls.where((String call) => call == 'signOut'),
          hasLength(1),
        );
      },
    );

    test('is a no-op when already signed out or not initialized', () async {
      final harness = _createHarness();

      await harness.controller.expireSession();
      expect(harness.controller.status, AuthStatus.initializing);
      expect(harness.controller.sessionNotice, isNull);
      expect(harness.auth.calls, isNot(contains('signOut')));

      await harness.controller.initialize();
      expect(harness.controller.status, AuthStatus.unauthenticated);

      await harness.controller.expireSession();
      expect(harness.controller.status, AuthStatus.unauthenticated);
      expect(harness.controller.sessionNotice, isNull);
      expect(harness.auth.calls, isNot(contains('signOut')));
    });

    test(
      'is idempotent when concurrent 401s expire the same session',
      () async {
        final harness = _createHarness(currentUser: _patient);
        await harness.controller.initialize();
        final Completer<void> signOutGate = Completer<void>();
        harness.auth.signOutGate = signOutGate;

        final Future<void> first = harness.controller.expireSession();
        final Future<void> second = harness.controller.expireSession();
        expect(harness.controller.status, AuthStatus.unauthenticated);
        expect(harness.controller.sessionNotice, SessionNotice.sessionExpired);
        signOutGate.complete();
        await Future.wait(<Future<void>>[first, second]);

        expect(
          harness.auth.calls.where((String call) => call == 'signOut'),
          hasLength(1),
        );
      },
    );

    test('clears local state even if Firebase sign-out fails', () async {
      final harness = _createHarness(currentUser: _patient);
      await harness.controller.initialize();
      harness.auth.signOutError = const AuthException(AuthErrorCode.network);

      await harness.controller.expireSession();

      expect(harness.controller.status, AuthStatus.unauthenticated);
      expect(harness.controller.user, isNull);
      expect(harness.controller.profile, isNull);
      expect(harness.controller.sessionNotice, SessionNotice.sessionExpired);
      expect(harness.controller.isAuthenticated, isFalse);
    });
  });
}

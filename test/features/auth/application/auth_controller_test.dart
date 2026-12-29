import 'dart:async';

import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/data/unconfigured_patient_profile_service.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

typedef _Harness = ({
  AuthController controller,
  FakeAuthService auth,
  FakePatientProfileService profiles,
});

_Harness _createHarness({AuthUser? currentUser, Duration? cooldown}) {
  final FakeAuthService auth = FakeAuthService(currentUser: currentUser);
  final FakePatientProfileService profiles = FakePatientProfileService();
  final AuthController controller = AuthController(
    authService: auth,
    patientProfileService: profiles,
    phoneResendCooldown: cooldown ?? const Duration(seconds: 30),
  );
  addTearDown(() async {
    controller.dispose();
    await auth.dispose();
  });
  return (controller: controller, auth: auth, profiles: profiles);
}

const AuthUser _emailUser = AuthUser(
  uid: 'email-user-1',
  email: 'anita@example.com',
  displayName: 'Anita Sharma',
  providerIds: <String>{'password'},
);

const AuthUser _phoneUser = AuthUser(
  uid: 'phone-user-1',
  phoneNumber: '+919876543210',
  displayName: 'Anita Sharma',
  providerIds: <String>{'phone'},
);

void main() {
  group('Startup and profile loading', () {
    test(
      'unauthenticated startup clears session and shows onboarding state',
      () async {
        final _Harness harness = _createHarness();

        expect(harness.controller.status, AuthStatus.initializing);
        await harness.controller.initialize();

        expect(harness.controller.status, AuthStatus.unauthenticated);
        expect(harness.controller.user, isNull);
        expect(harness.controller.profile, isNull);
        expect(harness.controller.isAuthenticated, isFalse);
        expect(harness.controller.sessionNotice, isNull);
        expect(harness.profiles.callCount, 0);

        // Calling initialize again reuses the same future.
        await harness.controller.initialize();
        expect(harness.profiles.callCount, 0);
      },
    );

    test('existing Firebase session loads backend profile', () async {
      final _Harness harness = _createHarness(currentUser: _emailUser);

      await harness.controller.initialize();

      expect(harness.controller.status, AuthStatus.authenticated);
      expect(harness.controller.isAuthenticated, isTrue);
      expect(harness.controller.user?.uid, _emailUser.uid);
      expect(harness.controller.profile, isNotNull);
      expect(harness.controller.profile?.fullName, 'Anita Sharma');
      expect(harness.profiles.callCount, 1);
    });

    test('profile failure keeps patient out of authenticated state', () async {
      final _Harness harness = _createHarness(currentUser: _emailUser);
      harness.profiles.error = const PatientProfileException(
        PatientProfileErrorCode.validation,
      );

      await harness.controller.initialize();

      expect(harness.controller.status, AuthStatus.profileError);
      expect(
        harness.controller.profileError,
        PatientProfileErrorCode.validation,
      );
      expect(harness.controller.user?.uid, _emailUser.uid);
      expect(harness.controller.profile, isNull);
      expect(harness.controller.isAuthenticated, isFalse);
    });

    test(
      'unconfigured backend fails closed with backendNotConfigured',
      () async {
        final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
        final AuthController controller = AuthController(
          authService: auth,
          patientProfileService: const UnconfiguredPatientProfileService(),
        );
        addTearDown(() async {
          controller.dispose();
          await auth.dispose();
        });

        await controller.initialize();

        expect(controller.status, AuthStatus.profileError);
        expect(
          controller.profileError,
          PatientProfileErrorCode.backendNotConfigured,
        );
        expect(controller.isAuthenticated, isFalse);
        expect(controller.profile, isNull);
      },
    );

    test('network profile failure can be retried', () async {
      final _Harness harness = _createHarness(currentUser: _emailUser);
      harness.profiles.error = const PatientProfileException(
        PatientProfileErrorCode.network,
      );
      await harness.controller.initialize();
      expect(harness.controller.status, AuthStatus.profileError);
      expect(harness.controller.profileError, PatientProfileErrorCode.network);
      expect(harness.profiles.callCount, 1);

      harness.profiles.error = null;
      await harness.controller.retryProfile();

      expect(harness.controller.status, AuthStatus.authenticated);
      expect(harness.controller.isAuthenticated, isTrue);
      expect(harness.controller.profileError, isNull);
      expect(harness.profiles.callCount, 2);
    });

    test('unauthorized backend response expires the session', () async {
      final _Harness harness = _createHarness(currentUser: _emailUser);
      harness.profiles.error = const PatientProfileException(
        PatientProfileErrorCode.unauthorized,
      );

      await harness.controller.initialize();

      expect(harness.controller.status, AuthStatus.unauthenticated);
      expect(harness.controller.user, isNull);
      expect(harness.controller.profile, isNull);
      expect(harness.controller.isAuthenticated, isFalse);
      expect(harness.controller.sessionNotice, SessionNotice.sessionExpired);
      expect(harness.auth.currentUser, isNull);
      expect(harness.auth.calls, contains('signOut'));

      harness.controller.clearSessionNotice();
      expect(harness.controller.sessionNotice, isNull);
    });

    test('missing backend profile requires profile creation', () async {
      final _Harness harness = _createHarness(currentUser: _emailUser);
      harness.profiles.error = const PatientProfileException(
        PatientProfileErrorCode.notFound,
      );

      await harness.controller.initialize();

      expect(harness.controller.status, AuthStatus.profileCreationRequired);
      expect(harness.controller.profileError, isNull);
      expect(harness.controller.profile, isNull);
      expect(harness.controller.user?.uid, _emailUser.uid);
      expect(harness.controller.isAuthenticated, isFalse);
    });
  });

  group('Profile creation', () {
    test(
      'missing profile moves to creation and successful create authenticates',
      () async {
        final _Harness harness = _createHarness(currentUser: _emailUser);
        harness.profiles.error = const PatientProfileException(
          PatientProfileErrorCode.notFound,
        );
        await harness.controller.initialize();
        expect(harness.controller.status, AuthStatus.profileCreationRequired);

        await harness.controller.createProfile(
          fullName: '  Anita   Sharma ',
          dateOfBirth: DateTime.utc(1990, 1, 15),
          gender: PatientGender.female,
        );

        expect(harness.profiles.createCallCount, 1);
        expect(
          harness.profiles.createCalls.single.fullName,
          '  Anita   Sharma ',
        );
        expect(
          harness.profiles.createCalls.single.dateOfBirth,
          DateTime.utc(1990, 1, 15),
        );
        expect(
          harness.profiles.createCalls.single.gender,
          PatientGender.female,
        );
        expect(harness.controller.status, AuthStatus.authenticated);
        expect(harness.controller.isAuthenticated, isTrue);
        expect(harness.controller.profile?.fullName, 'Anita Sharma');
        expect(harness.controller.profileError, isNull);
      },
    );

    test(
      'recoverable create failure keeps creation state and rethrows',
      () async {
        final _Harness harness = _createHarness(currentUser: _emailUser);
        harness.profiles.error = const PatientProfileException(
          PatientProfileErrorCode.notFound,
        );
        await harness.controller.initialize();
        harness.profiles.createError = const PatientProfileException(
          PatientProfileErrorCode.network,
        );

        await expectLater(
          harness.controller.createProfile(
            fullName: 'Anita Sharma',
            dateOfBirth: DateTime.utc(1990, 1, 15),
            gender: PatientGender.female,
          ),
          throwsA(
            isA<PatientProfileException>().having(
              (PatientProfileException error) => error.code,
              'code',
              PatientProfileErrorCode.network,
            ),
          ),
        );

        expect(harness.controller.status, AuthStatus.profileCreationRequired);
        expect(harness.controller.profile, isNull);
        expect(harness.controller.profileError, isNull);
        expect(harness.controller.user?.uid, _emailUser.uid);
        expect(harness.controller.isAuthenticated, isFalse);
      },
    );

    test('unauthorized create failure expires the session', () async {
      final _Harness harness = _createHarness(currentUser: _emailUser);
      harness.profiles.error = const PatientProfileException(
        PatientProfileErrorCode.notFound,
      );
      await harness.controller.initialize();
      harness.profiles.createError = const PatientProfileException(
        PatientProfileErrorCode.unauthorized,
      );

      await harness.controller.createProfile(
        fullName: 'Anita Sharma',
        dateOfBirth: DateTime.utc(1990, 1, 15),
        gender: PatientGender.female,
      );

      expect(harness.controller.status, AuthStatus.unauthenticated);
      expect(harness.controller.user, isNull);
      expect(harness.controller.profile, isNull);
      expect(harness.controller.sessionNotice, SessionNotice.sessionExpired);
      expect(harness.auth.currentUser, isNull);
      expect(harness.auth.calls, contains('signOut'));
    });

    test('duplicate create submission is rejected while in progress', () async {
      final _Harness harness = _createHarness(currentUser: _emailUser);
      harness.profiles.error = const PatientProfileException(
        PatientProfileErrorCode.notFound,
      );
      await harness.controller.initialize();
      final Completer<void> gate = Completer<void>();
      harness.profiles.createGate = gate;

      final Future<void> first = harness.controller.createProfile(
        fullName: 'Anita Sharma',
        dateOfBirth: DateTime.utc(1990, 1, 15),
        gender: PatientGender.female,
      );
      await pumpEventQueue();

      await expectLater(
        harness.controller.createProfile(
          fullName: 'Anita Sharma',
          dateOfBirth: DateTime.utc(1990, 1, 15),
          gender: PatientGender.female,
        ),
        throwsA(
          isA<AuthException>().having(
            (AuthException error) => error.code,
            'code',
            AuthErrorCode.operationInProgress,
          ),
        ),
      );

      gate.complete();
      await first;
      expect(harness.controller.status, AuthStatus.authenticated);
      expect(harness.profiles.createCallCount, 1);
    });

    test('createProfile requires profile creation state', () async {
      final _Harness harness = _createHarness();
      await harness.controller.initialize();

      await expectLater(
        harness.controller.createProfile(
          fullName: 'Anita Sharma',
          dateOfBirth: DateTime.utc(1990, 1, 15),
          gender: PatientGender.female,
        ),
        throwsA(
          isA<AuthException>().having(
            (AuthException error) => error.code,
            'code',
            AuthErrorCode.notAuthenticated,
          ),
        ),
      );
      expect(harness.profiles.createCallCount, 0);
    });
  });

  group('Email and password authentication', () {
    test('registration passes details, signs in and loads profile', () async {
      final _Harness harness = _createHarness();

      await harness.controller.registerWithEmail(
        fullName: '  Anita Sharma ',
        email: ' anita@example.com ',
        password: 'secret123',
      );

      expect(harness.auth.registeredEmails, <String>['anita@example.com']);
      expect(harness.controller.status, AuthStatus.authenticated);
      expect(harness.controller.user?.displayName, 'Anita Sharma');
      expect(harness.controller.user?.hasEmailProvider, isTrue);
      expect(harness.profiles.callCount, 1);
    });

    test('login passes trimmed email and loads profile', () async {
      final _Harness harness = _createHarness();

      await harness.controller.signInWithEmail(
        email: ' anita@example.com ',
        password: 'secret123',
      );

      expect(harness.auth.signedInEmails, <String>['anita@example.com']);
      expect(harness.controller.status, AuthStatus.authenticated);
      expect(harness.controller.isAuthenticated, isTrue);
      expect(harness.controller.profile, isNotNull);
    });

    test('login failure propagates and never loads a profile', () async {
      final _Harness harness = _createHarness();
      await harness.controller.initialize();
      harness.auth.signInError = const AuthException(
        AuthErrorCode.invalidCredentials,
      );

      await expectLater(
        harness.controller.signInWithEmail(
          email: 'anita@example.com',
          password: 'wrong-password',
        ),
        throwsA(
          isA<AuthException>().having(
            (AuthException error) => error.code,
            'code',
            AuthErrorCode.invalidCredentials,
          ),
        ),
      );

      expect(harness.controller.status, AuthStatus.unauthenticated);
      expect(harness.controller.isAuthenticated, isFalse);
      expect(harness.profiles.callCount, 0);
    });

    test(
      'duplicate submission is rejected while a login is in progress',
      () async {
        final _Harness harness = _createHarness();
        await harness.controller.initialize();
        final Completer<void> gate = Completer<void>();
        harness.auth.signInGate = gate;

        final Future<void> first = harness.controller.signInWithEmail(
          email: 'anita@example.com',
          password: 'secret123',
        );
        await pumpEventQueue();
        expect(harness.controller.status, AuthStatus.unauthenticated);
        expect(harness.controller.isAuthenticated, isFalse);

        await expectLater(
          harness.controller.signInWithEmail(
            email: 'anita@example.com',
            password: 'secret123',
          ),
          throwsA(
            isA<AuthException>().having(
              (AuthException error) => error.code,
              'code',
              AuthErrorCode.operationInProgress,
            ),
          ),
        );

        gate.complete();
        await first;
        expect(harness.controller.status, AuthStatus.authenticated);
        expect(harness.auth.signedInEmails, hasLength(1));
      },
    );

    test('password reset hides whether an email account exists', () async {
      final _Harness harness = _createHarness();
      harness.auth.resetError = const AuthException(AuthErrorCode.userNotFound);

      await harness.controller.requestPasswordReset('unknown@example.com');

      expect(harness.auth.resetEmails, <String>['unknown@example.com']);

      harness.auth.resetError = const AuthException(AuthErrorCode.network);
      await expectLater(
        harness.controller.requestPasswordReset('unknown@example.com'),
        throwsA(
          isA<AuthException>().having(
            (AuthException error) => error.code,
            'code',
            AuthErrorCode.network,
          ),
        ),
      );
    });
  });

  group('Phone verification', () {
    test('validates Indian mobile and sends +91 E.164 number', () async {
      final _Harness harness = _createHarness();
      await harness.controller.initialize();

      await expectLater(
        harness.controller.startPhoneVerification(mobileNumber: '12345'),
        throwsA(
          isA<AuthException>().having(
            (AuthException error) => error.code,
            'code',
            AuthErrorCode.invalidPhoneNumber,
          ),
        ),
      );
      expect(harness.auth.phoneStartCalls, isEmpty);

      await harness.controller.startPhoneVerification(
        mobileNumber: '9876543210',
        fullName: ' Anita Sharma ',
      );

      expect(harness.auth.phoneStartCalls.single.phoneNumber, '+919876543210');
      expect(harness.auth.phoneStartCalls.single.displayName, 'Anita Sharma');
      expect(harness.auth.phoneStartCalls.single.link, isFalse);
      expect(harness.controller.status, AuthStatus.unauthenticated);
    });

    test('OTP verification signs in and loads profile', () async {
      final _Harness harness = _createHarness();
      final start = await harness.controller.startPhoneVerification(
        mobileNumber: '9876543210',
      );
      expect(start.verificationId, 'fake-verification-id');
      expect(start.resendToken, 501);

      await harness.controller.verifyPhoneCode(
        verificationId: start.verificationId!,
        smsCode: '123456',
      );

      expect(harness.controller.status, AuthStatus.authenticated);
      expect(harness.controller.user?.hasPhoneProvider, isTrue);
      expect(harness.controller.user?.phoneNumber, '+919876543210');
      expect(harness.profiles.callCount, 1);
    });

    test('wrong OTP propagates safely and allows a later attempt', () async {
      final _Harness harness = _createHarness();
      await harness.controller.initialize();
      final start = await harness.controller.startPhoneVerification(
        mobileNumber: '9876543210',
      );

      await expectLater(
        harness.controller.verifyPhoneCode(
          verificationId: start.verificationId!,
          smsCode: '000000',
        ),
        throwsA(
          isA<AuthException>().having(
            (AuthException error) => error.code,
            'code',
            AuthErrorCode.invalidVerificationCode,
          ),
        ),
      );
      expect(harness.controller.status, AuthStatus.unauthenticated);
      expect(harness.profiles.callCount, 0);

      await harness.controller.verifyPhoneCode(
        verificationId: start.verificationId!,
        smsCode: '123456',
      );
      expect(harness.controller.status, AuthStatus.authenticated);
    });

    test('resend forwards the Firebase resend token', () async {
      final _Harness harness = _createHarness();
      final start = await harness.controller.startPhoneVerification(
        mobileNumber: '9876543210',
      );

      final resent = await harness.controller.startPhoneVerification(
        mobileNumber: '9876543210',
        resendToken: start.resendToken,
      );

      expect(harness.auth.phoneStartCalls, hasLength(2));
      expect(harness.auth.phoneStartCalls.last.resendToken, 501);
      expect(resent.verificationId, 'fake-verification-id-2');
    });

    test('automatic phone verification completes profile loading', () async {
      final _Harness harness = _createHarness();
      harness.auth.phoneAutoVerifyUser = _phoneUser;

      final start = await harness.controller.startPhoneVerification(
        mobileNumber: '9876543210',
        fullName: 'Anita Sharma',
      );

      expect(start.isCompleted, isTrue);
      expect(harness.controller.status, AuthStatus.authenticated);
      expect(harness.controller.user?.uid, _phoneUser.uid);
      expect(harness.profiles.callCount, 1);
    });
  });

  group('Account linking', () {
    test(
      'linking email updates the same account without a second profile',
      () async {
        final _Harness harness = _createHarness(currentUser: _phoneUser);
        await harness.controller.initialize();
        expect(harness.profiles.callCount, 1);

        await harness.controller.linkEmail(
          email: 'anita@example.com',
          password: 'secret123',
        );

        expect(harness.controller.status, AuthStatus.authenticated);
        expect(harness.controller.user?.uid, _phoneUser.uid);
        expect(harness.controller.user?.hasEmailProvider, isTrue);
        expect(harness.controller.user?.hasPhoneProvider, isTrue);
        expect(harness.controller.user?.email, 'anita@example.com');
        expect(harness.profiles.callCount, 1);
        expect(harness.auth.linkedEmails, <String>['anita@example.com']);
      },
    );

    test('linking email requires an authenticated patient', () async {
      final _Harness harness = _createHarness();
      await harness.controller.initialize();

      await expectLater(
        harness.controller.linkEmail(
          email: 'anita@example.com',
          password: 'secret123',
        ),
        throwsA(
          isA<AuthException>().having(
            (AuthException error) => error.code,
            'code',
            AuthErrorCode.notAuthenticated,
          ),
        ),
      );
      expect(harness.auth.linkedEmails, isEmpty);
    });

    test(
      'credential-already-in-use is not merged and keeps the account unchanged',
      () async {
        final _Harness harness = _createHarness(currentUser: _phoneUser);
        await harness.controller.initialize();
        harness.auth.linkEmailError = const AuthException(
          AuthErrorCode.credentialAlreadyInUse,
        );

        await expectLater(
          harness.controller.linkEmail(
            email: 'taken@example.com',
            password: 'secret123',
          ),
          throwsA(
            isA<AuthException>().having(
              (AuthException error) => error.code,
              'code',
              AuthErrorCode.credentialAlreadyInUse,
            ),
          ),
        );

        expect(harness.controller.user?.uid, _phoneUser.uid);
        expect(harness.controller.user?.hasEmailProvider, isFalse);
        expect(harness.controller.status, AuthStatus.authenticated);
        expect(harness.profiles.callCount, 1);
      },
    );

    test(
      'linking phone verifies against the current user and skips profile reload',
      () async {
        final _Harness harness = _createHarness(currentUser: _emailUser);
        await harness.controller.initialize();
        expect(harness.profiles.callCount, 1);

        final start = await harness.controller.startPhoneVerification(
          mobileNumber: '9876543210',
          linkToCurrentUser: true,
        );
        expect(harness.auth.phoneStartCalls.single.link, isTrue);
        expect(harness.auth.phoneStartCalls.single.displayName, isNull);

        await harness.controller.verifyPhoneCode(
          verificationId: start.verificationId!,
          smsCode: '123456',
          linkToCurrentUser: true,
        );

        expect(harness.auth.phoneVerifyCalls.single.link, isTrue);
        expect(harness.controller.status, AuthStatus.authenticated);
        expect(harness.controller.user?.uid, _emailUser.uid);
        expect(harness.controller.user?.hasPhoneProvider, isTrue);
        expect(harness.controller.user?.phoneNumber, '+919876543210');
        expect(harness.profiles.callCount, 1);
      },
    );

    test('linking phone requires an authenticated patient', () async {
      final _Harness harness = _createHarness();
      await harness.controller.initialize();

      await expectLater(
        harness.controller.startPhoneVerification(
          mobileNumber: '9876543210',
          linkToCurrentUser: true,
        ),
        throwsA(
          isA<AuthException>().having(
            (AuthException error) => error.code,
            'code',
            AuthErrorCode.notAuthenticated,
          ),
        ),
      );
      expect(harness.auth.phoneStartCalls, isEmpty);

      await expectLater(
        harness.controller.verifyPhoneCode(
          verificationId: 'id',
          smsCode: '123456',
          linkToCurrentUser: true,
        ),
        throwsA(
          isA<AuthException>().having(
            (AuthException error) => error.code,
            'code',
            AuthErrorCode.notAuthenticated,
          ),
        ),
      );
      expect(harness.auth.phoneVerifyCalls, isEmpty);
    });
  });

  group('Session changes and sign out', () {
    test('external sign out clears in-memory session and profile', () async {
      final _Harness harness = _createHarness(currentUser: _emailUser);
      await harness.controller.initialize();
      expect(harness.controller.isAuthenticated, isTrue);

      harness.auth.emitAuthState(null);
      await pumpEventQueue();

      expect(harness.controller.status, AuthStatus.unauthenticated);
      expect(harness.controller.user, isNull);
      expect(harness.controller.profile, isNull);
      expect(harness.controller.isAuthenticated, isFalse);
      expect(harness.controller.sessionNotice, isNull);
    });

    test(
      'duplicate auth events for the same account do not reload the profile',
      () async {
        final _Harness harness = _createHarness(currentUser: _emailUser);
        await harness.controller.initialize();
        expect(harness.profiles.callCount, 1);

        harness.auth.emitAuthState(_emailUser);
        harness.auth.emitAuthState(_emailUser);
        await pumpEventQueue();
        expect(harness.profiles.callCount, 1);

        const AuthUser otherUser = AuthUser(
          uid: 'email-user-2',
          email: 'other@example.com',
          providerIds: <String>{'password'},
        );
        harness.auth.emitAuthState(otherUser);
        await pumpEventQueue();

        expect(harness.controller.user?.uid, otherUser.uid);
        expect(harness.profiles.callCount, 2);
        expect(harness.controller.status, AuthStatus.authenticated);
      },
    );

    test(
      'sign out clears local state even if Firebase sign out fails',
      () async {
        final _Harness harness = _createHarness(currentUser: _emailUser);
        await harness.controller.initialize();
        harness.auth.signOutError = StateError('offline');

        await harness.controller.signOut();

        expect(harness.controller.status, AuthStatus.unauthenticated);
        expect(harness.controller.user, isNull);
        expect(harness.controller.profile, isNull);
        expect(harness.controller.sessionNotice, isNull);
        expect(harness.controller.isAuthenticated, isFalse);
        expect(harness.auth.calls, contains('signOut'));
      },
    );
  });
}

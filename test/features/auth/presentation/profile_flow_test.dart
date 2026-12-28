import 'dart:async';

import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile_service.dart';
import 'package:dharampal_care/features/auth/presentation/screens/profile_creation_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/profile_error_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes.dart';
import 'auth_test_helpers.dart';

const AuthUser _emailUser = AuthUser(
  uid: 'firebase-user-1',
  email: 'anita@example.com',
  displayName: 'Anita Sharma',
  providerIds: <String>{'password'},
);

Future<void> _openProfileTab(WidgetTester tester) async {
  await tapFinder(
    tester,
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Profile'),
    ),
  );
}

String _expectedDateFieldText(DateTime date) {
  final String day = date.day.toString().padLeft(2, '0');
  final String month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

/// Fills the profile creation form using the date picker's default initial
/// date, then returns that date as a UTC date-only value.
Future<DateTime> _fillValidCreationForm(
  WidgetTester tester, {
  String fullName = '  Ravi   Kumar ',
  String genderLabel = 'Male',
}) async {
  await enterField(
    tester,
    const Key('profileFullNameField'),
    fullName,
  );
  await tapFinder(tester, find.byKey(const Key('profileDateOfBirthField')));
  expect(find.byType(DatePickerDialog), findsOneWidget);
  await tapFinder(tester, find.text('OK'));

  final DateTime now = DateTime.now();
  final DateTime expectedDate = DateTime.utc(
    now.year - 30,
    now.month,
    now.day,
  );
  expect(
    fieldText(tester, const Key('profileDateOfBirthField')),
    _expectedDateFieldText(expectedDate),
  );

  await tapFinder(tester, find.text(genderLabel));
  return expectedDate;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Profile display', () {
    testWidgets('profile tab shows real backend profile details', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
      final FakePatientProfileService profiles = FakePatientProfileService(
        profile: samplePatientProfile(
          fullName: 'Anita Sharma',
          dateOfBirth: DateTime.utc(1990, 1, 15),
          gender: PatientGender.female,
          email: 'anita@example.com',
          phoneNumber: '+919876543210',
        ),
      );
      await pumpTestApp(tester, authService: auth, profileService: profiles);

      await _openProfileTab(tester);

      expect(find.byKey(const Key('profileDetailsCard')), findsOneWidget);
      expect(find.text('Patient details'), findsOneWidget);
      expect(find.text('Anita Sharma'), findsOneWidget);
      expect(find.text('15/01/1990'), findsOneWidget);
      expect(find.text('Female'), findsOneWidget);
      expect(find.text('anita@example.com'), findsOneWidget);
      expect(find.text('98765 43210'), findsOneWidget);
      expect(
        find.text('Your profile details will appear here.'),
        findsNothing,
      );

      // Existing account linking and sign-out actions remain available.
      expect(find.byKey(const Key('linkedEmailMethod')), findsOneWidget);
      expect(find.byKey(const Key('signOutButton')), findsOneWidget);
    });

    testWidgets('profile tab hides optional contact rows when absent', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
      final FakePatientProfileService profiles = FakePatientProfileService(
        profile: samplePatientProfile(
          fullName: 'Ravi Kumar',
          gender: PatientGender.male,
          email: null,
          phoneNumber: null,
        ),
      );
      await pumpTestApp(tester, authService: auth, profileService: profiles);

      await _openProfileTab(tester);

      expect(find.text('Ravi Kumar'), findsOneWidget);
      expect(find.text('Male'), findsOneWidget);
      expect(find.text('Email address'), findsNothing);
      expect(find.text('Mobile number'), findsNothing);
    });
  });

  group('Profile creation', () {
    testWidgets(
      'missing profile shows creation form and successful submit opens shell',
      (WidgetTester tester) async {
        final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
        final FakePatientProfileService profiles = FakePatientProfileService()
          ..error = const PatientProfileException(
            PatientProfileErrorCode.notFound,
          );
        final TestAppHarness harness = await pumpTestApp(
          tester,
          authService: auth,
          profileService: profiles,
        );

        expect(find.byType(ProfileCreationScreen), findsOneWidget);
        expect(find.byType(MainShell), findsNothing);
        expect(find.byType(WelcomeScreen), findsNothing);
        expect(find.text('Create your profile'), findsOneWidget);
        expect(
          harness.authController.status,
          AuthStatus.profileCreationRequired,
        );

        // Empty submit reports all required field errors and sends no request.
        await tapFinder(tester, find.byKey(const Key('profileCreateButton')));
        expect(
          find.text('Enter your full name (2–100 characters).'),
          findsOneWidget,
        );
        expect(find.text('Please select your date of birth.'), findsOneWidget);
        expect(find.text('Please select your gender.'), findsOneWidget);
        expect(profiles.createCallCount, 0);

        final DateTime expectedDate = await _fillValidCreationForm(tester);
        await tapFinder(tester, find.byKey(const Key('profileCreateButton')));

        expect(profiles.createCallCount, 1);
        final createCall = profiles.createCalls.single;
        expect(createCall.fullName, 'Ravi   Kumar');
        expect(createCall.dateOfBirth, expectedDate);
        expect(createCall.gender, PatientGender.male);
        expect(find.byType(MainShell), findsOneWidget);
        expect(find.byType(ProfileCreationScreen), findsNothing);
        expect(harness.authController.status, AuthStatus.authenticated);
        expect(harness.authController.profile?.fullName, 'Ravi Kumar');

        await _openProfileTab(tester);
        expect(find.text('Ravi Kumar'), findsOneWidget);
        expect(find.text('Male'), findsOneWidget);
        expect(find.text(_expectedDateFieldText(expectedDate)), findsOneWidget);
      },
    );

    testWidgets('creation validates full name length before submitting', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
      final FakePatientProfileService profiles = FakePatientProfileService()
        ..error = const PatientProfileException(
          PatientProfileErrorCode.notFound,
        );
      await pumpTestApp(tester, authService: auth, profileService: profiles);

      await enterField(
        tester,
        const Key('profileFullNameField'),
        'A',
      );
      await tapFinder(tester, find.byKey(const Key('profileCreateButton')));

      expect(
        find.text('Enter your full name (2–100 characters).'),
        findsOneWidget,
      );
      expect(profiles.createCallCount, 0);
    });

    testWidgets('creation shows loading state while request is pending', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
      final FakePatientProfileService profiles = FakePatientProfileService()
        ..error = const PatientProfileException(
          PatientProfileErrorCode.notFound,
        );
      final TestAppHarness harness = await pumpTestApp(
        tester,
        authService: auth,
        profileService: profiles,
      );
      await _fillValidCreationForm(tester);

      final Completer<void> gate = Completer<void>();
      profiles.createGate = gate;
      final Finder submit = find.byKey(const Key('profileCreateButton'));
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pump();

      expect(profiles.createCallCount, 1);
      expect(
        harness.authController.status,
        AuthStatus.profileCreationRequired,
      );
      expect(find.byType(ProfileCreationScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(MainShell), findsOneWidget);
      expect(harness.authController.status, AuthStatus.authenticated);
    });

    testWidgets('creation error keeps form values and can be retried', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
      final FakePatientProfileService profiles = FakePatientProfileService()
        ..error = const PatientProfileException(
          PatientProfileErrorCode.notFound,
        )
        ..createError = const PatientProfileException(
          PatientProfileErrorCode.network,
        );
      final TestAppHarness harness = await pumpTestApp(
        tester,
        authService: auth,
        profileService: profiles,
      );
      final DateTime expectedDate = await _fillValidCreationForm(tester);

      await tapFinder(tester, find.byKey(const Key('profileCreateButton')));

      expect(profiles.createCallCount, 1);
      expect(find.byKey(const Key('profileCreationError')), findsOneWidget);
      expect(
        find.text(
          "We couldn't reach the hospital service. Check your internet "
          'connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.byType(ProfileCreationScreen), findsOneWidget);
      expect(
        harness.authController.status,
        AuthStatus.profileCreationRequired,
      );
      expect(fieldText(tester, const Key('profileFullNameField')), '  Ravi   Kumar ');
      expect(
        fieldText(tester, const Key('profileDateOfBirthField')),
        _expectedDateFieldText(expectedDate),
      );

      profiles.createError = null;
      await tapFinder(tester, find.byKey(const Key('profileCreateButton')));

      expect(profiles.createCallCount, 2);
      expect(find.byType(MainShell), findsOneWidget);
      expect(harness.authController.status, AuthStatus.authenticated);
    });

    testWidgets('unauthorized create expires session and returns to Welcome', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
      final FakePatientProfileService profiles = FakePatientProfileService()
        ..error = const PatientProfileException(
          PatientProfileErrorCode.notFound,
        )
        ..createError = const PatientProfileException(
          PatientProfileErrorCode.unauthorized,
        );
      final TestAppHarness harness = await pumpTestApp(
        tester,
        authService: auth,
        profileService: profiles,
      );
      await _fillValidCreationForm(tester);

      await tapFinder(tester, find.byKey(const Key('profileCreateButton')));

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byKey(const Key('sessionExpiredNotice')), findsOneWidget);
      expect(find.byType(ProfileCreationScreen), findsNothing);
      expect(harness.authController.status, AuthStatus.unauthenticated);
      expect(
        harness.authController.sessionNotice,
        SessionNotice.sessionExpired,
      );
      expect(harness.authController.user, isNull);
      expect(harness.authController.profile, isNull);
      expect(harness.authService.currentUser, isNull);
      expect(harness.authService.calls, contains('signOut'));
    });

    testWidgets('sign out from creation screen returns to Welcome', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
      final FakePatientProfileService profiles = FakePatientProfileService()
        ..error = const PatientProfileException(
          PatientProfileErrorCode.notFound,
        );
      final TestAppHarness harness = await pumpTestApp(
        tester,
        authService: auth,
        profileService: profiles,
      );

      await tapFinder(
        tester,
        find.byKey(const Key('profileCreationSignOutButton')),
      );

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(ProfileCreationScreen), findsNothing);
      expect(harness.authController.status, AuthStatus.unauthenticated);
      expect(harness.authController.user, isNull);
      expect(harness.authController.profile, isNull);
      expect(harness.authController.sessionNotice, isNull);
      expect(harness.authService.currentUser, isNull);
      expect(harness.authService.calls, contains('signOut'));
    });

    testWidgets('profile error retry can transition to profile creation', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
      final FakePatientProfileService profiles = FakePatientProfileService()
        ..error = const PatientProfileException(
          PatientProfileErrorCode.network,
        );
      final TestAppHarness harness = await pumpTestApp(
        tester,
        authService: auth,
        profileService: profiles,
      );

      expect(find.byType(ProfileErrorScreen), findsOneWidget);

      profiles.error = const PatientProfileException(
        PatientProfileErrorCode.notFound,
      );
      await tapFinder(tester, find.byKey(const Key('retryProfileButton')));

      expect(find.byType(ProfileCreationScreen), findsOneWidget);
      expect(find.byType(ProfileErrorScreen), findsNothing);
      expect(
        harness.authController.status,
        AuthStatus.profileCreationRequired,
      );
      expect(profiles.callCount, 2);
    });
  });
}

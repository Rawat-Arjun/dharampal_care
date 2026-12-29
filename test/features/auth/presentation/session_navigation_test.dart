import 'dart:async';

import 'package:dharampal_care/app/auth/auth_gate.dart';
import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/core/config/app_config.dart';
import 'package:dharampal_care/core/network/api_client.dart';
import 'package:dharampal_care/core/network/auth_token_provider.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/data/api_patient_profile_service.dart';
import 'package:dharampal_care/features/auth/data/unconfigured_patient_profile_service.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile_service.dart';
import 'package:dharampal_care/features/auth/presentation/screens/auth_method_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_login_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/link_mobile_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/profile_error_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes.dart';
import 'auth_test_helpers.dart';

const AuthUser _emailUser = AuthUser(
  uid: 'email-user-1',
  email: 'anita@example.com',
  displayName: 'Anita Sharma',
  providerIds: <String>{'password'},
);

Future<void> _openEmailLogin(WidgetTester tester) async {
  await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
  await tapFinder(tester, find.text('Continue with Email'));
}

Future<void> _openProfileTab(WidgetTester tester) async {
  await tapFinder(
    tester,
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Profile'),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Session startup and routing', () {
    testWidgets('unauthenticated startup shows Welcome and no patient shell', (
      WidgetTester tester,
    ) async {
      final TestAppHarness harness = await pumpTestApp(tester);

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      expect(harness.authController.status, AuthStatus.unauthenticated);
      expect(harness.authController.isAuthenticated, isFalse);
      expect(harness.profileService.callCount, 0);
    });

    testWidgets('existing Firebase session loads profile and opens MainShell', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
      final TestAppHarness harness = await pumpTestApp(
        tester,
        authService: auth,
      );

      expect(harness.profileService.callCount, 1);
      expect(harness.authController.status, AuthStatus.authenticated);
      expect(find.byType(MainShell), findsOneWidget);
      expect(find.byType(WelcomeScreen), findsNothing);
      expect(find.byType(ProfileErrorScreen), findsNothing);
    });

    testWidgets('initializing auth state shows the session loading screen', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService();
      final AuthController controller = AuthController(
        authService: auth,
        patientProfileService: FakePatientProfileService(),
      );
      addTearDown(() async {
        controller.dispose();
        await auth.dispose();
      });
      useViewport(tester, const Size(390, 844));
      final locale = await loadController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AuthGate(localeController: locale, authController: controller),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('sessionLoadingView')), findsOneWidget);
      expect(find.text('Checking your session...'), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      expect(find.byType(WelcomeScreen), findsNothing);
    });

    testWidgets('login shows profile loading before opening MainShell', (
      WidgetTester tester,
    ) async {
      final TestAppHarness harness = await pumpTestApp(tester);
      final Completer<void> gate = Completer<void>();
      harness.profileService.gate = gate;

      await _openEmailLogin(tester);
      await enterField(tester, const Key('emailField'), 'anita@example.com');
      await enterField(tester, const Key('passwordField'), 'secret123');
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Login'));
      await tester.tap(find.widgetWithText(FilledButton, 'Login'));
      await tester.pump();
      await tester.pump();

      expect(find.byKey(const Key('profileLoadingView')), findsOneWidget);
      expect(find.text('Loading your patient profile...'), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      expect(harness.authController.status, AuthStatus.loadingProfile);
      expect(harness.authController.isAuthenticated, isFalse);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(MainShell), findsOneWidget);
      expect(find.byKey(const Key('profileLoadingView')), findsNothing);
      expect(harness.authController.status, AuthStatus.authenticated);
    });

    testWidgets(
      'failed profile retrieval blocks MainShell and can be retried',
      (WidgetTester tester) async {
        final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
        final FakePatientProfileService profiles = FakePatientProfileService();
        profiles.error = const PatientProfileException(
          PatientProfileErrorCode.network,
        );

        final TestAppHarness harness = await pumpTestApp(
          tester,
          authService: auth,
          profileService: profiles,
        );

        expect(find.byType(ProfileErrorScreen), findsOneWidget);
        expect(find.byType(MainShell), findsNothing);
        expect(find.byType(WelcomeScreen), findsNothing);
        expect(
          find.text(
            "We couldn't reach the hospital service. Check your internet "
            'connection and try again.',
          ),
          findsOneWidget,
        );
        expect(harness.authController.status, AuthStatus.profileError);
        expect(harness.authController.isAuthenticated, isFalse);
        expect(harness.authController.profile, isNull);

        profiles.error = null;
        await tapFinder(tester, find.byKey(const Key('retryProfileButton')));

        expect(find.byType(MainShell), findsOneWidget);
        expect(find.byType(ProfileErrorScreen), findsNothing);
        expect(harness.authController.status, AuthStatus.authenticated);
        expect(profiles.callCount, 2);
      },
    );

    testWidgets(
      'unconfigured backend fails closed and sign out returns to Welcome',
      (WidgetTester tester) async {
        final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
        final AuthController controller = AuthController(
          authService: auth,
          patientProfileService: const UnconfiguredPatientProfileService(),
        );

        final TestAppHarness harness = await pumpTestApp(
          tester,
          authService: auth,
          authController: controller,
        );

        expect(find.byType(ProfileErrorScreen), findsOneWidget);
        expect(find.byType(MainShell), findsNothing);
        expect(
          find.text(
            'The hospital patient profile service is not connected yet. Login '
            'cannot be completed until the hospital backend is configured.',
          ),
          findsOneWidget,
        );
        expect(
          harness.authController.profileError,
          PatientProfileErrorCode.backendNotConfigured,
        );

        await tapFinder(
          tester,
          find.byKey(const Key('profileErrorSignOutButton')),
        );

        expect(find.byType(WelcomeScreen), findsOneWidget);
        expect(find.byType(MainShell), findsNothing);
        expect(find.byType(ProfileErrorScreen), findsNothing);
        expect(harness.authController.status, AuthStatus.unauthenticated);
        expect(harness.authController.user, isNull);
        expect(harness.authController.profile, isNull);
        expect(harness.authService.currentUser, isNull);
        expect(harness.authService.calls, contains('signOut'));
      },
    );

    testWidgets('invalid session at startup clears session and shows notice', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
      final FakePatientProfileService profiles = FakePatientProfileService();
      profiles.error = const PatientProfileException(
        PatientProfileErrorCode.unauthorized,
      );

      final TestAppHarness harness = await pumpTestApp(
        tester,
        authService: auth,
        profileService: profiles,
      );

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      expect(find.byKey(const Key('sessionExpiredNotice')), findsOneWidget);
      expect(
        find.text(
          'Your session has expired or is no longer valid. Please log in '
          'again.',
        ),
        findsOneWidget,
      );
      expect(harness.authController.status, AuthStatus.unauthenticated);
      expect(
        harness.authController.sessionNotice,
        SessionNotice.sessionExpired,
      );
      expect(harness.authService.calls, contains('signOut'));
      expect(harness.authService.currentUser, isNull);

      // Starting a fresh login clears the notice and stays unauthenticated.
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
      expect(find.byType(AuthMethodScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      expect(harness.authController.sessionNotice, isNull);

      await tapFinder(tester, find.byType(BackButton));
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byKey(const Key('sessionExpiredNotice')), findsNothing);
    });
  });

  group('Login, logout and session expiry', () {
    testWidgets('login opens MainShell and logout clears session and stack', (
      WidgetTester tester,
    ) async {
      final TestAppHarness harness = await pumpTestApp(tester);
      await _openEmailLogin(tester);
      await enterField(tester, const Key('emailField'), 'anita@example.com');
      await enterField(tester, const Key('passwordField'), 'secret123');
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));

      expect(find.byType(MainShell), findsOneWidget);
      expect(find.byType(EmailLoginScreen), findsNothing);
      expect(find.byType(AuthMethodScreen), findsNothing);
      expect(find.byType(WelcomeScreen), findsNothing);
      expect(
        tester.state<NavigatorState>(find.byType(Navigator).first).canPop(),
        isFalse,
      );

      await _openProfileTab(tester);
      expect(find.byKey(const Key('linkedEmailMethod')), findsOneWidget);
      expect(find.text('Linked: anita@example.com'), findsOneWidget);
      expect(find.byKey(const Key('linkEmailAction')), findsNothing);
      expect(find.byKey(const Key('linkMobileAction')), findsOneWidget);

      await tapFinder(tester, find.byKey(const Key('signOutButton')));

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      expect(harness.authController.status, AuthStatus.unauthenticated);
      expect(harness.authController.user, isNull);
      expect(harness.authController.profile, isNull);
      expect(harness.authController.isAuthenticated, isFalse);
      expect(harness.authService.currentUser, isNull);
      expect(harness.authService.calls, contains('signOut'));

      // Auth screens remain reachable, but no patient screen is shown.
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
      expect(find.byType(AuthMethodScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
    });

    testWidgets(
      'external sign out during linking clears auth stack and session',
      (WidgetTester tester) async {
        final FakeAuthService auth = FakeAuthService(currentUser: _emailUser);
        final TestAppHarness harness = await pumpTestApp(
          tester,
          authService: auth,
        );
        expect(find.byType(MainShell), findsOneWidget);

        await _openProfileTab(tester);
        await tapFinder(tester, find.byKey(const Key('linkMobileAction')));
        expect(find.byType(LinkMobileScreen), findsOneWidget);

        harness.authService.emitAuthState(null);
        await tester.pumpAndSettle();

        expect(find.byType(WelcomeScreen), findsOneWidget);
        expect(find.byType(LinkMobileScreen), findsNothing);
        expect(find.byType(MainShell), findsNothing);
        expect(harness.authController.status, AuthStatus.unauthenticated);
        expect(harness.authController.user, isNull);
        expect(harness.authController.profile, isNull);
      },
    );

    testWidgets('expired Firebase token on startup signs out with notice', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _emailUser)
        ..idTokenError = const AuthException(AuthErrorCode.sessionExpired);
      late final AuthController controller;
      final ApiClient apiClient = ApiClient(
        config: AppConfig(apiBaseUrl: 'https://api.example.com'),
        tokenProvider: AuthTokenProvider(auth),
        onSessionExpired: () => controller.expireSession(),
        httpClient: MockClient((request) async {
          fail('No HTTP request should be sent without a valid Firebase token');
        }),
      );
      controller = AuthController(
        authService: auth,
        patientProfileService: ApiPatientProfileService(apiClient),
      );

      final TestAppHarness harness = await pumpTestApp(
        tester,
        authService: auth,
        authController: controller,
      );

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      expect(find.byKey(const Key('sessionExpiredNotice')), findsOneWidget);
      expect(harness.authController.status, AuthStatus.unauthenticated);
      expect(
        harness.authController.sessionNotice,
        SessionNotice.sessionExpired,
      );
      expect(harness.authService.currentUser, isNull);
      expect(harness.authService.calls, contains('signOut'));
    });
  });
}

import 'dart:async';

import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_login_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_registration_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

Future<void> _openEmailLogin(WidgetTester tester) async {
  await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
  await tapFinder(tester, find.text('Continue with Email'));
}

Future<void> _openEmailRegistration(WidgetTester tester) async {
  await tapFinder(
    tester,
    find.widgetWithText(OutlinedButton, 'Create Account'),
  );
  await tapFinder(tester, find.text('Continue with Email'));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Email authentication flow', () {
    testWidgets(
      'email login validates, toggles password, shows errors and opens MainShell',
      (WidgetTester tester) async {
        final TestAppHarness harness = await pumpTestApp(tester);
        await _openEmailLogin(tester);

        expect(find.byType(EmailLoginScreen), findsOneWidget);
        expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
        expect(find.text('Log in with your email'), findsOneWidget);
        expect(
          find.text('Enter your email and password to log in.'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('emailField')), findsOneWidget);
        expect(find.byKey(const Key('passwordField')), findsOneWidget);
        expect(
          find.widgetWithText(TextButton, 'Forgot password?'),
          findsOneWidget,
        );

        await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
        expect(find.text('Please enter your email address.'), findsOneWidget);
        expect(find.text('Please enter your password.'), findsOneWidget);
        expect(find.byType(EmailLoginScreen), findsOneWidget);

        await enterField(tester, const Key('emailField'), 'anita@');
        await enterField(tester, const Key('passwordField'), '1234567');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
        expect(find.text('Enter a valid email address.'), findsOneWidget);
        expect(
          find.text('Password must be at least 8 characters.'),
          findsOneWidget,
        );
        expect(find.byType(MainShell), findsNothing);

        // Password starts hidden and can be shown and hidden again.
        expect(
          editableFor(tester, const Key('passwordField')).obscureText,
          isTrue,
        );
        expect(find.byTooltip('Show password'), findsOneWidget);
        await tapFinder(tester, find.byTooltip('Show password'));
        expect(
          editableFor(tester, const Key('passwordField')).obscureText,
          isFalse,
        );
        expect(find.byTooltip('Hide password'), findsOneWidget);
        await tapFinder(tester, find.byTooltip('Hide password'));
        expect(
          editableFor(tester, const Key('passwordField')).obscureText,
          isTrue,
        );
        expect(find.byTooltip('Show password'), findsOneWidget);

        // user-not-found maps to the same generic message as a wrong
        // password so account existence is not revealed.
        harness.authService.signInError = const AuthException(
          AuthErrorCode.userNotFound,
        );
        await enterField(tester, const Key('emailField'), 'anita@example.com');
        await enterField(tester, const Key('passwordField'), 'secret123');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));

        expect(
          find.text('The email or password is incorrect.'),
          findsOneWidget,
        );
        expect(find.byType(EmailLoginScreen), findsOneWidget);
        expect(find.byType(MainShell), findsNothing);
        expect(harness.profileService.callCount, 0);

        // A correct login loads the profile and opens MainShell.
        harness.authService.signInError = null;
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));

        expect(find.byType(MainShell), findsOneWidget);
        expect(find.byType(EmailLoginScreen), findsNothing);
        expect(find.text('Welcome to Dharampal Care'), findsNothing);
        expect(harness.authController.status, AuthStatus.authenticated);
        expect(harness.authService.signedInEmails, <String>[
          'anita@example.com',
          'anita@example.com',
        ]);
        expect(harness.profileService.idTokens, <String>[
          'fake-firebase-id-token',
        ]);
        expect(harness.authService.forceRefreshRequested, isTrue);
        expect(harness.authController.profile, isNotNull);
      },
    );

    testWidgets('email login disables repeated submissions while loading', (
      WidgetTester tester,
    ) async {
      final TestAppHarness harness = await pumpTestApp(tester);
      await _openEmailLogin(tester);
      await enterField(tester, const Key('emailField'), 'anita@example.com');
      await enterField(tester, const Key('passwordField'), 'secret123');

      final Completer<void> gate = Completer<void>();
      harness.authService.signInGate = gate;

      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Login'));
      await tester.tap(find.widgetWithText(FilledButton, 'Login'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Login'))
            .onPressed,
        isNull,
      );
      expect(harness.authService.signedInEmails, hasLength(1));

      // Tapping the disabled button does not start another request.
      await tester.tap(
        find.widgetWithText(FilledButton, 'Login'),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(harness.authService.signedInEmails, hasLength(1));

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(MainShell), findsOneWidget);
      expect(harness.authController.status, AuthStatus.authenticated);
    });

    testWidgets(
      'email login links to registration and forgot password sends reset email',
      (WidgetTester tester) async {
        final TestAppHarness harness = await pumpTestApp(tester);
        await _openEmailLogin(tester);

        // Switch to registration.
        expect(find.text('New to Dharampal Care?'), findsOneWidget);
        await tapFinder(
          tester,
          find.widgetWithText(TextButton, 'Create Account'),
        );

        expect(find.byType(EmailRegistrationScreen), findsOneWidget);
        expect(find.text('Register with your email'), findsOneWidget);
        expect(find.text('Already have an account?'), findsOneWidget);
        expect(find.byKey(const Key('fullNameField')), findsOneWidget);
        expect(find.byKey(const Key('confirmPasswordField')), findsOneWidget);

        await tapFinder(tester, find.byType(BackButton));
        expect(find.byType(EmailLoginScreen), findsOneWidget);
        expect(find.byType(EmailRegistrationScreen), findsNothing);

        // Open forgot password.
        await tapFinder(
          tester,
          find.widgetWithText(TextButton, 'Forgot password?'),
        );

        expect(find.byType(ForgotPasswordScreen), findsOneWidget);
        expect(find.widgetWithText(AppBar, 'Forgot password?'), findsOneWidget);
        expect(
          find.text(
            'Enter your email address to request a password reset link.',
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('emailField')), findsOneWidget);
        expect(
          find.widgetWithText(FilledButton, 'Send reset link'),
          findsOneWidget,
        );

        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Send reset link'),
        );
        expect(find.text('Please enter your email address.'), findsOneWidget);
        expect(find.byType(ForgotPasswordScreen), findsOneWidget);

        await enterField(tester, const Key('emailField'), 'not-an-email');
        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Send reset link'),
        );
        expect(find.text('Enter a valid email address.'), findsOneWidget);

        // Missing accounts are treated as success to avoid enumeration.
        harness.authService.resetError = const AuthException(
          AuthErrorCode.userNotFound,
        );
        await enterField(tester, const Key('emailField'), 'anita@example.com');
        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Send reset link'),
        );
        expect(
          find.text(
            'If an account exists for that email, a password reset link has '
            'been sent.',
          ),
          findsOneWidget,
        );
        expect(harness.authService.resetEmails, <String>['anita@example.com']);
        expect(find.byType(MainShell), findsNothing);

        // Real failures are shown inline and replace the success notice.
        harness.authService.resetError = const AuthException(
          AuthErrorCode.network,
        );
        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Send reset link'),
        );
        expect(
          find.text(
            'Could not connect. Check your internet connection and try again.',
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('passwordResetSentNotice')), findsNothing);

        await tapFinder(tester, find.byType(BackButton));
        expect(find.byType(EmailLoginScreen), findsOneWidget);
        expect(find.byType(ForgotPasswordScreen), findsNothing);
      },
    );

    testWidgets(
      'email registration validates, hides duplicate accounts and opens MainShell',
      (WidgetTester tester) async {
        final TestAppHarness harness = await pumpTestApp(tester);
        await _openEmailRegistration(tester);

        expect(find.byType(EmailRegistrationScreen), findsOneWidget);
        expect(find.widgetWithText(AppBar, 'Create Account'), findsOneWidget);
        expect(find.text('Register with your email'), findsOneWidget);
        expect(
          find.text('Create your patient account with your email.'),
          findsOneWidget,
        );
        expect(find.text('At least 8 characters'), findsOneWidget);
        expect(find.byTooltip('Show password'), findsNWidgets(2));

        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Create Account'),
        );
        expect(find.text('Please enter your full name.'), findsOneWidget);
        expect(find.text('Please enter your email address.'), findsOneWidget);
        expect(find.text('Please enter your password.'), findsOneWidget);
        expect(find.text('Please re-enter your password.'), findsOneWidget);
        expect(find.byType(EmailRegistrationScreen), findsOneWidget);

        await enterField(tester, const Key('fullNameField'), 'Anita Sharma');
        await enterField(tester, const Key('emailField'), 'anita@example.com');
        await enterField(tester, const Key('passwordField'), 'secret123');
        await enterField(
          tester,
          const Key('confirmPasswordField'),
          'secret124',
        );
        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Create Account'),
        );
        expect(find.text('Passwords do not match.'), findsOneWidget);
        expect(find.byType(EmailRegistrationScreen), findsOneWidget);

        await enterField(tester, const Key('passwordField'), 'short');
        await enterField(tester, const Key('confirmPasswordField'), 'short');
        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Create Account'),
        );
        expect(find.text('Passwords do not match.'), findsNothing);
        expect(
          find.text('Password must be at least 8 characters.'),
          findsOneWidget,
        );
        expect(find.byType(EmailRegistrationScreen), findsOneWidget);

        // Duplicate accounts use a generic message and never confirm whether
        // the email is already registered.
        harness.authService.registerError = const AuthException(
          AuthErrorCode.emailAlreadyInUse,
        );
        await enterField(tester, const Key('passwordField'), 'secret123');
        await enterField(
          tester,
          const Key('confirmPasswordField'),
          'secret123',
        );
        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Create Account'),
        );
        expect(
          find.text(
            'We could not create an account with these details. If you '
            'already have an account, log in instead.',
          ),
          findsOneWidget,
        );
        expect(find.byType(EmailRegistrationScreen), findsOneWidget);
        expect(find.byType(MainShell), findsNothing);
        expect(harness.profileService.callCount, 0);

        // Successful registration disables the button while loading and then
        // loads the profile and opens MainShell.
        harness.authService.registerError = null;
        final Completer<void> gate = Completer<void>();
        harness.authService.registerGate = gate;

        await tester.ensureVisible(
          find.widgetWithText(FilledButton, 'Create Account'),
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
        await tester.pump();

        expect(
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Create Account'),
              )
              .onPressed,
          isNull,
        );
        expect(harness.authService.registeredEmails, hasLength(2));
        expect(harness.authService.registeredEmails.last, 'anita@example.com');

        gate.complete();
        await tester.pumpAndSettle();

        expect(find.byType(MainShell), findsOneWidget);
        expect(find.byType(EmailRegistrationScreen), findsNothing);
        expect(harness.authController.status, AuthStatus.authenticated);
        expect(harness.authController.user?.displayName, 'Anita Sharma');
        expect(harness.authService.registeredEmails, <String>[
          'anita@example.com',
          'anita@example.com',
        ]);
        expect(harness.profileService.idTokens, <String>[
          'fake-firebase-id-token',
        ]);
      },
    );
  });
}

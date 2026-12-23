import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_login_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_registration_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

const String _authNotConnected =
    'This is only a preview. Login and account creation will be connected in '
    'a later milestone.';
const String _resetNotConnected =
    'Password reset is not available yet. No email has been sent.';

Future<void> _openEmailLogin(WidgetTester tester) async {
  await pumpApp(tester);
  await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
  await tapFinder(tester, find.text('Continue with Email'));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Email authentication flow', () {
    testWidgets('email login validates, toggles password and does not log in', (
      WidgetTester tester,
    ) async {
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

      await enterField(tester, const Key('emailField'), 'anita@example.com');
      await enterField(tester, const Key('passwordField'), 'secret123');
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));

      expectSnackBar(tester, _authNotConnected);
      expect(find.byType(EmailLoginScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      expect(find.text('Enter a valid email address.'), findsNothing);
      expect(
        find.text('Password must be at least 8 characters.'),
        findsNothing,
      );
      await dismissSnackBar(tester);
    });

    testWidgets('email login links to registration and forgot password', (
      WidgetTester tester,
    ) async {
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
        find.text('Enter your email address to request a password reset link.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('emailField')), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Send reset link'),
        findsOneWidget,
      );
      expect(find.text(_resetNotConnected), findsOneWidget);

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

      await enterField(tester, const Key('emailField'), 'anita@example.com');
      await tapFinder(
        tester,
        find.widgetWithText(FilledButton, 'Send reset link'),
      );
      expectSnackBar(tester, _resetNotConnected);
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      await dismissSnackBar(tester);

      await tapFinder(tester, find.byType(BackButton));
      expect(find.byType(EmailLoginScreen), findsOneWidget);
      expect(find.byType(ForgotPasswordScreen), findsNothing);
    });

    testWidgets('email registration validates details and does not sign up', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester);

      await tapFinder(
        tester,
        find.widgetWithText(OutlinedButton, 'Create Account'),
      );
      await tapFinder(tester, find.text('Continue with Email'));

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
      await enterField(tester, const Key('confirmPasswordField'), 'secret124');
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

      await enterField(tester, const Key('passwordField'), 'secret123');
      await enterField(tester, const Key('confirmPasswordField'), 'secret123');
      await tapFinder(
        tester,
        find.widgetWithText(FilledButton, 'Create Account'),
      );

      expectSnackBar(tester, _authNotConnected);
      expect(find.byType(EmailRegistrationScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      await dismissSnackBar(tester);

      // The registration screen can switch to login and back again.
      await tapFinder(tester, find.widgetWithText(TextButton, 'Login'));
      expect(find.byType(EmailLoginScreen), findsOneWidget);
      await tapFinder(tester, find.byType(BackButton));
      expect(find.byType(EmailRegistrationScreen), findsOneWidget);
    });
  });
}

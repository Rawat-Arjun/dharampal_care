import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/features/auth/presentation/screens/auth_method_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_login_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_registration_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/mobile_entry_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Welcome and authentication method selection', () {
    testWidgets('welcome shows onboarding content and auth actions', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester);

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      expect(find.text('Welcome to Dharampal Care'), findsOneWidget);
      expect(
        find.text(
          'Book appointments, check your place in the queue and keep your '
          'hospital records safe — all in one app.',
        ),
        findsOneWidget,
      );
      expect(find.text('Choose language'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
      expect(
        find.widgetWithText(OutlinedButton, 'Create Account'),
        findsOneWidget,
      );
    });

    testWidgets('login opens the login method screen and back returns', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester);

      await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));

      expect(find.byType(AuthMethodScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
      expect(find.text('How would you like to log in?'), findsOneWidget);
      expect(find.text('Continue with Mobile Number'), findsOneWidget);
      expect(find.text('Continue with Email'), findsOneWidget);
      expect(find.text('Use your mobile number and OTP'), findsOneWidget);
      expect(find.text('Use your email address and password'), findsOneWidget);
      expect(
        find.text(
          'Login and account creation are not connected yet. You can preview '
          'these screens now.',
        ),
        findsOneWidget,
      );
      expect(find.byType(MainShell), findsNothing);

      await tapFinder(tester, find.byType(BackButton));

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(AuthMethodScreen), findsNothing);
    });

    testWidgets(
      'create account opens registration methods and can switch mode',
      (WidgetTester tester) async {
        await pumpApp(tester);

        await tapFinder(
          tester,
          find.widgetWithText(OutlinedButton, 'Create Account'),
        );

        expect(find.byType(AuthMethodScreen), findsOneWidget);
        expect(find.widgetWithText(AppBar, 'Create Account'), findsOneWidget);
        expect(
          find.text('How would you like to create your account?'),
          findsOneWidget,
        );
        expect(find.text('Continue with Mobile Number'), findsOneWidget);
        expect(find.text('Continue with Email'), findsOneWidget);
        expect(find.text('Already have an account?'), findsOneWidget);

        // Switching mode in place updates the heading without pushing a route.
        await tapFinder(tester, find.widgetWithText(TextButton, 'Login'));

        expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
        expect(find.text('How would you like to log in?'), findsOneWidget);
        expect(find.text('New to Dharampal Care?'), findsOneWidget);

        await tapFinder(
          tester,
          find.widgetWithText(TextButton, 'Create Account'),
        );

        expect(find.widgetWithText(AppBar, 'Create Account'), findsOneWidget);
        expect(
          find.text('How would you like to create your account?'),
          findsOneWidget,
        );

        await tapFinder(tester, find.byType(BackButton));
        expect(find.byType(WelcomeScreen), findsOneWidget);
      },
    );

    testWidgets('mobile and email options open the matching login screens', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester);

      await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
      await tapFinder(tester, find.text('Continue with Mobile Number'));

      expect(find.byType(MobileEntryScreen), findsOneWidget);
      expect(find.text('Log in with your mobile number'), findsOneWidget);
      expect(find.byKey(const Key('fullNameField')), findsNothing);

      await tapFinder(tester, find.byType(BackButton));
      await tapFinder(tester, find.text('Continue with Email'));

      expect(find.byType(EmailLoginScreen), findsOneWidget);
      expect(find.text('Log in with your email'), findsOneWidget);

      await tapFinder(tester, find.byType(BackButton));
      await tapFinder(tester, find.byType(BackButton));
      await tapFinder(
        tester,
        find.widgetWithText(OutlinedButton, 'Create Account'),
      );
      await tapFinder(tester, find.text('Continue with Email'));

      expect(find.byType(EmailRegistrationScreen), findsOneWidget);
      expect(find.text('Register with your email'), findsOneWidget);

      await tapFinder(tester, find.byType(BackButton));
      await tapFinder(tester, find.text('Continue with Mobile Number'));

      expect(find.byType(MobileEntryScreen), findsOneWidget);
      expect(find.text('Register with your mobile number'), findsOneWidget);
      expect(find.byKey(const Key('fullNameField')), findsOneWidget);
    });

    testWidgets('back navigation unwinds the onboarding stack', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester);

      expect(find.byType(BackButton), findsNothing);

      await tapFinder(
        tester,
        find.widgetWithText(OutlinedButton, 'Create Account'),
      );
      await tapFinder(tester, find.text('Continue with Email'));
      expect(find.byType(EmailRegistrationScreen), findsOneWidget);

      await tapFinder(tester, find.byType(BackButton));
      expect(find.byType(AuthMethodScreen), findsOneWidget);

      await tapFinder(tester, find.byType(BackButton));
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(AuthMethodScreen), findsNothing);
    });
  });
}

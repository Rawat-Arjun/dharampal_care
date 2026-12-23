import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/features/auth/presentation/screens/mobile_entry_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

const String _otpNotice =
    'OTP verification is not available yet. No OTP has been sent. Mobile '
    'login will be connected in a later milestone.';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Mobile authentication flow', () {
    testWidgets('mobile login validates and continues to the OTP preview', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester);

      await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
      await tapFinder(tester, find.text('Continue with Mobile Number'));

      expect(find.byType(MobileEntryScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
      expect(find.text('Log in with your mobile number'), findsOneWidget);
      expect(
        find.text('Enter your mobile number to continue.'),
        findsOneWidget,
      );
      expect(find.text('+91'), findsOneWidget);
      expect(find.byKey(const Key('fullNameField')), findsNothing);

      await tapFinder(tester, find.widgetWithText(FilledButton, 'Continue'));
      expect(find.text('Please enter your mobile number.'), findsOneWidget);
      expect(find.byType(MobileEntryScreen), findsOneWidget);

      await enterField(tester, const Key('mobileField'), '12345');
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Continue'));
      expect(
        find.text('Enter a valid 10-digit mobile number.'),
        findsOneWidget,
      );
      expect(find.byType(OtpVerificationScreen), findsNothing);

      await enterField(tester, const Key('mobileField'), '9876543210');
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Continue'));

      expect(find.byType(OtpVerificationScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Verify number'), findsOneWidget);
      expect(find.text('Verify your mobile number'), findsOneWidget);
      expect(
        find.text('Enter the 6-digit code for +91 98765 43210.'),
        findsOneWidget,
      );
      for (int index = 0; index < 6; index++) {
        expect(
          find.byKey(ValueKey<String>('otpBox$index')),
          findsOneWidget,
          reason: 'OTP box $index',
        );
      }
      expect(find.widgetWithText(FilledButton, 'Verify'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Resend OTP'), findsOneWidget);
      expect(
        find.widgetWithText(TextButton, 'Edit mobile number'),
        findsOneWidget,
      );
      expect(find.text(_otpNotice), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);

      // Empty OTP shows a validation error and stays on the screen.
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Verify'));
      expect(find.text('Enter the 6-digit OTP.'), findsOneWidget);
      expect(find.byType(OtpVerificationScreen), findsOneWidget);

      // Non-digits are stripped and fewer than six digits still fail.
      await enterField(tester, const Key('otpField'), '12ab34');
      expect(
        editableFor(tester, const Key('otpField')).controller.text,
        '1234',
      );
      expect(find.text('Enter the 6-digit OTP.'), findsNothing);
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Verify'));
      expect(find.text('Enter the 6-digit OTP.'), findsOneWidget);

      // Six digits fill all boxes.
      await enterField(tester, const Key('otpField'), '123456');
      expect(
        editableFor(tester, const Key('otpField')).controller.text,
        '123456',
      );
      for (int index = 0; index < 6; index++) {
        expect(
          find.descendant(
            of: find.byKey(ValueKey<String>('otpBox$index')),
            matching: find.text('${index + 1}'),
          ),
          findsOneWidget,
          reason: 'OTP box $index digit',
        );
      }
      expect(find.text('Enter the 6-digit OTP.'), findsNothing);

      // Verifying only shows a preview message; the patient stays here.
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Verify'));
      expectSnackBar(tester, _otpNotice);
      expect(find.byType(OtpVerificationScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      await dismissSnackBar(tester);

      // Resend only explains that no SMS was sent.
      await tapFinder(
        tester,
        find.widgetWithText(OutlinedButton, 'Resend OTP'),
      );
      expectSnackBar(
        tester,
        'Sending OTP is not available yet. No OTP has been sent.',
      );
      expect(find.byType(OtpVerificationScreen), findsOneWidget);
      await dismissSnackBar(tester);

      // Edit mobile number returns to the form with the number still filled.
      await tapFinder(
        tester,
        find.widgetWithText(TextButton, 'Edit mobile number'),
      );
      expect(find.byType(MobileEntryScreen), findsOneWidget);
      expect(fieldText(tester, const Key('mobileField')), '9876543210');
    });

    testWidgets('mobile registration collects full name and validates it', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester);

      await tapFinder(
        tester,
        find.widgetWithText(OutlinedButton, 'Create Account'),
      );
      await tapFinder(tester, find.text('Continue with Mobile Number'));

      expect(find.byType(MobileEntryScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Create Account'), findsOneWidget);
      expect(find.text('Register with your mobile number'), findsOneWidget);
      expect(
        find.text('Enter your name and mobile number to create your account.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('fullNameField')), findsOneWidget);
      expect(find.text('+91'), findsOneWidget);

      await tapFinder(tester, find.widgetWithText(FilledButton, 'Continue'));
      expect(find.text('Please enter your full name.'), findsOneWidget);
      expect(find.text('Please enter your mobile number.'), findsOneWidget);

      await enterField(tester, const Key('fullNameField'), 'A');
      await enterField(tester, const Key('mobileField'), '5876543210');
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Continue'));
      expect(find.text('Please enter your full name.'), findsOneWidget);
      expect(
        find.text('Enter a valid 10-digit mobile number.'),
        findsOneWidget,
      );
      expect(find.byType(OtpVerificationScreen), findsNothing);

      await enterField(tester, const Key('fullNameField'), 'Anita Sharma');
      await enterField(tester, const Key('mobileField'), '9123456789');
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Continue'));

      expect(find.byType(OtpVerificationScreen), findsOneWidget);
      expect(
        find.text('Enter the 6-digit code for +91 91234 56789.'),
        findsOneWidget,
      );
      expect(find.text(_otpNotice), findsOneWidget);
    });
  });
}

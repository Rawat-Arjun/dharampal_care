import 'dart:async';

import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/presentation/screens/mobile_entry_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

Future<void> _openMobileLogin(WidgetTester tester) async {
  await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
  await tapFinder(tester, find.text('Continue with Mobile Number'));
}

Future<void> _openMobileRegistration(WidgetTester tester) async {
  await tapFinder(
    tester,
    find.widgetWithText(OutlinedButton, 'Create Account'),
  );
  await tapFinder(tester, find.text('Continue with Mobile Number'));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Mobile authentication flow', () {
    testWidgets(
      'mobile login sends +91 number, verifies OTP, handles cooldown and opens MainShell',
      (WidgetTester tester) async {
        final TestAppHarness harness = await pumpTestApp(tester);
        await _openMobileLogin(tester);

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
        expect(harness.authService.phoneStartCalls, isEmpty);

        await enterField(tester, const Key('mobileField'), '9876543210');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Continue'));

        expect(harness.authService.phoneStartCalls, hasLength(1));
        expect(
          harness.authService.phoneStartCalls.single.phoneNumber,
          '+919876543210',
        );
        expect(harness.authService.phoneStartCalls.single.displayName, isNull);
        expect(harness.authService.phoneStartCalls.single.link, isFalse);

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
        expect(
          find.widgetWithText(OutlinedButton, 'Resend OTP in 30s'),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(TextButton, 'Edit mobile number'),
          findsOneWidget,
        );
        expect(find.byType(MainShell), findsNothing);

        // Resend is disabled during the 30 second cooldown.
        final OutlinedButton resendButton = tester.widget<OutlinedButton>(
          find.ancestor(
            of: find.text('Resend OTP in 30s'),
            matching: find.byType(OutlinedButton),
          ),
        );
        expect(resendButton.onPressed, isNull);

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

        // Wrong OTP shows the Firebase error and keeps the patient signed out.
        await enterField(tester, const Key('otpField'), '000000');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Verify'));
        expect(
          find.text(
            'The OTP you entered is incorrect. Please check it and try again.',
          ),
          findsOneWidget,
        );
        expect(find.byType(OtpVerificationScreen), findsOneWidget);
        expect(find.byType(MainShell), findsNothing);
        expect(harness.authController.status, AuthStatus.unauthenticated);
        expect(harness.profileService.callCount, 0);

        // Once the cooldown finishes resend becomes enabled and sends a new
        // SMS request with the Firebase resend token.
        await tester.pump(const Duration(seconds: 30));
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(OutlinedButton, 'Resend OTP'),
          findsOneWidget,
        );
        await tapFinder(
          tester,
          find.widgetWithText(OutlinedButton, 'Resend OTP'),
        );

        expect(harness.authService.phoneStartCalls, hasLength(2));
        expect(
          harness.authService.phoneStartCalls.last.phoneNumber,
          '+919876543210',
        );
        expect(harness.authService.phoneStartCalls.last.resendToken, 501);
        expect(
          find.text('A new OTP has been sent to +91 98765 43210.'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('otpError')), findsNothing);
        expect(
          editableFor(tester, const Key('otpField')).controller.text,
          isEmpty,
        );
        expect(
          find.widgetWithText(OutlinedButton, 'Resend OTP in 30s'),
          findsOneWidget,
        );

        // The resent code verifies against the new verification ID and opens
        // MainShell after the backend profile is loaded.
        await enterField(tester, const Key('otpField'), '123456');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Verify'));

        expect(find.byType(MainShell), findsOneWidget);
        expect(find.byType(OtpVerificationScreen), findsNothing);
        expect(
          harness.authService.phoneVerifyCalls.last.verificationId,
          'fake-verification-id-2',
        );
        expect(harness.authService.phoneVerifyCalls.last.smsCode, '123456');
        expect(harness.authController.status, AuthStatus.authenticated);
        expect(harness.authController.user?.hasPhoneProvider, isTrue);
        expect(harness.authController.profile, isNotNull);
        expect(harness.profileService.idTokens, <String>[
          'fake-firebase-id-token',
        ]);
      },
    );

    testWidgets(
      'mobile registration passes full name, allows editing and verifies OTP',
      (WidgetTester tester) async {
        final TestAppHarness harness = await pumpTestApp(tester);
        await _openMobileRegistration(tester);

        expect(find.byType(MobileEntryScreen), findsOneWidget);
        expect(find.widgetWithText(AppBar, 'Create Account'), findsOneWidget);
        expect(find.text('Register with your mobile number'), findsOneWidget);
        expect(
          find.text(
            'Enter your name and mobile number to create your account.',
          ),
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

        expect(harness.authService.phoneStartCalls, hasLength(1));
        expect(
          harness.authService.phoneStartCalls.single.phoneNumber,
          '+919123456789',
        );
        expect(
          harness.authService.phoneStartCalls.single.displayName,
          'Anita Sharma',
        );
        expect(find.byType(OtpVerificationScreen), findsOneWidget);
        expect(
          find.text('Enter the 6-digit code for +91 91234 56789.'),
          findsOneWidget,
        );

        // Edit mobile number returns to the form with the number still filled.
        await tapFinder(
          tester,
          find.widgetWithText(TextButton, 'Edit mobile number'),
        );
        expect(find.byType(MobileEntryScreen), findsOneWidget);
        expect(fieldText(tester, const Key('mobileField')), '9123456789');
        expect(harness.authService.phoneStartCalls, hasLength(1));

        await tapFinder(tester, find.widgetWithText(FilledButton, 'Continue'));
        expect(harness.authService.phoneStartCalls, hasLength(2));
        expect(find.byType(OtpVerificationScreen), findsOneWidget);

        await enterField(tester, const Key('otpField'), '123456');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Verify'));

        expect(find.byType(MainShell), findsOneWidget);
        expect(harness.authController.status, AuthStatus.authenticated);
        expect(harness.authController.user?.displayName, 'Anita Sharma');
        expect(harness.authController.user?.phoneNumber, '+919123456789');
        expect(
          harness.authService.phoneVerifyCalls.single.displayName,
          'Anita Sharma',
        );
      },
    );

    testWidgets('mobile start errors and loading states are handled safely', (
      WidgetTester tester,
    ) async {
      final TestAppHarness harness = await pumpTestApp(tester);
      await _openMobileLogin(tester);
      await enterField(tester, const Key('mobileField'), '9876543210');

      harness.authService.phoneStartError = const AuthException(
        AuthErrorCode.network,
      );
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Continue'));

      expect(
        find.text(
          'Could not connect. Check your internet connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.byType(MobileEntryScreen), findsOneWidget);
      expect(find.byType(OtpVerificationScreen), findsNothing);

      // Starting verification disables the button while in progress.
      harness.authService.phoneStartError = null;
      final Completer<void> startGate = Completer<void>();
      harness.authService.phoneStartGate = startGate;

      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Continue'));
      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await tester.pump();

      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'))
            .onPressed,
        isNull,
      );
      expect(harness.authService.phoneStartCalls, hasLength(2));

      startGate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(OtpVerificationScreen), findsOneWidget);

      // Verifying disables the verify button while waiting for Firebase.
      await enterField(tester, const Key('otpField'), '123456');
      final Completer<void> verifyGate = Completer<void>();
      harness.authService.phoneVerifyGate = verifyGate;

      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Verify'));
      await tester.tap(find.widgetWithText(FilledButton, 'Verify'));
      await tester.pump();

      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Verify'))
            .onPressed,
        isNull,
      );
      expect(harness.authService.phoneVerifyCalls, hasLength(1));

      verifyGate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(MainShell), findsOneWidget);
      expect(harness.authController.status, AuthStatus.authenticated);
    });

    testWidgets(
      'automatic phone verification opens MainShell without OTP entry',
      (WidgetTester tester) async {
        final TestAppHarness harness = await pumpTestApp(tester);
        harness.authService.phoneAutoVerifyUser = const AuthUser(
          uid: 'phone-auto-uid',
          phoneNumber: '+919876543210',
          providerIds: <String>{'phone'},
        );
        await _openMobileLogin(tester);
        await enterField(tester, const Key('mobileField'), '9876543210');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Continue'));

        expect(find.byType(MainShell), findsOneWidget);
        expect(find.byType(OtpVerificationScreen), findsNothing);
        expect(harness.authService.phoneVerifyCalls, isEmpty);
        expect(harness.authController.status, AuthStatus.authenticated);
        expect(harness.authController.user?.uid, 'phone-auto-uid');
        expect(harness.profileService.callCount, 1);
      },
    );
  });
}

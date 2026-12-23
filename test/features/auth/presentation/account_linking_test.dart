import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/presentation/screens/link_email_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/link_mobile_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes.dart';
import 'auth_test_helpers.dart';

const AuthUser _phoneOnlyUser = AuthUser(
  uid: 'patient-1',
  phoneNumber: '+919876543210',
  displayName: 'Anita Sharma',
  providerIds: <String>{'phone'},
);

const AuthUser _emailOnlyUser = AuthUser(
  uid: 'patient-1',
  email: 'anita@example.com',
  displayName: 'Anita Sharma',
  providerIds: <String>{'password'},
);

const String _credentialInUseMessage =
    'This email or mobile number is already used by another account. For your '
    'safety, accounts are not merged automatically. Log in to that account '
    'separately.';

Future<void> _openProfileTab(
  WidgetTester tester, {
  String label = 'Profile',
}) async {
  await tapFinder(
    tester,
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Account linking', () {
    testWidgets(
      'phone account links email safely and duplicate credentials are not merged',
      (WidgetTester tester) async {
        final FakeAuthService auth = FakeAuthService(
          currentUser: _phoneOnlyUser,
        );
        final TestAppHarness harness = await pumpTestApp(
          tester,
          authService: auth,
        );
        expect(find.byType(MainShell), findsOneWidget);
        expect(harness.profileService.callCount, 1);

        await _openProfileTab(tester);
        expect(find.byKey(const Key('linkedMobileMethod')), findsOneWidget);
        expect(find.text('Linked: +91 98765 43210'), findsOneWidget);
        expect(find.byKey(const Key('linkMobileAction')), findsNothing);
        expect(find.byKey(const Key('linkEmailAction')), findsOneWidget);
        expect(find.byKey(const Key('bothMethodsLinkedNotice')), findsNothing);

        await tapFinder(tester, find.byKey(const Key('linkEmailAction')));
        expect(find.byType(LinkEmailScreen), findsOneWidget);
        expect(
          find.widgetWithText(AppBar, 'Link email & password'),
          findsOneWidget,
        );
        expect(find.text('Add an email and password'), findsOneWidget);
        expect(
          find.text(
            'You will use this email and password to log in to the same '
            'patient account.',
          ),
          findsOneWidget,
        );

        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Link email'),
        );
        expect(find.text('Please enter your email address.'), findsOneWidget);
        expect(find.text('Please enter your password.'), findsOneWidget);
        expect(find.text('Please re-enter your password.'), findsOneWidget);
        expect(harness.authService.linkedEmails, isEmpty);

        await enterField(tester, const Key('emailField'), 'anita@example.com');
        await enterField(tester, const Key('passwordField'), 'secret123');
        await enterField(
          tester,
          const Key('confirmPasswordField'),
          'secret124',
        );
        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Link email'),
        );
        expect(find.text('Passwords do not match.'), findsOneWidget);
        expect(harness.authService.linkedEmails, isEmpty);

        await enterField(
          tester,
          const Key('confirmPasswordField'),
          'secret123',
        );

        // A credential that belongs to another account is never merged.
        harness.authService.linkEmailError = const AuthException(
          AuthErrorCode.credentialAlreadyInUse,
        );
        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Link email'),
        );
        expect(find.text(_credentialInUseMessage), findsOneWidget);
        expect(find.byType(LinkEmailScreen), findsOneWidget);
        expect(harness.authController.user?.uid, _phoneOnlyUser.uid);
        expect(harness.authController.user?.hasEmailProvider, isFalse);
        expect(harness.authController.status, AuthStatus.authenticated);
        expect(harness.profileService.callCount, 1);

        // Recent-login requirement is explained without signing out.
        harness.authService.linkEmailError = const AuthException(
          AuthErrorCode.requiresRecentLogin,
        );
        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Link email'),
        );
        expect(
          find.text(
            'For your security, please log in again before making this change.',
          ),
          findsOneWidget,
        );
        expect(find.byType(LinkEmailScreen), findsOneWidget);

        // Successful linking attaches email to the same Firebase account and
        // does not fetch a second patient profile.
        harness.authService.linkEmailError = null;
        await tapFinder(
          tester,
          find.widgetWithText(FilledButton, 'Link email'),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LinkEmailScreen), findsNothing);
        expect(
          find.byKey(const Key('bothMethodsLinkedNotice')),
          findsOneWidget,
        );
        expect(
          find.text(
            'Both login methods are linked to the same patient account.',
          ),
          findsOneWidget,
        );
        expect(find.text('Linked: anita@example.com'), findsOneWidget);
        expect(find.byKey(const Key('linkEmailAction')), findsNothing);
        expect(find.byKey(const Key('linkMobileAction')), findsNothing);
        expect(harness.authController.user?.providerIds, <String>{
          'phone',
          'password',
        });
        expect(harness.profileService.callCount, 1);
        expectSnackBar(tester, 'Email and password linked to your account.');
      },
    );

    testWidgets(
      'email account links mobile through OTP without a second profile',
      (WidgetTester tester) async {
        final FakeAuthService auth = FakeAuthService(
          currentUser: _emailOnlyUser,
        );
        final TestAppHarness harness = await pumpTestApp(
          tester,
          authService: auth,
        );
        expect(harness.profileService.callCount, 1);

        await _openProfileTab(tester);
        expect(find.byKey(const Key('linkedEmailMethod')), findsOneWidget);
        expect(find.text('Linked: anita@example.com'), findsOneWidget);
        expect(find.byKey(const Key('linkMobileAction')), findsOneWidget);

        await tapFinder(tester, find.byKey(const Key('linkMobileAction')));
        expect(find.byType(LinkMobileScreen), findsOneWidget);
        expect(
          find.widgetWithText(AppBar, 'Link mobile number'),
          findsOneWidget,
        );
        expect(find.text('Add a mobile number'), findsOneWidget);
        expect(
          find.text('We will send a 6-digit OTP to verify this mobile number.'),
          findsOneWidget,
        );

        await tapFinder(tester, find.widgetWithText(FilledButton, 'Send OTP'));
        expect(find.text('Please enter your mobile number.'), findsOneWidget);

        await enterField(tester, const Key('mobileField'), '12345');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Send OTP'));
        expect(
          find.text('Enter a valid 10-digit mobile number.'),
          findsOneWidget,
        );
        expect(harness.authService.phoneStartCalls, isEmpty);

        await enterField(tester, const Key('mobileField'), '9876501234');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Send OTP'));

        expect(harness.authService.phoneStartCalls, hasLength(1));
        expect(
          harness.authService.phoneStartCalls.single.phoneNumber,
          '+919876501234',
        );
        expect(harness.authService.phoneStartCalls.single.link, isTrue);
        expect(harness.authService.phoneStartCalls.single.displayName, isNull);
        expect(find.byType(OtpVerificationScreen), findsOneWidget);
        expect(
          find.text('Enter the 6-digit code for +91 98765 01234.'),
          findsOneWidget,
        );

        // Wrong OTP keeps the account unchanged and stays on the OTP screen.
        await enterField(tester, const Key('otpField'), '000000');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Verify'));
        expect(
          find.text(
            'The OTP you entered is incorrect. Please check it and try again.',
          ),
          findsOneWidget,
        );
        expect(find.byType(OtpVerificationScreen), findsOneWidget);
        expect(harness.authController.user?.hasPhoneProvider, isFalse);
        expect(harness.profileService.callCount, 1);

        await enterField(tester, const Key('otpField'), '123456');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Verify'));

        expect(find.byType(OtpVerificationScreen), findsNothing);
        expect(find.byType(LinkMobileScreen), findsNothing);
        expect(
          find.byKey(const Key('bothMethodsLinkedNotice')),
          findsOneWidget,
        );
        expect(find.text('Linked: +91 98765 01234'), findsOneWidget);
        expect(find.text('Linked: anita@example.com'), findsOneWidget);
        expect(find.byKey(const Key('linkEmailAction')), findsNothing);
        expect(find.byKey(const Key('linkMobileAction')), findsNothing);

        expect(harness.authService.phoneVerifyCalls, hasLength(2));
        expect(harness.authService.phoneVerifyCalls.last.link, isTrue);
        expect(harness.authController.user?.uid, _emailOnlyUser.uid);
        expect(harness.authController.user?.providerIds, <String>{
          'password',
          'phone',
        });
        expect(harness.profileService.callCount, 1);
        expect(
          find.text('Mobile number linked to your account.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'linking a phone that belongs to another account fails safely',
      (WidgetTester tester) async {
        final FakeAuthService auth = FakeAuthService(
          currentUser: _emailOnlyUser,
        );
        auth.phoneVerifyError = const AuthException(
          AuthErrorCode.credentialAlreadyInUse,
        );
        final TestAppHarness harness = await pumpTestApp(
          tester,
          authService: auth,
        );

        await _openProfileTab(tester);
        await tapFinder(tester, find.byKey(const Key('linkMobileAction')));
        await enterField(tester, const Key('mobileField'), '9876501234');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Send OTP'));
        await enterField(tester, const Key('otpField'), '123456');
        await tapFinder(tester, find.widgetWithText(FilledButton, 'Verify'));

        expect(find.text(_credentialInUseMessage), findsOneWidget);
        expect(find.byType(OtpVerificationScreen), findsOneWidget);
        expect(harness.authController.user?.uid, _emailOnlyUser.uid);
        expect(harness.authController.user?.hasPhoneProvider, isFalse);
        expect(harness.authController.status, AuthStatus.authenticated);
        expect(harness.authService.currentUser?.hasPhoneProvider, isFalse);
        expect(harness.profileService.callCount, 1);
      },
    );

    testWidgets('linking screens and profile labels are localized in Hindi', (
      WidgetTester tester,
    ) async {
      final FakeAuthService auth = FakeAuthService(currentUser: _phoneOnlyUser);
      await pumpTestApp(tester, hindi: true, authService: auth);

      await _openProfileTab(tester, label: 'प्रोफ़ाइल');
      expect(find.text('लॉगिन के तरीके'), findsOneWidget);
      expect(
        find.text(
          'एक ही मरीज़ खाते में जाने के लिए कोई भी तरीका इस्तेमाल करें।',
        ),
        findsOneWidget,
      );
      expect(find.text('मोबाइल नंबर और OTP'), findsOneWidget);
      expect(find.text('जोड़ा गया: +91 98765 43210'), findsOneWidget);
      expect(find.text('इस खाते में ईमेल और पासवर्ड जोड़ें'), findsOneWidget);
      expect(find.text('साइन आउट करें'), findsOneWidget);

      await tapFinder(tester, find.byKey(const Key('linkEmailAction')));
      expect(find.byType(LinkEmailScreen), findsOneWidget);
      expect(
        find.widgetWithText(AppBar, 'ईमेल और पासवर्ड जोड़ें'),
        findsOneWidget,
      );
      expect(
        find.text('आप इसी ईमेल और पासवर्ड से उसी मरीज़ खाते में लॉगिन करेंगे।'),
        findsOneWidget,
      );
      expect(find.text('ईमेल पता'), findsOneWidget);
      expect(find.text('पासवर्ड'), findsOneWidget);
      expect(find.text('पासवर्ड दोबारा दर्ज करें'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'ईमेल जोड़ें'), findsOneWidget);
      expect(find.text('Link email & password'), findsNothing);
    });
  });
}

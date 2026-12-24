import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/features/auth/presentation/screens/auth_method_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_login_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_registration_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/mobile_entry_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Authentication localization', () {
    testWidgets('switching to Hindi on welcome localizes mobile screens', (
      WidgetTester tester,
    ) async {
      final controller = await pumpApp(tester);

      await tapFinder(tester, find.text('हिंदी'));
      expect(controller.locale, const Locale('hi'));

      expect(find.text('धरमपाल केयर में आपका स्वागत है'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'लॉगिन'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'खाता बनाएं'), findsOneWidget);
      expect(find.text('Welcome to Dharampal Care'), findsNothing);

      await tapFinder(tester, find.widgetWithText(FilledButton, 'लॉगिन'));
      expect(find.byType(AuthMethodScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'लॉगिन'), findsOneWidget);
      expect(find.text('आप किस तरह लॉगिन करना चाहेंगे?'), findsOneWidget);
      expect(find.text('मोबाइल नंबर के साथ आगे बढ़ें'), findsOneWidget);
      expect(find.text('ईमेल के साथ आगे बढ़ें'), findsOneWidget);
      expect(find.text('मोबाइल नंबर और OTP इस्तेमाल करें'), findsOneWidget);
      expect(find.text('ईमेल पता और पासवर्ड इस्तेमाल करें'), findsOneWidget);
      expect(find.text('How would you like to log in?'), findsNothing);

      await tapFinder(tester, find.text('मोबाइल नंबर के साथ आगे बढ़ें'));
      expect(find.byType(MobileEntryScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'लॉगिन'), findsOneWidget);
      expect(find.text('अपने मोबाइल नंबर से लॉगिन करें'), findsOneWidget);
      expect(
        find.text('आगे बढ़ने के लिए अपना मोबाइल नंबर दर्ज करें।'),
        findsOneWidget,
      );
      expect(find.text('+91'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'आगे बढ़ें'), findsOneWidget);

      await tapFinder(tester, find.widgetWithText(FilledButton, 'आगे बढ़ें'));
      expect(find.text('कृपया अपना मोबाइल नंबर दर्ज करें।'), findsOneWidget);

      await enterField(tester, const Key('mobileField'), '9876543210');
      await tapFinder(tester, find.widgetWithText(FilledButton, 'आगे बढ़ें'));

      expect(find.byType(OtpVerificationScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'नंबर सत्यापित करें'), findsOneWidget);
      expect(find.text('अपना मोबाइल नंबर सत्यापित करें'), findsOneWidget);
      expect(
        find.text('+91 98765 43210 के लिए 6 अंकों का कोड दर्ज करें।'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(FilledButton, 'सत्यापित करें'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(OutlinedButton, 'OTP दोबारा भेजें (30 सेकंड में)'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(TextButton, 'मोबाइल नंबर बदलें'),
        findsOneWidget,
      );
      expect(find.text('Verify your mobile number'), findsNothing);
      expect(find.text('Resend OTP in 30s'), findsNothing);

      await tapFinder(tester, find.byType(BackButton));
      await tapFinder(tester, find.byType(BackButton));
      await tapFinder(tester, find.byType(BackButton));
      expect(find.byType(WelcomeScreen), findsOneWidget);

      await tapFinder(tester, find.text('English'));
      expect(find.text('Welcome to Dharampal Care'), findsOneWidget);
      expect(find.text('धरमपाल केयर में आपका स्वागत है'), findsNothing);
    });

    testWidgets('Hindi covers email registration, login and forgot password', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, hindi: true);

      expect(find.text('धरमपाल केयर में आपका स्वागत है'), findsOneWidget);
      expect(find.text('Welcome to Dharampal Care'), findsNothing);

      await tapFinder(
        tester,
        find.widgetWithText(OutlinedButton, 'खाता बनाएं'),
      );
      expect(find.text('आप किस तरह खाता बनाना चाहेंगे?'), findsOneWidget);

      await tapFinder(tester, find.text('ईमेल के साथ आगे बढ़ें'));
      expect(find.byType(EmailRegistrationScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'खाता बनाएं'), findsOneWidget);
      expect(find.text('अपने ईमेल से पंजीकरण करें'), findsOneWidget);
      expect(find.text('अपने ईमेल से मरीज़ खाता बनाएं।'), findsOneWidget);
      expect(find.text('पूरा नाम'), findsOneWidget);
      expect(find.text('ईमेल पता'), findsOneWidget);
      expect(find.text('पासवर्ड'), findsOneWidget);
      expect(find.text('पासवर्ड दोबारा दर्ज करें'), findsOneWidget);
      expect(find.text('कम से कम 8 अक्षर'), findsOneWidget);
      expect(find.text('पहले से खाता है?'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'लॉगिन'), findsOneWidget);
      expect(find.text('Register with your email'), findsNothing);

      // Both password fields expose localized visibility tooltips.
      expect(find.byTooltip('पासवर्ड दिखाएं'), findsNWidgets(2));
      await tapFinder(tester, find.byTooltip('पासवर्ड दिखाएं').first);
      expect(find.byTooltip('पासवर्ड छिपाएं'), findsOneWidget);
      expect(find.byTooltip('पासवर्ड दिखाएं'), findsOneWidget);

      await tapFinder(tester, find.widgetWithText(FilledButton, 'खाता बनाएं'));
      expect(find.text('कृपया अपना पूरा नाम दर्ज करें।'), findsOneWidget);
      expect(find.text('कृपया अपना ईमेल पता दर्ज करें।'), findsOneWidget);
      expect(find.text('कृपया अपना पासवर्ड दर्ज करें।'), findsOneWidget);
      expect(find.text('कृपया पासवर्ड दोबारा दर्ज करें।'), findsOneWidget);

      await tapFinder(tester, find.widgetWithText(TextButton, 'लॉगिन'));
      expect(find.byType(EmailLoginScreen), findsOneWidget);
      expect(find.text('अपने ईमेल से लॉगिन करें'), findsOneWidget);
      expect(
        find.text('लॉगिन करने के लिए अपना ईमेल और पासवर्ड दर्ज करें।'),
        findsOneWidget,
      );
      expect(find.byTooltip('पासवर्ड दिखाएं'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'लॉगिन'), findsOneWidget);
      expect(
        find.widgetWithText(TextButton, 'पासवर्ड भूल गए?'),
        findsOneWidget,
      );
      expect(find.text('Forgot password?'), findsNothing);

      await tapFinder(
        tester,
        find.widgetWithText(TextButton, 'पासवर्ड भूल गए?'),
      );
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'पासवर्ड भूल गए?'), findsOneWidget);
      expect(
        find.text(
          'पासवर्ड रीसेट लिंक का अनुरोध करने के लिए अपना ईमेल पता दर्ज करें।',
        ),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(FilledButton, 'रीसेट लिंक भेजें'),
        findsOneWidget,
      );
      expect(find.text('Send reset link'), findsNothing);

      await tapFinder(
        tester,
        find.widgetWithText(FilledButton, 'रीसेट लिंक भेजें'),
      );
      expect(find.text('कृपया अपना ईमेल पता दर्ज करें।'), findsOneWidget);

      await enterField(tester, const Key('emailField'), 'anita@example.com');
      await tapFinder(
        tester,
        find.widgetWithText(FilledButton, 'रीसेट लिंक भेजें'),
      );
      expect(
        find.text(
          'अगर इस ईमेल से कोई खाता है, तो पासवर्ड रीसेट लिंक भेजा गया है।',
        ),
        findsOneWidget,
      );
      expect(find.byType(MainShell), findsNothing);
    });

    testWidgets('language can change while an auth screen is open', (
      WidgetTester tester,
    ) async {
      final controller = await pumpApp(tester);
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
      await tapFinder(tester, find.text('Continue with Email'));

      expect(find.text('Log in with your email'), findsOneWidget);
      expect(find.byTooltip('Show password'), findsOneWidget);

      await controller.setLocale(const Locale('hi'));
      await tester.pumpAndSettle();

      expect(find.byType(EmailLoginScreen), findsOneWidget);
      expect(find.byType(MainShell), findsNothing);
      expect(find.text('अपने ईमेल से लॉगिन करें'), findsOneWidget);
      expect(find.text('Log in with your email'), findsNothing);
      expect(find.byTooltip('पासवर्ड दिखाएं'), findsOneWidget);
      expect(find.byTooltip('Show password'), findsNothing);

      await controller.setLocale(const Locale('en'));
      await tester.pumpAndSettle();

      expect(find.byType(EmailLoginScreen), findsOneWidget);
      expect(find.text('Log in with your email'), findsOneWidget);
      expect(find.text('अपने ईमेल से लॉगिन करें'), findsNothing);
      expect(find.byTooltip('Show password'), findsOneWidget);
    });
  });

  group('Narrow phone layout', () {
    testWidgets('auth screens fit a 320dp phone in English', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, size: const Size(320, 640));
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expectNoException(tester);

      await tapFinder(
        tester,
        find.widgetWithText(OutlinedButton, 'Create Account'),
      );
      expectNoException(tester);

      await tapFinder(tester, find.text('Continue with Email'));
      expect(find.byType(EmailRegistrationScreen), findsOneWidget);
      expectNoException(tester);

      await tapFinder(
        tester,
        find.widgetWithText(FilledButton, 'Create Account'),
      );
      expect(find.text('Passwords do not match.'), findsNothing);
      expect(find.text('Please re-enter your password.'), findsOneWidget);
      expectNoException(tester);

      await tapFinder(tester, find.byType(BackButton));
      await tapFinder(tester, find.text('Continue with Mobile Number'));
      expect(find.byType(MobileEntryScreen), findsOneWidget);
      expectNoException(tester);

      await enterField(tester, const Key('fullNameField'), 'Anita Sharma');
      await enterField(tester, const Key('mobileField'), '9876543210');
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Continue'));
      expect(find.byType(OtpVerificationScreen), findsOneWidget);
      expectNoException(tester);

      await tapFinder(tester, find.widgetWithText(FilledButton, 'Verify'));
      expect(find.text('Enter the 6-digit OTP.'), findsOneWidget);
      expectNoException(tester);

      await tapFinder(tester, find.byType(BackButton));
      await tapFinder(tester, find.byType(BackButton));
      await tapFinder(tester, find.byType(BackButton));

      await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
      await tapFinder(tester, find.text('Continue with Email'));
      expect(find.byType(EmailLoginScreen), findsOneWidget);
      await tapFinder(tester, find.widgetWithText(FilledButton, 'Login'));
      expect(find.text('Please enter your email address.'), findsOneWidget);
      expectNoException(tester);

      await tapFinder(
        tester,
        find.widgetWithText(TextButton, 'Forgot password?'),
      );
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      await tapFinder(
        tester,
        find.widgetWithText(FilledButton, 'Send reset link'),
      );
      expect(find.text('Please enter your email address.'), findsOneWidget);
      expectNoException(tester);
    });

    testWidgets('auth screens fit a 320dp phone in Hindi', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, hindi: true, size: const Size(320, 640));
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expectNoException(tester);

      await tapFinder(
        tester,
        find.widgetWithText(OutlinedButton, 'खाता बनाएं'),
      );
      expectNoException(tester);

      await tapFinder(tester, find.text('ईमेल के साथ आगे बढ़ें'));
      expect(find.byType(EmailRegistrationScreen), findsOneWidget);
      await tapFinder(tester, find.widgetWithText(FilledButton, 'खाता बनाएं'));
      expect(find.text('कृपया पासवर्ड दोबारा दर्ज करें।'), findsOneWidget);
      expectNoException(tester);

      await tapFinder(tester, find.byType(BackButton));
      await tapFinder(tester, find.text('मोबाइल नंबर के साथ आगे बढ़ें'));
      expect(find.byType(MobileEntryScreen), findsOneWidget);
      await enterField(tester, const Key('fullNameField'), 'अनीता शर्मा');
      await enterField(tester, const Key('mobileField'), '9876543210');
      await tapFinder(tester, find.widgetWithText(FilledButton, 'आगे बढ़ें'));
      expect(find.byType(OtpVerificationScreen), findsOneWidget);
      expectNoException(tester);

      await tapFinder(
        tester,
        find.widgetWithText(FilledButton, 'सत्यापित करें'),
      );
      expect(find.text('6 अंकों का OTP दर्ज करें।'), findsOneWidget);
      expectNoException(tester);

      await tapFinder(tester, find.byType(BackButton));
      await tapFinder(tester, find.byType(BackButton));
      await tapFinder(tester, find.byType(BackButton));

      await tapFinder(tester, find.widgetWithText(FilledButton, 'लॉगिन'));
      await tapFinder(tester, find.text('ईमेल के साथ आगे बढ़ें'));
      expect(find.byType(EmailLoginScreen), findsOneWidget);
      await tapFinder(
        tester,
        find.widgetWithText(TextButton, 'पासवर्ड भूल गए?'),
      );
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      await tapFinder(
        tester,
        find.widgetWithText(FilledButton, 'रीसेट लिंक भेजें'),
      );
      expect(find.text('कृपया अपना ईमेल पता दर्ज करें।'), findsOneWidget);
      expectNoException(tester);
    });
  });
}

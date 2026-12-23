import 'dart:convert';
import 'dart:io';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _readArb(String path) {
  return jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
}

Set<String> _messageKeys(Map<String, dynamic> arb) {
  return arb.keys.where((String key) => !key.startsWith('@')).toSet();
}

void main() {
  group('Generated localizations', () {
    test('English translations load correctly', () async {
      final AppLocalizations en = await AppLocalizations.delegate.load(
        const Locale('en'),
      );

      expect(en.localeName, 'en');
      expect(en.appTitle, 'Dharampal Care');
      expect(en.homeTagline, 'Your hospital, here for you.');
      expect(en.homeComingSoonMessage, 'Patient services are coming soon.');
      expect(
        en.homeServiceUnavailableMessage,
        'This service will be available soon.',
      );
      expect(en.homeContinueButton, 'Continue');
      expect(en.languageSelectorLabel, 'Choose language');
      expect(en.languageEnglish, 'English');
      expect(en.languageHindi, 'हिंदी');
      expect(en.navHome, 'Home');
      expect(en.navQueue, 'My Queue');
      expect(en.navAppointments, 'Appointments');
      expect(en.navRecords, 'Records');
      expect(en.navProfile, 'Profile');
      expect(en.queueTitle, 'My Queue');
      expect(
        en.queuePlaceholder,
        'Your queue number and status will appear here.',
      );
      expect(en.appointmentsTitle, 'Appointments');
      expect(en.appointmentsPlaceholder, 'Your appointments will appear here.');
      expect(en.recordsTitle, 'Records');
      expect(en.recordsPlaceholder, 'Your medical records will appear here.');
      expect(en.profileTitle, 'Profile');
      expect(en.profilePlaceholder, 'Your profile details will appear here.');
      expect(en.welcomeTitle, 'Welcome to Dharampal Care');
      expect(
        en.welcomeDescription,
        'Book appointments, check your place in the queue and keep your '
        'hospital records safe — all in one app.',
      );
      expect(en.loginAction, 'Login');
      expect(en.createAccountAction, 'Create Account');
      expect(en.showPasswordTooltip, 'Show password');
      expect(en.hidePasswordTooltip, 'Hide password');
      expect(
        en.authNotConnectedMessage,
        'This is only a preview. Login and account creation will be connected '
        'in a later milestone.',
      );
      expect(en.continueWithMobile, 'Continue with Mobile Number');
      expect(en.continueWithEmail, 'Continue with Email');
      expect(en.fullNameRequired, 'Please enter your full name.');
      expect(en.mobileNumberRequired, 'Please enter your mobile number.');
      expect(en.mobileNumberInvalid, 'Enter a valid 10-digit mobile number.');
      expect(en.emailRequired, 'Please enter your email address.');
      expect(en.emailInvalid, 'Enter a valid email address.');
      expect(en.passwordRequired, 'Please enter your password.');
      expect(en.passwordTooShort, 'Password must be at least 8 characters.');
      expect(en.confirmPasswordRequired, 'Please re-enter your password.');
      expect(en.passwordMismatch, 'Passwords do not match.');
      expect(
        en.otpSubtitle('98765 43210'),
        'Enter the 6-digit code for +91 98765 43210.',
      );
      expect(en.otpRequired, 'Enter the 6-digit OTP.');
      expect(en.otpResend, 'Resend OTP');
      expect(
        en.otpResendUnavailable,
        'Sending OTP is not available yet. No OTP has been sent.',
      );
      expect(en.otpVerifyAction, 'Verify');
      expect(
        en.otpNotConnectedNotice,
        'OTP verification is not available yet. No OTP has been sent. Mobile '
        'login will be connected in a later milestone.',
      );
      expect(en.forgotPasswordTitle, 'Forgot password?');
      expect(en.sendResetLinkAction, 'Send reset link');
      expect(
        en.passwordResetNotConnectedMessage,
        'Password reset is not available yet. No email has been sent.',
      );
    });

    test('Hindi translations load correctly', () async {
      final AppLocalizations hi = await AppLocalizations.delegate.load(
        const Locale('hi'),
      );

      expect(hi.localeName, 'hi');
      expect(hi.appTitle, 'धरमपाल केयर');
      expect(hi.homeTagline, 'आपका अस्पताल, हमेशा आपके साथ।');
      expect(
        hi.homeComingSoonMessage,
        'मरीज़ों के लिए सेवाएँ जल्द शुरू होंगी।',
      );
      expect(hi.homeServiceUnavailableMessage, 'यह सेवा जल्द उपलब्ध होगी।');
      expect(hi.homeContinueButton, 'आगे बढ़ें');
      expect(hi.languageSelectorLabel, 'भाषा चुनें');
      expect(hi.languageEnglish, 'English');
      expect(hi.languageHindi, 'हिंदी');
      expect(hi.navHome, 'होम');
      expect(hi.navQueue, 'मेरी कतार');
      expect(hi.navAppointments, 'अपॉइंटमेंट');
      expect(hi.navRecords, 'रिकॉर्ड');
      expect(hi.navProfile, 'प्रोफ़ाइल');
      expect(hi.queueTitle, 'मेरी कतार');
      expect(hi.queuePlaceholder, 'आपकी कतार की जानकारी यहाँ दिखाई देगी।');
      expect(hi.appointmentsTitle, 'अपॉइंटमेंट');
      expect(hi.appointmentsPlaceholder, 'आपके अपॉइंटमेंट यहाँ दिखाई देंगे।');
      expect(hi.recordsTitle, 'रिकॉर्ड');
      expect(hi.recordsPlaceholder, 'आपके रिकॉर्ड यहाँ दिखाई देंगे।');
      expect(hi.profileTitle, 'प्रोफ़ाइल');
      expect(
        hi.profilePlaceholder,
        'आपकी प्रोफ़ाइल की जानकारी यहाँ दिखाई देगी।',
      );
      expect(hi.welcomeTitle, 'धरमपाल केयर में आपका स्वागत है');
      expect(hi.loginAction, 'लॉगिन');
      expect(hi.createAccountAction, 'खाता बनाएं');
      expect(hi.showPasswordTooltip, 'पासवर्ड दिखाएं');
      expect(hi.hidePasswordTooltip, 'पासवर्ड छिपाएं');
      expect(
        hi.authNotConnectedMessage,
        'यह केवल एक पूर्वावलोकन है। लॉगिन और खाता बनाना अगले चरण में जोड़ा जाएगा।',
      );
      expect(hi.continueWithMobile, 'मोबाइल नंबर के साथ आगे बढ़ें');
      expect(hi.continueWithEmail, 'ईमेल के साथ आगे बढ़ें');
      expect(hi.mobileNumberInvalid, 'सही 10 अंकों का मोबाइल नंबर दर्ज करें।');
      expect(hi.passwordTooShort, 'पासवर्ड कम से कम 8 अक्षरों का होना चाहिए।');
      expect(hi.passwordMismatch, 'दोनों पासवर्ड एक जैसे नहीं हैं।');
      expect(
        hi.otpSubtitle('98765 43210'),
        '+91 98765 43210 के लिए 6 अंकों का कोड दर्ज करें।',
      );
      expect(hi.otpResend, 'OTP दोबारा भेजें');
      expect(
        hi.passwordResetNotConnectedMessage,
        'पासवर्ड रीसेट अभी उपलब्ध नहीं है। कोई ईमेल नहीं भेजा गया है।',
      );
    });

    test('delegate supports only English and Hindi', () {
      expect(AppLocalizations.delegate.isSupported(const Locale('en')), isTrue);
      expect(AppLocalizations.delegate.isSupported(const Locale('hi')), isTrue);
      expect(
        AppLocalizations.delegate.isSupported(const Locale('fr')),
        isFalse,
      );
      expect(AppLocalizations.supportedLocales, <Locale>[
        const Locale('en'),
        const Locale('hi'),
      ]);
    });
  });

  group('ARB resources', () {
    test('English and Hindi files define the same messages', () {
      final Map<String, dynamic> en = _readArb('lib/l10n/app_en.arb');
      final Map<String, dynamic> hi = _readArb('lib/l10n/app_hi.arb');

      expect(en['@@locale'], 'en');
      expect(hi['@@locale'], 'hi');
      expect(_messageKeys(en), isNotEmpty);
      expect(_messageKeys(hi), _messageKeys(en));
    });

    test('every message has a non-empty translation in both languages', () {
      final Map<String, dynamic> en = _readArb('lib/l10n/app_en.arb');
      final Map<String, dynamic> hi = _readArb('lib/l10n/app_hi.arb');

      for (final String key in _messageKeys(en)) {
        expect(en[key], isA<String>(), reason: 'en "$key" should be a string');
        expect(hi[key], isA<String>(), reason: 'hi "$key" should be a string');
        expect(
          (en[key] as String).trim(),
          isNotEmpty,
          reason: 'en "$key" should not be empty',
        );
        expect(
          (hi[key] as String).trim(),
          isNotEmpty,
          reason: 'hi "$key" should not be empty',
        );
      }
    });

    test('English template messages include translator descriptions', () {
      final Map<String, dynamic> en = _readArb('lib/l10n/app_en.arb');

      for (final String key in _messageKeys(en)) {
        final Object? metadata = en['@$key'];
        expect(metadata, isA<Map<String, dynamic>>(), reason: key);
        expect(
          (metadata as Map<String, dynamic>)['description'],
          isA<String>(),
          reason: 'Missing description for "$key"',
        );
      }
    });
  });
}

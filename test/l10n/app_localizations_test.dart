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
      expect(en.homeGreeting('Anita Sharma'), 'Hello, Anita Sharma');
      expect(en.homeGreetingFallback, 'Welcome');
      expect(en.homeGreetingSubtitle, 'Welcome back to Dharampal Care.');
      expect(en.homeQuickActionsHeading, 'Quick actions');
      expect(en.homeUpcomingAppointmentHeading, 'Upcoming appointment');
      expect(en.homeNoUpcomingAppointmentTitle, 'No upcoming appointment');
      expect(
        en.homeNoUpcomingAppointmentMessage,
        'When you book an appointment, your next visit will appear here.',
      );
      expect(en.homeViewAllAppointmentsAction, 'View all appointments');
      expect(en.homeSeeAllDoctorsAction, 'View all doctors');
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
      expect(en.queueHeading, 'Your live queue');
      expect(
        en.queueSubtitle,
        'Track your token, position and estimated wait.',
      );
      expect(en.queueLoadingMessage, 'Loading your queue status...');
      expect(en.queueEmptyTitle, 'No active queue');
      expect(
        en.queueEmptyMessage,
        'You do not have an active queue token right now. When hospital staff '
        'add you to a queue, your token will appear here.',
      );
      expect(en.queueRefreshAction, 'Refresh queue');
      expect(en.queueErrorTitle, "We couldn't load your queue");
      expect(
        en.queueErrorBackendNotConfigured,
        'The queue service is not connected yet. Please try again later or '
        'contact the hospital.',
      );
      expect(
        en.queueErrorNetwork,
        "We couldn't reach the hospital service. Check your internet "
        'connection and try again.',
      );
      expect(
        en.queueErrorValidation,
        'The hospital service could not complete the queue request. Please try '
        'again.',
      );
      expect(
        en.queueErrorForbidden,
        'You do not have access to this queue entry.',
      );
      expect(
        en.queueErrorProfileNotFound,
        "We couldn't find your patient profile. Please sign out and sign in "
        'again.',
      );
      expect(
        en.queueErrorNotFound,
        'This queue entry could not be found. Refresh to see your latest queue '
        'status.',
      );
      expect(
        en.queueErrorServer,
        'The hospital service is having trouble right now. Please try again in '
        'a moment.',
      );
      expect(
        en.queueErrorInvalidResponse,
        'The hospital service returned an unexpected response. Please try '
        'again or contact the hospital.',
      );
      expect(
        en.queueErrorUnknown,
        'Something went wrong while loading your queue. Please try again.',
      );
      expect(en.queueTokenValue(5), 'Token 5');
      expect(en.queuePositionLabel, 'Queue position');
      expect(en.queuePositionValue(3), 'Position 3');
      expect(en.queuePositionUnavailable, 'Position not available right now.');
      expect(en.queueEstimatedWaitLabel, 'Estimated waiting time');
      expect(en.queueEstimatedWaitValue(20), '20 min');
      expect(en.queuePriorityLabel, 'Priority');
      expect(en.queuePriorityNormal, 'Normal');
      expect(en.queuePriorityEmergency, 'Emergency');
      expect(en.queueDateLabel, 'Queue date');
      expect(en.queueStatusWaiting, 'Waiting');
      expect(en.queueStatusCalled, 'Called');
      expect(en.queueStatusServing, 'Now serving');
      expect(en.queueStatusCompleted, 'Completed');
      expect(en.queueStatusSkipped, 'Skipped');
      expect(en.queueStatusCancelled, 'Cancelled');
      expect(en.queueRecentStatusHeading, 'Recent queue status');
      expect(
        en.queueTerminalCompletedMessage,
        'Your visit for this token is complete.',
      );
      expect(
        en.queueTerminalSkippedMessage,
        'This token was skipped in the queue.',
      );
      expect(
        en.queueTerminalCancelledMessage,
        'This queue token was cancelled.',
      );
      expect(en.appointmentsTitle, 'Appointments');
      expect(en.appointmentsPlaceholder, 'Your appointments will appear here.');
      expect(en.recordsTitle, 'Records');
      expect(en.recordsPlaceholder, 'Your medical records will appear here.');
      expect(en.profileTitle, 'Profile');
      expect(en.profileDetailsHeading, 'Patient details');
      expect(en.profileCreationTitle, 'Create your profile');
      expect(en.profileDateOfBirthLabel, 'Date of birth');
      expect(en.profileGenderMale, 'Male');
      expect(en.profileGenderFemale, 'Female');
      expect(en.profileGenderOther, 'Other');
      expect(
        en.profileFullNameInvalid,
        'Enter your full name (2–100 characters).',
      );
      expect(
        en.profileDateOfBirthRequired,
        'Please select your date of birth.',
      );
      expect(en.profileGenderRequired, 'Please select your gender.');
      expect(en.profileCreateAction, 'Create profile');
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
      expect(en.sessionLoadingMessage, 'Checking your session...');
      expect(
        en.sessionExpiredNotice,
        'Your session has expired or is no longer valid. Please log in again.',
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
      expect(en.otpResendCooldown(30), 'Resend OTP in 30s');
      expect(
        en.otpResentMessage('98765 43210'),
        'A new OTP has been sent to +91 98765 43210.',
      );
      expect(en.otpVerifyAction, 'Verify');
      expect(en.forgotPasswordTitle, 'Forgot password?');
      expect(en.sendResetLinkAction, 'Send reset link');
      expect(
        en.passwordResetSentMessage,
        'If an account exists for that email, a password reset link has been '
        'sent.',
      );
      expect(en.profileLoadingMessage, 'Loading your patient profile...');
      expect(en.profileErrorTitle, "We couldn't load your profile");
      expect(
        en.profileErrorBackendNotConfigured,
        'The hospital patient profile service is not connected yet. Login '
        'cannot be completed until the hospital backend is configured.',
      );
      expect(en.retryAction, 'Try again');
      expect(en.signOutAction, 'Sign out');
      expect(en.loginMethodsHeading, 'Login methods');
      expect(
        en.linkedEmailValue('anita@example.com'),
        'Linked: anita@example.com',
      );
      expect(en.linkedPhoneValue('98765 43210'), 'Linked: +91 98765 43210');
      expect(en.linkEmailAction, 'Link email');
      expect(en.linkMobileAction, 'Send OTP');
      expect(
        en.linkEmailSuccessMessage,
        'Email and password linked to your account.',
      );
      expect(
        en.linkMobileSuccessMessage,
        'Mobile number linked to your account.',
      );
      expect(
        en.bothMethodsLinkedMessage,
        'Both login methods are linked to the same patient account.',
      );
      expect(
        en.authErrorInvalidCredentials,
        'The email or password is incorrect.',
      );
      expect(
        en.authErrorCredentialInUse,
        'This email or mobile number is already used by another account. For '
        'your safety, accounts are not merged automatically. Log in to that '
        'account separately.',
      );
      expect(
        en.authErrorConfigurationMissing,
        'Firebase authentication is not configured in this build yet. Add the '
        'Firebase project configuration to enable login.',
      );
      expect(en.doctorsHeading, 'Doctors');
      expect(
        en.doctorsSubtitle,
        'Active doctors available at Dharampal Hospital.',
      );
      expect(en.doctorsLoadingMessage, 'Loading doctors...');
      expect(en.doctorsEmptyTitle, 'No doctors available');
      expect(
        en.doctorsEmptyMessage,
        'Active doctors will appear here when available.',
      );
      expect(en.doctorsErrorTitle, "We couldn't load doctors");
      expect(en.doctorDetailTitle, 'Doctor details');
      expect(en.doctorDetailLoadingMessage, 'Loading doctor details...');
      expect(en.doctorDetailErrorTitle, "We couldn't load doctor details");
      expect(en.doctorNotFoundTitle, 'Doctor not found');
      expect(
        en.doctorNotFoundMessage,
        'This doctor is no longer available. Go back to see the current list '
        'of doctors.',
      );
      expect(en.doctorSpecializationLabel, 'Specialization');
      expect(en.doctorConsultationDurationLabel, 'Consultation duration');
      expect(en.doctorConsultationDurationValue(20), '20 minutes');
      expect(en.doctorAvailabilityLabel, 'Availability');
      expect(en.doctorAvailabilityActive, 'Active');
      expect(en.doctorAvailabilityInactive, 'Inactive');
      expect(
        en.doctorErrorBackendNotConfigured,
        'The doctor directory is not connected yet. Please try again later or '
        'contact the hospital.',
      );
      expect(
        en.doctorErrorNetwork,
        "We couldn't reach the hospital service. Check your internet "
        'connection and try again.',
      );
      expect(
        en.doctorErrorValidation,
        'The hospital service could not accept the doctor request. Please try '
        'again.',
      );
      expect(
        en.doctorErrorServer,
        'The hospital service is having trouble right now. Please try again '
        'in a moment.',
      );
      expect(
        en.doctorErrorInvalidResponse,
        'The hospital service returned an unexpected response. Please try '
        'again or contact the hospital.',
      );
      expect(
        en.doctorErrorUnknown,
        'Something went wrong while loading doctors. Please try again.',
      );
      expect(en.backAction, 'Back');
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
      expect(hi.homeGreeting('Anita Sharma'), 'नमस्ते, Anita Sharma');
      expect(hi.homeGreetingFallback, 'स्वागत है');
      expect(hi.homeGreetingSubtitle, 'धरमपाल केयर में आपका फिर से स्वागत है।');
      expect(hi.homeQuickActionsHeading, 'त्वरित कार्य');
      expect(hi.homeUpcomingAppointmentHeading, 'आगामी अपॉइंटमेंट');
      expect(hi.homeNoUpcomingAppointmentTitle, 'कोई आगामी अपॉइंटमेंट नहीं');
      expect(
        hi.homeNoUpcomingAppointmentMessage,
        'जब आप अपॉइंटमेंट बुक करेंगे, तो आपकी अगली विज़िट यहाँ दिखाई देगी।',
      );
      expect(hi.homeViewAllAppointmentsAction, 'सभी अपॉइंटमेंट देखें');
      expect(hi.homeSeeAllDoctorsAction, 'सभी डॉक्टर देखें');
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
      expect(hi.queueHeading, 'आपकी लाइव कतार');
      expect(
        hi.queueSubtitle,
        'अपना टोकन, कतार में स्थान और अनुमानित प्रतीक्षा समय देखें।',
      );
      expect(hi.queueLoadingMessage, 'आपकी कतार की स्थिति लोड हो रही है...');
      expect(hi.queueEmptyTitle, 'कोई सक्रिय कतार नहीं');
      expect(
        hi.queueEmptyMessage,
        'अभी आपका कोई सक्रिय क्यू टोकन नहीं है। जब अस्पताल का स्टाफ आपको '
        'कतार में जोड़ेगा, तो आपका टोकन यहाँ दिखाई देगा।',
      );
      expect(hi.queueRefreshAction, 'कतार रीफ़्रेश करें');
      expect(hi.queueErrorTitle, 'हम आपकी कतार लोड नहीं कर सके');
      expect(
        hi.queueErrorBackendNotConfigured,
        'कतार सेवा अभी जुड़ी नहीं है। कृपया बाद में फिर कोशिश करें या अस्पताल '
        'से संपर्क करें।',
      );
      expect(
        hi.queueErrorNetwork,
        'अस्पताल सेवा से संपर्क नहीं हो सका। अपना इंटरनेट कनेक्शन जाँचें और '
        'फिर कोशिश करें।',
      );
      expect(
        hi.queueErrorValidation,
        'अस्पताल सेवा कतार अनुरोध पूरा नहीं कर सकी। कृपया फिर कोशिश करें।',
      );
      expect(
        hi.queueErrorForbidden,
        'आपको इस कतार प्रविष्टि का एक्सेस नहीं है।',
      );
      expect(
        hi.queueErrorProfileNotFound,
        'हमें आपकी मरीज़ प्रोफ़ाइल नहीं मिली। कृपया साइन आउट करके फिर से '
        'लॉगिन करें।',
      );
      expect(
        hi.queueErrorNotFound,
        'यह कतार प्रविष्टि नहीं मिली। अपनी नवीनतम कतार स्थिति देखने के लिए '
        'रीफ़्रेश करें।',
      );
      expect(
        hi.queueErrorServer,
        'अस्पताल सेवा में अभी समस्या है। कृपया थोड़ी देर बाद फिर कोशिश करें।',
      );
      expect(
        hi.queueErrorInvalidResponse,
        'अस्पताल सेवा से अनपेक्षित जवाब मिला। कृपया फिर कोशिश करें या '
        'अस्पताल से संपर्क करें।',
      );
      expect(
        hi.queueErrorUnknown,
        'कतार लोड करते समय कुछ गलत हुआ। कृपया फिर कोशिश करें।',
      );
      expect(hi.queueTokenValue(5), 'टोकन 5');
      expect(hi.queuePositionLabel, 'कतार में स्थान');
      expect(hi.queuePositionValue(3), 'स्थान 3');
      expect(hi.queuePositionUnavailable, 'स्थान अभी उपलब्ध नहीं है।');
      expect(hi.queueEstimatedWaitLabel, 'अनुमानित प्रतीक्षा समय');
      expect(hi.queueEstimatedWaitValue(20), '20 मिनट');
      expect(hi.queuePriorityLabel, 'प्राथमिकता');
      expect(hi.queuePriorityNormal, 'सामान्य');
      expect(hi.queuePriorityEmergency, 'आपातकाल');
      expect(hi.queueDateLabel, 'कतार की तारीख');
      expect(hi.queueStatusWaiting, 'प्रतीक्षा में');
      expect(hi.queueStatusCalled, 'बुलाया गया');
      expect(hi.queueStatusServing, 'अभी सेवा में');
      expect(hi.queueStatusCompleted, 'पूरा हुआ');
      expect(hi.queueStatusSkipped, 'छोड़ दिया गया');
      expect(hi.queueStatusCancelled, 'रद्द किया गया');
      expect(hi.queueRecentStatusHeading, 'हाल की कतार स्थिति');
      expect(
        hi.queueTerminalCompletedMessage,
        'इस टोकन के लिए आपकी विज़िट पूरी हो गई है।',
      );
      expect(hi.queueTerminalSkippedMessage, 'कतार में यह टोकन छोड़ दिया गया।');
      expect(
        hi.queueTerminalCancelledMessage,
        'यह कतार टोकन रद्द कर दिया गया।',
      );
      expect(hi.appointmentsTitle, 'अपॉइंटमेंट');
      expect(hi.appointmentsPlaceholder, 'आपके अपॉइंटमेंट यहाँ दिखाई देंगे।');
      expect(hi.recordsTitle, 'रिकॉर्ड');
      expect(hi.recordsPlaceholder, 'आपके रिकॉर्ड यहाँ दिखाई देंगे।');
      expect(hi.profileTitle, 'प्रोफ़ाइल');
      expect(hi.profileDetailsHeading, 'मरीज़ की जानकारी');
      expect(hi.profileCreationTitle, 'अपनी प्रोफ़ाइल बनाएं');
      expect(hi.profileDateOfBirthLabel, 'जन्म तिथि');
      expect(hi.profileGenderFemale, 'महिला');
      expect(hi.profileCreateAction, 'प्रोफ़ाइल बनाएं');
      expect(hi.welcomeTitle, 'धरमपाल केयर में आपका स्वागत है');
      expect(hi.loginAction, 'लॉगिन');
      expect(hi.createAccountAction, 'खाता बनाएं');
      expect(hi.showPasswordTooltip, 'पासवर्ड दिखाएं');
      expect(hi.hidePasswordTooltip, 'पासवर्ड छिपाएं');
      expect(hi.sessionLoadingMessage, 'आपका सत्र जाँचा जा रहा है...');
      expect(
        hi.sessionExpiredNotice,
        'आपका सत्र समाप्त हो गया है या अब मान्य नहीं है। कृपया फिर से लॉगिन करें।',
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
      expect(hi.otpResendCooldown(30), 'OTP दोबारा भेजें (30 सेकंड में)');
      expect(
        hi.otpResentMessage('98765 43210'),
        '+91 98765 43210 पर नया OTP भेजा गया है।',
      );
      expect(
        hi.passwordResetSentMessage,
        'अगर इस ईमेल से कोई खाता है, तो पासवर्ड रीसेट लिंक भेजा गया है।',
      );
      expect(
        hi.profileErrorBackendNotConfigured,
        'अस्पताल की मरीज़ प्रोफ़ाइल सेवा अभी जुड़ी नहीं है। अस्पताल बैकएंड '
        'कॉन्फ़िगर होने तक लॉगिन पूरा नहीं हो सकता।',
      );
      expect(hi.signOutAction, 'साइन आउट करें');
      expect(hi.loginMethodsHeading, 'लॉगिन के तरीके');
      expect(hi.linkEmailAction, 'ईमेल जोड़ें');
      expect(hi.linkMobileAction, 'OTP भेजें');
      expect(
        hi.linkEmailSuccessMessage,
        'ईमेल और पासवर्ड आपके खाते में जोड़ दिए गए हैं।',
      );
      expect(
        hi.linkMobileSuccessMessage,
        'मोबाइल नंबर आपके खाते में जोड़ दिया गया है।',
      );
      expect(
        hi.authErrorCredentialInUse,
        'यह ईमेल या मोबाइल नंबर किसी दूसरे खाते में पहले से इस्तेमाल हो रहा है। '
        'आपकी सुरक्षा के लिए खाते अपने आप नहीं जोड़े जाते। उस खाते में अलग से '
        'लॉगिन करें।',
      );
      expect(hi.doctorsHeading, 'डॉक्टर');
      expect(hi.doctorsSubtitle, 'धरमपाल अस्पताल में उपलब्ध सक्रिय डॉक्टर।');
      expect(hi.doctorsLoadingMessage, 'डॉक्टर लोड हो रहे हैं...');
      expect(hi.doctorsEmptyTitle, 'कोई डॉक्टर उपलब्ध नहीं है');
      expect(
        hi.doctorsEmptyMessage,
        'उपलब्ध होने पर सक्रिय डॉक्टर यहाँ दिखाई देंगे।',
      );
      expect(hi.doctorsErrorTitle, 'हम डॉक्टर लोड नहीं कर सके');
      expect(hi.doctorDetailTitle, 'डॉक्टर की जानकारी');
      expect(
        hi.doctorDetailLoadingMessage,
        'डॉक्टर की जानकारी लोड हो रही है...',
      );
      expect(hi.doctorDetailErrorTitle, 'हम डॉक्टर की जानकारी लोड नहीं कर सके');
      expect(hi.doctorNotFoundTitle, 'डॉक्टर नहीं मिला');
      expect(
        hi.doctorNotFoundMessage,
        'यह डॉक्टर अब उपलब्ध नहीं है। डॉक्टरों की मौजूदा सूची देखने के लिए '
        'वापस जाएं।',
      );
      expect(hi.doctorSpecializationLabel, 'विशेषज्ञता');
      expect(hi.doctorConsultationDurationLabel, 'परामर्श अवधि');
      expect(hi.doctorConsultationDurationValue(20), '20 मिनट');
      expect(hi.doctorAvailabilityLabel, 'उपलब्धता');
      expect(hi.doctorAvailabilityActive, 'सक्रिय');
      expect(hi.doctorAvailabilityInactive, 'निष्क्रिय');
      expect(
        hi.doctorErrorBackendNotConfigured,
        'डॉक्टर सूची सेवा अभी जुड़ी नहीं है। कृपया बाद में फिर कोशिश करें या '
        'अस्पताल से संपर्क करें।',
      );
      expect(
        hi.doctorErrorNetwork,
        'अस्पताल सेवा से संपर्क नहीं हो सका। अपना इंटरनेट कनेक्शन जाँचें और फिर '
        'कोशिश करें।',
      );
      expect(
        hi.doctorErrorServer,
        'अस्पताल सेवा में अभी समस्या है। कृपया थोड़ी देर बाद फिर कोशिश करें।',
      );
      expect(hi.backAction, 'वापस जाएं');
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

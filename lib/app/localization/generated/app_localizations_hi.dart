// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'धरमपाल केयर';

  @override
  String get homeTagline => 'आपका अस्पताल, हमेशा आपके साथ।';

  @override
  String get homeComingSoonMessage => 'मरीज़ों के लिए सेवाएँ जल्द शुरू होंगी।';

  @override
  String get homeServiceUnavailableMessage => 'यह सेवा जल्द उपलब्ध होगी।';

  @override
  String get homeContinueButton => 'आगे बढ़ें';

  @override
  String homeGreeting(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get homeGreetingFallback => 'स्वागत है';

  @override
  String get homeGreetingSubtitle => 'धरमपाल केयर में आपका फिर से स्वागत है।';

  @override
  String get homeQuickActionsHeading => 'त्वरित कार्य';

  @override
  String get homeUpcomingAppointmentHeading => 'आगामी अपॉइंटमेंट';

  @override
  String get homeNoUpcomingAppointmentTitle => 'कोई आगामी अपॉइंटमेंट नहीं';

  @override
  String get homeNoUpcomingAppointmentMessage =>
      'जब आप अपॉइंटमेंट बुक करेंगे, तो आपकी अगली विज़िट यहाँ दिखाई देगी।';

  @override
  String get homeViewAllAppointmentsAction => 'सभी अपॉइंटमेंट देखें';

  @override
  String get homeSeeAllDoctorsAction => 'सभी डॉक्टर देखें';

  @override
  String get languageSelectorLabel => 'भाषा चुनें';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get navHome => 'होम';

  @override
  String get navQueue => 'मेरी कतार';

  @override
  String get navAppointments => 'अपॉइंटमेंट';

  @override
  String get navRecords => 'रिकॉर्ड';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get queueTitle => 'मेरी कतार';

  @override
  String get queuePlaceholder => 'आपकी कतार की जानकारी यहाँ दिखाई देगी।';

  @override
  String get queueHeading => 'आपकी लाइव कतार';

  @override
  String get queueSubtitle =>
      'अपना टोकन, कतार में स्थान और अनुमानित प्रतीक्षा समय देखें।';

  @override
  String get queueLoadingMessage => 'आपकी कतार की स्थिति लोड हो रही है...';

  @override
  String get queueEmptyTitle => 'कोई सक्रिय कतार नहीं';

  @override
  String get queueEmptyMessage =>
      'अभी आपका कोई सक्रिय क्यू टोकन नहीं है। जब अस्पताल का स्टाफ आपको कतार में जोड़ेगा, तो आपका टोकन यहाँ दिखाई देगा।';

  @override
  String get queueRefreshAction => 'कतार रीफ़्रेश करें';

  @override
  String get queueErrorTitle => 'हम आपकी कतार लोड नहीं कर सके';

  @override
  String get queueErrorBackendNotConfigured =>
      'कतार सेवा अभी जुड़ी नहीं है। कृपया बाद में फिर कोशिश करें या अस्पताल से संपर्क करें।';

  @override
  String get queueErrorNetwork =>
      'अस्पताल सेवा से संपर्क नहीं हो सका। अपना इंटरनेट कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get queueErrorValidation =>
      'अस्पताल सेवा कतार अनुरोध पूरा नहीं कर सकी। कृपया फिर कोशिश करें।';

  @override
  String get queueErrorForbidden => 'आपको इस कतार प्रविष्टि का एक्सेस नहीं है।';

  @override
  String get queueErrorProfileNotFound =>
      'हमें आपकी मरीज़ प्रोफ़ाइल नहीं मिली। कृपया साइन आउट करके फिर से लॉगिन करें।';

  @override
  String get queueErrorNotFound =>
      'यह कतार प्रविष्टि नहीं मिली। अपनी नवीनतम कतार स्थिति देखने के लिए रीफ़्रेश करें।';

  @override
  String get queueErrorServer =>
      'अस्पताल सेवा में अभी समस्या है। कृपया थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String get queueErrorInvalidResponse =>
      'अस्पताल सेवा से अनपेक्षित जवाब मिला। कृपया फिर कोशिश करें या अस्पताल से संपर्क करें।';

  @override
  String get queueErrorUnknown =>
      'कतार लोड करते समय कुछ गलत हुआ। कृपया फिर कोशिश करें।';

  @override
  String queueTokenValue(int number) {
    return 'टोकन $number';
  }

  @override
  String get queuePositionLabel => 'कतार में स्थान';

  @override
  String queuePositionValue(int position) {
    return 'स्थान $position';
  }

  @override
  String get queuePositionUnavailable => 'स्थान अभी उपलब्ध नहीं है।';

  @override
  String get queueEstimatedWaitLabel => 'अनुमानित प्रतीक्षा समय';

  @override
  String queueEstimatedWaitValue(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get queuePriorityLabel => 'प्राथमिकता';

  @override
  String get queuePriorityNormal => 'सामान्य';

  @override
  String get queuePriorityEmergency => 'आपातकाल';

  @override
  String get queueDateLabel => 'कतार की तारीख';

  @override
  String get queueStatusWaiting => 'प्रतीक्षा में';

  @override
  String get queueStatusCalled => 'बुलाया गया';

  @override
  String get queueStatusServing => 'अभी सेवा में';

  @override
  String get queueStatusCompleted => 'पूरा हुआ';

  @override
  String get queueStatusSkipped => 'छोड़ दिया गया';

  @override
  String get queueStatusCancelled => 'रद्द किया गया';

  @override
  String get queueRecentStatusHeading => 'हाल की कतार स्थिति';

  @override
  String get queueTerminalCompletedMessage =>
      'इस टोकन के लिए आपकी विज़िट पूरी हो गई है।';

  @override
  String get queueTerminalSkippedMessage => 'कतार में यह टोकन छोड़ दिया गया।';

  @override
  String get queueTerminalCancelledMessage => 'यह कतार टोकन रद्द कर दिया गया।';

  @override
  String get appointmentsTitle => 'अपॉइंटमेंट';

  @override
  String get appointmentsPlaceholder => 'आपके अपॉइंटमेंट यहाँ दिखाई देंगे।';

  @override
  String get recordsTitle => 'रिकॉर्ड';

  @override
  String get recordsPlaceholder => 'आपके रिकॉर्ड यहाँ दिखाई देंगे।';

  @override
  String get profileTitle => 'प्रोफ़ाइल';

  @override
  String get profileDetailsHeading => 'मरीज़ की जानकारी';

  @override
  String get profileCreationTitle => 'अपनी प्रोफ़ाइल बनाएं';

  @override
  String get profileCreationSubtitle =>
      'धरमपाल अस्पताल में अपनी मरीज़ प्रोफ़ाइल बनाने के लिए अपनी जानकारी जोड़ें।';

  @override
  String get profileFullNameInvalid => 'अपना पूरा नाम दर्ज करें (2–100 अक्षर)।';

  @override
  String get profileDateOfBirthLabel => 'जन्म तिथि';

  @override
  String get profileDateOfBirthHint => 'अपनी जन्म तिथि चुनें';

  @override
  String get profileDateOfBirthRequired => 'कृपया अपनी जन्म तिथि चुनें।';

  @override
  String get profileGenderLabel => 'लिंग';

  @override
  String get profileGenderMale => 'पुरुष';

  @override
  String get profileGenderFemale => 'महिला';

  @override
  String get profileGenderOther => 'अन्य';

  @override
  String get profileGenderRequired => 'कृपया अपना लिंग चुनें।';

  @override
  String get profileCreateAction => 'प्रोफ़ाइल बनाएं';

  @override
  String get welcomeTitle => 'धरमपाल केयर में आपका स्वागत है';

  @override
  String get welcomeDescription =>
      'अपॉइंटमेंट बुक करें, कतार में अपनी बारी देखें और अस्पताल के रिकॉर्ड एक ही ऐप में सुरक्षित रखें।';

  @override
  String get loginAction => 'लॉगिन';

  @override
  String get createAccountAction => 'खाता बनाएं';

  @override
  String get continueAction => 'आगे बढ़ें';

  @override
  String get showPasswordTooltip => 'पासवर्ड दिखाएं';

  @override
  String get hidePasswordTooltip => 'पासवर्ड छिपाएं';

  @override
  String get authMethodLoginHeading => 'आप किस तरह लॉगिन करना चाहेंगे?';

  @override
  String get authMethodRegisterHeading => 'आप किस तरह खाता बनाना चाहेंगे?';

  @override
  String get continueWithMobile => 'मोबाइल नंबर के साथ आगे बढ़ें';

  @override
  String get continueWithEmail => 'ईमेल के साथ आगे बढ़ें';

  @override
  String get authMethodMobileDescription => 'मोबाइल नंबर और OTP इस्तेमाल करें';

  @override
  String get authMethodEmailDescription => 'ईमेल पता और पासवर्ड इस्तेमाल करें';

  @override
  String get newPatientPrompt => 'धरमपाल केयर पर नए हैं?';

  @override
  String get alreadyHaveAccount => 'पहले से खाता है?';

  @override
  String get fullNameLabel => 'पूरा नाम';

  @override
  String get fullNameHint => 'अपना पूरा नाम दर्ज करें';

  @override
  String get fullNameRequired => 'कृपया अपना पूरा नाम दर्ज करें।';

  @override
  String get mobileNumberLabel => 'मोबाइल नंबर';

  @override
  String get mobileNumberHint => '10 अंकों का मोबाइल नंबर';

  @override
  String get mobileNumberRequired => 'कृपया अपना मोबाइल नंबर दर्ज करें।';

  @override
  String get mobileNumberInvalid => 'सही 10 अंकों का मोबाइल नंबर दर्ज करें।';

  @override
  String get emailLabel => 'ईमेल पता';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailRequired => 'कृपया अपना ईमेल पता दर्ज करें।';

  @override
  String get emailInvalid => 'सही ईमेल पता दर्ज करें।';

  @override
  String get passwordLabel => 'पासवर्ड';

  @override
  String get passwordHint => 'अपना पासवर्ड दर्ज करें';

  @override
  String get passwordHelper => 'कम से कम 8 अक्षर';

  @override
  String get passwordRequired => 'कृपया अपना पासवर्ड दर्ज करें।';

  @override
  String get passwordTooShort => 'पासवर्ड कम से कम 8 अक्षरों का होना चाहिए।';

  @override
  String get confirmPasswordLabel => 'पासवर्ड दोबारा दर्ज करें';

  @override
  String get confirmPasswordHint => 'पासवर्ड फिर से दर्ज करें';

  @override
  String get confirmPasswordRequired => 'कृपया पासवर्ड दोबारा दर्ज करें।';

  @override
  String get passwordMismatch => 'दोनों पासवर्ड एक जैसे नहीं हैं।';

  @override
  String get mobileLoginHeading => 'अपने मोबाइल नंबर से लॉगिन करें';

  @override
  String get mobileLoginSubtitle =>
      'आगे बढ़ने के लिए अपना मोबाइल नंबर दर्ज करें।';

  @override
  String get mobileRegistrationHeading => 'अपने मोबाइल नंबर से पंजीकरण करें';

  @override
  String get mobileRegistrationSubtitle =>
      'खाता बनाने के लिए अपना नाम और मोबाइल नंबर दर्ज करें।';

  @override
  String get otpTitle => 'नंबर सत्यापित करें';

  @override
  String get otpHeading => 'अपना मोबाइल नंबर सत्यापित करें';

  @override
  String otpSubtitle(String mobileNumber) {
    return '+91 $mobileNumber के लिए 6 अंकों का कोड दर्ज करें।';
  }

  @override
  String get otpEditMobile => 'मोबाइल नंबर बदलें';

  @override
  String get otpInputLabel => '6 अंकों का OTP';

  @override
  String get otpRequired => '6 अंकों का OTP दर्ज करें।';

  @override
  String get otpResend => 'OTP दोबारा भेजें';

  @override
  String otpResendCooldown(int seconds) {
    return 'OTP दोबारा भेजें ($seconds सेकंड में)';
  }

  @override
  String otpResentMessage(String mobileNumber) {
    return '+91 $mobileNumber पर नया OTP भेजा गया है।';
  }

  @override
  String get otpVerifyAction => 'सत्यापित करें';

  @override
  String get emailLoginHeading => 'अपने ईमेल से लॉगिन करें';

  @override
  String get emailLoginSubtitle =>
      'लॉगिन करने के लिए अपना ईमेल और पासवर्ड दर्ज करें।';

  @override
  String get forgotPasswordLink => 'पासवर्ड भूल गए?';

  @override
  String get emailRegistrationHeading => 'अपने ईमेल से पंजीकरण करें';

  @override
  String get emailRegistrationSubtitle => 'अपने ईमेल से मरीज़ खाता बनाएं।';

  @override
  String get forgotPasswordTitle => 'पासवर्ड भूल गए?';

  @override
  String get forgotPasswordSubtitle =>
      'पासवर्ड रीसेट लिंक का अनुरोध करने के लिए अपना ईमेल पता दर्ज करें।';

  @override
  String get sendResetLinkAction => 'रीसेट लिंक भेजें';

  @override
  String get passwordResetSentMessage =>
      'अगर इस ईमेल से कोई खाता है, तो पासवर्ड रीसेट लिंक भेजा गया है।';

  @override
  String get sessionLoadingMessage => 'आपका सत्र जाँचा जा रहा है...';

  @override
  String get profileLoadingMessage => 'आपकी मरीज़ प्रोफ़ाइल लोड हो रही है...';

  @override
  String get sessionExpiredNotice =>
      'आपका सत्र समाप्त हो गया है या अब मान्य नहीं है। कृपया फिर से लॉगिन करें।';

  @override
  String get profileErrorTitle => 'हम आपकी प्रोफ़ाइल लोड नहीं कर सके';

  @override
  String get profileErrorBackendNotConfigured =>
      'अस्पताल की मरीज़ प्रोफ़ाइल सेवा अभी जुड़ी नहीं है। अस्पताल बैकएंड कॉन्फ़िगर होने तक लॉगिन पूरा नहीं हो सकता।';

  @override
  String get profileErrorNetwork =>
      'अस्पताल सेवा से संपर्क नहीं हो सका। अपना इंटरनेट कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get profileErrorValidation =>
      'अस्पताल सेवा मरीज़ प्रोफ़ाइल अनुरोध स्वीकार नहीं कर सकी। कृपया अस्पताल से संपर्क करें।';

  @override
  String get profileErrorServer =>
      'अस्पताल सेवा में अभी समस्या है। कृपया थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String get profileErrorInvalidResponse =>
      'अस्पताल सेवा से अनपेक्षित जवाब मिला। कृपया फिर कोशिश करें या अस्पताल से संपर्क करें।';

  @override
  String get profileErrorUnknown =>
      'आपकी प्रोफ़ाइल लोड करते समय कुछ गलत हुआ। कृपया फिर कोशिश करें।';

  @override
  String get retryAction => 'फिर कोशिश करें';

  @override
  String get signOutAction => 'साइन आउट करें';

  @override
  String get loginMethodsHeading => 'लॉगिन के तरीके';

  @override
  String get loginMethodsDescription =>
      'एक ही मरीज़ खाते में जाने के लिए कोई भी तरीका इस्तेमाल करें।';

  @override
  String get emailMethodTitle => 'ईमेल और पासवर्ड';

  @override
  String get mobileMethodTitle => 'मोबाइल नंबर और OTP';

  @override
  String linkedEmailValue(String email) {
    return 'जोड़ा गया: $email';
  }

  @override
  String linkedPhoneValue(String mobileNumber) {
    return 'जोड़ा गया: +91 $mobileNumber';
  }

  @override
  String get linkEmailDescription => 'इस खाते में ईमेल और पासवर्ड जोड़ें';

  @override
  String get linkMobileDescription => 'OTP लॉगिन के लिए मोबाइल नंबर जोड़ें';

  @override
  String get linkEmailTitle => 'ईमेल और पासवर्ड जोड़ें';

  @override
  String get linkEmailHeading => 'ईमेल और पासवर्ड जोड़ें';

  @override
  String get linkEmailSubtitle =>
      'आप इसी ईमेल और पासवर्ड से उसी मरीज़ खाते में लॉगिन करेंगे।';

  @override
  String get linkEmailAction => 'ईमेल जोड़ें';

  @override
  String get linkMobileTitle => 'मोबाइल नंबर जोड़ें';

  @override
  String get linkMobileHeading => 'मोबाइल नंबर जोड़ें';

  @override
  String get linkMobileSubtitle =>
      'इस मोबाइल नंबर को सत्यापित करने के लिए हम 6 अंकों का OTP भेजेंगे।';

  @override
  String get linkMobileAction => 'OTP भेजें';

  @override
  String get linkEmailSuccessMessage =>
      'ईमेल और पासवर्ड आपके खाते में जोड़ दिए गए हैं।';

  @override
  String get linkMobileSuccessMessage =>
      'मोबाइल नंबर आपके खाते में जोड़ दिया गया है।';

  @override
  String get bothMethodsLinkedMessage =>
      'दोनों लॉगिन तरीके एक ही मरीज़ खाते से जुड़े हैं।';

  @override
  String get authErrorConfigurationMissing =>
      'इस बिल्ड में Firebase प्रमाणीकरण अभी कॉन्फ़िगर नहीं है। लॉगिन चालू करने के लिए Firebase प्रोजेक्ट कॉन्फ़िगरेशन जोड़ें।';

  @override
  String get authErrorInvalidCredentials => 'ईमेल या पासवर्ड गलत है।';

  @override
  String get authErrorRegistrationFailed =>
      'इन विवरणों से हम खाता नहीं बना सके। अगर आपका पहले से खाता है, तो उससे लॉगिन करें।';

  @override
  String get authErrorWeakPassword => 'कोई मज़बूत पासवर्ड चुनें।';

  @override
  String get authErrorTooManyRequests =>
      'बहुत ज़्यादा कोशिशें हो गईं। कृपया थोड़ी देर रुककर फिर कोशिश करें।';

  @override
  String get authErrorNetwork =>
      'कनेक्ट नहीं हो सका। अपना इंटरनेट कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get authErrorUserDisabled =>
      'यह खाता बंद कर दिया गया है। कृपया अस्पताल से संपर्क करें।';

  @override
  String get authErrorCredentialInUse =>
      'यह ईमेल या मोबाइल नंबर किसी दूसरे खाते में पहले से इस्तेमाल हो रहा है। आपकी सुरक्षा के लिए खाते अपने आप नहीं जोड़े जाते। उस खाते में अलग से लॉगिन करें।';

  @override
  String get authErrorProviderAlreadyLinked =>
      'यह लॉगिन तरीका पहले से आपके खाते से जुड़ा है।';

  @override
  String get authErrorRequiresRecentLogin =>
      'सुरक्षा के लिए, यह बदलाव करने से पहले कृपया फिर से लॉगिन करें।';

  @override
  String get authErrorInvalidOtp =>
      'आपने जो OTP दर्ज किया वह गलत है। कृपया उसे जाँचें और फिर कोशिश करें।';

  @override
  String get authErrorInvalidVerificationSession =>
      'सत्यापन सत्र अब मान्य नहीं है। नया OTP माँगें।';

  @override
  String get authErrorOtpExpired => 'यह OTP समाप्त हो गया है। नया OTP माँगें।';

  @override
  String get authErrorQuotaExceeded =>
      'बहुत ज़्यादा सत्यापन कोशिशें हो गईं। कृपया बाद में फिर कोशिश करें।';

  @override
  String get authErrorOperationNotAllowed =>
      'यह लॉगिन तरीका अभी चालू नहीं है। कृपया अस्पताल से संपर्क करें।';

  @override
  String get authErrorVerificationTimeout =>
      'सत्यापन का समय समाप्त हो गया। नया OTP माँगें।';

  @override
  String get authErrorNotAuthenticated =>
      'आगे बढ़ने के लिए कृपया फिर से लॉगिन करें।';

  @override
  String get authErrorOperationInProgress =>
      'कृपया मौजूदा अनुरोध पूरा होने तक रुकें।';

  @override
  String get authErrorUnknown => 'कुछ गलत हुआ। कृपया फिर कोशिश करें।';

  @override
  String get doctorsHeading => 'डॉक्टर';

  @override
  String get doctorsSubtitle => 'धरमपाल अस्पताल में उपलब्ध सक्रिय डॉक्टर।';

  @override
  String get doctorsLoadingMessage => 'डॉक्टर लोड हो रहे हैं...';

  @override
  String get doctorsEmptyTitle => 'कोई डॉक्टर उपलब्ध नहीं है';

  @override
  String get doctorsEmptyMessage =>
      'उपलब्ध होने पर सक्रिय डॉक्टर यहाँ दिखाई देंगे।';

  @override
  String get doctorsErrorTitle => 'हम डॉक्टर लोड नहीं कर सके';

  @override
  String get doctorDetailTitle => 'डॉक्टर की जानकारी';

  @override
  String get doctorDetailLoadingMessage => 'डॉक्टर की जानकारी लोड हो रही है...';

  @override
  String get doctorDetailErrorTitle => 'हम डॉक्टर की जानकारी लोड नहीं कर सके';

  @override
  String get doctorNotFoundTitle => 'डॉक्टर नहीं मिला';

  @override
  String get doctorNotFoundMessage =>
      'यह डॉक्टर अब उपलब्ध नहीं है। डॉक्टरों की मौजूदा सूची देखने के लिए वापस जाएं।';

  @override
  String get doctorSpecializationLabel => 'विशेषज्ञता';

  @override
  String get doctorConsultationDurationLabel => 'परामर्श अवधि';

  @override
  String doctorConsultationDurationValue(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get doctorAvailabilityLabel => 'उपलब्धता';

  @override
  String get doctorAvailabilityActive => 'सक्रिय';

  @override
  String get doctorAvailabilityInactive => 'निष्क्रिय';

  @override
  String get doctorErrorBackendNotConfigured =>
      'डॉक्टर सूची सेवा अभी जुड़ी नहीं है। कृपया बाद में फिर कोशिश करें या अस्पताल से संपर्क करें।';

  @override
  String get doctorErrorNetwork =>
      'अस्पताल सेवा से संपर्क नहीं हो सका। अपना इंटरनेट कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get doctorErrorValidation =>
      'अस्पताल सेवा डॉक्टर अनुरोध स्वीकार नहीं कर सकी। कृपया फिर कोशिश करें।';

  @override
  String get doctorErrorServer =>
      'अस्पताल सेवा में अभी समस्या है। कृपया थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String get doctorErrorInvalidResponse =>
      'अस्पताल सेवा से अनपेक्षित जवाब मिला। कृपया फिर कोशिश करें या अस्पताल से संपर्क करें।';

  @override
  String get doctorErrorUnknown =>
      'डॉक्टर लोड करते समय कुछ गलत हुआ। कृपया फिर कोशिश करें।';

  @override
  String get backAction => 'वापस जाएं';

  @override
  String get doctorNotAvailableForBooking =>
      'यह डॉक्टर अभी बुकिंग के लिए उपलब्ध नहीं है।';

  @override
  String get appointmentsHeading => 'मेरे अपॉइंटमेंट';

  @override
  String get appointmentsSubtitle =>
      'धरमपाल अस्पताल में आपके बुक किए गए और पुराने अपॉइंटमेंट।';

  @override
  String get appointmentsLoadingMessage => 'अपॉइंटमेंट लोड हो रहे हैं...';

  @override
  String get appointmentsEmptyTitle => 'अभी कोई अपॉइंटमेंट नहीं है';

  @override
  String get appointmentsEmptyMessage =>
      'आपके द्वारा बुक किए गए अपॉइंटमेंट यहाँ दिखाई देंगे।';

  @override
  String get appointmentsErrorTitle => 'हम अपॉइंटमेंट लोड नहीं कर सके';

  @override
  String get appointmentsRefreshAction => 'रीफ़्रेश करें';

  @override
  String get appointmentDetailTitle => 'अपॉइंटमेंट की जानकारी';

  @override
  String get appointmentDetailLoadingMessage =>
      'अपॉइंटमेंट की जानकारी लोड हो रही है...';

  @override
  String get appointmentDetailErrorTitle =>
      'हम अपॉइंटमेंट की जानकारी लोड नहीं कर सके';

  @override
  String get appointmentNotFoundTitle => 'अपॉइंटमेंट नहीं मिला';

  @override
  String get appointmentNotFoundMessage =>
      'यह अपॉइंटमेंट अब उपलब्ध नहीं है। अपने अपॉइंटमेंट देखने के लिए वापस जाएं।';

  @override
  String get appointmentDoctorLabel => 'डॉक्टर';

  @override
  String get appointmentDateTimeLabel => 'तारीख और समय';

  @override
  String get appointmentDurationLabel => 'अवधि';

  @override
  String appointmentDurationValue(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get appointmentStatusLabel => 'स्थिति';

  @override
  String get appointmentStatusBooked => 'बुक किया गया';

  @override
  String get appointmentStatusCancelled => 'रद्द किया गया';

  @override
  String get appointmentStatusCompleted => 'पूरा हुआ';

  @override
  String get appointmentCancelAction => 'अपॉइंटमेंट रद्द करें';

  @override
  String get appointmentCancelConfirmTitle => 'क्या यह अपॉइंटमेंट रद्द करें?';

  @override
  String get appointmentCancelConfirmMessage =>
      'इससे आपका अपॉइंटमेंट रद्द हो जाएगा। आप बाद में नया अपॉइंटमेंट बुक कर सकते हैं।';

  @override
  String get appointmentCancelConfirmKeep => 'अपॉइंटमेंट रखें';

  @override
  String get appointmentCancelSuccessMessage =>
      'अपॉइंटमेंट रद्द कर दिया गया है।';

  @override
  String get appointmentBookingTitle => 'अपॉइंटमेंट बुक करें';

  @override
  String get appointmentBookingHeading => 'तारीख और समय चुनें';

  @override
  String get appointmentBookingSubtitle =>
      'चुनें कि आप इस डॉक्टर से कब परामर्श लेना चाहते हैं।';

  @override
  String get appointmentDateLabel => 'तारीख';

  @override
  String get appointmentDateHint => 'तारीख चुनें';

  @override
  String get appointmentDateRequired => 'कृपया तारीख चुनें।';

  @override
  String get appointmentTimeLabel => 'समय';

  @override
  String get appointmentTimeHint => 'समय चुनें';

  @override
  String get appointmentTimeRequired => 'कृपया समय चुनें।';

  @override
  String get appointmentDateTimeFuture => 'कृपया भविष्य की तारीख और समय चुनें।';

  @override
  String get appointmentDatePickerHelp => 'अपॉइंटमेंट की तारीख चुनें';

  @override
  String get appointmentTimePickerHelp => 'अपॉइंटमेंट का समय चुनें';

  @override
  String get appointmentBookingSubmitAction => 'अपॉइंटमेंट बुक करें';

  @override
  String get appointmentBookingSuccessTitle => 'अपॉइंटमेंट बुक हो गया';

  @override
  String get appointmentBookingSuccessMessage =>
      'आपका अपॉइंटमेंट बुक हो गया है।';

  @override
  String get appointmentBookingDoneAction => 'हो गया';

  @override
  String get appointmentErrorBackendNotConfigured =>
      'अपॉइंटमेंट सेवा अभी जुड़ी नहीं है। कृपया बाद में फिर कोशिश करें या अस्पताल से संपर्क करें।';

  @override
  String get appointmentErrorNetwork =>
      'अस्पताल सेवा से संपर्क नहीं हो सका। अपना इंटरनेट कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get appointmentErrorValidation =>
      'अस्पताल सेवा अपॉइंटमेंट अनुरोध स्वीकार नहीं कर सकी। कृपया विवरण जाँचें और फिर कोशिश करें।';

  @override
  String get appointmentErrorConflict =>
      'चुना गया डॉक्टर या समय अब उपलब्ध नहीं है। कृपया फिर से चुनें।';

  @override
  String get appointmentErrorCancelConflict =>
      'केवल बुक किए गए अपॉइंटमेंट ही रद्द किए जा सकते हैं।';

  @override
  String get appointmentErrorForbidden =>
      'आपको इस अपॉइंटमेंट का एक्सेस नहीं है।';

  @override
  String get appointmentErrorNotFoundList =>
      'हमें आपकी मरीज़ प्रोफ़ाइल नहीं मिली। कृपया साइन आउट करके फिर से लॉगिन करें।';

  @override
  String get appointmentErrorNotFoundBooking =>
      'डॉक्टर या मरीज़ प्रोफ़ाइल नहीं मिली। कृपया वापस जाकर फिर कोशिश करें।';

  @override
  String get appointmentErrorServer =>
      'अस्पताल सेवा में अभी समस्या है। कृपया थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String get appointmentErrorInvalidResponse =>
      'अस्पताल सेवा से अनपेक्षित जवाब मिला। कृपया फिर कोशिश करें या अस्पताल से संपर्क करें।';

  @override
  String get appointmentErrorUnknown =>
      'अपॉइंटमेंट संभालते समय कुछ गलत हुआ। कृपया फिर कोशिश करें।';
}

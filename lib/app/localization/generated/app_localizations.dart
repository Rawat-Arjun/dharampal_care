import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// Application name shown in the app bar, home screen and task switcher.
  ///
  /// In en, this message translates to:
  /// **'Dharampal Care'**
  String get appTitle;

  /// Short reassuring tagline shown on the home screen.
  ///
  /// In en, this message translates to:
  /// **'Your hospital, here for you.'**
  String get homeTagline;

  /// Banner on the placeholder home screen explaining that services are not ready yet.
  ///
  /// In en, this message translates to:
  /// **'Patient services are coming soon.'**
  String get homeComingSoonMessage;

  /// Snackbar message shown when a placeholder action is used.
  ///
  /// In en, this message translates to:
  /// **'This service will be available soon.'**
  String get homeServiceUnavailableMessage;

  /// Label of the temporary continue button on the placeholder home screen.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get homeContinueButton;

  /// Label above the English and Hindi language selector.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get languageSelectorLabel;

  /// Label of the English option in the language selector.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Label of the Hindi option in the language selector, written in Hindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी'**
  String get languageHindi;

  /// Bottom navigation label for the Home destination.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation label for the patient queue destination.
  ///
  /// In en, this message translates to:
  /// **'My Queue'**
  String get navQueue;

  /// Bottom navigation label for the appointments destination.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get navAppointments;

  /// Bottom navigation label for the medical records destination.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get navRecords;

  /// Bottom navigation label for the profile destination.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// Title shown in the app bar and placeholder content for the queue screen.
  ///
  /// In en, this message translates to:
  /// **'My Queue'**
  String get queueTitle;

  /// Temporary message on the queue screen explaining what will appear there.
  ///
  /// In en, this message translates to:
  /// **'Your queue number and status will appear here.'**
  String get queuePlaceholder;

  /// Title shown in the app bar and placeholder content for the appointments screen.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get appointmentsTitle;

  /// Temporary message on the appointments screen explaining what will appear there.
  ///
  /// In en, this message translates to:
  /// **'Your appointments will appear here.'**
  String get appointmentsPlaceholder;

  /// Title shown in the app bar and placeholder content for the records screen.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get recordsTitle;

  /// Temporary message on the records screen explaining what will appear there.
  ///
  /// In en, this message translates to:
  /// **'Your medical records will appear here.'**
  String get recordsPlaceholder;

  /// Title shown in the app bar and placeholder content for the profile screen.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// Temporary message on the profile screen explaining what will appear there.
  ///
  /// In en, this message translates to:
  /// **'Your profile details will appear here.'**
  String get profilePlaceholder;

  /// Friendly welcome heading on the onboarding welcome screen.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Dharampal Care'**
  String get welcomeTitle;

  /// Short explanation on the welcome screen of how the app helps patients manage hospital visits.
  ///
  /// In en, this message translates to:
  /// **'Book appointments, check your place in the queue and keep your hospital records safe — all in one app.'**
  String get welcomeDescription;

  /// Label of the primary action that starts the login flow.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginAction;

  /// Label of the action that starts patient registration.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccountAction;

  /// Generic continue button label used in authentication forms.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// Accessibility tooltip and semantics label for the button that reveals a hidden password.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPasswordTooltip;

  /// Accessibility tooltip and semantics label for the button that hides a visible password.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePasswordTooltip;

  /// Informational notice on authentication method selection explaining that real authentication is not connected yet.
  ///
  /// In en, this message translates to:
  /// **'Login and account creation are not connected yet. You can preview these screens now.'**
  String get authPreviewNotice;

  /// Feedback shown after submitting a login or registration form, explaining that no real authentication has happened.
  ///
  /// In en, this message translates to:
  /// **'This is only a preview. Login and account creation will be connected in a later milestone.'**
  String get authNotConnectedMessage;

  /// Heading on the login method selection screen.
  ///
  /// In en, this message translates to:
  /// **'How would you like to log in?'**
  String get authMethodLoginHeading;

  /// Heading on the registration method selection screen.
  ///
  /// In en, this message translates to:
  /// **'How would you like to create your account?'**
  String get authMethodRegisterHeading;

  /// Option on the method selection screen that starts mobile number authentication.
  ///
  /// In en, this message translates to:
  /// **'Continue with Mobile Number'**
  String get continueWithMobile;

  /// Option on the method selection screen that starts email authentication.
  ///
  /// In en, this message translates to:
  /// **'Continue with Email'**
  String get continueWithEmail;

  /// Supporting text under the mobile number option on the method selection screen.
  ///
  /// In en, this message translates to:
  /// **'Use your mobile number and OTP'**
  String get authMethodMobileDescription;

  /// Supporting text under the email option on the method selection screen.
  ///
  /// In en, this message translates to:
  /// **'Use your email address and password'**
  String get authMethodEmailDescription;

  /// Prompt shown next to the Create Account link on login screens.
  ///
  /// In en, this message translates to:
  /// **'New to Dharampal Care?'**
  String get newPatientPrompt;

  /// Prompt shown next to the Login link on registration screens.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// Label for the patient's full name input field.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// Hint text inside the patient's full name input field.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get fullNameHint;

  /// Validation error shown when the full name field is empty or too short.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get fullNameRequired;

  /// Label for the mobile number input field, shown alongside the +91 country code.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumberLabel;

  /// Hint text inside the mobile number input field.
  ///
  /// In en, this message translates to:
  /// **'10-digit mobile number'**
  String get mobileNumberHint;

  /// Validation error shown when the mobile number field is empty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your mobile number.'**
  String get mobileNumberRequired;

  /// Validation error shown when the mobile number is not a valid Indian mobile number.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number.'**
  String get mobileNumberInvalid;

  /// Label for the email address input field.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// Placeholder example inside the email address input field.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// Validation error shown when the email address field is empty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get emailRequired;

  /// Validation error shown when the email address format is invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// Label for the password input field.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Hint text inside the password input field.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// Helper text under the password input field explaining the minimum length.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHelper;

  /// Validation error shown when the password field is empty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get passwordRequired;

  /// Validation error shown when the password is shorter than 8 characters.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordTooShort;

  /// Label for the field where the patient re-enters their password.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// Hint text inside the confirm password input field.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get confirmPasswordHint;

  /// Validation error shown when the confirm password field is empty.
  ///
  /// In en, this message translates to:
  /// **'Please re-enter your password.'**
  String get confirmPasswordRequired;

  /// Validation error shown when the password and confirm password fields differ.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordMismatch;

  /// Heading on the mobile number entry screen when logging in.
  ///
  /// In en, this message translates to:
  /// **'Log in with your mobile number'**
  String get mobileLoginHeading;

  /// Supporting text on the mobile number entry screen when logging in.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number to continue.'**
  String get mobileLoginSubtitle;

  /// Heading on the mobile number entry screen when creating an account.
  ///
  /// In en, this message translates to:
  /// **'Register with your mobile number'**
  String get mobileRegistrationHeading;

  /// Supporting text on the mobile number entry screen when creating an account.
  ///
  /// In en, this message translates to:
  /// **'Enter your name and mobile number to create your account.'**
  String get mobileRegistrationSubtitle;

  /// App bar title on the OTP verification screen.
  ///
  /// In en, this message translates to:
  /// **'Verify number'**
  String get otpTitle;

  /// Heading on the OTP verification screen.
  ///
  /// In en, this message translates to:
  /// **'Verify your mobile number'**
  String get otpHeading;

  /// Supporting text on the OTP verification screen showing the mobile number being verified.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code for +91 {mobileNumber}.'**
  String otpSubtitle(String mobileNumber);

  /// Action on the OTP screen that returns to the mobile number entry screen.
  ///
  /// In en, this message translates to:
  /// **'Edit mobile number'**
  String get otpEditMobile;

  /// Accessibility label for the six-box OTP input.
  ///
  /// In en, this message translates to:
  /// **'6-digit OTP'**
  String get otpInputLabel;

  /// Validation error shown when the OTP is not six digits.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit OTP.'**
  String get otpRequired;

  /// Action on the OTP screen to request a new OTP.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get otpResend;

  /// Feedback shown when the patient taps Resend OTP, explaining that no SMS is sent.
  ///
  /// In en, this message translates to:
  /// **'Sending OTP is not available yet. No OTP has been sent.'**
  String get otpResendUnavailable;

  /// Primary button label on the OTP verification screen.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get otpVerifyAction;

  /// Informational notice and submit feedback on the OTP screen explaining that OTP verification is not connected.
  ///
  /// In en, this message translates to:
  /// **'OTP verification is not available yet. No OTP has been sent. Mobile login will be connected in a later milestone.'**
  String get otpNotConnectedNotice;

  /// Heading on the email login screen.
  ///
  /// In en, this message translates to:
  /// **'Log in with your email'**
  String get emailLoginHeading;

  /// Supporting text on the email login screen.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and password to log in.'**
  String get emailLoginSubtitle;

  /// Link on the email login screen that opens the forgot password screen.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// Heading on the email registration screen.
  ///
  /// In en, this message translates to:
  /// **'Register with your email'**
  String get emailRegistrationHeading;

  /// Supporting text on the email registration screen.
  ///
  /// In en, this message translates to:
  /// **'Create your patient account with your email.'**
  String get emailRegistrationSubtitle;

  /// App bar title and heading on the forgot password screen.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordTitle;

  /// Supporting text on the forgot password screen.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address to request a password reset link.'**
  String get forgotPasswordSubtitle;

  /// Primary button label on the forgot password screen.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLinkAction;

  /// Informational notice and submit feedback on the forgot password screen explaining that no reset email is sent.
  ///
  /// In en, this message translates to:
  /// **'Password reset is not available yet. No email has been sent.'**
  String get passwordResetNotConnectedMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

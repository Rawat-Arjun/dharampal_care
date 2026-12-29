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

  /// Greeting on the patient home dashboard that includes the patient's full name.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreeting(String name);

  /// Greeting on the patient home dashboard when no profile name is available.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get homeGreetingFallback;

  /// Supporting welcome text shown below the patient greeting on the home dashboard.
  ///
  /// In en, this message translates to:
  /// **'Welcome back to Dharampal Care.'**
  String get homeGreetingSubtitle;

  /// Heading above the quick navigation actions on the patient home dashboard.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeQuickActionsHeading;

  /// Heading above the next upcoming appointment summary on the home dashboard.
  ///
  /// In en, this message translates to:
  /// **'Upcoming appointment'**
  String get homeUpcomingAppointmentHeading;

  /// Title shown in the home dashboard when the patient has no future booked appointment.
  ///
  /// In en, this message translates to:
  /// **'No upcoming appointment'**
  String get homeNoUpcomingAppointmentTitle;

  /// Supporting text shown in the home dashboard when the patient has no future booked appointment.
  ///
  /// In en, this message translates to:
  /// **'When you book an appointment, your next visit will appear here.'**
  String get homeNoUpcomingAppointmentMessage;

  /// Button label that opens the Appointments tab from the home dashboard.
  ///
  /// In en, this message translates to:
  /// **'View all appointments'**
  String get homeViewAllAppointmentsAction;

  /// Button label that opens the full doctor directory from the home dashboard preview.
  ///
  /// In en, this message translates to:
  /// **'View all doctors'**
  String get homeSeeAllDoctorsAction;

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

  /// Heading at the top of the live queue screen above the patient's active tokens.
  ///
  /// In en, this message translates to:
  /// **'Your live queue'**
  String get queueHeading;

  /// Supporting text under the live queue heading explaining what the screen shows.
  ///
  /// In en, this message translates to:
  /// **'Track your token, position and estimated wait.'**
  String get queueSubtitle;

  /// Loading message shown while the patient's active queue and status are fetched.
  ///
  /// In en, this message translates to:
  /// **'Loading your queue status...'**
  String get queueLoadingMessage;

  /// Title shown when the patient has no active queue token.
  ///
  /// In en, this message translates to:
  /// **'No active queue'**
  String get queueEmptyTitle;

  /// Supporting text shown when the patient has no active queue token.
  ///
  /// In en, this message translates to:
  /// **'You do not have an active queue token right now. When hospital staff add you to a queue, your token will appear here.'**
  String get queueEmptyMessage;

  /// Button label that manually refreshes the patient's live queue status.
  ///
  /// In en, this message translates to:
  /// **'Refresh queue'**
  String get queueRefreshAction;

  /// Title shown when the patient's queue could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your queue'**
  String get queueErrorTitle;

  /// Queue error explaining that no backend queue service is configured.
  ///
  /// In en, this message translates to:
  /// **'The queue service is not connected yet. Please try again later or contact the hospital.'**
  String get queueErrorBackendNotConfigured;

  /// Queue error shown for network failures.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach the hospital service. Check your internet connection and try again.'**
  String get queueErrorNetwork;

  /// Queue error shown when the backend rejects a queue request as invalid.
  ///
  /// In en, this message translates to:
  /// **'The hospital service could not complete the queue request. Please try again.'**
  String get queueErrorValidation;

  /// Queue error shown when the signed-in patient cannot access the queue entry.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this queue entry.'**
  String get queueErrorForbidden;

  /// Queue list error shown when the patient profile is missing on the backend.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your patient profile. Please sign out and sign in again.'**
  String get queueErrorProfileNotFound;

  /// Queue status error shown when the queue entry is missing on the backend.
  ///
  /// In en, this message translates to:
  /// **'This queue entry could not be found. Refresh to see your latest queue status.'**
  String get queueErrorNotFound;

  /// Queue error shown for backend server failures.
  ///
  /// In en, this message translates to:
  /// **'The hospital service is having trouble right now. Please try again in a moment.'**
  String get queueErrorServer;

  /// Queue error shown when a queue response cannot be validated.
  ///
  /// In en, this message translates to:
  /// **'The hospital service returned an unexpected response. Please try again or contact the hospital.'**
  String get queueErrorInvalidResponse;

  /// Generic queue error shown for unexpected failures.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading your queue. Please try again.'**
  String get queueErrorUnknown;

  /// Patient's queue token number shown prominently on a queue card.
  ///
  /// In en, this message translates to:
  /// **'Token {number}'**
  String queueTokenValue(int number);

  /// Label for the patient's current 1-based position in the active queue.
  ///
  /// In en, this message translates to:
  /// **'Queue position'**
  String get queuePositionLabel;

  /// Patient's current position in the active queue returned by the backend.
  ///
  /// In en, this message translates to:
  /// **'Position {position}'**
  String queuePositionValue(int position);

  /// Message shown for an active queue entry when the backend returns a null position.
  ///
  /// In en, this message translates to:
  /// **'Position not available right now.'**
  String get queuePositionUnavailable;

  /// Label for the backend-estimated waiting time in minutes.
  ///
  /// In en, this message translates to:
  /// **'Estimated waiting time'**
  String get queueEstimatedWaitLabel;

  /// Estimated waiting time value formatted in minutes as returned by the backend.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String queueEstimatedWaitValue(int minutes);

  /// Label for the queue entry priority returned by the backend.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get queuePriorityLabel;

  /// Display label for the normal queue priority.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get queuePriorityNormal;

  /// Display label for the emergency queue priority.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get queuePriorityEmergency;

  /// Label for the queue date returned by the backend.
  ///
  /// In en, this message translates to:
  /// **'Queue date'**
  String get queueDateLabel;

  /// Display label for the waiting queue status.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get queueStatusWaiting;

  /// Display label for the called queue status.
  ///
  /// In en, this message translates to:
  /// **'Called'**
  String get queueStatusCalled;

  /// Display label for the serving queue status.
  ///
  /// In en, this message translates to:
  /// **'Now serving'**
  String get queueStatusServing;

  /// Display label for the completed queue status.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get queueStatusCompleted;

  /// Display label for the skipped queue status.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get queueStatusSkipped;

  /// Display label for the cancelled queue status.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get queueStatusCancelled;

  /// Heading above a finished queue entry that the backend reports as completed, skipped or cancelled after a refresh.
  ///
  /// In en, this message translates to:
  /// **'Recent queue status'**
  String get queueRecentStatusHeading;

  /// Patient-facing explanation shown when a queue entry is completed.
  ///
  /// In en, this message translates to:
  /// **'Your visit for this token is complete.'**
  String get queueTerminalCompletedMessage;

  /// Patient-facing explanation shown when a queue entry is skipped.
  ///
  /// In en, this message translates to:
  /// **'This token was skipped in the queue.'**
  String get queueTerminalSkippedMessage;

  /// Patient-facing explanation shown when a queue entry is cancelled.
  ///
  /// In en, this message translates to:
  /// **'This queue token was cancelled.'**
  String get queueTerminalCancelledMessage;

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

  /// Heading on the profile screen above the patient's backend profile fields.
  ///
  /// In en, this message translates to:
  /// **'Patient details'**
  String get profileDetailsHeading;

  /// Heading on the screen shown when the signed-in patient has no backend profile yet.
  ///
  /// In en, this message translates to:
  /// **'Create your profile'**
  String get profileCreationTitle;

  /// Supporting text on the patient profile creation screen.
  ///
  /// In en, this message translates to:
  /// **'Add your details to set up your patient profile at Dharampal Hospital.'**
  String get profileCreationSubtitle;

  /// Validation error when the patient profile full name is empty or outside 2 to 100 characters.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name (2–100 characters).'**
  String get profileFullNameInvalid;

  /// Label for the patient date of birth field and profile detail row.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get profileDateOfBirthLabel;

  /// Hint text on the patient date of birth field.
  ///
  /// In en, this message translates to:
  /// **'Select your date of birth'**
  String get profileDateOfBirthHint;

  /// Validation error when the patient has not selected a date of birth.
  ///
  /// In en, this message translates to:
  /// **'Please select your date of birth.'**
  String get profileDateOfBirthRequired;

  /// Label for the patient gender field and profile detail row.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get profileGenderLabel;

  /// Patient gender option and display label for male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get profileGenderMale;

  /// Patient gender option and display label for female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get profileGenderFemale;

  /// Patient gender option and display label for other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get profileGenderOther;

  /// Validation error when the patient has not selected a gender.
  ///
  /// In en, this message translates to:
  /// **'Please select your gender.'**
  String get profileGenderRequired;

  /// Primary button label that creates the patient profile on the backend.
  ///
  /// In en, this message translates to:
  /// **'Create profile'**
  String get profileCreateAction;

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

  /// Action on the OTP screen to request a new OTP once the cooldown has finished.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get otpResend;

  /// Disabled resend label on the OTP screen showing the remaining cooldown in seconds.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP in {seconds}s'**
  String otpResendCooldown(int seconds);

  /// Confirmation shown after Firebase accepts a resend OTP request.
  ///
  /// In en, this message translates to:
  /// **'A new OTP has been sent to +91 {mobileNumber}.'**
  String otpResentMessage(String mobileNumber);

  /// Primary button label on the OTP verification screen.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get otpVerifyAction;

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

  /// Neutral confirmation shown after a password reset request without revealing whether an account exists.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for that email, a password reset link has been sent.'**
  String get passwordResetSentMessage;

  /// Message shown while the app restores an existing authentication session at launch.
  ///
  /// In en, this message translates to:
  /// **'Checking your session...'**
  String get sessionLoadingMessage;

  /// Message shown while the signed-in patient's backend profile is being retrieved.
  ///
  /// In en, this message translates to:
  /// **'Loading your patient profile...'**
  String get profileLoadingMessage;

  /// Notice on the welcome screen after an expired or invalid session was cleared.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired or is no longer valid. Please log in again.'**
  String get sessionExpiredNotice;

  /// Heading on the screen shown when patient profile retrieval fails after login.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your profile'**
  String get profileErrorTitle;

  /// Profile error explaining that no backend patient profile API is configured.
  ///
  /// In en, this message translates to:
  /// **'The hospital patient profile service is not connected yet. Login cannot be completed until the hospital backend is configured.'**
  String get profileErrorBackendNotConfigured;

  /// Profile error shown for network failures while retrieving the patient profile.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach the hospital service. Check your internet connection and try again.'**
  String get profileErrorNetwork;

  /// Profile error shown when the backend rejects the profile request as invalid.
  ///
  /// In en, this message translates to:
  /// **'The hospital service could not accept the patient profile request. Please contact the hospital.'**
  String get profileErrorValidation;

  /// Profile error shown for backend server failures.
  ///
  /// In en, this message translates to:
  /// **'The hospital service is having trouble right now. Please try again in a moment.'**
  String get profileErrorServer;

  /// Profile error shown when the backend response cannot be validated.
  ///
  /// In en, this message translates to:
  /// **'The hospital service returned an unexpected response. Please try again or contact the hospital.'**
  String get profileErrorInvalidResponse;

  /// Generic profile error shown for unexpected failures.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading your profile. Please try again.'**
  String get profileErrorUnknown;

  /// Button label that retries a failed patient profile request.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryAction;

  /// Button label that signs the patient out from Firebase and clears the local session.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutAction;

  /// Heading on the profile screen for linked login methods.
  ///
  /// In en, this message translates to:
  /// **'Login methods'**
  String get loginMethodsHeading;

  /// Supporting text explaining that email and mobile login access the same patient account.
  ///
  /// In en, this message translates to:
  /// **'Use either method to access the same patient account.'**
  String get loginMethodsDescription;

  /// Title of the email and password login method on the profile screen.
  ///
  /// In en, this message translates to:
  /// **'Email & password'**
  String get emailMethodTitle;

  /// Title of the mobile number and OTP login method on the profile screen.
  ///
  /// In en, this message translates to:
  /// **'Mobile number & OTP'**
  String get mobileMethodTitle;

  /// Subtitle showing the linked email address.
  ///
  /// In en, this message translates to:
  /// **'Linked: {email}'**
  String linkedEmailValue(String email);

  /// Subtitle showing the linked Indian mobile number.
  ///
  /// In en, this message translates to:
  /// **'Linked: +91 {mobileNumber}'**
  String linkedPhoneValue(String mobileNumber);

  /// Description of the action that links an email and password to the signed-in account.
  ///
  /// In en, this message translates to:
  /// **'Add an email and password to this account'**
  String get linkEmailDescription;

  /// Description of the action that links a mobile number to the signed-in account.
  ///
  /// In en, this message translates to:
  /// **'Add a mobile number for OTP login'**
  String get linkMobileDescription;

  /// App bar title on the screen that links an email and password.
  ///
  /// In en, this message translates to:
  /// **'Link email & password'**
  String get linkEmailTitle;

  /// Heading on the screen that links an email and password.
  ///
  /// In en, this message translates to:
  /// **'Add an email and password'**
  String get linkEmailHeading;

  /// Supporting text on the account linking email screen.
  ///
  /// In en, this message translates to:
  /// **'You will use this email and password to log in to the same patient account.'**
  String get linkEmailSubtitle;

  /// Button label that links the entered email and password to the current account.
  ///
  /// In en, this message translates to:
  /// **'Link email'**
  String get linkEmailAction;

  /// App bar title on the screen that links a mobile number.
  ///
  /// In en, this message translates to:
  /// **'Link mobile number'**
  String get linkMobileTitle;

  /// Heading on the screen that links a mobile number.
  ///
  /// In en, this message translates to:
  /// **'Add a mobile number'**
  String get linkMobileHeading;

  /// Supporting text on the account linking mobile screen.
  ///
  /// In en, this message translates to:
  /// **'We will send a 6-digit OTP to verify this mobile number.'**
  String get linkMobileSubtitle;

  /// Button label that sends an OTP to link a mobile number to the current account.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get linkMobileAction;

  /// Confirmation shown after an email and password are linked to the current account.
  ///
  /// In en, this message translates to:
  /// **'Email and password linked to your account.'**
  String get linkEmailSuccessMessage;

  /// Confirmation shown after a mobile number is linked to the current account.
  ///
  /// In en, this message translates to:
  /// **'Mobile number linked to your account.'**
  String get linkMobileSuccessMessage;

  /// Informational message shown when both email and mobile login methods are linked.
  ///
  /// In en, this message translates to:
  /// **'Both login methods are linked to the same patient account.'**
  String get bothMethodsLinkedMessage;

  /// Authentication error shown when Firebase has no valid project configuration.
  ///
  /// In en, this message translates to:
  /// **'Firebase authentication is not configured in this build yet. Add the Firebase project configuration to enable login.'**
  String get authErrorConfigurationMissing;

  /// Generic error for failed email login that does not reveal whether the account exists.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get authErrorInvalidCredentials;

  /// Generic registration error that avoids confirming whether an email is already registered.
  ///
  /// In en, this message translates to:
  /// **'We could not create an account with these details. If you already have an account, log in instead.'**
  String get authErrorRegistrationFailed;

  /// Authentication error shown when Firebase rejects a password as too weak.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password.'**
  String get authErrorWeakPassword;

  /// Authentication error shown when Firebase rate-limits an operation.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get authErrorTooManyRequests;

  /// Authentication error shown for network failures.
  ///
  /// In en, this message translates to:
  /// **'Could not connect. Check your internet connection and try again.'**
  String get authErrorNetwork;

  /// Authentication error shown when Firebase reports a disabled account.
  ///
  /// In en, this message translates to:
  /// **'This account is disabled. Please contact the hospital.'**
  String get authErrorUserDisabled;

  /// Safe account-linking error shown when a credential belongs to a different Firebase account.
  ///
  /// In en, this message translates to:
  /// **'This email or mobile number is already used by another account. For your safety, accounts are not merged automatically. Log in to that account separately.'**
  String get authErrorCredentialInUse;

  /// Account-linking error shown when the provider is already attached to the current user.
  ///
  /// In en, this message translates to:
  /// **'This login method is already linked to your account.'**
  String get authErrorProviderAlreadyLinked;

  /// Authentication error shown when Firebase requires a fresh login for a sensitive operation.
  ///
  /// In en, this message translates to:
  /// **'For your security, please log in again before making this change.'**
  String get authErrorRequiresRecentLogin;

  /// OTP verification error shown when Firebase rejects the entered code.
  ///
  /// In en, this message translates to:
  /// **'The OTP you entered is incorrect. Please check it and try again.'**
  String get authErrorInvalidOtp;

  /// OTP verification error shown when the verification ID is invalid or missing.
  ///
  /// In en, this message translates to:
  /// **'The verification session is no longer valid. Request a new OTP.'**
  String get authErrorInvalidVerificationSession;

  /// OTP verification error shown when the Firebase verification session has expired.
  ///
  /// In en, this message translates to:
  /// **'This OTP has expired. Request a new OTP.'**
  String get authErrorOtpExpired;

  /// OTP error shown when Firebase reports that the SMS quota was exceeded.
  ///
  /// In en, this message translates to:
  /// **'Too many verification attempts. Please try again later.'**
  String get authErrorQuotaExceeded;

  /// Authentication error shown when the sign-in provider is not enabled in Firebase.
  ///
  /// In en, this message translates to:
  /// **'This login method is not enabled yet. Please contact the hospital.'**
  String get authErrorOperationNotAllowed;

  /// OTP error shown when phone verification timed out before a code was issued.
  ///
  /// In en, this message translates to:
  /// **'The verification timed out. Request a new OTP.'**
  String get authErrorVerificationTimeout;

  /// Error shown when an operation requires a signed-in patient.
  ///
  /// In en, this message translates to:
  /// **'Please log in again to continue.'**
  String get authErrorNotAuthenticated;

  /// Error shown when another authentication request is already running.
  ///
  /// In en, this message translates to:
  /// **'Please wait for the current request to finish.'**
  String get authErrorOperationInProgress;

  /// Generic fallback message for unexpected authentication failures.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authErrorUnknown;

  /// Heading above the list of active doctors on the Home destination.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get doctorsHeading;

  /// Supporting text above the doctor list explaining that it shows active doctors.
  ///
  /// In en, this message translates to:
  /// **'Active doctors available at Dharampal Hospital.'**
  String get doctorsSubtitle;

  /// Message shown while the active doctor list is being retrieved.
  ///
  /// In en, this message translates to:
  /// **'Loading doctors...'**
  String get doctorsLoadingMessage;

  /// Title shown when the backend returns no active doctors.
  ///
  /// In en, this message translates to:
  /// **'No doctors available'**
  String get doctorsEmptyTitle;

  /// Supporting message shown when the backend returns no active doctors.
  ///
  /// In en, this message translates to:
  /// **'Active doctors will appear here when available.'**
  String get doctorsEmptyMessage;

  /// Heading shown when the doctor list cannot be retrieved.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load doctors'**
  String get doctorsErrorTitle;

  /// App bar title on the doctor detail screen.
  ///
  /// In en, this message translates to:
  /// **'Doctor details'**
  String get doctorDetailTitle;

  /// Message shown while a single doctor's details are being retrieved.
  ///
  /// In en, this message translates to:
  /// **'Loading doctor details...'**
  String get doctorDetailLoadingMessage;

  /// Heading shown when a single doctor's details cannot be retrieved.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load doctor details'**
  String get doctorDetailErrorTitle;

  /// Title shown when the requested doctor does not exist on the backend.
  ///
  /// In en, this message translates to:
  /// **'Doctor not found'**
  String get doctorNotFoundTitle;

  /// Supporting message shown when the requested doctor does not exist.
  ///
  /// In en, this message translates to:
  /// **'This doctor is no longer available. Go back to see the current list of doctors.'**
  String get doctorNotFoundMessage;

  /// Label for the doctor's specialization field.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get doctorSpecializationLabel;

  /// Label for the doctor's consultation duration field.
  ///
  /// In en, this message translates to:
  /// **'Consultation duration'**
  String get doctorConsultationDurationLabel;

  /// Formatted consultation duration value in minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String doctorConsultationDurationValue(int minutes);

  /// Label for the doctor's availability status field.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get doctorAvailabilityLabel;

  /// Display label for doctors whose backend availability status is active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get doctorAvailabilityActive;

  /// Display label for doctors whose backend availability status is inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get doctorAvailabilityInactive;

  /// Doctor error explaining that no backend doctor service is configured.
  ///
  /// In en, this message translates to:
  /// **'The doctor directory is not connected yet. Please try again later or contact the hospital.'**
  String get doctorErrorBackendNotConfigured;

  /// Doctor error shown for network failures while retrieving doctors.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach the hospital service. Check your internet connection and try again.'**
  String get doctorErrorNetwork;

  /// Doctor error shown when the backend rejects the doctor request as invalid.
  ///
  /// In en, this message translates to:
  /// **'The hospital service could not accept the doctor request. Please try again.'**
  String get doctorErrorValidation;

  /// Doctor error shown for backend server failures.
  ///
  /// In en, this message translates to:
  /// **'The hospital service is having trouble right now. Please try again in a moment.'**
  String get doctorErrorServer;

  /// Doctor error shown when the doctor response cannot be validated.
  ///
  /// In en, this message translates to:
  /// **'The hospital service returned an unexpected response. Please try again or contact the hospital.'**
  String get doctorErrorInvalidResponse;

  /// Generic doctor error shown for unexpected failures.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading doctors. Please try again.'**
  String get doctorErrorUnknown;

  /// Button label that returns to the previous screen.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backAction;

  /// Notice shown on an inactive doctor's detail screen instead of the booking button.
  ///
  /// In en, this message translates to:
  /// **'This doctor is not currently available for booking.'**
  String get doctorNotAvailableForBooking;

  /// Heading above the signed-in patient's appointment list.
  ///
  /// In en, this message translates to:
  /// **'My appointments'**
  String get appointmentsHeading;

  /// Supporting text above the appointment list.
  ///
  /// In en, this message translates to:
  /// **'Your booked and past appointments at Dharampal Hospital.'**
  String get appointmentsSubtitle;

  /// Message shown while the patient's appointments are being retrieved.
  ///
  /// In en, this message translates to:
  /// **'Loading appointments...'**
  String get appointmentsLoadingMessage;

  /// Title shown when the patient has no appointments.
  ///
  /// In en, this message translates to:
  /// **'No appointments yet'**
  String get appointmentsEmptyTitle;

  /// Supporting message shown when the patient has no appointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments you book will appear here.'**
  String get appointmentsEmptyMessage;

  /// Heading shown when the appointment list cannot be retrieved.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load appointments'**
  String get appointmentsErrorTitle;

  /// Button label that reloads the appointment list.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get appointmentsRefreshAction;

  /// App bar title on the appointment detail screen.
  ///
  /// In en, this message translates to:
  /// **'Appointment details'**
  String get appointmentDetailTitle;

  /// Message shown while one appointment is being retrieved.
  ///
  /// In en, this message translates to:
  /// **'Loading appointment details...'**
  String get appointmentDetailLoadingMessage;

  /// Heading shown when one appointment cannot be retrieved.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load appointment details'**
  String get appointmentDetailErrorTitle;

  /// Title shown when the requested appointment does not exist.
  ///
  /// In en, this message translates to:
  /// **'Appointment not found'**
  String get appointmentNotFoundTitle;

  /// Supporting message shown when the requested appointment does not exist.
  ///
  /// In en, this message translates to:
  /// **'This appointment is no longer available. Go back to see your appointments.'**
  String get appointmentNotFoundMessage;

  /// Label for the doctor associated with an appointment.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get appointmentDoctorLabel;

  /// Label for the appointment's scheduled date and time.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get appointmentDateTimeLabel;

  /// Label for the appointment's consultation duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get appointmentDurationLabel;

  /// Formatted appointment duration in minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String appointmentDurationValue(int minutes);

  /// Label for the appointment's backend status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get appointmentStatusLabel;

  /// Display label for appointments whose backend status is booked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get appointmentStatusBooked;

  /// Display label for appointments whose backend status is cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get appointmentStatusCancelled;

  /// Display label for appointments whose backend status is completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get appointmentStatusCompleted;

  /// Button label that starts cancelling a booked appointment.
  ///
  /// In en, this message translates to:
  /// **'Cancel appointment'**
  String get appointmentCancelAction;

  /// Title of the confirmation dialog shown before cancelling an appointment.
  ///
  /// In en, this message translates to:
  /// **'Cancel this appointment?'**
  String get appointmentCancelConfirmTitle;

  /// Message of the confirmation dialog shown before cancelling an appointment.
  ///
  /// In en, this message translates to:
  /// **'This will cancel your appointment. You can book a new appointment later.'**
  String get appointmentCancelConfirmMessage;

  /// Button label that dismisses the cancellation dialog without cancelling.
  ///
  /// In en, this message translates to:
  /// **'Keep appointment'**
  String get appointmentCancelConfirmKeep;

  /// Confirmation shown after the backend marks an appointment as cancelled.
  ///
  /// In en, this message translates to:
  /// **'Appointment cancelled.'**
  String get appointmentCancelSuccessMessage;

  /// App bar title and main action label for booking an appointment.
  ///
  /// In en, this message translates to:
  /// **'Book appointment'**
  String get appointmentBookingTitle;

  /// Heading above the appointment booking date and time fields.
  ///
  /// In en, this message translates to:
  /// **'Choose a date and time'**
  String get appointmentBookingHeading;

  /// Supporting text on the appointment booking screen.
  ///
  /// In en, this message translates to:
  /// **'Select when you would like to consult this doctor.'**
  String get appointmentBookingSubtitle;

  /// Label for the appointment booking date field.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get appointmentDateLabel;

  /// Hint shown in the empty appointment booking date field.
  ///
  /// In en, this message translates to:
  /// **'Select a date'**
  String get appointmentDateHint;

  /// Validation message shown when no booking date has been selected.
  ///
  /// In en, this message translates to:
  /// **'Please select a date.'**
  String get appointmentDateRequired;

  /// Label for the appointment booking time field.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get appointmentTimeLabel;

  /// Hint shown in the empty appointment booking time field.
  ///
  /// In en, this message translates to:
  /// **'Select a time'**
  String get appointmentTimeHint;

  /// Validation message shown when no booking time has been selected.
  ///
  /// In en, this message translates to:
  /// **'Please select a time.'**
  String get appointmentTimeRequired;

  /// Validation message shown when the selected booking date and time is not in the future.
  ///
  /// In en, this message translates to:
  /// **'Please choose a date and time in the future.'**
  String get appointmentDateTimeFuture;

  /// Help text shown in the appointment date picker dialog.
  ///
  /// In en, this message translates to:
  /// **'Select appointment date'**
  String get appointmentDatePickerHelp;

  /// Help text shown in the appointment time picker dialog.
  ///
  /// In en, this message translates to:
  /// **'Select appointment time'**
  String get appointmentTimePickerHelp;

  /// Button label that submits the appointment booking request.
  ///
  /// In en, this message translates to:
  /// **'Book appointment'**
  String get appointmentBookingSubmitAction;

  /// Heading shown after an appointment is booked successfully.
  ///
  /// In en, this message translates to:
  /// **'Appointment booked'**
  String get appointmentBookingSuccessTitle;

  /// Supporting message shown after an appointment is booked successfully.
  ///
  /// In en, this message translates to:
  /// **'Your appointment has been booked.'**
  String get appointmentBookingSuccessMessage;

  /// Button label that closes the booking confirmation.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get appointmentBookingDoneAction;

  /// Appointment error explaining that no backend appointment service is configured.
  ///
  /// In en, this message translates to:
  /// **'The appointment service is not connected yet. Please try again later or contact the hospital.'**
  String get appointmentErrorBackendNotConfigured;

  /// Appointment error shown for network failures.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach the hospital service. Check your internet connection and try again.'**
  String get appointmentErrorNetwork;

  /// Appointment error shown when the backend rejects an appointment request as invalid.
  ///
  /// In en, this message translates to:
  /// **'The hospital service could not accept the appointment request. Please check the details and try again.'**
  String get appointmentErrorValidation;

  /// Appointment error shown when booking conflicts with the doctor's availability or an existing booking.
  ///
  /// In en, this message translates to:
  /// **'The selected doctor or time is no longer available. Please choose again.'**
  String get appointmentErrorConflict;

  /// Appointment error shown when cancellation is rejected because the appointment is not booked.
  ///
  /// In en, this message translates to:
  /// **'Only booked appointments can be cancelled.'**
  String get appointmentErrorCancelConflict;

  /// Appointment error shown when the signed-in patient cannot access the appointment.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this appointment.'**
  String get appointmentErrorForbidden;

  /// Appointment list error shown when the patient profile is missing on the backend.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your patient profile. Please sign out and sign in again.'**
  String get appointmentErrorNotFoundList;

  /// Booking error shown when the doctor or patient profile is missing on the backend.
  ///
  /// In en, this message translates to:
  /// **'The doctor or patient profile could not be found. Please go back and try again.'**
  String get appointmentErrorNotFoundBooking;

  /// Appointment error shown for backend server failures.
  ///
  /// In en, this message translates to:
  /// **'The hospital service is having trouble right now. Please try again in a moment.'**
  String get appointmentErrorServer;

  /// Appointment error shown when an appointment response cannot be validated.
  ///
  /// In en, this message translates to:
  /// **'The hospital service returned an unexpected response. Please try again or contact the hospital.'**
  String get appointmentErrorInvalidResponse;

  /// Generic appointment error shown for unexpected failures.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while managing appointments. Please try again.'**
  String get appointmentErrorUnknown;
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

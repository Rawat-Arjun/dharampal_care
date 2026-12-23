// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Dharampal Care';

  @override
  String get homeTagline => 'Your hospital, here for you.';

  @override
  String get homeComingSoonMessage => 'Patient services are coming soon.';

  @override
  String get homeServiceUnavailableMessage =>
      'This service will be available soon.';

  @override
  String get homeContinueButton => 'Continue';

  @override
  String get languageSelectorLabel => 'Choose language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get navHome => 'Home';

  @override
  String get navQueue => 'My Queue';

  @override
  String get navAppointments => 'Appointments';

  @override
  String get navRecords => 'Records';

  @override
  String get navProfile => 'Profile';

  @override
  String get queueTitle => 'My Queue';

  @override
  String get queuePlaceholder =>
      'Your queue number and status will appear here.';

  @override
  String get appointmentsTitle => 'Appointments';

  @override
  String get appointmentsPlaceholder => 'Your appointments will appear here.';

  @override
  String get recordsTitle => 'Records';

  @override
  String get recordsPlaceholder => 'Your medical records will appear here.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profilePlaceholder => 'Your profile details will appear here.';

  @override
  String get welcomeTitle => 'Welcome to Dharampal Care';

  @override
  String get welcomeDescription =>
      'Book appointments, check your place in the queue and keep your hospital records safe — all in one app.';

  @override
  String get loginAction => 'Login';

  @override
  String get createAccountAction => 'Create Account';

  @override
  String get continueAction => 'Continue';

  @override
  String get showPasswordTooltip => 'Show password';

  @override
  String get hidePasswordTooltip => 'Hide password';

  @override
  String get authPreviewNotice =>
      'Login and account creation are not connected yet. You can preview these screens now.';

  @override
  String get authNotConnectedMessage =>
      'This is only a preview. Login and account creation will be connected in a later milestone.';

  @override
  String get authMethodLoginHeading => 'How would you like to log in?';

  @override
  String get authMethodRegisterHeading =>
      'How would you like to create your account?';

  @override
  String get continueWithMobile => 'Continue with Mobile Number';

  @override
  String get continueWithEmail => 'Continue with Email';

  @override
  String get authMethodMobileDescription => 'Use your mobile number and OTP';

  @override
  String get authMethodEmailDescription =>
      'Use your email address and password';

  @override
  String get newPatientPrompt => 'New to Dharampal Care?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get fullNameRequired => 'Please enter your full name.';

  @override
  String get mobileNumberLabel => 'Mobile number';

  @override
  String get mobileNumberHint => '10-digit mobile number';

  @override
  String get mobileNumberRequired => 'Please enter your mobile number.';

  @override
  String get mobileNumberInvalid => 'Enter a valid 10-digit mobile number.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailRequired => 'Please enter your email address.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get passwordHelper => 'At least 8 characters';

  @override
  String get passwordRequired => 'Please enter your password.';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters.';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get confirmPasswordHint => 'Re-enter your password';

  @override
  String get confirmPasswordRequired => 'Please re-enter your password.';

  @override
  String get passwordMismatch => 'Passwords do not match.';

  @override
  String get mobileLoginHeading => 'Log in with your mobile number';

  @override
  String get mobileLoginSubtitle => 'Enter your mobile number to continue.';

  @override
  String get mobileRegistrationHeading => 'Register with your mobile number';

  @override
  String get mobileRegistrationSubtitle =>
      'Enter your name and mobile number to create your account.';

  @override
  String get otpTitle => 'Verify number';

  @override
  String get otpHeading => 'Verify your mobile number';

  @override
  String otpSubtitle(String mobileNumber) {
    return 'Enter the 6-digit code for +91 $mobileNumber.';
  }

  @override
  String get otpEditMobile => 'Edit mobile number';

  @override
  String get otpInputLabel => '6-digit OTP';

  @override
  String get otpRequired => 'Enter the 6-digit OTP.';

  @override
  String get otpResend => 'Resend OTP';

  @override
  String get otpResendUnavailable =>
      'Sending OTP is not available yet. No OTP has been sent.';

  @override
  String get otpVerifyAction => 'Verify';

  @override
  String get otpNotConnectedNotice =>
      'OTP verification is not available yet. No OTP has been sent. Mobile login will be connected in a later milestone.';

  @override
  String get emailLoginHeading => 'Log in with your email';

  @override
  String get emailLoginSubtitle => 'Enter your email and password to log in.';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get emailRegistrationHeading => 'Register with your email';

  @override
  String get emailRegistrationSubtitle =>
      'Create your patient account with your email.';

  @override
  String get forgotPasswordTitle => 'Forgot password?';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email address to request a password reset link.';

  @override
  String get sendResetLinkAction => 'Send reset link';

  @override
  String get passwordResetNotConnectedMessage =>
      'Password reset is not available yet. No email has been sent.';
}

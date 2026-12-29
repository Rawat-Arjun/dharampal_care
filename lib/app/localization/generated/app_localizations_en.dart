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
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeGreetingFallback => 'Welcome';

  @override
  String get homeGreetingSubtitle => 'Welcome back to Dharampal Care.';

  @override
  String get homeQuickActionsHeading => 'Quick actions';

  @override
  String get homeUpcomingAppointmentHeading => 'Upcoming appointment';

  @override
  String get homeNoUpcomingAppointmentTitle => 'No upcoming appointment';

  @override
  String get homeNoUpcomingAppointmentMessage =>
      'When you book an appointment, your next visit will appear here.';

  @override
  String get homeViewAllAppointmentsAction => 'View all appointments';

  @override
  String get homeSeeAllDoctorsAction => 'View all doctors';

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
  String get queueHeading => 'Your live queue';

  @override
  String get queueSubtitle => 'Track your token, position and estimated wait.';

  @override
  String get queueLoadingMessage => 'Loading your queue status...';

  @override
  String get queueEmptyTitle => 'No active queue';

  @override
  String get queueEmptyMessage =>
      'You do not have an active queue token right now. When hospital staff add you to a queue, your token will appear here.';

  @override
  String get queueRefreshAction => 'Refresh queue';

  @override
  String get queueErrorTitle => 'We couldn\'t load your queue';

  @override
  String get queueErrorBackendNotConfigured =>
      'The queue service is not connected yet. Please try again later or contact the hospital.';

  @override
  String get queueErrorNetwork =>
      'We couldn\'t reach the hospital service. Check your internet connection and try again.';

  @override
  String get queueErrorValidation =>
      'The hospital service could not complete the queue request. Please try again.';

  @override
  String get queueErrorForbidden =>
      'You do not have access to this queue entry.';

  @override
  String get queueErrorProfileNotFound =>
      'We couldn\'t find your patient profile. Please sign out and sign in again.';

  @override
  String get queueErrorNotFound =>
      'This queue entry could not be found. Refresh to see your latest queue status.';

  @override
  String get queueErrorServer =>
      'The hospital service is having trouble right now. Please try again in a moment.';

  @override
  String get queueErrorInvalidResponse =>
      'The hospital service returned an unexpected response. Please try again or contact the hospital.';

  @override
  String get queueErrorUnknown =>
      'Something went wrong while loading your queue. Please try again.';

  @override
  String queueTokenValue(int number) {
    return 'Token $number';
  }

  @override
  String get queuePositionLabel => 'Queue position';

  @override
  String queuePositionValue(int position) {
    return 'Position $position';
  }

  @override
  String get queuePositionUnavailable => 'Position not available right now.';

  @override
  String get queueEstimatedWaitLabel => 'Estimated waiting time';

  @override
  String queueEstimatedWaitValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get queuePriorityLabel => 'Priority';

  @override
  String get queuePriorityNormal => 'Normal';

  @override
  String get queuePriorityEmergency => 'Emergency';

  @override
  String get queueDateLabel => 'Queue date';

  @override
  String get queueStatusWaiting => 'Waiting';

  @override
  String get queueStatusCalled => 'Called';

  @override
  String get queueStatusServing => 'Now serving';

  @override
  String get queueStatusCompleted => 'Completed';

  @override
  String get queueStatusSkipped => 'Skipped';

  @override
  String get queueStatusCancelled => 'Cancelled';

  @override
  String get queueRecentStatusHeading => 'Recent queue status';

  @override
  String get queueTerminalCompletedMessage =>
      'Your visit for this token is complete.';

  @override
  String get queueTerminalSkippedMessage =>
      'This token was skipped in the queue.';

  @override
  String get queueTerminalCancelledMessage => 'This queue token was cancelled.';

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
  String get profileDetailsHeading => 'Patient details';

  @override
  String get profileCreationTitle => 'Create your profile';

  @override
  String get profileCreationSubtitle =>
      'Add your details to set up your patient profile at Dharampal Hospital.';

  @override
  String get profileFullNameInvalid =>
      'Enter your full name (2–100 characters).';

  @override
  String get profileDateOfBirthLabel => 'Date of birth';

  @override
  String get profileDateOfBirthHint => 'Select your date of birth';

  @override
  String get profileDateOfBirthRequired => 'Please select your date of birth.';

  @override
  String get profileGenderLabel => 'Gender';

  @override
  String get profileGenderMale => 'Male';

  @override
  String get profileGenderFemale => 'Female';

  @override
  String get profileGenderOther => 'Other';

  @override
  String get profileGenderRequired => 'Please select your gender.';

  @override
  String get profileCreateAction => 'Create profile';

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
  String otpResendCooldown(int seconds) {
    return 'Resend OTP in ${seconds}s';
  }

  @override
  String otpResentMessage(String mobileNumber) {
    return 'A new OTP has been sent to +91 $mobileNumber.';
  }

  @override
  String get otpVerifyAction => 'Verify';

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
  String get passwordResetSentMessage =>
      'If an account exists for that email, a password reset link has been sent.';

  @override
  String get sessionLoadingMessage => 'Checking your session...';

  @override
  String get profileLoadingMessage => 'Loading your patient profile...';

  @override
  String get sessionExpiredNotice =>
      'Your session has expired or is no longer valid. Please log in again.';

  @override
  String get profileErrorTitle => 'We couldn\'t load your profile';

  @override
  String get profileErrorBackendNotConfigured =>
      'The hospital patient profile service is not connected yet. Login cannot be completed until the hospital backend is configured.';

  @override
  String get profileErrorNetwork =>
      'We couldn\'t reach the hospital service. Check your internet connection and try again.';

  @override
  String get profileErrorValidation =>
      'The hospital service could not accept the patient profile request. Please contact the hospital.';

  @override
  String get profileErrorServer =>
      'The hospital service is having trouble right now. Please try again in a moment.';

  @override
  String get profileErrorInvalidResponse =>
      'The hospital service returned an unexpected response. Please try again or contact the hospital.';

  @override
  String get profileErrorUnknown =>
      'Something went wrong while loading your profile. Please try again.';

  @override
  String get retryAction => 'Try again';

  @override
  String get signOutAction => 'Sign out';

  @override
  String get loginMethodsHeading => 'Login methods';

  @override
  String get loginMethodsDescription =>
      'Use either method to access the same patient account.';

  @override
  String get emailMethodTitle => 'Email & password';

  @override
  String get mobileMethodTitle => 'Mobile number & OTP';

  @override
  String linkedEmailValue(String email) {
    return 'Linked: $email';
  }

  @override
  String linkedPhoneValue(String mobileNumber) {
    return 'Linked: +91 $mobileNumber';
  }

  @override
  String get linkEmailDescription =>
      'Add an email and password to this account';

  @override
  String get linkMobileDescription => 'Add a mobile number for OTP login';

  @override
  String get linkEmailTitle => 'Link email & password';

  @override
  String get linkEmailHeading => 'Add an email and password';

  @override
  String get linkEmailSubtitle =>
      'You will use this email and password to log in to the same patient account.';

  @override
  String get linkEmailAction => 'Link email';

  @override
  String get linkMobileTitle => 'Link mobile number';

  @override
  String get linkMobileHeading => 'Add a mobile number';

  @override
  String get linkMobileSubtitle =>
      'We will send a 6-digit OTP to verify this mobile number.';

  @override
  String get linkMobileAction => 'Send OTP';

  @override
  String get linkEmailSuccessMessage =>
      'Email and password linked to your account.';

  @override
  String get linkMobileSuccessMessage =>
      'Mobile number linked to your account.';

  @override
  String get bothMethodsLinkedMessage =>
      'Both login methods are linked to the same patient account.';

  @override
  String get authErrorConfigurationMissing =>
      'Firebase authentication is not configured in this build yet. Add the Firebase project configuration to enable login.';

  @override
  String get authErrorInvalidCredentials =>
      'The email or password is incorrect.';

  @override
  String get authErrorRegistrationFailed =>
      'We could not create an account with these details. If you already have an account, log in instead.';

  @override
  String get authErrorWeakPassword => 'Choose a stronger password.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get authErrorNetwork =>
      'Could not connect. Check your internet connection and try again.';

  @override
  String get authErrorUserDisabled =>
      'This account is disabled. Please contact the hospital.';

  @override
  String get authErrorCredentialInUse =>
      'This email or mobile number is already used by another account. For your safety, accounts are not merged automatically. Log in to that account separately.';

  @override
  String get authErrorProviderAlreadyLinked =>
      'This login method is already linked to your account.';

  @override
  String get authErrorRequiresRecentLogin =>
      'For your security, please log in again before making this change.';

  @override
  String get authErrorInvalidOtp =>
      'The OTP you entered is incorrect. Please check it and try again.';

  @override
  String get authErrorInvalidVerificationSession =>
      'The verification session is no longer valid. Request a new OTP.';

  @override
  String get authErrorOtpExpired => 'This OTP has expired. Request a new OTP.';

  @override
  String get authErrorQuotaExceeded =>
      'Too many verification attempts. Please try again later.';

  @override
  String get authErrorOperationNotAllowed =>
      'This login method is not enabled yet. Please contact the hospital.';

  @override
  String get authErrorVerificationTimeout =>
      'The verification timed out. Request a new OTP.';

  @override
  String get authErrorNotAuthenticated => 'Please log in again to continue.';

  @override
  String get authErrorOperationInProgress =>
      'Please wait for the current request to finish.';

  @override
  String get authErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get doctorsHeading => 'Doctors';

  @override
  String get doctorsSubtitle =>
      'Active doctors available at Dharampal Hospital.';

  @override
  String get doctorsLoadingMessage => 'Loading doctors...';

  @override
  String get doctorsEmptyTitle => 'No doctors available';

  @override
  String get doctorsEmptyMessage =>
      'Active doctors will appear here when available.';

  @override
  String get doctorsErrorTitle => 'We couldn\'t load doctors';

  @override
  String get doctorDetailTitle => 'Doctor details';

  @override
  String get doctorDetailLoadingMessage => 'Loading doctor details...';

  @override
  String get doctorDetailErrorTitle => 'We couldn\'t load doctor details';

  @override
  String get doctorNotFoundTitle => 'Doctor not found';

  @override
  String get doctorNotFoundMessage =>
      'This doctor is no longer available. Go back to see the current list of doctors.';

  @override
  String get doctorSpecializationLabel => 'Specialization';

  @override
  String get doctorConsultationDurationLabel => 'Consultation duration';

  @override
  String doctorConsultationDurationValue(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get doctorAvailabilityLabel => 'Availability';

  @override
  String get doctorAvailabilityActive => 'Active';

  @override
  String get doctorAvailabilityInactive => 'Inactive';

  @override
  String get doctorErrorBackendNotConfigured =>
      'The doctor directory is not connected yet. Please try again later or contact the hospital.';

  @override
  String get doctorErrorNetwork =>
      'We couldn\'t reach the hospital service. Check your internet connection and try again.';

  @override
  String get doctorErrorValidation =>
      'The hospital service could not accept the doctor request. Please try again.';

  @override
  String get doctorErrorServer =>
      'The hospital service is having trouble right now. Please try again in a moment.';

  @override
  String get doctorErrorInvalidResponse =>
      'The hospital service returned an unexpected response. Please try again or contact the hospital.';

  @override
  String get doctorErrorUnknown =>
      'Something went wrong while loading doctors. Please try again.';

  @override
  String get backAction => 'Back';

  @override
  String get doctorNotAvailableForBooking =>
      'This doctor is not currently available for booking.';

  @override
  String get appointmentsHeading => 'My appointments';

  @override
  String get appointmentsSubtitle =>
      'Your booked and past appointments at Dharampal Hospital.';

  @override
  String get appointmentsLoadingMessage => 'Loading appointments...';

  @override
  String get appointmentsEmptyTitle => 'No appointments yet';

  @override
  String get appointmentsEmptyMessage =>
      'Appointments you book will appear here.';

  @override
  String get appointmentsErrorTitle => 'We couldn\'t load appointments';

  @override
  String get appointmentsRefreshAction => 'Refresh';

  @override
  String get appointmentDetailTitle => 'Appointment details';

  @override
  String get appointmentDetailLoadingMessage =>
      'Loading appointment details...';

  @override
  String get appointmentDetailErrorTitle =>
      'We couldn\'t load appointment details';

  @override
  String get appointmentNotFoundTitle => 'Appointment not found';

  @override
  String get appointmentNotFoundMessage =>
      'This appointment is no longer available. Go back to see your appointments.';

  @override
  String get appointmentDoctorLabel => 'Doctor';

  @override
  String get appointmentDateTimeLabel => 'Date and time';

  @override
  String get appointmentDurationLabel => 'Duration';

  @override
  String appointmentDurationValue(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get appointmentStatusLabel => 'Status';

  @override
  String get appointmentStatusBooked => 'Booked';

  @override
  String get appointmentStatusCancelled => 'Cancelled';

  @override
  String get appointmentStatusCompleted => 'Completed';

  @override
  String get appointmentCancelAction => 'Cancel appointment';

  @override
  String get appointmentCancelConfirmTitle => 'Cancel this appointment?';

  @override
  String get appointmentCancelConfirmMessage =>
      'This will cancel your appointment. You can book a new appointment later.';

  @override
  String get appointmentCancelConfirmKeep => 'Keep appointment';

  @override
  String get appointmentCancelSuccessMessage => 'Appointment cancelled.';

  @override
  String get appointmentBookingTitle => 'Book appointment';

  @override
  String get appointmentBookingHeading => 'Choose a date and time';

  @override
  String get appointmentBookingSubtitle =>
      'Select when you would like to consult this doctor.';

  @override
  String get appointmentDateLabel => 'Date';

  @override
  String get appointmentDateHint => 'Select a date';

  @override
  String get appointmentDateRequired => 'Please select a date.';

  @override
  String get appointmentTimeLabel => 'Time';

  @override
  String get appointmentTimeHint => 'Select a time';

  @override
  String get appointmentTimeRequired => 'Please select a time.';

  @override
  String get appointmentDateTimeFuture =>
      'Please choose a date and time in the future.';

  @override
  String get appointmentDatePickerHelp => 'Select appointment date';

  @override
  String get appointmentTimePickerHelp => 'Select appointment time';

  @override
  String get appointmentBookingSubmitAction => 'Book appointment';

  @override
  String get appointmentBookingSuccessTitle => 'Appointment booked';

  @override
  String get appointmentBookingSuccessMessage =>
      'Your appointment has been booked.';

  @override
  String get appointmentBookingDoneAction => 'Done';

  @override
  String get appointmentErrorBackendNotConfigured =>
      'The appointment service is not connected yet. Please try again later or contact the hospital.';

  @override
  String get appointmentErrorNetwork =>
      'We couldn\'t reach the hospital service. Check your internet connection and try again.';

  @override
  String get appointmentErrorValidation =>
      'The hospital service could not accept the appointment request. Please check the details and try again.';

  @override
  String get appointmentErrorConflict =>
      'The selected doctor or time is no longer available. Please choose again.';

  @override
  String get appointmentErrorCancelConflict =>
      'Only booked appointments can be cancelled.';

  @override
  String get appointmentErrorForbidden =>
      'You do not have access to this appointment.';

  @override
  String get appointmentErrorNotFoundList =>
      'We couldn\'t find your patient profile. Please sign out and sign in again.';

  @override
  String get appointmentErrorNotFoundBooking =>
      'The doctor or patient profile could not be found. Please go back and try again.';

  @override
  String get appointmentErrorServer =>
      'The hospital service is having trouble right now. Please try again in a moment.';

  @override
  String get appointmentErrorInvalidResponse =>
      'The hospital service returned an unexpected response. Please try again or contact the hospital.';

  @override
  String get appointmentErrorUnknown =>
      'Something went wrong while managing appointments. Please try again.';
}

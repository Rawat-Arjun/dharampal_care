import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile_service.dart';

/// Localized text for a generic authentication failure.
String authErrorMessage(AuthErrorCode code, AppLocalizations l10n) {
  return switch (code) {
    AuthErrorCode.configurationMissing => l10n.authErrorConfigurationMissing,
    AuthErrorCode.invalidCredentials ||
    AuthErrorCode.userNotFound => l10n.authErrorInvalidCredentials,
    AuthErrorCode.emailAlreadyInUse => l10n.authErrorRegistrationFailed,
    AuthErrorCode.weakPassword => l10n.authErrorWeakPassword,
    AuthErrorCode.invalidEmail => l10n.emailInvalid,
    AuthErrorCode.tooManyRequests => l10n.authErrorTooManyRequests,
    AuthErrorCode.network => l10n.authErrorNetwork,
    AuthErrorCode.userDisabled => l10n.authErrorUserDisabled,
    AuthErrorCode.sessionExpired ||
    AuthErrorCode.notAuthenticated => l10n.authErrorNotAuthenticated,
    AuthErrorCode.invalidVerificationCode => l10n.authErrorInvalidOtp,
    AuthErrorCode.invalidVerificationId =>
      l10n.authErrorInvalidVerificationSession,
    AuthErrorCode.verificationExpired => l10n.authErrorOtpExpired,
    AuthErrorCode.verificationTimeout => l10n.authErrorVerificationTimeout,
    AuthErrorCode.quotaExceeded => l10n.authErrorQuotaExceeded,
    AuthErrorCode.invalidPhoneNumber => l10n.mobileNumberInvalid,
    AuthErrorCode.credentialAlreadyInUse => l10n.authErrorCredentialInUse,
    AuthErrorCode.providerAlreadyLinked => l10n.authErrorProviderAlreadyLinked,
    AuthErrorCode.requiresRecentLogin => l10n.authErrorRequiresRecentLogin,
    AuthErrorCode.operationNotAllowed => l10n.authErrorOperationNotAllowed,
    AuthErrorCode.operationInProgress => l10n.authErrorOperationInProgress,
    AuthErrorCode.unknown => l10n.authErrorUnknown,
  };
}

/// Login errors avoid revealing whether an email address has an account.
String signInErrorMessage(AuthErrorCode code, AppLocalizations l10n) {
  return switch (code) {
    AuthErrorCode.userNotFound ||
    AuthErrorCode.invalidCredentials => l10n.authErrorInvalidCredentials,
    AuthErrorCode.emailAlreadyInUse => l10n.authErrorInvalidCredentials,
    _ => authErrorMessage(code, l10n),
  };
}

/// Registration errors never confirm that an email is already registered.
String registrationErrorMessage(AuthErrorCode code, AppLocalizations l10n) {
  return switch (code) {
    AuthErrorCode.emailAlreadyInUse ||
    AuthErrorCode.credentialAlreadyInUse => l10n.authErrorRegistrationFailed,
    _ => authErrorMessage(code, l10n),
  };
}

/// Linking errors make it explicit that accounts are never merged silently.
String linkErrorMessage(AuthErrorCode code, AppLocalizations l10n) {
  return switch (code) {
    AuthErrorCode.emailAlreadyInUse ||
    AuthErrorCode.credentialAlreadyInUse => l10n.authErrorCredentialInUse,
    _ => authErrorMessage(code, l10n),
  };
}

/// Converts any thrown error into a localized safe message.
String authErrorMessageFor(
  Object error,
  AppLocalizations l10n, {
  String Function(AuthErrorCode code, AppLocalizations l10n)? mapCode,
}) {
  final String Function(AuthErrorCode, AppLocalizations) mapper =
      mapCode ?? authErrorMessage;
  if (error is AuthException) {
    return mapper(error.code, l10n);
  }
  return l10n.authErrorUnknown;
}

/// Localized text for a patient profile retrieval or creation failure.
String profileErrorMessage(
  PatientProfileErrorCode? code,
  AppLocalizations l10n,
) {
  return switch (code) {
    PatientProfileErrorCode.backendNotConfigured =>
      l10n.profileErrorBackendNotConfigured,
    PatientProfileErrorCode.network => l10n.profileErrorNetwork,
    PatientProfileErrorCode.validation => l10n.profileErrorValidation,
    PatientProfileErrorCode.server => l10n.profileErrorServer,
    PatientProfileErrorCode.invalidResponse => l10n.profileErrorInvalidResponse,
    PatientProfileErrorCode.unauthorized ||
    PatientProfileErrorCode.notFound ||
    PatientProfileErrorCode.unknown ||
    null => l10n.profileErrorUnknown,
  };
}

/// Converts an error thrown while creating a patient profile into a localized
/// message that is safe to show to the patient.
String profileErrorMessageFor(Object error, AppLocalizations l10n) {
  if (error is PatientProfileException) {
    return profileErrorMessage(error.code, l10n);
  }
  return authErrorMessageFor(error, l10n);
}

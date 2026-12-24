import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/features/auth/domain/auth_validators.dart';

/// Maps the rules in [AuthValidators] to localized form error messages.
String? validateFullName(String? value, AppLocalizations l10n) {
  return AuthValidators.isValidFullName(value) ? null : l10n.fullNameRequired;
}

String? validateMobileNumber(String? value, AppLocalizations l10n) {
  if (value == null || value.trim().isEmpty) {
    return l10n.mobileNumberRequired;
  }
  if (!AuthValidators.isValidIndianMobile(value)) {
    return l10n.mobileNumberInvalid;
  }
  return null;
}

String? validateEmail(String? value, AppLocalizations l10n) {
  if (value == null || value.trim().isEmpty) {
    return l10n.emailRequired;
  }
  if (!AuthValidators.isValidEmail(value)) {
    return l10n.emailInvalid;
  }
  return null;
}

String? validatePassword(String? value, AppLocalizations l10n) {
  if (value == null || value.isEmpty) {
    return l10n.passwordRequired;
  }
  if (!AuthValidators.isValidPassword(value)) {
    return l10n.passwordTooShort;
  }
  return null;
}

String? validateConfirmPassword(
  String? value,
  String password,
  AppLocalizations l10n,
) {
  if (value == null || value.isEmpty) {
    return l10n.confirmPasswordRequired;
  }
  if (!AuthValidators.passwordsMatch(password, value)) {
    return l10n.passwordMismatch;
  }
  return null;
}

String? validateOtp(String? value, AppLocalizations l10n) {
  return AuthValidators.isValidOtp(value) ? null : l10n.otpRequired;
}

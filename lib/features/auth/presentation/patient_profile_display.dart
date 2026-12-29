import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/features/auth/domain/auth_validators.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile.dart';

/// Formats a backend date-only value as `DD/MM/YYYY` without applying a
/// timezone offset, because [PatientProfile.dateOfBirth] is stored at UTC
/// midnight for the calendar date itself.
String formatPatientDate(DateTime date) {
  final String day = date.day.toString().padLeft(2, '0');
  final String month = date.month.toString().padLeft(2, '0');
  final String year = date.year.toString().padLeft(4, '0');
  return '$day/$month/$year';
}

/// Localized display label for a patient profile gender value.
String patientGenderLabel(PatientGender gender, AppLocalizations l10n) {
  return switch (gender) {
    PatientGender.male => l10n.profileGenderMale,
    PatientGender.female => l10n.profileGenderFemale,
    PatientGender.other => l10n.profileGenderOther,
  };
}

/// Formats a backend phone number for display, removing the Indian `+91`
/// country code and grouping the ten-digit mobile number.
String formatPatientPhoneNumber(String phoneNumber) {
  final String digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
  final String local = digits.length == 12 && digits.startsWith('91')
      ? digits.substring(2)
      : digits;
  return AuthValidators.formatIndianMobile(local);
}

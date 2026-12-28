import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';

/// Localized display label for a doctor's backend availability status.
String doctorAvailabilityLabel(
  DoctorAvailabilityStatus status,
  AppLocalizations l10n,
) {
  return switch (status) {
    DoctorAvailabilityStatus.active => l10n.doctorAvailabilityActive,
    DoctorAvailabilityStatus.inactive => l10n.doctorAvailabilityInactive,
  };
}

/// Formats the backend consultation duration in minutes for display.
String formatDoctorConsultationDuration(int minutes, AppLocalizations l10n) {
  return l10n.doctorConsultationDurationValue(minutes);
}

/// Localized, patient-safe message for a doctor request failure.
String doctorErrorMessage(DoctorErrorCode? code, AppLocalizations l10n) {
  return switch (code) {
    DoctorErrorCode.backendNotConfigured =>
      l10n.doctorErrorBackendNotConfigured,
    DoctorErrorCode.network => l10n.doctorErrorNetwork,
    DoctorErrorCode.validation => l10n.doctorErrorValidation,
    DoctorErrorCode.server => l10n.doctorErrorServer,
    DoctorErrorCode.invalidResponse => l10n.doctorErrorInvalidResponse,
    DoctorErrorCode.notFound => l10n.doctorNotFoundMessage,
    DoctorErrorCode.unauthorized => l10n.authErrorNotAuthenticated,
    DoctorErrorCode.unknown || null => l10n.doctorErrorUnknown,
  };
}

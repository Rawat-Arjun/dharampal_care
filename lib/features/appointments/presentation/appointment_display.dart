import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:flutter/material.dart';

/// Screen context used to choose an appointment error message.
enum AppointmentErrorContext { list, detail, booking, cancel }

/// Localized display label for an appointment's backend status.
String appointmentStatusLabel(AppointmentStatus status, AppLocalizations l10n) {
  return switch (status) {
    AppointmentStatus.booked => l10n.appointmentStatusBooked,
    AppointmentStatus.cancelled => l10n.appointmentStatusCancelled,
    AppointmentStatus.completed => l10n.appointmentStatusCompleted,
  };
}

/// Formats the backend appointment duration in minutes for display.
String formatAppointmentDuration(int minutes, AppLocalizations l10n) {
  return l10n.appointmentDurationValue(minutes);
}

/// Formats an appointment timestamp as a localized date and time.
String formatAppointmentDateTime(DateTime scheduledAt, BuildContext context) {
  final DateTime local = scheduledAt.toLocal();
  final MaterialLocalizations materialLocalizations = MaterialLocalizations.of(
    context,
  );
  final bool use24HourFormat =
      MediaQuery.maybeOf(context)?.alwaysUse24HourFormat ?? false;
  final String date = materialLocalizations.formatFullDate(local);
  final String time = materialLocalizations.formatTimeOfDay(
    TimeOfDay.fromDateTime(local),
    alwaysUse24HourFormat: use24HourFormat,
  );
  return '$date, $time';
}

/// Validates that a selected booking date-time is in the future.
///
/// Returns a localized validation message when [scheduledAt] is null or not
/// after [now], otherwise returns null.
String? validateAppointmentScheduledAt(
  DateTime? scheduledAt,
  DateTime now,
  AppLocalizations l10n,
) {
  if (scheduledAt == null || !scheduledAt.isAfter(now)) {
    return l10n.appointmentDateTimeFuture;
  }
  return null;
}

/// Localized, patient-safe message for an appointment request failure.
String appointmentErrorMessage(
  AppointmentErrorCode? code,
  AppLocalizations l10n, {
  AppointmentErrorContext context = AppointmentErrorContext.detail,
}) {
  return switch (code) {
    AppointmentErrorCode.backendNotConfigured =>
      l10n.appointmentErrorBackendNotConfigured,
    AppointmentErrorCode.network => l10n.appointmentErrorNetwork,
    AppointmentErrorCode.validation => l10n.appointmentErrorValidation,
    AppointmentErrorCode.conflict =>
      context == AppointmentErrorContext.cancel
          ? l10n.appointmentErrorCancelConflict
          : l10n.appointmentErrorConflict,
    AppointmentErrorCode.forbidden => l10n.appointmentErrorForbidden,
    AppointmentErrorCode.notFound => switch (context) {
      AppointmentErrorContext.list => l10n.appointmentErrorNotFoundList,
      AppointmentErrorContext.booking => l10n.appointmentErrorNotFoundBooking,
      AppointmentErrorContext.detail ||
      AppointmentErrorContext.cancel => l10n.appointmentNotFoundMessage,
    },
    AppointmentErrorCode.unauthorized => l10n.authErrorNotAuthenticated,
    AppointmentErrorCode.server => l10n.appointmentErrorServer,
    AppointmentErrorCode.invalidResponse =>
      l10n.appointmentErrorInvalidResponse,
    AppointmentErrorCode.unknown || null => l10n.appointmentErrorUnknown,
  };
}

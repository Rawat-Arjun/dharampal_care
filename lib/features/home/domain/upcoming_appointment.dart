import 'package:dharampal_care/features/appointments/domain/appointment.dart';

/// Returns the soonest booked appointment scheduled after [now].
///
/// Cancelled, completed, past and appointment-at-now entries are ignored. The
/// result is `null` when the patient has no upcoming booked appointment.
Appointment? findUpcomingAppointment(
  Iterable<Appointment> appointments, {
  required DateTime now,
}) {
  Appointment? upcoming;
  for (final Appointment appointment in appointments) {
    if (!appointment.isBooked || !appointment.scheduledAt.isAfter(now)) {
      continue;
    }
    if (upcoming == null ||
        appointment.scheduledAt.isBefore(upcoming.scheduledAt)) {
      upcoming = appointment;
    }
  }
  return upcoming;
}

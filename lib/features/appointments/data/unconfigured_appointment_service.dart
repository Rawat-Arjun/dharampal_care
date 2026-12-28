import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';

/// Fail-closed appointment service kept as a safe fallback when no backend or
/// repository is provided.
///
/// It never contacts a network or invents appointment data. Every request
/// fails with [AppointmentErrorCode.backendNotConfigured].
class UnconfiguredAppointmentService implements AppointmentService {
  const UnconfiguredAppointmentService();

  @override
  Future<List<Appointment>> listMyAppointments() {
    return Future<List<Appointment>>.error(
      const AppointmentException(AppointmentErrorCode.backendNotConfigured),
    );
  }

  @override
  Future<Appointment> getAppointmentById(String id) {
    return Future<Appointment>.error(
      const AppointmentException(AppointmentErrorCode.backendNotConfigured),
    );
  }

  @override
  Future<Appointment> bookAppointment({
    required String doctorId,
    required DateTime scheduledAt,
  }) {
    return Future<Appointment>.error(
      const AppointmentException(AppointmentErrorCode.backendNotConfigured),
    );
  }

  @override
  Future<Appointment> cancelAppointment(String id) {
    return Future<Appointment>.error(
      const AppointmentException(AppointmentErrorCode.backendNotConfigured),
    );
  }
}

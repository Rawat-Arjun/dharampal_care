import 'package:dharampal_care/features/appointments/domain/appointment.dart';

/// Failures returned by the appointment service.
enum AppointmentErrorCode {
  backendNotConfigured,
  unauthorized,
  forbidden,
  notFound,
  network,
  validation,
  conflict,
  server,
  invalidResponse,
  unknown,
}

/// Typed appointment service failure.
class AppointmentException implements Exception {
  const AppointmentException(this.code, {this.cause});

  final AppointmentErrorCode code;
  final Object? cause;

  @override
  String toString() => 'AppointmentException(${code.name})';
}

/// Backend boundary for the authenticated patient appointments API.
///
/// The backend identifies the patient from the verified Firebase ID token.
/// Implementations mirror the frozen endpoints:
/// - `GET /appointments/me`
/// - `GET /appointments/:id`
/// - `POST /appointments`
/// - `PATCH /appointments/:id/cancel`
abstract interface class AppointmentService {
  Future<List<Appointment>> listMyAppointments();

  Future<Appointment> getAppointmentById(String id);

  Future<Appointment> bookAppointment({
    required String doctorId,
    required DateTime scheduledAt,
  });

  Future<Appointment> cancelAppointment(String id);
}

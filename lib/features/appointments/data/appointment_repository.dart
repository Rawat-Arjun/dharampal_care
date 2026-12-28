// ignore_for_file: prefer_initializing_formals

import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:flutter/foundation.dart';

/// App-facing repository for the signed-in patient's appointments.
///
/// Wraps the [AppointmentService] boundary and notifies listeners after a
/// booking or cancellation so mounted appointment lists can refresh. It does
/// not connect appointments to the live queue.
class AppointmentRepository extends ChangeNotifier {
  AppointmentRepository({required AppointmentService service})
    : _service = service;

  final AppointmentService _service;

  Future<List<Appointment>> getMyAppointments() async {
    final List<Appointment> appointments = await _service.listMyAppointments();
    return List<Appointment>.unmodifiable(appointments);
  }

  Future<Appointment> getAppointmentById(String id) {
    return _service.getAppointmentById(id);
  }

  Future<Appointment> bookAppointment({
    required String doctorId,
    required DateTime scheduledAt,
  }) async {
    final Appointment appointment = await _service.bookAppointment(
      doctorId: doctorId,
      scheduledAt: scheduledAt,
    );
    notifyListeners();
    return appointment;
  }

  Future<Appointment> cancelAppointment(String id) async {
    final Appointment appointment = await _service.cancelAppointment(id);
    notifyListeners();
    return appointment;
  }
}

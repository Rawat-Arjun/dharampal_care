import 'dart:async';

import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';

const String fakeAppointmentId = '64b7f0c2a1b2c3d4e5f60720';
const String fakePatientId = '64b7f0c2a1b2c3d4e5f60721';
const String fakeDoctorId = '64b7f0c2a1b2c3d4e5f60718';

/// Builds a valid [Appointment] matching the backend contract for tests.
Appointment sampleAppointment({
  String id = fakeAppointmentId,
  String patientId = fakePatientId,
  String doctorId = fakeDoctorId,
  DateTime? scheduledAt,
  int durationMinutes = 20,
  AppointmentStatus status = AppointmentStatus.booked,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final DateTime created = createdAt ?? DateTime.utc(2026, 12, 27, 9, 30);
  return Appointment(
    id: id,
    patientId: patientId,
    doctorId: doctorId,
    scheduledAt: scheduledAt ?? DateTime.utc(2026, 12, 28, 10),
    durationMinutes: durationMinutes,
    status: status,
    createdAt: created,
    updatedAt: updatedAt ?? created,
  );
}

/// In-memory [AppointmentService] for tests.
class FakeAppointmentService implements AppointmentService {
  FakeAppointmentService({
    List<Appointment>? appointments,
    Map<String, Appointment>? details,
  }) : appointments = appointments ?? <Appointment>[sampleAppointment()] {
    for (final Appointment appointment in this.appointments) {
      (_details)[appointment.id] = appointment;
    }
    if (details != null) {
      _details.addAll(details);
    }
  }

  List<Appointment> appointments;
  final Map<String, Appointment> _details = <String, Appointment>{};

  Object? listError;
  Object? detailError;
  Object? bookError;
  Object? cancelError;

  Completer<void>? listGate;
  Completer<void>? detailGate;
  Completer<void>? bookGate;
  Completer<void>? cancelGate;

  Appointment? bookedAppointmentOverride;
  int bookingDurationMinutes = 20;

  int listCallCount = 0;
  int detailCallCount = 0;
  int bookCallCount = 0;
  int cancelCallCount = 0;
  final List<String> requestedAppointmentIds = <String>[];
  final List<String> cancelledAppointmentIds = <String>[];
  final List<({String doctorId, DateTime scheduledAt})> bookCalls =
      <({String doctorId, DateTime scheduledAt})>[];

  void _index(Appointment appointment) {
    _details[appointment.id] = appointment;
    final int index = appointments.indexWhere(
      (Appointment existing) => existing.id == appointment.id,
    );
    if (index >= 0) {
      appointments[index] = appointment;
    } else {
      appointments.add(appointment);
    }
  }

  @override
  Future<List<Appointment>> listMyAppointments() async {
    listCallCount++;
    if (listGate != null) {
      await listGate!.future;
    }
    if (listError != null) {
      throw listError!;
    }
    return List<Appointment>.of(appointments);
  }

  @override
  Future<Appointment> getAppointmentById(String id) async {
    detailCallCount++;
    requestedAppointmentIds.add(id);
    if (detailGate != null) {
      await detailGate!.future;
    }
    if (detailError != null) {
      throw detailError!;
    }
    final Appointment? appointment = _details[id];
    if (appointment != null) {
      return appointment;
    }
    for (final Appointment candidate in appointments) {
      if (candidate.id == id) {
        return candidate;
      }
    }
    throw const AppointmentException(AppointmentErrorCode.notFound);
  }

  @override
  Future<Appointment> bookAppointment({
    required String doctorId,
    required DateTime scheduledAt,
  }) async {
    bookCallCount++;
    bookCalls.add((doctorId: doctorId, scheduledAt: scheduledAt));
    if (bookGate != null) {
      await bookGate!.future;
    }
    if (bookError != null) {
      throw bookError!;
    }
    final DateTime created = DateTime.utc(2026, 12, 27, 9, 30);
    final Appointment appointment =
        bookedAppointmentOverride ??
        Appointment(
          id: fakeAppointmentId,
          patientId: fakePatientId,
          doctorId: doctorId,
          scheduledAt: scheduledAt.toUtc(),
          durationMinutes: bookingDurationMinutes,
          status: AppointmentStatus.booked,
          createdAt: created,
          updatedAt: created,
        );
    _index(appointment);
    return appointment;
  }

  @override
  Future<Appointment> cancelAppointment(String id) async {
    cancelCallCount++;
    cancelledAppointmentIds.add(id);
    if (cancelGate != null) {
      await cancelGate!.future;
    }
    if (cancelError != null) {
      throw cancelError!;
    }
    final Appointment? current = _details[id];
    if (current == null) {
      throw const AppointmentException(AppointmentErrorCode.notFound);
    }
    if (!current.isBooked) {
      throw const AppointmentException(AppointmentErrorCode.conflict);
    }
    final Appointment cancelled = Appointment(
      id: current.id,
      patientId: current.patientId,
      doctorId: current.doctorId,
      scheduledAt: current.scheduledAt,
      durationMinutes: current.durationMinutes,
      status: AppointmentStatus.cancelled,
      createdAt: current.createdAt,
      updatedAt: DateTime.utc(2026, 12, 27, 11),
    );
    _index(cancelled);
    return cancelled;
  }
}

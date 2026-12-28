import 'dart:async';

import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';

/// Builds a valid [Doctor] matching the backend contract for tests.
Doctor sampleDoctor({
  String id = '64b7f0c2a1b2c3d4e5f60718',
  String fullName = 'Dr. Ramesh Kumar',
  String specialization = 'Cardiology',
  int consultationDurationMinutes = 20,
  DoctorAvailabilityStatus availabilityStatus = DoctorAvailabilityStatus.active,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final DateTime created = createdAt ?? DateTime.utc(2026, 12, 27, 10);
  return Doctor(
    id: id,
    fullName: fullName,
    specialization: specialization,
    consultationDurationMinutes: consultationDurationMinutes,
    availabilityStatus: availabilityStatus,
    createdAt: created,
    updatedAt: updatedAt ?? created,
  );
}

/// In-memory [DoctorService] for tests.
class FakeDoctorService implements DoctorService {
  FakeDoctorService({List<Doctor>? doctors, Map<String, Doctor>? details})
    : doctors = doctors ?? <Doctor>[sampleDoctor()],
      details = details ?? <String, Doctor>{};

  List<Doctor> doctors;
  Map<String, Doctor> details;

  Object? listError;
  Object? detailError;
  Completer<void>? listGate;
  Completer<void>? detailGate;

  int listCallCount = 0;
  int detailCallCount = 0;
  final List<String> requestedDoctorIds = <String>[];

  @override
  Future<List<Doctor>> listDoctors() async {
    listCallCount++;
    if (listGate != null) {
      await listGate!.future;
    }
    if (listError != null) {
      throw listError!;
    }
    return List<Doctor>.of(doctors);
  }

  @override
  Future<Doctor> getDoctorById(String id) async {
    detailCallCount++;
    requestedDoctorIds.add(id);
    if (detailGate != null) {
      await detailGate!.future;
    }
    if (detailError != null) {
      throw detailError!;
    }
    final Doctor? explicit = details[id];
    if (explicit != null) {
      return explicit;
    }
    for (final Doctor doctor in doctors) {
      if (doctor.id == id) {
        return doctor;
      }
    }
    throw const DoctorException(DoctorErrorCode.notFound);
  }
}

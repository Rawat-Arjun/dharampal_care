// ignore_for_file: prefer_initializing_formals

import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';

/// App-facing repository for the doctor directory.
///
/// Wraps the [DoctorService] boundary and guarantees that the list shown to
/// patients contains only doctors whose backend availability is active. The
/// backend already filters `/doctors` to active doctors; filtering again keeps
/// the UI safe if that response ever includes an inactive entry.
class DoctorRepository {
  const DoctorRepository({required DoctorService service}) : _service = service;

  final DoctorService _service;

  Future<List<Doctor>> getActiveDoctors() async {
    final List<Doctor> doctors = await _service.listDoctors();
    return List<Doctor>.unmodifiable(
      doctors.where((Doctor doctor) => doctor.isActive),
    );
  }

  Future<Doctor> getDoctorById(String id) {
    return _service.getDoctorById(id);
  }
}

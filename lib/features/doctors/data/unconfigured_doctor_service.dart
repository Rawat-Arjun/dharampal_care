import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';

/// Fail-closed doctor service kept as a safe fallback when no backend or
/// repository is provided.
///
/// It never contacts a network or invents doctor data. Every request fails
/// with [DoctorErrorCode.backendNotConfigured].
class UnconfiguredDoctorService implements DoctorService {
  const UnconfiguredDoctorService();

  @override
  Future<List<Doctor>> listDoctors() {
    return Future<List<Doctor>>.error(
      const DoctorException(DoctorErrorCode.backendNotConfigured),
    );
  }

  @override
  Future<Doctor> getDoctorById(String id) {
    return Future<Doctor>.error(
      const DoctorException(DoctorErrorCode.backendNotConfigured),
    );
  }
}

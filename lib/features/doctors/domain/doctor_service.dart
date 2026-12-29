import 'package:dharampal_care/features/doctors/domain/doctor.dart';

/// Failures returned by the doctor service.
enum DoctorErrorCode {
  backendNotConfigured,
  unauthorized,
  notFound,
  network,
  validation,
  server,
  invalidResponse,
  unknown,
}

/// Typed doctor service failure.
class DoctorException implements Exception {
  const DoctorException(this.code, {this.cause});

  final DoctorErrorCode code;
  final Object? cause;

  @override
  String toString() => 'DoctorException(${code.name})';
}

/// Backend boundary for the authenticated doctor directory.
///
/// The backend identifies the caller from the verified Firebase ID token.
/// [listDoctors] mirrors `GET /doctors`, which returns active doctors, and
/// [getDoctorById] mirrors `GET /doctors/:id`.
abstract interface class DoctorService {
  Future<List<Doctor>> listDoctors();

  Future<Doctor> getDoctorById(String id);
}

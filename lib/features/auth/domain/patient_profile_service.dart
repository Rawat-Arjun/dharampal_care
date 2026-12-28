import 'package:dharampal_care/features/auth/domain/patient_profile.dart';

/// Failures returned by the patient profile service.
enum PatientProfileErrorCode {
  backendNotConfigured,
  unauthorized,
  notFound,
  network,
  validation,
  server,
  invalidResponse,
  unknown,
}

/// Typed patient profile service failure.
class PatientProfileException implements Exception {
  const PatientProfileException(this.code, {this.cause});

  final PatientProfileErrorCode code;
  final Object? cause;

  @override
  String toString() => 'PatientProfileException(${code.name})';
}

/// Backend boundary for the authenticated patient's profile.
///
/// The backend identifies the patient from the verified Firebase ID token;
/// implementations must never send or trust a client-supplied Firebase UID,
/// email or phone number. [getProfile] returns the existing profile or throws
/// [PatientProfileErrorCode.notFound] when the patient has not created one yet.
/// [createProfile] sends only the fields the patient is allowed to provide.
abstract interface class PatientProfileService {
  Future<PatientProfile> getProfile();

  Future<PatientProfile> createProfile({
    required String fullName,
    required DateTime dateOfBirth,
    required PatientGender gender,
  });
}

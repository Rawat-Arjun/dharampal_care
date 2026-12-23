import 'package:dharampal_care/features/auth/domain/patient_profile.dart';

/// Failures returned by the patient profile service.
enum PatientProfileErrorCode {
  backendNotConfigured,
  unauthorized,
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

/// Backend boundary for creating or retrieving the authenticated patient's
/// profile.
///
/// The Dharampal Hospital backend API contract was not present in the
/// workspace, so no HTTP endpoint is guessed or faked. A concrete
/// implementation must:
///
/// 1. Send [idToken] in the backend's expected `Authorization: Bearer` header.
/// 2. Let the backend verify the Firebase token and resolve the patient by the
///    verified Firebase UID; never trust a client-supplied UID.
/// 3. Create or retrieve exactly one patient profile for that UID, idempotently.
/// 4. Return only the contract's validated profile fields, or throw
///    [PatientProfileException] with the appropriate code for unauthorized,
///    network, validation, server or malformed responses.
abstract interface class PatientProfileService {
  Future<PatientProfile> getOrCreateProfile({required String idToken});
}

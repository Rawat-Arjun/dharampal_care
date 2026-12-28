import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile_service.dart';

/// Fail-closed profile service kept as a safe fallback when no backend is
/// configured.
///
/// It never contacts a network or invents an endpoint. Every request fails
/// with [PatientProfileErrorCode.backendNotConfigured], so the app cannot mark
/// a patient as authenticated or open the patient shell without a real profile.
class UnconfiguredPatientProfileService implements PatientProfileService {
  const UnconfiguredPatientProfileService();

  @override
  Future<PatientProfile> getProfile() {
    return Future<PatientProfile>.error(
      const PatientProfileException(
        PatientProfileErrorCode.backendNotConfigured,
      ),
    );
  }

  @override
  Future<PatientProfile> createProfile({
    required String fullName,
    required DateTime dateOfBirth,
    required PatientGender gender,
  }) {
    return Future<PatientProfile>.error(
      const PatientProfileException(
        PatientProfileErrorCode.backendNotConfigured,
      ),
    );
  }
}

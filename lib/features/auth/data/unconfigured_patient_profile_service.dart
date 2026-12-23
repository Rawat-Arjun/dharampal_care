import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile_service.dart';

/// Fail-closed profile service used until the Dharampal Hospital backend
/// contract and base URL are available.
///
/// It never contacts a network or invents an endpoint. Every request fails
/// with [PatientProfileErrorCode.backendNotConfigured], so the app cannot mark
/// a patient as authenticated or open the patient shell without a real profile.
class UnconfiguredPatientProfileService implements PatientProfileService {
  const UnconfiguredPatientProfileService();

  @override
  Future<PatientProfile> getOrCreateProfile({required String idToken}) {
    throw const PatientProfileException(
      PatientProfileErrorCode.backendNotConfigured,
    );
  }
}

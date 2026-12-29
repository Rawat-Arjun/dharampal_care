import 'package:dharampal_care/core/network/api_client.dart';
import 'package:dharampal_care/core/network/api_exception.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile_service.dart';

/// Patient profile service backed by the Dharampal Hospital `/patients/me`
/// API through the shared authenticated [ApiClient].
class ApiPatientProfileService implements PatientProfileService {
  const ApiPatientProfileService(this._apiClient);

  static const String _profilePath = '/patients/me';

  final ApiClient _apiClient;

  @override
  Future<PatientProfile> getProfile() async {
    try {
      final Object? response = await _apiClient.get(_profilePath);
      return _parseProfileResponse(response);
    } on ApiException catch (error) {
      throw _mapApiException(error);
    } on FormatException catch (error) {
      throw PatientProfileException(
        PatientProfileErrorCode.invalidResponse,
        cause: error,
      );
    }
  }

  @override
  Future<PatientProfile> createProfile({
    required String fullName,
    required DateTime dateOfBirth,
    required PatientGender gender,
  }) async {
    try {
      final Object? response = await _apiClient.post(
        _profilePath,
        body: <String, Object>{
          'fullName': fullName.trim(),
          'dateOfBirth': _formatDateOnly(dateOfBirth),
          'gender': gender.apiValue,
        },
      );
      return _parseProfileResponse(response);
    } on ApiException catch (error) {
      // The backend returns 409 if another request already created the profile.
      // Loading it makes profile creation safe to retry across devices.
      if (error.code == ApiErrorCode.validation && error.statusCode == 409) {
        return getProfile();
      }
      throw _mapApiException(error);
    } on FormatException catch (error) {
      throw PatientProfileException(
        PatientProfileErrorCode.invalidResponse,
        cause: error,
      );
    }
  }

  PatientProfile _parseProfileResponse(Object? response) {
    if (response is! Map<String, dynamic> || response['status'] != 'ok') {
      throw const FormatException('Unexpected patient profile response.');
    }
    final Object? patient = response['patient'];
    if (patient is! Map<String, dynamic>) {
      throw const FormatException('Patient profile payload is missing.');
    }
    return PatientProfile.fromJson(patient);
  }

  PatientProfileException _mapApiException(ApiException error) {
    final PatientProfileErrorCode code = switch (error.code) {
      ApiErrorCode.configuration =>
        PatientProfileErrorCode.backendNotConfigured,
      ApiErrorCode.unauthorized => PatientProfileErrorCode.unauthorized,
      ApiErrorCode.notFound => PatientProfileErrorCode.notFound,
      ApiErrorCode.network ||
      ApiErrorCode.timeout => PatientProfileErrorCode.network,
      ApiErrorCode.validation => PatientProfileErrorCode.validation,
      ApiErrorCode.server => PatientProfileErrorCode.server,
      ApiErrorCode.invalidResponse => PatientProfileErrorCode.invalidResponse,
      ApiErrorCode.forbidden ||
      ApiErrorCode.unknown => PatientProfileErrorCode.unknown,
    };
    return PatientProfileException(code, cause: error);
  }

  String _formatDateOnly(DateTime date) {
    final String year = date.year.toString().padLeft(4, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}

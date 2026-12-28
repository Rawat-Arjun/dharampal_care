import 'package:dharampal_care/core/network/api_client.dart';
import 'package:dharampal_care/core/network/api_exception.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';

/// Doctor service backed by the Dharampal Hospital `/doctors` API through the
/// shared authenticated [ApiClient].
class ApiDoctorService implements DoctorService {
  const ApiDoctorService(this._apiClient);

  static const String _doctorsPath = '/doctors';

  final ApiClient _apiClient;

  @override
  Future<List<Doctor>> listDoctors() async {
    try {
      final Object? response = await _apiClient.get(_doctorsPath);
      return _parseDoctorsResponse(response);
    } on ApiException catch (error) {
      throw _mapApiException(error);
    } on FormatException catch (error) {
      throw DoctorException(DoctorErrorCode.invalidResponse, cause: error);
    }
  }

  @override
  Future<Doctor> getDoctorById(String id) async {
    try {
      final Object? response = await _apiClient.get(
        '$_doctorsPath/${Uri.encodeComponent(id)}',
      );
      return _parseDoctorResponse(response);
    } on ApiException catch (error) {
      throw _mapApiException(error);
    } on FormatException catch (error) {
      throw DoctorException(DoctorErrorCode.invalidResponse, cause: error);
    }
  }

  List<Doctor> _parseDoctorsResponse(Object? response) {
    if (response is! Map<String, dynamic> || response['status'] != 'ok') {
      throw const FormatException('Unexpected doctor list response.');
    }
    final Object? rawDoctors = response['doctors'];
    if (rawDoctors is! List<dynamic>) {
      throw const FormatException('Doctor list payload is missing.');
    }
    return List<Doctor>.unmodifiable(
      rawDoctors.map((Object? rawDoctor) {
        if (rawDoctor is! Map<String, dynamic>) {
          throw const FormatException('Doctor entry must be an object.');
        }
        return Doctor.fromJson(rawDoctor);
      }),
    );
  }

  Doctor _parseDoctorResponse(Object? response) {
    if (response is! Map<String, dynamic> || response['status'] != 'ok') {
      throw const FormatException('Unexpected doctor response.');
    }
    final Object? rawDoctor = response['doctor'];
    if (rawDoctor is! Map<String, dynamic>) {
      throw const FormatException('Doctor payload is missing.');
    }
    return Doctor.fromJson(rawDoctor);
  }

  DoctorException _mapApiException(ApiException error) {
    final DoctorErrorCode code = switch (error.code) {
      ApiErrorCode.configuration => DoctorErrorCode.backendNotConfigured,
      ApiErrorCode.unauthorized => DoctorErrorCode.unauthorized,
      ApiErrorCode.notFound => DoctorErrorCode.notFound,
      ApiErrorCode.network || ApiErrorCode.timeout => DoctorErrorCode.network,
      ApiErrorCode.validation => DoctorErrorCode.validation,
      ApiErrorCode.server => DoctorErrorCode.server,
      ApiErrorCode.invalidResponse => DoctorErrorCode.invalidResponse,
      ApiErrorCode.forbidden || ApiErrorCode.unknown => DoctorErrorCode.unknown,
    };
    return DoctorException(code, cause: error);
  }
}

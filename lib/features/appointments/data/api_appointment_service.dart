import 'package:dharampal_care/core/network/api_client.dart';
import 'package:dharampal_care/core/network/api_exception.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';

/// Appointment service backed by the Dharampal Hospital patient appointment
/// APIs through the shared authenticated [ApiClient].
class ApiAppointmentService implements AppointmentService {
  const ApiAppointmentService(this._apiClient);

  static const String _appointmentsPath = '/appointments';
  static const String _myAppointmentsPath = '$_appointmentsPath/me';

  final ApiClient _apiClient;

  @override
  Future<List<Appointment>> listMyAppointments() async {
    try {
      final Object? response = await _apiClient.get(_myAppointmentsPath);
      return _parseAppointmentsResponse(response);
    } on ApiException catch (error) {
      throw _mapApiException(error);
    } on FormatException catch (error) {
      throw AppointmentException(
        AppointmentErrorCode.invalidResponse,
        cause: error,
      );
    }
  }

  @override
  Future<Appointment> getAppointmentById(String id) async {
    try {
      final Object? response = await _apiClient.get(_appointmentPath(id));
      return _parseAppointmentResponse(response);
    } on ApiException catch (error) {
      throw _mapApiException(error);
    } on FormatException catch (error) {
      throw AppointmentException(
        AppointmentErrorCode.invalidResponse,
        cause: error,
      );
    }
  }

  @override
  Future<Appointment> bookAppointment({
    required String doctorId,
    required DateTime scheduledAt,
  }) async {
    try {
      final Object? response = await _apiClient.post(
        _appointmentsPath,
        body: <String, Object>{
          'doctorId': doctorId,
          'scheduledAt': scheduledAt.toUtc().toIso8601String(),
        },
      );
      return _parseAppointmentResponse(response);
    } on ApiException catch (error) {
      throw _mapApiException(error);
    } on FormatException catch (error) {
      throw AppointmentException(
        AppointmentErrorCode.invalidResponse,
        cause: error,
      );
    }
  }

  @override
  Future<Appointment> cancelAppointment(String id) async {
    try {
      final Object? response = await _apiClient.patch(
        '${_appointmentPath(id)}/cancel',
      );
      return _parseAppointmentResponse(response);
    } on ApiException catch (error) {
      throw _mapApiException(error);
    } on FormatException catch (error) {
      throw AppointmentException(
        AppointmentErrorCode.invalidResponse,
        cause: error,
      );
    }
  }

  String _appointmentPath(String id) {
    return '$_appointmentsPath/${Uri.encodeComponent(id)}';
  }

  List<Appointment> _parseAppointmentsResponse(Object? response) {
    if (response is! Map<String, dynamic> || response['status'] != 'ok') {
      throw const FormatException('Unexpected appointment list response.');
    }
    final Object? rawAppointments = response['appointments'];
    if (rawAppointments is! List<dynamic>) {
      throw const FormatException('Appointment list payload is missing.');
    }
    return List<Appointment>.unmodifiable(
      rawAppointments.map((Object? rawAppointment) {
        if (rawAppointment is! Map<String, dynamic>) {
          throw const FormatException('Appointment entry must be an object.');
        }
        return Appointment.fromJson(rawAppointment);
      }),
    );
  }

  Appointment _parseAppointmentResponse(Object? response) {
    if (response is! Map<String, dynamic> || response['status'] != 'ok') {
      throw const FormatException('Unexpected appointment response.');
    }
    final Object? rawAppointment = response['appointment'];
    if (rawAppointment is! Map<String, dynamic>) {
      throw const FormatException('Appointment payload is missing.');
    }
    return Appointment.fromJson(rawAppointment);
  }

  AppointmentException _mapApiException(ApiException error) {
    final AppointmentErrorCode code = switch (error.code) {
      ApiErrorCode.configuration => AppointmentErrorCode.backendNotConfigured,
      ApiErrorCode.unauthorized => AppointmentErrorCode.unauthorized,
      ApiErrorCode.forbidden => AppointmentErrorCode.forbidden,
      ApiErrorCode.notFound => AppointmentErrorCode.notFound,
      ApiErrorCode.validation =>
        error.statusCode == 409
            ? AppointmentErrorCode.conflict
            : AppointmentErrorCode.validation,
      ApiErrorCode.network ||
      ApiErrorCode.timeout => AppointmentErrorCode.network,
      ApiErrorCode.server => AppointmentErrorCode.server,
      ApiErrorCode.invalidResponse => AppointmentErrorCode.invalidResponse,
      ApiErrorCode.unknown => AppointmentErrorCode.unknown,
    };
    return AppointmentException(code, cause: error);
  }
}

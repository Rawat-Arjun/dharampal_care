import 'package:flutter/foundation.dart';

/// Appointment statuses accepted by the Dharampal Hospital appointment API.
enum AppointmentStatus {
  booked('booked'),
  cancelled('cancelled'),
  completed('completed');

  const AppointmentStatus(this.apiValue);

  /// Value sent to and received from the backend.
  final String apiValue;

  /// Parses a backend appointment status, throwing [FormatException] for any
  /// value outside the frozen appointment contract.
  static AppointmentStatus fromApiValue(String value) {
    for (final AppointmentStatus status in values) {
      if (status.apiValue == value) {
        return status;
      }
    }
    throw FormatException('Unsupported appointment status: $value');
  }
}

/// Appointment as returned by the backend's patient appointment endpoints.
///
/// Only fields present in the backend contract are modelled here. The backend
/// owns patient ownership, status transitions and consultation duration.
@immutable
class Appointment {
  const Appointment({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.scheduledAt,
    required this.durationMinutes,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Parses and validates an `appointment` object from a backend response.
  ///
  /// Missing required fields, wrong types, invalid timestamps, non-positive
  /// durations or unknown statuses throw [FormatException] so the service
  /// reports `invalidResponse`.
  factory Appointment.fromJson(Map<String, dynamic> json) {
    final String id = _requireNonEmptyString(json, 'id');
    final String patientId = _requireNonEmptyString(json, 'patientId');
    final String doctorId = _requireNonEmptyString(json, 'doctorId');
    final DateTime scheduledAt = _parseTimestamp(json, 'scheduledAt');
    final Object? rawDuration = json['durationMinutes'];
    if (rawDuration is! int) {
      throw const FormatException(
        'Expected "durationMinutes" to be an integer.',
      );
    }
    if (rawDuration <= 0) {
      throw const FormatException('"durationMinutes" must be positive.');
    }
    final AppointmentStatus status = AppointmentStatus.fromApiValue(
      _requireString(json, 'status'),
    );
    final DateTime createdAt = _parseTimestamp(json, 'createdAt');
    final DateTime updatedAt = _parseTimestamp(json, 'updatedAt');

    return Appointment(
      id: id,
      patientId: patientId,
      doctorId: doctorId,
      scheduledAt: scheduledAt,
      durationMinutes: rawDuration,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  final String id;
  final String patientId;
  final String doctorId;
  final DateTime scheduledAt;
  final int durationMinutes;
  final AppointmentStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isBooked => status == AppointmentStatus.booked;
  bool get isCancelled => status == AppointmentStatus.cancelled;
  bool get isCompleted => status == AppointmentStatus.completed;

  static String _requireString(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value is! String) {
      throw FormatException('Expected "$key" to be a string.');
    }
    return value;
  }

  static String _requireNonEmptyString(Map<String, dynamic> json, String key) {
    final String value = _requireString(json, key).trim();
    if (value.isEmpty) {
      throw FormatException('Expected "$key" to be non-empty.');
    }
    return value;
  }

  static DateTime _parseTimestamp(Map<String, dynamic> json, String key) {
    final String value = _requireString(json, key);
    final DateTime? parsed = DateTime.tryParse(value);
    if (parsed == null) {
      throw FormatException('Expected "$key" to be an ISO-8601 timestamp.');
    }
    return parsed;
  }
}

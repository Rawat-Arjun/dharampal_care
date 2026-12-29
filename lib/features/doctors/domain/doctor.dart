import 'package:flutter/foundation.dart';

/// Availability values accepted by the Dharampal Hospital doctor API.
enum DoctorAvailabilityStatus {
  active('active'),
  inactive('inactive');

  const DoctorAvailabilityStatus(this.apiValue);

  /// Value sent to and received from the backend.
  final String apiValue;

  /// Parses a backend availability value, throwing [FormatException] for
  /// anything outside the frozen doctor contract.
  static DoctorAvailabilityStatus fromApiValue(String value) {
    for (final DoctorAvailabilityStatus status in values) {
      if (status.apiValue == value) {
        return status;
      }
    }
    throw FormatException('Unsupported doctor availability status: $value');
  }
}

/// Doctor as returned by the backend's `/doctors` and `/doctors/:id` endpoints.
///
/// Only fields present in the backend contract are modelled here; the app does
/// not invent profile details such as experience, fees or ratings.
@immutable
class Doctor {
  const Doctor({
    required this.id,
    required this.fullName,
    required this.specialization,
    required this.consultationDurationMinutes,
    required this.availabilityStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Parses and validates a `doctor` object from a backend response.
  ///
  /// Missing required fields, wrong types, invalid timestamps, out-of-range
  /// consultation durations or unknown availability values throw
  /// [FormatException] so the service reports `invalidResponse`.
  factory Doctor.fromJson(Map<String, dynamic> json) {
    final String id = _requireNonEmptyString(json, 'id');
    final String fullName = _requireNonEmptyString(json, 'fullName');
    final String specialization = _requireNonEmptyString(
      json,
      'specialization',
    );
    final Object? rawDuration = json['consultationDurationMinutes'];
    if (rawDuration is! int) {
      throw const FormatException(
        'Expected "consultationDurationMinutes" to be an integer.',
      );
    }
    if (rawDuration < 5 || rawDuration > 240) {
      throw const FormatException(
        'consultationDurationMinutes must be between 5 and 240.',
      );
    }
    final DoctorAvailabilityStatus availabilityStatus =
        DoctorAvailabilityStatus.fromApiValue(
          _requireString(json, 'availabilityStatus'),
        );
    final DateTime createdAt = _parseTimestamp(json, 'createdAt');
    final DateTime updatedAt = _parseTimestamp(json, 'updatedAt');

    return Doctor(
      id: id,
      fullName: fullName,
      specialization: specialization,
      consultationDurationMinutes: rawDuration,
      availabilityStatus: availabilityStatus,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  final String id;
  final String fullName;
  final String specialization;
  final int consultationDurationMinutes;
  final DoctorAvailabilityStatus availabilityStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isActive => availabilityStatus == DoctorAvailabilityStatus.active;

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

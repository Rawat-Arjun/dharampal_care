import 'package:flutter/foundation.dart';

/// Gender values accepted by the Dharampal Hospital patient profile API.
enum PatientGender {
  male('male'),
  female('female'),
  other('other');

  const PatientGender(this.apiValue);

  /// Value sent to and received from the backend.
  final String apiValue;

  /// Parses a backend gender value, throwing [FormatException] for anything
  /// outside the frozen patient profile contract.
  static PatientGender fromApiValue(String value) {
    for (final PatientGender gender in PatientGender.values) {
      if (gender.apiValue == value) {
        return gender;
      }
    }
    throw FormatException('Unsupported patient gender: $value');
  }
}

/// Authenticated patient's profile as returned by the backend's
/// `/patients/me` endpoint.
@immutable
class PatientProfile {
  const PatientProfile({
    required this.id,
    required this.firebaseUid,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    this.email,
    this.phoneNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Parses and validates the `patient` object from a backend response.
  ///
  /// Missing required fields, wrong types, invalid dates or unknown gender
  /// values throw [FormatException] so the service can report an
  /// `invalidResponse` error instead of accepting corrupted data.
  factory PatientProfile.fromJson(Map<String, dynamic> json) {
    final String id = _requireNonEmptyString(json, 'id');
    final String firebaseUid = _requireNonEmptyString(json, 'firebaseUid');
    final String fullName = _requireNonEmptyString(json, 'fullName');
    final DateTime dateOfBirth = _parseDateOfBirth(
      _requireString(json, 'dateOfBirth'),
    );
    final PatientGender gender = PatientGender.fromApiValue(
      _requireString(json, 'gender'),
    );
    final String? email = _optionalString(json, 'email');
    final String? phoneNumber = _optionalString(json, 'phoneNumber');
    final DateTime createdAt = _parseTimestamp(json, 'createdAt');
    final DateTime updatedAt = _parseTimestamp(json, 'updatedAt');

    return PatientProfile(
      id: id,
      firebaseUid: firebaseUid,
      fullName: fullName,
      dateOfBirth: dateOfBirth,
      gender: gender,
      email: email,
      phoneNumber: phoneNumber,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  final String id;
  final String firebaseUid;
  final String fullName;

  /// Date-only value normalized to UTC midnight.
  final DateTime dateOfBirth;
  final PatientGender gender;
  final String? email;
  final String? phoneNumber;
  final DateTime createdAt;
  final DateTime updatedAt;

  static String _requireString(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value is! String) {
      throw FormatException('Expected "$key" to be a string.');
    }
    return value;
  }

  static String _requireNonEmptyString(
    Map<String, dynamic> json,
    String key,
  ) {
    final String value = _requireString(json, key).trim();
    if (value.isEmpty) {
      throw FormatException('Expected "$key" to be non-empty.');
    }
    return value;
  }

  static String? _optionalString(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw FormatException('Expected "$key" to be a string when present.');
    }
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static DateTime _parseDateOfBirth(String value) {
    final RegExpMatch? match = RegExp(
      r'^(\d{4})-(\d{2})-(\d{2})$',
    ).firstMatch(value);
    if (match == null) {
      throw const FormatException(
        'dateOfBirth must be in YYYY-MM-DD format.',
      );
    }
    final int year = int.parse(match.group(1)!);
    final int month = int.parse(match.group(2)!);
    final int day = int.parse(match.group(3)!);
    final DateTime parsed = DateTime.utc(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      throw const FormatException('dateOfBirth must be a valid date.');
    }
    return parsed;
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

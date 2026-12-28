import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _validJson() {
  return <String, dynamic>{
    'id': '65f1a2b3c4d5e6f7a8b9c0d1',
    'firebaseUid': 'firebase-user-1',
    'fullName': 'Anita Sharma',
    'dateOfBirth': '1990-01-15',
    'gender': 'female',
    'email': 'anita@example.com',
    'phoneNumber': '+919876543210',
    'createdAt': '2024-01-02T03:04:05.000Z',
    'updatedAt': '2024-02-03T04:05:06.000Z',
  };
}

void main() {
  group('PatientGender', () {
    test('parses the contract enum values', () {
      expect(PatientGender.fromApiValue('male'), PatientGender.male);
      expect(PatientGender.fromApiValue('female'), PatientGender.female);
      expect(PatientGender.fromApiValue('other'), PatientGender.other);
    });

    test('rejects unknown values', () {
      expect(
        () => PatientGender.fromApiValue('unknown'),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('PatientProfile.fromJson', () {
    test('parses all fields from a backend patient payload', () {
      final PatientProfile profile = PatientProfile.fromJson(_validJson());

      expect(profile.id, '65f1a2b3c4d5e6f7a8b9c0d1');
      expect(profile.firebaseUid, 'firebase-user-1');
      expect(profile.fullName, 'Anita Sharma');
      expect(profile.dateOfBirth, DateTime.utc(1990, 1, 15));
      expect(profile.dateOfBirth.isUtc, isTrue);
      expect(profile.gender, PatientGender.female);
      expect(profile.email, 'anita@example.com');
      expect(profile.phoneNumber, '+919876543210');
      expect(profile.createdAt, DateTime.utc(2024, 1, 2, 3, 4, 5));
      expect(profile.updatedAt, DateTime.utc(2024, 2, 3, 4, 5, 6));
    });

    test('treats optional contact fields as nullable', () {
      final Map<String, dynamic> json = _validJson()
        ..remove('email')
        ..remove('phoneNumber');

      final PatientProfile profile = PatientProfile.fromJson(json);

      expect(profile.email, isNull);
      expect(profile.phoneNumber, isNull);
    });

    test('treats blank optional contact fields as missing', () {
      final Map<String, dynamic> json = _validJson()
        ..['email'] = '   '
        ..['phoneNumber'] = '';

      final PatientProfile profile = PatientProfile.fromJson(json);

      expect(profile.email, isNull);
      expect(profile.phoneNumber, isNull);
    });

    test('rejects missing or blank required identifiers', () {
      for (final String key in <String>['id', 'firebaseUid', 'fullName']) {
        final Map<String, dynamic> missing = _validJson()..remove(key);
        expect(
          () => PatientProfile.fromJson(missing),
          throwsA(isA<FormatException>()),
          reason: 'missing $key',
        );

        final Map<String, dynamic> blank = _validJson()..[key] = '   ';
        expect(
          () => PatientProfile.fromJson(blank),
          throwsA(isA<FormatException>()),
          reason: 'blank $key',
        );
      }
    });

    test('rejects invalid date of birth formats and calendar dates', () {
      for (final String value in <String>[
        '15-01-1990',
        '1990-1-15',
        '1990-02-30',
        'not-a-date',
      ]) {
        final Map<String, dynamic> json = _validJson()
          ..['dateOfBirth'] = value;
        expect(
          () => PatientProfile.fromJson(json),
          throwsA(isA<FormatException>()),
          reason: value,
        );
      }
    });

    test('rejects unsupported gender values', () {
      final Map<String, dynamic> json = _validJson()
        ..['gender'] = 'unspecified';
      expect(
        () => PatientProfile.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects non-string optional contact fields and bad timestamps', () {
      final Map<String, dynamic> badEmail = _validJson()..['email'] = 123;
      expect(
        () => PatientProfile.fromJson(badEmail),
        throwsA(isA<FormatException>()),
      );

      final Map<String, dynamic> badTimestamp = _validJson()
        ..['createdAt'] = 'not-a-timestamp';
      expect(
        () => PatientProfile.fromJson(badTimestamp),
        throwsA(isA<FormatException>()),
      );

      final Map<String, dynamic> missingUpdatedAt = _validJson()
        ..remove('updatedAt');
      expect(
        () => PatientProfile.fromJson(missingUpdatedAt),
        throwsA(isA<FormatException>()),
      );
    });
  });
}

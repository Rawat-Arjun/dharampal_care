import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

Map<String, dynamic> _validJson() => doctorJson();

void main() {
  group('Doctor.fromJson', () {
    test('parses all backend doctor fields', () {
      final Doctor doctor = Doctor.fromJson(_validJson());

      expect(doctor.id, '64b7f0c2a1b2c3d4e5f60718');
      expect(doctor.fullName, 'Dr. Ramesh Kumar');
      expect(doctor.specialization, 'Cardiology');
      expect(doctor.consultationDurationMinutes, 20);
      expect(doctor.availabilityStatus, DoctorAvailabilityStatus.active);
      expect(doctor.isActive, isTrue);
      expect(doctor.createdAt, DateTime.utc(2026, 12, 27, 10));
      expect(doctor.updatedAt, DateTime.utc(2026, 12, 27, 10));
    });

    test('parses inactive doctors and exposes isActive false', () {
      final Doctor doctor = Doctor.fromJson(
        doctorJson(availabilityStatus: 'inactive'),
      );

      expect(doctor.availabilityStatus, DoctorAvailabilityStatus.inactive);
      expect(doctor.isActive, isFalse);
    });

    test('trims text fields consistently with backend normalization', () {
      final Doctor doctor = Doctor.fromJson(
        doctorJson(
          fullName: '  Dr. Ramesh Kumar  ',
          specialization: '  Cardiology  ',
        ),
      );

      expect(doctor.fullName, 'Dr. Ramesh Kumar');
      expect(doctor.specialization, 'Cardiology');
    });

    test('rejects missing, empty and wrong-type fields', () {
      final Map<String, Map<String, dynamic>> invalidCases =
          <String, Map<String, dynamic>>{
            'missing id': doctorJson()..remove('id'),
            'empty id': doctorJson(id: '   '),
            'numeric id': <String, dynamic>{...doctorJson(), 'id': 123},
            'missing fullName': doctorJson()..remove('fullName'),
            'empty fullName': doctorJson(fullName: ''),
            'missing specialization': doctorJson()..remove('specialization'),
            'empty specialization': doctorJson(specialization: '  '),
            'missing duration': doctorJson()
              ..remove('consultationDurationMinutes'),
            'string duration': <String, dynamic>{
              ...doctorJson(),
              'consultationDurationMinutes': '20',
            },
            'decimal duration': <String, dynamic>{
              ...doctorJson(),
              'consultationDurationMinutes': 20.5,
            },
            'duration below backend minimum': doctorJson(
              consultationDurationMinutes: 4,
            ),
            'duration above backend maximum': doctorJson(
              consultationDurationMinutes: 241,
            ),
            'missing availability': doctorJson()..remove('availabilityStatus'),
            'unknown availability': doctorJson(availabilityStatus: 'busy'),
            'missing createdAt': doctorJson()..remove('createdAt'),
            'invalid createdAt': doctorJson(createdAt: 'not-a-date'),
            'missing updatedAt': doctorJson()..remove('updatedAt'),
            'invalid updatedAt': doctorJson(updatedAt: 'not-a-date'),
          };

      for (final MapEntry<String, Map<String, dynamic>> entry
          in invalidCases.entries) {
        expect(
          () => Doctor.fromJson(entry.value),
          throwsFormatException,
          reason: entry.key,
        );
      }
    });
  });
}

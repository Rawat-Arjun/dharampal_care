import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

void main() {
  group('AppointmentStatus', () {
    test('maps every backend status value', () {
      expect(
        AppointmentStatus.fromApiValue('booked'),
        AppointmentStatus.booked,
      );
      expect(
        AppointmentStatus.fromApiValue('cancelled'),
        AppointmentStatus.cancelled,
      );
      expect(
        AppointmentStatus.fromApiValue('completed'),
        AppointmentStatus.completed,
      );
      expect(
        AppointmentStatus.values.map((AppointmentStatus s) => s.apiValue),
        <String>['booked', 'cancelled', 'completed'],
      );
    });

    test('rejects unknown status values', () {
      expect(
        () => AppointmentStatus.fromApiValue('pending'),
        throwsFormatException,
      );
      expect(() => AppointmentStatus.fromApiValue(''), throwsFormatException);
    });
  });

  group('Appointment.fromJson', () {
    test('parses a valid backend appointment', () {
      final Appointment appointment = Appointment.fromJson(appointmentJson());

      expect(appointment.id, '64b7f0c2a1b2c3d4e5f60720');
      expect(appointment.patientId, '64b7f0c2a1b2c3d4e5f60721');
      expect(appointment.doctorId, '64b7f0c2a1b2c3d4e5f60718');
      expect(appointment.scheduledAt, DateTime.utc(2026, 12, 28, 10));
      expect(appointment.durationMinutes, 20);
      expect(appointment.status, AppointmentStatus.booked);
      expect(appointment.createdAt, DateTime.utc(2026, 12, 27, 9, 30));
      expect(appointment.updatedAt, DateTime.utc(2026, 12, 27, 9, 30));
      expect(appointment.isBooked, isTrue);
      expect(appointment.isCancelled, isFalse);
      expect(appointment.isCompleted, isFalse);
    });

    test('parses cancelled and completed appointments', () {
      final Appointment cancelled = Appointment.fromJson(
        appointmentJson(status: 'cancelled'),
      );
      final Appointment completed = Appointment.fromJson(
        appointmentJson(status: 'completed'),
      );

      expect(cancelled.isCancelled, isTrue);
      expect(cancelled.isBooked, isFalse);
      expect(completed.isCompleted, isTrue);
      expect(completed.isBooked, isFalse);
    });

    test('rejects invalid appointment payloads', () {
      final List<Map<String, dynamic>> invalidPayloads = <Map<String, dynamic>>[
        appointmentJson()..remove('id'),
        appointmentJson(id: ''),
        appointmentJson(id: '   '),
        appointmentJson()..remove('patientId'),
        appointmentJson(patientId: ''),
        appointmentJson()..remove('doctorId'),
        appointmentJson(doctorId: ''),
        appointmentJson()..remove('scheduledAt'),
        appointmentJson(scheduledAt: 'not-a-date'),
        appointmentJson()..remove('durationMinutes'),
        <String, dynamic>{...appointmentJson(), 'durationMinutes': '20'},
        appointmentJson(durationMinutes: 0),
        appointmentJson(durationMinutes: -5),
        appointmentJson(status: 'pending'),
        appointmentJson()..remove('status'),
        appointmentJson()..remove('createdAt'),
        appointmentJson(createdAt: 'bad'),
        appointmentJson()..remove('updatedAt'),
        appointmentJson(updatedAt: 'bad'),
        <String, dynamic>{...appointmentJson(), 'id': 123},
      ];

      for (final Map<String, dynamic> payload in invalidPayloads) {
        expect(
          () => Appointment.fromJson(payload),
          throwsFormatException,
          reason: '$payload',
        );
      }
    });
  });
}

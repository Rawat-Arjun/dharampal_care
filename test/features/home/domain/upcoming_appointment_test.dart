import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/home/domain/upcoming_appointment.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../appointments/fakes.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 12, 28, 9);

  group('findUpcomingAppointment', () {
    test('returns null when there are no appointments', () {
      expect(findUpcomingAppointment(<Appointment>[], now: now), isNull);
    });

    test('selects the soonest future booked appointment', () {
      final Appointment soon = sampleAppointment(
        id: 'soon',
        scheduledAt: DateTime.utc(2026, 12, 28, 10),
      );
      final Appointment later = sampleAppointment(
        id: 'later',
        scheduledAt: DateTime.utc(2026, 12, 29, 10),
      );

      expect(
        findUpcomingAppointment(<Appointment>[later, soon], now: now)?.id,
        'soon',
      );
    });

    test(
      'ignores cancelled, completed, past and current-time appointments',
      () {
        final List<Appointment> appointments = <Appointment>[
          sampleAppointment(
            id: 'cancelled',
            scheduledAt: DateTime.utc(2026, 12, 28, 9, 30),
            status: AppointmentStatus.cancelled,
          ),
          sampleAppointment(
            id: 'completed',
            scheduledAt: DateTime.utc(2026, 12, 28, 9, 45),
            status: AppointmentStatus.completed,
          ),
          sampleAppointment(
            id: 'past',
            scheduledAt: DateTime.utc(2026, 12, 28, 8),
          ),
          sampleAppointment(id: 'now', scheduledAt: now),
        ];

        expect(findUpcomingAppointment(appointments, now: now), isNull);
      },
    );

    test('returns the only valid future booked appointment', () {
      final Appointment appointment = sampleAppointment(
        id: 'upcoming',
        scheduledAt: DateTime.utc(2026, 12, 30, 11, 30),
      );

      expect(
        findUpcomingAppointment(<Appointment>[
          sampleAppointment(
            id: 'past',
            scheduledAt: DateTime.utc(2026, 12, 27, 11),
          ),
          appointment,
        ], now: now)?.id,
        'upcoming',
      );
    });
  });
}

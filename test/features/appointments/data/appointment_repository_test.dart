import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  group('AppointmentRepository', () {
    test('returns an unmodifiable appointment list from the service', () async {
      final FakeAppointmentService service = FakeAppointmentService(
        appointments: <Appointment>[
          sampleAppointment(),
          sampleAppointment(
            id: '64b7f0c2a1b2c3d4e5f60722',
            status: AppointmentStatus.cancelled,
          ),
        ],
      );
      final AppointmentRepository repository = AppointmentRepository(
        service: service,
      );

      final List<Appointment> appointments = await repository
          .getMyAppointments();

      expect(appointments, hasLength(2));
      expect(service.listCallCount, 1);
      expect(
        () => appointments.add(sampleAppointment()),
        throwsUnsupportedError,
      );
    });

    test('delegates detail, booking and cancellation to the service', () async {
      final FakeAppointmentService service = FakeAppointmentService();
      final AppointmentRepository repository = AppointmentRepository(
        service: service,
      );
      final DateTime scheduledAt = DateTime.utc(2026, 12, 30, 9);

      final Appointment detail = await repository.getAppointmentById(
        fakeAppointmentId,
      );
      expect(detail.id, fakeAppointmentId);
      expect(service.requestedAppointmentIds, <String>[fakeAppointmentId]);

      final Appointment booked = await repository.bookAppointment(
        doctorId: fakeDoctorId,
        scheduledAt: scheduledAt,
      );
      expect(booked.doctorId, fakeDoctorId);
      expect(booked.scheduledAt, scheduledAt);
      expect(service.bookCalls.single.doctorId, fakeDoctorId);
      expect(service.bookCalls.single.scheduledAt, scheduledAt);

      final Appointment cancelled = await repository.cancelAppointment(
        booked.id,
      );
      expect(cancelled.status, AppointmentStatus.cancelled);
      expect(service.cancelledAppointmentIds, <String>[booked.id]);
    });

    test(
      'notifies listeners after booking and cancellation only on success',
      () async {
        final FakeAppointmentService service = FakeAppointmentService();
        final AppointmentRepository repository = AppointmentRepository(
          service: service,
        );
        int notifications = 0;
        repository.addListener(() => notifications++);

        final Appointment booked = await repository.bookAppointment(
          doctorId: fakeDoctorId,
          scheduledAt: DateTime.utc(2026, 12, 30, 9),
        );
        expect(notifications, 1);

        await repository.cancelAppointment(booked.id);
        expect(notifications, 2);

        service.bookError = const AppointmentException(
          AppointmentErrorCode.conflict,
        );
        await expectLater(
          repository.bookAppointment(
            doctorId: fakeDoctorId,
            scheduledAt: DateTime.utc(2026, 12, 31, 9),
          ),
          throwsA(isA<AppointmentException>()),
        );
        expect(notifications, 2);

        await repository.getMyAppointments();
        await repository.getAppointmentById(fakeAppointmentId);
        expect(notifications, 2);
      },
    );

    test('propagates service failures', () async {
      final FakeAppointmentService service = FakeAppointmentService()
        ..listError = const AppointmentException(AppointmentErrorCode.network);
      final AppointmentRepository repository = AppointmentRepository(
        service: service,
      );

      await expectLater(
        repository.getMyAppointments(),
        throwsA(
          isA<AppointmentException>().having(
            (AppointmentException error) => error.code,
            'code',
            AppointmentErrorCode.network,
          ),
        ),
      );
    });
  });
}

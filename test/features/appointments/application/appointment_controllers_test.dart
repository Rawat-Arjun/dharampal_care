import 'dart:async';

import 'package:dharampal_care/features/appointments/application/appointment_booking_controller.dart';
import 'package:dharampal_care/features/appointments/application/appointment_detail_controller.dart';
import 'package:dharampal_care/features/appointments/application/appointment_list_controller.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../doctors/fakes.dart';
import '../fakes.dart';

void main() {
  group('AppointmentListController', () {
    test('loads appointments and becomes loaded', () async {
      final FakeAppointmentService service = FakeAppointmentService(
        appointments: <Appointment>[sampleAppointment()],
      );
      final AppointmentListController controller = AppointmentListController(
        repository: AppointmentRepository(service: service),
      );
      addTearDown(controller.dispose);

      final Future<void> loading = controller.load();
      expect(controller.status, AppointmentListStatus.loading);
      await loading;

      expect(controller.status, AppointmentListStatus.loaded);
      expect(controller.appointments, hasLength(1));
      expect(controller.error, isNull);
      expect(service.listCallCount, 1);
    });

    test('exposes loading and error then recovers on retry', () async {
      final FakeAppointmentService service = FakeAppointmentService()
        ..listError = const AppointmentException(AppointmentErrorCode.network);
      final AppointmentListController controller = AppointmentListController(
        repository: AppointmentRepository(service: service),
      );
      addTearDown(controller.dispose);

      await controller.load();
      expect(controller.status, AppointmentListStatus.error);
      expect(controller.error, AppointmentErrorCode.network);
      expect(controller.appointments, isEmpty);

      service.listError = null;
      await controller.retry();
      expect(controller.status, AppointmentListStatus.loaded);
      expect(controller.error, isNull);
      expect(controller.appointments, hasLength(1));
      expect(service.listCallCount, 2);
    });

    test('handles an empty list as loaded with no appointments', () async {
      final FakeAppointmentService service = FakeAppointmentService(
        appointments: <Appointment>[],
      );
      final AppointmentListController controller = AppointmentListController(
        repository: AppointmentRepository(service: service),
      );
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.status, AppointmentListStatus.loaded);
      expect(controller.appointments, isEmpty);
      expect(controller.error, isNull);
    });

    test('maps unexpected errors to unknown', () async {
      final _UnexpectedErrorService service = _UnexpectedErrorService();
      final AppointmentListController controller = AppointmentListController(
        repository: AppointmentRepository(service: service),
      );
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.status, AppointmentListStatus.error);
      expect(controller.error, AppointmentErrorCode.unknown);
    });

    test('ignores a stale response after a newer load starts', () async {
      final FakeAppointmentService service = FakeAppointmentService();
      final Completer<void> firstGate = Completer<void>();
      final Completer<void> secondGate = Completer<void>();
      service.listGate = firstGate;
      final AppointmentListController controller = AppointmentListController(
        repository: AppointmentRepository(service: service),
      );
      addTearDown(controller.dispose);

      final Future<void> firstLoad = controller.load();
      service.listGate = secondGate;
      final Future<void> secondLoad = controller.retry();

      service.appointments = <Appointment>[
        sampleAppointment(id: '64b7f0c2a1b2c3d4e5f60723'),
      ];
      secondGate.complete();
      await secondLoad;
      expect(controller.appointments.single.id, '64b7f0c2a1b2c3d4e5f60723');

      service.appointments = <Appointment>[sampleAppointment()];
      firstGate.complete();
      await firstLoad;
      expect(controller.appointments.single.id, '64b7f0c2a1b2c3d4e5f60723');
    });

    test(
      'reloads when the repository reports a booking or cancellation',
      () async {
        final FakeAppointmentService service = FakeAppointmentService(
          appointments: <Appointment>[],
        );
        final AppointmentRepository repository = AppointmentRepository(
          service: service,
        );
        final AppointmentListController controller = AppointmentListController(
          repository: repository,
        );
        addTearDown(controller.dispose);
        await controller.load();
        expect(controller.appointments, isEmpty);

        await repository.bookAppointment(
          doctorId: fakeDoctorId,
          scheduledAt: DateTime.utc(2026, 12, 30, 9),
        );
        await pumpEventQueue();

        expect(service.listCallCount, 2);
        expect(controller.status, AppointmentListStatus.loaded);
        expect(controller.appointments, hasLength(1));
        expect(controller.appointments.single.status, AppointmentStatus.booked);
      },
    );

    test('does not notify after dispose and ignores late responses', () async {
      final FakeAppointmentService service = FakeAppointmentService();
      final Completer<void> gate = Completer<void>();
      service.listGate = gate;
      final AppointmentListController controller = AppointmentListController(
        repository: AppointmentRepository(service: service),
      );
      int notifications = 0;
      controller.addListener(() => notifications++);

      final Future<void> load = controller.load();
      final int beforeDispose = notifications;
      controller.dispose();
      gate.complete();
      await load;

      expect(notifications, beforeDispose);
    });
  });

  group('AppointmentDetailController', () {
    test('loads appointment and enriches doctor details', () async {
      final FakeAppointmentService appointmentService =
          FakeAppointmentService();
      final FakeDoctorService doctorService = FakeDoctorService();
      final AppointmentDetailController controller =
          AppointmentDetailController(
            repository: AppointmentRepository(service: appointmentService),
            doctorRepository: DoctorRepository(service: doctorService),
            appointmentId: fakeAppointmentId,
          );
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.status, AppointmentDetailStatus.loaded);
      expect(controller.appointment?.id, fakeAppointmentId);
      expect(controller.doctor?.fullName, 'Dr. Ramesh Kumar');
      expect(doctorService.requestedDoctorIds, <String>[fakeDoctorId]);
    });

    test('still loads the appointment when doctor enrichment fails', () async {
      final FakeAppointmentService appointmentService =
          FakeAppointmentService();
      final FakeDoctorService doctorService = FakeDoctorService()
        ..detailError = const DoctorException(DoctorErrorCode.notFound);
      final AppointmentDetailController controller =
          AppointmentDetailController(
            repository: AppointmentRepository(service: appointmentService),
            doctorRepository: DoctorRepository(service: doctorService),
            appointmentId: fakeAppointmentId,
          );
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.status, AppointmentDetailStatus.loaded);
      expect(controller.appointment?.id, fakeAppointmentId);
      expect(controller.doctor, isNull);
    });

    test('exposes notFound and retries detail', () async {
      final FakeAppointmentService service = FakeAppointmentService()
        ..detailError = const AppointmentException(
          AppointmentErrorCode.notFound,
        );
      final AppointmentDetailController controller =
          AppointmentDetailController(
            repository: AppointmentRepository(service: service),
            appointmentId: fakeAppointmentId,
          );
      addTearDown(controller.dispose);

      await controller.load();
      expect(controller.status, AppointmentDetailStatus.error);
      expect(controller.error, AppointmentErrorCode.notFound);
      expect(controller.appointment, isNull);

      service.detailError = null;
      await controller.retry();
      expect(controller.status, AppointmentDetailStatus.loaded);
      expect(controller.appointment, isNotNull);
      expect(service.detailCallCount, 2);
    });

    test('cancels a booked appointment and updates its status', () async {
      final FakeAppointmentService service = FakeAppointmentService();
      final AppointmentDetailController controller =
          AppointmentDetailController(
            repository: AppointmentRepository(service: service),
            appointmentId: fakeAppointmentId,
          );
      addTearDown(controller.dispose);
      await controller.load();

      final Completer<void> gate = Completer<void>();
      service.cancelGate = gate;
      final Future<void> cancelling = controller.cancel();

      expect(controller.isCancelling, isTrue);
      expect(controller.cancelError, isNull);
      expect(controller.cancelSucceeded, isFalse);

      gate.complete();
      await cancelling;

      expect(controller.isCancelling, isFalse);
      expect(controller.cancelSucceeded, isTrue);
      expect(controller.appointment?.status, AppointmentStatus.cancelled);
      expect(service.cancelledAppointmentIds, <String>[fakeAppointmentId]);
    });

    test(
      'exposes cancellation conflict and keeps the booked appointment',
      () async {
        final FakeAppointmentService service = FakeAppointmentService()
          ..cancelError = const AppointmentException(
            AppointmentErrorCode.conflict,
          );
        final AppointmentDetailController controller =
            AppointmentDetailController(
              repository: AppointmentRepository(service: service),
              appointmentId: fakeAppointmentId,
            );
        addTearDown(controller.dispose);
        await controller.load();

        await controller.cancel();

        expect(controller.isCancelling, isFalse);
        expect(controller.cancelError, AppointmentErrorCode.conflict);
        expect(controller.cancelSucceeded, isFalse);
        expect(controller.appointment?.status, AppointmentStatus.booked);

        controller.clearCancelError();
        expect(controller.cancelError, isNull);
      },
    );

    test('does not cancel an appointment that is not booked', () async {
      final FakeAppointmentService service = FakeAppointmentService(
        appointments: <Appointment>[
          sampleAppointment(status: AppointmentStatus.cancelled),
        ],
      );
      final AppointmentDetailController controller =
          AppointmentDetailController(
            repository: AppointmentRepository(service: service),
            appointmentId: fakeAppointmentId,
          );
      addTearDown(controller.dispose);
      await controller.load();

      await controller.cancel();

      expect(service.cancelCallCount, 0);
      expect(controller.cancelSucceeded, isFalse);
    });

    test('ignores late responses after dispose', () async {
      final FakeAppointmentService service = FakeAppointmentService();
      final Completer<void> gate = Completer<void>();
      service.detailGate = gate;
      final AppointmentDetailController controller =
          AppointmentDetailController(
            repository: AppointmentRepository(service: service),
            appointmentId: fakeAppointmentId,
          );
      int notifications = 0;
      controller.addListener(() => notifications++);

      final Future<void> load = controller.load();
      final int beforeDispose = notifications;
      controller.dispose();
      gate.complete();
      await load;

      expect(notifications, beforeDispose);
    });
  });

  group('AppointmentBookingController', () {
    test('submits booking, exposes loading and stores the result', () async {
      final FakeAppointmentService service = FakeAppointmentService();
      final AppointmentBookingController controller =
          AppointmentBookingController(
            repository: AppointmentRepository(service: service),
          );
      addTearDown(controller.dispose);
      final Completer<void> gate = Completer<void>();
      service.bookGate = gate;
      final DateTime scheduledAt = DateTime.utc(2026, 12, 30, 9);

      final Future<bool> submit = controller.submit(
        doctorId: fakeDoctorId,
        scheduledAt: scheduledAt,
      );
      expect(controller.isSubmitting, isTrue);
      expect(controller.error, isNull);

      gate.complete();
      expect(await submit, isTrue);

      expect(controller.isSubmitting, isFalse);
      expect(controller.error, isNull);
      expect(controller.bookedAppointment?.doctorId, fakeDoctorId);
      expect(controller.bookedAppointment?.scheduledAt, scheduledAt);
      expect(service.bookCalls.single.doctorId, fakeDoctorId);
    });

    test('exposes booking error and clears it on retry', () async {
      final FakeAppointmentService service = FakeAppointmentService()
        ..bookError = const AppointmentException(AppointmentErrorCode.conflict);
      final AppointmentBookingController controller =
          AppointmentBookingController(
            repository: AppointmentRepository(service: service),
          );
      addTearDown(controller.dispose);
      final DateTime scheduledAt = DateTime.utc(2026, 12, 30, 9);

      expect(
        await controller.submit(
          doctorId: fakeDoctorId,
          scheduledAt: scheduledAt,
        ),
        isFalse,
      );
      expect(controller.isSubmitting, isFalse);
      expect(controller.error, AppointmentErrorCode.conflict);
      expect(controller.bookedAppointment, isNull);

      service.bookError = null;
      expect(
        await controller.submit(
          doctorId: fakeDoctorId,
          scheduledAt: scheduledAt,
        ),
        isTrue,
      );
      expect(controller.error, isNull);
      expect(controller.bookedAppointment, isNotNull);
      expect(service.bookCallCount, 2);
    });

    test(
      'maps unexpected errors to unknown and ignores disposed result',
      () async {
        final _UnexpectedBookingService service = _UnexpectedBookingService();
        final AppointmentBookingController controller =
            AppointmentBookingController(
              repository: AppointmentRepository(service: service),
            );
        addTearDown(controller.dispose);

        expect(
          await controller.submit(
            doctorId: fakeDoctorId,
            scheduledAt: DateTime.utc(2026, 12, 30, 9),
          ),
          isFalse,
        );
        expect(controller.error, AppointmentErrorCode.unknown);

        final FakeAppointmentService delayedService = FakeAppointmentService();
        final Completer<void> gate = Completer<void>();
        delayedService.bookGate = gate;
        final AppointmentBookingController disposedController =
            AppointmentBookingController(
              repository: AppointmentRepository(service: delayedService),
            );
        final Future<bool> submit = disposedController.submit(
          doctorId: fakeDoctorId,
          scheduledAt: DateTime.utc(2026, 12, 30, 9),
        );
        disposedController.dispose();
        gate.complete();
        expect(await submit, isFalse);
      },
    );
  });
}

class _UnexpectedErrorService extends FakeAppointmentService {
  @override
  Future<List<Appointment>> listMyAppointments() async {
    throw StateError('unexpected');
  }
}

class _UnexpectedBookingService extends FakeAppointmentService {
  @override
  Future<Appointment> bookAppointment({
    required String doctorId,
    required DateTime scheduledAt,
  }) async {
    throw StateError('unexpected');
  }
}

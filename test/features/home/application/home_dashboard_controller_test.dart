import 'package:dharampal_care/features/appointments/application/appointment_list_controller.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:dharampal_care/features/doctors/application/doctor_list_controller.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';
import 'package:dharampal_care/features/home/application/home_dashboard_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../appointments/fakes.dart';
import '../../doctors/fakes.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 12, 28, 9);

  HomeDashboardController createController({
    FakeDoctorService? doctorService,
    FakeAppointmentService? appointmentService,
    AppointmentRepository? appointmentRepository,
  }) {
    final HomeDashboardController controller = HomeDashboardController(
      doctorRepository: DoctorRepository(
        service: doctorService ?? FakeDoctorService(),
      ),
      appointmentRepository:
          appointmentRepository ??
          AppointmentRepository(
            service: appointmentService ?? FakeAppointmentService(),
          ),
      clock: () => now,
    );
    addTearDown(controller.dispose);
    return controller;
  }

  group('HomeDashboardController', () {
    test(
      'loads doctors and appointments and selects the upcoming visit',
      () async {
        final FakeDoctorService doctorService = FakeDoctorService();
        final FakeAppointmentService appointmentService =
            FakeAppointmentService(
              appointments: <Appointment>[
                sampleAppointment(
                  id: 'later',
                  scheduledAt: DateTime.utc(2026, 12, 29, 10),
                ),
                sampleAppointment(
                  id: 'soon',
                  scheduledAt: DateTime.utc(2026, 12, 28, 10),
                ),
                sampleAppointment(
                  id: 'cancelled',
                  scheduledAt: DateTime.utc(2026, 12, 28, 9, 30),
                  status: AppointmentStatus.cancelled,
                ),
              ],
            );
        final HomeDashboardController controller = createController(
          doctorService: doctorService,
          appointmentService: appointmentService,
        );

        await controller.load();

        expect(controller.doctors.status, DoctorListStatus.loaded);
        expect(controller.doctors.doctors, hasLength(1));
        expect(controller.appointments.status, AppointmentListStatus.loaded);
        expect(controller.appointments.appointments, hasLength(3));
        expect(controller.upcomingAppointment?.id, 'soon');
        expect(doctorService.listCallCount, 1);
        expect(appointmentService.listCallCount, 1);
      },
    );

    test(
      'keeps sections independent when doctors fail and retry only doctors',
      () async {
        final FakeDoctorService doctorService = FakeDoctorService()
          ..listError = const DoctorException(DoctorErrorCode.network);
        final FakeAppointmentService appointmentService =
            FakeAppointmentService(
              appointments: <Appointment>[
                sampleAppointment(
                  id: 'upcoming',
                  scheduledAt: DateTime.utc(2026, 12, 28, 10),
                ),
              ],
            );
        final HomeDashboardController controller = createController(
          doctorService: doctorService,
          appointmentService: appointmentService,
        );

        await controller.load();

        expect(controller.doctors.status, DoctorListStatus.error);
        expect(controller.doctors.error, DoctorErrorCode.network);
        expect(controller.appointments.status, AppointmentListStatus.loaded);
        expect(controller.upcomingAppointment?.id, 'upcoming');

        doctorService.listError = null;
        await controller.retryDoctors();

        expect(controller.doctors.status, DoctorListStatus.loaded);
        expect(controller.doctors.doctors, hasLength(1));
        expect(doctorService.listCallCount, 2);
        expect(appointmentService.listCallCount, 1);
      },
    );

    test(
      'keeps sections independent when appointments fail and retry only appointments',
      () async {
        final FakeDoctorService doctorService = FakeDoctorService();
        final FakeAppointmentService appointmentService =
            FakeAppointmentService()
              ..listError = const AppointmentException(
                AppointmentErrorCode.server,
              );
        final HomeDashboardController controller = createController(
          doctorService: doctorService,
          appointmentService: appointmentService,
        );

        await controller.load();

        expect(controller.doctors.status, DoctorListStatus.loaded);
        expect(controller.doctors.doctors, hasLength(1));
        expect(controller.appointments.status, AppointmentListStatus.error);
        expect(controller.appointments.error, AppointmentErrorCode.server);
        expect(controller.upcomingAppointment, isNull);

        appointmentService.listError = null;
        await controller.retryAppointments();

        expect(controller.appointments.status, AppointmentListStatus.loaded);
        expect(controller.appointments.error, isNull);
        expect(appointmentService.listCallCount, 2);
        expect(doctorService.listCallCount, 1);
      },
    );

    test('refreshes appointments after a booking is reported', () async {
      final FakeDoctorService doctorService = FakeDoctorService();
      final FakeAppointmentService appointmentService = FakeAppointmentService(
        appointments: <Appointment>[],
      );
      final AppointmentRepository appointmentRepository = AppointmentRepository(
        service: appointmentService,
      );
      final HomeDashboardController controller = createController(
        doctorService: doctorService,
        appointmentRepository: appointmentRepository,
      );

      await controller.load();
      expect(controller.upcomingAppointment, isNull);

      await appointmentRepository.bookAppointment(
        doctorId: fakeDoctorId,
        scheduledAt: DateTime.utc(2026, 12, 28, 10),
      );
      await pumpEventQueue();

      expect(appointmentService.listCallCount, 2);
      expect(controller.appointments.appointments, hasLength(1));
      expect(controller.upcomingAppointment, isNotNull);
      expect(doctorService.listCallCount, 1);
    });
  });
}

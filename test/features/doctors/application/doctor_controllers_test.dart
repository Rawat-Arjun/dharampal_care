import 'dart:async';

import 'package:dharampal_care/features/doctors/application/doctor_detail_controller.dart';
import 'package:dharampal_care/features/doctors/application/doctor_list_controller.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

DoctorRepository _repository(FakeDoctorService service) {
  return DoctorRepository(service: service);
}

void main() {
  group('DoctorListController', () {
    test('starts in the initial state', () {
      final DoctorListController controller = DoctorListController(
        repository: _repository(FakeDoctorService()),
      );
      addTearDown(controller.dispose);

      expect(controller.status, DoctorListStatus.initial);
      expect(controller.doctors, isEmpty);
      expect(controller.error, isNull);
    });

    test('loads active doctors and emits loading then loaded', () async {
      final Doctor active = sampleDoctor();
      final Doctor inactive = sampleDoctor(
        id: '64b7f0c2a1b2c3d4e5f60719',
        fullName: 'Dr. Neha Verma',
        availabilityStatus: DoctorAvailabilityStatus.inactive,
      );
      final FakeDoctorService service = FakeDoctorService(
        doctors: <Doctor>[active, inactive],
      );
      final DoctorListController controller = DoctorListController(
        repository: _repository(service),
      );
      addTearDown(controller.dispose);
      final List<DoctorListStatus> statuses = <DoctorListStatus>[];
      controller.addListener(() => statuses.add(controller.status));

      await controller.load();

      expect(statuses, <DoctorListStatus>[
        DoctorListStatus.loading,
        DoctorListStatus.loaded,
      ]);
      expect(controller.doctors, <Doctor>[active]);
      expect(controller.error, isNull);
      expect(service.listCallCount, 1);
    });

    test('loads an empty list as loaded', () async {
      final FakeDoctorService service = FakeDoctorService(
        doctors: const <Doctor>[],
      );
      final DoctorListController controller = DoctorListController(
        repository: _repository(service),
      );
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.status, DoctorListStatus.loaded);
      expect(controller.doctors, isEmpty);
      expect(controller.error, isNull);
    });

    test('maps typed and unexpected errors and retry recovers', () async {
      final FakeDoctorService service = FakeDoctorService()
        ..listError = const DoctorException(DoctorErrorCode.network);
      final DoctorListController controller = DoctorListController(
        repository: _repository(service),
      );
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.status, DoctorListStatus.error);
      expect(controller.error, DoctorErrorCode.network);
      expect(controller.doctors, isEmpty);

      service.listError = StateError('unexpected');
      await controller.retry();

      expect(controller.status, DoctorListStatus.error);
      expect(controller.error, DoctorErrorCode.unknown);

      service.listError = null;
      final Doctor doctor = sampleDoctor();
      service.doctors = <Doctor>[doctor];
      await controller.retry();

      expect(controller.status, DoctorListStatus.loaded);
      expect(controller.error, isNull);
      expect(controller.doctors, <Doctor>[doctor]);
      expect(service.listCallCount, 3);
    });

    test('ignores stale responses after a newer load starts', () async {
      final FakeDoctorService service = FakeDoctorService();
      final Completer<void> gate = Completer<void>();
      service.listGate = gate;
      final DoctorListController controller = DoctorListController(
        repository: _repository(service),
      );
      addTearDown(controller.dispose);

      final Future<void> firstLoad = controller.load();
      service.listGate = null;
      await controller.load();

      expect(controller.status, DoctorListStatus.loaded);
      expect(controller.error, isNull);

      // The first request finishes late with an error; it must be ignored.
      service.listError = const DoctorException(DoctorErrorCode.server);
      gate.complete();
      await firstLoad;

      expect(controller.status, DoctorListStatus.loaded);
      expect(controller.error, isNull);
      expect(service.listCallCount, 2);
    });

    test('ignores completions after dispose', () async {
      final FakeDoctorService service = FakeDoctorService();
      final Completer<void> gate = Completer<void>();
      service.listGate = gate;
      final DoctorListController controller = DoctorListController(
        repository: _repository(service),
      );
      int notifications = 0;
      controller.addListener(() => notifications++);

      final Future<void> load = controller.load();
      expect(notifications, 1);
      controller.dispose();
      gate.complete();
      await load;

      expect(notifications, 1);
    });
  });

  group('DoctorDetailController', () {
    test('starts in the initial state', () {
      final DoctorDetailController controller = DoctorDetailController(
        repository: _repository(FakeDoctorService()),
        doctorId: '64b7f0c2a1b2c3d4e5f60718',
      );
      addTearDown(controller.dispose);

      expect(controller.status, DoctorDetailStatus.initial);
      expect(controller.doctor, isNull);
      expect(controller.error, isNull);
    });

    test('loads doctor details and emits loading then loaded', () async {
      final Doctor doctor = sampleDoctor(
        fullName: 'Dr. Priya Singh',
        specialization: 'Dermatology',
        consultationDurationMinutes: 15,
      );
      final FakeDoctorService service = FakeDoctorService(
        details: {doctor.id: doctor},
      );
      final DoctorDetailController controller = DoctorDetailController(
        repository: _repository(service),
        doctorId: doctor.id,
      );
      addTearDown(controller.dispose);
      final List<DoctorDetailStatus> statuses = <DoctorDetailStatus>[];
      controller.addListener(() => statuses.add(controller.status));

      await controller.load();

      expect(statuses, <DoctorDetailStatus>[
        DoctorDetailStatus.loading,
        DoctorDetailStatus.loaded,
      ]);
      expect(controller.doctor, doctor);
      expect(controller.error, isNull);
      expect(service.detailCallCount, 1);
      expect(service.requestedDoctorIds, <String>[doctor.id]);
    });

    test('maps not found and unknown errors and retry recovers', () async {
      final FakeDoctorService service = FakeDoctorService()
        ..detailError = const DoctorException(DoctorErrorCode.notFound);
      final DoctorDetailController controller = DoctorDetailController(
        repository: _repository(service),
        doctorId: '64b7f0c2a1b2c3d4e5f60718',
      );
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.status, DoctorDetailStatus.error);
      expect(controller.error, DoctorErrorCode.notFound);
      expect(controller.doctor, isNull);

      service.detailError = StateError('unexpected');
      await controller.retry();

      expect(controller.status, DoctorDetailStatus.error);
      expect(controller.error, DoctorErrorCode.unknown);

      service.detailError = null;
      await controller.retry();

      expect(controller.status, DoctorDetailStatus.loaded);
      expect(controller.error, isNull);
      expect(controller.doctor, isNotNull);
      expect(service.detailCallCount, 3);
    });

    test('ignores stale responses after a newer load starts', () async {
      final Doctor doctor = sampleDoctor();
      final FakeDoctorService service = FakeDoctorService();
      final Completer<void> gate = Completer<void>();
      service.detailGate = gate;
      final DoctorDetailController controller = DoctorDetailController(
        repository: _repository(service),
        doctorId: doctor.id,
      );
      addTearDown(controller.dispose);

      final Future<void> firstLoad = controller.load();
      service.detailGate = null;
      await controller.load();

      expect(controller.status, DoctorDetailStatus.loaded);
      expect(controller.doctor, isNotNull);

      service.detailError = const DoctorException(DoctorErrorCode.server);
      gate.complete();
      await firstLoad;

      expect(controller.status, DoctorDetailStatus.loaded);
      expect(controller.error, isNull);
      expect(service.detailCallCount, 2);
    });

    test('ignores completions after dispose', () async {
      final FakeDoctorService service = FakeDoctorService();
      final Completer<void> gate = Completer<void>();
      service.detailGate = gate;
      final DoctorDetailController controller = DoctorDetailController(
        repository: _repository(service),
        doctorId: '64b7f0c2a1b2c3d4e5f60718',
      );
      int notifications = 0;
      controller.addListener(() => notifications++);

      final Future<void> load = controller.load();
      expect(notifications, 1);
      controller.dispose();
      gate.complete();
      await load;

      expect(notifications, 1);
    });
  });
}

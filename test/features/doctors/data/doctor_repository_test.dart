import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/data/unconfigured_doctor_service.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  group('DoctorRepository', () {
    test('getActiveDoctors filters out inactive doctors', () async {
      final Doctor activeOne = sampleDoctor(
        id: '64b7f0c2a1b2c3d4e5f60718',
        fullName: 'Dr. Ramesh Kumar',
      );
      final Doctor inactive = sampleDoctor(
        id: '64b7f0c2a1b2c3d4e5f60719',
        fullName: 'Dr. Neha Verma',
        availabilityStatus: DoctorAvailabilityStatus.inactive,
      );
      final Doctor activeTwo = sampleDoctor(
        id: '64b7f0c2a1b2c3d4e5f60720',
        fullName: 'Dr. Priya Singh',
      );
      final FakeDoctorService service = FakeDoctorService(
        doctors: <Doctor>[activeOne, inactive, activeTwo],
      );
      final DoctorRepository repository = DoctorRepository(service: service);

      final List<Doctor> doctors = await repository.getActiveDoctors();

      expect(doctors, <Doctor>[activeOne, activeTwo]);
      expect(doctors, isNot(contains(inactive)));
      expect(service.listCallCount, 1);
    });

    test('getActiveDoctors exposes an unmodifiable list', () async {
      final DoctorRepository repository = DoctorRepository(
        service: FakeDoctorService(),
      );

      final List<Doctor> doctors = await repository.getActiveDoctors();

      expect(
        () => doctors.add(sampleDoctor(id: '64b7f0c2a1b2c3d4e5f60721')),
        throwsUnsupportedError,
      );
    });

    test('getActiveDoctors preserves service failures', () async {
      final FakeDoctorService service = FakeDoctorService()
        ..listError = const DoctorException(DoctorErrorCode.network);
      final DoctorRepository repository = DoctorRepository(service: service);

      await expectLater(
        repository.getActiveDoctors(),
        throwsA(
          isA<DoctorException>().having(
            (DoctorException error) => error.code,
            'code',
            DoctorErrorCode.network,
          ),
        ),
      );
    });

    test('getDoctorById forwards the id and result to the service', () async {
      final Doctor doctor = sampleDoctor(
        id: '64b7f0c2a1b2c3d4e5f60719',
        fullName: 'Dr. Priya Singh',
        specialization: 'Dermatology',
        consultationDurationMinutes: 15,
      );
      final FakeDoctorService service = FakeDoctorService(
        details: {doctor.id: doctor},
      );
      final DoctorRepository repository = DoctorRepository(service: service);

      final Doctor result = await repository.getDoctorById(doctor.id);

      expect(result, doctor);
      expect(service.detailCallCount, 1);
      expect(service.requestedDoctorIds, <String>[doctor.id]);
    });

    test('getDoctorById preserves not found failures', () async {
      final FakeDoctorService service = FakeDoctorService(
        doctors: const <Doctor>[],
      );
      final DoctorRepository repository = DoctorRepository(service: service);

      await expectLater(
        repository.getDoctorById('64b7f0c2a1b2c3d4e5f60719'),
        throwsA(
          isA<DoctorException>().having(
            (DoctorException error) => error.code,
            'code',
            DoctorErrorCode.notFound,
          ),
        ),
      );
    });
  });

  group('UnconfiguredDoctorService', () {
    test('fails closed with backendNotConfigured for both calls', () async {
      const UnconfiguredDoctorService service = UnconfiguredDoctorService();

      await expectLater(
        service.listDoctors(),
        throwsA(
          isA<DoctorException>().having(
            (DoctorException error) => error.code,
            'code',
            DoctorErrorCode.backendNotConfigured,
          ),
        ),
      );
      await expectLater(
        service.getDoctorById('64b7f0c2a1b2c3d4e5f60718'),
        throwsA(
          isA<DoctorException>().having(
            (DoctorException error) => error.code,
            'code',
            DoctorErrorCode.backendNotConfigured,
          ),
        ),
      );
    });
  });
}

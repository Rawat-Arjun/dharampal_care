import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:dharampal_care/features/appointments/presentation/screens/appointment_detail_screen.dart';
import 'package:dharampal_care/features/appointments/presentation/widgets/appointment_card.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';
import 'package:dharampal_care/features/doctors/presentation/screens/doctor_detail_screen.dart';
import 'package:dharampal_care/features/doctors/presentation/screens/doctors_screen.dart';
import 'package:dharampal_care/features/doctors/presentation/widgets/doctor_card.dart';
import 'package:dharampal_care/features/home/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../appointments/fakes.dart';
import '../../auth/fakes.dart';
import '../../auth/presentation/auth_test_helpers.dart';
import '../../doctors/fakes.dart';

const String _doctorOneId = '64b7f0c2a1b2c3d4e5f60718';
const String _doctorTwoId = '64b7f0c2a1b2c3d4e5f60719';
const String _doctorThreeId = '64b7f0c2a1b2c3d4e5f60720';
const String _doctorFourId = '64b7f0c2a1b2c3d4e5f60721';

final DateTime _now = DateTime.utc(2026, 12, 28, 9);

Doctor _doctor({
  required String id,
  required String name,
  String specialization = 'Cardiology',
  int duration = 20,
}) {
  return sampleDoctor(
    id: id,
    fullName: name,
    specialization: specialization,
    consultationDurationMinutes: duration,
  );
}

Future<AuthController> _loadAuthController({PatientProfile? profile}) async {
  final PatientProfile patient = profile ?? samplePatientProfile();
  final FakeAuthService auth = FakeAuthService(
    currentUser: AuthUser(
      uid: patient.firebaseUid,
      email: patient.email,
      displayName: patient.fullName,
      providerIds: const <String>{'password'},
    ),
  );
  final AuthController controller = AuthController(
    authService: auth,
    patientProfileService: FakePatientProfileService(profile: patient),
  );
  addTearDown(() async {
    controller.dispose();
    await auth.dispose();
  });
  await controller.initialize();
  return controller;
}

class _HomeHarness extends StatelessWidget {
  const _HomeHarness({
    required this.localeController,
    required this.authController,
    required this.doctorRepository,
    required this.appointmentRepository,
    required this.onOpenAppointments,
    required this.onOpenQueue,
    required this.clock,
  });

  final LocaleController localeController;
  final AuthController authController;
  final DoctorRepository doctorRepository;
  final AppointmentRepository appointmentRepository;
  final VoidCallback onOpenAppointments;
  final VoidCallback onOpenQueue;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: localeController,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          theme: AppTheme.light,
          locale: localeController.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            appBar: AppBar(title: const Text('Dharampal Care')),
            body: HomeScreen(
              localeController: localeController,
              authController: authController,
              onOpenAppointments: onOpenAppointments,
              onOpenQueue: onOpenQueue,
              doctorRepository: doctorRepository,
              appointmentRepository: appointmentRepository,
              clock: clock,
            ),
          ),
        );
      },
    );
  }
}

Future<LocaleController> _pumpDashboard(
  WidgetTester tester, {
  FakeDoctorService? doctorService,
  FakeAppointmentService? appointmentService,
  PatientProfile? profile,
  bool hindi = false,
  Size size = const Size(390, 844),
  DateTime Function()? clock,
  VoidCallback? onOpenAppointments,
  VoidCallback? onOpenQueue,
}) async {
  useViewport(tester, size);
  SharedPreferences.setMockInitialValues(<String, Object>{
    if (hindi) LocaleController.preferenceKey: 'hi',
  });
  final LocaleController localeController = await loadController();
  final AuthController authController = await _loadAuthController(
    profile: profile,
  );
  await tester.pumpWidget(
    _HomeHarness(
      localeController: localeController,
      authController: authController,
      doctorRepository: DoctorRepository(
        service: doctorService ?? FakeDoctorService(),
      ),
      appointmentRepository: AppointmentRepository(
        service:
            appointmentService ??
            FakeAppointmentService(appointments: <Appointment>[]),
      ),
      onOpenAppointments: onOpenAppointments ?? () {},
      onOpenQueue: onOpenQueue ?? () {},
      clock: clock ?? () => _now,
    ),
  );
  return localeController;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Patient home dashboard', () {
    testWidgets('shows greeting, profile info, quick actions and content', (
      WidgetTester tester,
    ) async {
      int appointmentTaps = 0;
      int queueTaps = 0;
      final List<Doctor> doctors = <Doctor>[
        _doctor(id: _doctorOneId, name: 'Dr. Ramesh Kumar'),
        _doctor(
          id: _doctorTwoId,
          name: 'Dr. Priya Singh',
          specialization: 'Dermatology',
          duration: 15,
        ),
        _doctor(
          id: _doctorThreeId,
          name: 'Dr. Asha Rao',
          specialization: 'Pediatrics',
        ),
        _doctor(
          id: _doctorFourId,
          name: 'Dr. Vikram Sethi',
          specialization: 'Orthopedics',
        ),
      ];
      final FakeDoctorService doctorService = FakeDoctorService(
        doctors: doctors,
      );
      final FakeAppointmentService appointmentService = FakeAppointmentService(
        appointments: <Appointment>[
          sampleAppointment(
            id: 'later',
            scheduledAt: DateTime.utc(2026, 12, 29, 10),
          ),
          sampleAppointment(
            id: 'cancelled',
            scheduledAt: DateTime.utc(2026, 12, 28, 9, 30),
            status: AppointmentStatus.cancelled,
          ),
          sampleAppointment(
            id: 'soon',
            scheduledAt: DateTime.utc(2026, 12, 28, 10),
          ),
        ],
      );

      await _pumpDashboard(
        tester,
        doctorService: doctorService,
        appointmentService: appointmentService,
        onOpenAppointments: () => appointmentTaps++,
        onOpenQueue: () => queueTaps++,
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('homePatientSummaryCard')), findsOneWidget);
      expect(find.text('Hello, Anita Sharma'), findsOneWidget);
      expect(find.text('Welcome back to Dharampal Care.'), findsOneWidget);
      expect(find.text('15/01/1990'), findsOneWidget);
      expect(find.text('Female'), findsOneWidget);
      expect(find.text('98765 43210'), findsOneWidget);
      expect(find.text('anita@example.com'), findsOneWidget);

      expect(find.text('Quick actions'), findsOneWidget);
      expect(find.byKey(const Key('homeAppointmentsShortcut')), findsOneWidget);
      expect(find.byKey(const Key('homeQueueShortcut')), findsOneWidget);

      expect(find.text('Upcoming appointment'), findsOneWidget);
      expect(
        find.byKey(const Key('homeUpcomingAppointmentCard')),
        findsOneWidget,
      );
      expect(find.byType(AppointmentCard), findsOneWidget);
      expect(find.text('Booked'), findsOneWidget);
      expect(find.text('20 minutes'), findsWidgets);
      expect(appointmentService.listCallCount, 1);

      expect(find.text('Doctors'), findsOneWidget);
      expect(find.byType(DoctorCard), findsNWidgets(3));
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(find.text('Dr. Priya Singh'), findsOneWidget);
      expect(find.text('Dr. Asha Rao'), findsOneWidget);
      expect(find.text('Dr. Vikram Sethi'), findsNothing);
      expect(find.text('15 minutes'), findsOneWidget);
      expect(find.byKey(const Key('homeSeeAllDoctorsButton')), findsOneWidget);
      expect(doctorService.listCallCount, 1);

      // The queue tab has no data yet, so no queue summary is invented.
      expect(
        find.text('Your queue number and status will appear here.'),
        findsNothing,
      );

      await tapFinder(
        tester,
        find.byKey(const Key('homeAppointmentsShortcut')),
      );
      expect(appointmentTaps, 1);
      await tapFinder(tester, find.byKey(const Key('homeQueueShortcut')));
      expect(queueTaps, 1);
      expectNoException(tester);
    });

    testWidgets('shows loading states independently and then settles', (
      WidgetTester tester,
    ) async {
      final FakeDoctorService doctorService = FakeDoctorService(
        doctors: <Doctor>[_doctor(id: _doctorOneId, name: 'Dr. Ramesh Kumar')],
      );
      final FakeAppointmentService appointmentService = FakeAppointmentService(
        appointments: <Appointment>[
          sampleAppointment(scheduledAt: DateTime.utc(2026, 12, 28, 10)),
        ],
      );
      final Completer<void> doctorGate = Completer<void>();
      final Completer<void> appointmentGate = Completer<void>();
      doctorService.listGate = doctorGate;
      appointmentService.listGate = appointmentGate;

      await _pumpDashboard(
        tester,
        doctorService: doctorService,
        appointmentService: appointmentService,
      );
      await tester.pump();

      expect(find.text('Hello, Anita Sharma'), findsOneWidget);
      expect(
        find.byKey(const Key('homeUpcomingAppointmentLoading')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('homeDoctorsLoading')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
      expect(find.byType(DoctorCard), findsNothing);
      expect(find.byType(AppointmentCard), findsNothing);

      appointmentGate.complete();
      await tester.pump();
      await tester.pump();

      expect(
        find.byKey(const Key('homeUpcomingAppointmentLoading')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('homeUpcomingAppointmentCard')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('homeDoctorsLoading')), findsOneWidget);

      doctorGate.complete();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('homeDoctorsLoading')), findsNothing);
      expect(find.byKey(const Key('homeDoctorsPreview')), findsOneWidget);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(doctorService.listCallCount, 1);
      expect(appointmentService.listCallCount, 1);
      expectNoException(tester);
    });

    testWidgets('shows doctor error while appointment section stays visible', (
      WidgetTester tester,
    ) async {
      final FakeDoctorService doctorService = FakeDoctorService(
        doctors: <Doctor>[_doctor(id: _doctorOneId, name: 'Dr. Ramesh Kumar')],
      )..listError = const DoctorException(DoctorErrorCode.network);
      final FakeAppointmentService appointmentService = FakeAppointmentService(
        appointments: <Appointment>[
          sampleAppointment(scheduledAt: DateTime.utc(2026, 12, 28, 10)),
        ],
      );

      await _pumpDashboard(
        tester,
        doctorService: doctorService,
        appointmentService: appointmentService,
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('homeDoctorsError')), findsOneWidget);
      expect(find.text("We couldn't load doctors"), findsOneWidget);
      expect(
        find.text(
          "We couldn't reach the hospital service. Check your internet "
          'connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('homeRetryDoctorsButton')), findsOneWidget);
      expect(find.byType(DoctorCard), findsNothing);
      expect(
        find.byKey(const Key('homeUpcomingAppointmentCard')),
        findsOneWidget,
      );
      expect(find.text('Hello, Anita Sharma'), findsOneWidget);

      doctorService.listError = null;
      await tapFinder(tester, find.byKey(const Key('homeRetryDoctorsButton')));

      expect(find.byKey(const Key('homeDoctorsError')), findsNothing);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(doctorService.listCallCount, 2);
      expect(appointmentService.listCallCount, 1);
      expectNoException(tester);
    });

    testWidgets('shows appointment error while doctor preview stays visible', (
      WidgetTester tester,
    ) async {
      final FakeDoctorService doctorService = FakeDoctorService(
        doctors: <Doctor>[_doctor(id: _doctorOneId, name: 'Dr. Ramesh Kumar')],
      );
      final FakeAppointmentService appointmentService = FakeAppointmentService()
        ..listError = const AppointmentException(AppointmentErrorCode.network);

      await _pumpDashboard(
        tester,
        doctorService: doctorService,
        appointmentService: appointmentService,
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('homeUpcomingAppointmentError')),
        findsOneWidget,
      );
      expect(find.text("We couldn't load appointments"), findsOneWidget);
      expect(
        find.text(
          "We couldn't reach the hospital service. Check your internet "
          'connection and try again.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('homeRetryAppointmentsButton')),
        findsOneWidget,
      );
      expect(find.byType(AppointmentCard), findsNothing);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);

      appointmentService.listError = null;
      appointmentService.appointments = <Appointment>[
        sampleAppointment(scheduledAt: DateTime.utc(2026, 12, 28, 10)),
      ];
      await tapFinder(
        tester,
        find.byKey(const Key('homeRetryAppointmentsButton')),
      );

      expect(
        find.byKey(const Key('homeUpcomingAppointmentError')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('homeUpcomingAppointmentCard')),
        findsOneWidget,
      );
      expect(appointmentService.listCallCount, 2);
      expect(doctorService.listCallCount, 1);
      expectNoException(tester);
    });

    testWidgets('shows empty doctor and appointment states with actions', (
      WidgetTester tester,
    ) async {
      int appointmentTaps = 0;
      int queueTaps = 0;
      final FakeDoctorService doctorService = FakeDoctorService(
        doctors: <Doctor>[
          sampleDoctor(availabilityStatus: DoctorAvailabilityStatus.inactive),
        ],
      );
      final FakeAppointmentService appointmentService = FakeAppointmentService(
        appointments: <Appointment>[
          sampleAppointment(
            scheduledAt: DateTime.utc(2026, 12, 28, 10),
            status: AppointmentStatus.cancelled,
          ),
        ],
      );

      await _pumpDashboard(
        tester,
        doctorService: doctorService,
        appointmentService: appointmentService,
        onOpenAppointments: () => appointmentTaps++,
        onOpenQueue: () => queueTaps++,
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('homeDoctorsEmpty')), findsOneWidget);
      expect(find.text('No doctors available'), findsOneWidget);
      expect(
        find.text('Active doctors will appear here when available.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('homeUpcomingAppointmentEmpty')),
        findsOneWidget,
      );
      expect(find.text('No upcoming appointment'), findsOneWidget);
      expect(
        find.text(
          'When you book an appointment, your next visit will appear here.',
        ),
        findsOneWidget,
      );
      expect(find.byType(DoctorCard), findsNothing);
      expect(find.byType(AppointmentCard), findsNothing);
      expect(find.byKey(const Key('homeSeeAllDoctorsButton')), findsNothing);

      await tapFinder(
        tester,
        find.byKey(const Key('homeNoUpcomingAppointmentsAction')),
      );
      expect(appointmentTaps, 1);
      await tapFinder(tester, find.byKey(const Key('homeQueueShortcut')));
      expect(queueTaps, 1);
      expectNoException(tester);
    });

    testWidgets('navigates from doctor preview to directory and detail', (
      WidgetTester tester,
    ) async {
      final FakeDoctorService doctorService = FakeDoctorService(
        doctors: <Doctor>[
          _doctor(id: _doctorOneId, name: 'Dr. Ramesh Kumar'),
          _doctor(
            id: _doctorTwoId,
            name: 'Dr. Priya Singh',
            specialization: 'Dermatology',
          ),
          _doctor(
            id: _doctorThreeId,
            name: 'Dr. Asha Rao',
            specialization: 'Pediatrics',
          ),
          _doctor(
            id: _doctorFourId,
            name: 'Dr. Vikram Sethi',
            specialization: 'Orthopedics',
          ),
        ],
      );

      await _pumpDashboard(tester, doctorService: doctorService);
      await tester.pumpAndSettle();

      await tapFinder(tester, find.byKey(const Key('homeSeeAllDoctorsButton')));

      expect(find.byType(DoctorsScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Doctors'), findsOneWidget);
      expect(find.byKey(const Key('doctorsListView')), findsOneWidget);
      expect(find.byType(DoctorCard), findsNWidgets(4));
      expect(find.text('Dr. Vikram Sethi'), findsOneWidget);
      expect(doctorService.listCallCount, 2);

      await tapFinder(tester, find.byType(BackButton));
      expect(find.byKey(const Key('homeDashboardView')), findsOneWidget);
      expect(find.byType(DoctorsScreen), findsNothing);

      await tapFinder(
        tester,
        find.byKey(const Key('doctorCard_$_doctorOneId')),
      );
      expect(find.byType(DoctorDetailScreen), findsOneWidget);
      expect(find.byKey(const Key('doctorDetailsCard')), findsOneWidget);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(doctorService.detailCallCount, 1);
      expectNoException(tester);
    });

    testWidgets('opens appointment detail and all-appointments action', (
      WidgetTester tester,
    ) async {
      int appointmentTaps = 0;
      final FakeAppointmentService appointmentService = FakeAppointmentService(
        appointments: <Appointment>[
          sampleAppointment(
            id: fakeAppointmentId,
            scheduledAt: DateTime.utc(2026, 12, 28, 10),
          ),
        ],
      );

      await _pumpDashboard(
        tester,
        appointmentService: appointmentService,
        onOpenAppointments: () => appointmentTaps++,
      );
      await tester.pumpAndSettle();

      await tapFinder(
        tester,
        find.byKey(const Key('homeUpcomingAppointmentCard')),
      );

      expect(find.byType(AppointmentDetailScreen), findsOneWidget);
      expect(find.byKey(const Key('appointmentDetailsCard')), findsOneWidget);
      expect(appointmentService.detailCallCount, 1);

      await tapFinder(tester, find.byType(BackButton));
      expect(find.byKey(const Key('homeDashboardView')), findsOneWidget);

      await tapFinder(
        tester,
        find.byKey(const Key('homeViewAllAppointmentsButton')),
      );
      expect(appointmentTaps, 1);
      expectNoException(tester);
    });

    testWidgets('switches language without reloading dashboard sections', (
      WidgetTester tester,
    ) async {
      final FakeDoctorService doctorService = FakeDoctorService(
        doctors: <Doctor>[_doctor(id: _doctorOneId, name: 'Dr. Ramesh Kumar')],
      );
      final FakeAppointmentService appointmentService = FakeAppointmentService(
        appointments: <Appointment>[
          sampleAppointment(scheduledAt: DateTime.utc(2026, 12, 28, 10)),
        ],
      );
      final LocaleController localeController = await _pumpDashboard(
        tester,
        doctorService: doctorService,
        appointmentService: appointmentService,
      );
      await tester.pumpAndSettle();

      expect(find.text('Quick actions'), findsOneWidget);
      await tapFinder(tester, find.text('हिंदी'));

      expect(localeController.locale, LocaleController.hindi);
      expect(find.text('नमस्ते, Anita Sharma'), findsOneWidget);
      expect(find.text('त्वरित कार्य'), findsOneWidget);
      expect(find.text('आगामी अपॉइंटमेंट'), findsOneWidget);
      expect(find.text('डॉक्टर'), findsOneWidget);
      expect(find.text('अपॉइंटमेंट'), findsOneWidget);
      expect(find.text('मेरी कतार'), findsOneWidget);
      expect(find.text('बुक किया गया'), findsOneWidget);
      expect(find.text('सक्रिय'), findsOneWidget);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(doctorService.listCallCount, 1);
      expect(appointmentService.listCallCount, 1);
      expectNoException(tester);
    });

    testWidgets('renders Hindi dashboard shortcuts on a narrow phone', (
      WidgetTester tester,
    ) async {
      int appointmentTaps = 0;
      int queueTaps = 0;
      final FakeDoctorService doctorService = FakeDoctorService(
        doctors: <Doctor>[
          _doctor(id: _doctorOneId, name: 'Dr. Ramesh Kumar', duration: 20),
        ],
      );
      final FakeAppointmentService appointmentService = FakeAppointmentService(
        appointments: <Appointment>[
          sampleAppointment(scheduledAt: DateTime.utc(2026, 12, 28, 10)),
        ],
      );

      await _pumpDashboard(
        tester,
        doctorService: doctorService,
        appointmentService: appointmentService,
        hindi: true,
        size: const Size(320, 640),
        onOpenAppointments: () => appointmentTaps++,
        onOpenQueue: () => queueTaps++,
      );
      await tester.pumpAndSettle();

      expect(find.text('नमस्ते, Anita Sharma'), findsOneWidget);
      expect(find.text('20 मिनट'), findsWidgets);
      expect(find.text('बुक किया गया'), findsOneWidget);
      expectNoException(tester);

      await tapFinder(
        tester,
        find.byKey(const Key('homeAppointmentsShortcut')),
      );
      expect(appointmentTaps, 1);
      await tapFinder(tester, find.byKey(const Key('homeQueueShortcut')));
      expect(queueTaps, 1);
      expectNoException(tester);
    });
  });
}

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/navigation/app_destination.dart';
import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/presentation/screens/appointments_screen.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/home/presentation/screens/home_screen.dart';
import 'package:dharampal_care/features/profile/presentation/screens/profile_screen.dart';
import 'package:dharampal_care/features/queue/data/queue_repository.dart';
import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/presentation/screens/queue_screen.dart';
import 'package:dharampal_care/features/records/presentation/screens/records_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/appointments/fakes.dart';
import '../../features/auth/fakes.dart';
import '../../features/doctors/fakes.dart';
import '../../features/queue/fakes.dart';

void _useViewport(WidgetTester tester, Size logicalSize) {
  tester.view.physicalSize = logicalSize * 3;
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<LocaleController> _loadController() async {
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  return LocaleController.load(preferences: preferences);
}

Future<AuthController> _loadAuthController({
  String profileFullName = 'Anita Sharma',
}) async {
  final FakeAuthService auth = FakeAuthService(
    currentUser: AuthUser(
      uid: 'patient-1',
      email: 'anita@example.com',
      displayName: profileFullName,
      providerIds: const <String>{'password'},
    ),
  );
  final AuthController controller = AuthController(
    authService: auth,
    patientProfileService: FakePatientProfileService(
      profile: samplePatientProfile(fullName: profileFullName),
    ),
  );
  addTearDown(() async {
    controller.dispose();
    await auth.dispose();
  });
  await controller.initialize();
  return controller;
}

DoctorRepository _doctorRepository() {
  return DoctorRepository(service: FakeDoctorService());
}

AppointmentRepository _appointmentRepository() {
  return AppointmentRepository(
    service: FakeAppointmentService(appointments: <Appointment>[]),
  );
}

QueueRepository _queueRepository() {
  return QueueRepository(
    service: FakeQueueService(queueEntries: <QueueEntry>[]),
  );
}

Finder _navLabel(String label) {
  return find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
}

Finder _navIcon(IconData icon) {
  return find.descendant(
    of: find.byType(NavigationBar),
    matching: find.byIcon(icon),
  );
}

void _expectSelected(WidgetTester tester, int index) {
  expect(
    tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
    index,
  );
  expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, index);
}

/// Hosts [MainShell] exactly like the real app does, but without the welcome
/// screen that now sits in front of it until authentication is connected.
class _ShellHarness extends StatelessWidget {
  const _ShellHarness({
    required this.controller,
    required this.authController,
    this.doctorRepository,
    this.appointmentRepository,
  });

  final LocaleController controller;
  final AuthController authController;
  final DoctorRepository? doctorRepository;
  final AppointmentRepository? appointmentRepository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          theme: AppTheme.light,
          locale: controller.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MainShell(
            localeController: controller,
            authController: authController,
            doctorRepository: doctorRepository,
            appointmentRepository: appointmentRepository,
            queueRepository: _queueRepository(),
          ),
        );
      },
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('MainShell navigation', () {
    testWidgets('renders five destinations with English labels', (
      WidgetTester tester,
    ) async {
      _useViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        _ShellHarness(
          controller: await _loadController(),
          authController: await _loadAuthController(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MainShell), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(5));
      expect(AppDestination.values, hasLength(5));

      for (final String label in <String>[
        'Home',
        'My Queue',
        'Appointments',
        'Records',
        'Profile',
      ]) {
        expect(_navLabel(label), findsOneWidget, reason: label);
      }

      _expectSelected(tester, 0);
      expect(find.byType(HomeScreen), findsOneWidget);

      // Unvisited destinations are not built until the patient opens them.
      expect(find.byType(QueueScreen), findsNothing);
      expect(find.byType(QueueScreen, skipOffstage: false), findsNothing);
      expect(
        find.byType(AppointmentsScreen, skipOffstage: false),
        findsNothing,
      );
      expect(find.byType(RecordsScreen, skipOffstage: false), findsNothing);
      expect(find.byType(ProfileScreen, skipOffstage: false), findsNothing);
      expect(find.byType(AppEmptyState), findsNothing);

      // Selected destination uses its filled icon, others use outlined icons.
      expect(_navIcon(Icons.home), findsOneWidget);
      expect(_navIcon(Icons.home_outlined), findsNothing);
      expect(_navIcon(Icons.people_outline), findsOneWidget);
      expect(_navIcon(Icons.calendar_month_outlined), findsOneWidget);
      expect(_navIcon(Icons.description_outlined), findsOneWidget);
      expect(_navIcon(Icons.person_outline), findsOneWidget);
    });

    testWidgets('switches between all destinations and keeps the shell alive', (
      WidgetTester tester,
    ) async {
      _useViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        _ShellHarness(
          controller: await _loadController(),
          authController: await _loadAuthController(),
          doctorRepository: _doctorRepository(),
          appointmentRepository: _appointmentRepository(),
        ),
      );
      await tester.pumpAndSettle();

      final Element shellElement = tester.element(find.byType(MainShell));
      final Element homeElement = tester.element(
        find.byType(HomeScreen, skipOffstage: false),
      );

      Future<void> select(
        int index,
        String navLabel,
        String title,
        String placeholder,
        Type screenType,
      ) async {
        await tester.tap(_navLabel(navLabel));
        await tester.pumpAndSettle();

        _expectSelected(tester, index);
        expect(find.byType(screenType), findsOneWidget);
        expect(find.widgetWithText(AppBar, title), findsOneWidget);
        expect(find.text(placeholder), findsOneWidget);

        // The shell and the home screen element are never recreated.
        expect(
          identical(tester.element(find.byType(MainShell)), shellElement),
          isTrue,
        );
        expect(
          identical(
            tester.element(find.byType(HomeScreen, skipOffstage: false)),
            homeElement,
          ),
          isTrue,
        );
      }

      await select(
        1,
        'My Queue',
        'My Queue',
        'You do not have an active queue token right now. When hospital '
            'staff add you to a queue, your token will appear here.',
        QueueScreen,
      );
      expect(_navIcon(Icons.people), findsOneWidget);
      expect(_navIcon(Icons.people_outline), findsNothing);
      expect(_navIcon(Icons.home_outlined), findsOneWidget);

      await select(
        2,
        'Appointments',
        'Appointments',
        'Appointments you book will appear here.',
        AppointmentsScreen,
      );
      await select(
        3,
        'Records',
        'Records',
        'Your medical records will appear here.',
        RecordsScreen,
      );
      await select(4, 'Profile', 'Profile', 'Patient details', ProfileScreen);
      await select(0, 'Home', 'Dharampal Care', 'Doctors', HomeScreen);
    });

    testWidgets('home dashboard shortcuts open Queue and Appointments tabs', (
      WidgetTester tester,
    ) async {
      _useViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        _ShellHarness(
          controller: await _loadController(),
          authController: await _loadAuthController(),
          doctorRepository: _doctorRepository(),
          appointmentRepository: _appointmentRepository(),
        ),
      );
      await tester.pumpAndSettle();

      final Finder queueShortcut = find.byKey(const Key('homeQueueShortcut'));
      await tester.ensureVisible(queueShortcut);
      await tester.pumpAndSettle();
      await tester.tap(queueShortcut);
      await tester.pumpAndSettle();

      _expectSelected(tester, 1);
      expect(find.byType(QueueScreen), findsOneWidget);

      await tester.tap(_navLabel('Home'));
      await tester.pumpAndSettle();
      _expectSelected(tester, 0);

      final Finder appointmentsShortcut = find.byKey(
        const Key('homeAppointmentsShortcut'),
      );
      await tester.ensureVisible(appointmentsShortcut);
      await tester.pumpAndSettle();
      await tester.tap(appointmentsShortcut);
      await tester.pumpAndSettle();

      _expectSelected(tester, 2);
      expect(find.byType(AppointmentsScreen), findsOneWidget);
    });

    testWidgets('lazily builds destinations and keeps visited screens alive', (
      WidgetTester tester,
    ) async {
      _useViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        _ShellHarness(
          controller: await _loadController(),
          authController: await _loadAuthController(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(QueueScreen, skipOffstage: false), findsNothing);
      expect(find.byType(RecordsScreen, skipOffstage: false), findsNothing);
      expect(find.byType(ProfileScreen, skipOffstage: false), findsNothing);

      await tester.tap(_navLabel('My Queue'));
      await tester.pumpAndSettle();
      _expectSelected(tester, 1);
      expect(find.byType(QueueScreen), findsOneWidget);
      expect(find.byType(AppEmptyState), findsOneWidget);
      final Element queueElement = tester.element(find.byType(QueueScreen));

      await tester.tap(_navLabel('Records'));
      await tester.pumpAndSettle();
      _expectSelected(tester, 3);
      expect(find.byType(RecordsScreen), findsOneWidget);
      expect(find.byType(AppEmptyState), findsOneWidget);

      // Queue stays mounted offstage with the same element after switching.
      expect(find.byType(QueueScreen), findsNothing);
      expect(find.byType(QueueScreen, skipOffstage: false), findsOneWidget);
      expect(
        identical(
          tester.element(find.byType(QueueScreen, skipOffstage: false)),
          queueElement,
        ),
        isTrue,
      );
      // Still never opened, so still not built.
      expect(find.byType(ProfileScreen, skipOffstage: false), findsNothing);
    });

    testWidgets('system back on a secondary destination returns to Home', (
      WidgetTester tester,
    ) async {
      _useViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        _ShellHarness(
          controller: await _loadController(),
          authController: await _loadAuthController(),
          appointmentRepository: _appointmentRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(_navLabel('Appointments'));
      await tester.pumpAndSettle();
      _expectSelected(tester, 2);
      expect(find.byType(AppointmentsScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      _expectSelected(tester, 0);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(AppointmentsScreen), findsNothing);
      expect(
        find.byType(AppointmentsScreen, skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets(
      'updates the open profile destination when controllers change',
      (WidgetTester tester) async {
        _useViewport(tester, const Size(390, 844));
        final LocaleController controller = await _loadController();
        final AuthController first = await _loadAuthController(
          profileFullName: 'Anita Sharma',
        );
        await tester.pumpWidget(
          _ShellHarness(controller: controller, authController: first),
        );
        await tester.pumpAndSettle();

        await tester.tap(_navLabel('Profile'));
        await tester.pumpAndSettle();
        _expectSelected(tester, 4);
        expect(find.text('Anita Sharma'), findsOneWidget);

        final AuthController second = await _loadAuthController(
          profileFullName: 'Ravi Kumar',
        );
        await tester.pumpWidget(
          _ShellHarness(controller: controller, authController: second),
        );
        await tester.pumpAndSettle();

        _expectSelected(tester, 4);
        expect(find.text('Ravi Kumar'), findsOneWidget);
        expect(find.text('Anita Sharma'), findsNothing);
      },
    );

    testWidgets('tapping the already selected destination keeps it selected', (
      WidgetTester tester,
    ) async {
      _useViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        _ShellHarness(
          controller: await _loadController(),
          authController: await _loadAuthController(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(_navLabel('Records'));
      await tester.pumpAndSettle();
      _expectSelected(tester, 3);

      await tester.tap(_navLabel('Records'));
      await tester.pumpAndSettle();
      _expectSelected(tester, 3);
      expect(find.byType(RecordsScreen), findsOneWidget);
    });

    testWidgets('selected destination is maintained across a language change', (
      WidgetTester tester,
    ) async {
      _useViewport(tester, const Size(390, 844));
      final LocaleController controller = await _loadController();
      final AuthController authController = await _loadAuthController();
      await tester.pumpWidget(
        _ShellHarness(
          controller: controller,
          authController: authController,
          appointmentRepository: _appointmentRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(_navLabel('Appointments'));
      await tester.pumpAndSettle();
      _expectSelected(tester, 2);
      expect(find.text('Appointments'), findsWidgets);

      await controller.setLocale(LocaleController.hindi);
      await tester.pumpAndSettle();

      // Still on Appointments, now in Hindi.
      _expectSelected(tester, 2);
      expect(find.byType(AppointmentsScreen), findsOneWidget);
      expect(find.text('अपॉइंटमेंट'), findsWidgets);
      expect(
        find.text('आपके द्वारा बुक किए गए अपॉइंटमेंट यहाँ दिखाई देंगे।'),
        findsOneWidget,
      );
      expect(_navLabel('होम'), findsOneWidget);
      expect(_navLabel('Appointments'), findsNothing);

      await controller.setLocale(LocaleController.english);
      await tester.pumpAndSettle();

      _expectSelected(tester, 2);
      expect(find.byType(AppointmentsScreen), findsOneWidget);
      expect(
        find.text('Appointments you book will appear here.'),
        findsOneWidget,
      );
    });

    testWidgets('shows Hindi navigation labels and screens', (
      WidgetTester tester,
    ) async {
      _useViewport(tester, const Size(390, 844));
      SharedPreferences.setMockInitialValues(<String, Object>{
        LocaleController.preferenceKey: 'hi',
      });
      await tester.pumpWidget(
        _ShellHarness(
          controller: await _loadController(),
          authController: await _loadAuthController(),
          doctorRepository: _doctorRepository(),
          appointmentRepository: _appointmentRepository(),
        ),
      );
      await tester.pumpAndSettle();

      for (final String label in <String>[
        'होम',
        'मेरी कतार',
        'अपॉइंटमेंट',
        'रिकॉर्ड',
        'प्रोफ़ाइल',
      ]) {
        expect(_navLabel(label), findsOneWidget, reason: label);
      }

      expect(_navLabel('Home'), findsNothing);
      expect(_navLabel('Profile'), findsNothing);
      expect(find.widgetWithText(AppBar, 'धरमपाल केयर'), findsOneWidget);

      final List<(String, String, String, Type)> destinations =
          <(String, String, String, Type)>[
            (
              'मेरी कतार',
              'मेरी कतार',
              'अभी आपका कोई सक्रिय क्यू टोकन नहीं है। जब अस्पताल का स्टाफ '
                  'आपको कतार में जोड़ेगा, तो आपका टोकन यहाँ दिखाई देगा।',
              QueueScreen,
            ),
            (
              'अपॉइंटमेंट',
              'अपॉइंटमेंट',
              'आपके द्वारा बुक किए गए अपॉइंटमेंट यहाँ दिखाई देंगे।',
              AppointmentsScreen,
            ),
            (
              'रिकॉर्ड',
              'रिकॉर्ड',
              'आपके रिकॉर्ड यहाँ दिखाई देंगे।',
              RecordsScreen,
            ),
            ('प्रोफ़ाइल', 'प्रोफ़ाइल', 'मरीज़ की जानकारी', ProfileScreen),
          ];

      int index = 1;
      for (final (
            String navLabel,
            String title,
            String placeholder,
            Type screenType,
          )
          in destinations) {
        await tester.tap(_navLabel(navLabel));
        await tester.pumpAndSettle();

        _expectSelected(tester, index);
        expect(find.byType(screenType), findsOneWidget);
        expect(find.widgetWithText(AppBar, title), findsOneWidget);
        expect(find.text(placeholder), findsOneWidget);
        index++;
      }

      await tester.tap(_navLabel('होम'));
      await tester.pumpAndSettle();
      _expectSelected(tester, 0);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('डॉक्टर'), findsOneWidget);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
    });

    testWidgets(
      'five destinations fit on a narrow 320dp phone in both languages',
      (WidgetTester tester) async {
        _useViewport(tester, const Size(320, 640));
        final LocaleController controller = await _loadController();
        final AuthController authController = await _loadAuthController();
        await tester.pumpWidget(
          _ShellHarness(controller: controller, authController: authController),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationDestination), findsNWidgets(5));
        expect(tester.takeException(), isNull);

        await controller.setLocale(LocaleController.hindi);
        await tester.pumpAndSettle();

        expect(find.byType(NavigationDestination), findsNWidgets(5));
        expect(tester.takeException(), isNull);
      },
    );
  });
}

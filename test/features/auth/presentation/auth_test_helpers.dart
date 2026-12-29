import 'package:dharampal_care/app/app.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/queue/data/queue_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes.dart';

void useViewport(WidgetTester tester, Size logicalSize) {
  tester.view.physicalSize = logicalSize * 3;
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<LocaleController> loadController() async {
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  return LocaleController.load(preferences: preferences);
}

/// The real app plus the fake auth/profile services used to run it.
class TestAppHarness {
  const TestAppHarness({
    required this.localeController,
    required this.authController,
    required this.authService,
    required this.profileService,
    required this.doctorRepository,
    required this.appointmentRepository,
    required this.queueRepository,
  });

  final LocaleController localeController;
  final AuthController authController;
  final FakeAuthService authService;
  final FakePatientProfileService profileService;
  final DoctorRepository? doctorRepository;
  final AppointmentRepository? appointmentRepository;
  final QueueRepository? queueRepository;
}

/// Pumps the real app wired to in-memory auth and profile services.
///
/// Set [hindi] to start with Hindi saved as the preferred language.
Future<TestAppHarness> pumpTestApp(
  WidgetTester tester, {
  bool hindi = false,
  Size size = const Size(390, 844),
  FakeAuthService? authService,
  FakePatientProfileService? profileService,
  AuthController? authController,
  DoctorRepository? doctorRepository,
  AppointmentRepository? appointmentRepository,
  QueueRepository? queueRepository,
}) async {
  useViewport(tester, size);
  if (hindi) {
    SharedPreferences.setMockInitialValues(<String, Object>{
      LocaleController.preferenceKey: 'hi',
    });
  }
  final LocaleController localeController = await loadController();
  final FakeAuthService service = authService ?? FakeAuthService();
  final FakePatientProfileService profiles =
      profileService ?? FakePatientProfileService();
  final AuthController controller =
      authController ??
      AuthController(authService: service, patientProfileService: profiles);
  addTearDown(() async {
    controller.dispose();
    await service.dispose();
  });
  await tester.pumpWidget(
    DharampalCareApp(
      localeController: localeController,
      authController: controller,
      doctorRepository: doctorRepository,
      appointmentRepository: appointmentRepository,
      queueRepository: queueRepository,
    ),
  );
  await tester.pumpAndSettle();
  return TestAppHarness(
    localeController: localeController,
    authController: controller,
    authService: service,
    profileService: profiles,
    doctorRepository: doctorRepository,
    appointmentRepository: appointmentRepository,
    queueRepository: queueRepository,
  );
}

/// Backwards-compatible helper returning just the locale controller.
Future<LocaleController> pumpApp(
  WidgetTester tester, {
  bool hindi = false,
  Size size = const Size(390, 844),
  FakeAuthService? authService,
  FakePatientProfileService? profileService,
}) async {
  final TestAppHarness harness = await pumpTestApp(
    tester,
    hindi: hindi,
    size: size,
    authService: authService,
    profileService: profileService,
  );
  return harness.localeController;
}

Future<void> tapFinder(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> enterField(WidgetTester tester, Key key, String text) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(key), text);
  await tester.pumpAndSettle();
}

String fieldText(WidgetTester tester, Key key) {
  return editableFor(tester, key).controller.text;
}

EditableText editableFor(WidgetTester tester, Key key) {
  return tester.widget<EditableText>(
    find.descendant(of: find.byKey(key), matching: find.byType(EditableText)),
  );
}

void expectSnackBar(WidgetTester tester, String message) {
  expect(
    find.descendant(of: find.byType(SnackBar), matching: find.text(message)),
    findsOneWidget,
  );
}

void expectNoException(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}

/// Lets the auto-dismiss timer of a SnackBar finish so it no longer covers
/// buttons near the bottom of a form.
Future<void> dismissSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:dharampal_care/features/appointments/presentation/appointment_display.dart';
import 'package:dharampal_care/features/appointments/presentation/screens/book_appointment_screen.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/presentation/auth_test_helpers.dart';
import '../../doctors/fakes.dart';
import '../fakes.dart';

class _BookingHost extends StatelessWidget {
  const _BookingHost({
    required this.localeController,
    required this.doctor,
    required this.appointmentRepository,
  });

  final LocaleController localeController;
  final Doctor doctor;
  final AppointmentRepository appointmentRepository;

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
            body: Builder(
              builder: (BuildContext context) {
                return Center(
                  child: FilledButton(
                    key: const Key('openBookingButton'),
                    onPressed: () {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) =>
                              BookAppointmentScreen(
                                doctor: doctor,
                                appointmentRepository: appointmentRepository,
                              ),
                        ),
                      );
                    },
                    child: const Text('Open booking'),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

Future<LocaleController> _pumpHost(
  WidgetTester tester, {
  required FakeAppointmentService service,
  Doctor? doctor,
  bool hindi = false,
  Size size = const Size(390, 844),
}) async {
  useViewport(tester, size);
  SharedPreferences.setMockInitialValues(<String, Object>{
    if (hindi) LocaleController.preferenceKey: 'hi',
  });
  final LocaleController localeController = await loadController();
  await tester.pumpWidget(
    _BookingHost(
      localeController: localeController,
      doctor: doctor ?? sampleDoctor(),
      appointmentRepository: AppointmentRepository(service: service),
    ),
  );
  await tester.pumpAndSettle();
  return localeController;
}

Future<void> _openBooking(WidgetTester tester) async {
  await tapFinder(tester, find.byKey(const Key('openBookingButton')));
  expect(find.byType(BookAppointmentScreen), findsOneWidget);
}

Future<void> _pickTomorrowAndTime(WidgetTester tester) async {
  await tapFinder(tester, find.byKey(const Key('appointmentDateField')));
  expect(find.text('Select appointment date'), findsOneWidget);
  await tapFinder(tester, find.text('OK'));
  expect(find.text('Select appointment date'), findsNothing);

  await tapFinder(tester, find.byKey(const Key('appointmentTimeField')));
  expect(find.text('Select appointment time'), findsOneWidget);
  await tapFinder(tester, find.text('OK'));
  expect(find.text('Select appointment time'), findsNothing);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Booking form', () {
    testWidgets('shows doctor summary and required date/time validation', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService();
      await _pumpHost(tester, service: service);
      await _openBooking(tester);

      expect(find.widgetWithText(AppBar, 'Book appointment'), findsOneWidget);
      expect(find.byKey(const Key('bookingDoctorCard')), findsOneWidget);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
      expect(find.text('20 minutes'), findsOneWidget);
      expect(find.text('Choose a date and time'), findsOneWidget);
      expect(
        find.text('Select when you would like to consult this doctor.'),
        findsOneWidget,
      );
      expect(find.text('Date'), findsOneWidget);
      expect(find.text('Select a date'), findsOneWidget);
      expect(find.text('Time'), findsOneWidget);
      expect(find.text('Select a time'), findsOneWidget);
      expect(
        find.byKey(const Key('submitAppointmentBookingButton')),
        findsOneWidget,
      );
      expectNoException(tester);

      await tapFinder(
        tester,
        find.byKey(const Key('submitAppointmentBookingButton')),
      );

      expect(find.text('Please select a date.'), findsOneWidget);
      expect(find.text('Please select a time.'), findsOneWidget);
      expect(service.bookCallCount, 0);
      expectNoException(tester);
    });

    testWidgets('picks a date and time, submits, and shows confirmation', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService();
      await _pumpHost(tester, service: service);
      await _openBooking(tester);
      await _pickTomorrowAndTime(tester);

      final Completer<void> gate = Completer<void>();
      service.bookGate = gate;
      await tester.ensureVisible(
        find.byKey(const Key('submitAppointmentBookingButton')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('submitAppointmentBookingButton')));
      await tester.pump();

      expect(service.bookCallCount, 1);
      expect(service.bookCalls.single.doctorId, fakeDoctorId);
      expect(
        service.bookCalls.single.scheduledAt.isAfter(DateTime.now()),
        isTrue,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.text('Appointment booked'), findsOneWidget);
      expect(find.text('Your appointment has been booked.'), findsOneWidget);
      expect(find.byKey(const Key('bookingConfirmationCard')), findsOneWidget);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
      expect(find.text('20 minutes'), findsOneWidget);
      expect(find.text('Booked'), findsOneWidget);
      final BuildContext context = tester.element(
        find.byType(BookAppointmentScreen),
      );
      expect(
        find.text(
          formatAppointmentDateTime(
            service.bookCalls.single.scheduledAt,
            context,
          ),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('bookingDoneButton')), findsOneWidget);
      expectNoException(tester);

      await tapFinder(tester, find.byKey(const Key('bookingDoneButton')));

      expect(find.byType(BookAppointmentScreen), findsNothing);
      expect(find.byKey(const Key('openBookingButton')), findsOneWidget);
    });

    testWidgets('shows conflict error and allows resubmitting', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService()
        ..bookError = const AppointmentException(AppointmentErrorCode.conflict);
      await _pumpHost(tester, service: service);
      await _openBooking(tester);
      await _pickTomorrowAndTime(tester);

      await tapFinder(
        tester,
        find.byKey(const Key('submitAppointmentBookingButton')),
      );

      expect(find.byKey(const Key('bookingErrorNotice')), findsOneWidget);
      expect(
        find.text(
          'The selected doctor or time is no longer available. Please choose '
          'again.',
        ),
        findsOneWidget,
      );
      expect(service.bookCallCount, 1);
      expect(find.byType(BookAppointmentScreen), findsOneWidget);

      service.bookError = null;
      await tapFinder(
        tester,
        find.byKey(const Key('submitAppointmentBookingButton')),
      );

      expect(find.byKey(const Key('bookingErrorNotice')), findsNothing);
      expect(find.text('Appointment booked'), findsOneWidget);
      expect(service.bookCallCount, 2);
    });

    testWidgets('renders Hindi booking form and validation on a narrow phone', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService();
      await _pumpHost(
        tester,
        service: service,
        hindi: true,
        size: const Size(320, 640),
      );
      await _openBooking(tester);

      expect(
        find.widgetWithText(AppBar, 'अपॉइंटमेंट बुक करें'),
        findsOneWidget,
      );
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(find.text('20 मिनट'), findsOneWidget);
      expect(find.text('तारीख और समय चुनें'), findsOneWidget);
      expect(find.text('तारीख'), findsOneWidget);
      expect(find.text('समय'), findsOneWidget);
      expectNoException(tester);

      await tapFinder(
        tester,
        find.byKey(const Key('submitAppointmentBookingButton')),
      );

      expect(find.text('कृपया तारीख चुनें।'), findsOneWidget);
      expect(find.text('कृपया समय चुनें।'), findsOneWidget);
      expect(service.bookCallCount, 0);
      expectNoException(tester);
    });
  });

  group('Booking validation helper', () {
    test('requires a future date and time', () async {
      final AppLocalizations l10n = await AppLocalizations.delegate.load(
        const Locale('en'),
      );
      final DateTime now = DateTime(2026, 12, 28, 10);

      expect(
        validateAppointmentScheduledAt(null, now, l10n),
        'Please choose a date and time in the future.',
      );
      expect(
        validateAppointmentScheduledAt(now, now, l10n),
        'Please choose a date and time in the future.',
      );
      expect(
        validateAppointmentScheduledAt(
          now.subtract(const Duration(minutes: 1)),
          now,
          l10n,
        ),
        'Please choose a date and time in the future.',
      );
      expect(
        validateAppointmentScheduledAt(
          now.add(const Duration(minutes: 1)),
          now,
          l10n,
        ),
        isNull,
      );
    });
  });
}

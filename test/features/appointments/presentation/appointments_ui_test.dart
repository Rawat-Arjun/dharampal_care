import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/features/appointments/data/appointment_repository.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:dharampal_care/features/appointments/presentation/appointment_display.dart';
import 'package:dharampal_care/features/appointments/presentation/screens/appointment_detail_screen.dart';
import 'package:dharampal_care/features/appointments/presentation/screens/appointments_screen.dart';
import 'package:dharampal_care/features/appointments/presentation/widgets/appointment_card.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/presentation/auth_test_helpers.dart';
import '../../doctors/fakes.dart';
import '../fakes.dart';

final DateTime _bookedAt = DateTime(2026, 12, 28, 15, 30);
final DateTime _cancelledAt = DateTime(2026, 12, 29, 11, 15);

class _AppointmentsTestApp extends StatelessWidget {
  const _AppointmentsTestApp({
    required this.localeController,
    required this.appointmentRepository,
    required this.doctorRepository,
  });

  final LocaleController localeController;
  final AppointmentRepository appointmentRepository;
  final DoctorRepository doctorRepository;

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
          home: Builder(
            builder: (BuildContext context) {
              final AppLocalizations l10n = AppLocalizations.of(context);
              return Scaffold(
                appBar: AppBar(title: Text(l10n.appointmentsTitle)),
                body: AppointmentsScreen(
                  appointmentRepository: appointmentRepository,
                  doctorRepository: doctorRepository,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

Future<LocaleController> _pumpAppointments(
  WidgetTester tester, {
  required FakeAppointmentService service,
  FakeDoctorService? doctorService,
  bool hindi = false,
  Size size = const Size(390, 844),
}) async {
  useViewport(tester, size);
  SharedPreferences.setMockInitialValues(<String, Object>{
    if (hindi) LocaleController.preferenceKey: 'hi',
  });
  final LocaleController localeController = await loadController();
  await tester.pumpWidget(
    _AppointmentsTestApp(
      localeController: localeController,
      appointmentRepository: AppointmentRepository(service: service),
      doctorRepository: DoctorRepository(
        service: doctorService ?? FakeDoctorService(),
      ),
    ),
  );
  return localeController;
}

String _formatted(WidgetTester tester, DateTime dateTime) {
  final BuildContext context = tester.element(find.byType(Scaffold).last);
  return formatAppointmentDateTime(dateTime, context);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Appointments list', () {
    testWidgets('shows loading then appointments using backend fields', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService(
        appointments: <Appointment>[
          sampleAppointment(scheduledAt: _bookedAt),
          sampleAppointment(
            id: '64b7f0c2a1b2c3d4e5f60722',
            scheduledAt: _cancelledAt,
            durationMinutes: 15,
            status: AppointmentStatus.cancelled,
          ),
        ],
      );
      final Completer<void> gate = Completer<void>();
      service.listGate = gate;

      await _pumpAppointments(tester, service: service);
      await tester.pump();

      expect(find.byKey(const Key('appointmentsLoadingView')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading appointments...'), findsOneWidget);
      expect(find.byType(AppointmentCard), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('appointmentsLoadingView')), findsNothing);
      expect(find.byKey(const Key('appointmentsListView')), findsOneWidget);
      expect(find.text('My appointments'), findsOneWidget);
      expect(
        find.text('Your booked and past appointments at Dharampal Hospital.'),
        findsOneWidget,
      );
      expect(find.byType(AppointmentCard), findsNWidgets(2));
      expect(find.text(_formatted(tester, _bookedAt)), findsOneWidget);
      expect(find.text(_formatted(tester, _cancelledAt)), findsOneWidget);
      expect(find.text('20 minutes'), findsOneWidget);
      expect(find.text('15 minutes'), findsOneWidget);
      expect(find.text('Booked'), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(
        find.byKey(const Key('refreshAppointmentsButton')),
        findsOneWidget,
      );
      expect(service.listCallCount, 1);
      expectNoException(tester);
      expect(find.textContaining('queue'), findsNothing);
    });

    testWidgets('shows empty state and refreshes the list', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService(
        appointments: <Appointment>[],
      );

      await _pumpAppointments(tester, service: service);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('appointmentsEmptyState')), findsOneWidget);
      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(find.text('No appointments yet'), findsOneWidget);
      expect(
        find.text('Appointments you book will appear here.'),
        findsOneWidget,
      );
      expect(find.byType(AppointmentCard), findsNothing);
      expect(
        find.byKey(const Key('refreshAppointmentsButton')),
        findsOneWidget,
      );

      service.appointments = <Appointment>[
        sampleAppointment(scheduledAt: _bookedAt),
      ];
      await tapFinder(
        tester,
        find.byKey(const Key('refreshAppointmentsButton')),
      );

      expect(find.byKey(const Key('appointmentsEmptyState')), findsNothing);
      expect(find.byType(AppointmentCard), findsOneWidget);
      expect(service.listCallCount, 2);
    });

    testWidgets('shows list error with localized message and retries', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService(
        appointments: <Appointment>[sampleAppointment(scheduledAt: _bookedAt)],
      )..listError = const AppointmentException(AppointmentErrorCode.network);

      await _pumpAppointments(tester, service: service);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('appointmentsErrorView')), findsOneWidget);
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text("We couldn't load appointments"), findsOneWidget);
      expect(
        find.text(
          "We couldn't reach the hospital service. Check your internet "
          'connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('retryAppointmentsButton')), findsOneWidget);
      expect(find.byType(AppointmentCard), findsNothing);

      service.listError = null;
      await tapFinder(tester, find.byKey(const Key('retryAppointmentsButton')));

      expect(find.byKey(const Key('appointmentsErrorView')), findsNothing);
      expect(find.byKey(const Key('appointmentsListView')), findsOneWidget);
      expect(find.byType(AppointmentCard), findsOneWidget);
      expect(service.listCallCount, 2);
    });

    testWidgets('maps a missing patient profile on the list to a safe error', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService()
        ..listError = const AppointmentException(AppointmentErrorCode.notFound);

      await _pumpAppointments(tester, service: service);
      await tester.pumpAndSettle();

      expect(
        find.text(
          "We couldn't find your patient profile. Please sign out and sign in "
          'again.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders Hindi list and detail on a narrow phone', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService(
        appointments: <Appointment>[sampleAppointment(scheduledAt: _bookedAt)],
      );

      await _pumpAppointments(
        tester,
        service: service,
        hindi: true,
        size: const Size(320, 640),
      );
      await tester.pumpAndSettle();

      expect(find.text('मेरे अपॉइंटमेंट'), findsOneWidget);
      expect(find.text('बुक किया गया'), findsOneWidget);
      expect(find.text('20 मिनट'), findsOneWidget);
      expect(find.text('रीफ़्रेश करें'), findsOneWidget);
      expectNoException(tester);

      await tapFinder(
        tester,
        find.byKey(const Key('appointmentCard_$fakeAppointmentId')),
      );

      expect(find.byType(AppointmentDetailScreen), findsOneWidget);
      expect(
        find.widgetWithText(AppBar, 'अपॉइंटमेंट की जानकारी'),
        findsOneWidget,
      );
      expect(find.text('डॉक्टर'), findsOneWidget);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(find.text('विशेषज्ञता'), findsOneWidget);
      expect(find.text('तारीख और समय'), findsOneWidget);
      expect(find.text('अवधि'), findsOneWidget);
      expect(find.text('स्थिति'), findsOneWidget);
      expect(find.text('अपॉइंटमेंट रद्द करें'), findsOneWidget);
      expect(find.text('बुक किया गया'), findsNWidgets(2));
      expectNoException(tester);

      await tapFinder(tester, find.byType(BackButton));
      expect(find.byKey(const Key('appointmentsListView')), findsOneWidget);
    });
  });

  group('Appointment detail and cancellation', () {
    testWidgets('opens detail, confirms keep, cancels and refreshes the list', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService(
        appointments: <Appointment>[sampleAppointment(scheduledAt: _bookedAt)],
      );
      await _pumpAppointments(tester, service: service);
      await tester.pumpAndSettle();

      final Completer<void> detailGate = Completer<void>();
      service.detailGate = detailGate;
      await tester.tap(
        find.byKey(const Key('appointmentCard_$fakeAppointmentId')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(AppointmentDetailScreen), findsOneWidget);
      expect(
        find.byKey(const Key('appointmentDetailLoadingView')),
        findsOneWidget,
      );
      expect(find.text('Loading appointment details...'), findsOneWidget);
      expect(
        find.widgetWithText(AppBar, 'Appointment details'),
        findsOneWidget,
      );
      expect(service.detailCallCount, 1);
      expect(service.requestedAppointmentIds, <String>[fakeAppointmentId]);

      detailGate.complete();
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('appointmentDetailLoadingView')),
        findsNothing,
      );
      expect(find.byKey(const Key('appointmentDetailsCard')), findsOneWidget);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
      expect(find.text(_formatted(tester, _bookedAt)), findsOneWidget);
      expect(find.text('20 minutes'), findsOneWidget);
      expect(find.text('Booked'), findsNWidgets(2));
      expect(find.byKey(const Key('cancelAppointmentButton')), findsOneWidget);

      await tapFinder(tester, find.byKey(const Key('cancelAppointmentButton')));
      expect(find.text('Cancel this appointment?'), findsOneWidget);
      expect(
        find.text(
          'This will cancel your appointment. You can book a new '
          'appointment later.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('keepAppointmentButton')), findsOneWidget);
      expect(
        find.byKey(const Key('confirmCancelAppointmentButton')),
        findsOneWidget,
      );

      await tapFinder(tester, find.byKey(const Key('keepAppointmentButton')));
      expect(find.text('Cancel this appointment?'), findsNothing);
      expect(service.cancelCallCount, 0);
      expect(find.text('Booked'), findsNWidgets(2));

      await tapFinder(tester, find.byKey(const Key('cancelAppointmentButton')));
      final Completer<void> cancelGate = Completer<void>();
      service.cancelGate = cancelGate;
      await tester.tap(find.byKey(const Key('confirmCancelAppointmentButton')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Cancel this appointment?'), findsNothing);
      expect(service.cancelCallCount, 1);
      expect(find.byKey(const Key('cancelAppointmentButton')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      cancelGate.complete();
      await tester.pumpAndSettle();

      expect(service.cancelledAppointmentIds, <String>[fakeAppointmentId]);
      expect(find.text('Cancelled'), findsNWidgets(2));
      expect(
        find.byKey(const Key('appointmentCancelledNotice')),
        findsOneWidget,
      );
      expect(find.text('Appointment cancelled.'), findsOneWidget);
      expect(find.byKey(const Key('cancelAppointmentButton')), findsNothing);
      expect(service.listCallCount, 2);

      await tapFinder(tester, find.byType(BackButton));
      expect(find.byKey(const Key('appointmentsListView')), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.byType(AppointmentCard), findsOneWidget);
    });

    testWidgets('detail network error can be retried', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService()
        ..detailError = const AppointmentException(
          AppointmentErrorCode.network,
        );
      await _pumpAppointments(tester, service: service);
      await tester.pumpAndSettle();

      await tapFinder(
        tester,
        find.byKey(const Key('appointmentCard_$fakeAppointmentId')),
      );

      expect(
        find.byKey(const Key('appointmentDetailErrorView')),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(AppBar, 'Appointment details'),
        findsOneWidget,
      );
      expect(find.text("We couldn't load appointment details"), findsOneWidget);
      expect(
        find.text(
          "We couldn't reach the hospital service. Check your internet "
          'connection and try again.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('retryAppointmentDetailsButton')),
        findsOneWidget,
      );

      service.detailError = null;
      await tapFinder(
        tester,
        find.byKey(const Key('retryAppointmentDetailsButton')),
      );

      expect(find.byKey(const Key('appointmentDetailErrorView')), findsNothing);
      expect(find.byKey(const Key('appointmentDetailsCard')), findsOneWidget);
      expect(service.detailCallCount, 2);
    });

    testWidgets('missing appointment shows not found and returns to list', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService()
        ..detailError = const AppointmentException(
          AppointmentErrorCode.notFound,
        );
      await _pumpAppointments(tester, service: service);
      await tester.pumpAndSettle();

      await tapFinder(
        tester,
        find.byKey(const Key('appointmentCard_$fakeAppointmentId')),
      );

      expect(
        find.byKey(const Key('appointmentDetailErrorView')),
        findsOneWidget,
      );
      expect(find.text('Appointment not found'), findsOneWidget);
      expect(
        find.text(
          'This appointment is no longer available. Go back to see your '
          'appointments.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('backToAppointmentsButton')), findsOneWidget);
      expect(
        find.byKey(const Key('retryAppointmentDetailsButton')),
        findsNothing,
      );

      await tapFinder(
        tester,
        find.byKey(const Key('backToAppointmentsButton')),
      );

      expect(find.byType(AppointmentDetailScreen), findsNothing);
      expect(find.byKey(const Key('appointmentsListView')), findsOneWidget);
    });

    testWidgets('forbidden detail shows terminal access error', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService()
        ..detailError = const AppointmentException(
          AppointmentErrorCode.forbidden,
        );
      await _pumpAppointments(tester, service: service);
      await tester.pumpAndSettle();

      await tapFinder(
        tester,
        find.byKey(const Key('appointmentCard_$fakeAppointmentId')),
      );

      expect(
        find.text('You do not have access to this appointment.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('backToAppointmentsButton')), findsOneWidget);
      expect(
        find.byKey(const Key('retryAppointmentDetailsButton')),
        findsNothing,
      );
    });

    testWidgets('cancellation error keeps the booked appointment and retries', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service =
          FakeAppointmentService(
              appointments: <Appointment>[
                sampleAppointment(scheduledAt: _bookedAt),
              ],
            )
            ..cancelError = const AppointmentException(
              AppointmentErrorCode.conflict,
            );
      await _pumpAppointments(tester, service: service);
      await tester.pumpAndSettle();

      await tapFinder(
        tester,
        find.byKey(const Key('appointmentCard_$fakeAppointmentId')),
      );
      await tapFinder(tester, find.byKey(const Key('cancelAppointmentButton')));
      await tapFinder(
        tester,
        find.byKey(const Key('confirmCancelAppointmentButton')),
      );

      expect(
        find.byKey(const Key('cancelAppointmentErrorNotice')),
        findsOneWidget,
      );
      expect(
        find.text('Only booked appointments can be cancelled.'),
        findsOneWidget,
      );
      expect(find.text('Booked'), findsNWidgets(2));
      expect(find.byKey(const Key('cancelAppointmentButton')), findsOneWidget);
      expect(service.cancelCallCount, 1);

      service.cancelError = null;
      await tapFinder(tester, find.byKey(const Key('cancelAppointmentButton')));
      await tapFinder(
        tester,
        find.byKey(const Key('confirmCancelAppointmentButton')),
      );

      expect(find.text('Cancelled'), findsNWidgets(2));
      expect(service.cancelCallCount, 2);
    });

    testWidgets('a completed appointment cannot be cancelled', (
      WidgetTester tester,
    ) async {
      final FakeAppointmentService service = FakeAppointmentService(
        appointments: <Appointment>[
          sampleAppointment(
            scheduledAt: _bookedAt,
            status: AppointmentStatus.completed,
          ),
        ],
      );
      await _pumpAppointments(tester, service: service);
      await tester.pumpAndSettle();

      expect(find.text('Completed'), findsOneWidget);
      await tapFinder(
        tester,
        find.byKey(const Key('appointmentCard_$fakeAppointmentId')),
      );

      expect(find.text('Completed'), findsNWidgets(2));
      expect(find.byKey(const Key('cancelAppointmentButton')), findsNothing);
    });
  });
}

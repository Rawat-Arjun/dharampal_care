import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_theme.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/core/widgets/language_selector.dart';
import 'package:dharampal_care/features/doctors/data/doctor_repository.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';
import 'package:dharampal_care/features/doctors/presentation/screens/doctor_detail_screen.dart';
import 'package:dharampal_care/features/doctors/presentation/widgets/doctor_card.dart';
import 'package:dharampal_care/features/home/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/presentation/auth_test_helpers.dart';
import '../fakes.dart';

const String _doctorOneId = '64b7f0c2a1b2c3d4e5f60718';
const String _doctorTwoId = '64b7f0c2a1b2c3d4e5f60719';
const String _inactiveDoctorId = '64b7f0c2a1b2c3d4e5f60720';

Doctor _doctorOne() {
  return sampleDoctor(
    id: _doctorOneId,
    fullName: 'Dr. Ramesh Kumar',
    specialization: 'Cardiology',
    consultationDurationMinutes: 20,
  );
}

Doctor _doctorTwo() {
  return sampleDoctor(
    id: _doctorTwoId,
    fullName: 'Dr. Priya Singh',
    specialization: 'Dermatology',
    consultationDurationMinutes: 15,
  );
}

Doctor _inactiveDoctor() {
  return sampleDoctor(
    id: _inactiveDoctorId,
    fullName: 'Dr. Neha Verma',
    specialization: 'Orthopedics',
    availabilityStatus: DoctorAvailabilityStatus.inactive,
  );
}

class _HomeTestApp extends StatelessWidget {
  const _HomeTestApp({
    required this.localeController,
    required this.repository,
  });

  final LocaleController localeController;
  final DoctorRepository repository;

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
              doctorRepository: repository,
            ),
          ),
        );
      },
    );
  }
}

Future<LocaleController> _pumpHome(
  WidgetTester tester, {
  required FakeDoctorService service,
  bool hindi = false,
  Size size = const Size(390, 844),
}) async {
  useViewport(tester, size);
  SharedPreferences.setMockInitialValues(<String, Object>{
    if (hindi) LocaleController.preferenceKey: 'hi',
  });
  final LocaleController localeController = await loadController();
  await tester.pumpWidget(
    _HomeTestApp(
      localeController: localeController,
      repository: DoctorRepository(service: service),
    ),
  );
  return localeController;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Home doctor listing', () {
    testWidgets('shows loading then active doctors using backend fields', (
      WidgetTester tester,
    ) async {
      final FakeDoctorService service = FakeDoctorService(
        doctors: <Doctor>[_doctorOne(), _doctorTwo(), _inactiveDoctor()],
      );
      final Completer<void> gate = Completer<void>();
      service.listGate = gate;

      await _pumpHome(tester, service: service);
      await tester.pump();

      expect(find.byKey(const Key('doctorsLoadingView')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading doctors...'), findsOneWidget);
      expect(find.byType(DoctorCard), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('doctorsLoadingView')), findsNothing);
      expect(find.byKey(const Key('doctorsListView')), findsOneWidget);
      expect(find.text('Doctors'), findsOneWidget);
      expect(
        find.text('Active doctors available at Dharampal Hospital.'),
        findsOneWidget,
      );
      expect(find.byType(DoctorCard), findsNWidgets(2));

      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
      expect(find.text('20 minutes'), findsOneWidget);
      expect(find.text('Dr. Priya Singh'), findsOneWidget);
      expect(find.text('Dermatology'), findsOneWidget);
      expect(find.text('15 minutes'), findsOneWidget);
      expect(find.text('Active'), findsNWidgets(2));
      expect(find.text('Dr. Neha Verma'), findsNothing);
      expect(find.byType(LanguageSelector), findsOneWidget);
      expect(service.listCallCount, 1);
      expectNoException(tester);
    });

    testWidgets('shows empty state when there are no active doctors', (
      WidgetTester tester,
    ) async {
      final FakeDoctorService service = FakeDoctorService(
        doctors: <Doctor>[_inactiveDoctor()],
      );

      await _pumpHome(tester, service: service);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('doctorsEmptyState')), findsOneWidget);
      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(find.text('No doctors available'), findsOneWidget);
      expect(
        find.text('Active doctors will appear here when available.'),
        findsOneWidget,
      );
      expect(find.byType(DoctorCard), findsNothing);
      expect(find.byType(LanguageSelector), findsOneWidget);
      expect(service.listCallCount, 1);
    });

    testWidgets('shows network error and retries the request', (
      WidgetTester tester,
    ) async {
      final FakeDoctorService service = FakeDoctorService(
        doctors: <Doctor>[_doctorOne()],
      )..listError = const DoctorException(DoctorErrorCode.network);

      await _pumpHome(tester, service: service);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('doctorsErrorView')), findsOneWidget);
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text("We couldn't load doctors"), findsOneWidget);
      expect(
        find.text(
          "We couldn't reach the hospital service. Check your internet "
          'connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('retryDoctorsButton')), findsOneWidget);
      expect(find.byType(LanguageSelector), findsOneWidget);
      expect(service.listCallCount, 1);

      service.listError = null;
      await tapFinder(tester, find.byKey(const Key('retryDoctorsButton')));

      expect(find.byKey(const Key('doctorsErrorView')), findsNothing);
      expect(find.byKey(const Key('doctorsListView')), findsOneWidget);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(service.listCallCount, 2);
    });

    testWidgets('switches language on Home without losing the doctor list', (
      WidgetTester tester,
    ) async {
      final FakeDoctorService service = FakeDoctorService(
        doctors: <Doctor>[_doctorOne()],
      );
      final LocaleController localeController = await _pumpHome(
        tester,
        service: service,
      );
      await tester.pumpAndSettle();

      await tapFinder(tester, find.text('हिंदी'));

      expect(localeController.locale, LocaleController.hindi);
      expect(find.text('डॉक्टर'), findsOneWidget);
      expect(find.text('20 मिनट'), findsOneWidget);
      expect(find.text('सक्रिय'), findsOneWidget);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(service.listCallCount, 1);

      await tapFinder(tester, find.text('English'));

      expect(localeController.locale, LocaleController.english);
      expect(find.text('Doctors'), findsOneWidget);
      expect(find.text('20 minutes'), findsOneWidget);
    });

    testWidgets('renders Hindi doctor list and detail on a narrow phone', (
      WidgetTester tester,
    ) async {
      final FakeDoctorService service = FakeDoctorService(
        doctors: <Doctor>[_doctorOne()],
        details: <String, Doctor>{_doctorOneId: _doctorOne()},
      );

      await _pumpHome(
        tester,
        service: service,
        hindi: true,
        size: const Size(320, 640),
      );
      await tester.pumpAndSettle();

      expect(find.text('डॉक्टर'), findsOneWidget);
      expect(
        find.text('धरमपाल अस्पताल में उपलब्ध सक्रिय डॉक्टर।'),
        findsOneWidget,
      );
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
      expect(find.text('20 मिनट'), findsOneWidget);
      expect(find.text('सक्रिय'), findsOneWidget);
      expectNoException(tester);

      await tapFinder(
        tester,
        find.byKey(const Key('doctorCard_$_doctorOneId')),
      );

      expect(find.byType(DoctorDetailScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'डॉक्टर की जानकारी'), findsOneWidget);
      expect(find.text('विशेषज्ञता'), findsOneWidget);
      expect(find.text('परामर्श अवधि'), findsOneWidget);
      expect(find.text('उपलब्धता'), findsWidgets);
      expect(find.text('20 मिनट'), findsOneWidget);
      expect(find.text('सक्रिय'), findsNWidgets(2));
      expectNoException(tester);

      await tapFinder(tester, find.byType(BackButton));

      expect(find.byType(DoctorDetailScreen), findsNothing);
      expect(find.text('डॉक्टर'), findsOneWidget);
    });
  });

  group('Doctor detail flow', () {
    testWidgets('tapping a doctor loads details through the repository', (
      WidgetTester tester,
    ) async {
      final Doctor doctor = _doctorOne();
      final FakeDoctorService service = FakeDoctorService(
        doctors: <Doctor>[doctor],
        details: <String, Doctor>{_doctorOneId: doctor},
      );
      await _pumpHome(tester, service: service);
      await tester.pumpAndSettle();

      final Completer<void> gate = Completer<void>();
      service.detailGate = gate;

      await tester.tap(find.byKey(const Key('doctorCard_$_doctorOneId')));
      await tester.pump();
      await tester.pump();

      expect(find.byType(DoctorDetailScreen), findsOneWidget);
      expect(find.byKey(const Key('doctorDetailLoadingView')), findsOneWidget);
      expect(find.text('Loading doctor details...'), findsOneWidget);
      expect(find.text('Doctor details'), findsOneWidget);
      expect(service.detailCallCount, 1);
      expect(service.requestedDoctorIds, <String>[_doctorOneId]);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('doctorDetailLoadingView')), findsNothing);
      expect(find.widgetWithText(AppBar, 'Doctor details'), findsOneWidget);
      expect(find.byKey(const Key('doctorDetailsCard')), findsOneWidget);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(find.text('Cardiology'), findsNWidgets(2));
      expect(find.text('Specialization'), findsOneWidget);
      expect(find.text('Consultation duration'), findsOneWidget);
      expect(find.text('20 minutes'), findsOneWidget);
      expect(find.text('Availability'), findsOneWidget);
      expect(find.text('Active'), findsNWidgets(2));
      expect(find.byKey(const Key('bookAppointmentButton')), findsOneWidget);
      expect(find.text('Book appointment'), findsOneWidget);

      await tapFinder(tester, find.byType(BackButton));

      expect(find.byType(DoctorDetailScreen), findsNothing);
      expect(find.byKey(const Key('doctorsListView')), findsOneWidget);
      expect(service.listCallCount, 1);
    });

    testWidgets('detail network error can be retried', (
      WidgetTester tester,
    ) async {
      final FakeDoctorService service = FakeDoctorService(
        doctors: <Doctor>[_doctorOne()],
      )..detailError = const DoctorException(DoctorErrorCode.network);
      await _pumpHome(tester, service: service);
      await tester.pumpAndSettle();

      await tapFinder(
        tester,
        find.byKey(const Key('doctorCard_$_doctorOneId')),
      );

      expect(find.byKey(const Key('doctorDetailErrorView')), findsOneWidget);
      expect(find.text("We couldn't load doctor details"), findsOneWidget);
      expect(
        find.text(
          "We couldn't reach the hospital service. Check your internet "
          'connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(AppBar, 'Doctor details'), findsOneWidget);
      expect(find.byKey(const Key('retryDoctorDetailsButton')), findsOneWidget);
      expect(service.detailCallCount, 1);

      service.detailError = null;
      await tapFinder(
        tester,
        find.byKey(const Key('retryDoctorDetailsButton')),
      );

      expect(find.byKey(const Key('doctorDetailErrorView')), findsNothing);
      expect(find.byKey(const Key('doctorDetailsCard')), findsOneWidget);
      expect(find.text('Dr. Ramesh Kumar'), findsOneWidget);
      expect(service.detailCallCount, 2);
    });

    testWidgets('missing doctor shows not found state and returns to list', (
      WidgetTester tester,
    ) async {
      final FakeDoctorService service = FakeDoctorService(
        doctors: <Doctor>[_doctorOne()],
      )..detailError = const DoctorException(DoctorErrorCode.notFound);
      await _pumpHome(tester, service: service);
      await tester.pumpAndSettle();

      await tapFinder(
        tester,
        find.byKey(const Key('doctorCard_$_doctorOneId')),
      );

      expect(find.byKey(const Key('doctorDetailErrorView')), findsOneWidget);
      expect(find.text('Doctor not found'), findsOneWidget);
      expect(
        find.text(
          'This doctor is no longer available. Go back to see the current '
          'list of doctors.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('backToDoctorsButton')), findsOneWidget);
      expect(find.byKey(const Key('retryDoctorDetailsButton')), findsNothing);
      expect(find.widgetWithText(AppBar, 'Doctor details'), findsOneWidget);

      await tapFinder(tester, find.byKey(const Key('backToDoctorsButton')));

      expect(find.byType(DoctorDetailScreen), findsNothing);
      expect(find.byKey(const Key('doctorsListView')), findsOneWidget);
      expect(service.listCallCount, 1);
    });

    testWidgets('inactive doctor shows notice instead of booking button', (
      WidgetTester tester,
    ) async {
      final Doctor inactiveDoctor = _inactiveDoctor();
      final FakeDoctorService service = FakeDoctorService(
        doctors: <Doctor>[inactiveDoctor],
        details: <String, Doctor>{_inactiveDoctorId: inactiveDoctor},
      );
      final LocaleController localeController = await loadController();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          locale: localeController.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DoctorDetailScreen(
            doctorId: _inactiveDoctorId,
            doctorRepository: DoctorRepository(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('doctorDetailsCard')), findsOneWidget);
      expect(find.text('Dr. Neha Verma'), findsOneWidget);
      expect(find.byKey(const Key('bookAppointmentButton')), findsNothing);
      expect(find.byKey(const Key('doctorUnavailableNotice')), findsOneWidget);
      expect(
        find.text('This doctor is not currently available for booking.'),
        findsOneWidget,
      );
      expectNoException(tester);
    });
  });
}

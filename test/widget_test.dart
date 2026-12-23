import 'package:dharampal_care/app/app.dart';
import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/presentation/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/auth/fakes.dart';

Future<LocaleController> _loadController() async {
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  return LocaleController.load(preferences: preferences);
}

Future<void> _pumpApp(
  WidgetTester tester,
  LocaleController localeController,
) async {
  final FakeAuthService authService = FakeAuthService();
  final AuthController authController = AuthController(
    authService: authService,
    patientProfileService: FakePatientProfileService(),
  );
  addTearDown(() async {
    authController.dispose();
    await authService.dispose();
  });
  await tester.pumpWidget(
    DharampalCareApp(
      localeController: localeController,
      authController: authController,
    ),
  );
  await tester.pumpAndSettle();
}

/// Uses a typical phone portrait viewport so onboarding content is laid out
/// like it is on a device.
void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('shows the themed WelcomeScreen in English by default', (
    WidgetTester tester,
  ) async {
    _usePhoneViewport(tester);
    await _pumpApp(tester, await _loadController());

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(MainShell), findsNothing);
    expect(find.text('Welcome to Dharampal Care'), findsOneWidget);
    expect(
      find.text(
        'Book appointments, check your place in the queue and keep your '
        'hospital records safe — all in one app.',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
    expect(
      find.widgetWithText(OutlinedButton, 'Create Account'),
      findsOneWidget,
    );
    expect(find.text('Choose language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('हिंदी'), findsOneWidget);

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(app.theme?.colorScheme.primary, AppColors.primary);
    expect(app.theme?.scaffoldBackgroundColor, AppColors.background);
    expect(app.themeMode, ThemeMode.light);
    expect(app.darkTheme, isNull);
    expect(app.locale, LocaleController.english);
    expect(app.supportedLocales, AppLocalizations.supportedLocales);
    expect(app.localizationsDelegates, AppLocalizations.localizationsDelegates);
  });

  testWidgets('renders Hindi when Hindi is the saved language', (
    WidgetTester tester,
  ) async {
    _usePhoneViewport(tester);
    SharedPreferences.setMockInitialValues(<String, Object>{
      LocaleController.preferenceKey: 'hi',
    });

    await _pumpApp(tester, await _loadController());

    expect(find.text('धरमपाल केयर में आपका स्वागत है'), findsOneWidget);
    expect(
      find.text(
        'अपॉइंटमेंट बुक करें, कतार में अपनी बारी देखें और अस्पताल के रिकॉर्ड '
        'एक ही ऐप में सुरक्षित रखें।',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'लॉगिन'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'खाता बनाएं'), findsOneWidget);
    expect(find.text('भाषा चुनें'), findsOneWidget);

    expect(find.text('Welcome to Dharampal Care'), findsNothing);
    expect(find.text('Login'), findsNothing);
    expect(find.text('Create Account'), findsNothing);

    final SegmentedButton<Locale> selector = tester
        .widget<SegmentedButton<Locale>>(find.byType(SegmentedButton<Locale>));
    expect(selector.selected, <Locale>{LocaleController.hindi});
  });

  testWidgets('switching language updates the UI without a restart', (
    WidgetTester tester,
  ) async {
    _usePhoneViewport(tester);
    final LocaleController controller = await _loadController();
    await _pumpApp(tester, controller);

    expect(find.text('Welcome to Dharampal Care'), findsOneWidget);

    await tester.ensureVisible(find.text('हिंदी'));
    await tester.tap(find.text('हिंदी'));
    await tester.pumpAndSettle();

    expect(controller.locale, LocaleController.hindi);
    expect(find.text('धरमपाल केयर में आपका स्वागत है'), findsOneWidget);
    expect(find.text('लॉगिन'), findsOneWidget);
    expect(find.text('Welcome to Dharampal Care'), findsNothing);
    expect(find.text('Login'), findsNothing);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
      LocaleController.hindi,
    );

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getString(LocaleController.preferenceKey),
      LocaleController.hindi.languageCode,
    );

    await tester.ensureVisible(find.text('English'));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(controller.locale, LocaleController.english);
    expect(find.text('Welcome to Dharampal Care'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('धरमपाल केयर में आपका स्वागत है'), findsNothing);
    expect(
      preferences.getString(LocaleController.preferenceKey),
      LocaleController.english.languageCode,
    );
  });

  testWidgets('selected language is restored after an app restart', (
    WidgetTester tester,
  ) async {
    _usePhoneViewport(tester);
    final LocaleController firstLaunch = await _loadController();
    await _pumpApp(tester, firstLaunch);

    await tester.ensureVisible(find.text('हिंदी'));
    await tester.tap(find.text('हिंदी'));
    await tester.pumpAndSettle();
    expect(find.text('लॉगिन'), findsOneWidget);

    // Simulate a fresh launch: a new controller reads the saved preference.
    final LocaleController secondLaunch = await _loadController();
    expect(secondLaunch.locale, LocaleController.hindi);

    await _pumpApp(tester, secondLaunch);

    expect(find.text('धरमपाल केयर में आपका स्वागत है'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'लॉगिन'), findsOneWidget);
    expect(find.text('Login'), findsNothing);
  });

  testWidgets('unsupported language falls back to English', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) {
            final AppLocalizations l10n = AppLocalizations.of(context);
            return Scaffold(
              body: Text('${l10n.localeName}|${l10n.homeContinueButton}'),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('en|Continue'), findsOneWidget);
  });
}

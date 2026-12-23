import 'package:dharampal_care/app/app.dart';
import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/features/home/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<LocaleController> _loadController() async {
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  return LocaleController.load(preferences: preferences);
}

/// Uses a typical phone portrait viewport so the home content and bottom
/// navigation bar are laid out like they are on a device.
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

  testWidgets('shows the themed HomeScreen in English by default', (
    WidgetTester tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      DharampalCareApp(localeController: await _loadController()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Dharampal Care'), findsNWidgets(2));
    expect(find.text('Your hospital, here for you.'), findsOneWidget);
    expect(find.text('Patient services are coming soon.'), findsOneWidget);
    expect(find.text('Choose language'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Continue'), findsOneWidget);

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

    await tester.pumpWidget(
      DharampalCareApp(localeController: await _loadController()),
    );
    await tester.pumpAndSettle();

    expect(find.text('धरमपाल केयर'), findsNWidgets(2));
    expect(find.text('आपका अस्पताल, हमेशा आपके साथ।'), findsOneWidget);
    expect(find.text('मरीज़ों के लिए सेवाएँ जल्द शुरू होंगी।'), findsOneWidget);
    expect(find.text('भाषा चुनें'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'आगे बढ़ें'), findsOneWidget);

    expect(find.text('Dharampal Care'), findsNothing);
    expect(find.text('Your hospital, here for you.'), findsNothing);
    expect(find.text('Continue'), findsNothing);

    final SegmentedButton<Locale> selector = tester
        .widget<SegmentedButton<Locale>>(find.byType(SegmentedButton<Locale>));
    expect(selector.selected, <Locale>{LocaleController.hindi});

    final Finder continueButton = find.widgetWithText(
      FilledButton,
      'आगे बढ़ें',
    );
    await tester.ensureVisible(continueButton);
    await tester.pumpAndSettle();
    await tester.tap(continueButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('यह सेवा जल्द उपलब्ध होगी।'), findsOneWidget);
  });

  testWidgets('switching language updates the UI without a restart', (
    WidgetTester tester,
  ) async {
    _usePhoneViewport(tester);
    final LocaleController controller = await _loadController();
    await tester.pumpWidget(DharampalCareApp(localeController: controller));
    await tester.pumpAndSettle();

    expect(find.text('Your hospital, here for you.'), findsOneWidget);

    await tester.ensureVisible(find.text('हिंदी'));
    await tester.tap(find.text('हिंदी'));
    await tester.pumpAndSettle();

    expect(controller.locale, LocaleController.hindi);
    expect(find.text('आपका अस्पताल, हमेशा आपके साथ।'), findsOneWidget);
    expect(find.text('आगे बढ़ें'), findsOneWidget);
    expect(find.text('Your hospital, here for you.'), findsNothing);
    expect(find.text('Continue'), findsNothing);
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
    expect(find.text('Your hospital, here for you.'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('आपका अस्पताल, हमेशा आपके साथ।'), findsNothing);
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
    await tester.pumpWidget(DharampalCareApp(localeController: firstLaunch));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('हिंदी'));
    await tester.tap(find.text('हिंदी'));
    await tester.pumpAndSettle();
    expect(find.text('आगे बढ़ें'), findsOneWidget);

    // Simulate a fresh launch: a new controller reads the saved preference.
    final LocaleController secondLaunch = await _loadController();
    expect(secondLaunch.locale, LocaleController.hindi);

    await tester.pumpWidget(DharampalCareApp(localeController: secondLaunch));
    await tester.pumpAndSettle();

    expect(find.text('आगे बढ़ें'), findsOneWidget);
    expect(find.text('भाषा चुनें'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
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

  testWidgets('Continue button shows the localized coming soon message', (
    WidgetTester tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      DharampalCareApp(localeController: await _loadController()),
    );
    await tester.pumpAndSettle();

    final Finder continueButton = find.widgetWithText(FilledButton, 'Continue');
    await tester.ensureVisible(continueButton);
    await tester.pumpAndSettle();
    await tester.tap(continueButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('This service will be available soon.'), findsOneWidget);
  });
}

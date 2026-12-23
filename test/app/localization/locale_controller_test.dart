import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('LocaleController', () {
    test('defaults to English when nothing has been saved', () async {
      final LocaleController controller = await LocaleController.load();

      expect(controller.locale, LocaleController.english);
      expect(controller.locale.languageCode, 'en');
    });

    test('restores a saved Hindi selection', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        LocaleController.preferenceKey: 'hi',
      });

      final LocaleController controller = await LocaleController.load();

      expect(controller.locale, LocaleController.hindi);
    });

    test('falls back to English for an unsupported saved language', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        LocaleController.preferenceKey: 'fr',
      });

      final LocaleController controller = await LocaleController.load();

      expect(controller.locale, LocaleController.english);
    });

    test('setLocale updates state, notifies listeners and persists', () async {
      final LocaleController controller = await LocaleController.load();
      int notifications = 0;
      controller.addListener(() => notifications++);

      await controller.setLocale(LocaleController.hindi);

      expect(controller.locale, LocaleController.hindi);
      expect(notifications, 1);

      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      expect(preferences.getString(LocaleController.preferenceKey), 'hi');

      await controller.setLocale(LocaleController.english);

      expect(controller.locale, LocaleController.english);
      expect(notifications, 2);
      expect(preferences.getString(LocaleController.preferenceKey), 'en');
    });

    test('setLocale with the current language does not notify', () async {
      final LocaleController controller = await LocaleController.load();
      int notifications = 0;
      controller.addListener(() => notifications++);

      await controller.setLocale(LocaleController.english);

      expect(notifications, 0);
      expect(controller.locale, LocaleController.english);
    });

    test('setLocale normalizes unsupported locales to English', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        LocaleController.preferenceKey: 'hi',
      });
      final LocaleController controller = await LocaleController.load();

      await controller.setLocale(const Locale('fr'));

      expect(controller.locale, LocaleController.english);
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      expect(preferences.getString(LocaleController.preferenceKey), 'en');
    });

    test('setLocale matches by language code regardless of region', () async {
      final LocaleController controller = await LocaleController.load();

      await controller.setLocale(const Locale('hi', 'IN'));

      expect(controller.locale, LocaleController.hindi);
    });

    test('supported locales match the generated localizations', () {
      expect(
        LocaleController.supportedLocales,
        AppLocalizations.supportedLocales,
      );
      expect(LocaleController.english, const Locale('en'));
      expect(LocaleController.hindi, const Locale('hi'));
    });
  });
}

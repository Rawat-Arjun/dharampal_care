import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the patient's chosen language and saves it on the device.
///
/// The controller is independent of the UI: [DharampalCareApp] listens to it
/// and rebuilds `MaterialApp` with the new [locale], while screens only read
/// [locale] and call [setLocale].
class LocaleController extends ChangeNotifier {
  LocaleController(this._preferences, {Locale initialLocale = english})
    : _locale = normalize(initialLocale);

  /// Language used on first launch and whenever a saved or requested language
  /// is not supported.
  static const Locale english = Locale('en');
  static const Locale hindi = Locale('hi');

  /// Languages the application ships translations for.
  static const List<Locale> supportedLocales = <Locale>[english, hindi];

  /// Key under which the selected language code is stored.
  static const String preferenceKey = 'app_locale';

  final SharedPreferences _preferences;
  Locale _locale;

  /// The currently selected locale.
  Locale get locale => _locale;

  /// Returns the supported locale matching [locale]'s language code, or
  /// [english] when there is no match.
  static Locale normalize(Locale locale) {
    for (final Locale supported in supportedLocales) {
      if (supported.languageCode == locale.languageCode) {
        return supported;
      }
    }
    return english;
  }

  /// Reads the saved language and returns a ready-to-use controller.
  ///
  /// Falls back to [english] when nothing has been saved yet.
  static Future<LocaleController> load({SharedPreferences? preferences}) async {
    final SharedPreferences prefs =
        preferences ?? await SharedPreferences.getInstance();
    final Locale saved = normalize(
      Locale(prefs.getString(preferenceKey) ?? english.languageCode),
    );
    return LocaleController(prefs, initialLocale: saved);
  }

  /// Switches the application language and saves the choice for next launch.
  ///
  /// Unsupported locales fall back to [english]. Calling this with the
  /// already selected language does nothing.
  Future<void> setLocale(Locale locale) async {
    final Locale next = normalize(locale);
    if (next == _locale) {
      return;
    }

    _locale = next;
    notifyListeners();
    await _preferences.setString(preferenceKey, next.languageCode);
  }
}

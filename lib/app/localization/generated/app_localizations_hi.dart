// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'धरमपाल केयर';

  @override
  String get homeTagline => 'आपका अस्पताल, हमेशा आपके साथ।';

  @override
  String get homeComingSoonMessage => 'मरीज़ों के लिए सेवाएँ जल्द शुरू होंगी।';

  @override
  String get homeServiceUnavailableMessage => 'यह सेवा जल्द उपलब्ध होगी।';

  @override
  String get homeContinueButton => 'आगे बढ़ें';

  @override
  String get languageSelectorLabel => 'भाषा चुनें';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी';
}

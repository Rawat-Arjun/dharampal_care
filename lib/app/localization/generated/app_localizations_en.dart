// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Dharampal Care';

  @override
  String get homeTagline => 'Your hospital, here for you.';

  @override
  String get homeComingSoonMessage => 'Patient services are coming soon.';

  @override
  String get homeServiceUnavailableMessage =>
      'This service will be available soon.';

  @override
  String get homeContinueButton => 'Continue';

  @override
  String get languageSelectorLabel => 'Choose language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get navHome => 'Home';

  @override
  String get navQueue => 'My Queue';

  @override
  String get navAppointments => 'Appointments';

  @override
  String get navRecords => 'Records';

  @override
  String get navProfile => 'Profile';

  @override
  String get queueTitle => 'My Queue';

  @override
  String get queuePlaceholder =>
      'Your queue number and status will appear here.';

  @override
  String get appointmentsTitle => 'Appointments';

  @override
  String get appointmentsPlaceholder => 'Your appointments will appear here.';

  @override
  String get recordsTitle => 'Records';

  @override
  String get recordsPlaceholder => 'Your medical records will appear here.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profilePlaceholder => 'Your profile details will appear here.';
}

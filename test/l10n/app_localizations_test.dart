import 'dart:convert';
import 'dart:io';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _readArb(String path) {
  return jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
}

Set<String> _messageKeys(Map<String, dynamic> arb) {
  return arb.keys.where((String key) => !key.startsWith('@')).toSet();
}

void main() {
  group('Generated localizations', () {
    test('English translations load correctly', () async {
      final AppLocalizations en = await AppLocalizations.delegate.load(
        const Locale('en'),
      );

      expect(en.localeName, 'en');
      expect(en.appTitle, 'Dharampal Care');
      expect(en.homeTagline, 'Your hospital, here for you.');
      expect(en.homeComingSoonMessage, 'Patient services are coming soon.');
      expect(
        en.homeServiceUnavailableMessage,
        'This service will be available soon.',
      );
      expect(en.homeContinueButton, 'Continue');
      expect(en.languageSelectorLabel, 'Choose language');
      expect(en.languageEnglish, 'English');
      expect(en.languageHindi, 'हिंदी');
    });

    test('Hindi translations load correctly', () async {
      final AppLocalizations hi = await AppLocalizations.delegate.load(
        const Locale('hi'),
      );

      expect(hi.localeName, 'hi');
      expect(hi.appTitle, 'धरमपाल केयर');
      expect(hi.homeTagline, 'आपका अस्पताल, हमेशा आपके साथ।');
      expect(
        hi.homeComingSoonMessage,
        'मरीज़ों के लिए सेवाएँ जल्द शुरू होंगी।',
      );
      expect(hi.homeServiceUnavailableMessage, 'यह सेवा जल्द उपलब्ध होगी।');
      expect(hi.homeContinueButton, 'आगे बढ़ें');
      expect(hi.languageSelectorLabel, 'भाषा चुनें');
      expect(hi.languageEnglish, 'English');
      expect(hi.languageHindi, 'हिंदी');
    });

    test('delegate supports only English and Hindi', () {
      expect(AppLocalizations.delegate.isSupported(const Locale('en')), isTrue);
      expect(AppLocalizations.delegate.isSupported(const Locale('hi')), isTrue);
      expect(
        AppLocalizations.delegate.isSupported(const Locale('fr')),
        isFalse,
      );
      expect(AppLocalizations.supportedLocales, <Locale>[
        const Locale('en'),
        const Locale('hi'),
      ]);
    });
  });

  group('ARB resources', () {
    test('English and Hindi files define the same messages', () {
      final Map<String, dynamic> en = _readArb('lib/l10n/app_en.arb');
      final Map<String, dynamic> hi = _readArb('lib/l10n/app_hi.arb');

      expect(en['@@locale'], 'en');
      expect(hi['@@locale'], 'hi');
      expect(_messageKeys(en), isNotEmpty);
      expect(_messageKeys(hi), _messageKeys(en));
    });

    test('every message has a non-empty translation in both languages', () {
      final Map<String, dynamic> en = _readArb('lib/l10n/app_en.arb');
      final Map<String, dynamic> hi = _readArb('lib/l10n/app_hi.arb');

      for (final String key in _messageKeys(en)) {
        expect(en[key], isA<String>(), reason: 'en "$key" should be a string');
        expect(hi[key], isA<String>(), reason: 'hi "$key" should be a string');
        expect(
          (en[key] as String).trim(),
          isNotEmpty,
          reason: 'en "$key" should not be empty',
        );
        expect(
          (hi[key] as String).trim(),
          isNotEmpty,
          reason: 'hi "$key" should not be empty',
        );
      }
    });

    test('English template messages include translator descriptions', () {
      final Map<String, dynamic> en = _readArb('lib/l10n/app_en.arb');

      for (final String key in _messageKeys(en)) {
        final Object? metadata = en['@$key'];
        expect(metadata, isA<Map<String, dynamic>>(), reason: key);
        expect(
          (metadata as Map<String, dynamic>)['description'],
          isA<String>(),
          reason: 'Missing description for "$key"',
        );
      }
    });
  });
}

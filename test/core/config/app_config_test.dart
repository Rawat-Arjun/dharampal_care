import 'package:dharampal_care/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig', () {
    test('normalizes whitespace and trailing slashes', () {
      final AppConfig config = AppConfig(
        apiBaseUrl: '  https://api.example.com/v1/  ',
      );

      expect(config.apiBaseUrl, 'https://api.example.com/v1');
      expect(config.hasApiBaseUrl, isTrue);
    });

    test('accepts an empty base URL as unconfigured', () {
      final AppConfig config = AppConfig(apiBaseUrl: '   ');

      expect(config.apiBaseUrl, isEmpty);
      expect(config.hasApiBaseUrl, isFalse);
    });

    test('rejects missing scheme, unsupported schemes and empty hosts', () {
      expect(
        () => AppConfig(apiBaseUrl: 'api.example.com'),
        throwsArgumentError,
      );
      expect(
        () => AppConfig(apiBaseUrl: 'ftp://api.example.com'),
        throwsArgumentError,
      );
      expect(() => AppConfig(apiBaseUrl: 'https://'), throwsArgumentError);
    });
  });
}

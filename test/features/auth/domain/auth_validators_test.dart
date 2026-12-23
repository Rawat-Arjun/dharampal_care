import 'package:dharampal_care/features/auth/domain/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthValidators', () {
    test('validates full names', () {
      expect(AuthValidators.isValidFullName('Anita Sharma'), isTrue);
      expect(AuthValidators.isValidFullName('  Om  '), isTrue);
      expect(AuthValidators.isValidFullName('A'), isFalse);
      expect(AuthValidators.isValidFullName('   '), isFalse);
      expect(AuthValidators.isValidFullName(null), isFalse);
    });

    test('validates Indian mobile numbers', () {
      expect(AuthValidators.isValidIndianMobile('9876543210'), isTrue);
      expect(AuthValidators.isValidIndianMobile('6123456789'), isTrue);
      expect(AuthValidators.isValidIndianMobile('7123456789'), isTrue);
      expect(AuthValidators.isValidIndianMobile('8123456789'), isTrue);
      expect(AuthValidators.isValidIndianMobile('98765 43210'), isFalse);
      expect(AuthValidators.isValidIndianMobile('5876543210'), isFalse);
      expect(AuthValidators.isValidIndianMobile('987654321'), isFalse);
      expect(AuthValidators.isValidIndianMobile('98765432101'), isFalse);
      expect(AuthValidators.isValidIndianMobile('98765abcde'), isFalse);
      expect(AuthValidators.isValidIndianMobile(''), isFalse);
      expect(AuthValidators.isValidIndianMobile(null), isFalse);
    });

    test('validates email addresses', () {
      expect(AuthValidators.isValidEmail('anita@example.com'), isTrue);
      expect(
        AuthValidators.isValidEmail('  anita.sharma+hospital@mail.co.in '),
        isTrue,
      );
      expect(AuthValidators.isValidEmail('anita@'), isFalse);
      expect(AuthValidators.isValidEmail('@example.com'), isFalse);
      expect(AuthValidators.isValidEmail('anita@example'), isFalse);
      expect(AuthValidators.isValidEmail('anita example.com'), isFalse);
      expect(AuthValidators.isValidEmail(''), isFalse);
      expect(AuthValidators.isValidEmail(null), isFalse);
    });

    test('validates password length and confirmation', () {
      expect(AuthValidators.isValidPassword('secret123'), isTrue);
      expect(AuthValidators.isValidPassword('12345678'), isTrue);
      expect(AuthValidators.isValidPassword('1234567'), isFalse);
      expect(AuthValidators.isValidPassword(''), isFalse);
      expect(AuthValidators.isValidPassword(null), isFalse);

      expect(AuthValidators.passwordsMatch('secret123', 'secret123'), isTrue);
      expect(AuthValidators.passwordsMatch('secret123', 'secret124'), isFalse);
      expect(AuthValidators.passwordsMatch('secret123', ''), isFalse);
    });

    test('validates six-digit OTPs', () {
      expect(AuthValidators.isValidOtp('123456'), isTrue);
      expect(AuthValidators.isValidOtp('000000'), isTrue);
      expect(AuthValidators.isValidOtp('12345'), isFalse);
      expect(AuthValidators.isValidOtp('1234567'), isFalse);
      expect(AuthValidators.isValidOtp('12345a'), isFalse);
      expect(AuthValidators.isValidOtp(''), isFalse);
      expect(AuthValidators.isValidOtp(null), isFalse);
    });

    test('formats ten-digit mobile numbers for display', () {
      expect(AuthValidators.formatIndianMobile('9876543210'), '98765 43210');
      expect(AuthValidators.formatIndianMobile('12345'), '12345');
      expect(AuthValidators.formatIndianMobile('98765 43210'), '98765 43210');
    });
  });
}

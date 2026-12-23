/// Validation rules for the patient authentication forms.
///
/// These functions only check input values and do not call any backend or
/// authentication service. UI screens map the results to localized messages.
abstract final class AuthValidators {
  /// Country code used for Indian mobile numbers.
  static const String countryCode = '+91';

  /// Number of digits in an Indian mobile number (excluding the country code).
  static const int mobileNumberLength = 10;

  /// Number of digits in an OTP.
  static const int otpLength = 6;

  /// Minimum password length accepted by the registration form.
  static const int minimumPasswordLength = 8;

  static final RegExp _indianMobile = RegExp(r'^[6-9]\d{9}$');
  static final RegExp _email = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$',
  );
  static final RegExp _otp = RegExp(r'^\d{6}$');

  /// Returns true when [value] is a plausible full name.
  static bool isValidFullName(String? value) {
    return value != null && value.trim().length >= 2;
  }

  /// Returns true when [value] is a 10-digit Indian mobile number starting
  /// with 6, 7, 8 or 9.
  static bool isValidIndianMobile(String? value) {
    return value != null && _indianMobile.hasMatch(value.trim());
  }

  /// Returns true when [value] looks like a basic email address.
  static bool isValidEmail(String? value) {
    if (value == null) {
      return false;
    }
    final String trimmed = value.trim();
    return trimmed.isNotEmpty &&
        trimmed.length <= 254 &&
        _email.hasMatch(trimmed);
  }

  /// Returns true when [value] meets the minimum password length.
  static bool isValidPassword(String? value) {
    return value != null && value.length >= minimumPasswordLength;
  }

  /// Returns true when both passwords are non-empty and identical.
  static bool passwordsMatch(String password, String confirmation) {
    return confirmation.isNotEmpty && password == confirmation;
  }

  /// Returns true when [value] is exactly six digits.
  static bool isValidOtp(String? value) {
    return value != null && _otp.hasMatch(value.trim());
  }

  /// Formats a 10-digit Indian mobile number as `98765 43210` for display.
  ///
  /// Any value that is not exactly 10 digits is returned unchanged so that
  /// unexpected input is never silently altered.
  static String formatIndianMobile(String mobileNumber) {
    final String digits = mobileNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length != mobileNumberLength) {
      return mobileNumber;
    }
    return '${digits.substring(0, 5)} ${digits.substring(5)}';
  }
}

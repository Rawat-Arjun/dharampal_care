import 'package:dharampal_care/features/auth/domain/auth_user.dart';

/// Outcome of starting a phone verification request.
///
/// Usually Firebase sends an SMS and returns a verification ID plus an
/// optional resend token. On some Android devices Firebase can complete
/// verification automatically; in that case [completedUser] is populated and
/// no OTP entry is required.
class PhoneVerificationStart {
  const PhoneVerificationStart.codeSent({
    required String this.verificationId,
    this.resendToken,
  }) : completedUser = null;

  const PhoneVerificationStart.completed(AuthUser this.completedUser)
    : verificationId = null,
      resendToken = null;

  /// Verification ID used with [AuthService.verifyPhoneCode].
  final String? verificationId;

  /// Token Firebase uses to force sending a new SMS during a resend.
  final int? resendToken;

  /// Non-null when Firebase auto-verified the phone number and the user is
  /// already signed in or linked.
  final AuthUser? completedUser;

  bool get isCompleted => completedUser != null;
}

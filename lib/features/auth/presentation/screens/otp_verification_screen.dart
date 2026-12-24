import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/app/theme/app_text_styles.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/auth_mode.dart';
import 'package:dharampal_care/features/auth/domain/auth_validators.dart';
import 'package:dharampal_care/features/auth/domain/phone_verification.dart';
import 'package:dharampal_care/features/auth/presentation/auth_error_messages.dart';
import 'package:dharampal_care/features/auth/presentation/auth_form_validators.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_header.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_notice.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_screen_layout.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/otp_input.dart';
import 'package:flutter/material.dart';

/// Six-digit SMS OTP verification step.
///
/// The OTP is verified with Firebase through [AuthController]. On success the
/// root session gate moves the patient to their profile/MainShell (login), or
/// this screen pops with `true` (mobile linking). The OTP and verification ID
/// are kept in memory only and never stored or logged.
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.authController,
    required this.mode,
    required this.mobileNumber,
    required this.verificationId,
    this.resendToken,
    this.fullName,
    this.linkToCurrentUser = false,
  });

  final AuthController authController;
  final AuthMode mode;

  /// Ten-digit mobile number entered on the previous screen.
  final String mobileNumber;

  /// Firebase verification ID returned when the SMS was sent.
  final String verificationId;

  /// Token used to request a new SMS when resending.
  final int? resendToken;

  /// Full name entered during mobile registration, applied to new accounts.
  final String? fullName;

  /// When true, the verified phone is linked to the signed-in account.
  final bool linkToCurrentUser;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController _otpController = TextEditingController();

  late String _verificationId = widget.verificationId;
  late int? _resendToken = widget.resendToken;
  late int _secondsRemaining;
  Timer? _cooldownTimer;

  String? _otpError;
  String? _errorMessage;
  String? _resendMessage;
  bool _isVerifying = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.authController.phoneResendCooldown.inSeconds;
    if (_secondsRemaining > 0) {
      _startTicker();
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startTicker() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _secondsRemaining = _secondsRemaining > 1 ? _secondsRemaining - 1 : 0;
      });
      if (_secondsRemaining == 0) {
        timer.cancel();
      }
    });
  }

  void _restartCooldown() {
    _secondsRemaining = widget.authController.phoneResendCooldown.inSeconds;
    if (_secondsRemaining > 0) {
      _startTicker();
    }
  }

  Future<void> _verify() async {
    if (_isVerifying || _isResending) {
      return;
    }
    FocusScope.of(context).unfocus();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? error = validateOtp(_otpController.text, l10n);

    setState(() {
      _otpError = error;
      if (error == null) {
        _errorMessage = null;
      }
    });

    if (error != null) {
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    try {
      await widget.authController.verifyPhoneCode(
        verificationId: _verificationId,
        smsCode: _otpController.text.trim(),
        linkToCurrentUser: widget.linkToCurrentUser,
        fullName: widget.linkToCurrentUser ? null : widget.fullName,
      );
    } catch (caught) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isVerifying = false;
        _errorMessage = authErrorMessageFor(caught, l10n);
      });
      return;
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _isVerifying = false;
    });

    if (widget.linkToCurrentUser) {
      Navigator.of(context).pop(true);
    }
    // For login the root session gate removes the auth stack once the
    // controller moves to the profile-loading state.
  }

  Future<void> _resend() async {
    if (_isVerifying || _isResending || _secondsRemaining > 0 || !mounted) {
      return;
    }
    FocusScope.of(context).unfocus();
    final AppLocalizations l10n = AppLocalizations.of(context);

    setState(() {
      _isResending = true;
      _errorMessage = null;
      _resendMessage = null;
    });

    final PhoneVerificationStart result;
    try {
      result = await widget.authController.startPhoneVerification(
        mobileNumber: widget.mobileNumber,
        resendToken: _resendToken,
        linkToCurrentUser: widget.linkToCurrentUser,
        fullName: widget.linkToCurrentUser ? null : widget.fullName,
      );
    } catch (caught) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isResending = false;
        _errorMessage = authErrorMessageFor(caught, l10n);
      });
      return;
    }

    if (!mounted) {
      return;
    }

    if (result.isCompleted) {
      setState(() {
        _isResending = false;
      });
      if (widget.linkToCurrentUser) {
        Navigator.of(context).pop(true);
      }
      return;
    }

    final String formattedMobile = AuthValidators.formatIndianMobile(
      widget.mobileNumber,
    );
    setState(() {
      _isResending = false;
      _verificationId = result.verificationId!;
      _resendToken = result.resendToken;
      _otpController.clear();
      _otpError = null;
      _resendMessage = l10n.otpResentMessage(formattedMobile);
      _restartCooldown();
    });
  }

  void _editMobileNumber() {
    if (_isVerifying || _isResending) {
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String formattedMobile = AuthValidators.formatIndianMobile(
      widget.mobileNumber,
    );
    final bool resendOnCooldown = _secondsRemaining > 0;

    return AuthScreenLayout(
      title: l10n.otpTitle,
      children: <Widget>[
        AuthHeader(
          heading: l10n.otpHeading,
          subtitle: l10n.otpSubtitle(formattedMobile),
        ),
        const SizedBox(height: AppSpacing.xl),
        OtpInput(
          controller: _otpController,
          semanticsLabel: l10n.otpInputLabel,
          fieldKey: const Key('otpField'),
          hasError: _otpError != null,
          enabled: !_isVerifying && !_isResending,
          onChanged: (_) {
            if (_otpError != null || _errorMessage != null) {
              setState(() {
                _otpError = null;
                _errorMessage = null;
              });
            }
          },
        ),
        if (_otpError != null)
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.sm,
              left: AppSpacing.xs,
            ),
            child: Text(
              _otpError!,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        if (_errorMessage != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          AuthNotice(
            key: const Key('otpError'),
            message: _errorMessage!,
            type: AuthNoticeType.error,
          ),
        ],
        if (_resendMessage != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          AuthNotice(
            key: const Key('otpResentNotice'),
            message: _resendMessage!,
            type: AuthNoticeType.success,
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: l10n.otpVerifyAction,
          onPressed: _isVerifying || _isResending ? null : _verify,
          isLoading: _isVerifying,
          expand: true,
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          key: const Key('otpResendButton'),
          label: resendOnCooldown
              ? l10n.otpResendCooldown(_secondsRemaining)
              : l10n.otpResend,
          variant: AppButtonVariant.secondary,
          onPressed: resendOnCooldown || _isVerifying || _isResending
              ? null
              : _resend,
          isLoading: _isResending,
          expand: true,
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: TextButton(
            onPressed: _isVerifying || _isResending ? null : _editMobileNumber,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              textStyle: AppTextStyles.labelLarge,
              minimumSize: const Size(48, 48),
            ),
            child: Text(l10n.otpEditMobile),
          ),
        ),
      ],
    );
  }
}

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/app/theme/app_text_styles.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/features/auth/domain/auth_validators.dart';
import 'package:dharampal_care/features/auth/presentation/auth_form_validators.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_header.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_notice.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_screen_layout.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/otp_input.dart';
import 'package:flutter/material.dart';

/// Preview of the six-digit OTP verification step.
///
/// No OTP is sent or checked. The screen explains this clearly, lets the
/// patient enter six digits, resend (unavailable) or go back to edit the
/// mobile number. Verifying never logs the patient in.
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key, required this.mobileNumber});

  /// Ten-digit mobile number entered on the previous screen.
  final String mobileNumber;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController _otpController = TextEditingController();
  String? _otpError;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _verify() {
    FocusScope.of(context).unfocus();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? error = validateOtp(_otpController.text, l10n);

    setState(() {
      _otpError = error;
    });

    if (error == null) {
      _showMessage(l10n.otpNotConnectedNotice);
    }
  }

  void _resend() {
    FocusScope.of(context).unfocus();
    _showMessage(AppLocalizations.of(context).otpResendUnavailable);
  }

  void _editMobileNumber() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String formattedMobile = AuthValidators.formatIndianMobile(
      widget.mobileNumber,
    );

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
          onChanged: (_) {
            if (_otpError != null) {
              setState(() {
                _otpError = null;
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
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: l10n.otpVerifyAction,
          onPressed: _verify,
          expand: true,
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.otpResend,
          variant: AppButtonVariant.secondary,
          onPressed: _resend,
          expand: true,
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: TextButton(
            onPressed: _editMobileNumber,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              textStyle: AppTextStyles.labelLarge,
              minimumSize: const Size(48, 48),
            ),
            child: Text(l10n.otpEditMobile),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AuthNotice(message: l10n.otpNotConnectedNotice),
      ],
    );
  }
}

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/app/theme/app_text_styles.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_text_field.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/auth_mode.dart';
import 'package:dharampal_care/features/auth/domain/auth_validators.dart';
import 'package:dharampal_care/features/auth/domain/phone_verification.dart';
import 'package:dharampal_care/features/auth/presentation/auth_error_messages.dart';
import 'package:dharampal_care/features/auth/presentation/auth_form_validators.dart';
import 'package:dharampal_care/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_header.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_notice.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_screen_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Adds a mobile number login method to the currently signed-in patient.
///
/// Sends a Firebase SMS OTP and links the verified phone credential to the
/// current account. A phone already used by another account produces a safe
/// error; accounts are never merged automatically.
class LinkMobileScreen extends StatefulWidget {
  const LinkMobileScreen({super.key, required this.authController});

  final AuthController authController;

  @override
  State<LinkMobileScreen> createState() => _LinkMobileScreenState();
}

class _LinkMobileScreenState extends State<LinkMobileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _mobileController = TextEditingController();

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) {
      return;
    }
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final AppLocalizations l10n = AppLocalizations.of(context);
    final String mobileNumber = _mobileController.text.trim();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final PhoneVerificationStart result;
    try {
      result = await widget.authController.startPhoneVerification(
        mobileNumber: mobileNumber,
        linkToCurrentUser: true,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _errorMessage = authErrorMessageFor(
          error,
          l10n,
          mapCode: linkErrorMessage,
        );
      });
      return;
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _isSubmitting = false;
    });

    if (result.isCompleted) {
      Navigator.of(context).pop(true);
      return;
    }

    final bool? linked = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) => OtpVerificationScreen(
          authController: widget.authController,
          mode: AuthMode.login,
          mobileNumber: mobileNumber,
          verificationId: result.verificationId!,
          resendToken: result.resendToken,
          linkToCurrentUser: true,
        ),
      ),
    );

    if (linked == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AuthScreenLayout(
      title: l10n.linkMobileTitle,
      children: <Widget>[
        AuthHeader(
          heading: l10n.linkMobileHeading,
          subtitle: l10n.linkMobileSubtitle,
        ),
        const SizedBox(height: AppSpacing.xl),
        Form(
          key: _formKey,
          child: AppTextField(
            key: const Key('mobileField'),
            controller: _mobileController,
            label: l10n.mobileNumberLabel,
            hintText: l10n.mobileNumberHint,
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                AuthValidators.countryCode,
                style: AppTextStyles.titleMedium,
              ),
            ),
            enabled: !_isSubmitting,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(
                AuthValidators.mobileNumberLength,
              ),
            ],
            validator: (String? value) => validateMobileNumber(value, l10n),
          ),
        ),
        if (_errorMessage != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          AuthNotice(
            key: const Key('linkMobileError'),
            message: _errorMessage!,
            type: AuthNoticeType.error,
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: l10n.linkMobileAction,
          onPressed: _isSubmitting ? null : _submit,
          isLoading: _isSubmitting,
          expand: true,
        ),
      ],
    );
  }
}

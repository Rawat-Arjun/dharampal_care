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
import 'package:dharampal_care/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_header.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_notice.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_screen_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Mobile number entry screen for login and registration.
///
/// Registration also asks for the patient's full name. Continuing asks
/// Firebase to send a real SMS OTP to `+91` followed by the entered number and
/// opens the OTP verification screen when a code was sent.
class MobileEntryScreen extends StatefulWidget {
  const MobileEntryScreen({
    super.key,
    required this.authController,
    required this.mode,
  });

  final AuthController authController;
  final AuthMode mode;

  @override
  State<MobileEntryScreen> createState() => _MobileEntryScreenState();
}

class _MobileEntryScreenState extends State<MobileEntryScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isLogin => widget.mode == AuthMode.login;

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_isSubmitting) {
      return;
    }
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final AppLocalizations l10n = AppLocalizations.of(context);
    final String mobileNumber = _mobileController.text.trim();
    final String? fullName = _isLogin ? null : _nameController.text.trim();

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final PhoneVerificationStart result;
    try {
      result = await widget.authController.startPhoneVerification(
        mobileNumber: mobileNumber,
        fullName: fullName,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _errorMessage = authErrorMessageFor(error, l10n);
      });
      return;
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _isSubmitting = false;
    });

    // Automatic verification already signed the patient in; the root session
    // gate replaces the auth stack with the profile/MainShell screens.
    if (result.isCompleted) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => OtpVerificationScreen(
          authController: widget.authController,
          mode: widget.mode,
          mobileNumber: mobileNumber,
          verificationId: result.verificationId!,
          resendToken: result.resendToken,
          fullName: fullName,
        ),
      ),
    );
  }

  void _switchMode() {
    if (_isSubmitting) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => MobileEntryScreen(
          authController: widget.authController,
          mode: _isLogin ? AuthMode.register : AuthMode.login,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AuthScreenLayout(
      title: _isLogin ? l10n.loginAction : l10n.createAccountAction,
      children: <Widget>[
        AuthHeader(
          heading: _isLogin
              ? l10n.mobileLoginHeading
              : l10n.mobileRegistrationHeading,
          subtitle: _isLogin
              ? l10n.mobileLoginSubtitle
              : l10n.mobileRegistrationSubtitle,
        ),
        const SizedBox(height: AppSpacing.xl),
        Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              if (!_isLogin) ...<Widget>[
                AppTextField(
                  key: const Key('fullNameField'),
                  controller: _nameController,
                  label: l10n.fullNameLabel,
                  hintText: l10n.fullNameHint,
                  prefixIcon: const Icon(Icons.person_outline),
                  enabled: !_isSubmitting,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  validator: (String? value) => validateFullName(value, l10n),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              AppTextField(
                key: const Key('mobileField'),
                controller: _mobileController,
                label: l10n.mobileNumberLabel,
                hintText: l10n.mobileNumberHint,
                prefixIcon: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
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
            ],
          ),
        ),
        if (_errorMessage != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          AuthNotice(
            key: const Key('mobileEntryError'),
            message: _errorMessage!,
            type: AuthNoticeType.error,
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: l10n.continueAction,
          onPressed: _isSubmitting ? null : _continue,
          isLoading: _isSubmitting,
          expand: true,
        ),
        const SizedBox(height: AppSpacing.lg),
        AuthFooterLink(
          prompt: _isLogin ? l10n.newPatientPrompt : l10n.alreadyHaveAccount,
          actionLabel: _isLogin ? l10n.createAccountAction : l10n.loginAction,
          onPressed: _isSubmitting ? null : _switchMode,
        ),
      ],
    );
  }
}

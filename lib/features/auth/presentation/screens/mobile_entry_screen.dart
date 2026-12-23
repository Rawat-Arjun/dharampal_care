import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/app/theme/app_text_styles.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_text_field.dart';
import 'package:dharampal_care/features/auth/domain/auth_mode.dart';
import 'package:dharampal_care/features/auth/domain/auth_validators.dart';
import 'package:dharampal_care/features/auth/presentation/auth_form_validators.dart';
import 'package:dharampal_care/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_header.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_screen_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Mobile number entry screen for login and registration.
///
/// Registration also asks for the patient's full name. No OTP is sent or
/// verified here; the entered number is only passed to the OTP preview screen.
class MobileEntryScreen extends StatefulWidget {
  const MobileEntryScreen({super.key, required this.mode});

  final AuthMode mode;

  @override
  State<MobileEntryScreen> createState() => _MobileEntryScreenState();
}

class _MobileEntryScreenState extends State<MobileEntryScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();

  bool get _isLogin => widget.mode == AuthMode.login;

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final String mobileNumber = _mobileController.text.trim();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            OtpVerificationScreen(mobileNumber: mobileNumber),
      ),
    );
  }

  void _switchMode() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => MobileEntryScreen(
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
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: l10n.continueAction,
          onPressed: _continue,
          expand: true,
        ),
        const SizedBox(height: AppSpacing.lg),
        AuthFooterLink(
          prompt: _isLogin ? l10n.newPatientPrompt : l10n.alreadyHaveAccount,
          actionLabel: _isLogin ? l10n.createAccountAction : l10n.loginAction,
          onPressed: _switchMode,
        ),
      ],
    );
  }
}

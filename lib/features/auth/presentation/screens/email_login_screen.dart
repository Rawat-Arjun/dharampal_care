import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/app/theme/app_text_styles.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_text_field.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/presentation/auth_error_messages.dart';
import 'package:dharampal_care/features/auth/presentation/auth_form_validators.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_registration_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_header.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_notice.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_screen_layout.dart';
import 'package:flutter/material.dart';

/// Email and password login form backed by Firebase Authentication.
class EmailLoginScreen extends StatefulWidget {
  const EmailLoginScreen({super.key, required this.authController});

  final AuthController authController;

  @override
  State<EmailLoginScreen> createState() => _EmailLoginScreenState();
}

class _EmailLoginScreenState extends State<EmailLoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await widget.authController.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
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
          mapCode: signInErrorMessage,
        );
      });
      return;
    }

    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });
    }
    // On success the root session gate replaces the auth stack with the
    // profile-loading or MainShell screen.
  }

  void _openForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            ForgotPasswordScreen(authController: widget.authController),
      ),
    );
  }

  void _openRegistration() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            EmailRegistrationScreen(authController: widget.authController),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AuthScreenLayout(
      title: l10n.loginAction,
      children: <Widget>[
        AuthHeader(
          heading: l10n.emailLoginHeading,
          subtitle: l10n.emailLoginSubtitle,
        ),
        const SizedBox(height: AppSpacing.xl),
        Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              AppTextField(
                key: const Key('emailField'),
                controller: _emailController,
                label: l10n.emailLabel,
                hintText: l10n.emailHint,
                prefixIcon: const Icon(Icons.mail_outline),
                enabled: !_isSubmitting,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (String? value) => validateEmail(value, l10n),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                key: const Key('passwordField'),
                controller: _passwordController,
                label: l10n.passwordLabel,
                hintText: l10n.passwordHint,
                prefixIcon: const Icon(Icons.lock_outline),
                enabled: !_isSubmitting,
                obscureText: true,
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                showPasswordTooltip: l10n.showPasswordTooltip,
                hidePasswordTooltip: l10n.hidePasswordTooltip,
                validator: (String? value) => validatePassword(value, l10n),
              ),
            ],
          ),
        ),
        if (_errorMessage != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          AuthNotice(
            key: const Key('emailLoginError'),
            message: _errorMessage!,
            type: AuthNoticeType.error,
          ),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _isSubmitting ? null : _openForgotPassword,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              textStyle: AppTextStyles.labelLarge,
              minimumSize: const Size(48, 48),
            ),
            child: Text(l10n.forgotPasswordLink),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: l10n.loginAction,
          onPressed: _isSubmitting ? null : _submit,
          isLoading: _isSubmitting,
          expand: true,
        ),
        const SizedBox(height: AppSpacing.lg),
        AuthFooterLink(
          prompt: l10n.newPatientPrompt,
          actionLabel: l10n.createAccountAction,
          onPressed: _isSubmitting ? null : _openRegistration,
        ),
      ],
    );
  }
}

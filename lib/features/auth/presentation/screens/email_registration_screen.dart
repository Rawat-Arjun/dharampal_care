import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_text_field.dart';
import 'package:dharampal_care/features/auth/presentation/auth_form_validators.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_login_screen.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_header.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_screen_layout.dart';
import 'package:flutter/material.dart';

/// Email registration form collecting the patient's basic details.
///
/// Valid inputs show a preview message and stay on this screen; no account is
/// created and the patient is not logged in.
class EmailRegistrationScreen extends StatefulWidget {
  const EmailRegistrationScreen({super.key});

  @override
  State<EmailRegistrationScreen> createState() =>
      _EmailRegistrationScreenState();
}

class _EmailRegistrationScreenState extends State<EmailRegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final AppLocalizations l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.authNotConnectedMessage)));
  }

  void _openLogin() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const EmailLoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AuthScreenLayout(
      title: l10n.createAccountAction,
      children: <Widget>[
        AuthHeader(
          heading: l10n.emailRegistrationHeading,
          subtitle: l10n.emailRegistrationSubtitle,
        ),
        const SizedBox(height: AppSpacing.xl),
        Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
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
              AppTextField(
                key: const Key('emailField'),
                controller: _emailController,
                label: l10n.emailLabel,
                hintText: l10n.emailHint,
                prefixIcon: const Icon(Icons.mail_outline),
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
                helperText: l10n.passwordHelper,
                prefixIcon: const Icon(Icons.lock_outline),
                obscureText: true,
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.next,
                showPasswordTooltip: l10n.showPasswordTooltip,
                hidePasswordTooltip: l10n.hidePasswordTooltip,
                validator: (String? value) => validatePassword(value, l10n),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                key: const Key('confirmPasswordField'),
                controller: _confirmPasswordController,
                label: l10n.confirmPasswordLabel,
                hintText: l10n.confirmPasswordHint,
                prefixIcon: const Icon(Icons.lock_outline),
                obscureText: true,
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                showPasswordTooltip: l10n.showPasswordTooltip,
                hidePasswordTooltip: l10n.hidePasswordTooltip,
                validator: (String? value) => validateConfirmPassword(
                  value,
                  _passwordController.text,
                  l10n,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: l10n.createAccountAction,
          onPressed: _submit,
          expand: true,
        ),
        const SizedBox(height: AppSpacing.lg),
        AuthFooterLink(
          prompt: l10n.alreadyHaveAccount,
          actionLabel: l10n.loginAction,
          onPressed: _openLogin,
        ),
      ],
    );
  }
}

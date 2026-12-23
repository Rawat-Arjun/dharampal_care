import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/auth_mode.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_login_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/email_registration_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/mobile_entry_screen.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_header.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_method_option.dart';
import 'package:dharampal_care/features/auth/presentation/widgets/auth_screen_layout.dart';
import 'package:flutter/material.dart';

/// Lets the patient choose between mobile number and email authentication.
///
/// The same screen is used for logging in and for creating an account; the
/// patient can switch between the two modes without leaving the screen.
class AuthMethodScreen extends StatefulWidget {
  const AuthMethodScreen({
    super.key,
    required this.authController,
    required this.initialMode,
  });

  final AuthController authController;
  final AuthMode initialMode;

  @override
  State<AuthMethodScreen> createState() => _AuthMethodScreenState();
}

class _AuthMethodScreenState extends State<AuthMethodScreen> {
  late AuthMode _mode = widget.initialMode;

  bool get _isLogin => _mode == AuthMode.login;

  void _openMobile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => MobileEntryScreen(
          authController: widget.authController,
          mode: _mode,
        ),
      ),
    );
  }

  void _openEmail() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => _isLogin
            ? EmailLoginScreen(authController: widget.authController)
            : EmailRegistrationScreen(authController: widget.authController),
      ),
    );
  }

  void _toggleMode() {
    setState(() {
      _mode = _isLogin ? AuthMode.register : AuthMode.login;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AuthScreenLayout(
      title: _isLogin ? l10n.loginAction : l10n.createAccountAction,
      children: <Widget>[
        AuthHeader(
          heading: _isLogin
              ? l10n.authMethodLoginHeading
              : l10n.authMethodRegisterHeading,
        ),
        const SizedBox(height: AppSpacing.xl),
        AuthMethodOption(
          icon: Icons.phone_android_outlined,
          title: l10n.continueWithMobile,
          description: l10n.authMethodMobileDescription,
          onTap: _openMobile,
        ),
        const SizedBox(height: AppSpacing.md),
        AuthMethodOption(
          icon: Icons.mail_outline,
          title: l10n.continueWithEmail,
          description: l10n.authMethodEmailDescription,
          onTap: _openEmail,
        ),
        const SizedBox(height: AppSpacing.lg),
        AuthFooterLink(
          prompt: _isLogin ? l10n.newPatientPrompt : l10n.alreadyHaveAccount,
          actionLabel: _isLogin ? l10n.createAccountAction : l10n.loginAction,
          onPressed: _toggleMode,
        ),
      ],
    );
  }
}

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/navigation/main_shell.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/presentation/screens/profile_creation_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/profile_error_screen.dart';
import 'package:dharampal_care/features/auth/presentation/screens/welcome_screen.dart';
import 'package:flutter/material.dart';

/// Chooses the top-level screen from the authentication/session state.
///
/// Patient screens are only shown when both Firebase authentication and the
/// backend patient profile are valid. Every other state shows onboarding,
/// a loading indicator, or the profile error screen.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.localeController,
    required this.authController,
  });

  final LocaleController localeController;
  final AuthController authController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: authController,
      builder: (BuildContext context, Widget? child) {
        final AppLocalizations l10n = AppLocalizations.of(context);
        return switch (authController.status) {
          AuthStatus.initializing => _StatusLoadingScreen(
            key: const Key('sessionLoadingView'),
            message: l10n.sessionLoadingMessage,
          ),
          AuthStatus.unauthenticated => WelcomeScreen(
            localeController: localeController,
            authController: authController,
          ),
          AuthStatus.loadingProfile => _StatusLoadingScreen(
            key: const Key('profileLoadingView'),
            message: l10n.profileLoadingMessage,
          ),
          AuthStatus.profileCreationRequired => ProfileCreationScreen(
            authController: authController,
          ),
          AuthStatus.authenticated => MainShell(
            localeController: localeController,
            authController: authController,
          ),
          AuthStatus.profileError => ProfileErrorScreen(
            authController: authController,
          ),
        };
      },
    );
  }
}

class _StatusLoadingScreen extends StatelessWidget {
  const _StatusLoadingScreen({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const CircularProgressIndicator(color: AppColors.primary),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  message,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

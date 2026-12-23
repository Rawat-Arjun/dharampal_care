import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/language_selector.dart';
import 'package:dharampal_care/features/auth/domain/auth_mode.dart';
import 'package:dharampal_care/features/auth/presentation/screens/auth_method_screen.dart';
import 'package:flutter/material.dart';

/// First screen of the patient app.
///
/// Welcomes the patient, explains what the app is for and offers the two
/// entry points: logging in or creating a patient account. The language
/// selector stays available here so patients can switch between English and
/// Hindi before starting authentication.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.localeController});

  final LocaleController localeController;

  void _openAuthMethod(BuildContext context, AuthMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => AuthMethodScreen(initialMode: mode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Align(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.local_hospital_outlined,
                        size: 48,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    l10n.welcomeTitle,
                    style: textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.welcomeDescription,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  LanguageSelector(localeController: localeController),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: l10n.loginAction,
                    onPressed: () => _openAuthMethod(context, AuthMode.login),
                    expand: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: l10n.createAccountAction,
                    variant: AppButtonVariant.secondary,
                    onPressed: () =>
                        _openAuthMethod(context, AuthMode.register),
                    expand: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

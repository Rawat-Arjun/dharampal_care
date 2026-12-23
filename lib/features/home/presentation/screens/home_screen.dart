import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:flutter/material.dart';

/// Temporary landing screen for Dharampal Care.
///
/// This placeholder uses the shared theme and components and is fully
/// localized. It also hosts a simple language selector to demonstrate live
/// language switching. It will be replaced as patient-facing features are
/// implemented.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.localeController});

  final LocaleController localeController;

  void _showComingSoon(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.homeServiceUnavailableMessage)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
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
                    l10n.appTitle,
                    style: textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.homeTagline,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: const BoxDecoration(
                      color: AppColors.secondaryContainer,
                      borderRadius: AppRadius.lgAll,
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.schedule_outlined,
                          color: AppColors.onSecondaryContainer,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            l10n.homeComingSoonMessage,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.onSecondaryContainer,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _LanguageSelector(localeController: localeController),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: l10n.homeContinueButton,
                    onPressed: () => _showComingSoon(context),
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

/// Simple two-option selector that switches between English and Hindi.
class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({required this.localeController});

  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.languageSelectorLabel,
            style: textTheme.titleSmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<Locale>(
            segments: <ButtonSegment<Locale>>[
              ButtonSegment<Locale>(
                value: LocaleController.english,
                label: Text(l10n.languageEnglish),
              ),
              ButtonSegment<Locale>(
                value: LocaleController.hindi,
                label: Text(l10n.languageHindi),
              ),
            ],
            selected: <Locale>{localeController.locale},
            onSelectionChanged: (Set<Locale> selection) {
              localeController.setLocale(selection.first);
            },
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll<Size>(Size(0, 48)),
            ),
          ),
        ],
      ),
    );
  }
}

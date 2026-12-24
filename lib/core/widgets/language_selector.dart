import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/localization/locale_controller.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Two-option selector that switches the app between English and Hindi.
///
/// The selected language is applied immediately and saved on the device by
/// [LocaleController].
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key, required this.localeController});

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

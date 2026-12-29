import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:flutter/material.dart';

/// Temporary placeholder for the medical records destination.
class RecordsScreen extends StatelessWidget {
  const RecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AppEmptyState(
      icon: Icons.description_outlined,
      title: l10n.recordsTitle,
      message: l10n.recordsPlaceholder,
    );
  }
}

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:flutter/material.dart';

/// Temporary placeholder for the patient queue destination.
class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AppEmptyState(
      icon: Icons.people_outline,
      title: l10n.queueTitle,
      message: l10n.queuePlaceholder,
    );
  }
}

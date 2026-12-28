import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:flutter/material.dart';

/// Temporary placeholder for the appointments destination.
class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AppEmptyState(
      icon: Icons.calendar_month_outlined,
      title: l10n.appointmentsTitle,
      message: l10n.appointmentsPlaceholder,
    );
  }
}

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/presentation/appointment_display.dart';
import 'package:flutter/material.dart';

/// Small pill showing an appointment's backend status.
class AppointmentStatusBadge extends StatelessWidget {
  const AppointmentStatusBadge({super.key, required this.status});

  final AppointmentStatus status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final (Color foreground, Color background) = switch (status) {
      AppointmentStatus.booked => (
        AppColors.onPrimaryContainer,
        AppColors.primaryContainer,
      ),
      AppointmentStatus.cancelled => (
        AppColors.onErrorContainer,
        AppColors.errorContainer,
      ),
      AppointmentStatus.completed => (
        AppColors.onSuccessContainer,
        AppColors.successContainer,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.fullAll,
      ),
      child: Text(
        appointmentStatusLabel(status, l10n),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

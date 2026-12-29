import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/presentation/doctor_display.dart';
import 'package:flutter/material.dart';

/// Small pill showing whether a doctor is active or inactive.
class DoctorAvailabilityBadge extends StatelessWidget {
  const DoctorAvailabilityBadge({super.key, required this.status});

  final DoctorAvailabilityStatus status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isActive = status == DoctorAvailabilityStatus.active;
    final Color foreground = isActive
        ? AppColors.onSuccessContainer
        : AppColors.onWarningContainer;
    final Color background = isActive
        ? AppColors.successContainer
        : AppColors.warningContainer;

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
        doctorAvailabilityLabel(status, l10n),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

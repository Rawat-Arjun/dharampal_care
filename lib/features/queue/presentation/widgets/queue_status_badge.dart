import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/presentation/queue_display.dart';
import 'package:flutter/material.dart';

/// Small pill showing a queue entry's backend status.
class QueueStatusBadge extends StatelessWidget {
  const QueueStatusBadge({super.key, required this.status});

  final QueueStatus status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final (Color foreground, Color background) = switch (status) {
      QueueStatus.waiting => (
        AppColors.onPrimaryContainer,
        AppColors.primaryContainer,
      ),
      QueueStatus.called => (
        AppColors.onWarningContainer,
        AppColors.warningContainer,
      ),
      QueueStatus.serving => (
        AppColors.onSuccessContainer,
        AppColors.successContainer,
      ),
      QueueStatus.completed => (
        AppColors.onSuccessContainer,
        AppColors.successContainer,
      ),
      QueueStatus.skipped => (
        AppColors.onWarningContainer,
        AppColors.warningContainer,
      ),
      QueueStatus.cancelled => (
        AppColors.onErrorContainer,
        AppColors.errorContainer,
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
        queueStatusLabel(status, l10n),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

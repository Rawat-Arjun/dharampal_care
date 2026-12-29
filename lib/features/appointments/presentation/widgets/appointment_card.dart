import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_card.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/presentation/appointment_display.dart';
import 'package:dharampal_care/features/appointments/presentation/widgets/appointment_status_badge.dart';
import 'package:flutter/material.dart';

/// Tappable summary card for one appointment.
class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.onTap,
  });

  final Appointment appointment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  formatAppointmentDateTime(appointment.scheduledAt, context),
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.schedule_outlined,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          formatAppointmentDuration(
                            appointment.durationMinutes,
                            l10n,
                          ),
                          style: textTheme.labelMedium,
                        ),
                      ],
                    ),
                    AppointmentStatusBadge(status: appointment.status),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.xs),
            child: Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

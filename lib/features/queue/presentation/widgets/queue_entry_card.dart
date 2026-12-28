import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_card.dart';
import 'package:dharampal_care/core/widgets/app_notice.dart';
import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/presentation/queue_display.dart';
import 'package:dharampal_care/features/queue/presentation/widgets/queue_status_badge.dart';
import 'package:flutter/material.dart';

/// Card showing one queue entry and the live status fields returned by the
/// backend.
class QueueEntryCard extends StatelessWidget {
  const QueueEntryCard({super.key, required this.view});

  final QueueStatusView view;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final QueueEntry entry = view.queueEntry;
    final String? terminalMessage = queueTerminalMessage(entry.status, l10n);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.confirmation_number_outlined,
                      size: 20,
                      color: AppColors.onPrimaryContainer,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      l10n.queueTokenValue(entry.tokenNumber),
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              QueueStatusBadge(status: entry.status),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),
          _QueueInfoRow(
            label: l10n.queueDateLabel,
            value: formatQueueDate(entry.queueDate),
          ),
          const SizedBox(height: AppSpacing.sm),
          _QueueInfoRow(
            label: l10n.queuePriorityLabel,
            value: queuePriorityLabel(entry.priority, l10n),
          ),
          if (view.isActive) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            _QueueInfoRow(
              label: l10n.queuePositionLabel,
              value: view.position == null
                  ? l10n.queuePositionUnavailable
                  : l10n.queuePositionValue(view.position!),
            ),
            const SizedBox(height: AppSpacing.sm),
            _QueueInfoRow(
              label: l10n.queueEstimatedWaitLabel,
              value: l10n.queueEstimatedWaitValue(view.estimatedWaitMinutes),
            ),
            if (view.estimateNote.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Text(
                view.estimateNote,
                key: Key('queueEstimateNote_${entry.id}'),
                style: textTheme.bodySmall,
              ),
            ],
          ] else if (terminalMessage != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            AppNotice(
              key: Key('queueTerminalMessage_${entry.id}'),
              message: terminalMessage,
              type: entry.status == QueueStatus.completed
                  ? AppNoticeType.success
                  : AppNoticeType.warning,
            ),
          ],
        ],
      ),
    );
  }
}

class _QueueInfoRow extends StatelessWidget {
  const _QueueInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 136,
          child: Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(value, style: textTheme.bodyMedium)),
      ],
    );
  }
}

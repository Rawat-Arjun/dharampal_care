import 'dart:async';

import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_button.dart';
import 'package:dharampal_care/core/widgets/app_notice.dart';
import 'package:dharampal_care/core/widgets/app_status_view.dart';
import 'package:dharampal_care/features/queue/application/queue_controller.dart';
import 'package:dharampal_care/features/queue/data/queue_repository.dart';
import 'package:dharampal_care/features/queue/data/unconfigured_queue_service.dart';
import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/presentation/queue_display.dart';
import 'package:dharampal_care/features/queue/presentation/widgets/queue_entry_card.dart';
import 'package:flutter/material.dart';

/// Patient live queue destination.
///
/// Loads the signed-in patient's active queue entries from `GET /queue/me`
/// and each entry's live position and wait estimate from
/// `GET /queue/:id/status` through [QueueRepository]. The screen never creates
/// queue entries and only displays fields returned by the backend.
class QueueScreen extends StatefulWidget {
  const QueueScreen({super.key, this.queueRepository});

  final QueueRepository? queueRepository;

  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {
  late final QueueRepository _fallbackRepository = QueueRepository(
    service: const UnconfiguredQueueService(),
  );
  late QueueController _controller;

  QueueRepository get _repository =>
      widget.queueRepository ?? _fallbackRepository;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  @override
  void didUpdateWidget(covariant QueueScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.queueRepository != widget.queueRepository) {
      _controller.dispose();
      _createController();
    }
  }

  void _createController() {
    _controller = QueueController(repository: _repository);
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        final QueueLoadStatus status = _controller.status;
        if (status == QueueLoadStatus.initial ||
            status == QueueLoadStatus.loading) {
          return AppLoadingView(
            key: const Key('queueLoadingView'),
            message: l10n.queueLoadingMessage,
          );
        }

        if (status == QueueLoadStatus.error) {
          return AppErrorState(
            key: const Key('queueErrorView'),
            title: l10n.queueErrorTitle,
            message: queueErrorMessage(
              _controller.error,
              l10n,
              stage: _controller.errorStage,
            ),
            actions: <Widget>[
              AppButton(
                key: const Key('retryQueueButton'),
                label: l10n.retryAction,
                onPressed: _controller.retry,
                expand: true,
              ),
            ],
          );
        }

        final List<QueueStatusView> activeViews = _controller.activeViews;
        final List<QueueStatusView> terminalViews = _controller.terminalViews;
        if (activeViews.isEmpty && terminalViews.isEmpty) {
          return AppEmptyState(
            key: const Key('queueEmptyState'),
            icon: Icons.people_outline,
            title: l10n.queueEmptyTitle,
            message: l10n.queueEmptyMessage,
            action: AppButton(
              key: const Key('refreshQueueButton'),
              label: l10n.queueRefreshAction,
              variant: AppButtonVariant.secondary,
              onPressed: _controller.refresh,
              expand: true,
            ),
          );
        }

        return _buildQueueContent(
          l10n,
          activeViews: activeViews,
          terminalViews: terminalViews,
        );
      },
    );
  }

  Widget _buildQueueContent(
    AppLocalizations l10n, {
    required List<QueueStatusView> activeViews,
    required List<QueueStatusView> terminalViews,
  }) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: RefreshIndicator(
            onRefresh: _controller.refresh,
            color: AppColors.primary,
            child: ListView(
              key: const Key('queueListView'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: <Widget>[
                if (activeViews.isNotEmpty) ...<Widget>[
                  Text(l10n.queueHeading, style: textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.queueSubtitle,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  for (final QueueStatusView view in activeViews) ...<Widget>[
                    QueueEntryCard(
                      key: Key('queueEntryCard_${view.queueEntry.id}'),
                      view: view,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ] else ...<Widget>[
                  Text(
                    l10n.queueRecentStatusHeading,
                    style: textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppNotice(message: l10n.queueEmptyMessage),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (terminalViews.isNotEmpty) ...<Widget>[
                  if (activeViews.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.queueRecentStatusHeading,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  for (final QueueStatusView view in terminalViews) ...<Widget>[
                    QueueEntryCard(
                      key: Key('queueEntryCard_${view.queueEntry.id}'),
                      view: view,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  key: const Key('refreshQueueButton'),
                  label: l10n.queueRefreshAction,
                  variant: AppButtonVariant.secondary,
                  onPressed: _controller.refresh,
                  expand: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

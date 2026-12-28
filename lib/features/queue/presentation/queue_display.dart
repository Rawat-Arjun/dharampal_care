import 'package:dharampal_care/app/localization/generated/app_localizations.dart';
import 'package:dharampal_care/features/queue/application/queue_controller.dart';
import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/domain/queue_service.dart';

/// Localized display label for a queue entry's backend status.
String queueStatusLabel(QueueStatus status, AppLocalizations l10n) {
  return switch (status) {
    QueueStatus.waiting => l10n.queueStatusWaiting,
    QueueStatus.called => l10n.queueStatusCalled,
    QueueStatus.serving => l10n.queueStatusServing,
    QueueStatus.completed => l10n.queueStatusCompleted,
    QueueStatus.skipped => l10n.queueStatusSkipped,
    QueueStatus.cancelled => l10n.queueStatusCancelled,
  };
}

/// Localized display label for a queue entry's backend priority.
String queuePriorityLabel(QueuePriority priority, AppLocalizations l10n) {
  return switch (priority) {
    QueuePriority.normal => l10n.queuePriorityNormal,
    QueuePriority.emergency => l10n.queuePriorityEmergency,
  };
}

/// Formats a backend queue date (`YYYY-MM-DD`) as `DD/MM/YYYY` without applying
/// a timezone offset.
String formatQueueDate(String queueDate) {
  final RegExpMatch? match = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})$',
  ).firstMatch(queueDate);
  if (match == null) {
    return queueDate;
  }
  return '${match.group(3)}/${match.group(2)}/${match.group(1)}';
}

/// Localized explanation for a terminal queue status, or `null` for an active
/// status.
String? queueTerminalMessage(QueueStatus status, AppLocalizations l10n) {
  return switch (status) {
    QueueStatus.completed => l10n.queueTerminalCompletedMessage,
    QueueStatus.skipped => l10n.queueTerminalSkippedMessage,
    QueueStatus.cancelled => l10n.queueTerminalCancelledMessage,
    QueueStatus.waiting || QueueStatus.called || QueueStatus.serving => null,
  };
}

/// Localized, patient-safe message for a queue request failure.
String queueErrorMessage(
  QueueErrorCode? code,
  AppLocalizations l10n, {
  QueueErrorStage? stage,
}) {
  return switch (code) {
    QueueErrorCode.backendNotConfigured => l10n.queueErrorBackendNotConfigured,
    QueueErrorCode.network => l10n.queueErrorNetwork,
    QueueErrorCode.validation => l10n.queueErrorValidation,
    QueueErrorCode.forbidden => l10n.queueErrorForbidden,
    QueueErrorCode.notFound =>
      stage == QueueErrorStage.activeList
          ? l10n.queueErrorProfileNotFound
          : l10n.queueErrorNotFound,
    QueueErrorCode.unauthorized => l10n.authErrorNotAuthenticated,
    QueueErrorCode.server => l10n.queueErrorServer,
    QueueErrorCode.invalidResponse => l10n.queueErrorInvalidResponse,
    QueueErrorCode.unknown || null => l10n.queueErrorUnknown,
  };
}

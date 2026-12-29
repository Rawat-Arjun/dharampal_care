import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/domain/queue_service.dart';

/// Fail-closed queue service kept as a safe fallback when no backend or
/// repository is provided.
///
/// It never contacts a network or invents queue data. Every request fails with
/// [QueueErrorCode.backendNotConfigured].
class UnconfiguredQueueService implements QueueService {
  const UnconfiguredQueueService();

  @override
  Future<List<QueueEntry>> listMyActiveQueueEntries() {
    return Future<List<QueueEntry>>.error(
      const QueueException(QueueErrorCode.backendNotConfigured),
    );
  }

  @override
  Future<QueueStatusView> getMyQueueStatus(String queueEntryId) {
    return Future<QueueStatusView>.error(
      const QueueException(QueueErrorCode.backendNotConfigured),
    );
  }
}

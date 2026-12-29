// ignore_for_file: prefer_initializing_formals

import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/domain/queue_service.dart';

/// App-facing repository for the signed-in patient's live queue.
///
/// Wraps the [QueueService] boundary and exposes the frozen patient queue
/// reads without adding any patient-initiated queue mutations.
class QueueRepository {
  QueueRepository({required QueueService service}) : _service = service;

  final QueueService _service;

  Future<List<QueueEntry>> getMyActiveQueueEntries() async {
    final List<QueueEntry> entries = await _service.listMyActiveQueueEntries();
    return List<QueueEntry>.unmodifiable(entries);
  }

  Future<QueueStatusView> getQueueStatus(String queueEntryId) {
    return _service.getMyQueueStatus(queueEntryId);
  }
}

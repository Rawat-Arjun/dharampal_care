import 'package:dharampal_care/features/queue/domain/queue_entry.dart';

/// Failures returned by the queue service.
enum QueueErrorCode {
  backendNotConfigured,
  unauthorized,
  forbidden,
  notFound,
  network,
  validation,
  server,
  invalidResponse,
  unknown,
}

/// Typed queue service failure.
class QueueException implements Exception {
  const QueueException(this.code, {this.cause});

  final QueueErrorCode code;
  final Object? cause;

  @override
  String toString() => 'QueueException(${code.name})';
}

/// Backend boundary for the authenticated patient queue APIs.
///
/// The backend identifies the patient from the verified Firebase ID token.
/// Implementations mirror the frozen patient endpoints:
/// - `GET /queue/me`
/// - `GET /queue/:id/status`
abstract interface class QueueService {
  Future<List<QueueEntry>> listMyActiveQueueEntries();

  Future<QueueStatusView> getMyQueueStatus(String queueEntryId);
}

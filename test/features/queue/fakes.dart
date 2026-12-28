import 'dart:async';

import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/domain/queue_service.dart';

const String fakeQueueEntryId = '64b7f0c2a1b2c3d4e5f60721';
const String fakeQueuePatientId = '64b7f0c2a1b2c3d4e5f60718';
const String fakeQueueDoctorId = '64b7f0c2a1b2c3d4e5f60719';

const String sampleQueueEstimateNote =
    "Estimated waiting time is calculated from the doctor's consultation "
    'duration and the number of active patients ahead in the queue. It is an '
    'estimate only, not a guaranteed consultation time.';

/// Builds a valid [QueueEntry] matching the backend contract for tests.
QueueEntry sampleQueueEntry({
  String id = fakeQueueEntryId,
  String patientId = fakeQueuePatientId,
  String doctorId = fakeQueueDoctorId,
  String? appointmentId,
  int tokenNumber = 1,
  String queueDate = '2026-12-27',
  QueuePriority priority = QueuePriority.normal,
  QueueStatus status = QueueStatus.waiting,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final DateTime created = createdAt ?? DateTime.utc(2026, 12, 27, 9);
  return QueueEntry(
    id: id,
    patientId: patientId,
    doctorId: doctorId,
    appointmentId: appointmentId,
    tokenNumber: tokenNumber,
    queueDate: queueDate,
    priority: priority,
    status: status,
    createdAt: created,
    updatedAt: updatedAt ?? created,
  );
}

/// Builds a valid [QueueStatusView] for tests.
QueueStatusView sampleQueueStatusView({
  QueueEntry? entry,
  int? position = 1,
  int estimatedWaitMinutes = 0,
  String estimateNote = sampleQueueEstimateNote,
}) {
  return QueueStatusView(
    queueEntry: entry ?? sampleQueueEntry(),
    position: position,
    estimatedWaitMinutes: estimatedWaitMinutes,
    estimateNote: estimateNote,
  );
}

/// In-memory [QueueService] for tests.
class FakeQueueService implements QueueService {
  FakeQueueService({
    List<QueueEntry>? queueEntries,
    Map<String, QueueStatusView>? statusViews,
  }) : queueEntries = queueEntries ?? <QueueEntry>[sampleQueueEntry()] {
    for (final QueueEntry entry in this.queueEntries) {
      _statusViews[entry.id] = sampleQueueStatusView(entry: entry);
    }
    if (statusViews != null) {
      _statusViews.addAll(statusViews);
    }
  }

  List<QueueEntry> queueEntries;
  final Map<String, QueueStatusView> _statusViews = <String, QueueStatusView>{};

  Object? listError;
  Object? statusError;
  final Map<String, Object?> statusErrorsById = <String, Object?>{};

  Completer<void>? listGate;
  Completer<void>? statusGate;
  final Map<String, Completer<void>> statusGatesById =
      <String, Completer<void>>{};

  int listCallCount = 0;
  int statusCallCount = 0;
  final List<String> requestedStatusIds = <String>[];

  void setStatus(QueueStatusView view) {
    _statusViews[view.queueEntry.id] = view;
  }

  @override
  Future<List<QueueEntry>> listMyActiveQueueEntries() async {
    listCallCount++;
    final Completer<void>? gate = listGate;
    if (gate != null) {
      await gate.future;
    }
    final Object? error = listError;
    if (error != null) {
      throw error;
    }
    return List<QueueEntry>.of(queueEntries);
  }

  @override
  Future<QueueStatusView> getMyQueueStatus(String queueEntryId) async {
    statusCallCount++;
    requestedStatusIds.add(queueEntryId);
    final Completer<void>? gate = statusGatesById[queueEntryId];
    if (gate != null) {
      await gate.future;
    }
    final Completer<void>? sharedGate = statusGate;
    if (sharedGate != null) {
      await sharedGate.future;
    }
    if (statusErrorsById.containsKey(queueEntryId)) {
      throw statusErrorsById[queueEntryId]!;
    }
    final Object? error = statusError;
    if (error != null) {
      throw error;
    }
    final QueueStatusView? view = _statusViews[queueEntryId];
    if (view != null) {
      return view;
    }
    for (final QueueEntry entry in queueEntries) {
      if (entry.id == queueEntryId) {
        return sampleQueueStatusView(entry: entry);
      }
    }
    throw const QueueException(QueueErrorCode.notFound);
  }
}

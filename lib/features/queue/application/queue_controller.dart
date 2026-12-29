// ignore_for_file: prefer_initializing_formals

import 'package:dharampal_care/features/queue/data/queue_repository.dart';
import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/domain/queue_service.dart';
import 'package:flutter/foundation.dart';

/// Loading state of the patient's live queue.
enum QueueLoadStatus { initial, loading, loaded, error }

/// Which backend request failed while loading the queue.
enum QueueErrorStage { activeList, status }

/// Coordinates loading, manual refresh, retry and error reporting for the
/// signed-in patient's active queue entries and their live status.
///
/// `GET /queue/me` returns only active entries and no position or wait
/// estimate, so the controller follows it with `GET /queue/:id/status` for
/// each active entry. Entry ids seen in a previous load are remembered so a
/// manual refresh can still show a completed, skipped or cancelled status
/// after the entry leaves the active list.
class QueueController extends ChangeNotifier {
  QueueController({required QueueRepository repository})
    : _repository = repository;

  final QueueRepository _repository;
  final List<String> _knownEntryIds = <String>[];

  QueueLoadStatus _status = QueueLoadStatus.initial;
  List<QueueStatusView> _activeViews = const <QueueStatusView>[];
  List<QueueStatusView> _terminalViews = const <QueueStatusView>[];
  QueueErrorCode? _error;
  QueueErrorStage? _errorStage;
  int _requestToken = 0;
  bool _disposed = false;

  QueueLoadStatus get status => _status;

  /// Active queue entries with backend position and wait estimate.
  List<QueueStatusView> get activeViews => _activeViews;

  /// Previously seen entries that the backend now reports as terminal.
  List<QueueStatusView> get terminalViews => _terminalViews;

  QueueErrorCode? get error => _error;
  QueueErrorStage? get errorStage => _errorStage;

  bool get hasActiveQueue => _activeViews.isNotEmpty;

  Future<void> load() async {
    final int token = ++_requestToken;
    _status = QueueLoadStatus.loading;
    _error = null;
    _errorStage = null;
    _notify();

    final List<QueueEntry> activeEntries;
    try {
      activeEntries = await _repository.getMyActiveQueueEntries();
    } on QueueException catch (error) {
      _setError(token, error.code, QueueErrorStage.activeList);
      return;
    } catch (_) {
      _setError(token, QueueErrorCode.unknown, QueueErrorStage.activeList);
      return;
    }
    if (!_isActive(token)) {
      return;
    }

    final Set<String> activeIds = activeEntries
        .map((QueueEntry entry) => entry.id)
        .toSet();
    final List<String> staleIds = _knownEntryIds
        .where((String id) => !activeIds.contains(id))
        .toList(growable: false);

    final List<QueueStatusView> activeViews = <QueueStatusView>[];
    final List<QueueStatusView> terminalViews = <QueueStatusView>[];

    for (final QueueEntry entry in activeEntries) {
      final QueueStatusView view;
      try {
        view = await _repository.getQueueStatus(entry.id);
      } on QueueException catch (error) {
        _setError(token, error.code, QueueErrorStage.status);
        return;
      } catch (_) {
        _setError(token, QueueErrorCode.unknown, QueueErrorStage.status);
        return;
      }
      if (!_isActive(token)) {
        return;
      }
      if (view.queueEntry.isActive) {
        activeViews.add(view);
      } else {
        terminalViews.add(view);
      }
    }

    for (final String id in staleIds) {
      try {
        final QueueStatusView view = await _repository.getQueueStatus(id);
        if (!_isActive(token)) {
          return;
        }
        if (view.queueEntry.isTerminal) {
          terminalViews.add(view);
        }
      } on QueueException {
        // The entry may no longer exist; stop tracking it after this load.
      } catch (_) {
        // A stale entry must never fail the patient's active queue refresh.
      }
    }
    if (!_isActive(token)) {
      return;
    }

    final List<String> nextKnownIds = <String>[
      for (final QueueEntry entry in activeEntries) entry.id,
      for (final QueueStatusView view in terminalViews) view.queueEntry.id,
    ];
    _knownEntryIds
      ..clear()
      ..addAll(nextKnownIds.toSet());

    _activeViews = List<QueueStatusView>.unmodifiable(activeViews);
    _terminalViews = List<QueueStatusView>.unmodifiable(terminalViews);
    _status = QueueLoadStatus.loaded;
    _notify();
  }

  Future<void> retry() => load();

  Future<void> refresh() => load();

  void _setError(int token, QueueErrorCode code, QueueErrorStage stage) {
    if (!_isActive(token)) {
      return;
    }
    _activeViews = const <QueueStatusView>[];
    _terminalViews = const <QueueStatusView>[];
    _error = code;
    _errorStage = stage;
    _status = QueueLoadStatus.error;
    _notify();
  }

  bool _isActive(int token) => !_disposed && token == _requestToken;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _requestToken++;
    super.dispose();
  }
}

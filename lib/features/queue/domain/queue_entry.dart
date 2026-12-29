import 'package:flutter/foundation.dart';

/// Queue priority values accepted by the Dharampal Hospital queue API.
enum QueuePriority {
  normal('normal'),
  emergency('emergency');

  const QueuePriority(this.apiValue);

  /// Value sent to and received from the backend.
  final String apiValue;

  /// Parses a backend queue priority, throwing [FormatException] for any value
  /// outside the frozen queue contract.
  static QueuePriority fromApiValue(String value) {
    for (final QueuePriority priority in values) {
      if (priority.apiValue == value) {
        return priority;
      }
    }
    throw FormatException('Unsupported queue priority: $value');
  }
}

/// Queue entry statuses accepted by the Dharampal Hospital queue API.
enum QueueStatus {
  waiting('waiting'),
  called('called'),
  serving('serving'),
  completed('completed'),
  skipped('skipped'),
  cancelled('cancelled');

  const QueueStatus(this.apiValue);

  /// Value sent to and received from the backend.
  final String apiValue;

  /// Whether the backend still treats this entry as active in a queue.
  bool get isActive =>
      this == QueueStatus.waiting ||
      this == QueueStatus.called ||
      this == QueueStatus.serving;

  /// Whether the backend treats this entry as finished.
  bool get isTerminal => !isActive;

  /// Parses a backend queue status, throwing [FormatException] for any value
  /// outside the frozen queue contract.
  static QueueStatus fromApiValue(String value) {
    for (final QueueStatus status in values) {
      if (status.apiValue == value) {
        return status;
      }
    }
    throw FormatException('Unsupported queue status: $value');
  }
}

/// Queue entry as returned by the backend's patient queue endpoints.
///
/// Only fields present in the backend contract are modelled here. The backend
/// owns tokens, queue ordering, ownership and status transitions.
@immutable
class QueueEntry {
  const QueueEntry({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.appointmentId,
    required this.tokenNumber,
    required this.queueDate,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Parses and validates a `queueEntry` object from a backend response.
  ///
  /// Missing required fields, wrong types, invalid dates or timestamps,
  /// non-positive tokens or unknown statuses throw [FormatException] so the
  /// service reports `invalidResponse`.
  factory QueueEntry.fromJson(Map<String, dynamic> json) {
    final String id = _requireNonEmptyString(json, 'id');
    final String patientId = _requireNonEmptyString(json, 'patientId');
    final String doctorId = _requireNonEmptyString(json, 'doctorId');
    final String? appointmentId = _parseOptionalNonEmptyString(
      json,
      'appointmentId',
    );
    final int tokenNumber = _requirePositiveInt(json, 'tokenNumber');
    final String queueDate = _requireQueueDate(json, 'queueDate');
    final QueuePriority priority = QueuePriority.fromApiValue(
      _requireString(json, 'priority'),
    );
    final QueueStatus status = QueueStatus.fromApiValue(
      _requireString(json, 'status'),
    );
    final DateTime createdAt = _parseTimestamp(json, 'createdAt');
    final DateTime updatedAt = _parseTimestamp(json, 'updatedAt');

    return QueueEntry(
      id: id,
      patientId: patientId,
      doctorId: doctorId,
      appointmentId: appointmentId,
      tokenNumber: tokenNumber,
      queueDate: queueDate,
      priority: priority,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  final String id;
  final String patientId;
  final String doctorId;
  final String? appointmentId;
  final int tokenNumber;

  /// Calendar date in `YYYY-MM-DD` form as sent by the backend.
  final String queueDate;
  final QueuePriority priority;
  final QueueStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isActive => status.isActive;
  bool get isTerminal => status.isTerminal;

  static String _requireString(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value is! String) {
      throw FormatException('Expected "$key" to be a string.');
    }
    return value;
  }

  static String _requireNonEmptyString(Map<String, dynamic> json, String key) {
    final String value = _requireString(json, key).trim();
    if (value.isEmpty) {
      throw FormatException('Expected "$key" to be non-empty.');
    }
    return value;
  }

  static String? _parseOptionalNonEmptyString(
    Map<String, dynamic> json,
    String key,
  ) {
    final Object? value = json[key];
    if (value == null) {
      return null;
    }
    if (value is! String || value.trim().isEmpty) {
      throw FormatException(
        'Expected "$key" to be a non-empty string or null.',
      );
    }
    return value;
  }

  static int _requirePositiveInt(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value is! int) {
      throw FormatException('Expected "$key" to be an integer.');
    }
    if (value <= 0) {
      throw FormatException('"$key" must be positive.');
    }
    return value;
  }

  static String _requireQueueDate(Map<String, dynamic> json, String key) {
    final String value = _requireString(json, key);
    final RegExpMatch? match = RegExp(
      r'^(\d{4})-(\d{2})-(\d{2})$',
    ).firstMatch(value);
    if (match == null) {
      throw FormatException('Expected "$key" in YYYY-MM-DD format.');
    }
    final int year = int.parse(match.group(1)!);
    final int month = int.parse(match.group(2)!);
    final int day = int.parse(match.group(3)!);
    final DateTime calendar = DateTime.utc(year, month, day);
    if (calendar.year != year ||
        calendar.month != month ||
        calendar.day != day) {
      throw FormatException('Expected "$key" to be a valid calendar date.');
    }
    return value;
  }

  static DateTime _parseTimestamp(Map<String, dynamic> json, String key) {
    final String value = _requireString(json, key);
    final DateTime? parsed = DateTime.tryParse(value);
    if (parsed == null) {
      throw FormatException('Expected "$key" to be an ISO-8601 timestamp.');
    }
    return parsed;
  }
}

/// Patient-facing queue status returned by `GET /queue/:id/status`.
///
/// [position] is the 1-based position among active entries for the same
/// doctor and date, or `null` when the backend cannot place the entry in the
/// active queue (including completed, skipped and cancelled entries).
/// [estimatedWaitMinutes] and [estimateNote] are taken verbatim from the
/// backend response.
@immutable
class QueueStatusView {
  const QueueStatusView({
    required this.queueEntry,
    required this.position,
    required this.estimatedWaitMinutes,
    required this.estimateNote,
  });

  factory QueueStatusView.fromJson(Map<String, dynamic> json) {
    final Object? rawEntry = json['queueEntry'];
    if (rawEntry is! Map<String, dynamic>) {
      throw const FormatException('Queue entry payload is missing.');
    }
    final QueueEntry queueEntry = QueueEntry.fromJson(rawEntry);

    final Object? rawPosition = json['position'];
    final int? position;
    if (rawPosition == null) {
      position = null;
    } else if (rawPosition is int && rawPosition > 0) {
      position = rawPosition;
    } else {
      throw const FormatException(
        'Expected "position" to be a positive integer or null.',
      );
    }

    final Object? rawWait = json['estimatedWaitMinutes'];
    if (rawWait is! int) {
      throw const FormatException(
        'Expected "estimatedWaitMinutes" to be an integer.',
      );
    }
    if (rawWait < 0) {
      throw const FormatException(
        '"estimatedWaitMinutes" must not be negative.',
      );
    }

    final Object? rawNote = json['estimateNote'];
    if (rawNote is! String || rawNote.trim().isEmpty) {
      throw const FormatException(
        'Expected "estimateNote" to be a non-empty string.',
      );
    }

    return QueueStatusView(
      queueEntry: queueEntry,
      position: position,
      estimatedWaitMinutes: rawWait,
      estimateNote: rawNote,
    );
  }

  final QueueEntry queueEntry;

  /// 1-based active queue position, or `null` when not provided.
  final int? position;
  final int estimatedWaitMinutes;
  final String estimateNote;

  bool get isActive => queueEntry.isActive;
  bool get isTerminal => queueEntry.isTerminal;
}

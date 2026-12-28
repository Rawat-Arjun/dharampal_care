import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

void main() {
  group('QueueEntry.fromJson', () {
    test('parses every backend field and enum value', () {
      final QueueEntry entry = QueueEntry.fromJson(
        queueEntryJson(
          appointmentId: '64b7f0c2a1b2c3d4e5f60720',
          tokenNumber: 7,
          queueDate: '2026-12-27',
          priority: 'emergency',
          status: 'called',
          createdAt: '2026-12-27T09:00:00.000Z',
          updatedAt: '2026-12-27T09:30:00.000Z',
        ),
      );

      expect(entry.id, '64b7f0c2a1b2c3d4e5f60721');
      expect(entry.patientId, '64b7f0c2a1b2c3d4e5f60718');
      expect(entry.doctorId, '64b7f0c2a1b2c3d4e5f60719');
      expect(entry.appointmentId, '64b7f0c2a1b2c3d4e5f60720');
      expect(entry.tokenNumber, 7);
      expect(entry.queueDate, '2026-12-27');
      expect(entry.priority, QueuePriority.emergency);
      expect(entry.status, QueueStatus.called);
      expect(entry.isActive, isTrue);
      expect(entry.isTerminal, isFalse);
      expect(entry.createdAt, DateTime.utc(2026, 12, 27, 9));
      expect(entry.updatedAt, DateTime.utc(2026, 12, 27, 9, 30));
    });

    test('accepts a null appointmentId and normal priority', () {
      final QueueEntry entry = QueueEntry.fromJson(
        queueEntryJson(appointmentId: null, priority: 'normal'),
      );

      expect(entry.appointmentId, isNull);
      expect(entry.priority, QueuePriority.normal);
    });

    test('recognises active and terminal statuses', () {
      final Map<String, bool> activeByStatus = <String, bool>{
        'waiting': true,
        'called': true,
        'serving': true,
        'completed': false,
        'skipped': false,
        'cancelled': false,
      };
      for (final MapEntry<String, bool> item in activeByStatus.entries) {
        final QueueEntry entry = QueueEntry.fromJson(
          queueEntryJson(status: item.key),
        );
        expect(entry.status.apiValue, item.key);
        expect(entry.isActive, item.value, reason: item.key);
        expect(entry.isTerminal, !item.value, reason: item.key);
      }
    });

    test('rejects malformed or out-of-contract queue entries', () {
      final List<Map<String, dynamic>> invalid = <Map<String, dynamic>>[
        queueEntryJson(id: ''),
        queueEntryJson(patientId: '   '),
        queueEntryJson(doctorId: ''),
        queueEntryJson(appointmentId: ''),
        queueEntryJson(tokenNumber: 0),
        queueEntryJson(tokenNumber: -1),
        queueEntryJson(queueDate: '2026/12/27'),
        queueEntryJson(queueDate: '2026-02-30'),
        queueEntryJson(priority: 'urgent'),
        queueEntryJson(status: 'paused'),
        queueEntryJson(createdAt: 'not-a-timestamp'),
        queueEntryJson(updatedAt: 'not-a-timestamp'),
        <String, dynamic>{'id': 'only-id'},
        <String, dynamic>{...queueEntryJson(), 'tokenNumber': '3'},
        <String, dynamic>{...queueEntryJson(), 'appointmentId': 42},
      ];

      for (final Map<String, dynamic> json in invalid) {
        expect(
          () => QueueEntry.fromJson(json),
          throwsFormatException,
          reason: json.toString(),
        );
      }
    });
  });

  group('QueueStatusView.fromJson', () {
    test('parses an active status view with position and estimate', () {
      final QueueStatusView view = QueueStatusView.fromJson(
        queueStatusJson(
          queueEntry: queueEntryJson(tokenNumber: 4, status: 'waiting'),
          position: 2,
          estimatedWaitMinutes: 20,
          estimateNote: 'Backend estimate note.',
        ),
      );

      expect(view.queueEntry.tokenNumber, 4);
      expect(view.position, 2);
      expect(view.estimatedWaitMinutes, 20);
      expect(view.estimateNote, 'Backend estimate note.');
      expect(view.isActive, isTrue);
      expect(view.isTerminal, isFalse);
    });

    test('parses terminal status with null position and zero wait', () {
      final QueueStatusView view = QueueStatusView.fromJson(
        queueStatusJson(
          queueEntry: queueEntryJson(status: 'completed'),
          position: null,
          estimatedWaitMinutes: 0,
        ),
      );

      expect(view.position, isNull);
      expect(view.estimatedWaitMinutes, 0);
      expect(view.isActive, isFalse);
      expect(view.isTerminal, isTrue);
    });

    test('rejects malformed status views', () {
      final List<Map<String, dynamic>> invalid = <Map<String, dynamic>>[
        <String, dynamic>{...queueStatusJson(), 'queueEntry': null},
        <String, dynamic>{...queueStatusJson(), 'queueEntry': 'bad'},
        <String, dynamic>{...queueStatusJson(), 'position': 0},
        <String, dynamic>{...queueStatusJson(), 'position': -1},
        <String, dynamic>{...queueStatusJson(), 'position': '2'},
        <String, dynamic>{...queueStatusJson(), 'estimatedWaitMinutes': -1},
        <String, dynamic>{...queueStatusJson(), 'estimatedWaitMinutes': '20'},
        <String, dynamic>{...queueStatusJson(), 'estimateNote': ''},
        <String, dynamic>{...queueStatusJson(), 'estimateNote': null},
      ];

      for (final Map<String, dynamic> json in invalid) {
        expect(
          () => QueueStatusView.fromJson(json),
          throwsFormatException,
          reason: json.toString(),
        );
      }
    });
  });
}

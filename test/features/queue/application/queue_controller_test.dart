import 'dart:async';

import 'package:dharampal_care/features/queue/application/queue_controller.dart';
import 'package:dharampal_care/features/queue/data/queue_repository.dart';
import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/domain/queue_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

QueueController _createController(FakeQueueService service) {
  final QueueController controller = QueueController(
    repository: QueueRepository(service: service),
  );
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  group('QueueController', () {
    test('loads active entries then each live status', () async {
      final QueueStatusView expected = sampleQueueStatusView(
        entry: sampleQueueEntry(tokenNumber: 5, status: QueueStatus.waiting),
        position: 3,
        estimatedWaitMinutes: 40,
      );
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[expected.queueEntry],
        statusViews: <String, QueueStatusView>{
          expected.queueEntry.id: expected,
        },
      );
      final QueueController controller = _createController(service);

      expect(controller.status, QueueLoadStatus.initial);
      final Future<void> load = controller.load();
      expect(controller.status, QueueLoadStatus.loading);
      await load;

      expect(controller.status, QueueLoadStatus.loaded);
      expect(controller.error, isNull);
      expect(controller.hasActiveQueue, isTrue);
      expect(controller.activeViews, hasLength(1));
      expect(controller.activeViews.single.position, 3);
      expect(controller.activeViews.single.estimatedWaitMinutes, 40);
      expect(controller.terminalViews, isEmpty);
      expect(service.listCallCount, 1);
      expect(service.statusCallCount, 1);
      expect(service.requestedStatusIds, <String>[expected.queueEntry.id]);
    });

    test('shows an empty active queue without calling status', () async {
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[],
      );
      final QueueController controller = _createController(service);

      await controller.load();

      expect(controller.status, QueueLoadStatus.loaded);
      expect(controller.activeViews, isEmpty);
      expect(controller.terminalViews, isEmpty);
      expect(controller.hasActiveQueue, isFalse);
      expect(service.listCallCount, 1);
      expect(service.statusCallCount, 0);
    });

    test('keeps the backend list order for multiple active tokens', () async {
      final QueueEntry first = sampleQueueEntry(
        id: '64b7f0c2a1b2c3d4e5f60721',
        tokenNumber: 2,
      );
      final QueueEntry second = sampleQueueEntry(
        id: '64b7f0c2a1b2c3d4e5f60722',
        tokenNumber: 6,
        doctorId: '64b7f0c2a1b2c3d4e5f60729',
      );
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[first, second],
        statusViews: <String, QueueStatusView>{
          first.id: sampleQueueStatusView(entry: first, position: 1),
          second.id: sampleQueueStatusView(
            entry: second,
            position: 4,
            estimatedWaitMinutes: 60,
          ),
        },
      );
      final QueueController controller = _createController(service);

      await controller.load();

      expect(
        controller.activeViews.map((QueueStatusView v) => v.queueEntry.id),
        <String>[first.id, second.id],
      );
      expect(
        controller.activeViews.map((QueueStatusView v) => v.position),
        <int?>[1, 4],
      );
    });

    test('maps active list failures and retries from error', () async {
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[sampleQueueEntry()],
      )..listError = const QueueException(QueueErrorCode.network);
      final QueueController controller = _createController(service);

      await controller.load();

      expect(controller.status, QueueLoadStatus.error);
      expect(controller.error, QueueErrorCode.network);
      expect(controller.errorStage, QueueErrorStage.activeList);
      expect(controller.activeViews, isEmpty);
      expect(service.statusCallCount, 0);

      service.listError = null;
      await controller.retry();

      expect(controller.status, QueueLoadStatus.loaded);
      expect(controller.error, isNull);
      expect(controller.activeViews, hasLength(1));
      expect(service.listCallCount, 2);
    });

    test('maps status failures and retries the full load', () async {
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[sampleQueueEntry()],
      )..statusError = const QueueException(QueueErrorCode.server);
      final QueueController controller = _createController(service);

      await controller.load();

      expect(controller.status, QueueLoadStatus.error);
      expect(controller.error, QueueErrorCode.server);
      expect(controller.errorStage, QueueErrorStage.status);
      expect(controller.activeViews, isEmpty);

      service.statusError = null;
      await controller.retry();

      expect(controller.status, QueueLoadStatus.loaded);
      expect(controller.activeViews, hasLength(1));
      expect(service.listCallCount, 2);
      expect(service.statusCallCount, 2);
    });

    test('maps unexpected failures to unknown in each stage', () async {
      final FakeQueueService listService = FakeQueueService()
        ..listError = StateError('boom');
      final QueueController listController = _createController(listService);
      await listController.load();
      expect(listController.error, QueueErrorCode.unknown);
      expect(listController.errorStage, QueueErrorStage.activeList);

      final FakeQueueService statusService = FakeQueueService()
        ..statusError = StateError('boom');
      final QueueController statusController = _createController(statusService);
      await statusController.load();
      expect(statusController.error, QueueErrorCode.unknown);
      expect(statusController.errorStage, QueueErrorStage.status);
    });

    test('manual refresh updates live position and wait estimate', () async {
      final QueueEntry entry = sampleQueueEntry(tokenNumber: 4);
      final QueueStatusView initialView = sampleQueueStatusView(
        entry: entry,
        position: 3,
        estimatedWaitMinutes: 40,
      );
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[entry],
        statusViews: <String, QueueStatusView>{entry.id: initialView},
      );
      final QueueController controller = _createController(service);

      await controller.load();
      expect(controller.activeViews.single.position, 3);

      service
        ..queueEntries = <QueueEntry>[
          sampleQueueEntry(tokenNumber: 4, status: QueueStatus.serving),
        ]
        ..setStatus(
          sampleQueueStatusView(
            entry: sampleQueueEntry(
              tokenNumber: 4,
              status: QueueStatus.serving,
            ),
            position: 1,
            estimatedWaitMinutes: 0,
          ),
        );

      await controller.refresh();

      expect(
        controller.activeViews.single.queueEntry.status,
        QueueStatus.serving,
      );
      expect(controller.activeViews.single.position, 1);
      expect(controller.activeViews.single.estimatedWaitMinutes, 0);
      expect(service.listCallCount, 2);
      expect(service.statusCallCount, 2);
    });

    test(
      'shows completed, skipped and cancelled status after an active entry leaves /queue/me',
      () async {
        final QueueEntry active = sampleQueueEntry(tokenNumber: 4);
        final FakeQueueService service = FakeQueueService(
          queueEntries: <QueueEntry>[active],
        );
        final QueueController controller = _createController(service);
        await controller.load();
        expect(controller.activeViews, hasLength(1));

        final QueueStatusView cancelledView = sampleQueueStatusView(
          entry: sampleQueueEntry(
            tokenNumber: 4,
            status: QueueStatus.cancelled,
          ),
          position: null,
          estimatedWaitMinutes: 0,
        );
        service
          ..queueEntries = <QueueEntry>[]
          ..setStatus(cancelledView);

        await controller.refresh();

        expect(controller.status, QueueLoadStatus.loaded);
        expect(controller.activeViews, isEmpty);
        expect(controller.terminalViews, hasLength(1));
        expect(
          controller.terminalViews.single.queueEntry.status,
          QueueStatus.cancelled,
        );
        expect(controller.terminalViews.single.position, isNull);

        // A second refresh keeps the known terminal status accurate.
        await controller.refresh();
        expect(
          controller.terminalViews.single.queueEntry.status,
          QueueStatus.cancelled,
        );
        expect(service.statusCallCount, 3);
      },
    );

    test(
      'treats a terminal status returned for an active entry as terminal',
      () async {
        final QueueEntry active = sampleQueueEntry(tokenNumber: 7);
        final FakeQueueService service = FakeQueueService(
          queueEntries: <QueueEntry>[active],
          statusViews: <String, QueueStatusView>{
            active.id: sampleQueueStatusView(
              entry: sampleQueueEntry(
                tokenNumber: 7,
                status: QueueStatus.completed,
              ),
              position: null,
              estimatedWaitMinutes: 0,
            ),
          },
        );
        final QueueController controller = _createController(service);

        await controller.load();

        expect(controller.activeViews, isEmpty);
        expect(controller.terminalViews, hasLength(1));
        expect(
          controller.terminalViews.single.queueEntry.status,
          QueueStatus.completed,
        );
      },
    );

    test('drops stale entries whose status can no longer be loaded', () async {
      final QueueEntry active = sampleQueueEntry(tokenNumber: 2);
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[active],
      );
      final QueueController controller = _createController(service);
      await controller.load();

      service.queueEntries = <QueueEntry>[];
      service.statusErrorsById[active.id] = const QueueException(
        QueueErrorCode.notFound,
      );
      await controller.refresh();

      expect(controller.status, QueueLoadStatus.loaded);
      expect(controller.activeViews, isEmpty);
      expect(controller.terminalViews, isEmpty);

      await controller.refresh();
      // The dropped id is not queried again.
      expect(service.requestedStatusIds, <String>[active.id, active.id]);
    });

    test('ignores completion of a load after dispose', () async {
      final FakeQueueService service = FakeQueueService(
        queueEntries: <QueueEntry>[sampleQueueEntry()],
      );
      final Completer<void> gate = Completer<void>();
      service.listGate = gate;
      final QueueController controller = QueueController(
        repository: QueueRepository(service: service),
      );
      int notifications = 0;
      controller.addListener(() => notifications++);

      final Future<void> load = controller.load();
      expect(notifications, 1);
      controller.dispose();
      gate.complete();
      await load;

      expect(notifications, 1);
    });
  });
}

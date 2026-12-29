import 'package:dharampal_care/features/queue/data/queue_repository.dart';
import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/domain/queue_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  group('QueueRepository', () {
    test(
      'returns an unmodifiable active queue list from the service',
      () async {
        final FakeQueueService service = FakeQueueService(
          queueEntries: <QueueEntry>[
            sampleQueueEntry(),
            sampleQueueEntry(id: '64b7f0c2a1b2c3d4e5f60722', tokenNumber: 2),
          ],
        );
        final QueueRepository repository = QueueRepository(service: service);

        final List<QueueEntry> entries = await repository
            .getMyActiveQueueEntries();

        expect(entries, hasLength(2));
        expect(service.listCallCount, 1);
        expect(() => entries.add(sampleQueueEntry()), throwsUnsupportedError);
      },
    );

    test('delegates live queue status to the service', () async {
      final QueueStatusView expected = sampleQueueStatusView(
        position: 3,
        estimatedWaitMinutes: 40,
      );
      final FakeQueueService service = FakeQueueService(
        statusViews: <String, QueueStatusView>{fakeQueueEntryId: expected},
      );
      final QueueRepository repository = QueueRepository(service: service);

      final QueueStatusView view = await repository.getQueueStatus(
        fakeQueueEntryId,
      );

      expect(view.position, 3);
      expect(view.estimatedWaitMinutes, 40);
      expect(service.requestedStatusIds, <String>[fakeQueueEntryId]);
    });

    test('propagates service failures', () async {
      final FakeQueueService service = FakeQueueService()
        ..listError = const QueueException(QueueErrorCode.network);
      final QueueRepository repository = QueueRepository(service: service);

      await expectLater(
        repository.getMyActiveQueueEntries(),
        throwsA(
          isA<QueueException>().having(
            (QueueException error) => error.code,
            'code',
            QueueErrorCode.network,
          ),
        ),
      );
    });
  });
}

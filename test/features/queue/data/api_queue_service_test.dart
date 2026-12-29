import 'package:dharampal_care/features/queue/data/api_queue_service.dart';
import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/domain/queue_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../doctors/test_helpers.dart';
import '../fakes.dart';
import '../test_helpers.dart';

ApiQueueService _createService({
  required Future<http.Response> Function(http.Request request) handler,
  String baseUrl = 'https://api.example.com',
  Duration timeout = const Duration(seconds: 5),
}) {
  final client = createTestApiClient(
    handler: handler,
    baseUrl: baseUrl,
    timeout: timeout,
  ).client;
  return ApiQueueService(client);
}

Matcher _queueError(QueueErrorCode code) {
  return isA<QueueException>().having(
    (QueueException error) => error.code,
    'code',
    code,
  );
}

void main() {
  group('listMyActiveQueueEntries', () {
    test('GETs /queue/me with auth and parses active entries', () async {
      late http.Request captured;
      final ApiQueueService service = _createService(
        handler: (http.Request request) async {
          captured = request;
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'queueEntries': <Object>[
              queueEntryJson(tokenNumber: 3, status: 'waiting'),
              queueEntryJson(
                id: '64b7f0c2a1b2c3d4e5f60722',
                tokenNumber: 4,
                status: 'serving',
                priority: 'emergency',
              ),
            ],
          }, 200);
        },
      );

      final List<QueueEntry> entries = await service.listMyActiveQueueEntries();

      expect(captured.method, 'GET');
      expect(captured.url.toString(), 'https://api.example.com/queue/me');
      expect(captured.headers['accept'], 'application/json');
      expect(
        captured.headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(captured.headers.containsKey('content-type'), isFalse);
      expect(captured.body, isEmpty);
      expect(entries, hasLength(2));
      expect(entries[0].tokenNumber, 3);
      expect(entries[0].status, QueueStatus.waiting);
      expect(entries[1].tokenNumber, 4);
      expect(entries[1].priority, QueuePriority.emergency);
      expect(entries[1].status, QueueStatus.serving);
    });

    test('accepts an empty active queue list', () async {
      final ApiQueueService service = _createService(
        handler: (http.Request request) async => jsonResponse(<String, Object>{
          'status': 'ok',
          'queueEntries': <Object>[],
        }, 200),
      );

      expect(await service.listMyActiveQueueEntries(), isEmpty);
    });

    test('maps malformed responses to invalidResponse', () async {
      final List<Future<http.Response> Function()> responses =
          <Future<http.Response> Function()>[
            () async => http.Response('not json', 200),
            () async => jsonResponse(<String, Object>{'status': 'error'}, 200),
            () async => jsonResponse(<String, Object>{'status': 'ok'}, 200),
            () async => jsonResponse(<String, Object>{
              'status': 'ok',
              'queueEntries': 'not-a-list',
            }, 200),
            () async => jsonResponse(<String, Object>{
              'status': 'ok',
              'queueEntries': <Object>['not-an-object'],
            }, 200),
            () async => jsonResponse(<String, Object>{
              'status': 'ok',
              'queueEntries': <Object>[
                <String, Object>{'id': 'missing-fields'},
              ],
            }, 200),
          ];

      for (final Future<http.Response> Function() response in responses) {
        final ApiQueueService service = _createService(
          handler: (http.Request request) => response(),
        );
        await expectLater(
          service.listMyActiveQueueEntries(),
          throwsA(_queueError(QueueErrorCode.invalidResponse)),
        );
      }
    });

    test('maps 404 missing patient profile to notFound', () async {
      final ApiQueueService service = _createService(
        handler: (http.Request request) async => jsonResponse(<String, Object>{
          'status': 'error',
          'message': 'Patient profile not found',
        }, 404),
      );

      await expectLater(
        service.listMyActiveQueueEntries(),
        throwsA(_queueError(QueueErrorCode.notFound)),
      );
    });
  });

  group('getMyQueueStatus', () {
    test(
      'GETs /queue/:id/status and parses position and wait estimate',
      () async {
        late http.Request captured;
        final ApiQueueService service = _createService(
          handler: (http.Request request) async {
            captured = request;
            return jsonResponse(
              queueStatusJson(
                position: 2,
                estimatedWaitMinutes: 20,
                estimateNote: 'Backend estimate note.',
              ),
              200,
            );
          },
        );

        final QueueStatusView view = await service.getMyQueueStatus(
          fakeQueueEntryId,
        );

        expect(captured.method, 'GET');
        expect(
          captured.url.toString(),
          'https://api.example.com/queue/$fakeQueueEntryId/status',
        );
        expect(
          captured.headers['authorization'],
          'Bearer fake-firebase-id-token',
        );
        expect(captured.headers.containsKey('content-type'), isFalse);
        expect(captured.body, isEmpty);
        expect(view.queueEntry.id, fakeQueueEntryId);
        expect(view.position, 2);
        expect(view.estimatedWaitMinutes, 20);
        expect(view.estimateNote, 'Backend estimate note.');
      },
    );

    test('parses a terminal status with null position', () async {
      final ApiQueueService service = _createService(
        handler: (http.Request request) async => jsonResponse(
          queueStatusJson(
            queueEntry: queueEntryJson(status: 'cancelled'),
            position: null,
            estimatedWaitMinutes: 0,
          ),
          200,
        ),
      );

      final QueueStatusView view = await service.getMyQueueStatus(
        fakeQueueEntryId,
      );

      expect(view.queueEntry.status, QueueStatus.cancelled);
      expect(view.position, isNull);
      expect(view.estimatedWaitMinutes, 0);
    });

    test('encodes the queue entry id in the path', () async {
      late http.Request captured;
      final ApiQueueService service = _createService(
        handler: (http.Request request) async {
          captured = request;
          return jsonResponse(queueStatusJson(), 200);
        },
      );

      await service.getMyQueueStatus('bad/id');

      expect(
        captured.url.toString(),
        'https://api.example.com/queue/bad%2Fid/status',
      );
    });

    test('maps malformed status responses to invalidResponse', () async {
      final List<Map<String, dynamic>> invalidResponses =
          <Map<String, dynamic>>[
            <String, dynamic>{'status': 'error'},
            <String, dynamic>{'status': 'ok'},
            <String, dynamic>{...queueStatusJson(), 'position': 0},
            <String, dynamic>{...queueStatusJson(), 'estimateNote': ''},
            <String, dynamic>{...queueStatusJson(), 'estimatedWaitMinutes': -5},
          ];

      for (final Map<String, dynamic> body in invalidResponses) {
        final ApiQueueService service = _createService(
          handler: (http.Request request) async => jsonResponse(body, 200),
        );
        await expectLater(
          service.getMyQueueStatus(fakeQueueEntryId),
          throwsA(_queueError(QueueErrorCode.invalidResponse)),
        );
      }
    });

    test('maps 400, 403, 404 and 500 queue status errors', () async {
      for (final (int status, QueueErrorCode code) in <(int, QueueErrorCode)>[
        (400, QueueErrorCode.validation),
        (403, QueueErrorCode.forbidden),
        (404, QueueErrorCode.notFound),
        (500, QueueErrorCode.server),
      ]) {
        final ApiQueueService service = _createService(
          handler: (http.Request request) async =>
              jsonResponse(<String, Object>{'status': 'error'}, status),
        );
        await expectLater(
          service.getMyQueueStatus(fakeQueueEntryId),
          throwsA(_queueError(code)),
        );
      }
    });
  });

  group('Errors and authentication', () {
    test('maps HTTP and network failures to queue error codes', () async {
      for (final (int status, QueueErrorCode code) in <(int, QueueErrorCode)>[
        (400, QueueErrorCode.validation),
        (403, QueueErrorCode.forbidden),
        (404, QueueErrorCode.notFound),
        (500, QueueErrorCode.server),
        (503, QueueErrorCode.server),
      ]) {
        await expectLater(
          _createService(
            handler: (http.Request request) async =>
                jsonResponse(<String, Object>{'status': 'error'}, status),
          ).listMyActiveQueueEntries(),
          throwsA(_queueError(code)),
        );
      }

      await expectLater(
        _createService(
          handler: (http.Request request) async =>
              throw http.ClientException('offline'),
        ).listMyActiveQueueEntries(),
        throwsA(_queueError(QueueErrorCode.network)),
      );

      await expectLater(
        _createService(
          timeout: const Duration(milliseconds: 10),
          handler: (http.Request request) async {
            await Future<void>.delayed(const Duration(milliseconds: 60));
            return jsonResponse(<String, Object>{
              'status': 'ok',
              'queueEntries': <Object>[],
            }, 200);
          },
        ).listMyActiveQueueEntries(),
        throwsA(_queueError(QueueErrorCode.network)),
      );
    });

    test('maps missing API base URL to backendNotConfigured', () async {
      final ApiQueueService service = _createService(
        baseUrl: '',
        handler: (http.Request request) async {
          fail('No HTTP request should be sent without a configured base URL');
        },
      );

      await expectLater(
        service.listMyActiveQueueEntries(),
        throwsA(_queueError(QueueErrorCode.backendNotConfigured)),
      );
    });

    test('maps 401 to unauthorized', () async {
      final ApiQueueService service = _createService(
        handler: (http.Request request) async =>
            jsonResponse(<String, Object>{'status': 'error'}, 401),
      );

      await expectLater(
        service.listMyActiveQueueEntries(),
        throwsA(_queueError(QueueErrorCode.unauthorized)),
      );
    });
  });
}

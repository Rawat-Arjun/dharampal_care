import 'dart:convert';

import 'package:dharampal_care/features/appointments/data/api_appointment_service.dart';
import 'package:dharampal_care/features/appointments/domain/appointment.dart';
import 'package:dharampal_care/features/appointments/domain/appointment_service.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../auth/fakes.dart';
import '../../doctors/test_helpers.dart';
import '../test_helpers.dart';

const String _appointmentId = '64b7f0c2a1b2c3d4e5f60720';
const String _doctorId = '64b7f0c2a1b2c3d4e5f60718';

ApiAppointmentService _createService({
  required Future<http.Response> Function(http.Request request) handler,
  FakeAuthService? authService,
  Future<void> Function()? onSessionExpired,
  String baseUrl = 'https://api.example.com',
  Duration timeout = const Duration(seconds: 5),
}) {
  final client = createTestApiClient(
    handler: handler,
    authService: authService,
    onSessionExpired: onSessionExpired,
    baseUrl: baseUrl,
    timeout: timeout,
  ).client;
  return ApiAppointmentService(client);
}

Matcher _appointmentError(AppointmentErrorCode code) {
  return isA<AppointmentException>().having(
    (AppointmentException error) => error.code,
    'code',
    code,
  );
}

void main() {
  group('listMyAppointments', () {
    test('GETs /appointments/me and parses the envelope', () async {
      late http.Request captured;
      final ApiAppointmentService service = _createService(
        handler: (http.Request request) async {
          captured = request;
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'appointments': <Object>[
              appointmentJson(),
              appointmentJson(
                id: '64b7f0c2a1b2c3d4e5f60722',
                status: 'cancelled',
                scheduledAt: '2026-12-29T11:15:00.000Z',
              ),
            ],
          }, 200);
        },
      );

      final List<Appointment> appointments = await service.listMyAppointments();

      expect(captured.method, 'GET');
      expect(
        captured.url.toString(),
        'https://api.example.com/appointments/me',
      );
      expect(captured.headers['accept'], 'application/json');
      expect(
        captured.headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(captured.headers.containsKey('content-type'), isFalse);
      expect(captured.body, isEmpty);

      expect(appointments, hasLength(2));
      expect(appointments[0].id, _appointmentId);
      expect(appointments[0].status, AppointmentStatus.booked);
      expect(appointments[1].status, AppointmentStatus.cancelled);
      expect(appointments[1].scheduledAt, DateTime.utc(2026, 12, 29, 11, 15));
    });

    test('accepts an empty appointment list', () async {
      final ApiAppointmentService service = _createService(
        handler: (http.Request request) async {
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'appointments': <Object>[],
          }, 200);
        },
      );

      expect(await service.listMyAppointments(), isEmpty);
    });

    test('maps malformed responses to invalidResponse', () async {
      final List<Future<http.Response> Function()> responses =
          <Future<http.Response> Function()>[
            () async => http.Response('not json', 200),
            () async => jsonResponse(<String, Object>{'status': 'error'}, 200),
            () async => jsonResponse(<String, Object>{'status': 'ok'}, 200),
            () async => jsonResponse(<String, Object>{
              'status': 'ok',
              'appointments': 'not-a-list',
            }, 200),
            () async => jsonResponse(<String, Object>{
              'status': 'ok',
              'appointments': <Object>['not-an-object'],
            }, 200),
            () async => jsonResponse(<String, Object>{
              'status': 'ok',
              'appointments': <Object>[
                <String, Object>{'id': 'missing-fields'},
              ],
            }, 200),
          ];

      for (final Future<http.Response> Function() response in responses) {
        final ApiAppointmentService service = _createService(
          handler: (http.Request request) => response(),
        );
        await expectLater(
          service.listMyAppointments(),
          throwsA(_appointmentError(AppointmentErrorCode.invalidResponse)),
        );
      }
    });
  });

  group('getAppointmentById', () {
    test('GETs /appointments/:id and parses details', () async {
      late http.Request captured;
      final ApiAppointmentService service = _createService(
        handler: (http.Request request) async {
          captured = request;
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'appointment': appointmentJson(status: 'completed'),
          }, 200);
        },
      );

      final Appointment appointment = await service.getAppointmentById(
        _appointmentId,
      );

      expect(captured.method, 'GET');
      expect(
        captured.url.toString(),
        'https://api.example.com/appointments/$_appointmentId',
      );
      expect(
        captured.headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(appointment.status, AppointmentStatus.completed);
    });

    test('encodes the appointment id in the path', () async {
      late http.Request captured;
      final ApiAppointmentService service = _createService(
        handler: (http.Request request) async {
          captured = request;
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'appointment': appointmentJson(),
          }, 200);
        },
      );

      await service.getAppointmentById('bad/id');

      expect(
        captured.url.toString(),
        'https://api.example.com/appointments/bad%2Fid',
      );
    });

    test('maps 404 to notFound and 400 to validation', () async {
      await expectLater(
        _createService(
          handler: (http.Request request) async =>
              jsonResponse(<String, Object>{
                'status': 'error',
                'message': 'Appointment not found',
              }, 404),
        ).getAppointmentById(_appointmentId),
        throwsA(_appointmentError(AppointmentErrorCode.notFound)),
      );

      await expectLater(
        _createService(
          handler: (http.Request request) async => jsonResponse(
            <String, Object>{'status': 'error', 'message': 'Invalid id.'},
            400,
          ),
        ).getAppointmentById('bad-id'),
        throwsA(_appointmentError(AppointmentErrorCode.validation)),
      );
    });
  });

  group('bookAppointment', () {
    test('POSTs only doctorId and UTC scheduledAt to /appointments', () async {
      late http.Request captured;
      final ApiAppointmentService service = _createService(
        handler: (http.Request request) async {
          captured = request;
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'message': 'Appointment booked',
            'appointment': appointmentJson(
              scheduledAt: '2026-12-28T10:00:00.000Z',
            ),
          }, 201);
        },
      );

      final Appointment appointment = await service.bookAppointment(
        doctorId: _doctorId,
        scheduledAt: DateTime.utc(2026, 12, 28, 10),
      );

      expect(captured.method, 'POST');
      expect(captured.url.toString(), 'https://api.example.com/appointments');
      expect(
        captured.headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(captured.headers['content-type'], 'application/json');
      expect(jsonDecode(captured.body), <String, Object>{
        'doctorId': _doctorId,
        'scheduledAt': '2026-12-28T10:00:00.000Z',
      });
      expect(appointment.id, _appointmentId);
      expect(appointment.status, AppointmentStatus.booked);
      expect(appointment.scheduledAt, DateTime.utc(2026, 12, 28, 10));
    });

    test(
      'converts a local scheduledAt to UTC ISO-8601 with timezone',
      () async {
        late http.Request captured;
        final ApiAppointmentService service = _createService(
          handler: (http.Request request) async {
            captured = request;
            return jsonResponse(<String, Object>{
              'status': 'ok',
              'appointment': appointmentJson(),
            }, 201);
          },
        );
        final DateTime local = DateTime(2026, 12, 28, 15, 30);

        await service.bookAppointment(doctorId: _doctorId, scheduledAt: local);

        final Map<String, dynamic> body =
            jsonDecode(captured.body) as Map<String, dynamic>;
        expect(body.keys.toSet(), <String>{'doctorId', 'scheduledAt'});
        expect(body['scheduledAt'], local.toUtc().toIso8601String());
        expect(body['scheduledAt'], endsWith('Z'));
      },
    );

    test('maps 409 conflict and 404 separately', () async {
      await expectLater(
        _createService(
          handler: (http.Request request) async =>
              jsonResponse(<String, Object>{
                'status': 'error',
                'message':
                    'The selected time slot is not available for this doctor.',
              }, 409),
        ).bookAppointment(
          doctorId: _doctorId,
          scheduledAt: DateTime.utc(2026, 12, 28, 10),
        ),
        throwsA(_appointmentError(AppointmentErrorCode.conflict)),
      );

      await expectLater(
        _createService(
          handler: (http.Request request) async => jsonResponse(
            <String, Object>{'status': 'error', 'message': 'Doctor not found'},
            404,
          ),
        ).bookAppointment(
          doctorId: _doctorId,
          scheduledAt: DateTime.utc(2026, 12, 28, 10),
        ),
        throwsA(_appointmentError(AppointmentErrorCode.notFound)),
      );
    });
  });

  group('cancelAppointment', () {
    test('PATCHes /appointments/:id/cancel with no body', () async {
      late http.Request captured;
      final ApiAppointmentService service = _createService(
        handler: (http.Request request) async {
          captured = request;
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'message': 'Appointment cancelled',
            'appointment': appointmentJson(
              status: 'cancelled',
              updatedAt: '2026-12-27T11:00:00.000Z',
            ),
          }, 200);
        },
      );

      final Appointment appointment = await service.cancelAppointment(
        _appointmentId,
      );

      expect(captured.method, 'PATCH');
      expect(
        captured.url.toString(),
        'https://api.example.com/appointments/$_appointmentId/cancel',
      );
      expect(
        captured.headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(captured.headers.containsKey('content-type'), isFalse);
      expect(captured.body, isEmpty);
      expect(appointment.status, AppointmentStatus.cancelled);
      expect(appointment.updatedAt, DateTime.utc(2026, 12, 27, 11));
    });

    test(
      'maps 409 to conflict, 403 to forbidden and 404 to notFound',
      () async {
        for (final (int status, AppointmentErrorCode code)
            in <(int, AppointmentErrorCode)>[
              (409, AppointmentErrorCode.conflict),
              (403, AppointmentErrorCode.forbidden),
              (404, AppointmentErrorCode.notFound),
              (400, AppointmentErrorCode.validation),
            ]) {
          await expectLater(
            _createService(
              handler: (http.Request request) async =>
                  jsonResponse(<String, Object>{'status': 'error'}, status),
            ).cancelAppointment(_appointmentId),
            throwsA(_appointmentError(code)),
          );
        }
      },
    );
  });

  group('Errors and authentication', () {
    test('maps HTTP and network failures to appointment error codes', () async {
      for (final (int status, AppointmentErrorCode code)
          in <(int, AppointmentErrorCode)>[
            (400, AppointmentErrorCode.validation),
            (403, AppointmentErrorCode.forbidden),
            (404, AppointmentErrorCode.notFound),
            (500, AppointmentErrorCode.server),
            (503, AppointmentErrorCode.server),
          ]) {
        await expectLater(
          _createService(
            handler: (http.Request request) async =>
                jsonResponse(<String, Object>{'status': 'error'}, status),
          ).listMyAppointments(),
          throwsA(_appointmentError(code)),
        );
      }

      await expectLater(
        _createService(
          handler: (http.Request request) async =>
              throw http.ClientException('offline'),
        ).listMyAppointments(),
        throwsA(_appointmentError(AppointmentErrorCode.network)),
      );

      await expectLater(
        _createService(
          timeout: const Duration(milliseconds: 10),
          handler: (http.Request request) async {
            await Future<void>.delayed(const Duration(milliseconds: 60));
            return jsonResponse(<String, Object>{
              'status': 'ok',
              'appointments': <Object>[],
            }, 200);
          },
        ).listMyAppointments(),
        throwsA(_appointmentError(AppointmentErrorCode.network)),
      );
    });

    test('maps missing API base URL to backendNotConfigured', () async {
      final ApiAppointmentService service = _createService(
        baseUrl: '',
        handler: (http.Request request) async {
          fail('No HTTP request should be sent without a configured base URL');
        },
      );

      await expectLater(
        service.listMyAppointments(),
        throwsA(_appointmentError(AppointmentErrorCode.backendNotConfigured)),
      );
    });

    test('refreshes token once after 401 and retries the request', () async {
      final FakeAuthService auth = FakeAuthService(currentUser: testPatient)
        ..forceRefreshedIdToken = 'refreshed-token';
      addTearDown(auth.dispose);
      final List<http.Request> requests = <http.Request>[];
      final ApiAppointmentService service = _createService(
        authService: auth,
        handler: (http.Request request) async {
          requests.add(request);
          if (requests.length == 1) {
            return jsonResponse(<String, Object>{'status': 'error'}, 401);
          }
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'appointments': <Object>[appointmentJson()],
          }, 200);
        },
      );

      final List<Appointment> appointments = await service.listMyAppointments();

      expect(appointments, hasLength(1));
      expect(requests, hasLength(2));
      expect(
        requests[0].headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(requests[1].headers['authorization'], 'Bearer refreshed-token');
      expect(auth.idTokenForceRefreshCalls, <bool>[false, true]);
    });

    test('persistent 401 expires the session and maps unauthorized', () async {
      final FakeAuthService auth = FakeAuthService(currentUser: testPatient)
        ..forceRefreshedIdToken = 'refreshed-token';
      addTearDown(auth.dispose);
      int expiredCalls = 0;
      final ApiAppointmentService service = _createService(
        authService: auth,
        onSessionExpired: () async {
          expiredCalls++;
        },
        handler: (http.Request request) async {
          return jsonResponse(<String, Object>{'status': 'error'}, 401);
        },
      );

      await expectLater(
        service.listMyAppointments(),
        throwsA(_appointmentError(AppointmentErrorCode.unauthorized)),
      );
      expect(expiredCalls, 1);
    });

    test(
      'Firebase token failure expires the session and maps unauthorized',
      () async {
        final FakeAuthService auth = FakeAuthService(currentUser: testPatient)
          ..idTokenError = const AuthException(AuthErrorCode.sessionExpired);
        addTearDown(auth.dispose);
        int expiredCalls = 0;
        final ApiAppointmentService service = _createService(
          authService: auth,
          onSessionExpired: () async {
            expiredCalls++;
          },
          handler: (http.Request request) async {
            fail('HTTP should not be called without a valid Firebase token');
          },
        );

        await expectLater(
          service.listMyAppointments(),
          throwsA(_appointmentError(AppointmentErrorCode.unauthorized)),
        );
        expect(expiredCalls, 1);
      },
    );
  });
}

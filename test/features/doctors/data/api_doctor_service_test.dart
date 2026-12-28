import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/doctors/data/api_doctor_service.dart';
import 'package:dharampal_care/features/doctors/domain/doctor.dart';
import 'package:dharampal_care/features/doctors/domain/doctor_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../test_helpers.dart';
import '../../auth/fakes.dart';

const String _doctorId = '64b7f0c2a1b2c3d4e5f60718';

ApiDoctorService _createService({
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
  return ApiDoctorService(client);
}

Matcher _doctorError(DoctorErrorCode code) {
  return isA<DoctorException>().having(
    (DoctorException error) => error.code,
    'code',
    code,
  );
}

void main() {
  group('listDoctors', () {
    test('GETs /doctors with Bearer token and parses doctor list', () async {
      late http.Request captured;
      final ApiDoctorService service = _createService(
        handler: (http.Request request) async {
          captured = request;
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'doctors': <Object>[
              doctorJson(),
              doctorJson(
                id: '64b7f0c2a1b2c3d4e5f60719',
                fullName: 'Dr. Priya Singh',
                specialization: 'Dermatology',
                consultationDurationMinutes: 15,
              ),
            ],
          }, 200);
        },
      );

      final List<Doctor> doctors = await service.listDoctors();

      expect(captured.method, 'GET');
      expect(captured.url.toString(), 'https://api.example.com/doctors');
      expect(captured.headers['accept'], 'application/json');
      expect(
        captured.headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(captured.headers.containsKey('content-type'), isFalse);

      expect(doctors, hasLength(2));
      expect(doctors[0].id, _doctorId);
      expect(doctors[0].fullName, 'Dr. Ramesh Kumar');
      expect(doctors[0].specialization, 'Cardiology');
      expect(doctors[0].consultationDurationMinutes, 20);
      expect(doctors[0].availabilityStatus, DoctorAvailabilityStatus.active);
      expect(doctors[1].fullName, 'Dr. Priya Singh');
      expect(doctors[1].specialization, 'Dermatology');
      expect(doctors[1].consultationDurationMinutes, 15);
    });

    test('accepts an empty doctor list', () async {
      final ApiDoctorService service = _createService(
        handler: (http.Request request) async {
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'doctors': <Object>[],
          }, 200);
        },
      );

      expect(await service.listDoctors(), isEmpty);
    });

    test('maps HTTP and network failures to doctor error codes', () async {
      await expectLater(
        _createService(
          handler: (http.Request request) async =>
              jsonResponse(<String, Object>{'status': 'error'}, 400),
        ).listDoctors(),
        throwsA(_doctorError(DoctorErrorCode.validation)),
      );

      await expectLater(
        _createService(
          handler: (http.Request request) async =>
              jsonResponse(<String, Object>{'status': 'error'}, 503),
        ).listDoctors(),
        throwsA(_doctorError(DoctorErrorCode.server)),
      );

      await expectLater(
        _createService(
          handler: (http.Request request) async =>
              throw http.ClientException('offline'),
        ).listDoctors(),
        throwsA(_doctorError(DoctorErrorCode.network)),
      );

      await expectLater(
        _createService(
          timeout: const Duration(milliseconds: 10),
          handler: (http.Request request) async {
            await Future<void>.delayed(const Duration(milliseconds: 60));
            return jsonResponse(<String, Object>{
              'status': 'ok',
              'doctors': <Object>[],
            }, 200);
          },
        ).listDoctors(),
        throwsA(_doctorError(DoctorErrorCode.network)),
      );
    });

    test('maps missing API base URL to backendNotConfigured', () async {
      final ApiDoctorService service = _createService(
        baseUrl: '',
        handler: (http.Request request) async {
          fail('No HTTP request should be sent without a configured base URL');
        },
      );

      await expectLater(
        service.listDoctors(),
        throwsA(_doctorError(DoctorErrorCode.backendNotConfigured)),
      );
    });

    test(
      'maps malformed list envelopes and fields to invalidResponse',
      () async {
        final List<Future<http.Response> Function()> responses =
            <Future<http.Response> Function()>[
              () async => http.Response('not json', 200),
              () async =>
                  jsonResponse(<String, Object>{'status': 'error'}, 200),
              () async => jsonResponse(<String, Object>{'status': 'ok'}, 200),
              () async => jsonResponse(<String, Object>{
                'status': 'ok',
                'doctors': 'not-a-list',
              }, 200),
              () async => jsonResponse(<String, Object>{
                'status': 'ok',
                'doctors': <Object>['not-an-object'],
              }, 200),
              () async => jsonResponse(<String, Object>{
                'status': 'ok',
                'doctors': <Object>[
                  <String, Object>{'id': 'missing-fields'},
                ],
              }, 200),
            ];

        for (final Future<http.Response> Function() response in responses) {
          final ApiDoctorService service = _createService(
            handler: (http.Request request) => response(),
          );
          await expectLater(
            service.listDoctors(),
            throwsA(_doctorError(DoctorErrorCode.invalidResponse)),
          );
        }
      },
    );

    test('refreshes token once after 401 and retries the request', () async {
      final FakeAuthService auth = FakeAuthService(currentUser: testPatient)
        ..forceRefreshedIdToken = 'refreshed-token';
      addTearDown(auth.dispose);
      final List<http.Request> requests = <http.Request>[];
      final ApiDoctorService service = _createService(
        authService: auth,
        handler: (http.Request request) async {
          requests.add(request);
          if (requests.length == 1) {
            return jsonResponse(<String, Object>{'status': 'error'}, 401);
          }
          return jsonResponse(<String, Object>{
            'status': 'ok',
            'doctors': <Object>[doctorJson()],
          }, 200);
        },
      );

      final List<Doctor> doctors = await service.listDoctors();

      expect(doctors.single.fullName, 'Dr. Ramesh Kumar');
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
      final ApiDoctorService service = _createService(
        authService: auth,
        onSessionExpired: () async {
          expiredCalls++;
        },
        handler: (http.Request request) async {
          return jsonResponse(<String, Object>{'status': 'error'}, 401);
        },
      );

      await expectLater(
        service.listDoctors(),
        throwsA(_doctorError(DoctorErrorCode.unauthorized)),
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
        final ApiDoctorService service = _createService(
          authService: auth,
          onSessionExpired: () async {
            expiredCalls++;
          },
          handler: (http.Request request) async {
            fail('HTTP should not be called without a valid Firebase token');
          },
        );

        await expectLater(
          service.listDoctors(),
          throwsA(_doctorError(DoctorErrorCode.unauthorized)),
        );
        expect(expiredCalls, 1);
      },
    );
  });

  group('getDoctorById', () {
    test(
      'GETs /doctors/:id with Bearer token and parses doctor details',
      () async {
        late http.Request captured;
        final ApiDoctorService service = _createService(
          handler: (http.Request request) async {
            captured = request;
            return jsonResponse(<String, Object>{
              'status': 'ok',
              'doctor': doctorJson(
                fullName: 'Dr. Priya Singh',
                specialization: 'Dermatology',
                consultationDurationMinutes: 15,
              ),
            }, 200);
          },
        );

        final Doctor doctor = await service.getDoctorById(_doctorId);

        expect(captured.method, 'GET');
        expect(
          captured.url.toString(),
          'https://api.example.com/doctors/$_doctorId',
        );
        expect(
          captured.headers['authorization'],
          'Bearer fake-firebase-id-token',
        );
        expect(doctor.id, _doctorId);
        expect(doctor.fullName, 'Dr. Priya Singh');
        expect(doctor.specialization, 'Dermatology');
        expect(doctor.consultationDurationMinutes, 15);
      },
    );

    test('maps 404 to notFound for missing doctors', () async {
      final ApiDoctorService service = _createService(
        handler: (http.Request request) async {
          return jsonResponse(<String, Object>{
            'status': 'error',
            'message': 'Doctor not found',
          }, 404);
        },
      );

      await expectLater(
        service.getDoctorById(_doctorId),
        throwsA(_doctorError(DoctorErrorCode.notFound)),
      );
    });

    test(
      'maps malformed detail envelopes and fields to invalidResponse',
      () async {
        final List<Future<http.Response> Function()> responses =
            <Future<http.Response> Function()>[
              () async => http.Response('not json', 200),
              () async =>
                  jsonResponse(<String, Object>{'status': 'error'}, 200),
              () async => jsonResponse(<String, Object>{'status': 'ok'}, 200),
              () async => jsonResponse(<String, Object>{
                'status': 'ok',
                'doctor': <String, Object>{'id': 'missing-fields'},
              }, 200),
            ];

        for (final Future<http.Response> Function() response in responses) {
          final ApiDoctorService service = _createService(
            handler: (http.Request request) => response(),
          );
          await expectLater(
            service.getDoctorById(_doctorId),
            throwsA(_doctorError(DoctorErrorCode.invalidResponse)),
          );
        }
      },
    );
  });
}

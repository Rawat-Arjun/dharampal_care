import 'dart:convert';

import 'package:dharampal_care/core/config/app_config.dart';
import 'package:dharampal_care/core/network/api_client.dart';
import 'package:dharampal_care/core/network/auth_token_provider.dart';
import 'package:dharampal_care/features/auth/data/api_patient_profile_service.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile.dart';
import 'package:dharampal_care/features/auth/domain/patient_profile_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../fakes.dart';

const AuthUser _patient = AuthUser(
  uid: 'firebase-user-1',
  email: 'anita@example.com',
  providerIds: <String>{'password'},
);

Map<String, dynamic> _patientJson({
  String fullName = 'Anita Sharma',
  String dateOfBirth = '1990-01-15',
  String gender = 'female',
  bool includeEmail = true,
  bool includePhone = true,
}) {
  return <String, dynamic>{
    'id': '65f1a2b3c4d5e6f7a8b9c0d1',
    'firebaseUid': 'firebase-user-1',
    'fullName': fullName,
    'dateOfBirth': dateOfBirth,
    'gender': gender,
    if (includeEmail) 'email': 'anita@example.com',
    if (includePhone) 'phoneNumber': '+919876543210',
    'createdAt': '2024-01-02T03:04:05.000Z',
    'updatedAt': '2024-02-03T04:05:06.000Z',
  };
}

http.Response _jsonResponse(Object body, int statusCode) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    headers: <String, String>{'content-type': 'application/json'},
  );
}

ApiPatientProfileService _createService({
  required Future<http.Response> Function(http.Request request) handler,
  FakeAuthService? authService,
  Future<void> Function()? onSessionExpired,
  String baseUrl = 'https://api.example.com',
  Duration timeout = const Duration(seconds: 5),
}) {
  final FakeAuthService auth =
      authService ?? FakeAuthService(currentUser: _patient);
  if (authService == null) {
    addTearDown(auth.dispose);
  }
  final ApiClient client = ApiClient(
    config: AppConfig(apiBaseUrl: baseUrl),
    tokenProvider: AuthTokenProvider(auth),
    onSessionExpired: onSessionExpired ?? () async {},
    httpClient: MockClient(handler),
    timeout: timeout,
  );
  return ApiPatientProfileService(client);
}

Matcher _profileError(PatientProfileErrorCode code) {
  return isA<PatientProfileException>().having(
    (PatientProfileException error) => error.code,
    'code',
    code,
  );
}

void main() {
  group('getProfile', () {
    test('GETs /patients/me with Bearer token and parses profile', () async {
      late http.Request captured;
      final ApiPatientProfileService service = _createService(
        handler: (http.Request request) async {
          captured = request;
          return _jsonResponse(<String, Object>{
            'status': 'ok',
            'patient': _patientJson(),
          }, 200);
        },
      );

      final PatientProfile profile = await service.getProfile();

      expect(captured.method, 'GET');
      expect(captured.url.toString(), 'https://api.example.com/patients/me');
      expect(captured.headers['accept'], 'application/json');
      expect(
        captured.headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(captured.headers.containsKey('content-type'), isFalse);

      expect(profile.id, '65f1a2b3c4d5e6f7a8b9c0d1');
      expect(profile.firebaseUid, 'firebase-user-1');
      expect(profile.fullName, 'Anita Sharma');
      expect(profile.dateOfBirth, DateTime.utc(1990, 1, 15));
      expect(profile.gender, PatientGender.female);
      expect(profile.email, 'anita@example.com');
      expect(profile.phoneNumber, '+919876543210');
    });

    test('accepts a profile without optional contact fields', () async {
      final ApiPatientProfileService service = _createService(
        handler: (http.Request request) async {
          return _jsonResponse(<String, Object>{
            'status': 'ok',
            'patient': _patientJson(includeEmail: false, includePhone: false),
          }, 200);
        },
      );

      final PatientProfile profile = await service.getProfile();

      expect(profile.email, isNull);
      expect(profile.phoneNumber, isNull);
    });

    test(
      'maps 404 to notFound so the app can start profile creation',
      () async {
        final ApiPatientProfileService service = _createService(
          handler: (http.Request request) async {
            return _jsonResponse(<String, Object>{
              'status': 'error',
              'message': 'Patient profile not found',
            }, 404);
          },
        );

        await expectLater(
          service.getProfile(),
          throwsA(_profileError(PatientProfileErrorCode.notFound)),
        );
      },
    );

    test('maps validation, server and network failures', () async {
      await expectLater(
        _createService(
          handler: (http.Request request) async =>
              _jsonResponse(<String, Object>{'status': 'error'}, 400),
        ).getProfile(),
        throwsA(_profileError(PatientProfileErrorCode.validation)),
      );

      await expectLater(
        _createService(
          handler: (http.Request request) async =>
              _jsonResponse(<String, Object>{'status': 'error'}, 503),
        ).getProfile(),
        throwsA(_profileError(PatientProfileErrorCode.server)),
      );

      await expectLater(
        _createService(
          handler: (http.Request request) async =>
              throw http.ClientException('offline'),
        ).getProfile(),
        throwsA(_profileError(PatientProfileErrorCode.network)),
      );

      await expectLater(
        _createService(
          timeout: const Duration(milliseconds: 10),
          handler: (http.Request request) async {
            await Future<void>.delayed(const Duration(milliseconds: 60));
            return _jsonResponse(<String, Object>{}, 200);
          },
        ).getProfile(),
        throwsA(_profileError(PatientProfileErrorCode.network)),
      );
    });

    test('maps missing API base URL to backendNotConfigured', () async {
      final ApiPatientProfileService service = _createService(
        baseUrl: '',
        handler: (http.Request request) async {
          fail('No HTTP request should be sent without a configured base URL');
        },
      );

      await expectLater(
        service.getProfile(),
        throwsA(_profileError(PatientProfileErrorCode.backendNotConfigured)),
      );
    });

    test(
      'maps malformed response envelopes and fields to invalidResponse',
      () async {
        final List<Future<http.Response> Function()> responses =
            <Future<http.Response> Function()>[
              () async => http.Response('not json', 200),
              () async =>
                  _jsonResponse(<String, Object>{'status': 'error'}, 200),
              () async => _jsonResponse(<String, Object>{'status': 'ok'}, 200),
              () async => _jsonResponse(<String, Object>{
                'status': 'ok',
                'patient': _patientJson(gender: 'invalid'),
              }, 200),
              () async => _jsonResponse(<String, Object>{
                'status': 'ok',
                'patient': _patientJson(dateOfBirth: '1990-02-30'),
              }, 200),
              () async => _jsonResponse(<String, Object>{
                'status': 'ok',
                'patient': <String, Object>{'id': 'only-id'},
              }, 200),
            ];

        for (final Future<http.Response> Function() response in responses) {
          final ApiPatientProfileService service = _createService(
            handler: (http.Request request) => response(),
          );
          await expectLater(
            service.getProfile(),
            throwsA(_profileError(PatientProfileErrorCode.invalidResponse)),
          );
        }
      },
    );

    test('refreshes token once after 401 and retries the request', () async {
      final FakeAuthService auth = FakeAuthService(currentUser: _patient)
        ..forceRefreshedIdToken = 'refreshed-token';
      addTearDown(auth.dispose);
      final List<http.Request> requests = <http.Request>[];
      final ApiPatientProfileService service = _createService(
        authService: auth,
        handler: (http.Request request) async {
          requests.add(request);
          if (requests.length == 1) {
            return _jsonResponse(<String, Object>{'status': 'error'}, 401);
          }
          return _jsonResponse(<String, Object>{
            'status': 'ok',
            'patient': _patientJson(),
          }, 200);
        },
      );

      final PatientProfile profile = await service.getProfile();

      expect(profile.fullName, 'Anita Sharma');
      expect(requests, hasLength(2));
      expect(
        requests[0].headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(requests[1].headers['authorization'], 'Bearer refreshed-token');
      expect(auth.idTokenForceRefreshCalls, <bool>[false, true]);
    });

    test('persistent 401 expires the session and maps unauthorized', () async {
      final FakeAuthService auth = FakeAuthService(currentUser: _patient)
        ..forceRefreshedIdToken = 'refreshed-token';
      addTearDown(auth.dispose);
      int expiredCalls = 0;
      final ApiPatientProfileService service = _createService(
        authService: auth,
        onSessionExpired: () async {
          expiredCalls++;
        },
        handler: (http.Request request) async {
          return _jsonResponse(<String, Object>{'status': 'error'}, 401);
        },
      );

      await expectLater(
        service.getProfile(),
        throwsA(_profileError(PatientProfileErrorCode.unauthorized)),
      );
      expect(expiredCalls, 1);
    });

    test(
      'Firebase token failure expires the session and maps unauthorized',
      () async {
        final FakeAuthService auth = FakeAuthService(currentUser: _patient)
          ..idTokenError = const AuthException(AuthErrorCode.sessionExpired);
        addTearDown(auth.dispose);
        int expiredCalls = 0;
        final ApiPatientProfileService service = _createService(
          authService: auth,
          onSessionExpired: () async {
            expiredCalls++;
          },
          handler: (http.Request request) async {
            fail('HTTP should not be called without a valid Firebase token');
          },
        );

        await expectLater(
          service.getProfile(),
          throwsA(_profileError(PatientProfileErrorCode.unauthorized)),
        );
        expect(expiredCalls, 1);
      },
    );
  });

  group('createProfile', () {
    test('POSTs only allowed fields and parses the created profile', () async {
      late http.Request captured;
      final ApiPatientProfileService service = _createService(
        handler: (http.Request request) async {
          captured = request;
          return _jsonResponse(<String, Object>{
            'status': 'ok',
            'message': 'Patient profile created',
            'patient': _patientJson(
              fullName: 'Ravi Kumar',
              dateOfBirth: '1985-03-07',
              gender: 'male',
            ),
          }, 201);
        },
      );

      final PatientProfile profile = await service.createProfile(
        fullName: '  Ravi Kumar  ',
        dateOfBirth: DateTime.utc(1985, 3, 7),
        gender: PatientGender.male,
      );

      expect(captured.method, 'POST');
      expect(captured.url.toString(), 'https://api.example.com/patients/me');
      expect(captured.headers['content-type'], 'application/json');
      expect(
        captured.headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      final Map<String, dynamic> body =
          jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body, <String, dynamic>{
        'fullName': 'Ravi Kumar',
        'dateOfBirth': '1985-03-07',
        'gender': 'male',
      });
      expect(body.keys.toSet(), <String>{'fullName', 'dateOfBirth', 'gender'});

      expect(profile.fullName, 'Ravi Kumar');
      expect(profile.dateOfBirth, DateTime.utc(1985, 3, 7));
      expect(profile.gender, PatientGender.male);
    });

    test('pads single-digit month and day in dateOfBirth body', () async {
      late Map<String, dynamic> capturedBody;
      final ApiPatientProfileService service = _createService(
        handler: (http.Request request) async {
          capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
          return _jsonResponse(<String, Object>{
            'status': 'ok',
            'patient': _patientJson(dateOfBirth: '1990-01-05'),
          }, 201);
        },
      );

      await service.createProfile(
        fullName: 'Anita Sharma',
        dateOfBirth: DateTime.utc(1990, 1, 5),
        gender: PatientGender.female,
      );

      expect(capturedBody['dateOfBirth'], '1990-01-05');
    });

    test('409 conflict reloads the existing profile', () async {
      final List<http.Request> requests = <http.Request>[];
      final ApiPatientProfileService service = _createService(
        handler: (http.Request request) async {
          requests.add(request);
          if (request.method == 'POST') {
            return _jsonResponse(<String, Object>{
              'status': 'error',
              'message': 'Patient profile already exists',
            }, 409);
          }
          return _jsonResponse(<String, Object>{
            'status': 'ok',
            'patient': _patientJson(fullName: 'Existing Patient'),
          }, 200);
        },
      );

      final PatientProfile profile = await service.createProfile(
        fullName: 'Anita Sharma',
        dateOfBirth: DateTime.utc(1990, 1, 15),
        gender: PatientGender.female,
      );

      expect(
        requests.map((http.Request request) => request.method).toList(),
        <String>['POST', 'GET'],
      );
      expect(profile.fullName, 'Existing Patient');
    });

    test('maps create validation errors and unauthorized responses', () async {
      await expectLater(
        _createService(
          handler: (http.Request request) async =>
              _jsonResponse(<String, Object>{
                'status': 'error',
                'message': 'fullName must be between 2 and 100 characters.',
              }, 400),
        ).createProfile(
          fullName: 'A',
          dateOfBirth: DateTime.utc(1990, 1, 15),
          gender: PatientGender.female,
        ),
        throwsA(_profileError(PatientProfileErrorCode.validation)),
      );

      final FakeAuthService auth = FakeAuthService(currentUser: _patient);
      addTearDown(auth.dispose);
      final ApiPatientProfileService unauthorizedService = _createService(
        authService: auth,
        handler: (http.Request request) async =>
            _jsonResponse(<String, Object>{'status': 'error'}, 401),
      );
      await expectLater(
        unauthorizedService.createProfile(
          fullName: 'Anita Sharma',
          dateOfBirth: DateTime.utc(1990, 1, 15),
          gender: PatientGender.female,
        ),
        throwsA(_profileError(PatientProfileErrorCode.unauthorized)),
      );
    });

    test('maps unexpected create payload to invalidResponse', () async {
      final ApiPatientProfileService service = _createService(
        handler: (http.Request request) async {
          return _jsonResponse(<String, Object>{
            'status': 'ok',
            'patient': <String, Object>{'id': 'missing-fields'},
          }, 201);
        },
      );

      await expectLater(
        service.createProfile(
          fullName: 'Anita Sharma',
          dateOfBirth: DateTime.utc(1990, 1, 15),
          gender: PatientGender.female,
        ),
        throwsA(_profileError(PatientProfileErrorCode.invalidResponse)),
      );
    });
  });
}

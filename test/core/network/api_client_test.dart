import 'dart:async';
import 'dart:convert';

import 'package:dharampal_care/core/config/app_config.dart';
import 'package:dharampal_care/core/network/api_client.dart';
import 'package:dharampal_care/core/network/api_exception.dart';
import 'package:dharampal_care/core/network/auth_token_provider.dart';
import 'package:dharampal_care/features/auth/application/auth_controller.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../features/auth/fakes.dart';

const AuthUser _patient = AuthUser(
  uid: 'patient-1',
  email: 'anita@example.com',
  providerIds: <String>{'password'},
);

ApiClient _createClient({
  required Future<http.Response> Function(http.Request request) handler,
  FakeAuthService? authService,
  Future<void> Function()? onSessionExpired,
  String baseUrl = 'https://api.example.com/',
  Duration timeout = const Duration(seconds: 5),
}) {
  final FakeAuthService auth =
      authService ?? FakeAuthService(currentUser: _patient);
  if (authService == null) {
    addTearDown(auth.dispose);
  }
  return ApiClient(
    config: AppConfig(apiBaseUrl: baseUrl),
    tokenProvider: AuthTokenProvider(auth),
    onSessionExpired: onSessionExpired ?? () async {},
    httpClient: MockClient(handler),
    timeout: timeout,
  );
}

Matcher _apiError(ApiErrorCode code, {int? statusCode}) {
  return isA<ApiException>()
      .having((ApiException error) => error.code, 'code', code)
      .having(
        (ApiException error) => error.statusCode,
        'statusCode',
        statusCode,
      );
}

void main() {
  group('Requests and headers', () {
    test(
      'GET injects Bearer token, Accept header and query parameters',
      () async {
        late http.Request captured;
        final ApiClient client = _createClient(
          handler: (http.Request request) async {
            captured = request;
            return http.Response(
              jsonEncode(<String, Object>{'ok': true}),
              200,
              headers: <String, String>{'content-type': 'application/json'},
            );
          },
        );

        final Object? result = await client.get(
          '/doctors',
          queryParameters: <String, String>{'limit': '10'},
        );

        expect(result, <String, Object>{'ok': true});
        expect(captured.method, 'GET');
        expect(
          captured.url.toString(),
          'https://api.example.com/doctors?limit=10',
        );
        expect(captured.headers['accept'], 'application/json');
        expect(
          captured.headers['authorization'],
          'Bearer fake-firebase-id-token',
        );
        expect(captured.headers.containsKey('content-type'), isFalse);
      },
    );

    test(
      'POST, PATCH and DELETE send JSON bodies and decode responses',
      () async {
        final List<http.Request> requests = <http.Request>[];
        final ApiClient client = _createClient(
          handler: (http.Request request) async {
            requests.add(request);
            if (request.method == 'DELETE') {
              return http.Response('', 204);
            }
            return http.Response(
              jsonEncode(<String, Object>{
                'method': request.method,
                'body': jsonDecode(request.body),
              }),
              200,
            );
          },
        );

        expect(
          await client.post('/appointments', body: <String, Object>{'a': 1}),
          <String, Object>{
            'method': 'POST',
            'body': <String, Object>{'a': 1},
          },
        );
        expect(
          await client.patch('/patients/me', body: <String, Object>{'b': 2}),
          <String, Object>{
            'method': 'PATCH',
            'body': <String, Object>{'b': 2},
          },
        );
        expect(
          await client.delete(
            '/notifications/devices',
            body: <String, Object>{'token': 'abc'},
          ),
          isNull,
        );

        expect(
          requests.map((http.Request request) => request.method).toList(),
          <String>['POST', 'PATCH', 'DELETE'],
        );
        for (final http.Request request in requests) {
          expect(
            request.headers['authorization'],
            'Bearer fake-firebase-id-token',
          );
          expect(request.headers['accept'], 'application/json');
          expect(request.headers['content-type'], 'application/json');
        }
        expect(jsonDecode(requests[0].body), <String, Object>{'a': 1});
        expect(jsonDecode(requests[1].body), <String, Object>{'b': 2});
        expect(jsonDecode(requests[2].body), <String, Object>{'token': 'abc'});
      },
    );

    test('empty success bodies decode to null', () async {
      final ApiClient client = _createClient(
        handler: (http.Request request) async => http.Response('', 204),
      );

      expect(await client.delete('/notifications/devices'), isNull);
    });

    test('preserves UTF-8 response bodies without a charset header', () async {
      final ApiClient client = _createClient(
        handler: (http.Request request) async => http.Response.bytes(
          utf8.encode(jsonEncode(<String, String>{'name': 'अनीता'})),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        ),
      );

      expect(await client.get('/patients/me'), <String, String>{
        'name': 'अनीता',
      });
    });

    test('fails fast when API_BASE_URL is not configured', () async {
      int expiredCalls = 0;
      final ApiClient client = _createClient(
        baseUrl: '',
        handler: (http.Request request) async {
          fail('HTTP should not be called without a configured base URL');
        },
        onSessionExpired: () async {
          expiredCalls++;
        },
      );

      await expectLater(
        client.get('/doctors'),
        throwsA(_apiError(ApiErrorCode.configuration)),
      );
      expect(expiredCalls, 0);
    });
  });

  group('HTTP and parsing errors', () {
    final Map<int, ApiErrorCode> statusCases = <int, ApiErrorCode>{
      400: ApiErrorCode.validation,
      409: ApiErrorCode.validation,
      422: ApiErrorCode.validation,
      403: ApiErrorCode.forbidden,
      404: ApiErrorCode.notFound,
      429: ApiErrorCode.server,
      500: ApiErrorCode.server,
      503: ApiErrorCode.server,
      418: ApiErrorCode.unknown,
    };

    for (final MapEntry<int, ApiErrorCode> entry in statusCases.entries) {
      test('maps HTTP ${entry.key} to ${entry.value.name}', () async {
        int expiredCalls = 0;
        final ApiClient client = _createClient(
          handler: (http.Request request) async =>
              http.Response('{"error":"failure"}', entry.key),
          onSessionExpired: () async {
            expiredCalls++;
          },
        );

        await expectLater(
          client.get('/resource'),
          throwsA(_apiError(entry.value, statusCode: entry.key)),
        );
        expect(expiredCalls, 0);
      });
    }

    test('maps malformed JSON to invalidResponse', () async {
      final ApiClient client = _createClient(
        handler: (http.Request request) async => http.Response('not-json', 200),
      );

      await expectLater(
        client.get('/resource'),
        throwsA(_apiError(ApiErrorCode.invalidResponse, statusCode: 200)),
      );
    });

    test('maps invalid UTF-8 to invalidResponse', () async {
      final ApiClient client = _createClient(
        handler: (http.Request request) async =>
            http.Response.bytes(<int>[0xff, 0xfe], 200),
      );

      await expectLater(
        client.get('/resource'),
        throwsA(_apiError(ApiErrorCode.invalidResponse, statusCode: 200)),
      );
    });

    test('maps client transport errors to network', () async {
      final ApiClient client = _createClient(
        handler: (http.Request request) async {
          throw http.ClientException('connection failed');
        },
      );

      await expectLater(
        client.get('/resource'),
        throwsA(_apiError(ApiErrorCode.network)),
      );
    });

    test('maps slow responses to timeout', () async {
      final Completer<http.Response> response = Completer<http.Response>();
      final ApiClient client = _createClient(
        timeout: const Duration(milliseconds: 20),
        handler: (http.Request request) => response.future,
      );

      await expectLater(
        client.get('/resource'),
        throwsA(_apiError(ApiErrorCode.timeout)),
      );
      response.complete(http.Response('', 200));
    });
  });

  group('Token refresh and session expiry', () {
    test('401 force-refreshes token and retries the request once', () async {
      final FakeAuthService auth = FakeAuthService(currentUser: _patient)
        ..forceRefreshedIdToken = 'refreshed-token';
      addTearDown(auth.dispose);
      final List<http.Request> requests = <http.Request>[];
      int expiredCalls = 0;
      final ApiClient client = _createClient(
        authService: auth,
        onSessionExpired: () async {
          expiredCalls++;
        },
        handler: (http.Request request) async {
          requests.add(request);
          if (requests.length == 1) {
            return http.Response('{"error":"unauthorized"}', 401);
          }
          return http.Response(jsonEncode(<String, Object>{'ok': true}), 200);
        },
      );

      expect(await client.get('/doctors'), <String, Object>{'ok': true});
      expect(requests, hasLength(2));
      expect(
        requests[0].headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(requests[1].headers['authorization'], 'Bearer refreshed-token');
      expect(auth.idTokenForceRefreshCalls, <bool>[false, true]);
      expect(expiredCalls, 0);
    });

    test(
      'persistent 401 expires the session and stops after one retry',
      () async {
        final FakeAuthService auth = FakeAuthService(currentUser: _patient)
          ..forceRefreshedIdToken = 'refreshed-token';
        addTearDown(auth.dispose);
        final List<http.Request> requests = <http.Request>[];
        int expiredCalls = 0;
        final ApiClient client = _createClient(
          authService: auth,
          onSessionExpired: () async {
            expiredCalls++;
          },
          handler: (http.Request request) async {
            requests.add(request);
            return http.Response('{"error":"unauthorized"}', 401);
          },
        );

        await expectLater(
          client.get('/doctors'),
          throwsA(_apiError(ApiErrorCode.unauthorized, statusCode: 401)),
        );
        expect(requests, hasLength(2));
        expect(auth.idTokenForceRefreshCalls, <bool>[false, true]);
        expect(expiredCalls, 1);
      },
    );

    test('403 is not retried and does not expire the session', () async {
      final FakeAuthService auth = FakeAuthService(currentUser: _patient);
      addTearDown(auth.dispose);
      int requestCount = 0;
      int expiredCalls = 0;
      final ApiClient client = _createClient(
        authService: auth,
        onSessionExpired: () async {
          expiredCalls++;
        },
        handler: (http.Request request) async {
          requestCount++;
          return http.Response('{"error":"forbidden"}', 403);
        },
      );

      await expectLater(
        client.get('/doctors'),
        throwsA(_apiError(ApiErrorCode.forbidden, statusCode: 403)),
      );
      expect(requestCount, 1);
      expect(auth.idTokenForceRefreshCalls, <bool>[false]);
      expect(expiredCalls, 0);
    });

    test(
      'refresh network failure surfaces network error without expiry',
      () async {
        final FakeAuthService auth = FakeAuthService(currentUser: _patient);
        addTearDown(auth.dispose);
        int requestCount = 0;
        int expiredCalls = 0;
        final ApiClient client = _createClient(
          authService: auth,
          onSessionExpired: () async {
            expiredCalls++;
          },
          handler: (http.Request request) async {
            requestCount++;
            auth.idTokenError = const AuthException(AuthErrorCode.network);
            return http.Response('{"error":"unauthorized"}', 401);
          },
        );

        await expectLater(
          client.get('/doctors'),
          throwsA(_apiError(ApiErrorCode.network)),
        );
        expect(requestCount, 1);
        expect(auth.idTokenForceRefreshCalls, <bool>[false, true]);
        expect(expiredCalls, 0);
      },
    );

    test(
      'missing Firebase token expires the session without sending a request',
      () async {
        final FakeAuthService auth = FakeAuthService();
        addTearDown(auth.dispose);
        int expiredCalls = 0;
        final ApiClient client = _createClient(
          authService: auth,
          onSessionExpired: () async {
            expiredCalls++;
          },
          handler: (http.Request request) async {
            fail('HTTP should not be called without a Firebase token');
          },
        );

        await expectLater(
          client.get('/doctors'),
          throwsA(_apiError(ApiErrorCode.unauthorized)),
        );
        expect(expiredCalls, 1);
      },
    );

    test('persistent 401 safely expires the AuthController session', () async {
      final FakeAuthService auth = FakeAuthService(currentUser: _patient)
        ..forceRefreshedIdToken = 'refreshed-token';
      final FakePatientProfileService profiles = FakePatientProfileService();
      final AuthController controller = AuthController(
        authService: auth,
        patientProfileService: profiles,
      );
      addTearDown(() async {
        controller.dispose();
        await auth.dispose();
      });
      await controller.initialize();
      expect(controller.status, AuthStatus.authenticated);

      final List<http.Request> requests = <http.Request>[];
      final ApiClient client = ApiClient(
        config: AppConfig(apiBaseUrl: 'https://api.example.com'),
        tokenProvider: AuthTokenProvider(auth),
        onSessionExpired: controller.expireSession,
        httpClient: MockClient((http.Request request) async {
          requests.add(request);
          return http.Response('{"error":"unauthorized"}', 401);
        }),
      );

      await expectLater(
        client.get('/patients/me'),
        throwsA(_apiError(ApiErrorCode.unauthorized, statusCode: 401)),
      );

      expect(requests, hasLength(2));
      expect(
        requests[0].headers['authorization'],
        'Bearer fake-firebase-id-token',
      );
      expect(requests[1].headers['authorization'], 'Bearer refreshed-token');
      expect(controller.status, AuthStatus.unauthenticated);
      expect(controller.user, isNull);
      expect(controller.profile, isNull);
      expect(controller.isAuthenticated, isFalse);
      expect(controller.sessionNotice, SessionNotice.sessionExpired);
      expect(auth.currentUser, isNull);
      expect(
        auth.calls.where((String call) => call == 'signOut'),
        hasLength(1),
      );
    });
  });
}

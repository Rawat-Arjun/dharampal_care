import 'dart:convert';

import 'package:dharampal_care/core/config/app_config.dart';
import 'package:dharampal_care/core/network/api_client.dart';
import 'package:dharampal_care/core/network/auth_token_provider.dart';
import 'package:dharampal_care/features/auth/domain/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../auth/fakes.dart';

const AuthUser testPatient = AuthUser(
  uid: 'patient-1',
  email: 'anita@example.com',
  providerIds: <String>{'password'},
);

Map<String, dynamic> doctorJson({
  String id = '64b7f0c2a1b2c3d4e5f60718',
  String fullName = 'Dr. Ramesh Kumar',
  String specialization = 'Cardiology',
  int consultationDurationMinutes = 20,
  String availabilityStatus = 'active',
  String createdAt = '2026-12-27T10:00:00.000Z',
  String updatedAt = '2026-12-27T10:00:00.000Z',
}) {
  return <String, dynamic>{
    'id': id,
    'fullName': fullName,
    'specialization': specialization,
    'consultationDurationMinutes': consultationDurationMinutes,
    'availabilityStatus': availabilityStatus,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}

http.Response jsonResponse(Object body, int statusCode) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    headers: <String, String>{'content-type': 'application/json'},
  );
}

({ApiClient client, FakeAuthService auth}) createTestApiClient({
  required Future<http.Response> Function(http.Request request) handler,
  FakeAuthService? authService,
  Future<void> Function()? onSessionExpired,
  String baseUrl = 'https://api.example.com',
  Duration timeout = const Duration(seconds: 5),
}) {
  final FakeAuthService auth =
      authService ?? FakeAuthService(currentUser: testPatient);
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
  return (client: client, auth: auth);
}

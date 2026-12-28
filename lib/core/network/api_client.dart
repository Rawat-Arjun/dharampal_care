// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:convert';

import 'package:dharampal_care/core/config/app_config.dart';
import 'package:dharampal_care/core/network/api_exception.dart';
import 'package:dharampal_care/core/network/auth_token_provider.dart';
import 'package:dharampal_care/features/auth/domain/auth_error.dart';
import 'package:http/http.dart' as http;

/// Shared JSON HTTP client for authenticated Dharampal Hospital backend calls.
///
/// Every request carries the current Firebase ID token as a Bearer token. A
/// single HTTP 401 triggers one forced token refresh and one retry. If the
/// retry is still unauthorized, [onSessionExpired] is called before throwing
/// [ApiErrorCode.unauthorized], so the session layer can clear the patient
/// session and return to onboarding.
class ApiClient {
  ApiClient({
    required AppConfig config,
    required AuthTokenProvider tokenProvider,
    required Future<void> Function() onSessionExpired,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) : _config = config,
       _tokenProvider = tokenProvider,
       _onSessionExpired = onSessionExpired,
       _httpClient = httpClient ?? http.Client();

  final AppConfig _config;
  final AuthTokenProvider _tokenProvider;
  final Future<void> Function() _onSessionExpired;
  final http.Client _httpClient;
  final Duration timeout;

  Future<Object?> get(String path, {Map<String, String>? queryParameters}) {
    return _send(method: 'GET', path: path, queryParameters: queryParameters);
  }

  Future<Object?> post(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
  }) {
    return _send(
      method: 'POST',
      path: path,
      body: body,
      queryParameters: queryParameters,
    );
  }

  Future<Object?> patch(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
  }) {
    return _send(
      method: 'PATCH',
      path: path,
      body: body,
      queryParameters: queryParameters,
    );
  }

  Future<Object?> delete(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
  }) {
    return _send(
      method: 'DELETE',
      path: path,
      body: body,
      queryParameters: queryParameters,
    );
  }

  void close() => _httpClient.close();

  Future<Object?> _send({
    required String method,
    required String path,
    Object? body,
    Map<String, String>? queryParameters,
  }) async {
    final Uri uri = _buildUri(path, queryParameters);
    final String? encodedBody = body == null ? null : jsonEncode(body);

    String token = await _getToken(forceRefresh: false);
    http.Response response = await _performRequest(
      method: method,
      uri: uri,
      token: token,
      body: encodedBody,
    );

    if (response.statusCode == 401) {
      final String refreshedToken = await _getToken(forceRefresh: true);
      response = await _performRequest(
        method: method,
        uri: uri,
        token: refreshedToken,
        body: encodedBody,
      );

      if (response.statusCode == 401) {
        await _expireSession();
        throw const ApiException(ApiErrorCode.unauthorized, statusCode: 401);
      }
    }

    return _decodeResponse(response);
  }

  Uri _buildUri(String path, Map<String, String>? queryParameters) {
    if (!_config.hasApiBaseUrl) {
      throw const ApiException(ApiErrorCode.configuration);
    }

    final String normalizedPath = path.startsWith('/') ? path : '/$path';
    final Uri baseUri = Uri.parse('${_config.apiBaseUrl}$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return baseUri;
    }
    return baseUri.replace(
      queryParameters: <String, String>{
        ...baseUri.queryParameters,
        ...queryParameters,
      },
    );
  }

  Future<String> _getToken({required bool forceRefresh}) async {
    try {
      final String token = await _tokenProvider.getIdToken(
        forceRefresh: forceRefresh,
      );
      if (token.isEmpty) {
        await _expireSession();
        throw const ApiException(ApiErrorCode.unauthorized);
      }
      return token;
    } on ApiException {
      rethrow;
    } on AuthException catch (error) {
      final ApiErrorCode code = switch (error.code) {
        AuthErrorCode.notAuthenticated ||
        AuthErrorCode.sessionExpired ||
        AuthErrorCode.userDisabled ||
        AuthErrorCode.userNotFound => ApiErrorCode.unauthorized,
        AuthErrorCode.network => ApiErrorCode.network,
        AuthErrorCode.tooManyRequests => ApiErrorCode.server,
        _ => ApiErrorCode.unknown,
      };
      if (code == ApiErrorCode.unauthorized) {
        await _expireSession();
      }
      throw ApiException(code, cause: error);
    } catch (error) {
      throw ApiException(ApiErrorCode.unknown, cause: error);
    }
  }

  Future<http.Response> _performRequest({
    required String method,
    required Uri uri,
    required String token,
    String? body,
  }) async {
    final Map<String, String> headers = <String, String>{
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      if (body != null) 'Content-Type': 'application/json',
    };

    try {
      final Future<http.Response> request = switch (method) {
        'GET' => _httpClient.get(uri, headers: headers),
        'POST' => _httpClient.post(uri, headers: headers, body: body),
        'PATCH' => _httpClient.patch(uri, headers: headers, body: body),
        'DELETE' => _httpClient.delete(uri, headers: headers, body: body),
        _ => throw ArgumentError.value(method, 'method'),
      };
      return await request.timeout(timeout);
    } on TimeoutException catch (error) {
      throw ApiException(ApiErrorCode.timeout, cause: error);
    } on ApiException {
      rethrow;
    } on http.ClientException catch (error) {
      throw ApiException(ApiErrorCode.network, cause: error);
    } catch (error) {
      throw ApiException(ApiErrorCode.network, cause: error);
    }
  }

  Object? _decodeResponse(http.Response response) {
    final int statusCode = response.statusCode;
    if (statusCode >= 200 && statusCode < 300) {
      if (statusCode == 204 || response.bodyBytes.isEmpty) {
        return null;
      }
      try {
        final String body = utf8.decode(response.bodyBytes);
        if (body.trim().isEmpty) {
          return null;
        }
        return jsonDecode(body);
      } on FormatException catch (error) {
        throw ApiException(
          ApiErrorCode.invalidResponse,
          statusCode: statusCode,
          cause: error,
        );
      }
    }

    throw _exceptionForStatus(statusCode);
  }

  ApiException _exceptionForStatus(int statusCode) {
    final ApiErrorCode code = switch (statusCode) {
      401 => ApiErrorCode.unauthorized,
      403 => ApiErrorCode.forbidden,
      400 || 409 || 422 => ApiErrorCode.validation,
      404 => ApiErrorCode.notFound,
      429 => ApiErrorCode.server,
      >= 500 => ApiErrorCode.server,
      _ => ApiErrorCode.unknown,
    };
    return ApiException(code, statusCode: statusCode);
  }

  Future<void> _expireSession() async {
    try {
      await _onSessionExpired();
    } catch (_) {
      // Session expiry is best-effort here; the typed unauthorized error is
      // still returned so the caller cannot treat the request as successful.
    }
  }
}

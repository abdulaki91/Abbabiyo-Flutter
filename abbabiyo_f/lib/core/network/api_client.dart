import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/session_store.dart';
import 'api_exception.dart';
import 'json.dart';

/// Thin wrapper around Dio for the AbbAbiyo backend.
///
/// * Attaches `Authorization: Bearer <token>` to authenticated requests.
/// * Unwraps the `{success, data, message}` envelope and returns `data`.
/// * Converts every failure into an [ApiException] (see [ApiErrorMapper]).
/// * Emits on [unauthorizedEvents] when an authenticated call gets a 401,
///   which the auth controller turns into "session expired".
final class ApiClient {
  ApiClient({required this._dio, required this._tokens});

  final Dio _dio;
  final TokenHolder _tokens;
  final _unauthorized = StreamController<void>.broadcast();

  Stream<void> get unauthorizedEvents => _unauthorized.stream;

  Future<Object?> get(
    String path, {
    Map<String, Object?>? query,
    bool authenticated = true,
    Duration? receiveTimeout,
    CancelToken? cancelToken,
  }) => _send(
    'GET',
    path,
    query: query,
    authenticated: authenticated,
    receiveTimeout: receiveTimeout,
    cancelToken: cancelToken,
  );

  Future<Object?> post(
    String path, {
    Object? body,
    bool authenticated = true,
    Duration? receiveTimeout,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) => _send(
    'POST',
    path,
    body: body,
    authenticated: authenticated,
    receiveTimeout: receiveTimeout,
    cancelToken: cancelToken,
    onSendProgress: onSendProgress,
  );

  Future<Object?> put(
    String path, {
    Object? body,
    bool authenticated = true,
    Duration? receiveTimeout,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) => _send(
    'PUT',
    path,
    body: body,
    authenticated: authenticated,
    receiveTimeout: receiveTimeout,
    cancelToken: cancelToken,
    onSendProgress: onSendProgress,
  );

  Future<Object?> delete(
    String path, {
    Object? body,
    bool authenticated = true,
    CancelToken? cancelToken,
  }) => _send(
    'DELETE',
    path,
    body: body,
    authenticated: authenticated,
    cancelToken: cancelToken,
  );

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    required bool authenticated,
    Duration? receiveTimeout,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    final token = authenticated ? _tokens.token : null;
    final Response<Object?> response;
    try {
      response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        options: Options(
          method: method,
          receiveTimeout: receiveTimeout,
          headers: {'Authorization': ?(token == null ? null : 'Bearer $token')},
        ),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
    return _unwrap(response, sentToken: token != null);
  }

  Object? _unwrap(Response<Object?> response, {required bool sentToken}) {
    final status = response.statusCode ?? 0;
    final body = response.data;

    if (body is! Map) {
      // Non-JSON (e.g. a hosting provider's HTML error page): the API is not
      // reachable at this URL.
      if (status >= 200 && status < 300) return body;
      throw ApiException(
        ApiErrorCode.server,
        statusCode: status,
        message: 'Unexpected non-JSON response',
      );
    }

    final json = asJsonMap(body);
    final succeeded = json['success'] != false && status >= 200 && status < 300;
    if (succeeded) return json['data'];

    final error = asJsonMap(json['error']);
    final message =
        error.readStringOrNull('message') ?? json.readStringOrNull('message');
    final code = ApiErrorMapper.fromResponse(
      status,
      message,
      errorCode: error.readStringOrNull('code'),
    );
    if (code == ApiErrorCode.unauthorized && sentToken) {
      _unauthorized.add(null);
    }
    throw ApiException(code, statusCode: status, message: message);
  }

  void dispose() => _unauthorized.close();
}

/// Converts transport-level Dio failures to [ApiException]s. Also used by
/// repositories that talk to third-party APIs with their own Dio instance.
ApiException mapDioException(DioException error) {
  final code = switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => ApiErrorCode.timeout,
    DioExceptionType.cancel => ApiErrorCode.cancelled,
    DioExceptionType.connectionError => ApiErrorCode.network,
    DioExceptionType.badCertificate => ApiErrorCode.network,
    DioExceptionType.badResponse => ApiErrorMapper.fromResponse(
      error.response?.statusCode,
      null,
    ),
    DioExceptionType.unknown => ApiErrorCode.network,
  };
  return ApiException(
    code,
    statusCode: error.response?.statusCode,
    message: error.message,
    cause: error,
  );
}

Dio _createDio(AppConfig config, {String baseUrl = ''}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      sendTimeout: const Duration(minutes: 2),
      responseType: ResponseType.json,
      headers: {'Accept': 'application/json'},
      // Status handling is done by ApiClient / repositories.
      validateStatus: (_) => true,
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false,
        responseHeader: false,
        logPrint: (line) => debugPrint(line.toString()),
      ),
    );
  }
  return dio;
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  final client = ApiClient(
    dio: _createDio(config, baseUrl: config.apiUrl),
    tokens: ref.watch(tokenHolderProvider),
  );
  ref.onDispose(client.dispose);
  return client;
});

/// Plain Dio for third-party services (Open-Meteo, disease classifier):
/// no base URL, no auth header, no envelope.
final externalDioProvider = Provider<Dio>((ref) {
  final dio = _createDio(ref.watch(appConfigProvider));
  ref.onDispose(dio.close);
  return dio;
});

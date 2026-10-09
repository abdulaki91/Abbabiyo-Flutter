import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A canned HTTP response for [FakeHttpAdapter].
final class FakeResponse {
  const FakeResponse(this.statusCode, this.body, {this.contentType = 'json'});

  /// Success envelope: `{"success": true, "data": data}`.
  factory FakeResponse.ok(Object? data, {int statusCode = 200}) =>
      FakeResponse(statusCode, {'success': true, 'data': data});

  /// Error envelope: `{"success": false, "error": {"message", "code"?}}`.
  factory FakeResponse.error(int statusCode, String message, {String? code}) =>
      FakeResponse(statusCode, {
        'success': false,
        'error': {'message': message, 'code': ?code},
      });

  final int statusCode;
  final Object? body;
  final String contentType;
}

/// Dio adapter returning canned responses keyed by `'METHOD /path'`
/// (path relative to the base URL, without query). Records every request.
final class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter([Map<String, FakeResponse>? routes]) : routes = {...?routes};

  final Map<String, FakeResponse> routes;
  final List<RequestOptions> requests = [];

  /// Thrown instead of responding (e.g. a connection error).
  DioExceptionType? failWith;

  /// With [failWith]: only this many requests fail, later ones are answered.
  int? failTimes;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final failure = failWith;
    final remaining = failTimes;
    if (failure != null && (remaining == null || remaining > 0)) {
      if (remaining != null) failTimes = remaining - 1;
      throw DioException(requestOptions: options, type: failure);
    }
    final path = options.uri.path.replaceFirst(
      RegExp('^${RegExp.escape(Uri.parse(options.baseUrl).path)}'),
      '',
    );
    final response =
        routes['${options.method} $path'] ??
        FakeResponse.error(500, 'Not Found - $path');
    final isJson = response.contentType == 'json';
    final text = isJson ? jsonEncode(response.body) : '${response.body}';
    return ResponseBody.fromString(
      text,
      response.statusCode,
      headers: {
        Headers.contentTypeHeader: [
          isJson ? Headers.jsonContentType : 'text/html',
        ],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Dio configured like the app's API client but backed by [adapter].
Dio fakeDio(
  FakeHttpAdapter adapter, {
  String baseUrl = 'https://api.test/api',
}) {
  return Dio(
    BaseOptions(
      baseUrl: baseUrl,
      responseType: ResponseType.json,
      validateStatus: (_) => true,
    ),
  )..httpClientAdapter = adapter;
}

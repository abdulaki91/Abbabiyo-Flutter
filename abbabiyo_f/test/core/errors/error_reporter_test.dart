import 'dart:convert';

import 'package:abbabiyo/core/config/app_info.dart';
import 'package:abbabiyo/core/errors/error_reporter.dart';
import 'package:abbabiyo/core/network/api_exception.dart';
import 'package:abbabiyo/core/storage/key_value_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;
  late InMemoryKeyValueStore store;
  String? token;

  ErrorReporter reporter({bool enabled = true}) => ErrorReporter(
    dio: fakeDio(adapter),
    store: store,
    appInfo: const AppInfo(version: '2.0.0', buildNumber: 9),
    token: () => token,
    languageCode: () => 'om',
    enabled: enabled,
  );

  setUp(() {
    adapter = FakeHttpAdapter({
      'POST /app/errors': FakeResponse.ok({'received': true}, statusCode: 202),
    });
    store = InMemoryKeyValueStore();
    token = null;
  });

  test('sends unexpected errors with the app and device details', () async {
    token = 'session';
    final r = reporter()
      ..report(
        StateError('Bad state'),
        StackTrace.fromString('#0 main (file:///a.dart:1:1)'),
        fatal: true,
      );
    await r.idle();

    final request = adapter.requests.single;
    final body = request.data as Map<String, Object?>;
    expect(body['errorType'], 'StateError');
    expect(body['message'], 'Bad state: Bad state');
    expect(body['stack'], '#0 main (file:///a.dart:1:1)');
    expect(body['fatal'], isTrue);
    expect(body['appVersion'], '2.0.0');
    expect(body['buildNumber'], '9');
    expect(body['platform'], defaultTargetPlatform.name);
    expect(body['locale'], 'om');
    expect(request.headers['Authorization'], 'Bearer session');
  });

  test('ignores expected failures', () async {
    final r = reporter();
    r.report(const ApiException(ApiErrorCode.network), null);
    r.report(
      DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      ),
      null,
    );
    await r.idle();
    expect(adapter.requests, isEmpty);
  });

  test('sends each distinct error once per session, within a cap', () async {
    final r = reporter();
    for (var i = 0; i < 5; i++) {
      r.report(StateError('Same'), StackTrace.empty);
    }
    for (var i = 0; i < ErrorReporter.maxPerSession + 5; i++) {
      r.report(StateError('Error $i'), StackTrace.empty);
    }
    await r.idle();
    expect(adapter.requests, hasLength(ErrorReporter.maxPerSession));
  });

  test('keeps reports made offline and sends them later', () async {
    adapter.failWith = DioExceptionType.connectionError;
    final offline = reporter()..report(StateError('Offline'), StackTrace.empty);
    await offline.idle();
    final queued = jsonDecode(store.getString('errors.queue')!) as List;
    expect(queued, hasLength(1));

    adapter
      ..failWith = null
      ..requests.clear();
    await reporter().flushQueue();
    expect(adapter.requests, hasLength(1));
    expect(
      (adapter.requests.single.data as Map)['message'],
      'Bad state: Offline',
    );
    expect(store.getString('errors.queue'), isNull);
  });

  test('sends nothing when disabled (debug builds)', () async {
    final r = reporter(enabled: false)
      ..report(StateError('Debug'), StackTrace.empty);
    await r.idle();
    expect(adapter.requests, isEmpty);
  });
}

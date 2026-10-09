import 'package:abbabiyo/core/network/api_client.dart';
import 'package:abbabiyo/core/network/api_exception.dart';
import 'package:abbabiyo/core/storage/session_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;
  late TokenHolder tokens;
  late ApiClient client;

  setUp(() {
    adapter = FakeHttpAdapter();
    tokens = TokenHolder();
    client = ApiClient(
      dio: fakeDio(adapter),
      tokens: tokens,
      retryDelays: const [Duration.zero, Duration.zero],
    );
  });

  test('unwraps the success envelope and returns data', () async {
    adapter.routes['GET /posts'] = FakeResponse.ok({'posts': <Object>[]});
    final data = await client.get('/posts');
    expect(data, {'posts': <Object>[]});
  });

  test('attaches the bearer token only to authenticated requests', () async {
    tokens.token = 'abc';
    adapter.routes['GET /users/profile'] = FakeResponse.ok({});
    adapter.routes['POST /gemini/ask'] = FakeResponse.ok({'response': 'hi'});

    await client.get('/users/profile');
    await client.post('/gemini/ask', authenticated: false);

    expect(adapter.requests[0].headers['Authorization'], 'Bearer abc');
    expect(adapter.requests[1].headers.containsKey('Authorization'), isFalse);
  });

  test('maps business errors sent as HTTP 500 by message', () async {
    adapter.routes['POST /auth/login'] = FakeResponse.error(
      500,
      'Wrong password',
    );
    await expectLater(
      client.post('/auth/login', authenticated: false),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          ApiErrorCode.invalidCredentials,
        ),
      ),
    );
  });

  test('emits an unauthorized event on 401 with a token', () async {
    tokens.token = 'expired';
    adapter.routes['GET /users/profile'] = FakeResponse.error(
      401,
      'Invalid or expired token',
    );
    final events = <void>[];
    final sub = client.unauthorizedEvents.listen(events.add);

    await expectLater(
      client.get('/users/profile'),
      throwsA(isA<ApiException>().having((e) => e.isUnauthorized, '401', true)),
    );
    await Future<void>.delayed(Duration.zero);
    expect(events, hasLength(1));
    await sub.cancel();
  });

  test(
    'treats non-JSON responses (hosting error pages) as server errors',
    () async {
      adapter.routes['GET /posts'] = const FakeResponse(
        404,
        '<html>404</html>',
        contentType: 'html',
      );
      await expectLater(
        client.get('/posts'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            ApiErrorCode.server,
          ),
        ),
      );
    },
  );

  test('maps connection failures to network errors', () async {
    adapter.failWith = DioExceptionType.connectionError;
    await expectLater(
      client.get('/posts'),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', ApiErrorCode.network),
      ),
    );
    // The first try and both retries.
    expect(adapter.requests, hasLength(3));
  });

  test('retries a GET after a dropped connection', () async {
    adapter
      ..failWith = DioExceptionType.connectionError
      ..failTimes = 1
      ..routes['GET /posts'] = FakeResponse.ok({'posts': <Object>[]});
    expect(await client.get('/posts'), {'posts': <Object>[]});
    expect(adapter.requests, hasLength(2));
  });

  test('retries a GET after gateway errors, then reports them', () async {
    adapter.routes['GET /posts'] = const FakeResponse(
      502,
      '<html>Bad gateway</html>',
      contentType: 'html',
    );
    await expectLater(
      client.get('/posts'),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', ApiErrorCode.server),
      ),
    );
    expect(adapter.requests, hasLength(3));
  });

  test('never retries other methods', () async {
    adapter.failWith = DioExceptionType.connectionError;
    await expectLater(
      client.post('/posts', body: {'text': 'x'}),
      throwsA(isA<ApiException>()),
    );
    expect(adapter.requests, hasLength(1));
  });

  group('ApiErrorMapper', () {
    ApiErrorCode map(int status, String message) =>
        ApiErrorMapper.fromResponse(status, message);

    test('maps known backend messages', () {
      expect(map(500, 'Invalid phone number'), ApiErrorCode.invalidCredentials);
      expect(
        map(500, 'Phone number already exists'),
        ApiErrorCode.phoneAlreadyRegistered,
      );
      expect(
        map(500, 'Current password is incorrect'),
        ApiErrorCode.currentPasswordIncorrect,
      );
      expect(
        map(500, 'UserModel.hashPassword is not a function'),
        ApiErrorCode.passwordChangeUnavailable,
      );
      expect(
        map(429, 'AI service quota exceeded. Please try again later.'),
        ApiErrorCode.aiQuotaExceeded,
      );
      expect(
        map(429, 'Too many AI requests. Please wait a moment.'),
        ApiErrorCode.aiRateLimited,
      );
      expect(
        map(503, 'AI service is currently unavailable.'),
        ApiErrorCode.aiUnavailable,
      );
      expect(
        map(500, 'AI service encountered an error. Please try again.'),
        ApiErrorCode.aiFailed,
      );
      expect(
        map(400, 'Only image files (JPEG, PNG, GIF, WebP) are allowed'),
        ApiErrorCode.invalidImage,
      );
      expect(map(500, 'Post not found'), ApiErrorCode.notFound);
      expect(
        map(500, 'Unauthorized to update this post'),
        ApiErrorCode.forbidden,
      );
      expect(map(400, 'Post text is required'), ApiErrorCode.validation);
      expect(map(500, 'Something odd'), ApiErrorCode.server);
    });

    test('prefers the error code when the backend sends one', () {
      ApiErrorCode mapCode(int status, String code) =>
          ApiErrorMapper.fromResponse(status, 'Any text', errorCode: code);

      expect(
        mapCode(400, 'INVALID_CREDENTIALS'),
        ApiErrorCode.invalidCredentials,
      );
      expect(
        mapCode(409, 'PHONE_ALREADY_REGISTERED'),
        ApiErrorCode.phoneAlreadyRegistered,
      );
      expect(
        mapCode(400, 'CURRENT_PASSWORD_INCORRECT'),
        ApiErrorCode.currentPasswordIncorrect,
      );
      expect(mapCode(401, 'SESSION_EXPIRED'), ApiErrorCode.unauthorized);
      expect(mapCode(404, 'NOT_FOUND'), ApiErrorCode.notFound);
      expect(mapCode(403, 'FORBIDDEN'), ApiErrorCode.forbidden);
      expect(
        mapCode(400, 'FARM_COORDINATES_MISSING'),
        ApiErrorCode.farmCoordinatesMissing,
      );
      expect(mapCode(429, 'AI_RATE_LIMITED'), ApiErrorCode.aiRateLimited);
      expect(mapCode(429, 'TOO_MANY_REQUESTS'), ApiErrorCode.tooManyRequests);
    });

    test('maps the status codes of the current backend', () {
      expect(map(400, 'Wrong password'), ApiErrorCode.invalidCredentials);
      expect(
        map(409, 'Phone number already exists'),
        ApiErrorCode.phoneAlreadyRegistered,
      );
      expect(map(409, 'Duplicate entry'), ApiErrorCode.phoneAlreadyRegistered);
      expect(map(404, 'Post not found'), ApiErrorCode.notFound);
      expect(
        map(403, 'Unauthorized to delete this post'),
        ApiErrorCode.forbidden,
      );
      expect(map(500, 'Internal Server Error'), ApiErrorCode.server);
    });
  });
}

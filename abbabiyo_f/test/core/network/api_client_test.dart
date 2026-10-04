import 'package:abbabiyo_f/core/network/api_client.dart';
import 'package:abbabiyo_f/core/network/api_exception.dart';
import 'package:abbabiyo_f/core/storage/session_store.dart';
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
    client = ApiClient(dio: fakeDio(adapter), tokens: tokens);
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
  });
}

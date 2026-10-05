import 'package:abbabiyo_f/core/network/api_client.dart';
import 'package:abbabiyo_f/core/network/api_exception.dart';
import 'package:abbabiyo_f/core/storage/session_store.dart';
import 'package:abbabiyo_f/features/auth/data/auth_api_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;
  late ApiPasswordResetRepository repository;

  setUp(() {
    adapter = FakeHttpAdapter();
    repository = ApiPasswordResetRepository(
      ApiClient(dio: fakeDio(adapter), tokens: TokenHolder()..token = 'abc'),
    );
  });

  test('requests a code in the app language without a token', () async {
    adapter.routes['POST /auth/forgot-password'] = FakeResponse.ok({
      'expiresInSeconds': 600,
      'resendAfterSeconds': 45,
    });

    final resendAfter = await repository.requestResetCode(
      '0911223344',
      languageCode: 'om',
    );

    expect(resendAfter, const Duration(seconds: 45));
    final request = adapter.requests.single;
    expect(request.data, {'phoneNumber': '0911223344', 'language': 'om'});
    expect(request.headers['Authorization'], isNull);
  });

  test('falls back to a one-minute resend delay', () async {
    adapter.routes['POST /auth/forgot-password'] = FakeResponse.ok(null);
    expect(
      await repository.requestResetCode('0911223344', languageCode: 'en'),
      ApiPasswordResetRepository.defaultResendAfter,
    );
  });

  test('sends the code and the new password', () async {
    adapter.routes['POST /auth/reset-password'] = FakeResponse.ok(null);

    await repository.resetPassword(
      phoneNumber: '0911223344',
      code: '123456',
      newPassword: 'newpass1',
    );

    expect(adapter.requests.single.data, {
      'phoneNumber': '0911223344',
      'code': '123456',
      'newPassword': 'newpass1',
    });
  });

  test('maps the backend error codes', () async {
    Future<ApiErrorCode> failWith(int status, String code) async {
      adapter.routes['POST /auth/reset-password'] = FakeResponse.error(
        status,
        'message',
        code: code,
      );
      try {
        await repository.resetPassword(
          phoneNumber: '0911223344',
          code: '000000',
          newPassword: 'newpass1',
        );
      } on ApiException catch (error) {
        return error.code;
      }
      fail('expected an ApiException');
    }

    expect(
      await failWith(400, 'RESET_CODE_INVALID'),
      ApiErrorCode.resetCodeInvalid,
    );
    expect(
      await failWith(429, 'TOO_MANY_REQUESTS'),
      ApiErrorCode.tooManyRequests,
    );
    expect(await failWith(503, 'SMS_SEND_FAILED'), ApiErrorCode.smsFailed);
    expect(await failWith(400, 'VALIDATION_ERROR'), ApiErrorCode.validation);
  });
}

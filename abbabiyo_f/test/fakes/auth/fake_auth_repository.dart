import 'package:abbabiyo_f/core/network/api_exception.dart';

import 'package:abbabiyo_f/features/auth/models/user.dart';
import 'package:abbabiyo_f/features/auth/data/auth_repository.dart';

import 'auth_test_data.dart';

/// In-memory auth for tests. Accepts the demo account
/// (see [AuthTestData]) and any account registered during the session.
final class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository();

  final Map<String, ({String password, User user})> _accounts = {
    AuthTestData.demoPhone: (
      password: AuthTestData.demoPassword,
      user: AuthTestData.demoUser,
    ),
  };
  User? _current;

  @override
  Future<AuthSession> login({
    required String phoneNumber,
    required String password,
  }) async {
    final account = _accounts[phoneNumber];
    if (account == null || account.password != password) {
      throw const ApiException(
        ApiErrorCode.invalidCredentials,
        message: 'Wrong password',
      );
    }
    _current = account.user;
    return AuthSession(token: AuthTestData.token, user: account.user);
  }

  @override
  Future<AuthSession> register(RegistrationRequest request) async {
    if (_accounts.containsKey(request.phoneNumber)) {
      throw const ApiException(
        ApiErrorCode.phoneAlreadyRegistered,
        message: 'Phone number already exists',
      );
    }
    final user = User(
      id: 100 + _accounts.length,
      name: request.name,
      phoneNumber: request.phoneNumber,
      region: request.region,
      zone: request.zone,
      woreda: request.woreda,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _accounts[request.phoneNumber] = (password: request.password, user: user);
    _current = user;
    return AuthSession(token: AuthTestData.token, user: user);
  }

  @override
  Future<User> fetchCurrentUser() async {
    return _current ?? AuthTestData.demoUser;
  }
}

/// Simulates the SMS reset-code flow. Any 6-digit code is accepted except
/// `000000`, which simulates a wrong or expired code.
final class FakePasswordResetRepository implements PasswordResetRepository {
  FakePasswordResetRepository({this.resendAfter = const Duration(seconds: 60)});

  final Duration resendAfter;

  /// Phone numbers codes were requested for, with the SMS language.
  final requests = <({String phone, String languageCode})>[];

  @override
  Future<Duration> requestResetCode(
    String phoneNumber, {
    required String languageCode,
  }) async {
    requests.add((phone: phoneNumber, languageCode: languageCode));
    return resendAfter;
  }

  @override
  Future<void> resetPassword({
    required String phoneNumber,
    required String code,
    required String newPassword,
  }) async {
    if (code == '000000') {
      throw const ApiException(
        ApiErrorCode.resetCodeInvalid,
        statusCode: 400,
        message: 'Invalid or expired reset code',
      );
    }
  }
}

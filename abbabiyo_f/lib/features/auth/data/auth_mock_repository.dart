import '../../../core/network/api_exception.dart';
import '../../../core/utils/mock_delay.dart';
import '../models/user.dart';
import 'auth_repository.dart';
import 'mock/auth_mock_data.dart';

/// In-memory auth for demo mode and tests. Accepts the demo account
/// (see [AuthMockData]) and any account registered during the session.
final class MockAuthRepository implements AuthRepository {
  MockAuthRepository();

  final Map<String, ({String password, User user})> _accounts = {
    AuthMockData.demoPhone: (
      password: AuthMockData.demoPassword,
      user: AuthMockData.demoUser,
    ),
  };
  User? _current;

  @override
  Future<AuthSession> login({
    required String phoneNumber,
    required String password,
  }) async {
    await MockDelay.medium();
    final account = _accounts[phoneNumber];
    if (account == null || account.password != password) {
      throw const ApiException(
        ApiErrorCode.invalidCredentials,
        message: 'Wrong password',
      );
    }
    _current = account.user;
    return AuthSession(token: AuthMockData.token, user: account.user);
  }

  @override
  Future<AuthSession> register(RegistrationRequest request) async {
    await MockDelay.medium();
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
    return AuthSession(token: AuthMockData.token, user: user);
  }

  @override
  Future<User> fetchCurrentUser() async {
    await MockDelay.short();
    return _current ?? AuthMockData.demoUser;
  }
}

/// Simulates the SMS reset-code flow. Any 6-digit code is accepted except
/// `000000`, which simulates a wrong code.
final class MockPasswordResetRepository implements PasswordResetRepository {
  const MockPasswordResetRepository();

  @override
  Future<void> requestResetCode(String phoneNumber) => MockDelay.medium();

  @override
  Future<void> resetPassword({
    required String phoneNumber,
    required String code,
    required String newPassword,
  }) async {
    await MockDelay.medium();
    if (code == '000000') {
      throw const ApiException(
        ApiErrorCode.validation,
        message: 'Invalid reset code',
      );
    }
  }
}

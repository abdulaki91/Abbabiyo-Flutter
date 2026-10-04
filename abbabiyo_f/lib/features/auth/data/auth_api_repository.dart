import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/json.dart';
import '../models/user.dart';
import 'auth_repository.dart';

final class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._client);

  final ApiClient _client;

  @override
  Future<AuthSession> login({
    required String phoneNumber,
    required String password,
  }) async {
    final data = await _client.post(
      '/auth/login',
      body: {'phoneNumber': phoneNumber, 'password': password},
      authenticated: false,
    );
    return AuthSession.fromJson(asJsonMap(data));
  }

  @override
  Future<AuthSession> register(RegistrationRequest request) async {
    final data = await _client.post(
      '/auth/signup',
      body: request.toJson(),
      authenticated: false,
    );
    return AuthSession.fromJson(asJsonMap(data));
  }

  @override
  Future<User> fetchCurrentUser() async {
    final data = await _client.get('/users/profile');
    return User.fromJson(asJsonMap(data).readMapOrNull('user') ?? const {});
  }
}

/// BACKEND GAP: no `/api/auth/forgot-password` or `/api/auth/reset-password`
/// endpoints exist. Expected shapes are documented in
/// docs/BACKEND_INTEGRATION.md; implement them here once available.
final class ApiPasswordResetRepository implements PasswordResetRepository {
  const ApiPasswordResetRepository();

  @override
  Future<void> requestResetCode(String phoneNumber) async =>
      throw const ApiException.featureUnavailable('Password reset');

  @override
  Future<void> resetPassword({
    required String phoneNumber,
    required String code,
    required String newPassword,
  }) async => throw const ApiException.featureUnavailable('Password reset');
}

import '../../../core/network/api_client.dart';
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

final class ApiPasswordResetRepository implements PasswordResetRepository {
  ApiPasswordResetRepository(this._client);

  final ApiClient _client;

  /// Used when the response has no `resendAfterSeconds`.
  static const defaultResendAfter = Duration(seconds: 60);

  @override
  Future<Duration> requestResetCode(
    String phoneNumber, {
    required String languageCode,
  }) async {
    final data = await _client.post(
      '/auth/forgot-password',
      body: {'phoneNumber': phoneNumber, 'language': languageCode},
      authenticated: false,
    );
    final seconds = asJsonMap(data).readIntOrNull('resendAfterSeconds');
    return seconds == null ? defaultResendAfter : Duration(seconds: seconds);
  }

  @override
  Future<void> resetPassword({
    required String phoneNumber,
    required String code,
    required String newPassword,
  }) async {
    await _client.post(
      '/auth/reset-password',
      body: {
        'phoneNumber': phoneNumber,
        'code': code,
        'newPassword': newPassword,
      },
      authenticated: false,
    );
  }
}

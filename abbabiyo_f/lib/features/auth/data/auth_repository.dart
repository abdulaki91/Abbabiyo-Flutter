import '../models/user.dart';

/// Authentication and the current user's account.
abstract interface class AuthRepository {
  /// `POST /api/auth/login`. [phoneNumber] must already be normalized.
  Future<AuthSession> login({
    required String phoneNumber,
    required String password,
  });

  /// `POST /api/auth/signup`.
  Future<AuthSession> register(RegistrationRequest request);

  /// `GET /api/users/profile` with the stored token; doubles as the session
  /// check on startup (throws `unauthorized` when the token is invalid).
  Future<User> fetchCurrentUser();
}

/// Password recovery. BACKEND GAP: the backend has no reset endpoints yet
/// (see docs/BACKEND_INTEGRATION.md); the API implementation reports the
/// feature as unavailable and mock mode simulates the SMS-code flow.
abstract interface class PasswordResetRepository {
  /// Sends a 6-digit reset code to [phoneNumber].
  Future<void> requestResetCode(String phoneNumber);

  /// Sets a new password using the code the user received.
  Future<void> resetPassword({
    required String phoneNumber,
    required String code,
    required String newPassword,
  });
}

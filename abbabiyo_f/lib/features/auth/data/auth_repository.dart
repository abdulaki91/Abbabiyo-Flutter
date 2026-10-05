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

/// Password recovery with a 6-digit code sent by SMS.
abstract interface class PasswordResetRepository {
  /// `POST /api/auth/forgot-password`. Sends a reset code to [phoneNumber],
  /// with the SMS written in [languageCode]. Succeeds for unregistered
  /// numbers too (the backend never reveals which numbers have accounts).
  ///
  /// Returns how long to wait before another code can be requested.
  Future<Duration> requestResetCode(
    String phoneNumber, {
    required String languageCode,
  });

  /// `POST /api/auth/reset-password`. Sets a new password using the code
  /// the user received. A code works once and expires after 10 minutes.
  Future<void> resetPassword({
    required String phoneNumber,
    required String code,
    required String newPassword,
  });
}

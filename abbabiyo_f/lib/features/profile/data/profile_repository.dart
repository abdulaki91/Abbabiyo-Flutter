import '../../auth/models/user.dart';

/// Changes to the signed-in user's account (`/api/users`).
abstract interface class ProfileRepository {
  /// Only non-null values are sent; [imagePath] uploads a new avatar.
  /// The backend cannot change the phone number or remove the avatar.
  Future<User> updateProfile({
    String? name,
    String? region,
    String? zone,
    String? woreda,
    String? imagePath,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Permanently deletes the account and its posts, comments and farms.
  Future<void> deleteAccount();
}

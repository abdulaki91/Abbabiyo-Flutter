import 'package:abbabiyo/core/network/api_exception.dart';

import '../auth/auth_test_data.dart';

import 'package:abbabiyo/features/auth/models/user.dart';
import 'package:abbabiyo/features/profile/data/profile_repository.dart';

/// In-memory profile changes (the demo password is `abbabiyo`).
final class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this._current);

  User _current;

  @override
  Future<User> updateProfile({
    String? name,
    String? region,
    String? zone,
    String? woreda,
    String? imagePath,
  }) async {
    _current = _current.copyWith(
      name: name,
      region: region,
      zone: zone,
      woreda: woreda,
      updatedAt: DateTime.now(),
    );
    return _current;
  }

  /// The token returned by a successful [changePassword].
  static const tokenAfterPasswordChange = 'token-after-password-change';

  @override
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (currentPassword != AuthTestData.demoPassword) {
      throw const ApiException(
        ApiErrorCode.currentPasswordIncorrect,
        message: 'Current password is incorrect',
      );
    }
    return tokenAfterPasswordChange;
  }

  @override
  Future<void> deleteAccount() async {}
}

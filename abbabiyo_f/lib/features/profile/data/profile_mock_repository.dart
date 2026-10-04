import '../../../core/network/api_exception.dart';
import '../../../core/utils/mock_delay.dart';
import '../../auth/data/mock/auth_mock_data.dart';
import '../../auth/models/user.dart';
import 'profile_repository.dart';

/// Demo-mode profile changes (the demo password is `abbabiyo`).
final class MockProfileRepository implements ProfileRepository {
  MockProfileRepository(this._current);

  User _current;

  @override
  Future<User> updateProfile({
    String? name,
    String? region,
    String? zone,
    String? woreda,
    String? imagePath,
  }) async {
    await MockDelay.medium();
    _current = _current.copyWith(
      name: name,
      region: region,
      zone: zone,
      woreda: woreda,
      updatedAt: DateTime.now(),
    );
    return _current;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await MockDelay.medium();
    if (currentPassword != AuthMockData.demoPassword) {
      throw const ApiException(
        ApiErrorCode.currentPasswordIncorrect,
        message: 'Current password is incorrect',
      );
    }
  }

  @override
  Future<void> deleteAccount() => MockDelay.medium();
}

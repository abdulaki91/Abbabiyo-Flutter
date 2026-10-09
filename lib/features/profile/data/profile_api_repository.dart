import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/json.dart';
import '../../../core/network/multipart.dart';
import '../../auth/models/user.dart';
import 'profile_repository.dart';

final class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._client);

  final ApiClient _client;

  @override
  Future<User> updateProfile({
    String? name,
    String? region,
    String? zone,
    String? woreda,
    String? imagePath,
  }) async {
    final fields = <String, Object>{
      'name': ?name,
      'region': ?region,
      'zone': ?zone,
      'woreda': ?woreda,
    };
    final Object body = imagePath == null
        ? fields
        : FormData.fromMap({
            ...fields,
            'profilePicture': await imageMultipartFile(
              imagePath,
              baseName: 'profile',
            ),
          });
    final data = await _client.put('/users/profile', body: body);
    return User.fromJson(asJsonMap(data).readMapOrNull('user') ?? const {});
  }

  /// `PUT /users/change-password` answers `{user, token}`.
  @override
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final data = await _client.put(
      '/users/change-password',
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
    final token = asJsonMap(data).readStringOrNull('token');
    return token == null || token.isEmpty ? null : token;
  }

  @override
  Future<void> deleteAccount() => _client.delete('/users/account');
}

import '../../../core/network/api_client.dart';
import '../../../core/network/json.dart';
import '../models/moderation.dart';
import 'moderation_repository.dart';

final class ApiModerationRepository implements ModerationRepository {
  ApiModerationRepository(this._client);

  final ApiClient _client;

  /// `POST /reports` `{targetType, targetId, reason, details?}`.
  @override
  Future<ReportResult> report(
    ReportTarget target,
    ReportReason reason, {
    String? details,
  }) async {
    final trimmed = details?.trim();
    final data = await _client.post(
      '/reports',
      body: {
        'targetType': target.type.name,
        'targetId': target.id,
        'reason': reason.name,
        if (trimmed != null && trimmed.isNotEmpty) 'details': trimmed,
      },
    );
    return ReportResult.fromJson(asJsonMap(data));
  }

  @override
  Future<void> blockUser(int userId) => _client.post('/users/$userId/block');

  @override
  Future<void> unblockUser(int userId) =>
      _client.delete('/users/$userId/block');

  @override
  Future<List<BlockedUser>> fetchBlockedUsers() async =>
      asJsonMap(await _client.get('/users/blocked'))
          .readObjectList('users', BlockedUser.fromJson);
}

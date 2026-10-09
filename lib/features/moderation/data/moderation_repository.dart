import '../models/moderation.dart';

/// Reporting and blocking (`/api/reports`, `/api/users/:id/block`).
abstract interface class ModerationRepository {
  /// Reporting the same target again is accepted and counted once.
  Future<ReportResult> report(
    ReportTarget target,
    ReportReason reason, {
    String? details,
  });

  /// Hides the user's posts and comments from the signed-in user.
  Future<void> blockUser(int userId);

  Future<void> unblockUser(int userId);

  /// Most recently blocked first.
  Future<List<BlockedUser>> fetchBlockedUsers();
}

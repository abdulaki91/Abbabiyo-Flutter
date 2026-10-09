import 'package:abbabiyo/features/moderation/data/moderation_repository.dart';
import 'package:abbabiyo/features/moderation/models/moderation.dart';

/// In-memory reports and blocks. Records what was reported.
final class FakeModerationRepository implements ModerationRepository {
  FakeModerationRepository({List<BlockedUser>? blocked})
    : blocked = [...?blocked];

  final List<BlockedUser> blocked;
  final reports = <(ReportTarget, ReportReason, String?)>[];

  @override
  Future<ReportResult> report(
    ReportTarget target,
    ReportReason reason, {
    String? details,
  }) async {
    final already = reports.any((r) => r.$1 == target);
    reports.add((target, reason, details));
    return ReportResult(alreadyReported: already);
  }

  @override
  Future<void> blockUser(int userId) async {
    if (blocked.any((u) => u.id == userId)) return;
    blocked.insert(0, BlockedUser(id: userId, name: 'User $userId'));
  }

  @override
  Future<void> unblockUser(int userId) async =>
      blocked.removeWhere((u) => u.id == userId);

  @override
  Future<List<BlockedUser>> fetchBlockedUsers() async => [...blocked];
}

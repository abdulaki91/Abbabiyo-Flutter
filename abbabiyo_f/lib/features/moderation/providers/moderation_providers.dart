import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/key_value_store.dart';
import '../../auth/providers/auth_providers.dart';
import '../../community/models/post.dart';
import '../../community/providers/community_providers.dart';
import '../data/moderation_api_repository.dart';
import '../data/moderation_repository.dart';
import '../models/moderation.dart';

final moderationRepositoryProvider = Provider<ModerationRepository>(
  (ref) => ApiModerationRepository(ref.watch(apiClientProvider)),
);

/// Users the signed-in user blocked. Blocking removes the user's posts and
/// comments from what is on screen at once; the backend leaves them out of
/// later responses.
final class BlockedUsersNotifier extends AsyncNotifier<List<BlockedUser>> {
  ModerationRepository get _repository =>
      ref.read(moderationRepositoryProvider);

  @override
  Future<List<BlockedUser>> build() async {
    if (ref.watch(currentUserIdProvider) == null) return const [];
    return ref.watch(moderationRepositoryProvider).fetchBlockedUsers();
  }

  Future<void> block(PostAuthor author) async {
    await _repository.blockUser(author.id);
    if (!ref.mounted) return;
    final current = state.value;
    if (current != null && !current.any((u) => u.id == author.id)) {
      state = AsyncData([
        BlockedUser(
          id: author.id,
          name: author.name,
          profilePicture: author.profilePicture,
          blockedAt: DateTime.now(),
        ),
        ...current,
      ]);
    }
    if (ref.exists(communityFeedProvider)) {
      ref.read(communityFeedProvider.notifier).removeAuthor(author.id);
    }
    ref.invalidate(commentsProvider);
  }

  Future<void> unblock(int userId) async {
    await _repository.unblockUser(userId);
    if (!ref.mounted) return;
    final current = state.value;
    if (current != null) {
      state = AsyncData(current.where((u) => u.id != userId).toList());
    }
    // Their posts and comments are shown again.
    ref
      ..invalidate(communityFeedProvider)
      ..invalidate(commentsProvider);
  }
}

final blockedUsersProvider =
    AsyncNotifierProvider<BlockedUsersNotifier, List<BlockedUser>>(
      BlockedUsersNotifier.new,
    );

/// Whether the signed-in user agreed to the community rules on this device
/// (asked once, before their first post or comment).
final class GuidelinesAcceptanceNotifier extends Notifier<bool> {
  String? _key() {
    final userId = ref.read(currentUserIdProvider);
    return userId == null
        ? null
        : StorageKeys.forUser(StorageKeys.communityGuidelinesAccepted, userId);
  }

  @override
  bool build() {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return false;
    return ref
            .watch(keyValueStoreProvider)
            .getBool(
              StorageKeys.forUser(
                StorageKeys.communityGuidelinesAccepted,
                userId,
              ),
            ) ??
        false;
  }

  Future<void> accept() async {
    final key = _key();
    if (key == null) return;
    state = true;
    await ref.read(keyValueStoreProvider).setBool(key, true);
  }
}

final guidelinesAcceptedProvider =
    NotifierProvider<GuidelinesAcceptanceNotifier, bool>(
      GuidelinesAcceptanceNotifier.new,
    );

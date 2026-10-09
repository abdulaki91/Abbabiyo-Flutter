import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../models/moderation.dart';
import '../providers/moderation_providers.dart';

/// Users the signed-in user blocked, with "Unblock".
class BlockedUsersScreen extends ConsumerWidget {
  const BlockedUsersScreen({super.key});

  Future<void> _unblock(
    BuildContext context,
    WidgetRef ref,
    BlockedUser user,
  ) async {
    try {
      await ref.read(blockedUsersProvider.notifier).unblock(user.id);
      if (context.mounted) {
        showAppSnackBar(context, context.l10n.moderationUnblocked(user.name));
      }
    } on Object catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final users = ref.watch(blockedUsersProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moderationBlockedUsersTitle)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(blockedUsersProvider);
          await ref
              .read(blockedUsersProvider.future)
              .catchError((_) => const <BlockedUser>[]);
        },
        child: AsyncValueView<List<BlockedUser>>(
          value: users,
          onRetry: () => ref.invalidate(blockedUsersProvider),
          isEmpty: (list) => list.isEmpty,
          empty: EmptyView(
            icon: Icons.block_rounded,
            title: l10n.moderationBlockedUsersEmpty,
            message: l10n.moderationBlockedUsersHint,
          ),
          data: (list) => ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final user = list[index];
              return PageBody(
                child: ListTile(
                  key: ValueKey(user.id),
                  contentPadding: EdgeInsets.zero,
                  leading: UserAvatar(
                    name: user.name,
                    imageUrl: user.profilePicture,
                  ),
                  title: Text(user.name),
                  trailing: OutlinedButton(
                    onPressed: () => _unblock(context, ref, user),
                    child: Text(l10n.moderationUnblock),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

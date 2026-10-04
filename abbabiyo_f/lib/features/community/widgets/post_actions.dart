import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/feedback.dart';
import '../models/post.dart';
import '../providers/community_providers.dart';

/// Toggles a like, showing an error snack bar when it fails (the UI is
/// rolled back by the provider).
Future<void> toggleLike(BuildContext context, WidgetRef ref, Post post) async {
  try {
    await ref.read(communityFeedProvider.notifier).toggleLike(post);
  } on Object catch (error) {
    if (context.mounted) showErrorSnackBar(context, error);
  }
}

/// Confirms and deletes a post. Returns true when deleted.
Future<bool> confirmAndDeletePost(
  BuildContext context,
  WidgetRef ref,
  Post post,
) async {
  final l10n = context.l10n;
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.communityDeletePost,
    message: l10n.communityDeletePostConfirm,
    confirmLabel: l10n.commonDelete,
    destructive: true,
    icon: Icons.delete_outline,
  );
  if (!confirmed || !context.mounted) return false;
  try {
    await ref.read(communityFeedProvider.notifier).deletePost(post.id);
    if (context.mounted) {
      showAppSnackBar(
        context,
        l10n.communityPostDeleted,
        type: SnackType.success,
      );
    }
    return true;
  } on Object catch (error) {
    if (context.mounted) showErrorSnackBar(context, error);
    return false;
  }
}

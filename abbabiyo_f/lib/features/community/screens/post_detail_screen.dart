import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/providers/auth_providers.dart';
import '../../moderation/models/moderation.dart';
import '../../moderation/widgets/moderation_actions.dart';
import '../models/post.dart';
import '../providers/community_providers.dart';
import '../widgets/comment_widgets.dart';
import '../widgets/post_actions.dart';
import '../widgets/post_card.dart';

/// A post with its comments and a comment composer.
class PostDetailScreen extends ConsumerWidget {
  const PostDetailScreen({super.key, required this.postId});

  final int postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final post = ref.watch(postDetailProvider(postId));
    final userId = ref.watch(currentUserIdProvider);

    Future<bool> addComment(String text) async {
      try {
        await ref.read(commentsProvider(postId).notifier).add(text);
        if (context.mounted) {
          showAppSnackBar(
            context,
            l10n.communityCommentPosted,
            type: SnackType.success,
          );
        }
        return true;
      } on Object catch (error) {
        if (context.mounted) showErrorSnackBar(context, error);
        return false;
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.communityTitle)),
      body: switch (post) {
        AsyncValue(hasValue: true, :final value?) => Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(commentsProvider(postId));
                  await ref.read(commentsProvider(postId).future);
                },
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  children: [
                    PageBody(
                      child: PostCard(
                        post: value,
                        currentUserId: userId,
                        expanded: true,
                        onLike: () async {
                          try {
                            await ref
                                .read(postDetailProvider(postId).notifier)
                                .toggleLike();
                          } on Object catch (error) {
                            if (context.mounted) {
                              showErrorSnackBar(context, error);
                            }
                          }
                        },
                        onEdit: () => context.pushEditPost(value.id),
                        onDelete: () async {
                          final deleted = await confirmAndDeletePost(
                            context,
                            ref,
                            value,
                          );
                          if (deleted && context.mounted) context.pop();
                        },
                        onReport: () => reportContent(
                          context,
                          ref,
                          ReportTarget.post(value.id),
                        ),
                        onBlock: () async {
                          final blocked = await confirmAndBlockUser(
                            context,
                            ref,
                            value.author,
                          );
                          if (blocked && context.mounted) context.pop();
                        },
                      ),
                    ),
                    PageBody(
                      child: SectionHeader(title: l10n.communityCommentsTitle),
                    ),
                    _Comments(postId: postId, userId: userId),
                  ],
                ),
              ),
            ),
            CommentComposer(
              onSubmit: addComment,
              canSubmit: () => ensureGuidelinesAccepted(context, ref),
            ),
          ],
        ),
        AsyncValue(:final error?) =>
          error is ApiException && error.code == ApiErrorCode.notFound
              ? EmptyView(
                  icon: Icons.search_off_rounded,
                  title: l10n.communityPostNotFound,
                )
              : ErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(postDetailProvider(postId)),
                ),
        _ => const LoadingView(),
      },
    );
  }
}

class _Comments extends ConsumerWidget {
  const _Comments({required this.postId, required this.userId});

  final int postId;
  final int? userId;

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    Comment comment,
  ) async {
    final text = await showEditCommentSheet(context, comment.text);
    if (text == null || text == comment.text) return;
    try {
      await ref.read(commentsProvider(postId).notifier).edit(comment.id, text);
    } on Object catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Comment comment,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.communityDeleteComment,
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await ref.read(commentsProvider(postId).notifier).delete(comment.id);
      if (context.mounted) {
        showAppSnackBar(context, l10n.communityCommentDeleted);
      }
    } on Object catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final comments = ref.watch(commentsProvider(postId));
    return PageBody(
      child: switch (comments) {
        AsyncValue(hasValue: true, :final value?) when value.isEmpty =>
          EmptyView(
            icon: Icons.mode_comment_outlined,
            title: l10n.communityNoComments,
            compact: true,
          ),
        AsyncValue(hasValue: true, :final value?) => Column(
          children: [
            for (final comment in value)
              CommentTile(
                key: ValueKey(comment.id),
                comment: comment,
                isOwner: comment.isOwnedBy(userId),
                onEdit: () => _edit(context, ref, comment),
                onDelete: () => _delete(context, ref, comment),
                onReport: () => reportContent(
                  context,
                  ref,
                  ReportTarget.comment(comment.id),
                ),
                onBlock: () =>
                    confirmAndBlockUser(context, ref, comment.author),
              ),
          ],
        ),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(commentsProvider(postId)),
        ),
        _ => const SkeletonList(itemCount: 3, shrinkWrap: true),
      },
    );
  }
}

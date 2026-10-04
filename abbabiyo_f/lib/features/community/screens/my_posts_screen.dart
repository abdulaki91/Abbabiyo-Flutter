import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/providers/auth_providers.dart';
import '../models/post.dart';
import '../providers/community_providers.dart';
import '../widgets/post_actions.dart';
import '../widgets/post_card.dart';

/// The signed-in user's posts.
class MyPostsScreen extends ConsumerWidget {
  const MyPostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final posts = ref.watch(myPostsProvider);
    final userId = ref.watch(currentUserIdProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.communityMyPosts)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.communityNewPost,
        onPressed: context.pushNewPost,
        child: const Icon(Icons.edit_outlined),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myPostsProvider);
          await ref
              .read(myPostsProvider.future)
              .catchError((_) => const <Post>[]);
        },
        child: AsyncValueView<List<Post>>(
          value: posts,
          onRetry: () => ref.invalidate(myPostsProvider),
          isEmpty: (list) => list.isEmpty,
          empty: EmptyView(
            icon: Icons.article_outlined,
            title: l10n.communityMyPostsEmptyTitle,
            message: l10n.communityMyPostsEmptyMessage,
            actionLabel: l10n.communityWriteFirstPost,
            onAction: context.pushNewPost,
          ),
          data: (list) => ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(0, AppSpacing.md, 0, 96),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final post = list[index];
              return PageBody(
                child: PostCard(
                  key: ValueKey(post.id),
                  post: post,
                  currentUserId: userId,
                  onLike: () => toggleLike(context, ref, post),
                  onOpen: () => context.pushPostDetail(post.id),
                  onEdit: () => context.pushEditPost(post.id),
                  onDelete: () => confirmAndDeletePost(context, ref, post),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

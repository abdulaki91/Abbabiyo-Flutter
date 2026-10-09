import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/providers/auth_providers.dart';
import '../../moderation/models/moderation.dart';
import '../../moderation/widgets/moderation_actions.dart';
import '../providers/community_providers.dart';
import '../widgets/post_actions.dart';
import '../widgets/post_card.dart';

/// Community feed (tab root).
class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  var _fabExtended = true;

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification.metrics.extentAfter < 600) {
      ref.read(communityFeedProvider.notifier).loadMore();
    }
    if (notification is UserScrollNotification) {
      final extended = notification.direction != ScrollDirection.reverse;
      if (extended != _fabExtended) setState(() => _fabExtended = extended);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final feed = ref.watch(communityFeedProvider);
    final user = ref.watch(currentUserProvider);

    final Widget body;
    if (feed.hasValue) {
      final state = feed.requireValue;
      body = RefreshIndicator(
        onRefresh: () => ref.read(communityFeedProvider.notifier).refresh(),
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: AppSpacing.md, bottom: 96),
            itemCount: state.posts.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) {
                return PageBody(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _ComposerPrompt(
                      name: user?.name ?? '',
                      imageUrl: user?.profilePicture,
                    ),
                  ),
                );
              }
              if (index == state.posts.length + 1) {
                return _FeedFooter(state: state, isEmpty: state.posts.isEmpty);
              }
              final post = state.posts[index - 1];
              return PageBody(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: PostCard(
                    key: ValueKey(post.id),
                    post: post,
                    currentUserId: user?.id,
                    onLike: () => toggleLike(context, ref, post),
                    onOpen: () => context.pushPostDetail(post.id),
                    onEdit: () => context.pushEditPost(post.id),
                    onDelete: () => confirmAndDeletePost(context, ref, post),
                    onReport: () =>
                        reportContent(context, ref, ReportTarget.post(post.id)),
                    onBlock: () =>
                        confirmAndBlockUser(context, ref, post.author),
                  ),
                ),
              );
            },
          ),
        ),
      );
    } else if (feed.hasError) {
      body = ErrorView(
        error: feed.error,
        onRetry: () => ref.invalidate(communityFeedProvider),
      );
    } else {
      body = const _FeedSkeleton();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.communityTitle),
        actions: [
          AppIconButton(
            icon: Icons.article_outlined,
            tooltip: l10n.communityMyPosts,
            onPressed: context.pushMyPosts,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: context.pushNewPost,
        isExtended: _fabExtended,
        icon: const Icon(Icons.edit_outlined),
        label: Text(l10n.communityNewPost),
        tooltip: l10n.communityNewPost,
      ),
      body: AnimatedSwitcher(duration: AppDurations.normal, child: body),
    );
  }
}

class _ComposerPrompt extends StatelessWidget {
  const _ComposerPrompt({required this.name, this.imageUrl});

  final String name;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      onTap: context.pushNewPost,
      semanticLabel: l10n.communityNewPost,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          UserAvatar(name: name, imageUrl: imageUrl),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest,
                borderRadius: AppRadius.pillAll,
              ),
              child: Text(
                l10n.communityComposerPrompt,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(
            Icons.add_photo_alternate_outlined,
            color: context.colors.primary,
          ),
        ],
      ),
    );
  }
}

class _FeedFooter extends ConsumerWidget {
  const _FeedFooter({required this.state, required this.isEmpty});

  final FeedState state;
  final bool isEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (isEmpty) {
      return EmptyView(
        icon: Icons.groups_outlined,
        title: l10n.communityEmptyTitle,
        message: l10n.communityEmptyMessage,
        actionLabel: l10n.communityNewPost,
        onAction: context.pushNewPost,
      );
    }
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.loadMoreError != null) {
      return PageBody(
        child: InfoBanner(
          message: l10n.communityLoadMoreError,
          tone: InfoBannerTone.error,
          action: TextButton(
            onPressed: ref.read(communityFeedProvider.notifier).loadMore,
            child: Text(l10n.commonRetry),
          ),
        ),
      );
    }
    return const SizedBox(height: AppSpacing.lg);
  }
}

class _FeedSkeleton extends StatelessWidget {
  const _FeedSkeleton();

  @override
  Widget build(BuildContext context) {
    return PageBody(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: SkeletonScope(
          child: Column(
            children: [
              for (var i = 0; i < 4; i++)
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.md),
                  child: Skeleton(height: 160, radius: AppRadius.lg),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

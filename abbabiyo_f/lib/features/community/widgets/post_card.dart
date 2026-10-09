import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../models/post.dart';

enum _PostAction { edit, delete, report, block }

/// A community post with author, text, photo and like/comment actions.
class PostCard extends ConsumerWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.currentUserId,
    required this.onLike,
    this.onOpen,
    this.onEdit,
    this.onDelete,
    this.onReport,
    this.onBlock,
    this.expanded = false,
  });

  final Post post;
  final int? currentUserId;
  final VoidCallback onLike;

  /// Opens the post detail (null on the detail screen itself).
  final VoidCallback? onOpen;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// Offered on other users' posts.
  final VoidCallback? onReport;
  final VoidCallback? onBlock;

  /// Show the full text (detail screen).
  final bool expanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final colors = context.colors;
    final isOwner = post.isOwnedBy(currentUserId);
    final liked = post.likedBy(currentUserId);
    final hasMenu = isOwner
        ? onEdit != null || onDelete != null
        : onReport != null || onBlock != null;

    return AppCard(
      outlined: true,
      padding: EdgeInsets.zero,
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.xs,
              0,
            ),
            child: Row(
              children: [
                UserAvatar(
                  name: post.author.name,
                  imageUrl: post.author.profilePicture,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.author.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall,
                      ),
                      Text(
                        [
                          formatters.relative(post.createdAt),
                          if (post.isEdited) l10n.communityEdited,
                        ].join(' · '),
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (post.hidden)
                  Tooltip(
                    message: l10n.moderationUnderReviewHint,
                    child: Chip(
                      avatar: const Icon(Icons.visibility_off_outlined),
                      label: Text(l10n.moderationUnderReview),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                if (hasMenu)
                  PopupMenuButton<_PostAction>(
                    tooltip: l10n.communityPostOptions,
                    onSelected: (action) => switch (action) {
                      _PostAction.edit => onEdit?.call(),
                      _PostAction.delete => onDelete?.call(),
                      _PostAction.report => onReport?.call(),
                      _PostAction.block => onBlock?.call(),
                    },
                    itemBuilder: (context) => [
                      if (!isOwner && onReport != null)
                        PopupMenuItem(
                          value: _PostAction.report,
                          child: ListTile(
                            leading: const Icon(Icons.flag_outlined),
                            title: Text(l10n.moderationReportPost),
                          ),
                        ),
                      if (!isOwner && onBlock != null)
                        PopupMenuItem(
                          value: _PostAction.block,
                          child: ListTile(
                            leading: Icon(
                              Icons.block_rounded,
                              color: colors.error,
                            ),
                            title: Text(
                              l10n.moderationBlockUser(post.author.name),
                              style: TextStyle(color: colors.error),
                            ),
                          ),
                        ),
                      if (isOwner && onEdit != null)
                        PopupMenuItem(
                          value: _PostAction.edit,
                          child: ListTile(
                            leading: const Icon(Icons.edit_outlined),
                            title: Text(l10n.communityEditPost),
                          ),
                        ),
                      if (isOwner && onDelete != null)
                        PopupMenuItem(
                          value: _PostAction.delete,
                          child: ListTile(
                            leading: Icon(
                              Icons.delete_outline,
                              color: colors.error,
                            ),
                            title: Text(
                              l10n.communityDeletePost,
                              style: TextStyle(color: colors.error),
                            ),
                          ),
                        ),
                    ],
                  )
                else
                  const SizedBox(height: 48),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: expanded
                ? SelectableText(post.text, style: context.textTheme.bodyLarge)
                : _ExpandableText(text: post.text),
          ),
          if (post.hasImage)
            GestureDetector(
              onTap: () => showPostPhoto(context, post),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: AppNetworkImage(
                  url: post.imageUrl,
                  semanticLabel: l10n.communityPhotoSemantic(post.author.name),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                _LikeButton(
                  liked: liked,
                  count: post.likeCount,
                  onPressed: currentUserId == null ? null : onLike,
                ),
                TextButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.mode_comment_outlined, size: 20),
                  label: Text(
                    post.commentCount == null
                        ? l10n.communityComment
                        : l10n.communityComments(post.commentCount!),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LikeButton extends StatelessWidget {
  const _LikeButton({
    required this.liked,
    required this.count,
    required this.onPressed,
  });

  final bool liked;
  final int count;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = liked
        ? context.colors.primary
        : context.colors.onSurfaceVariant;
    return Semantics(
      button: true,
      toggled: liked,
      label:
          '${liked ? l10n.communityUnlike : l10n.communityLike}, '
          '${l10n.communityLikes(count)}',
      excludeSemantics: true,
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(foregroundColor: color),
        icon: AnimatedSwitcher(
          duration: AppDurations.fast,
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            liked ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined,
            key: ValueKey(liked),
            size: 20,
          ),
        ),
        label: Text('$count'),
      ),
    );
  }
}

class _ExpandableText extends StatefulWidget {
  const _ExpandableText({required this.text});

  final String text;

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  static const _collapsedLines = 5;
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme.bodyLarge;
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: _collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: AppDurations.normal,
              alignment: Alignment.topCenter,
              child: Text(
                widget.text,
                style: style,
                maxLines: _expanded ? null : _collapsedLines,
                overflow: _expanded ? null : TextOverflow.ellipsis,
              ),
            ),
            if (overflows)
              TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 36),
                ),
                child: Text(
                  _expanded
                      ? context.l10n.commonShowLess
                      : context.l10n.commonShowMore,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Full-screen, zoomable post photo.
Future<void> showPostPhoto(BuildContext context, Post post) {
  final l10n = context.l10n;
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.9),
    builder: (context) => Stack(
      children: [
        Positioned.fill(
          child: InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Center(
              child: AppNetworkImage(
                url: post.imageUrl,
                fit: BoxFit.contain,
                semanticLabel: l10n.communityPhotoSemantic(post.author.name),
              ),
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + AppSpacing.sm,
          right: AppSpacing.sm,
          child: IconButton.filled(
            tooltip: l10n.commonClose,
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ),
      ],
    ),
  );
}

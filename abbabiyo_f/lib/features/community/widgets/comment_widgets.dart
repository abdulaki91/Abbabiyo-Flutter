import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/images.dart';
import '../models/post.dart';

/// Maximum comment length in the UI.
const maxCommentLength = 500;

enum _CommentAction { edit, delete, report, block }

class CommentTile extends ConsumerWidget {
  const CommentTile({
    super.key,
    required this.comment,
    required this.isOwner,
    required this.onEdit,
    required this.onDelete,
    this.onReport,
    this.onBlock,
  });

  final Comment comment;
  final bool isOwner;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Offered on other users' comments.
  final VoidCallback? onReport;
  final VoidCallback? onBlock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            name: comment.author.name,
            imageUrl: comment.author.profilePicture,
            radius: 16,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                borderRadius: AppRadius.lgAll,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: comment.author.name,
                                style: context.textTheme.labelLarge,
                              ),
                              TextSpan(
                                text:
                                    '  ${formatters.relative(comment.createdAt)}',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(comment.text, style: context.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  if (isOwner || onReport != null || onBlock != null)
                    PopupMenuButton<_CommentAction>(
                      tooltip: l10n.communityCommentOptions,
                      iconSize: 20,
                      onSelected: (action) => switch (action) {
                        _CommentAction.edit => onEdit(),
                        _CommentAction.delete => onDelete(),
                        _CommentAction.report => onReport?.call(),
                        _CommentAction.block => onBlock?.call(),
                      },
                      itemBuilder: (context) => [
                        if (!isOwner && onReport != null)
                          PopupMenuItem(
                            value: _CommentAction.report,
                            child: ListTile(
                              leading: const Icon(Icons.flag_outlined),
                              title: Text(l10n.moderationReportComment),
                            ),
                          ),
                        if (!isOwner && onBlock != null)
                          PopupMenuItem(
                            value: _CommentAction.block,
                            child: ListTile(
                              leading: Icon(
                                Icons.block_rounded,
                                color: colors.error,
                              ),
                              title: Text(
                                l10n.moderationBlockUser(comment.author.name),
                                style: TextStyle(color: colors.error),
                              ),
                            ),
                          ),
                        if (isOwner) ...[
                          PopupMenuItem(
                            value: _CommentAction.edit,
                            child: ListTile(
                              leading: const Icon(Icons.edit_outlined),
                              title: Text(l10n.commonEdit),
                            ),
                          ),
                          PopupMenuItem(
                            value: _CommentAction.delete,
                            child: ListTile(
                              leading: Icon(
                                Icons.delete_outline,
                                color: colors.error,
                              ),
                              title: Text(
                                l10n.commonDelete,
                                style: TextStyle(color: colors.error),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom composer for writing a comment.
class CommentComposer extends StatefulWidget {
  const CommentComposer({super.key, required this.onSubmit, this.canSubmit});

  /// Returns true when the comment was posted (the field is then cleared).
  final Future<bool> Function(String text) onSubmit;

  /// Asked before sending (e.g. agreeing to the community rules); false
  /// keeps the text and sends nothing.
  final Future<bool> Function()? canSubmit;

  @override
  State<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends State<CommentComposer> {
  final _controller = TextEditingController();
  var _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    final canSubmit = widget.canSubmit;
    if (canSubmit != null && !await canSubmit()) return;
    if (!mounted) return;
    setState(() => _sending = true);
    final ok = await widget.onSubmit(text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Material(
      color: colors.surfaceContainerLow,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  enabled: !_sending,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: maxCommentLength,
                  buildCounter: (
                    context, {
                    required currentLength,
                    required isFocused,
                    required maxLength,
                  }) => null,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: l10n.communityWriteComment,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    border: const OutlineInputBorder(
                      borderRadius: AppRadius.xlAll,
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderRadius: AppRadius.xlAll,
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (_) => _submit(),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _sending
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    )
                  : IconButton.filled(
                      tooltip: l10n.communitySendComment,
                      onPressed: _submit,
                      icon: const Icon(Icons.send_rounded),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet for editing a comment. Returns the new text or null.
Future<String?> showEditCommentSheet(BuildContext context, String initial) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _EditCommentSheet(initial: initial),
  );
}

class _EditCommentSheet extends StatefulWidget {
  const _EditCommentSheet({required this.initial});

  final String initial;

  @override
  State<_EditCommentSheet> createState() => _EditCommentSheetState();
}

class _EditCommentSheetState extends State<_EditCommentSheet> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.communityEditComment, style: context.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 2,
            maxLines: 6,
            maxLength: maxCommentLength,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.commonCancel),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton(
                onPressed: () {
                  final text = _controller.text.trim();
                  if (text.isNotEmpty) Navigator.of(context).pop(text);
                },
                child: Text(l10n.commonSave),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

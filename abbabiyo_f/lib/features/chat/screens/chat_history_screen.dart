import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/simple_markdown.dart';
import '../../../core/widgets/state_views.dart';
import '../models/chat_models.dart';
import '../providers/chat_providers.dart';

/// Past conversations with the AI assistant (stored on this device).
class ChatHistoryScreen extends ConsumerWidget {
  const ChatHistoryScreen({super.key});

  Future<void> _clearAll(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.chatClearAllConfirm,
      confirmLabel: l10n.chatClearAll,
      destructive: true,
      icon: Icons.delete_sweep_outlined,
    );
    if (confirmed) await ref.read(chatControllerProvider.notifier).clearAll();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final conversations = ref.watch(conversationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.chatHistoryTitle),
        actions: [
          if (conversations.isNotEmpty)
            IconButton(
              tooltip: l10n.chatClearAll,
              onPressed: () => _clearAll(context, ref),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: conversations.isEmpty
          ? EmptyView(
              icon: Icons.forum_outlined,
              title: l10n.chatHistoryEmptyTitle,
              message: l10n.chatHistoryEmptyMessage,
              actionLabel: l10n.chatStartChat,
              onAction: () {
                ref.read(chatControllerProvider.notifier).newConversation();
                context.goChat();
              },
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              itemCount: conversations.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final conversation = conversations[index];
                return PageBody(
                  child: Dismissible(
                    key: ValueKey(conversation.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: AlignmentDirectional.centerEnd,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.errorContainer,
                        borderRadius: AppRadius.lgAll,
                      ),
                      child: Icon(
                        Icons.delete_outline,
                        color: context.colors.onErrorContainer,
                      ),
                    ),
                    confirmDismiss: (_) => showConfirmDialog(
                      context,
                      title: l10n.chatDeleteConversation,
                      confirmLabel: l10n.commonDelete,
                      destructive: true,
                    ),
                    onDismissed: (_) async {
                      await ref
                          .read(chatControllerProvider.notifier)
                          .deleteConversation(conversation.id);
                      if (context.mounted) {
                        showAppSnackBar(context, l10n.chatConversationDeleted);
                      }
                    },
                    child: _ConversationTile(
                      conversation: conversation,
                      onTap: () {
                        ref
                            .read(chatControllerProvider.notifier)
                            .openConversation(conversation.id);
                        context.goChat();
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _ConversationTile extends ConsumerWidget {
  const _ConversationTile({required this.conversation, required this.onTap});

  final Conversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final last = conversation.lastMessage;
    final colors = context.colors;
    return AppCard(
      outlined: true,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconBadge(icon: Icons.chat_bubble_outline_rounded, size: 44),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        conversation.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      formatters.relative(conversation.updatedAt),
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (last != null)
                  Text(
                    stripMarkdown(last.text).replaceAll('\n', ' '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.chatMessageCount(conversation.messages.length),
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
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

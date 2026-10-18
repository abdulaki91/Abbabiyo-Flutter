import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/layout.dart';
import '../models/chat_models.dart';
import '../providers/chat_providers.dart';
import '../widgets/chat_widgets.dart';

/// AI farmer chat (tab root).
///
/// [initialPrompt] (from "Ask AI about this") is sent once in a new
/// conversation; [promptId] makes repeated identical questions distinct.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, this.initialPrompt, this.promptId});

  final String? initialPrompt;
  final String? promptId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  @override
  void initState() {
    super.initState();
    _sendInitialPrompt();
  }

  @override
  void didUpdateWidget(ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialPrompt != widget.initialPrompt ||
        oldWidget.promptId != widget.promptId) {
      _sendInitialPrompt();
    }
  }

  void _sendInitialPrompt() {
    final prompt = widget.initialPrompt?.trim();
    if (prompt == null || prompt.isEmpty) return;
    final id = widget.promptId ?? prompt;
    if (ref.read(chatControllerProvider).handledPromptId == id) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(chatControllerProvider.notifier)
        ..markPromptHandled(id)
        ..newConversation()
        ..send(prompt);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chat = ref.watch(chatControllerProvider);
    final controller = ref.read(chatControllerProvider.notifier);
    final messages = chat.active?.messages ?? const <ChatMessage>[];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Row(
          children: [
            const AiAvatar(size: 36),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.chatTitle),
                  Text(
                    chat.isSending ? l10n.chatTyping : l10n.chatSubtitle,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.chatHistoryTitle,
            onPressed: context.pushChatHistory,
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: l10n.chatNewChat,
            onPressed: messages.isEmpty ? null : controller.newConversation,
            icon: const Icon(Icons.add_comment_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: AppDurations.normal,
              child: messages.isEmpty && !chat.isSending
                  ? _EmptyChat(onSuggestion: controller.send)
                  : _MessageList(
                      key: ValueKey(chat.activeId),
                      messages: messages,
                      isSending: chat.isSending,
                      onRetry: controller.retry,
                    ),
            ),
          ),
          ChatComposer(
            enabled: !chat.isSending,
            maxLength: maxChatMessageLength,
            onSend: controller.send,
          ),
        ],
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({
    super.key,
    required this.messages,
    required this.isSending,
    required this.onRetry,
  });

  final List<ChatMessage> messages;
  final bool isSending;
  final ValueChanged<String> onRetry;

  @override
  Widget build(BuildContext context) {
    final count = messages.length + (isSending ? 1 : 0);
    // Reversed so the newest message stays anchored at the bottom.
    return ListView.builder(
      reverse: true,
      padding: EdgeInsets.symmetric(
        horizontal: PageBody.gutterOf(context),
        vertical: AppSpacing.md,
      ),
      itemCount: count,
      itemBuilder: (context, index) {
        if (isSending && index == 0) return const TypingIndicator();
        final position = messages.length - 1 - (index - (isSending ? 1 : 0));
        final message = messages[position];
        final previous = position > 0 ? messages[position - 1] : null;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: MessageBubble(
              key: ValueKey(message.id),
              message: message,
              question: previous != null && previous.isUser
                  ? previous.text
                  : null,
              onRetry: message.status == MessageStatus.failed && !isSending
                  ? () => onRetry(message.id)
                  : null,
            ),
          ),
        );
      },
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat({required this.onSuggestion});

  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final suggestions = [
      (Icons.bug_report_outlined, l10n.chatSuggestionArmyworm),
      (Icons.grass_rounded, l10n.chatSuggestionTeff),
      (Icons.science_outlined, l10n.chatSuggestionFertilizer),
      (Icons.coffee_outlined, l10n.chatSuggestionCoffee),
      (Icons.landscape_outlined, l10n.chatSuggestionSoil),
      (Icons.inventory_2_outlined, l10n.chatSuggestionStorage),
    ];
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      children: [
        PageBody(
          child: Column(
            children: [
              const AiAvatar(size: 88),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.chatGreetingTitle,
                textAlign: TextAlign.center,
                style: context.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.chatGreetingMessage,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              for (final (icon, text) in suggestions)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    outlined: true,
                    onTap: () => onSuggestion(text),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        Icon(icon, color: context.colors.primary),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: Text(text)),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

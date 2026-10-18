import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/share/share_sheet.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/simple_markdown.dart';
import '../models/chat_models.dart';
import 'chat_share.dart';

/// Circular AbbAbiyo AI avatar.
class AiAvatar extends StatelessWidget {
  const AiAvatar({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.asset(
        BrandAssets.aiAvatar,
        width: size,
        height: size,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// A chat message bubble (user right, assistant left).
class MessageBubble extends ConsumerWidget {
  const MessageBubble({
    super.key,
    required this.message,
    this.onRetry,
    this.question,
  });

  final ChatMessage message;
  final VoidCallback? onRetry;

  /// For answers: the question it answers, included when shared.
  final String? question;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: message.text));
    if (context.mounted) showAppSnackBar(context, context.l10n.commonCopied);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final formatters = ref.watch(formattersProvider);
    final isUser = message.isUser;
    final failed = message.status == MessageStatus.failed;
    final maxWidth = (context.screenWidth * 0.82).clamp(220.0, 560.0);

    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: isUser ? colors.primary : colors.surfaceContainerHigh,
        border: failed ? Border.all(color: colors.error, width: 1.5) : null,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(AppRadius.lg),
          topRight: const Radius.circular(AppRadius.lg),
          bottomLeft: Radius.circular(isUser ? AppRadius.lg : AppRadius.xs),
          bottomRight: Radius.circular(isUser ? AppRadius.xs : AppRadius.lg),
        ),
      ),
      child: isUser
          ? SelectableText(
              message.text,
              style: context.textTheme.bodyLarge?.copyWith(
                color: colors.onPrimary,
              ),
            )
          : SimpleMarkdown(message.text, style: context.textTheme.bodyLarge),
    );

    return Semantics(
      label: isUser ? l10n.chatYou : l10n.chatTitle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          mainAxisAlignment: isUser
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser) ...[
              const AiAvatar(size: 28),
              const SizedBox(width: AppSpacing.sm),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: isUser
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onLongPress: () => _copy(context),
                    child: bubble,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (failed) ...[
                        Icon(
                          Icons.error_outline_rounded,
                          size: 14,
                          color: colors.error,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Flexible(
                          child: Text(
                            message.errorCode == null ||
                                    message.errorCode == ApiErrorCode.cancelled
                                ? l10n.chatNotSent
                                : '${l10n.chatNotSent} · ${context.errorMessage(ApiException(message.errorCode!))}',
                            style: context.textTheme.labelSmall?.copyWith(
                              color: colors.error,
                            ),
                          ),
                        ),
                        if (onRetry != null)
                          TextButton(
                            onPressed: onRetry,
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              minimumSize: const Size(48, 32),
                            ),
                            child: Text(l10n.commonRetry),
                          ),
                      ] else
                        Text(
                          formatters.time(message.createdAt),
                          style: context.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      if (!isUser) ...[
                        IconButton(
                          tooltip: l10n.chatCopy,
                          iconSize: 16,
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _copy(context),
                          icon: const Icon(Icons.copy_rounded),
                        ),
                        IconButton(
                          tooltip: l10n.shareAction,
                          iconSize: 16,
                          visualDensity: VisualDensity.compact,
                          onPressed: () => showShareSheet(
                            context,
                            chatAnswerShareContent(
                              message,
                              l10n,
                              question: question,
                            ),
                          ),
                          icon: const Icon(Icons.share_rounded),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three bouncing dots shown while the assistant is answering.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      liveRegion: true,
      label: context.l10n.chatTyping,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            const AiAvatar(size: 28),
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md + 2,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                borderRadius: AppRadius.lgAll,
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Transform.translate(
                          offset: Offset(
                            0,
                            reduceMotion ? 0 : _bounce(_controller.value, i),
                          ),
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: colors.onSurfaceVariant,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static double _bounce(double t, int index) {
    final phase = (t - index * 0.15) % 1.0;
    if (phase > 0.4) return 0;
    final x = phase / 0.4;
    return -6 * (1 - (2 * x - 1) * (2 * x - 1));
  }
}

/// Message input with a send button.
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.onSend,
    required this.enabled,
    required this.maxLength,
  });

  final ValueChanged<String> onSend;
  final bool enabled;
  final int maxLength;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();
  var _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.enabled) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final length = _controller.text.length;
    final nearLimit = length > widget.maxLength * 0.8;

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 5,
                      maxLength: widget.maxLength,
                      textCapitalization: TextCapitalization.sentences,
                      keyboardType: TextInputType.multiline,
                      buildCounter:
                          (
                            context, {
                            required currentLength,
                            required isFocused,
                            required maxLength,
                          }) => nearLimit
                          ? Text('$currentLength/$maxLength')
                          : null,
                      decoration: InputDecoration(
                        hintText: l10n.chatInputHint,
                        border: const OutlineInputBorder(
                          borderRadius: AppRadius.xlAll,
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: const OutlineInputBorder(
                          borderRadius: AppRadius.xlAll,
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppRadius.xlAll,
                          borderSide: BorderSide(color: colors.primary),
                        ),
                        fillColor: colors.surfaceContainerHighest,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Padding(
                    padding: EdgeInsets.only(bottom: nearLimit ? 22 : 2),
                    child: IconButton.filled(
                      tooltip: l10n.chatSend,
                      onPressed: _hasText && widget.enabled ? _send : null,
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  l10n.chatDisclaimer,
                  textAlign: TextAlign.center,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

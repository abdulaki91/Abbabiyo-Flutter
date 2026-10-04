import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/storage/key_value_store.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/chat_mock_repository.dart';
import '../data/chat_repository.dart';
import '../models/chat_models.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  return config.useMockData
      ? const MockChatRepository()
      : ApiChatRepository(
          ref.watch(apiClientProvider),
          timeout: config.aiReceiveTimeout,
        );
});

final conversationStoreProvider = Provider<ConversationStore>(
  (ref) => ConversationStore(ref.watch(keyValueStoreProvider)),
);

/// Maximum length of a question.
const maxChatMessageLength = 2000;

@immutable
final class ChatState {
  const ChatState({
    this.conversations = const [],
    this.activeId,
    this.isSending = false,
    this.handledPromptId,
  });

  /// Newest first.
  final List<Conversation> conversations;
  final String? activeId;
  final bool isSending;

  /// Last "Ask AI about this" prompt already sent (prevents re-sending).
  final String? handledPromptId;

  Conversation? get active {
    for (final conversation in conversations) {
      if (conversation.id == activeId) return conversation;
    }
    return null;
  }

  ChatState copyWith({
    List<Conversation>? conversations,
    ValueGetter<String?>? activeId,
    bool? isSending,
    String? handledPromptId,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      activeId: activeId != null ? activeId() : this.activeId,
      isSending: isSending ?? this.isSending,
      handledPromptId: handledPromptId ?? this.handledPromptId,
    );
  }
}

/// The AI chat: conversations (on-device) and sending questions.
final class ChatController extends Notifier<ChatState> {
  CancelToken? _cancelToken;

  @override
  ChatState build() {
    ref.onDispose(() => _cancelToken?.cancel());
    final userId = ref.watch(currentUserIdProvider);
    final conversations = userId == null
        ? const <Conversation>[]
        : ref.watch(conversationStoreProvider).load(userId);
    return ChatState(conversations: conversations);
  }

  void newConversation() {
    _cancelToken?.cancel();
    state = state.copyWith(activeId: () => null, isSending: false);
  }

  void openConversation(String id) {
    if (state.activeId == id) return;
    _cancelToken?.cancel();
    state = state.copyWith(activeId: () => id, isSending: false);
  }

  void markPromptHandled(String promptId) =>
      state = state.copyWith(handledPromptId: promptId);

  Future<void> deleteConversation(String id) async {
    if (state.activeId == id) _cancelToken?.cancel();
    state = state.copyWith(
      conversations: state.conversations.where((c) => c.id != id).toList(),
      activeId: state.activeId == id ? () => null : null,
      isSending: state.activeId == id ? false : null,
    );
    await _persist();
  }

  Future<void> clearAll() async {
    _cancelToken?.cancel();
    state = state.copyWith(
      conversations: const [],
      activeId: () => null,
      isSending: false,
    );
    await _persist();
  }

  Future<void> send(String text) async {
    final question = text.trim();
    if (question.isEmpty || state.isSending) return;
    final now = DateTime.now();
    final message = ChatMessage(
      id: 'm${now.microsecondsSinceEpoch}',
      role: ChatRole.user,
      text: question,
      createdAt: now,
      status: MessageStatus.sending,
    );
    final existing = state.active;
    final history = existing?.messages ?? const <ChatMessage>[];
    final conversation =
        (existing ??
                Conversation(
                  id: 'c${now.microsecondsSinceEpoch}',
                  title: Conversation.titleFrom(question),
                  messages: const [],
                  createdAt: now,
                  updatedAt: now,
                ))
            .copyWith(messages: [...history, message], updatedAt: now);

    state = state.copyWith(
      conversations: [
        conversation,
        ...state.conversations.where((c) => c.id != conversation.id),
      ],
      activeId: () => conversation.id,
      isSending: true,
    );
    await _ask(conversation.id, message, history);
  }

  /// Re-sends a failed question.
  Future<void> retry(String messageId) async {
    final conversation = state.active;
    if (conversation == null || state.isSending) return;
    final index = conversation.messages.indexWhere((m) => m.id == messageId);
    if (index == -1) return;
    final message = conversation.messages[index];
    if (message.status != MessageStatus.failed) return;

    _updateConversation(
      conversation.id,
      (c) => c.copyWith(
        messages: [
          for (final m in c.messages)
            m.id == messageId ? m.copyWith(status: MessageStatus.sending) : m,
        ],
      ),
    );
    state = state.copyWith(isSending: true);
    await _ask(
      conversation.id,
      message,
      conversation.messages.sublist(0, index),
    );
  }

  Future<void> _ask(
    String conversationId,
    ChatMessage message,
    List<ChatMessage> history,
  ) async {
    final token = _cancelToken = CancelToken();
    final language = ref.read(appLanguageProvider).code;
    try {
      final answer = await ref
          .read(chatRepositoryProvider)
          .ask(
            buildPromptWithContext(history, message.text),
            languageCode: language,
            cancelToken: token,
          );
      if (!ref.mounted) return;
      final now = DateTime.now();
      _updateConversation(
        conversationId,
        (c) => c.copyWith(
          updatedAt: now,
          messages: [
            for (final m in c.messages)
              m.id == message.id ? m.copyWith(status: MessageStatus.sent) : m,
            ChatMessage(
              id: 'm${now.microsecondsSinceEpoch}',
              role: ChatRole.assistant,
              text: answer,
              createdAt: now,
            ),
          ],
        ),
      );
    } on Object catch (error) {
      if (!ref.mounted) return;
      final code = error is ApiException ? error.code : ApiErrorCode.unknown;
      _updateConversation(
        conversationId,
        (c) => c.copyWith(
          messages: [
            for (final m in c.messages)
              m.id == message.id
                  ? m.copyWith(status: MessageStatus.failed, errorCode: code)
                  : m,
          ],
        ),
      );
    } finally {
      if (ref.mounted && identical(_cancelToken, token)) {
        state = state.copyWith(isSending: false);
      }
    }
    await _persist();
  }

  void _updateConversation(
    String id,
    Conversation Function(Conversation conversation) update,
  ) {
    state = state.copyWith(
      conversations: [
        for (final c in state.conversations) c.id == id ? update(c) : c,
      ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
    );
  }

  Future<void> _persist() async {
    if (!ref.mounted) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    await ref.read(conversationStoreProvider).save(userId, state.conversations);
  }
}

final chatControllerProvider = NotifierProvider<ChatController, ChatState>(
  ChatController.new,
);

/// Conversation list for the history screen and the home dashboard.
final conversationsProvider = Provider<List<Conversation>>(
  (ref) => ref.watch(chatControllerProvider.select((s) => s.conversations)),
);

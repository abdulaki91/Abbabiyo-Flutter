import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/json.dart';
import '../../../core/storage/key_value_store.dart';
import '../models/chat_models.dart';

/// The AI farming assistant (`POST /api/gemini/ask`).
abstract interface class ChatRepository {
  /// Returns the assistant's answer (Markdown text).
  Future<String> ask(
    String prompt, {
    required String languageCode,
    CancelToken? cancelToken,
  });
}

final class ApiChatRepository implements ChatRepository {
  ApiChatRepository(this._client, {required this.timeout});

  final ApiClient _client;
  final Duration timeout;

  @override
  Future<String> ask(
    String prompt, {
    required String languageCode,
    CancelToken? cancelToken,
  }) async {
    final data = await _client.post(
      '/gemini/ask',
      body: {'prompt': prompt, 'language': languageCode},
      authenticated: false,
      receiveTimeout: timeout,
      cancelToken: cancelToken,
    );
    final answer = asJsonMap(data).readString('response').trim();
    if (answer.isEmpty) {
      throw const ApiException(ApiErrorCode.aiFailed, message: 'Empty answer');
    }
    return answer;
  }
}

/// Conversations stored on the device. BACKEND GAP: the backend keeps no
/// chat history.
final class ConversationStore {
  ConversationStore(this._store);

  final KeyValueStore _store;

  static const maxConversations = 30;
  static const maxMessages = 200;

  String _key(int userId) =>
      StorageKeys.forUser(StorageKeys.chatConversations, userId);

  List<Conversation> load(int userId) {
    final raw = _store.getString(_key(userId));
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return [
        for (final item in decoded)
          if (item is Map) Conversation.fromJson(asJsonMap(item)),
      ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } on FormatException {
      return [];
    }
  }

  Future<void> save(int userId, List<Conversation> conversations) {
    final trimmed = [
      for (final c in conversations.take(maxConversations))
        c.messages.length > maxMessages
            ? c.copyWith(
                messages: c.messages.sublist(c.messages.length - maxMessages),
              )
            : c,
    ];
    return _store.setString(
      _key(userId),
      jsonEncode([for (final c in trimmed) c.toJson()]),
    );
  }
}

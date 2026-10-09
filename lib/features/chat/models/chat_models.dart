import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/json.dart';

enum ChatRole { user, assistant }

enum MessageStatus { sending, sent, failed }

@immutable
final class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.createdAt,
    this.status = MessageStatus.sent,
    this.errorCode,
  });

  factory ChatMessage.fromJson(JsonMap json) => ChatMessage(
    id: json.readString('id'),
    role: json.readString('role') == 'assistant'
        ? ChatRole.assistant
        : ChatRole.user,
    text: json.readString('text'),
    createdAt: json.readDateTimeOrNull('createdAt') ?? DateTime.now(),
    // Messages interrupted while sending are shown as failed after restart.
    status: json.readString('status') == MessageStatus.sent.name
        ? MessageStatus.sent
        : MessageStatus.failed,
    errorCode: _errorCodeFrom(json.readStringOrNull('errorCode')),
  );

  final String id;
  final ChatRole role;
  final String text;
  final DateTime createdAt;
  final MessageStatus status;

  /// Why sending failed (user messages only).
  final ApiErrorCode? errorCode;

  bool get isUser => role == ChatRole.user;

  ChatMessage copyWith({MessageStatus? status, ApiErrorCode? errorCode}) =>
      ChatMessage(
        id: id,
        role: role,
        text: text,
        createdAt: createdAt,
        status: status ?? this.status,
        errorCode: status == MessageStatus.failed
            ? (errorCode ?? this.errorCode)
            : null,
      );

  JsonMap toJson() => {
    'id': id,
    'role': role.name,
    'text': text,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'status': status.name,
    'errorCode': errorCode?.name,
  };

  static ApiErrorCode? _errorCodeFrom(String? name) {
    for (final code in ApiErrorCode.values) {
      if (code.name == name) return code;
    }
    return null;
  }
}

@immutable
final class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Conversation.fromJson(JsonMap json) => Conversation(
    id: json.readString('id'),
    title: json.readString('title'),
    messages: json.readObjectList('messages', ChatMessage.fromJson),
    createdAt: json.readDateTimeOrNull('createdAt') ?? DateTime.now(),
    updatedAt: json.readDateTimeOrNull('updatedAt') ?? DateTime.now(),
  );

  final String id;

  /// The first question, shortened.
  final String title;
  final List<ChatMessage> messages;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  Conversation copyWith({List<ChatMessage>? messages, DateTime? updatedAt}) =>
      Conversation(
        id: id,
        title: title,
        messages: messages ?? this.messages,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  JsonMap toJson() => {
    'id': id,
    'title': title,
    'messages': [for (final m in messages) m.toJson()],
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  static String titleFrom(String question) {
    final singleLine = question.replaceAll(RegExp(r'\s+'), ' ').trim();
    return singleLine.length <= 60
        ? singleLine
        : '${singleLine.substring(0, 57).trimRight()}…';
  }
}

/// Builds the prompt sent to the stateless `/api/gemini/ask` endpoint.
/// Up to the last [maxExchanges] answered exchanges are included as context
/// so follow-up questions ("and for wheat?") make sense.
String buildPromptWithContext(
  List<ChatMessage> history,
  String question, {
  int maxExchanges = 3,
  int maxAnswerLength = 600,
}) {
  final exchanges = <(String, String)>[];
  for (
    var i = history.length - 1;
    i > 0 && exchanges.length < maxExchanges;
    i--
  ) {
    final answer = history[i];
    final asked = history[i - 1];
    if (answer.role == ChatRole.assistant &&
        asked.role == ChatRole.user &&
        asked.status == MessageStatus.sent) {
      exchanges.insert(0, (asked.text, answer.text));
      i--;
    }
  }
  if (exchanges.isEmpty) return question;

  String shorten(String text) => text.length <= maxAnswerLength
      ? text
      : '${text.substring(0, maxAnswerLength)}…';

  final buffer = StringBuffer('Previous conversation (for context):\n');
  for (final (asked, answer) in exchanges) {
    buffer
      ..writeln('Farmer: ${shorten(asked)}')
      ..writeln('AbbabiyoAI: ${shorten(answer)}');
  }
  buffer
    ..writeln()
    ..write('Farmer\'s new question: $question');
  return buffer.toString();
}

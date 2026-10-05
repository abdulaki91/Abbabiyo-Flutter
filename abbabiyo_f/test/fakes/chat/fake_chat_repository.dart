import 'package:dio/dio.dart';

import 'package:abbabiyo_f/core/network/api_exception.dart';

import 'package:abbabiyo_f/features/chat/data/chat_repository.dart';

import 'chat_test_data.dart';

/// Keyword-based farming answers for tests.
final class FakeChatRepository implements ChatRepository {
  const FakeChatRepository();

  @override
  Future<String> ask(
    String prompt, {
    required String languageCode,
    CancelToken? cancelToken,
  }) async {
    if (cancelToken?.isCancelled ?? false) {
      throw const ApiException(ApiErrorCode.cancelled);
    }
    return ChatTestData.answerFor(prompt, languageCode);
  }
}

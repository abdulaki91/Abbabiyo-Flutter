import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/mock_delay.dart';
import 'chat_repository.dart';
import 'mock/chat_mock_data.dart';

/// Keyword-based farming answers for demo mode.
final class MockChatRepository implements ChatRepository {
  const MockChatRepository();

  @override
  Future<String> ask(
    String prompt, {
    required String languageCode,
    CancelToken? cancelToken,
  }) async {
    await MockDelay.long();
    if (cancelToken?.isCancelled ?? false) {
      throw const ApiException(ApiErrorCode.cancelled);
    }
    return ChatMockData.answerFor(prompt, languageCode);
  }
}

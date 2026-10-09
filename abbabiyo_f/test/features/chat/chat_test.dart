import 'package:abbabiyo/core/network/api_client.dart';
import 'package:abbabiyo/core/network/api_exception.dart';
import 'package:abbabiyo/core/storage/key_value_store.dart';
import 'package:abbabiyo/core/storage/session_store.dart';
import 'package:abbabiyo/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo/features/chat/data/chat_repository.dart';
import 'package:abbabiyo/features/chat/models/chat_models.dart';
import 'package:abbabiyo/features/chat/providers/chat_providers.dart';
import 'package:abbabiyo/features/chat/screens/chat_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/pump_app.dart';

final class _FlakyChat implements ChatRepository {
  _FlakyChat({this.failures = 0});

  int failures;
  final prompts = <String>[];

  @override
  Future<String> ask(
    String prompt, {
    required String languageCode,
    CancelToken? cancelToken,
  }) async {
    prompts.add(prompt);
    if (failures > 0) {
      failures--;
      throw const ApiException(ApiErrorCode.aiRateLimited);
    }
    return 'Answer ${prompts.length}';
  }
}

ChatMessage _msg(ChatRole role, String text) =>
    ChatMessage(id: text, role: role, text: text, createdAt: DateTime(2026));

void main() {
  group('buildPromptWithContext', () {
    test('returns the question when there is no history', () {
      expect(buildPromptWithContext(const [], 'Hi'), 'Hi');
    });

    test('includes the last answered exchanges', () {
      final prompt = buildPromptWithContext([
        _msg(ChatRole.user, 'When to plant teff?'),
        _msg(ChatRole.assistant, 'Late June.'),
      ], 'And wheat?');
      expect(prompt, contains('Farmer: When to plant teff?'));
      expect(prompt, contains('AbbabiyoAI: Late June.'));
      expect(prompt, endsWith("Farmer's new question: And wheat?"));
    });
  });

  test('ApiChatRepository posts to the ask endpoint as the user', () async {
    final adapter = FakeHttpAdapter({
      'POST /gemini/ask': FakeResponse.ok({'response': '**Plant early**'}),
    });
    final tokens = TokenHolder()..token = 'secret';
    final repository = ApiChatRepository(
      ApiClient(dio: fakeDio(adapter), tokens: tokens),
      timeout: const Duration(seconds: 5),
    );

    final answer = await repository.ask('Hi', languageCode: 'am');
    expect(answer, '**Plant early**');
    expect(adapter.requests.single.data, {'prompt': 'Hi', 'language': 'am'});
    // The backend limits AI requests per signed-in user.
    expect(adapter.requests.single.headers['Authorization'], 'Bearer secret');

    adapter.routes['POST /gemini/ask'] = FakeResponse.ok({'response': ''});
    expect(
      () => repository.ask('Hi', languageCode: 'en'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          ApiErrorCode.aiFailed,
        ),
      ),
    );
  });

  group('ChatController', () {
    late InMemoryKeyValueStore store;

    ProviderContainer container(ChatRepository repository) {
      store = InMemoryKeyValueStore();
      final c = ProviderContainer(
        overrides: [
          ...baseOverrides(
            keyValueStore: store,
            repositories: fakeRepositoryOverrides(chat: repository),
          ),
          currentUserIdProvider.overrideWithValue(3),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('sending stores the question and the answer', () async {
      final repository = _FlakyChat();
      final c = container(repository);
      await c
          .read(chatControllerProvider.notifier)
          .send('  How to grow teff? ');

      final state = c.read(chatControllerProvider);
      expect(state.isSending, isFalse);
      expect(state.active?.title, 'How to grow teff?');
      expect(state.active?.messages.map((m) => m.text), [
        'How to grow teff?',
        'Answer 1',
      ]);
      // Persisted for this user.
      expect(ConversationStore(store).load(3).single.messages, hasLength(2));
      expect(ConversationStore(store).load(4), isEmpty);
    });

    test('failed questions can be retried', () async {
      final repository = _FlakyChat(failures: 1);
      final c = container(repository);
      final controller = c.read(chatControllerProvider.notifier);

      await controller.send('Fertilizer for wheat?');
      final failed = c.read(chatControllerProvider).active!.messages.single;
      expect(failed.status, MessageStatus.failed);
      expect(failed.errorCode, ApiErrorCode.aiRateLimited);

      await controller.retry(failed.id);
      final messages = c.read(chatControllerProvider).active!.messages;
      expect(messages.first.status, MessageStatus.sent);
      expect(messages.last.text, 'Answer 2');
    });

    test('follow-up questions carry context', () async {
      final repository = _FlakyChat();
      final c = container(repository);
      final controller = c.read(chatControllerProvider.notifier);
      await controller.send('When to plant teff?');
      await controller.send('And wheat?');
      expect(repository.prompts.last, contains('When to plant teff?'));
    });
  });

  group('ChatScreen', () {
    testWidgets('shows suggestions and answers a tapped one', (tester) async {
      await pumpApp(
        tester,
        const ChatScreen(),
        overrides: [currentUserIdProvider.overrideWithValue(1)],
      );
      expect(find.text(enL10n.chatGreetingTitle), findsOneWidget);

      await tester.tap(find.text(enL10n.chatSuggestionTeff));
      await tester.pumpAndSettle();

      // The question scrolls above the (long) answer in the reversed list.
      expect(
        find.text(enL10n.chatSuggestionTeff, skipOffstage: false),
        findsOneWidget,
      );
      // The mock answer about teff is rendered as Markdown.
      expect(
        find.textContaining('Meher season', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('sends the initial prompt once', (tester) async {
      final repository = _FlakyChat();
      await pumpApp(
        tester,
        const ChatScreen(initialPrompt: 'Is my maize sick?', promptId: '1'),
        repositories: fakeRepositoryOverrides(chat: repository),
        overrides: [currentUserIdProvider.overrideWithValue(1)],
      );
      await tester.pumpAndSettle();
      expect(repository.prompts, ['Is my maize sick?']);
      expect(find.text('Answer 1', findRichText: true), findsOneWidget);
    });
  });
}

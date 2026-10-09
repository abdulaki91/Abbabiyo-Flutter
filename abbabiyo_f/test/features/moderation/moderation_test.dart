import 'package:abbabiyo/core/network/api_client.dart';
import 'package:abbabiyo/core/network/api_exception.dart';
import 'package:abbabiyo/core/storage/key_value_store.dart';
import 'package:abbabiyo/core/storage/session_store.dart';
import 'package:abbabiyo/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo/features/community/models/post.dart';
import 'package:abbabiyo/features/community/providers/community_providers.dart';
import 'package:abbabiyo/features/community/screens/community_screen.dart';
import 'package:abbabiyo/features/community/screens/post_editor_screen.dart';
import 'package:abbabiyo/features/community/widgets/post_card.dart';
import 'package:abbabiyo/features/moderation/data/moderation_api_repository.dart';
import 'package:abbabiyo/features/moderation/models/moderation.dart';
import 'package:abbabiyo/features/moderation/providers/moderation_providers.dart';
import 'package:abbabiyo/features/moderation/screens/blocked_users_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/moderation/fake_moderation_repository.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/pump_app.dart';

void main() {
  test('API repository sends reports and blocks', () async {
    final adapter = FakeHttpAdapter({
      'POST /reports': FakeResponse.ok({
        'reported': true,
        'alreadyReported': false,
        'hidden': true,
      }, statusCode: 201),
      'POST /users/12/block': FakeResponse.ok({'blocked': true}),
      'DELETE /users/12/block': FakeResponse.ok({'blocked': false}),
      'GET /users/blocked': FakeResponse.ok({
        'users': [
          {
            'id': 12,
            'name': 'Tigist Alemu',
            'profilePicture': '',
            'blockedAt': '2026-10-09T08:00:00.000Z',
          },
        ],
      }),
    });
    final repository = ApiModerationRepository(
      ApiClient(dio: fakeDio(adapter), tokens: TokenHolder()..token = 't'),
    );

    final result = await repository.report(
      const ReportTarget.comment(503),
      ReportReason.misinformation,
      details: '  Wrong dose  ',
    );
    expect(result.hidden, isTrue);
    expect(adapter.requests.single.data, {
      'targetType': 'comment',
      'targetId': 503,
      'reason': 'misinformation',
      'details': 'Wrong dose',
    });
    expect(adapter.requests.single.headers['Authorization'], 'Bearer t');

    await repository.blockUser(12);
    await repository.unblockUser(12);
    final blocked = await repository.fetchBlockedUsers();
    expect(blocked.single.name, 'Tigist Alemu');
    expect(
      blocked.single.blockedAt!.isAtSameMomentAs(DateTime.utc(2026, 10, 9, 8)),
      isTrue,
    );
  });

  test('the backend ban maps to communityBanned', () {
    expect(
      ApiErrorMapper.fromResponse(
        403,
        'You can no longer post in the community',
        errorCode: 'COMMUNITY_BANNED',
      ),
      ApiErrorCode.communityBanned,
    );
  });

  group('blocking', () {
    late FakeModerationRepository moderation;
    late ProviderContainer container;

    setUp(() {
      moderation = FakeModerationRepository();
      container = ProviderContainer(
        overrides: [
          ...baseOverrides(
            repositories: fakeRepositoryOverrides(moderation: moderation),
          ),
          currentUserIdProvider.overrideWithValue(1),
        ],
      );
      addTearDown(container.dispose);
    });

    test('removes the user\'s posts from the feed at once', () async {
      final feed = await container.read(communityFeedProvider.future);
      final tigist = feed.posts.firstWhere((p) => p.author.id == 12).author;

      await container.read(blockedUsersProvider.future);
      await container.read(blockedUsersProvider.notifier).block(tigist);

      final posts = container.read(communityFeedProvider).value!.posts;
      expect(posts.where((p) => p.author.id == 12), isEmpty);
      expect(posts, isNotEmpty);
      expect(container.read(blockedUsersProvider).value!.single.id, 12);
      expect(moderation.blocked.single.id, 12);
    });

    test('unblocking removes the user from the list', () async {
      await container
          .read(blockedUsersProvider.notifier)
          .block(const PostAuthor(id: 15, name: 'Dawit Mekonnen'));
      await container.read(blockedUsersProvider.future);
      await container.read(blockedUsersProvider.notifier).unblock(15);
      expect(container.read(blockedUsersProvider).value, isEmpty);
      expect(moderation.blocked, isEmpty);
    });
  });

  testWidgets('reporting a post from the feed sends the chosen reason', (
    tester,
  ) async {
    final moderation = FakeModerationRepository();
    await pumpApp(
      tester,
      const CommunityScreen(),
      repositories: fakeRepositoryOverrides(moderation: moderation),
      overrides: [currentUserIdProvider.overrideWithValue(1)],
    );
    await tester.pumpAndSettle();

    // Post 112 (newest) is by another user: its menu offers report/block.
    final card = find.byWidgetPredicate(
      (w) => w is PostCard && w.post.id == 112,
    );
    await tester.tap(
      find.descendant(
        of: card,
        matching: find.byTooltip(enL10n.communityPostOptions),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(enL10n.moderationBlockUser('Lemma Tolosa')), findsOne);
    await tester.tap(find.text(enL10n.moderationReportPost));
    await tester.pumpAndSettle();

    await tester.tap(find.text(enL10n.moderationReasonSpam));
    await tester.pumpAndSettle();
    await tester.tap(find.text(enL10n.moderationReportSubmit));
    await tester.pumpAndSettle();

    final (target, reason, _) = moderation.reports.single;
    expect(target, const ReportTarget.post(112));
    expect(reason, ReportReason.spam);
    expect(find.text(enL10n.moderationReportSent), findsOneWidget);
  });

  testWidgets('own posts offer no report or block', (tester) async {
    await pumpApp(
      tester,
      Scaffold(
        body: PostCard(
          post: Post(
            id: 1,
            text: 'Mine',
            author: const PostAuthor(id: 1, name: 'Chaltu'),
            createdAt: DateTime(2026),
            hidden: true,
          ),
          currentUserId: 1,
          onLike: () {},
          onDelete: () {},
          onReport: () {},
          onBlock: () {},
        ),
      ),
    );
    await tester.tap(find.byTooltip(enL10n.communityPostOptions));
    await tester.pumpAndSettle();
    expect(find.text(enL10n.communityDeletePost), findsOneWidget);
    expect(find.text(enL10n.moderationReportPost), findsNothing);
    // A hidden post is marked for its author.
    expect(find.text(enL10n.moderationUnderReview), findsOneWidget);
  });

  testWidgets('the community rules are asked once, before the first post', (
    tester,
  ) async {
    final store = InMemoryKeyValueStore({
      StorageKeys.language: 'en',
      StorageKeys.onboardingCompleted: true,
    });
    await pumpApp(
      tester,
      const PostEditorScreen(),
      keyValueStore: store,
      overrides: [currentUserIdProvider.overrideWithValue(1)],
    );
    await tester.enterText(find.byType(TextField), 'Rain expected this week');
    await tester.pump();
    await tester.tap(find.text(enL10n.communityPublish));
    await tester.pumpAndSettle();

    expect(find.text(enL10n.guidelinesTitle), findsOneWidget);
    await tester.tap(find.text(enL10n.commonCancel));
    await tester.pumpAndSettle();
    // Declined: nothing was published, the editor is still open.
    expect(find.text('Rain expected this week'), findsOneWidget);
    expect(
      store.getBool(
        StorageKeys.forUser(StorageKeys.communityGuidelinesAccepted, 1),
      ),
      isNull,
    );

    await tester.tap(find.text(enL10n.communityPublish));
    await tester.pumpAndSettle();
    await tester.tap(find.text(enL10n.guidelinesAgree));
    await tester.pumpAndSettle();
    expect(
      store.getBool(
        StorageKeys.forUser(StorageKeys.communityGuidelinesAccepted, 1),
      ),
      isTrue,
    );
  });

  testWidgets('blocked users can be unblocked', (tester) async {
    final moderation = FakeModerationRepository(
      blocked: const [BlockedUser(id: 12, name: 'Tigist Alemu')],
    );
    await pumpApp(
      tester,
      const BlockedUsersScreen(),
      repositories: fakeRepositoryOverrides(moderation: moderation),
      overrides: [currentUserIdProvider.overrideWithValue(1)],
    );
    await tester.pumpAndSettle();
    expect(find.text('Tigist Alemu'), findsOneWidget);

    await tester.tap(find.text(enL10n.moderationUnblock));
    await tester.pumpAndSettle();
    expect(moderation.blocked, isEmpty);
    expect(find.text(enL10n.moderationBlockedUsersEmpty), findsOneWidget);
  });
}

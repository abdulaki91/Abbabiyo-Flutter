import 'package:abbabiyo_f/core/network/api_client.dart';
import 'package:abbabiyo_f/core/network/api_exception.dart';
import 'package:abbabiyo_f/core/storage/session_store.dart';
import 'package:abbabiyo_f/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo_f/features/community/data/community_api_repository.dart';
import 'package:abbabiyo_f/features/community/data/community_mock_repository.dart';
import 'package:abbabiyo_f/features/community/models/post.dart';
import 'package:abbabiyo_f/features/community/providers/community_providers.dart';
import 'package:abbabiyo_f/features/community/screens/community_screen.dart';
import 'package:abbabiyo_f/features/community/screens/post_detail_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/pump_app.dart';

const _postJson = {
  'id': 12,
  'text': 'Teff harvest done',
  'image': '',
  'author': {'id': 3, 'name': 'Abebe', 'profilePicture': ''},
  'likes': [1, 5],
  'commentCount': 4,
  'createdAt': '2026-10-01T10:00:00.000Z',
  'updatedAt': '2026-10-01T10:00:00.000Z',
};

/// Mock repository whose like endpoint fails.
final class _FailingLikes extends MockCommunityRepository {
  _FailingLikes() : super(me: const PostAuthor(id: 1, name: 'Chaltu'));

  @override
  Future<LikeResult> toggleLike(int postId) async =>
      throw const ApiException(ApiErrorCode.network);
}

void main() {
  test('Post parses the feed shape and keeps commentCount on merge', () {
    final post = Post.fromJson(_postJson);
    expect(post.likeCount, 2);
    expect(post.likedBy(5), isTrue);
    expect(post.hasImage, isFalse);
    expect(post.commentCount, 4);

    final server = Post.fromJson({
      ..._postJson,
      'commentCount': null,
      'likes': [1],
    });
    expect(post.mergeServer(server).commentCount, 4);
    expect(post.mergeServer(server).likeCount, 1);
  });

  test('API repository follows the backend quirks', () async {
    final adapter = FakeHttpAdapter({
      'POST /posts/12/like': FakeResponse.ok({
        'post': _postJson,
        'likeCount': 2,
        'liked': true,
      }),
      'PUT /comments/9': FakeResponse.ok({
        'comment': {
          'id': 9,
          'text': 'Edited',
          'postId': 12,
          'author': {'id': 1, 'name': 'Chaltu'},
        },
      }),
      'GET /posts': FakeResponse.ok({
        'posts': [_postJson],
      }),
    });
    final repository = ApiCommunityRepository(
      ApiClient(dio: fakeDio(adapter), tokens: TokenHolder()),
    );

    final like = await repository.toggleLike(12);
    expect(like.liked, isTrue);
    expect(like.post.id, 12);

    final comment = await repository.updateComment(
      9,
      postId: 12,
      text: 'Edited',
    );
    expect(comment.text, 'Edited');
    // The backend validator requires postId even for edits.
    expect(adapter.requests[1].data, {'postId': 12, 'text': 'Edited'});

    final feed = await repository.fetchFeed(limit: 20, offset: 40);
    expect(feed.single.text, 'Teff harvest done');
    expect(adapter.requests.last.queryParameters, {'limit': 20, 'offset': 40});
  });

  group('CommunityFeedNotifier', () {
    ProviderContainer container({MockCommunityRepository? repository}) {
      final c = ProviderContainer(
        overrides: [
          ...baseOverrides(),
          currentUserIdProvider.overrideWithValue(1),
          if (repository != null)
            communityRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('loads the feed and paginates without duplicates', () async {
      final c = container();
      final first = await c.read(communityFeedProvider.future);
      expect(first.posts, isNotEmpty);
      expect(first.hasMore, isFalse, reason: 'mock data has fewer than 20');
      await c.read(communityFeedProvider.notifier).loadMore();
      expect(
        c.read(communityFeedProvider).value!.posts.length,
        first.posts.length,
      );
    });

    test('a failed like is rolled back', () async {
      final c = container(repository: _FailingLikes());
      final feed = await c.read(communityFeedProvider.future);
      final post = feed.posts.first;

      await expectLater(
        c.read(communityFeedProvider.notifier).toggleLike(post),
        throwsA(isA<ApiException>()),
      );
      final after = c.read(communityFeedProvider).value!.posts.first;
      expect(after.likes, post.likes);
    });

    test('a successful like is applied', () async {
      final c = container();
      final feed = await c.read(communityFeedProvider.future);
      final post = feed.posts.firstWhere((p) => !p.likedBy(1));
      await c.read(communityFeedProvider.notifier).toggleLike(post);
      final updated = c
          .read(communityFeedProvider)
          .value!
          .posts
          .firstWhere((p) => p.id == post.id);
      expect(updated.likedBy(1), isTrue);
    });
  });

  testWidgets('community screen shows the feed', (tester) async {
    await pumpApp(
      tester,
      const CommunityScreen(),
      overrides: [currentUserIdProvider.overrideWithValue(1)],
    );
    await tester.pumpAndSettle();
    expect(find.text(enL10n.communityComposerPrompt), findsOneWidget);
    expect(find.text('Tigist Alemu'), findsWidgets);
  });

  testWidgets('adding a comment updates the list and the count', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const PostDetailScreen(postId: 109),
      overrides: [currentUserIdProvider.overrideWithValue(1)],
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Melkassa-2'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, enL10n.communityWriteComment),
      'Thanks, I will try it!',
    );
    await tester.tap(find.byTooltip(enL10n.communitySendComment));
    await tester.pumpAndSettle();

    expect(find.text('Thanks, I will try it!'), findsOneWidget);
    expect(find.text(enL10n.communityCommentPosted), findsOneWidget);
  });
}

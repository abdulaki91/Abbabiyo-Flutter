import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/community_api_repository.dart';
import '../data/community_mock_repository.dart';
import '../data/community_repository.dart';
import '../models/post.dart';

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  if (ref.watch(appConfigProvider).useMockData) {
    final userId = ref.watch(currentUserIdProvider) ?? 1;
    final user = ref.read(currentUserProvider);
    return MockCommunityRepository(
      me: PostAuthor(
        id: userId,
        name: user?.name ?? 'Farmer',
        profilePicture: user?.profilePicture ?? '',
      ),
    );
  }
  return ApiCommunityRepository(ref.watch(apiClientProvider));
});

const feedPageSize = 20;

@immutable
final class FeedState {
  const FeedState({
    required this.posts,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<Post> posts;
  final bool hasMore;
  final bool isLoadingMore;
  final Object? loadMoreError;

  FeedState copyWith({
    List<Post>? posts,
    bool? hasMore,
    bool? isLoadingMore,
    ValueGetter<Object?>? loadMoreError,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: loadMoreError != null
          ? loadMoreError()
          : this.loadMoreError,
    );
  }
}

/// The community feed with pagination and optimistic likes.
final class CommunityFeedNotifier extends AsyncNotifier<FeedState> {
  CommunityRepository get _repository => ref.read(communityRepositoryProvider);

  @override
  Future<FeedState> build() async {
    final posts = await ref
        .watch(communityRepositoryProvider)
        .fetchFeed(limit: feedPageSize);
    return FeedState(posts: posts, hasMore: posts.length == feedPageSize);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The error is shown through the provider state.
    }
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;
    state = AsyncData(
      current.copyWith(isLoadingMore: true, loadMoreError: () => null),
    );
    try {
      final page = await _repository.fetchFeed(
        limit: feedPageSize,
        offset: current.posts.length,
      );
      if (!ref.mounted) return;
      final known = {for (final p in current.posts) p.id};
      state = AsyncData(
        current.copyWith(
          posts: [
            ...current.posts,
            ...page.where((p) => !known.contains(p.id)),
          ],
          hasMore: page.length == feedPageSize,
          isLoadingMore: false,
        ),
      );
    } on Object catch (error) {
      if (!ref.mounted) return;
      state = AsyncData(
        current.copyWith(isLoadingMore: false, loadMoreError: () => error),
      );
    }
  }

  /// Likes/unlikes [post] immediately, then confirms with the server
  /// (rolling back on failure). Returns the final post.
  Future<Post> toggleLike(Post post) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return post;
    final optimistic = post.toggledLikeBy(userId);
    replacePost(optimistic);
    try {
      final result = await _repository.toggleLike(post.id);
      final confirmed = optimistic.copyWith(likes: result.post.likes);
      if (ref.mounted) replacePost(confirmed);
      return confirmed;
    } on Object {
      if (ref.mounted) replacePost(post);
      rethrow;
    }
  }

  Future<void> deletePost(int postId) async {
    await _repository.deletePost(postId);
    if (!ref.mounted) return;
    _update((posts) => posts.where((p) => p.id != postId).toList());
    if (ref.exists(myPostsProvider)) {
      ref.read(myPostsProvider.notifier).remove(postId);
    }
  }

  /// Inserts a new post at the top or replaces an existing one.
  void upsertPost(Post post) {
    final posts = state.value?.posts ?? const <Post>[];
    final exists = posts.any((p) => p.id == post.id);
    if (exists) {
      replacePost(post);
    } else {
      _update((list) => [post, ...list]);
      if (ref.exists(myPostsProvider)) {
        ref.read(myPostsProvider.notifier).insert(post);
      }
    }
  }

  /// Replaces [post] wherever it is shown (feed and my posts).
  void replacePost(Post post) {
    _update(
      (posts) => [
        for (final p in posts) p.id == post.id ? p.mergeServer(post) : p,
      ],
    );
    if (ref.exists(myPostsProvider)) {
      ref.read(myPostsProvider.notifier).replace(post);
    }
  }

  void adjustCommentCount(int postId, int delta) {
    _update(
      (posts) => [
        for (final p in posts)
          p.id == postId && p.commentCount != null
              ? p.copyWith(
                  commentCount: (p.commentCount! + delta).clamp(0, 1 << 30),
                )
              : p,
      ],
    );
  }

  Post? cachedPost(int postId) {
    for (final post in state.value?.posts ?? const <Post>[]) {
      if (post.id == postId) return post;
    }
    return null;
  }

  void _update(List<Post> Function(List<Post> posts) transform) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(posts: transform(current.posts)));
  }
}

final communityFeedProvider =
    AsyncNotifierProvider<CommunityFeedNotifier, FeedState>(
      CommunityFeedNotifier.new,
    );

/// The signed-in user's posts (profile, recent activity, notifications).
final class MyPostsNotifier extends AsyncNotifier<List<Post>> {
  @override
  Future<List<Post>> build() async {
    if (ref.watch(currentUserIdProvider) == null) return const [];
    return ref.watch(communityRepositoryProvider).fetchMyPosts();
  }

  void insert(Post post) {
    final posts = state.value;
    if (posts != null) state = AsyncData([post, ...posts]);
  }

  void replace(Post post) {
    final posts = state.value;
    if (posts == null) return;
    state = AsyncData([
      for (final p in posts) p.id == post.id ? p.mergeServer(post) : p,
    ]);
  }

  void remove(int postId) {
    final posts = state.value;
    if (posts == null) return;
    state = AsyncData(posts.where((p) => p.id != postId).toList());
  }
}

final myPostsProvider = AsyncNotifierProvider<MyPostsNotifier, List<Post>>(
  MyPostsNotifier.new,
);

/// One post, from the feed cache when possible.
final class PostDetailNotifier extends AsyncNotifier<Post> {
  PostDetailNotifier(this.postId);

  final int postId;

  @override
  Future<Post> build() async {
    final cached = ref.read(communityFeedProvider.notifier).cachedPost(postId);
    if (cached != null) return cached;
    return ref.watch(communityRepositoryProvider).fetchPost(postId);
  }

  Future<void> toggleLike() async {
    final post = state.value;
    if (post == null) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId != null) state = AsyncData(post.toggledLikeBy(userId));
    try {
      final updated = await ref
          .read(communityFeedProvider.notifier)
          .toggleLike(post);
      if (ref.mounted) state = AsyncData(updated);
    } on Object {
      if (ref.mounted) state = AsyncData(post);
      rethrow;
    }
  }

  void adjustCommentCount(int delta) {
    final post = state.value;
    if (post?.commentCount == null) return;
    state = AsyncData(
      post!.copyWith(
        commentCount: (post.commentCount! + delta).clamp(0, 1 << 30),
      ),
    );
  }
}

final postDetailProvider = AsyncNotifierProvider.autoDispose
    .family<PostDetailNotifier, Post, int>(PostDetailNotifier.new);

/// Comments of a post (oldest first).
final class CommentsNotifier extends AsyncNotifier<List<Comment>> {
  CommentsNotifier(this.postId);

  final int postId;

  CommunityRepository get _repository => ref.read(communityRepositoryProvider);

  @override
  Future<List<Comment>> build() =>
      ref.watch(communityRepositoryProvider).fetchComments(postId);

  Future<void> add(String text) async {
    final comment = await _repository.addComment(postId: postId, text: text);
    if (!ref.mounted) return;
    state = AsyncData([...?state.value, comment]);
    _adjustCounts(1);
  }

  Future<void> edit(int commentId, String text) async {
    final updated = await _repository.updateComment(
      commentId,
      postId: postId,
      text: text,
    );
    if (!ref.mounted) return;
    state = AsyncData([
      for (final c in state.value ?? const <Comment>[])
        c.id == commentId
            ? c.copyWith(text: updated.text, updatedAt: updated.updatedAt)
            : c,
    ]);
  }

  Future<void> delete(int commentId) async {
    await _repository.deleteComment(commentId);
    if (!ref.mounted) return;
    state = AsyncData(
      (state.value ?? const <Comment>[])
          .where((c) => c.id != commentId)
          .toList(),
    );
    _adjustCounts(-1);
  }

  void _adjustCounts(int delta) {
    ref.read(communityFeedProvider.notifier).adjustCommentCount(postId, delta);
    if (ref.exists(postDetailProvider(postId))) {
      ref.read(postDetailProvider(postId).notifier).adjustCommentCount(delta);
    }
  }
}

final commentsProvider = AsyncNotifierProvider.autoDispose
    .family<CommentsNotifier, List<Comment>, int>(CommentsNotifier.new);

/// Submission state of the post editor.
@immutable
final class PostEditorState {
  const PostEditorState({this.isSubmitting = false, this.progress});

  final bool isSubmitting;

  /// Upload progress 0..1 when known.
  final double? progress;
}

final class PostEditorController extends Notifier<PostEditorState> {
  @override
  PostEditorState build() => const PostEditorState();

  /// Creates ([postId] null) or updates a post. Returns the saved post.
  Future<Post> submit({
    int? postId,
    required String text,
    String? imagePath,
  }) async {
    state = const PostEditorState(isSubmitting: true, progress: 0);
    void onProgress(int sent, int total) {
      if (ref.mounted && total > 0) {
        state = PostEditorState(isSubmitting: true, progress: sent / total);
      }
    }

    try {
      final repository = ref.read(communityRepositoryProvider);
      final post = postId == null
          ? await repository.createPost(
              text: text,
              imagePath: imagePath,
              onSendProgress: onProgress,
            )
          : await repository.updatePost(
              postId,
              text: text,
              imagePath: imagePath,
              onSendProgress: onProgress,
            );
      if (ref.mounted) {
        ref.read(communityFeedProvider.notifier).upsertPost(post);
        if (postId != null) ref.invalidate(postDetailProvider(postId));
      }
      return post;
    } finally {
      if (ref.mounted) state = const PostEditorState();
    }
  }
}

final postEditorProvider =
    NotifierProvider.autoDispose<PostEditorController, PostEditorState>(
      PostEditorController.new,
    );

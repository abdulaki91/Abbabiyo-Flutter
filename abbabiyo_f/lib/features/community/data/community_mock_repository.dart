import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/mock_delay.dart';
import '../models/post.dart';
import 'community_repository.dart';
import 'mock/community_mock_data.dart';

/// In-memory community for demo mode and tests.
class MockCommunityRepository implements CommunityRepository {
  MockCommunityRepository({required this.me, DateTime? now})
    : _posts = CommunityMockData.posts(now ?? DateTime.now()),
      _comments = CommunityMockData.comments(now ?? DateTime.now());

  /// The signed-in user (author of new posts and comments).
  final PostAuthor me;
  final List<Post> _posts;
  final Map<int, List<Comment>> _comments;
  var _nextId = 1000;

  Post _withCount(Post post) =>
      post.copyWith(commentCount: _comments[post.id]?.length ?? 0);

  Post _find(int postId) => _posts.firstWhere(
    (p) => p.id == postId,
    orElse: () => throw const ApiException(
      ApiErrorCode.notFound,
      message: 'Post not found',
    ),
  );

  @override
  Future<List<Post>> fetchFeed({int limit = 20, int offset = 0}) async {
    await MockDelay.medium();
    return _posts.skip(offset).take(limit).map(_withCount).toList();
  }

  @override
  Future<Post> fetchPost(int postId) async {
    await MockDelay.short();
    return _find(postId);
  }

  @override
  Future<List<Post>> fetchMyPosts({int limit = 50, int offset = 0}) async {
    await MockDelay.medium();
    return _posts
        .where((p) => p.author.id == me.id)
        .skip(offset)
        .take(limit)
        .toList();
  }

  @override
  Future<Post> createPost({
    required String text,
    String? imagePath,
    ProgressCallback? onSendProgress,
  }) async {
    for (var i = 1; i <= 5; i++) {
      await MockDelay.short();
      onSendProgress?.call(i, 5);
    }
    final now = DateTime.now();
    final post = Post(
      id: _nextId++,
      text: text,
      author: me,
      createdAt: now,
      updatedAt: now,
      commentCount: 0,
    );
    _posts.insert(0, post);
    return post;
  }

  @override
  Future<Post> updatePost(
    int postId, {
    required String text,
    String? imagePath,
    ProgressCallback? onSendProgress,
  }) async {
    await MockDelay.medium();
    onSendProgress?.call(1, 1);
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) throw const ApiException(ApiErrorCode.notFound);
    final updated = _posts[index].copyWith(
      text: text,
      updatedAt: DateTime.now(),
    );
    _posts[index] = updated;
    return updated;
  }

  @override
  Future<void> deletePost(int postId) async {
    await MockDelay.short();
    _posts.removeWhere((p) => p.id == postId);
    _comments.remove(postId);
  }

  @override
  Future<LikeResult> toggleLike(int postId) async {
    await MockDelay.short();
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) throw const ApiException(ApiErrorCode.notFound);
    final updated = _posts[index].toggledLikeBy(me.id);
    _posts[index] = updated;
    return LikeResult(
      post: updated,
      likeCount: updated.likeCount,
      liked: updated.likedBy(me.id),
    );
  }

  @override
  Future<List<Comment>> fetchComments(int postId) async {
    await MockDelay.short();
    return [...?_comments[postId]];
  }

  @override
  Future<Comment> addComment({
    required int postId,
    required String text,
  }) async {
    await MockDelay.short();
    _find(postId);
    final now = DateTime.now();
    final comment = Comment(
      id: _nextId++,
      text: text,
      postId: postId,
      author: me,
      createdAt: now,
      updatedAt: now,
    );
    (_comments[postId] ??= []).add(comment);
    return comment;
  }

  @override
  Future<Comment> updateComment(
    int commentId, {
    required int postId,
    required String text,
  }) async {
    await MockDelay.short();
    final list = _comments[postId] ?? [];
    final index = list.indexWhere((c) => c.id == commentId);
    if (index == -1) throw const ApiException(ApiErrorCode.notFound);
    final updated = list[index].copyWith(text: text, updatedAt: DateTime.now());
    list[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteComment(int commentId) async {
    await MockDelay.short();
    for (final list in _comments.values) {
      list.removeWhere((c) => c.id == commentId);
    }
  }
}

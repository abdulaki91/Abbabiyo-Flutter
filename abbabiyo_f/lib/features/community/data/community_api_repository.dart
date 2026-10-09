import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/json.dart';
import '../../../core/network/multipart.dart';
import '../models/post.dart';
import 'community_repository.dart';

/// `/api/posts` and `/api/comments` (CONTRACT.md §6). Response wrapping is
/// inconsistent between endpoints; each method parses what its endpoint
/// actually returns. Reads are public but send the token, so the backend
/// leaves out content by users the signed-in user blocked.
final class ApiCommunityRepository implements CommunityRepository {
  ApiCommunityRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<Post>> fetchFeed({int limit = 20, int offset = 0}) async {
    final data = await _client.get(
      '/posts',
      query: {'limit': limit, 'offset': offset},
    );
    return asJsonMap(data).readObjectList('posts', Post.fromJson);
  }

  @override
  Future<Post> fetchPost(int postId) async {
    final data = await _client.get('/posts/$postId');
    return Post.fromJson(asJsonMap(data).readMapOrNull('post') ?? const {});
  }

  @override
  Future<List<Post>> fetchMyPosts({int limit = 50, int offset = 0}) async {
    final data = await _client.get(
      '/posts/author/me',
      query: {'limit': limit, 'offset': offset},
    );
    return asJsonMap(data).readObjectList('posts', Post.fromJson);
  }

  @override
  Future<Post> createPost({
    required String text,
    String? imagePath,
    ProgressCallback? onSendProgress,
  }) async {
    final form = FormData.fromMap({
      'text': text,
      if (imagePath != null) 'image': await imageMultipartFile(imagePath),
    });
    final data = await _client.post(
      '/posts',
      body: form,
      onSendProgress: onSendProgress,
    );
    // Create returns the post itself (not wrapped in {post}).
    return Post.fromJson(asJsonMap(data));
  }

  @override
  Future<Post> updatePost(
    int postId, {
    required String text,
    String? imagePath,
    ProgressCallback? onSendProgress,
  }) async {
    final form = FormData.fromMap({
      'text': text,
      if (imagePath != null) 'image': await imageMultipartFile(imagePath),
    });
    final data = await _client.put(
      '/posts/$postId',
      body: form,
      onSendProgress: onSendProgress,
    );
    return Post.fromJson(asJsonMap(data).readMapOrNull('post') ?? const {});
  }

  @override
  Future<void> deletePost(int postId) => _client.delete('/posts/$postId');

  @override
  Future<LikeResult> toggleLike(int postId) async {
    final json = asJsonMap(await _client.post('/posts/$postId/like'));
    final post = Post.fromJson(json.readMapOrNull('post') ?? const {});
    return LikeResult(
      post: post,
      likeCount: json.readInt('likeCount', post.likeCount),
      liked: json.readBool('liked'),
    );
  }

  @override
  Future<List<Comment>> fetchComments(int postId) async {
    final data = await _client.get('/comments/post/$postId');
    return asJsonMap(data).readObjectList('comments', Comment.fromJson);
  }

  @override
  Future<Comment> addComment({
    required int postId,
    required String text,
  }) async {
    final data = await _client.post(
      '/comments',
      body: {'postId': postId, 'text': text},
    );
    return Comment.fromJson(
      asJsonMap(data).readMapOrNull('comment') ?? const {},
    );
  }

  /// The backend validator requires `postId` in the body even for edits.
  @override
  Future<Comment> updateComment(
    int commentId, {
    required int postId,
    required String text,
  }) async {
    final data = await _client.put(
      '/comments/$commentId',
      body: {'postId': postId, 'text': text},
    );
    return Comment.fromJson(
      asJsonMap(data).readMapOrNull('comment') ?? const {},
    );
  }

  @override
  Future<void> deleteComment(int commentId) =>
      _client.delete('/comments/$commentId');
}

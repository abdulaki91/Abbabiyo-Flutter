import 'package:dio/dio.dart';

import '../models/post.dart';

/// Community posts, likes and comments.
abstract interface class CommunityRepository {
  /// Newest first. `hasMore` is implied by `result.length == limit`.
  Future<List<Post>> fetchFeed({int limit = 20, int offset = 0});

  Future<Post> fetchPost(int postId);

  Future<List<Post>> fetchMyPosts({int limit = 50, int offset = 0});

  Future<Post> createPost({
    required String text,
    String? imagePath,
    ProgressCallback? onSendProgress,
  });

  /// [imagePath] replaces the current image; images cannot be removed.
  Future<Post> updatePost(
    int postId, {
    required String text,
    String? imagePath,
    ProgressCallback? onSendProgress,
  });

  Future<void> deletePost(int postId);

  /// Likes or unlikes (toggle).
  Future<LikeResult> toggleLike(int postId);

  /// Oldest first.
  Future<List<Comment>> fetchComments(int postId);

  Future<Comment> addComment({required int postId, required String text});

  Future<Comment> updateComment(
    int commentId, {
    required int postId,
    required String text,
  });

  Future<void> deleteComment(int commentId);
}

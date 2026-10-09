import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

@immutable
final class PostAuthor {
  const PostAuthor({
    required this.id,
    required this.name,
    this.profilePicture = '',
  });

  factory PostAuthor.fromJson(JsonMap json) => PostAuthor(
    id: json.readInt('id'),
    name: json.readString('name'),
    profilePicture: json.readString('profilePicture'),
  );

  final int id;
  final String name;
  final String profilePicture;
}

/// A community post (CONTRACT.md §6).
@immutable
final class Post {
  const Post({
    required this.id,
    required this.text,
    required this.author,
    required this.createdAt,
    this.imageUrl = '',
    this.likes = const [],
    this.commentCount,
    this.updatedAt,
    this.hidden = false,
  });

  factory Post.fromJson(JsonMap json) => Post(
    id: json.readInt('id'),
    text: json.readString('text'),
    // '' when there is no image; null on some legacy rows.
    imageUrl: json.readString('image'),
    author: PostAuthor.fromJson(json.readMapOrNull('author') ?? const {}),
    likes: json.readIntList('likes'),
    commentCount: json.readIntOrNull('commentCount'),
    createdAt: json.readDateTimeOrNull('createdAt') ?? DateTime.now(),
    updatedAt: json.readDateTimeOrNull('updatedAt'),
    hidden: json.readBool('hidden'),
  );

  final int id;
  final String text;
  final String imageUrl;
  final PostAuthor author;

  /// Ids of the users who liked the post.
  final List<int> likes;

  /// Only present on feed responses.
  final int? commentCount;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Hidden after reports, until a moderator reviews it. Only its author
  /// still sees it (in "My posts").
  final bool hidden;

  bool get hasImage => imageUrl.trim().isNotEmpty;
  int get likeCount => likes.length;
  bool likedBy(int? userId) => userId != null && likes.contains(userId);
  bool isOwnedBy(int? userId) => userId != null && author.id == userId;

  bool get isEdited {
    final updated = updatedAt;
    return updated != null &&
        updated.difference(createdAt) > const Duration(minutes: 1);
  }

  /// The post as it looks after [userId] toggled their like.
  Post toggledLikeBy(int userId) => copyWith(
    likes: likedBy(userId)
        ? likes.where((id) => id != userId).toList()
        : [...likes, userId],
  );

  Post copyWith({
    String? text,
    String? imageUrl,
    List<int>? likes,
    int? commentCount,
    DateTime? updatedAt,
  }) {
    return Post(
      id: id,
      text: text ?? this.text,
      imageUrl: imageUrl ?? this.imageUrl,
      author: author,
      likes: likes ?? this.likes,
      commentCount: commentCount ?? this.commentCount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      hidden: hidden,
    );
  }

  /// Applies a server copy while keeping fields the endpoint omits
  /// (most endpoints do not return `commentCount`).
  Post mergeServer(Post server) =>
      server.copyWith(commentCount: server.commentCount ?? commentCount);
}

@immutable
final class Comment {
  const Comment({
    required this.id,
    required this.text,
    required this.postId,
    required this.author,
    required this.createdAt,
    this.updatedAt,
  });

  factory Comment.fromJson(JsonMap json) => Comment(
    id: json.readInt('id'),
    text: json.readString('text'),
    postId: json.readInt('postId'),
    author: PostAuthor.fromJson(json.readMapOrNull('author') ?? const {}),
    createdAt: json.readDateTimeOrNull('createdAt') ?? DateTime.now(),
    updatedAt: json.readDateTimeOrNull('updatedAt'),
  );

  final int id;
  final String text;
  final int postId;
  final PostAuthor author;
  final DateTime createdAt;
  final DateTime? updatedAt;

  bool isOwnedBy(int? userId) => userId != null && author.id == userId;

  Comment copyWith({String? text, DateTime? updatedAt}) => Comment(
    id: id,
    text: text ?? this.text,
    postId: postId,
    author: author,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

/// Result of `POST /api/posts/:id/like`.
@immutable
final class LikeResult {
  const LikeResult({
    required this.post,
    required this.likeCount,
    required this.liked,
  });

  final Post post;
  final int likeCount;
  final bool liked;
}

import { PostModel } from "../models/index.js";
import { removeUpload } from "../middleware/upload.middleware.js";
import { AppError } from "../utils/appError.js";
import ModerationService from "./moderation.service.js";

const postNotFound = () => AppError.notFound("Post not found");

const PostService = {
  /**
   * Create a new post
   */
  async createPost(authorId, text, imageUrl) {
    const newPost = await PostModel.create({
      text,
      image: imageUrl || "",
      authorId,
    });

    return newPost;
  },

  /**
   * The feed for [viewerId] (null when not signed in)
   */
  async getAllPosts(limit = 50, offset = 0, viewerId = null) {
    const posts = await PostModel.findAllWithCommentCount(
      limit,
      offset,
      viewerId,
    );
    return posts || [];
  },

  /**
   * Get post by ID. Hidden posts are only shown to their author.
   */
  async getPostById(postId, viewerId = null) {
    const post = await PostModel.findById(postId);
    if (!post || (post.hidden && post.author.id !== viewerId)) {
      throw postNotFound();
    }
    return post;
  },

  /**
   * Get posts by author
   */
  async getPostsByAuthor(authorId, limit = 50, offset = 0) {
    const posts = await PostModel.findByAuthor(authorId, limit, offset);
    return posts || [];
  },

  /**
   * Update post. A replaced image is deleted.
   */
  async updatePost(postId, userId, updates) {
    const post = await PostModel.findById(postId);
    if (!post) {
      throw postNotFound();
    }

    // Check authorization
    if (post.author.id !== userId) {
      throw AppError.forbidden("Unauthorized to update this post");
    }

    const updatedPost = await PostModel.update(postId, updates);
    if (updates.image && post.image && updates.image !== post.image) {
      await removeUpload(post.image);
    }
    return updatedPost;
  },

  /**
   * Delete post (author only), with its image
   */
  async deletePost(postId, userId) {
    const post = await PostModel.findById(postId);
    if (!post) {
      throw postNotFound();
    }

    if (post.author.id !== userId) {
      throw AppError.forbidden("Unauthorized to delete this post");
    }

    const deleted = await PostModel.delete(postId);
    await removeUpload(post.image);
    await ModerationService.contentDeleted("post", post.id);
    return deleted;
  },

  /**
   * Toggle like on post
   */
  async toggleLike(postId, userId) {
    const post = await PostModel.findById(postId);
    if (!post) {
      throw postNotFound();
    }

    const hasLiked = await PostModel.isLikedBy(postId, userId);

    if (hasLiked) {
      await PostModel.unlike(postId, userId);
    } else {
      await PostModel.like(postId, userId);
    }

    const updatedPost = await PostModel.findById(postId);
    const likeCount = await PostModel.getLikeCount(postId);

    return {
      post: updatedPost,
      likeCount,
      liked: !hasLiked,
    };
  },
};

export default PostService;

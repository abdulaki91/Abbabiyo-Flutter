import { CommentModel, PostModel } from "../models/index.js";
import { AppError } from "../utils/appError.js";
import ModerationService from "./moderation.service.js";

const CommentService = {
  /**
   * Create a new comment
   */
  async createComment(postId, authorId, text) {
    if (!text || !postId) {
      throw AppError.validation("Post ID and text are required");
    }

    // Verify post exists
    const post = await PostModel.findById(postId);
    if (!post) {
      throw AppError.notFound("Post not found");
    }

    const newComment = await CommentModel.create({
      postId,
      authorId,
      text,
    });

    return newComment;
  },

  /**
   * Get comments for a post
   */
  async getCommentsByPost(postId, limit = 100, offset = 0, viewerId = null) {
    const comments = await CommentModel.findByPostId(
      postId,
      limit,
      offset,
      viewerId,
    );
    return comments;
  },

  /**
   * Get comments by author
   */
  async getCommentsByAuthor(authorId, limit = 100, offset = 0) {
    const comments = await CommentModel.findByAuthor(authorId, limit, offset);
    return comments;
  },

  /**
   * Update comment
   */
  async updateComment(commentId, userId, text) {
    if (!text || !text.trim()) {
      throw AppError.validation("Comment text is required");
    }

    const comment = await CommentModel.findById(commentId);
    if (!comment) {
      throw AppError.notFound("Comment not found");
    }

    // Check authorization
    if (comment.author.id !== userId) {
      throw AppError.forbidden("Unauthorized to update this comment");
    }

    const updatedComment = await CommentModel.update(commentId, text);
    return updatedComment;
  },

  /**
   * Delete comment
   */
  async deleteComment(commentId, userId) {
    const comment = await CommentModel.findById(commentId);
    if (!comment) {
      throw AppError.notFound("Comment not found");
    }

    // Check authorization
    if (comment.author.id !== userId) {
      throw AppError.forbidden("Unauthorized to delete this comment");
    }

    await CommentModel.delete(commentId);
    await ModerationService.contentDeleted("comment", comment.id);
    return comment;
  },
};

export default CommentService;

import { CommentModel, PostModel } from "../models/index.js";

const CommentService = {
  /**
   * Create a new comment
   */
  async createComment(postId, authorId, text) {
    if (!text || !postId) {
      throw new Error("Post ID and text are required");
    }

    // Verify post exists
    const post = await PostModel.findById(postId);
    if (!post) {
      throw new Error("Post not found");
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
  async getCommentsByPost(postId, limit = 100, offset = 0) {
    const comments = await CommentModel.findByPostId(postId, limit, offset);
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
      throw new Error("Comment text is required");
    }

    const comment = await CommentModel.findById(commentId);
    if (!comment) {
      throw new Error("Comment not found");
    }

    // Check authorization
    if (comment.author.id !== userId) {
      throw new Error("Unauthorized to update this comment");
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
      throw new Error("Comment not found");
    }

    // Check authorization
    if (comment.author.id !== userId) {
      throw new Error("Unauthorized to delete this comment");
    }

    await CommentModel.delete(commentId);
    return comment;
  },
};

export default CommentService;

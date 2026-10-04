import CommentService from "../services/comment.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";
import { emitNewComment, emitCommentDelete } from "../events/socket.js";

/**
 * @route   POST /api/comments
 * @desc    Create a new comment
 * @access  Private
 */
export const createComment = asyncHandler(async (req, res) => {
  const { postId, text } = req.body;
  const userId = req.user.id;

  const newComment = await CommentService.createComment(postId, userId, text);

  // Emit WebSocket event
  emitNewComment(req.io, postId, newComment);

  const { response, statusCode } = ApiResponse.success(
    { comment: newComment },
    "Comment added",
    201,
  );
  res.status(statusCode).json(response);
});

/**
 * @route   GET /api/comments/post/:postId
 * @desc    Get all comments for a post
 * @access  Public
 */
export const getCommentsByPost = asyncHandler(async (req, res) => {
  const { postId } = req.params;
  const limit = parseInt(req.query.limit) || 100;
  const offset = parseInt(req.query.offset) || 0;

  const comments = await CommentService.getCommentsByPost(
    postId,
    limit,
    offset,
  );

  const { response, statusCode } = ApiResponse.success({ comments });
  res.status(statusCode).json(response);
});

/**
 * @route   GET /api/comments/author/me
 * @desc    Get comments by current user
 * @access  Private
 */
export const getCommentByAuthor = asyncHandler(async (req, res) => {
  const authorId = req.user.id;
  const limit = parseInt(req.query.limit) || 100;
  const offset = parseInt(req.query.offset) || 0;

  const comments = await CommentService.getCommentsByAuthor(
    authorId,
    limit,
    offset,
  );

  const { response, statusCode } = ApiResponse.success({ comments });
  res.status(statusCode).json(response);
});

/**
 * @route   PUT /api/comments/:commentId
 * @desc    Update a comment
 * @access  Private
 */
export const updateComment = asyncHandler(async (req, res) => {
  const { commentId } = req.params;
  const { text } = req.body;
  const userId = req.user.id;

  const updatedComment = await CommentService.updateComment(
    commentId,
    userId,
    text,
  );

  const { response, statusCode } = ApiResponse.success(
    { comment: updatedComment },
    "Comment updated successfully",
  );
  res.status(statusCode).json(response);
});

/**
 * @route   DELETE /api/comments/:commentId
 * @desc    Delete a comment
 * @access  Private
 */
export const deleteComment = asyncHandler(async (req, res) => {
  const { commentId } = req.params;
  const userId = req.user.id;

  const comment = await CommentService.deleteComment(commentId, userId);

  // Emit WebSocket event
  emitCommentDelete(req.io, comment.postId, commentId);

  const { response, statusCode } = ApiResponse.success(
    { comment },
    "Comment deleted successfully",
  );
  res.status(statusCode).json(response);
});

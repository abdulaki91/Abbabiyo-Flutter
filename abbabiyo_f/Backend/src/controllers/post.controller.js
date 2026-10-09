import PostService from "../services/post.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";
import { pageParams } from "../middleware/community.middleware.js";
import {
  emitNewPost,
  emitPostUpdate,
  emitPostDelete,
  emitNewLike,
} from "../events/socket.js";

/**
 * @route   POST /api/posts
 * @desc    Create a new post
 * @access  Private
 */
export const createPost = asyncHandler(async (req, res) => {
  const { text } = req.body;
  let imageUrl = "";

  if (req.file) {
    // Use the protocol from the request
    const host = req.get("host");
    const protocol = req.protocol;
    imageUrl = `${protocol}://${host}/uploads/${req.file.filename}`;
  }

  const newPost = await PostService.createPost(req.user.id, text, imageUrl);

  // Emit WebSocket event
  emitNewPost(req.io, newPost);

  const { response, statusCode } = ApiResponse.success(
    newPost,
    "Post created successfully",
    201,
  );
  res.status(statusCode).json(response);
});

/**
 * @route   GET /api/posts
 * @desc    Get all posts
 * @access  Public
 */
export const getAllPosts = asyncHandler(async (req, res) => {
  const { limit, offset } = pageParams(req.query, 50);

  const posts = await PostService.getAllPosts(limit, offset, req.user?.id);

  const { response, statusCode } = ApiResponse.success({ posts });
  res.status(statusCode).json(response);
});

/**
 * @route   GET /api/posts/:postId
 * @desc    Get post by ID
 * @access  Public
 */
export const getPostById = asyncHandler(async (req, res) => {
  const { postId } = req.params;

  const post = await PostService.getPostById(postId, req.user?.id);

  const { response, statusCode } = ApiResponse.success({ post });
  res.status(statusCode).json(response);
});

/**
 * @route   GET /api/posts/author/me
 * @desc    Get posts by current user
 * @access  Private
 */
export const getPostsByAuthor = asyncHandler(async (req, res) => {
  const authorId = req.user.id;
  const { limit, offset } = pageParams(req.query, 50);

  const posts = await PostService.getPostsByAuthor(authorId, limit, offset);

  const { response, statusCode } = ApiResponse.success({ posts });
  res.status(statusCode).json(response);
});

/**
 * @route   PUT /api/posts/:postId
 * @desc    Update a post
 * @access  Private
 */
export const updatePost = asyncHandler(async (req, res) => {
  const { postId } = req.params;
  const { text } = req.body;
  const userId = req.user.id;

  let updatedData = {};
  if (text) updatedData.text = text;

  if (req.file) {
    // Use the protocol from the request
    const host = req.get("host");
    const protocol = req.protocol;
    updatedData.image = `${protocol}://${host}/uploads/${req.file.filename}`;
  }

  const updatedPost = await PostService.updatePost(postId, userId, updatedData);

  // Emit WebSocket event
  emitPostUpdate(req.io, updatedPost);

  const { response, statusCode } = ApiResponse.success(
    { post: updatedPost },
    "Post updated successfully",
  );
  res.status(statusCode).json(response);
});

/**
 * @route   DELETE /api/posts/:postId
 * @desc    Delete a post
 * @access  Private
 */
export const deletePost = asyncHandler(async (req, res) => {
  const { postId } = req.params;
  const userId = req.user.id;

  await PostService.deletePost(postId, userId);

  // Emit WebSocket event
  emitPostDelete(req.io, postId);

  const { response, statusCode } = ApiResponse.success(
    null,
    "Post deleted successfully",
  );
  res.status(statusCode).json(response);
});

/**
 * @route   POST /api/posts/:postId/like
 * @desc    Toggle like on a post
 * @access  Private
 */
export const likePost = asyncHandler(async (req, res) => {
  const { postId } = req.params;
  const userId = req.user.id;

  const result = await PostService.toggleLike(postId, userId);

  // Emit WebSocket event
  emitNewLike(req.io, {
    postId: result.post.id,
    likeCount: result.likeCount,
    likedBy: result.post.likes,
    userId,
    liked: result.liked,
  });

  const { response, statusCode } = ApiResponse.success(
    result,
    result.liked ? "Post liked" : "Post unliked",
  );
  res.status(statusCode).json(response);
});

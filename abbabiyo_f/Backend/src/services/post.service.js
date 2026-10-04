import { PostModel } from "../models/index.js";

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
   * Get all posts with comment count
   */
  async getAllPosts(limit = 50, offset = 0) {
    const posts = await PostModel.findAllWithCommentCount(limit, offset);
    return posts || [];
  },

  /**
   * Get post by ID
   */
  async getPostById(postId) {
    const post = await PostModel.findById(postId);
    if (!post) {
      throw new Error("Post not found");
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
   * Update post
   */
  async updatePost(postId, userId, updates) {
    const post = await PostModel.findById(postId);
    if (!post) {
      throw new Error("Post not found");
    }

    // Check authorization
    if (post.author.id !== userId) {
      throw new Error("Unauthorized to update this post");
    }

    const updatedPost = await PostModel.update(postId, updates);
    return updatedPost;
  },

  /**
   * Delete post
   */
  async deletePost(postId, userId) {
    const post = await PostModel.findById(postId);
    if (!post) {
      throw new Error("Post not found");
    }

    // Check authorization (optional - you can add this check)
    // if (post.author.id !== userId) {
    //   throw new Error("Unauthorized to delete this post");
    // }

    const deleted = await PostModel.delete(postId);
    return deleted;
  },

  /**
   * Toggle like on post
   */
  async toggleLike(postId, userId) {
    const post = await PostModel.findById(postId);
    if (!post) {
      throw new Error("Post not found");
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

import pool from "../config/database.js";

const PostModel = {
  /**
   * Create a new post
   */
  async create(postData) {
    const { authorId, text, image = null } = postData;

    const [result] = await pool.query(
      `INSERT INTO posts (authorId, text, image) VALUES (?, ?, ?)`,
      [authorId, text, image],
    );

    return this.findById(result.insertId);
  },

  /**
   * Find post by ID with author and likes
   */
  async findById(id) {
    const [rows] = await pool.query(
      `SELECT 
        p.id, p.text, p.image, p.createdAt, p.updatedAt,
        u.id as authorId, u.name as authorName, u.profilePicture as authorProfilePicture
       FROM posts p
       LEFT JOIN users u ON p.authorId = u.id
       WHERE p.id = ?`,
      [id],
    );

    if (rows.length === 0) return null;

    const post = rows[0];

    // Get likes
    const [likes] = await pool.query(
      `SELECT userId FROM post_likes WHERE postId = ?`,
      [id],
    );

    return {
      id: post.id,
      text: post.text,
      image: post.image,
      author: {
        id: post.authorId,
        name: post.authorName,
        profilePicture: post.authorProfilePicture,
      },
      likes: likes.map((like) => like.userId),
      createdAt: post.createdAt,
      updatedAt: post.updatedAt,
    };
  },

  /**
   * Find all posts with author and likes
   */
  async findAll(limit = 50, offset = 0) {
    const [rows] = await pool.query(
      `SELECT 
        p.id, p.text, p.image, p.createdAt, p.updatedAt,
        u.id as authorId, u.name as authorName, u.profilePicture as authorProfilePicture
       FROM posts p
       LEFT JOIN users u ON p.authorId = u.id
       ORDER BY p.createdAt DESC
       LIMIT ? OFFSET ?`,
      [limit, offset],
    );

    const postIds = rows.map((row) => row.id);
    let likesMap = {};

    if (postIds.length > 0) {
      const [likes] = await pool.query(
        `SELECT postId, userId FROM post_likes WHERE postId IN (?)`,
        [postIds],
      );

      likes.forEach((like) => {
        if (!likesMap[like.postId]) {
          likesMap[like.postId] = [];
        }
        likesMap[like.postId].push(like.userId);
      });
    }

    return rows.map((post) => ({
      id: post.id,
      text: post.text,
      image: post.image,
      author: {
        id: post.authorId,
        name: post.authorName,
        profilePicture: post.authorProfilePicture,
      },
      likes: likesMap[post.id] || [],
      createdAt: post.createdAt,
      updatedAt: post.updatedAt,
    }));
  },

  /**
   * Find posts by author
   */
  async findByAuthor(authorId, limit = 50, offset = 0) {
    const [rows] = await pool.query(
      `SELECT 
        p.id, p.text, p.image, p.createdAt, p.updatedAt,
        u.id as authorId, u.name as authorName, u.profilePicture as authorProfilePicture
       FROM posts p
       LEFT JOIN users u ON p.authorId = u.id
       WHERE p.authorId = ?
       ORDER BY p.createdAt DESC
       LIMIT ? OFFSET ?`,
      [authorId, limit, offset],
    );

    const postIds = rows.map((row) => row.id);
    let likesMap = {};

    if (postIds.length > 0) {
      const [likes] = await pool.query(
        `SELECT postId, userId FROM post_likes WHERE postId IN (?)`,
        [postIds],
      );

      likes.forEach((like) => {
        if (!likesMap[like.postId]) {
          likesMap[like.postId] = [];
        }
        likesMap[like.postId].push(like.userId);
      });
    }

    return rows.map((post) => ({
      id: post.id,
      text: post.text,
      image: post.image,
      author: {
        id: post.authorId,
        name: post.authorName,
        profilePicture: post.authorProfilePicture,
      },
      likes: likesMap[post.id] || [],
      createdAt: post.createdAt,
      updatedAt: post.updatedAt,
    }));
  },

  /**
   * Update post
   */
  async update(id, updates) {
    const { text, image } = updates;
    const fields = [];
    const values = [];

    if (text !== undefined) {
      fields.push("text = ?");
      values.push(text);
    }

    if (image !== undefined) {
      fields.push("image = ?");
      values.push(image);
    }

    if (fields.length === 0) {
      return this.findById(id);
    }

    values.push(id);

    await pool.query(
      `UPDATE posts SET ${fields.join(", ")} WHERE id = ?`,
      values,
    );

    return this.findById(id);
  },

  /**
   * Delete post
   */
  async delete(id) {
    const [result] = await pool.query("DELETE FROM posts WHERE id = ?", [id]);
    return result.affectedRows > 0;
  },

  /**
   * Like a post
   */
  async like(postId, userId) {
    try {
      await pool.query(
        `INSERT INTO post_likes (postId, userId) VALUES (?, ?)`,
        [postId, userId],
      );
      return true;
    } catch (error) {
      if (error.code === "ER_DUP_ENTRY") {
        return false;
      }
      throw error;
    }
  },

  /**
   * Unlike a post
   */
  async unlike(postId, userId) {
    const [result] = await pool.query(
      `DELETE FROM post_likes WHERE postId = ? AND userId = ?`,
      [postId, userId],
    );
    return result.affectedRows > 0;
  },

  /**
   * Check if user liked a post
   */
  async isLikedBy(postId, userId) {
    const [rows] = await pool.query(
      `SELECT id FROM post_likes WHERE postId = ? AND userId = ?`,
      [postId, userId],
    );
    return rows.length > 0;
  },

  /**
   * Get like count
   */
  async getLikeCount(postId) {
    const [rows] = await pool.query(
      `SELECT COUNT(*) as count FROM post_likes WHERE postId = ?`,
      [postId],
    );
    return rows[0].count;
  },

  /**
   * Get posts with comments count
   */
  async findAllWithCommentCount(limit = 50, offset = 0) {
    const [rows] = await pool.query(
      `SELECT 
        p.id, p.text, p.image, p.createdAt, p.updatedAt,
        u.id as authorId, u.name as authorName, u.profilePicture as authorProfilePicture,
        COUNT(DISTINCT c.id) as commentCount
       FROM posts p
       LEFT JOIN users u ON p.authorId = u.id
       LEFT JOIN comments c ON p.id = c.postId
       GROUP BY p.id
       ORDER BY p.createdAt DESC
       LIMIT ? OFFSET ?`,
      [limit, offset],
    );

    const postIds = rows.map((row) => row.id);
    let likesMap = {};

    if (postIds.length > 0) {
      const [likes] = await pool.query(
        `SELECT postId, userId FROM post_likes WHERE postId IN (?)`,
        [postIds],
      );

      likes.forEach((like) => {
        if (!likesMap[like.postId]) {
          likesMap[like.postId] = [];
        }
        likesMap[like.postId].push(like.userId);
      });
    }

    return rows.map((post) => ({
      id: post.id,
      text: post.text,
      image: post.image,
      author: {
        id: post.authorId,
        name: post.authorName,
        profilePicture: post.authorProfilePicture,
      },
      likes: likesMap[post.id] || [],
      commentCount: post.commentCount,
      createdAt: post.createdAt,
      updatedAt: post.updatedAt,
    }));
  },
};

export default PostModel;

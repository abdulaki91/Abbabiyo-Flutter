import pool from "../config/database.js";

const CommentModel = {
  /**
   * Create a new comment
   */
  async create(commentData) {
    const { postId, authorId, text } = commentData;

    const [result] = await pool.query(
      `INSERT INTO comments (postId, authorId, text) VALUES (?, ?, ?)`,
      [postId, authorId, text],
    );

    return this.findById(result.insertId);
  },

  /**
   * Find comment by ID
   */
  async findById(id) {
    const [rows] = await pool.query(
      `SELECT
        c.id, c.text, c.postId, c.hiddenAt, c.createdAt, c.updatedAt,
        u.id as authorId, u.name as authorName, u.profilePicture as authorProfilePicture
       FROM comments c
       LEFT JOIN users u ON c.authorId = u.id
       WHERE c.id = ?`,
      [id],
    );

    if (rows.length === 0) return null;

    const comment = rows[0];

    return {
      id: comment.id,
      text: comment.text,
      postId: comment.postId,
      author: {
        id: comment.authorId,
        name: comment.authorName,
        profilePicture: comment.authorProfilePicture,
      },
      hidden: comment.hiddenAt != null,
      createdAt: comment.createdAt,
      updatedAt: comment.updatedAt,
    };
  },

  /**
   * Hide a comment (reported or moderated) or show it again
   */
  async setHidden(id, hidden) {
    await pool.query(
      `UPDATE comments SET hiddenAt = ${hidden ? "COALESCE(hiddenAt, NOW())" : "NULL"} WHERE id = ?`,
      [id],
    );
  },

  /**
   * Visible comments of a post, without those by users [viewerId] has
   * blocked (no filtering when null)
   */
  async findByPostId(postId, limit = 100, offset = 0, viewerId = null) {
    const [rows] = await pool.query(
      `SELECT
        c.id, c.text, c.postId, c.createdAt, c.updatedAt,
        u.id as authorId, u.name as authorName, u.profilePicture as authorProfilePicture
       FROM comments c
       LEFT JOIN users u ON c.authorId = u.id
       WHERE c.postId = ?
         AND c.hiddenAt IS NULL
         AND NOT EXISTS (
           SELECT 1 FROM user_blocks b
           WHERE b.blockerId = ? AND b.blockedId = c.authorId
         )
       ORDER BY c.createdAt ASC
       LIMIT ? OFFSET ?`,
      [postId, viewerId, limit, offset],
    );

    return rows.map((comment) => ({
      id: comment.id,
      text: comment.text,
      postId: comment.postId,
      author: {
        id: comment.authorId,
        name: comment.authorName,
        profilePicture: comment.authorProfilePicture,
      },
      createdAt: comment.createdAt,
      updatedAt: comment.updatedAt,
    }));
  },

  /**
   * Find comments by author
   */
  async findByAuthor(authorId, limit = 100, offset = 0) {
    const [rows] = await pool.query(
      `SELECT 
        c.id, c.text, c.postId, c.createdAt, c.updatedAt,
        u.id as authorId, u.name as authorName, u.profilePicture as authorProfilePicture
       FROM comments c
       LEFT JOIN users u ON c.authorId = u.id
       WHERE c.authorId = ?
       ORDER BY c.createdAt DESC
       LIMIT ? OFFSET ?`,
      [authorId, limit, offset],
    );

    return rows.map((comment) => ({
      id: comment.id,
      text: comment.text,
      postId: comment.postId,
      author: {
        id: comment.authorId,
        name: comment.authorName,
        profilePicture: comment.authorProfilePicture,
      },
      createdAt: comment.createdAt,
      updatedAt: comment.updatedAt,
    }));
  },

  /**
   * Update comment
   */
  async update(id, text) {
    await pool.query(`UPDATE comments SET text = ? WHERE id = ?`, [text, id]);
    return this.findById(id);
  },

  /**
   * Delete comment
   */
  async delete(id) {
    const [result] = await pool.query("DELETE FROM comments WHERE id = ?", [
      id,
    ]);
    return result.affectedRows > 0;
  },

  /**
   * Get comment count for a post
   */
  async getCountByPostId(postId) {
    const [rows] = await pool.query(
      `SELECT COUNT(*) as count FROM comments WHERE postId = ?`,
      [postId],
    );
    return rows[0].count;
  },

  /**
   * Delete all comments for a post
   */
  async deleteByPostId(postId) {
    const [result] = await pool.query("DELETE FROM comments WHERE postId = ?", [
      postId,
    ]);
    return result.affectedRows;
  },
};

export default CommentModel;

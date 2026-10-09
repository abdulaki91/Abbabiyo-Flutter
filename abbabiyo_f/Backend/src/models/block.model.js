import pool from "../config/database.js";

/**
 * Users a user has blocked. Feed and comment queries leave out content by
 * blocked users (see PostModel and CommentModel).
 */
const BlockModel = {
  async block(blockerId, blockedId) {
    await pool.query(
      `INSERT IGNORE INTO user_blocks (blockerId, blockedId) VALUES (?, ?)`,
      [blockerId, blockedId],
    );
  },

  async unblock(blockerId, blockedId) {
    await pool.query(
      `DELETE FROM user_blocks WHERE blockerId = ? AND blockedId = ?`,
      [blockerId, blockedId],
    );
  },

  /**
   * The users [blockerId] blocked, most recent first
   */
  async findBlockedBy(blockerId) {
    const [rows] = await pool.query(
      `SELECT u.id, u.name, u.profilePicture, b.createdAt AS blockedAt
       FROM user_blocks b
       JOIN users u ON u.id = b.blockedId
       WHERE b.blockerId = ?
       ORDER BY b.createdAt DESC`,
      [blockerId],
    );
    return rows;
  },
};

export default BlockModel;

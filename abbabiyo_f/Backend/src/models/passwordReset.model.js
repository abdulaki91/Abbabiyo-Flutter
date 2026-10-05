import pool from "../config/database.js";

/**
 * Password reset codes. All time comparisons use MySQL's NOW() so the
 * Node.js and database time zones can never disagree.
 */
const PasswordResetModel = {
  /**
   * Store a new code (as a hash) and invalidate the user's older codes.
   */
  async create(userId, codeHash, ttlSeconds) {
    await pool.query(
      `UPDATE password_resets SET usedAt = NOW()
       WHERE userId = ? AND usedAt IS NULL`,
      [userId],
    );
    const [result] = await pool.query(
      `INSERT INTO password_resets (userId, codeHash, expiresAt)
       VALUES (?, ?, DATE_ADD(NOW(), INTERVAL ? SECOND))`,
      [userId, codeHash, ttlSeconds],
    );
    return result.insertId;
  },

  /**
   * Seconds since the user's last code and the number of codes sent in the
   * last hour (for per-number rate limiting).
   */
  async recentActivity(userId) {
    const [rows] = await pool.query(
      `SELECT TIMESTAMPDIFF(SECOND, MAX(createdAt), NOW()) AS secondsSinceLast,
              COALESCE(SUM(createdAt > NOW() - INTERVAL 1 HOUR), 0) AS lastHour
       FROM password_resets WHERE userId = ?`,
      [userId],
    );
    const row = rows[0] || {};
    return {
      secondsSinceLast:
        row.secondsSinceLast === null ? null : Number(row.secondsSinceLast),
      lastHour: Number(row.lastHour || 0),
    };
  },

  /**
   * The user's newest unused, unexpired code.
   */
  async findActive(userId) {
    const [rows] = await pool.query(
      `SELECT id, userId, codeHash, attempts FROM password_resets
       WHERE userId = ? AND usedAt IS NULL AND expiresAt > NOW()
       ORDER BY id DESC LIMIT 1`,
      [userId],
    );
    return rows[0] || null;
  },

  /**
   * Count a wrong guess for a code.
   */
  async recordFailedAttempt(id) {
    await pool.query(
      `UPDATE password_resets SET attempts = attempts + 1 WHERE id = ?`,
      [id],
    );
  },

  /**
   * Atomically claim a code. Returns false if it was already used.
   */
  async markUsed(id) {
    const [result] = await pool.query(
      `UPDATE password_resets SET usedAt = NOW()
       WHERE id = ? AND usedAt IS NULL`,
      [id],
    );
    return result.affectedRows > 0;
  },

  /**
   * Remove rows that can no longer matter (expired more than a day ago).
   */
  async deleteStale() {
    await pool.query(
      `DELETE FROM password_resets WHERE expiresAt < NOW() - INTERVAL 1 DAY`,
    );
  },
};

export default PasswordResetModel;

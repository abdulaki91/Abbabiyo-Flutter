import pool from "../config/database.js";

/** Rows not seen for this many days are deleted. */
const RETENTION_DAYS = 90;

/**
 * Errors reported by the app. One row per fingerprint and app build; repeats
 * increase `count`.
 */
const ClientErrorModel = {
  async record(error) {
    await pool.query(
      `INSERT INTO client_errors
         (fingerprint, appVersion, buildNumber, platform, osVersion, locale,
          errorType, message, stack, context, fatal, userId, lastSeenAt)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())
       ON DUPLICATE KEY UPDATE
         count = count + 1,
         lastSeenAt = NOW(),
         fatal = GREATEST(fatal, VALUES(fatal)),
         userId = COALESCE(VALUES(userId), userId)`,
      [
        error.fingerprint,
        error.appVersion,
        error.buildNumber,
        error.platform,
        error.osVersion,
        error.locale,
        error.errorType,
        error.message,
        error.stack,
        error.context,
        error.fatal ? 1 : 0,
        error.userId,
      ],
    );
  },

  async deleteStale() {
    await pool.query(
      `DELETE FROM client_errors WHERE lastSeenAt < NOW() - INTERVAL ? DAY`,
      [RETENTION_DAYS],
    );
  },

  /**
   * Most recently seen first
   */
  async findRecent(limit = 100) {
    const [rows] = await pool.query(
      `SELECT id, fingerprint, appVersion, buildNumber, platform, osVersion,
         locale, errorType, message, stack, context, fatal, userId, count,
         firstSeenAt, lastSeenAt
       FROM client_errors
       ORDER BY lastSeenAt DESC
       LIMIT ?`,
      [limit],
    );
    return rows.map((row) => ({ ...row, fatal: row.fatal === 1 }));
  },

  async delete(id) {
    const [result] = await pool.query(`DELETE FROM client_errors WHERE id = ?`, [
      id,
    ]);
    return result.affectedRows > 0;
  },

  async countSince(hours) {
    const [rows] = await pool.query(
      `SELECT COALESCE(SUM(count), 0) AS events, COUNT(*) AS groups
       FROM client_errors WHERE lastSeenAt >= NOW() - INTERVAL ? HOUR`,
      [hours],
    );
    return { events: Number(rows[0].events), groups: rows[0].groups };
  },
};

export default ClientErrorModel;

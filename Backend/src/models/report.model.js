import pool from "../config/database.js";

/**
 * Reports of posts, comments and users. A user reports a given target once;
 * moderators resolve all open reports of a target together.
 */
const ReportModel = {
  /**
   * Stores a report. Returns false when this user already reported the
   * target.
   */
  async create({ reporterId, targetType, targetId, reportedUserId, reason, details }) {
    const [result] = await pool.query(
      `INSERT IGNORE INTO content_reports
         (reporterId, targetType, targetId, reportedUserId, reason, details)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [reporterId, targetType, targetId, reportedUserId, reason, details],
    );
    return result.affectedRows > 0;
  },

  /**
   * Number of open reports (one per reporter) of a target
   */
  async countOpen(targetType, targetId) {
    const [rows] = await pool.query(
      `SELECT COUNT(*) AS count FROM content_reports
       WHERE targetType = ? AND targetId = ? AND status = 'open'`,
      [targetType, targetId],
    );
    return rows[0].count;
  },

  /**
   * Open reports grouped by target, most recently reported first
   */
  async findOpenGrouped(limit = 100) {
    const [rows] = await pool.query(
      `SELECT targetType, targetId,
         MAX(reportedUserId) AS reportedUserId,
         COUNT(*) AS reportCount,
         GROUP_CONCAT(DISTINCT reason ORDER BY reason SEPARATOR ',') AS reasons,
         GROUP_CONCAT(details ORDER BY createdAt DESC SEPARATOR '\n---\n') AS details,
         MIN(createdAt) AS firstReportedAt,
         MAX(createdAt) AS lastReportedAt
       FROM content_reports
       WHERE status = 'open'
       GROUP BY targetType, targetId
       ORDER BY lastReportedAt DESC
       LIMIT ?`,
      [limit],
    );
    return rows.map((row) => ({
      ...row,
      reasons: row.reasons ? row.reasons.split(",") : [],
    }));
  },

  /**
   * Closes every open report of a target (status: dismissed or actioned)
   */
  async resolve(targetType, targetId, status) {
    const [result] = await pool.query(
      `UPDATE content_reports SET status = ?, resolvedAt = NOW()
       WHERE targetType = ? AND targetId = ? AND status = 'open'`,
      [status, targetType, targetId],
    );
    return result.affectedRows;
  },

  async countAllOpen() {
    const [rows] = await pool.query(
      `SELECT COUNT(DISTINCT targetType, targetId) AS count
       FROM content_reports WHERE status = 'open'`,
    );
    return rows[0].count;
  },
};

export default ReportModel;

import pool from "../config/database.js";

/**
 * Account deletion requests from the web form (/delete-account), for users
 * who no longer have the app. A moderator completes them on the admin page
 * (/admin), which deletes the account with that phone number.
 */
const DeletionRequestModel = {
  async create({ phoneNumber, reason, ip }) {
    const [result] = await pool.query(
      `INSERT INTO account_deletion_requests (phoneNumber, reason, ip)
       VALUES (?, ?, ?)`,
      [phoneNumber, reason, ip],
    );
    return result.insertId;
  },

  async findById(id) {
    const [rows] = await pool.query(
      `SELECT id, phoneNumber, reason, processedAt, createdAt
       FROM account_deletion_requests WHERE id = ?`,
      [id],
    );
    return rows[0] || null;
  },

  /**
   * Requests not yet processed, oldest first
   */
  async findPending() {
    const [rows] = await pool.query(
      `SELECT r.id, r.phoneNumber, r.reason, r.createdAt,
         (SELECT u.id FROM users u WHERE u.phoneNumber = r.phoneNumber) AS userId
       FROM account_deletion_requests r
       WHERE r.processedAt IS NULL
       ORDER BY r.createdAt ASC`,
    );
    return rows;
  },

  async markProcessed(id) {
    await pool.query(
      `UPDATE account_deletion_requests SET processedAt = NOW()
       WHERE id = ? AND processedAt IS NULL`,
      [id],
    );
  },
};

export default DeletionRequestModel;

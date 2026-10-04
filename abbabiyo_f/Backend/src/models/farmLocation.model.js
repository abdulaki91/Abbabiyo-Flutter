import pool from "../config/database.js";

const FarmLocationModel = {
  /**
   * Create a new farm location
   */
  async create(farmData) {
    const { userId, name, lat, lon } = farmData;

    const [result] = await pool.query(
      `INSERT INTO farm_locations (userId, name, lat, lon) VALUES (?, ?, ?, ?)`,
      [userId, name, lat, lon],
    );

    return this.findById(result.insertId);
  },

  /**
   * Find farm location by ID
   */
  async findById(id) {
    const [rows] = await pool.query(
      `SELECT id, userId, name, lat, lon, createdAt, updatedAt
       FROM farm_locations WHERE id = ?`,
      [id],
    );
    return rows[0] || null;
  },

  /**
   * Find all farm locations for a user
   */
  async findByUserId(userId) {
    const [rows] = await pool.query(
      `SELECT id, userId, name, lat, lon, createdAt, updatedAt
       FROM farm_locations
       WHERE userId = ?
       ORDER BY createdAt DESC`,
      [userId],
    );
    return rows;
  },

  /**
   * Update farm location
   */
  async update(id, updates) {
    const { name, lat, lon } = updates;
    const fields = [];
    const values = [];

    if (name !== undefined) {
      fields.push("name = ?");
      values.push(name);
    }

    if (lat !== undefined) {
      fields.push("lat = ?");
      values.push(lat);
    }

    if (lon !== undefined) {
      fields.push("lon = ?");
      values.push(lon);
    }

    if (fields.length === 0) {
      return this.findById(id);
    }

    values.push(id);

    await pool.query(
      `UPDATE farm_locations SET ${fields.join(", ")} WHERE id = ?`,
      values,
    );

    return this.findById(id);
  },

  /**
   * Delete farm location
   */
  async delete(id) {
    const [result] = await pool.query(
      "DELETE FROM farm_locations WHERE id = ?",
      [id],
    );
    return result.affectedRows > 0;
  },

  /**
   * Delete all farm locations for a user
   */
  async deleteByUserId(userId) {
    const [result] = await pool.query(
      "DELETE FROM farm_locations WHERE userId = ?",
      [userId],
    );
    return result.affectedRows;
  },

  /**
   * Check if farm location belongs to user
   */
  async belongsToUser(id, userId) {
    const [rows] = await pool.query(
      `SELECT id FROM farm_locations WHERE id = ? AND userId = ?`,
      [id, userId],
    );
    return rows.length > 0;
  },

  /**
   * Get farm location count for user
   */
  async getCountByUserId(userId) {
    const [rows] = await pool.query(
      `SELECT COUNT(*) as count FROM farm_locations WHERE userId = ?`,
      [userId],
    );
    return rows[0].count;
  },
};

export default FarmLocationModel;

import pool from "../config/database.js";
import bcrypt from "bcryptjs";

const UserModel = {
  /**
   * Create a new user
   */
  async create(userData) {
    const {
      name,
      phoneNumber,
      password,
      region,
      zone,
      woreda,
      profilePicture = "",
      expoPushToken = null,
    } = userData;

    // Hash password
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    const [result] = await pool.query(
      `INSERT INTO users (name, phoneNumber, password, region, zone, woreda, profilePicture, expoPushToken)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        name,
        phoneNumber,
        hashedPassword,
        region,
        zone,
        woreda,
        profilePicture,
        expoPushToken,
      ],
    );

    return this.findById(result.insertId);
  },

  /**
   * Find user by ID
   */
  async findById(id, includePassword = false) {
    const fields = includePassword
      ? "id, name, phoneNumber, password, profilePicture, expoPushToken, region, zone, woreda, communityBannedAt, createdAt, updatedAt"
      : "id, name, phoneNumber, profilePicture, expoPushToken, region, zone, woreda, communityBannedAt, createdAt, updatedAt";

    const [rows] = await pool.query(`SELECT ${fields} FROM users WHERE id = ?`, [
      id,
    ]);
    return rows[0] || null;
  },

  /**
   * Find user by phone number
   */
  async findByPhoneNumber(phoneNumber, includePassword = false) {
    const fields = includePassword
      ? "id, name, phoneNumber, password, profilePicture, expoPushToken, region, zone, woreda, createdAt, updatedAt"
      : "id, name, phoneNumber, profilePicture, expoPushToken, region, zone, woreda, createdAt, updatedAt";

    const [rows] = await pool.query(
      `SELECT ${fields} FROM users WHERE phoneNumber = ?`,
      [phoneNumber],
    );
    return rows[0] || null;
  },

  /**
   * Update user
   */
  async update(id, updates) {
    const allowedFields = [
      "name",
      "profilePicture",
      "expoPushToken",
      "region",
      "zone",
      "woreda",
    ];
    const fields = [];
    const values = [];

    for (const [key, value] of Object.entries(updates)) {
      if (allowedFields.includes(key) && value !== undefined) {
        fields.push(`${key} = ?`);
        values.push(value);
      }
    }

    // Handle password separately (needs hashing)
    if (updates.password) {
      const salt = await bcrypt.genSalt(10);
      const hashedPassword = await bcrypt.hash(updates.password, salt);
      fields.push("password = ?");
      values.push(hashedPassword);
    }

    if (fields.length === 0) {
      return this.findById(id);
    }

    values.push(id);

    await pool.query(
      `UPDATE users SET ${fields.join(", ")} WHERE id = ?`,
      values,
    );

    return this.findById(id);
  },

  /**
   * Delete user
   */
  async delete(id) {
    const [result] = await pool.query("DELETE FROM users WHERE id = ?", [id]);
    return result.affectedRows > 0;
  },

  /**
   * Ban a user from posting and commenting in the community, or lift the ban
   */
  async setCommunityBan(id, banned) {
    const [result] = await pool.query(
      `UPDATE users SET communityBannedAt = ${banned ? "COALESCE(communityBannedAt, NOW())" : "NULL"} WHERE id = ?`,
      [id],
    );
    return result.affectedRows > 0;
  },

  /**
   * Users banned from the community, most recent first
   */
  async findCommunityBanned() {
    const [rows] = await pool.query(
      `SELECT id, name, phoneNumber, profilePicture, communityBannedAt
       FROM users WHERE communityBannedAt IS NOT NULL
       ORDER BY communityBannedAt DESC`,
    );
    return rows;
  },

  /**
   * Compare password
   */
  async comparePassword(plainPassword, hashedPassword) {
    return await bcrypt.compare(plainPassword, hashedPassword);
  },

  /**
   * Check if phone number exists
   */
  async phoneNumberExists(phoneNumber) {
    const [rows] = await pool.query(
      "SELECT id FROM users WHERE phoneNumber = ?",
      [phoneNumber],
    );
    return rows.length > 0;
  },

  /**
   * Get user with farm locations
   */
  async findByIdWithFarmLocations(id) {
    const [userRows] = await pool.query(
      `SELECT id, name, phoneNumber, profilePicture, expoPushToken, region, zone, woreda, createdAt, updatedAt
       FROM users WHERE id = ?`,
      [id],
    );

    if (userRows.length === 0) return null;

    const user = userRows[0];

    // Get farm locations
    const [farmLocations] = await pool.query(
      `SELECT id, name, lat, lon, createdAt, updatedAt
       FROM farm_locations WHERE userId = ?
       ORDER BY createdAt DESC`,
      [id],
    );

    user.farmLocations = farmLocations;
    return user;
  },
};

export default UserModel;

import mysql from "mysql2/promise";
import dotenv from "dotenv";
import logger from "../utils/logger.js";

dotenv.config();

const config = {
  host: process.env.DB_HOST || "localhost",
  port: process.env.DB_PORT || 3306,
  user: process.env.DB_USER || "root",
  password: process.env.DB_PASSWORD || "",
  database: process.env.DB_NAME || "abbabiyo",
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  enableKeepAlive: true,
  keepAliveInitialDelay: 0,
};

// Create connection pool
export const pool = mysql.createPool(config);

/**
 * Adds a column to an existing table unless it is already there (works on
 * MySQL and MariaDB, which differ in `ADD COLUMN IF NOT EXISTS` support).
 * Only called with fixed names from this file.
 */
const addColumnIfMissing = async (connection, table, column, definition) => {
  const [rows] = await connection.query(
    `SELECT 1 FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = ?`,
    [table, column],
  );
  if (rows.length === 0) {
    await connection.query(
      `ALTER TABLE \`${table}\` ADD COLUMN \`${column}\` ${definition}`,
    );
    logger.info(`Added column ${table}.${column}`);
  }
};

// Create all tables
export const createTables = async () => {
  const connection = await pool.getConnection();

  try {
    // Users table
    await connection.query(`
      CREATE TABLE IF NOT EXISTS users (
        id INT PRIMARY KEY AUTO_INCREMENT,
        name VARCHAR(255) NOT NULL,
        phoneNumber VARCHAR(20) NOT NULL UNIQUE,
        password VARCHAR(255) NOT NULL,
        profilePicture VARCHAR(500) DEFAULT '',
        expoPushToken VARCHAR(255),
        region VARCHAR(100) NOT NULL,
        zone VARCHAR(100) NOT NULL,
        woreda VARCHAR(100) NOT NULL,
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        INDEX idx_phoneNumber (phoneNumber),
        INDEX idx_createdAt (createdAt)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);

    // Posts table
    await connection.query(`
      CREATE TABLE IF NOT EXISTS posts (
        id INT PRIMARY KEY AUTO_INCREMENT,
        authorId INT NOT NULL,
        text TEXT NOT NULL,
        image VARCHAR(500),
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (authorId) REFERENCES users(id) ON DELETE CASCADE,
        INDEX idx_authorId (authorId),
        INDEX idx_createdAt (createdAt)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);

    // Comments table
    await connection.query(`
      CREATE TABLE IF NOT EXISTS comments (
        id INT PRIMARY KEY AUTO_INCREMENT,
        postId INT NOT NULL,
        authorId INT NOT NULL,
        text TEXT NOT NULL,
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (postId) REFERENCES posts(id) ON DELETE CASCADE,
        FOREIGN KEY (authorId) REFERENCES users(id) ON DELETE CASCADE,
        INDEX idx_postId (postId),
        INDEX idx_authorId (authorId),
        INDEX idx_createdAt (createdAt)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);

    // Farm Locations table
    await connection.query(`
      CREATE TABLE IF NOT EXISTS farm_locations (
        id INT PRIMARY KEY AUTO_INCREMENT,
        userId INT NOT NULL,
        name VARCHAR(255) NOT NULL,
        lat DECIMAL(10, 8) NOT NULL,
        lon DECIMAL(11, 8) NOT NULL,
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE,
        INDEX idx_userId (userId),
        INDEX idx_location (lat, lon)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);

    // Post Likes table (junction table)
    await connection.query(`
      CREATE TABLE IF NOT EXISTS post_likes (
        id INT PRIMARY KEY AUTO_INCREMENT,
        postId INT NOT NULL,
        userId INT NOT NULL,
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (postId) REFERENCES posts(id) ON DELETE CASCADE,
        FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE,
        UNIQUE KEY unique_like (postId, userId),
        INDEX idx_postId (postId),
        INDEX idx_userId (userId)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);

    // Password reset codes (only a keyed hash of each code is stored)
    await connection.query(`
      CREATE TABLE IF NOT EXISTS password_resets (
        id INT PRIMARY KEY AUTO_INCREMENT,
        userId INT NOT NULL,
        codeHash CHAR(64) NOT NULL,
        attempts INT NOT NULL DEFAULT 0,
        expiresAt DATETIME NOT NULL,
        usedAt DATETIME NULL,
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE,
        INDEX idx_userId_createdAt (userId, createdAt)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);

    // Account deletion requests from the web form, processed by hand
    await connection.query(`
      CREATE TABLE IF NOT EXISTS account_deletion_requests (
        id INT PRIMARY KEY AUTO_INCREMENT,
        phoneNumber VARCHAR(20) NOT NULL,
        reason TEXT NULL,
        ip VARCHAR(64) NULL,
        processedAt DATETIME NULL,
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_processedAt (processedAt)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);

    // Moderation: hidden content (auto-hidden after enough reports, or by a
    // moderator) and users banned from posting in the community
    await addColumnIfMissing(connection, "posts", "hiddenAt", "DATETIME NULL");
    await addColumnIfMissing(connection, "comments", "hiddenAt", "DATETIME NULL");
    await addColumnIfMissing(
      connection,
      "users",
      "communityBannedAt",
      "DATETIME NULL",
    );

    // Reports of posts, comments and users (one per reporter and target)
    await connection.query(`
      CREATE TABLE IF NOT EXISTS content_reports (
        id INT PRIMARY KEY AUTO_INCREMENT,
        reporterId INT NOT NULL,
        targetType ENUM('post', 'comment', 'user') NOT NULL,
        targetId INT NOT NULL,
        reportedUserId INT NULL,
        reason VARCHAR(32) NOT NULL,
        details VARCHAR(1000) NULL,
        status ENUM('open', 'dismissed', 'actioned') NOT NULL DEFAULT 'open',
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        resolvedAt DATETIME NULL,
        FOREIGN KEY (reporterId) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (reportedUserId) REFERENCES users(id) ON DELETE CASCADE,
        UNIQUE KEY unique_report (reporterId, targetType, targetId),
        INDEX idx_status_target (status, targetType, targetId)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);

    // Users a user has blocked (their posts and comments are hidden from them)
    await connection.query(`
      CREATE TABLE IF NOT EXISTS user_blocks (
        blockerId INT NOT NULL,
        blockedId INT NOT NULL,
        createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (blockerId, blockedId),
        FOREIGN KEY (blockerId) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (blockedId) REFERENCES users(id) ON DELETE CASCADE,
        INDEX idx_blockedId (blockedId)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);

    // Errors reported by the app, grouped by fingerprint and app build
    await connection.query(`
      CREATE TABLE IF NOT EXISTS client_errors (
        id INT PRIMARY KEY AUTO_INCREMENT,
        fingerprint CHAR(40) NOT NULL,
        appVersion VARCHAR(32) NOT NULL DEFAULT '',
        buildNumber VARCHAR(16) NOT NULL DEFAULT '',
        platform VARCHAR(16) NULL,
        osVersion VARCHAR(160) NULL,
        locale VARCHAR(16) NULL,
        errorType VARCHAR(200) NULL,
        message VARCHAR(1000) NULL,
        stack TEXT NULL,
        context VARCHAR(300) NULL,
        fatal TINYINT(1) NOT NULL DEFAULT 0,
        userId INT NULL,
        count INT NOT NULL DEFAULT 1,
        firstSeenAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        lastSeenAt DATETIME NOT NULL,
        FOREIGN KEY (userId) REFERENCES users(id) ON DELETE SET NULL,
        UNIQUE KEY unique_error (fingerprint, appVersion, buildNumber),
        INDEX idx_lastSeenAt (lastSeenAt)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);

    logger.success("All database tables created successfully");
  } catch (error) {
    logger.error("Error creating tables", error);
    throw error;
  } finally {
    connection.release();
  }
};

// Test database connection
export const connectDB = async (retries = 5) => {
  try {
    const connection = await pool.getConnection();
    logger.success(
      `Connected to MySQL in ${process.env.NODE_ENV || "development"} mode`,
    );
    connection.release();

    // Create tables on successful connection
    await createTables();
  } catch (err) {
    logger.error(`MySQL connection error: ${err.message}`);
    if (retries > 0) {
      logger.info(`Retrying connection... (${retries} attempts left)`);
      setTimeout(() => connectDB(retries - 1), 5000);
    } else {
      logger.error("Failed to connect to database after multiple attempts");
      process.exit(1);
    }
  }
};

// Graceful shutdown
export const closeDB = async () => {
  try {
    await pool.end();
    logger.info("MySQL connection pool closed");
  } catch (error) {
    logger.error("Error closing database connection", error);
  }
};

export default pool;

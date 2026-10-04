/**
 * Application Constants
 */

export const HTTP_STATUS = {
  OK: 200,
  CREATED: 201,
  NO_CONTENT: 204,
  BAD_REQUEST: 400,
  UNAUTHORIZED: 401,
  FORBIDDEN: 403,
  NOT_FOUND: 404,
  CONFLICT: 409,
  SERVER_ERROR: 500,
};

export const ERROR_CODES = {
  VALIDATION_ERROR: "VALIDATION_ERROR",
  AUTHENTICATION_ERROR: "AUTHENTICATION_ERROR",
  AUTHORIZATION_ERROR: "AUTHORIZATION_ERROR",
  NOT_FOUND: "NOT_FOUND",
  DUPLICATE_ENTRY: "DUPLICATE_ENTRY",
  SERVER_ERROR: "SERVER_ERROR",
};

export const SOCKET_EVENTS = {
  // Connection
  CONNECTION: "connection",
  DISCONNECT: "disconnect",
  AUTHENTICATE: "authenticate",

  // Posts
  NEW_POST: "newPost",
  POST_UPDATED: "postUpdated",
  POST_DELETED: "postDeleted",
  JOIN_POST: "joinPost",
  LEAVE_POST: "leavePost",

  // Comments
  NEW_COMMENT: "newComment",
  COMMENT_DELETED: "commentDeleted",

  // Likes
  NEW_LIKE: "newLike",

  // Farm Locations
  NEW_FARM: "newFarm",
  FARM_UPDATED: "farmUpdated",
  FARM_DELETED: "farmDeleted",

  // User
  USER_UPDATED: "userUpdated",
};

export const PAGINATION = {
  DEFAULT_PAGE: 1,
  DEFAULT_LIMIT: 20,
  MAX_LIMIT: 100,
};

export const FILE_UPLOAD = {
  MAX_SIZE: 10 * 1024 * 1024, // 10MB
  ALLOWED_IMAGE_TYPES: ["image/jpeg", "image/jpg", "image/png", "image/webp"],
  UPLOAD_DIR: "uploads/",
};

export default {
  HTTP_STATUS,
  ERROR_CODES,
  SOCKET_EVENTS,
  PAGINATION,
  FILE_UPLOAD,
};

// Environment variables
import dotenv from "dotenv";
dotenv.config();

export const JWT_SECRET =
  process.env.JWT_SECRET || "your-secret-key-change-in-production";
export const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || "7d";
export const GEMINI_API_KEY = process.env.GEMINI_API_KEY;

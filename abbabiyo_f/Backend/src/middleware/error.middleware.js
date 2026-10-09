import logger from "../utils/logger.js";
import multer from "multer";
import { AppError } from "../utils/appError.js";

const isProduction = process.env.NODE_ENV === "production";

const sendError = (res, statusCode, message, code = null) =>
  res.status(statusCode).json({
    success: false,
    error: code ? { message, code } : { message },
  });

export const errorHandler = (err, req, res, next) => {
  // Expected errors with a stable code for clients
  if (err instanceof AppError) {
    logger.warn(
      `${err.statusCode} ${req.method} ${req.originalUrl}: ${err.message}`,
    );
    return sendError(res, err.statusCode, err.message, err.code);
  }

  // Handle Multer errors
  if (err instanceof multer.MulterError) {
    if (err.code === "LIMIT_FILE_SIZE") {
      return sendError(res, 400, "File size too large. Maximum size is 10MB");
    }
    if (err.code === "LIMIT_FILE_COUNT") {
      return sendError(res, 400, "Too many files. Only one file allowed");
    }
    if (err.code === "LIMIT_UNEXPECTED_FILE") {
      return sendError(res, 400, "Unexpected field in file upload");
    }
  }

  // Handle file filter errors
  if (err.message && err.message.includes("Only image files")) {
    return sendError(res, 400, err.message);
  }

  // Handle AI-specific errors
  if (err.message && err.message.startsWith("AI_")) {
    logger.error(`AI error on ${req.method} ${req.originalUrl}: ${err.message}`);
    let userMessage = "AI service is currently unavailable";
    let statusCode = 503; // Service Unavailable

    switch (err.message) {
      case "AI_QUOTA_EXCEEDED":
        userMessage = "AI service quota exceeded. Please try again later.";
        statusCode = 429; // Too Many Requests
        break;
      case "AI_SERVICE_UNAVAILABLE":
        userMessage =
          "AI service is currently unavailable. Please try again later.";
        statusCode = 503;
        break;
      case "AI_CONFIG_ERROR":
        userMessage = "AI service configuration error. Please contact support.";
        statusCode = 500;
        break;
      case "AI_RATE_LIMITED":
        userMessage =
          "Too many AI requests. Please wait a moment before trying again.";
        statusCode = 429;
        break;
      case "AI_GENERAL_ERROR":
      default:
        userMessage = "AI service encountered an error. Please try again.";
        statusCode = 500;
        break;
    }

    return sendError(res, statusCode, userMessage);
  }

  // Unique key violated (e.g. two signups with one number at the same time)
  if (err.code === "ER_DUP_ENTRY") {
    logger.warn(`Duplicate entry on ${req.method} ${req.originalUrl}`);
    return sendError(res, 409, "Duplicate entry");
  }

  // Malformed or oversized request bodies (express.json)
  if (err.type === "entity.parse.failed") {
    return sendError(res, 400, "Invalid JSON body");
  }
  if (err.type === "entity.too.large") {
    return sendError(res, 413, "Request body too large");
  }

  const statusCode = err.statusCode || err.status || 500;

  if (statusCode < 500) {
    return sendError(res, statusCode, err.message || "Request failed");
  }

  // Unexpected errors: full details go to the log only. In production the
  // client gets a generic message (database and library errors can reveal
  // table names, queries or file paths).
  logger.error(
    `${statusCode} ${req.method} ${req.originalUrl}: ${err.stack || err.message}`,
  );
  return sendError(
    res,
    statusCode,
    isProduction
      ? "Internal Server Error"
      : err.message || "Internal Server Error",
  );
};

export const notFound = (req, res, next) => {
  const error = new Error(`Not Found - ${req.originalUrl}`);
  error.statusCode = 404;
  next(error);
};

import logger from "../utils/logger.js";
import multer from "multer";
import { AppError } from "../utils/appError.js";

export const errorHandler = (err, req, res, next) => {
  logger.error(`Error: ${err.message}`, err);

  // Expected errors with a stable code for clients
  if (err instanceof AppError) {
    return res.status(err.statusCode).json({
      success: false,
      error: err.code
        ? { message: err.message, code: err.code }
        : { message: err.message },
    });
  }

  // Handle Multer errors
  if (err instanceof multer.MulterError) {
    if (err.code === "LIMIT_FILE_SIZE") {
      return res.status(400).json({
        success: false,
        error: { message: "File size too large. Maximum size is 10MB" },
      });
    }
    if (err.code === "LIMIT_FILE_COUNT") {
      return res.status(400).json({
        success: false,
        error: { message: "Too many files. Only one file allowed" },
      });
    }
    if (err.code === "LIMIT_UNEXPECTED_FILE") {
      return res.status(400).json({
        success: false,
        error: { message: "Unexpected field in file upload" },
      });
    }
  }

  // Handle file filter errors
  if (err.message && err.message.includes("Only image files")) {
    return res.status(400).json({
      success: false,
      error: { message: err.message },
    });
  }

  // Handle AI-specific errors
  if (err.message && err.message.startsWith("AI_")) {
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

    return res.status(statusCode).json({
      success: false,
      error: { message: userMessage },
    });
  }

  const statusCode = err.statusCode || 500;
  const message = err.message || "Internal Server Error";

  res.status(statusCode).json({
    success: false,
    error: { message },
  });
};

export const notFound = (req, res, next) => {
  const error = new Error(`Not Found - ${req.originalUrl}`);
  error.statusCode = 404;
  next(error);
};

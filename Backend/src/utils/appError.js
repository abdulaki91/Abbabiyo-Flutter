/**
 * An error that is safe to show to API clients: it carries an HTTP status and
 * a stable machine-readable `code` (clients should branch on the code, not on
 * the English message).
 *
 * Messages of older endpoints are kept word for word: app builds that predate
 * the codes still recognise errors by their text.
 */
export class AppError extends Error {
  constructor(message, statusCode = 400, code = null) {
    super(message);
    this.name = "AppError";
    this.statusCode = statusCode;
    this.code = code;
  }

  static validation(message) {
    return new AppError(message, 400, ERROR_CODES.VALIDATION_ERROR);
  }

  static notFound(message) {
    return new AppError(message, 404, ERROR_CODES.NOT_FOUND);
  }

  static forbidden(message) {
    return new AppError(message, 403, ERROR_CODES.FORBIDDEN);
  }
}

export const ERROR_CODES = {
  VALIDATION_ERROR: "VALIDATION_ERROR",
  RESET_CODE_INVALID: "RESET_CODE_INVALID",
  TOO_MANY_REQUESTS: "TOO_MANY_REQUESTS",
  SMS_SEND_FAILED: "SMS_SEND_FAILED",
  INVALID_CREDENTIALS: "INVALID_CREDENTIALS",
  PHONE_ALREADY_REGISTERED: "PHONE_ALREADY_REGISTERED",
  CURRENT_PASSWORD_INCORRECT: "CURRENT_PASSWORD_INCORRECT",
  SESSION_EXPIRED: "SESSION_EXPIRED",
  NOT_FOUND: "NOT_FOUND",
  FORBIDDEN: "FORBIDDEN",
  FARM_COORDINATES_MISSING: "FARM_COORDINATES_MISSING",
  AI_RATE_LIMITED: "AI_RATE_LIMITED",
  COMMUNITY_BANNED: "COMMUNITY_BANNED",
};

export default AppError;

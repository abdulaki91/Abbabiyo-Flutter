/**
 * An error that is safe to show to API clients: it carries an HTTP status and
 * a stable machine-readable `code` (clients should branch on the code, not on
 * the English message).
 */
export class AppError extends Error {
  constructor(message, statusCode = 400, code = null) {
    super(message);
    this.name = "AppError";
    this.statusCode = statusCode;
    this.code = code;
  }
}

export const ERROR_CODES = {
  VALIDATION_ERROR: "VALIDATION_ERROR",
  RESET_CODE_INVALID: "RESET_CODE_INVALID",
  TOO_MANY_REQUESTS: "TOO_MANY_REQUESTS",
  SMS_SEND_FAILED: "SMS_SEND_FAILED",
};

export default AppError;

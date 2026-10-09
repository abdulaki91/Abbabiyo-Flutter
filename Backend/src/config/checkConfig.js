import logger from "../utils/logger.js";

// Values that appear in .env.example or as code defaults. Anyone who knows
// them can sign tokens for any account.
const PLACEHOLDER_JWT_SECRETS = new Set([
  "your-secret-key-change-in-production",
  "your-secret-key-change-in-production-use-long-random-string",
]);

/**
 * Checks the environment at startup. In production a missing or placeholder
 * JWT_SECRET stops the server; other gaps are logged as warnings.
 */
export const checkConfig = () => {
  const isProduction = process.env.NODE_ENV === "production";
  const secret = process.env.JWT_SECRET;

  if (!secret || PLACEHOLDER_JWT_SECRETS.has(secret)) {
    const message =
      "JWT_SECRET is missing or a placeholder. Set a long random value, " +
      'e.g. node -e "console.log(require(\'crypto\').randomBytes(48).toString(\'hex\'))"';
    if (isProduction) {
      logger.error(message);
      process.exit(1);
    }
    logger.warn(message);
  } else if (secret.length < 32) {
    logger.warn("JWT_SECRET is shorter than 32 characters; use a longer one.");
  }

  if (!process.env.GEMINI_API_KEY) {
    logger.warn("GEMINI_API_KEY is not set: AI features will fail.");
  }

  const adminToken = process.env.ADMIN_TOKEN;
  if (!adminToken || adminToken.length < 24) {
    logger.warn(
      "ADMIN_TOKEN is not set (24+ characters): the moderation page /admin is disabled.",
    );
  }

  const sms = process.env.SMS_PROVIDER || "log";
  if (isProduction && sms === "log") {
    logger.warn(
      "SMS_PROVIDER=log: password reset codes are written to logs/sms-outbox.log, not sent. Configure a real SMS provider.",
    );
  }
};

export default checkConfig;

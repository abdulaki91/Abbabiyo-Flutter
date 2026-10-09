import crypto from "crypto";
import { rateLimit, ipKeyGenerator } from "express-rate-limit";
import { ERROR_CODES } from "../utils/appError.js";

const MIN_TOKEN_LENGTH = 24;

const digest = (value) => crypto.createHash("sha256").update(value).digest();

/**
 * Moderator endpoints (/api/admin) and the admin page (/admin) use one shared
 * secret, ADMIN_TOKEN, sent in the `X-Admin-Token` header. Without a token of
 * at least 24 characters the admin API is off.
 */
export const requireAdmin = (req, res, next) => {
  const expected = process.env.ADMIN_TOKEN;
  if (!expected || expected.length < MIN_TOKEN_LENGTH) {
    return res.status(503).json({
      success: false,
      error: { message: "Admin access is not configured (ADMIN_TOKEN)" },
    });
  }

  const given = req.header("X-Admin-Token") || "";
  if (!crypto.timingSafeEqual(digest(given), digest(expected))) {
    return res.status(401).json({
      success: false,
      error: { message: "Invalid admin token" },
    });
  }
  next();
};

/** Failed admin logins per IP. */
export const adminLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 20,
  skipSuccessfulRequests: true,
  keyGenerator: (req) => ipKeyGenerator(req.ip),
  standardHeaders: "draft-8",
  legacyHeaders: false,
  message: {
    success: false,
    error: {
      message: "Too many attempts. Please try again later.",
      code: ERROR_CODES.TOO_MANY_REQUESTS,
    },
  },
});

import { rateLimit, ipKeyGenerator } from "express-rate-limit";
import { ERROR_CODES } from "../utils/appError.js";

// Mobile carriers put many subscribers behind one public IP, so limits are
// keyed by account or phone number where possible, not by IP alone.
//
// Counters live in this process's memory: they reset on restart, and each
// process (e.g. Passenger worker) counts separately.

const limitResponse = (message, code) => ({
  success: false,
  error: { message, code },
});

const positiveInt = (value, fallback) => {
  const parsed = Number.parseInt(value, 10);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback;
};

/**
 * AI endpoints (Gemini costs quota on every call), per signed-in user.
 * Runs after authenticateUser. Override with AI_REQUESTS_PER_HOUR.
 */
export const aiLimiter = rateLimit({
  windowMs: 60 * 60 * 1000,
  limit: positiveInt(process.env.AI_REQUESTS_PER_HOUR, 60),
  keyGenerator: (req) => `user:${req.user.id}`,
  standardHeaders: "draft-8",
  legacyHeaders: false,
  // The message avoids the word "quota": older app builds read that as the
  // daily Gemini quota being used up.
  message: limitResponse(
    "Too many AI requests. Please wait a moment before trying again.",
    ERROR_CODES.AI_RATE_LIMITED,
  ),
});

/**
 * Failed logins per phone number (brute-force protection). Successful
 * logins are not counted.
 */
export const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 10,
  skipSuccessfulRequests: true,
  keyGenerator: (req) => {
    const phone = req.body?.phoneNumber;
    return typeof phone === "string" && phone.trim()
      ? `phone:${phone.trim()}`
      : `ip:${ipKeyGenerator(req.ip)}`;
  },
  standardHeaders: "draft-8",
  legacyHeaders: false,
  message: limitResponse(
    "Too many login attempts. Please try again later.",
    ERROR_CODES.TOO_MANY_REQUESTS,
  ),
});

/**
 * GET /health/ai calls Gemini; one shared budget for all callers.
 */
export const aiHealthLimiter = rateLimit({
  windowMs: 60 * 60 * 1000,
  limit: 10,
  keyGenerator: () => "health-ai",
  standardHeaders: "draft-8",
  legacyHeaders: false,
  message: limitResponse(
    "AI health check limit reached. Try again later.",
    ERROR_CODES.TOO_MANY_REQUESTS,
  ),
});

import express from "express";
import { rateLimit } from "express-rate-limit";
import {
  signup,
  login,
  forgotPassword,
  resetPassword,
} from "../controllers/auth.controller.js";
import {
  validateSignup,
  validateLogin,
  validateForgotPassword,
  validateResetPassword,
} from "../middleware/validation.middleware.js";
import { loginLimiter } from "../middleware/rateLimit.middleware.js";

const router = express.Router();

// Per-IP limits for the password reset endpoints (per-number limits are
// enforced in PasswordResetService).
const resetLimiter = (limit) =>
  rateLimit({
    windowMs: 15 * 60 * 1000,
    limit,
    standardHeaders: "draft-8",
    legacyHeaders: false,
    message: {
      success: false,
      error: {
        message: "Too many requests. Please try again later.",
        code: "TOO_MANY_REQUESTS",
      },
    },
  });

router.post("/signup", validateSignup, signup);
router.post("/login", loginLimiter, validateLogin, login);
router.post(
  "/forgot-password",
  resetLimiter(10),
  validateForgotPassword,
  forgotPassword,
);
router.post(
  "/reset-password",
  resetLimiter(20),
  validateResetPassword,
  resetPassword,
);

export default router;

import express from "express";
import { rateLimit } from "express-rate-limit";
import { createReport } from "../controllers/moderation.controller.js";
import { authenticateUser } from "../middleware/auth.middleware.js";
import { ERROR_CODES } from "../utils/appError.js";

const router = express.Router();

// Per user, so one account cannot flood the moderation queue.
const reportLimiter = rateLimit({
  windowMs: 60 * 60 * 1000,
  limit: 30,
  keyGenerator: (req) => `user:${req.user.id}`,
  standardHeaders: "draft-8",
  legacyHeaders: false,
  message: {
    success: false,
    error: {
      message: "Too many reports. Please try again later.",
      code: ERROR_CODES.TOO_MANY_REQUESTS,
    },
  },
});

router.post("/", authenticateUser, reportLimiter, createReport);

export default router;

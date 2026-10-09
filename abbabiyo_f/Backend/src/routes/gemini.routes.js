import express from "express";
import { askGemini, prescribe } from "../controllers/gemini.controller.js";
import { authenticateUser } from "../middleware/auth.middleware.js";
import { aiLimiter } from "../middleware/rateLimit.middleware.js";

const router = express.Router();

// Signed-in users only, with a per-user hourly limit: every call uses Gemini
// quota.
router.post("/ask", authenticateUser, aiLimiter, askGemini);
router.post("/prescribe", authenticateUser, aiLimiter, prescribe);

export default router;

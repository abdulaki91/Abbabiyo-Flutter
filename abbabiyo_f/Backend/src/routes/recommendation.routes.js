import express from "express";
import { getRecommendations } from "../controllers/recommendation.controller.js";
import { authenticateUser } from "../middleware/auth.middleware.js";
import { aiLimiter } from "../middleware/rateLimit.middleware.js";

const router = express.Router();

router.post("/", authenticateUser, aiLimiter, getRecommendations);

export default router;

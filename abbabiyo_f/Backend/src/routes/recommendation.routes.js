import express from "express";
import { getRecommendations } from "../controllers/recommendation.controller.js";
import { authenticateUser } from "../middleware/auth.middleware.js";

const router = express.Router();

router.post("/", authenticateUser, getRecommendations);

export default router;

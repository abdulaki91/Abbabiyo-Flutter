import express from "express";
import authRoutes from "./auth.routes.js";
import userRoutes from "./user.routes.js";
import postRoutes from "./post.routes.js";
import commentRoutes from "./comment.routes.js";
import farmLocationRoutes from "./farmLocation.routes.js";
import geminiRoutes from "./gemini.routes.js";
import recommendationRoutes from "./recommendation.routes.js";
import deletionRoutes from "./deletion.routes.js";
import reportRoutes from "./report.routes.js";
import appRoutes from "./app.routes.js";
import adminRoutes from "./admin.routes.js";

const router = express.Router();

// Mount routes
router.use("/auth", authRoutes);
router.use("/users", userRoutes);
router.use("/posts", postRoutes);
router.use("/comments", commentRoutes);
router.use("/farm-locations", farmLocationRoutes);
router.use("/gemini", geminiRoutes);
router.use("/recommendations", recommendationRoutes);
router.use("/reports", reportRoutes);
router.use("/app", appRoutes);
router.use("/admin", adminRoutes);
router.use("/", deletionRoutes);

export default router;

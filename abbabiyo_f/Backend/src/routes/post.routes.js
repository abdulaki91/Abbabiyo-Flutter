import express from "express";
import {
  createPost,
  getAllPosts,
  getPostById,
  getPostsByAuthor,
  updatePost,
  deletePost,
  likePost,
} from "../controllers/post.controller.js";
import {
  authenticateUser,
  optionalAuth,
} from "../middleware/auth.middleware.js";
import { requireCommunityAccess } from "../middleware/community.middleware.js";
import { upload } from "../middleware/upload.middleware.js";
import { validatePost } from "../middleware/validation.middleware.js";

const router = express.Router();

router.post(
  "/",
  authenticateUser,
  requireCommunityAccess,
  upload.single("image"),
  validatePost,
  createPost,
);
// Public; signed-in callers don't see hidden posts or users they blocked.
router.get("/", optionalAuth, getAllPosts);
router.get("/author/me", authenticateUser, getPostsByAuthor);
router.get("/:postId", optionalAuth, getPostById);
router.put(
  "/:postId",
  authenticateUser,
  requireCommunityAccess,
  upload.single("image"),
  updatePost,
);
router.delete("/:postId", authenticateUser, deletePost);
router.post("/:postId/like", authenticateUser, likePost);

export default router;

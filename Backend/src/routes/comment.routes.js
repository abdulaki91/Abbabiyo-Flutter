import express from "express";
import {
  createComment,
  getCommentsByPost,
  getCommentByAuthor,
  updateComment,
  deleteComment,
} from "../controllers/comment.controller.js";
import {
  authenticateUser,
  optionalAuth,
} from "../middleware/auth.middleware.js";
import { requireCommunityAccess } from "../middleware/community.middleware.js";
import { validateComment } from "../middleware/validation.middleware.js";

const router = express.Router();

router.post(
  "/",
  authenticateUser,
  requireCommunityAccess,
  validateComment,
  createComment,
);
// Public; signed-in callers don't see comments by users they blocked.
router.get("/post/:postId", optionalAuth, getCommentsByPost);
router.get("/author/me", authenticateUser, getCommentByAuthor);
router.put(
  "/:commentId",
  authenticateUser,
  requireCommunityAccess,
  validateComment,
  updateComment,
);
router.delete("/:commentId", authenticateUser, deleteComment);

export default router;

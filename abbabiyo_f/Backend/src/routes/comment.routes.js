import express from "express";
import {
  createComment,
  getCommentsByPost,
  getCommentByAuthor,
  updateComment,
  deleteComment,
} from "../controllers/comment.controller.js";
import { authenticateUser } from "../middleware/auth.middleware.js";
import { validateComment } from "../middleware/validation.middleware.js";

const router = express.Router();

router.post("/", authenticateUser, validateComment, createComment);
router.get("/post/:postId", getCommentsByPost);
router.get("/author/me", authenticateUser, getCommentByAuthor);
router.put("/:commentId", authenticateUser, validateComment, updateComment);
router.delete("/:commentId", authenticateUser, deleteComment);

export default router;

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
import { authenticateUser } from "../middleware/auth.middleware.js";
import { upload } from "../middleware/upload.middleware.js";
import { validatePost } from "../middleware/validation.middleware.js";

const router = express.Router();

router.post(
  "/",
  authenticateUser,
  upload.single("image"),
  validatePost,
  createPost,
);
router.get("/", getAllPosts);
router.get("/author/me", authenticateUser, getPostsByAuthor);
router.get("/:postId", getPostById);
router.put("/:postId", authenticateUser, upload.single("image"), updatePost);
router.delete("/:postId", authenticateUser, deletePost);
router.post("/:postId/like", authenticateUser, likePost);

export default router;

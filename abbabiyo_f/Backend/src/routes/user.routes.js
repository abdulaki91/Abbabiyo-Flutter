import express from "express";
import {
  getUser,
  updateUser,
  changePassword,
  updateExpoPushToken,
  deleteAccount,
} from "../controllers/user.controller.js";
import {
  getBlockedUsers,
  blockUser,
  unblockUser,
} from "../controllers/moderation.controller.js";
import { authenticateUser } from "../middleware/auth.middleware.js";
import { upload } from "../middleware/upload.middleware.js";

const router = express.Router();

router.get("/profile", authenticateUser, getUser);
router.put(
  "/profile",
  authenticateUser,
  upload.single("profilePicture"),
  updateUser,
);
router.put("/change-password", authenticateUser, changePassword);
router.post("/push-token", authenticateUser, updateExpoPushToken);
router.delete("/account", authenticateUser, deleteAccount);

// Blocking (the blocked user's posts and comments are hidden from the caller)
router.get("/blocked", authenticateUser, getBlockedUsers);
router.post("/:userId/block", authenticateUser, blockUser);
router.delete("/:userId/block", authenticateUser, unblockUser);

export default router;

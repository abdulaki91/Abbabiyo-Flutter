import express from "express";
import {
  getSummary,
  getReports,
  resolveReports,
  getBannedUsers,
  setUserBan,
  getClientErrors,
  deleteClientError,
  getDeletionRequests,
  completeDeletionRequest,
} from "../controllers/admin.controller.js";
import { adminLimiter, requireAdmin } from "../middleware/admin.middleware.js";

const router = express.Router();

router.use(adminLimiter, requireAdmin);

router.get("/summary", getSummary);
router.get("/reports", getReports);
router.post("/reports/resolve", resolveReports);
router.get("/users/banned", getBannedUsers);
router.post("/users/:userId/ban", setUserBan(true));
router.post("/users/:userId/unban", setUserBan(false));
router.get("/errors", getClientErrors);
router.delete("/errors/:id", deleteClientError);
router.get("/deletion-requests", getDeletionRequests);
router.post("/deletion-requests/:id/complete", completeDeletionRequest);

export default router;

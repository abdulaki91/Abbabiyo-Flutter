import express from "express";
import { rateLimit, ipKeyGenerator } from "express-rate-limit";
import {
  getAppConfig,
  reportClientError,
} from "../controllers/app.controller.js";
import { optionalAuth } from "../middleware/auth.middleware.js";
import { ERROR_CODES } from "../utils/appError.js";

const router = express.Router();

// The app sends each distinct error once per session, so this only stops
// floods. Per IP: carrier NAT may group users, and dropping some reports
// under load is acceptable.
const errorReportLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 100,
  keyGenerator: (req) => ipKeyGenerator(req.ip),
  standardHeaders: "draft-8",
  legacyHeaders: false,
  message: {
    success: false,
    error: {
      message: "Too many error reports",
      code: ERROR_CODES.TOO_MANY_REQUESTS,
    },
  },
});

router.get("/config", getAppConfig);
router.post("/errors", errorReportLimiter, optionalAuth, reportClientError);

export default router;

import express from "express";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";
import logger from "../utils/logger.js";

const router = express.Router();

/**
 * @route   POST /api/account-deletion-request
 * @desc    Handle account deletion requests from web form
 * @access  Public
 */
export const submitDeletionRequest = asyncHandler(async (req, res) => {
  const { phoneNumber, reason, timestamp } = req.body;

  if (!phoneNumber) {
    throw new Error("Phone number is required");
  }

  // Log the deletion request for manual processing
  logger.info("Account deletion request received", {
    phoneNumber,
    reason: reason || "No reason provided",
    timestamp,
    ip: req.ip,
    userAgent: req.get("User-Agent"),
  });

  // In a production app, you might want to:
  // 1. Store this in a deletion_requests table
  // 2. Send email notifications to admins
  // 3. Set up automated processing after 30 days
  // 4. Send confirmation email to user

  const { response, statusCode } = ApiResponse.success(
    { success: true },
    "Account deletion request submitted successfully",
  );
  res.status(statusCode).json(response);
});

router.post("/account-deletion-request", submitDeletionRequest);

export default router;

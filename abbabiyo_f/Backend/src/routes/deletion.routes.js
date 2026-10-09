import express from "express";
import { rateLimit, ipKeyGenerator } from "express-rate-limit";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";
import { AppError, ERROR_CODES } from "../utils/appError.js";
import DeletionRequestModel from "../models/deletionRequest.model.js";
import logger from "../utils/logger.js";

const router = express.Router();

const deletionRequestLimiter = rateLimit({
  windowMs: 60 * 60 * 1000,
  limit: 20,
  keyGenerator: (req) => ipKeyGenerator(req.ip),
  standardHeaders: "draft-8",
  legacyHeaders: false,
  message: {
    success: false,
    error: {
      message: "Too many requests. Please try again later.",
      code: ERROR_CODES.TOO_MANY_REQUESTS,
    },
  },
});

/**
 * @route   POST /api/account-deletion-request
 * @desc    Store an account deletion request from the web form
 *          (account_deletion_requests table, processed by hand)
 * @access  Public
 */
export const submitDeletionRequest = asyncHandler(async (req, res) => {
  const { phoneNumber, reason } = req.body;

  if (
    typeof phoneNumber !== "string" ||
    !phoneNumber.trim() ||
    phoneNumber.trim().length > 20
  ) {
    throw AppError.validation("Phone number is required");
  }

  const id = await DeletionRequestModel.create({
    phoneNumber: phoneNumber.trim(),
    reason: typeof reason === "string" ? reason.slice(0, 2000) : null,
    ip: req.ip,
  });
  logger.info(`Account deletion request #${id} stored`);

  const { response, statusCode } = ApiResponse.success(
    { success: true },
    "Account deletion request submitted successfully",
  );
  res.status(statusCode).json(response);
});

router.post(
  "/account-deletion-request",
  deletionRequestLimiter,
  submitDeletionRequest,
);

export default router;

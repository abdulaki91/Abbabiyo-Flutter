import ModerationService, {
  REPORT_REASONS,
  REPORT_TARGETS,
} from "../services/moderation.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";
import { AppError } from "../utils/appError.js";

const positiveId = (value) => {
  const id = Number(value);
  return Number.isInteger(id) && id > 0 ? id : null;
};

/**
 * @route   POST /api/reports
 * @desc    Report a post, comment or user {targetType, targetId, reason, details?}
 * @access  Private
 */
export const createReport = asyncHandler(async (req, res) => {
  const { targetType, reason, details } = req.body;
  const targetId = positiveId(req.body.targetId);

  if (!REPORT_TARGETS.includes(targetType) || !targetId) {
    throw AppError.validation("A valid targetType and targetId are required");
  }
  if (!REPORT_REASONS.includes(reason)) {
    throw AppError.validation(
      `reason must be one of: ${REPORT_REASONS.join(", ")}`,
    );
  }
  if (details != null && typeof details !== "string") {
    throw AppError.validation("details must be text");
  }

  const result = await ModerationService.report(req.user.id, {
    targetType,
    targetId,
    reason,
    details: details?.trim().slice(0, 1000) || null,
  });

  const { response, statusCode } = ApiResponse.success(
    result,
    "Report received",
    201,
  );
  res.status(statusCode).json(response);
});

/**
 * @route   GET /api/users/blocked
 * @desc    Users the signed-in user blocked
 * @access  Private
 */
export const getBlockedUsers = asyncHandler(async (req, res) => {
  const users = await ModerationService.blockedUsers(req.user.id);
  const { response, statusCode } = ApiResponse.success({ users });
  res.status(statusCode).json(response);
});

/**
 * @route   POST /api/users/:userId/block
 * @desc    Block a user: their posts and comments are hidden from the caller
 * @access  Private
 */
export const blockUser = asyncHandler(async (req, res) => {
  const userId = positiveId(req.params.userId);
  if (!userId) throw AppError.validation("Invalid user id");

  await ModerationService.block(req.user.id, userId);
  const { response, statusCode } = ApiResponse.success(
    { blocked: true },
    "User blocked",
  );
  res.status(statusCode).json(response);
});

/**
 * @route   DELETE /api/users/:userId/block
 * @desc    Unblock a user
 * @access  Private
 */
export const unblockUser = asyncHandler(async (req, res) => {
  const userId = positiveId(req.params.userId);
  if (!userId) throw AppError.validation("Invalid user id");

  await ModerationService.unblock(req.user.id, userId);
  const { response, statusCode } = ApiResponse.success(
    { blocked: false },
    "User unblocked",
  );
  res.status(statusCode).json(response);
});

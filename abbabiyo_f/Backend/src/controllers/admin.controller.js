import ModerationService, {
  REPORT_TARGETS,
} from "../services/moderation.service.js";
import UserService from "../services/user.service.js";
import ClientErrorModel from "../models/clientError.model.js";
import DeletionRequestModel from "../models/deletionRequest.model.js";
import { ReportModel, UserModel } from "../models/index.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";
import { AppError } from "../utils/appError.js";

// Moderator API behind requireAdmin (see admin.routes.js), used by the
// admin page at /admin.

const send = (res, data, message) => {
  const { response, statusCode } = ApiResponse.success(data, message);
  res.status(statusCode).json(response);
};

const positiveId = (value) => {
  const id = Number(value);
  if (!Number.isInteger(id) || id <= 0) throw AppError.validation("Invalid id");
  return id;
};

/** @route GET /api/admin/summary */
export const getSummary = asyncHandler(async (req, res) => {
  const [openReports, errors, pendingDeletions, banned] = await Promise.all([
    ReportModel.countAllOpen(),
    ClientErrorModel.countSince(24),
    DeletionRequestModel.findPending(),
    UserModel.findCommunityBanned(),
  ]);
  send(res, {
    openReports,
    errorsLast24h: errors,
    pendingDeletions: pendingDeletions.length,
    bannedUsers: banned.length,
  });
});

/** @route GET /api/admin/reports */
export const getReports = asyncHandler(async (req, res) => {
  send(res, { reports: await ModerationService.openReports() });
});

/**
 * @route POST /api/admin/reports/resolve
 * @body  {targetType, targetId, action: "dismiss" | "remove", banAuthor?}
 */
export const resolveReports = asyncHandler(async (req, res) => {
  const { targetType, action, banAuthor } = req.body;
  if (!REPORT_TARGETS.includes(targetType)) {
    throw AppError.validation("Invalid targetType");
  }
  if (!["dismiss", "remove"].includes(action)) {
    throw AppError.validation('action must be "dismiss" or "remove"');
  }
  await ModerationService.resolve({
    targetType,
    targetId: positiveId(req.body.targetId),
    action,
    banAuthor: banAuthor === true,
  });
  send(res, { resolved: true });
});

/** @route GET /api/admin/users/banned */
export const getBannedUsers = asyncHandler(async (req, res) => {
  send(res, { users: await ModerationService.bannedUsers() });
});

/** @route POST /api/admin/users/:userId/ban and /unban */
export const setUserBan = (banned) =>
  asyncHandler(async (req, res) => {
    await ModerationService.setBan(positiveId(req.params.userId), banned);
    send(res, { banned });
  });

/** @route GET /api/admin/errors */
export const getClientErrors = asyncHandler(async (req, res) => {
  send(res, { errors: await ClientErrorModel.findRecent() });
});

/** @route DELETE /api/admin/errors/:id (marks an error as handled) */
export const deleteClientError = asyncHandler(async (req, res) => {
  await ClientErrorModel.delete(positiveId(req.params.id));
  send(res, { deleted: true });
});

/** @route GET /api/admin/deletion-requests */
export const getDeletionRequests = asyncHandler(async (req, res) => {
  send(res, { requests: await DeletionRequestModel.findPending() });
});

/**
 * @route POST /api/admin/deletion-requests/:id/complete
 * @desc  Deletes the account with the request's phone number (if any) and
 *        marks the request processed.
 */
export const completeDeletionRequest = asyncHandler(async (req, res) => {
  const request = await DeletionRequestModel.findById(positiveId(req.params.id));
  if (!request) throw AppError.notFound("Deletion request not found");

  const user = await UserModel.findByPhoneNumber(request.phoneNumber);
  if (user) await UserService.deleteAccount(user.id);
  await DeletionRequestModel.markProcessed(request.id);
  send(res, { accountDeleted: Boolean(user) });
});

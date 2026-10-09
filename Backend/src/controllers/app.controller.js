import ClientErrorService from "../services/clientError.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";
import { AppError } from "../utils/appError.js";

const DEFAULT_UPDATE_URL =
  "https://play.google.com/store/apps/details?id=com.abdulaki.Abbabiyo";

const nonNegativeInt = (value) => {
  const parsed = Number.parseInt(value, 10);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : 0;
};

/**
 * @route   GET /api/app/config
 * @desc    Update policy for the app. Builds below `minBuild` must update
 *          before they can be used; builds below `latestBuild` are offered
 *          the update. Set with MIN_APP_BUILD, LATEST_APP_BUILD,
 *          LATEST_APP_VERSION and APP_UPDATE_URL.
 * @access  Public
 */
export const getAppConfig = (req, res) => {
  res.set("Cache-Control", "public, max-age=300");
  const { response, statusCode } = ApiResponse.success({
    minBuild: nonNegativeInt(process.env.MIN_APP_BUILD),
    latestBuild: nonNegativeInt(process.env.LATEST_APP_BUILD),
    latestVersion: process.env.LATEST_APP_VERSION || "",
    updateUrl: process.env.APP_UPDATE_URL || DEFAULT_UPDATE_URL,
  });
  res.status(statusCode).json(response);
};

/**
 * @route   POST /api/app/errors
 * @desc    Error report from the app (crash reporting). Signed-in callers
 *          are linked to their account.
 * @access  Public
 */
export const reportClientError = asyncHandler(async (req, res) => {
  const { errorType, message } = req.body;
  if (typeof message !== "string" && typeof errorType !== "string") {
    throw AppError.validation("message or errorType is required");
  }

  await ClientErrorService.record(req.body, req.user?.id);
  const { response } = ApiResponse.success({ received: true });
  res.status(202).json(response);
});

import UserService from "../services/user.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";
import { emitUserUpdate } from "../events/socket.js";
import { AppError } from "../utils/appError.js";

/**
 * @route   GET /api/users/profile
 * @desc    Get user profile with farm locations
 * @access  Private
 */
export const getUser = asyncHandler(async (req, res) => {
  const userId = req.user.id;

  const user = await UserService.getUserProfile(userId);

  const { response, statusCode } = ApiResponse.success({ user });
  res.status(statusCode).json(response);
});

/**
 * @route   PUT /api/users/profile
 * @desc    Update user profile
 * @access  Private
 */
export const updateUser = asyncHandler(async (req, res) => {
  const { name, region, zone, woreda } = req.body;
  let profilePicture = req.user.profilePicture;

  // Handle file upload
  if (req.file) {
    // Use the protocol from the request
    const host = req.get("host");
    const protocol = req.protocol;
    profilePicture = `${protocol}://${host}/uploads/${req.file.filename}`;
  }

  // Only non-empty strings are applied (the phone number cannot be changed).
  const text = (value) =>
    typeof value === "string" && value.trim() ? value.trim() : undefined;
  const updates = {};
  if (text(name)) updates.name = text(name);
  if (profilePicture) updates.profilePicture = profilePicture;
  if (text(region)) updates.region = text(region);
  if (text(zone)) updates.zone = text(zone);
  if (text(woreda)) updates.woreda = text(woreda);

  const updatedUser = await UserService.updateProfile(req.user.id, updates);

  // Emit WebSocket event
  emitUserUpdate(req.io, updatedUser);

  const { response, statusCode } = ApiResponse.success(
    { user: updatedUser },
    "Profile updated successfully",
  );
  res.status(statusCode).json(response);
});

/**
 * @route   PUT /api/users/change-password
 * @desc    Change user password
 * @access  Private
 */
export const changePassword = asyncHandler(async (req, res) => {
  const { currentPassword, newPassword } = req.body;

  if (!currentPassword || !newPassword) {
    throw AppError.validation(
      "Current password and new password are required",
    );
  }

  // { user, token }: the new token replaces the caller's, because changing
  // the password signs out every earlier session.
  const result = await UserService.changePassword(
    req.user.id,
    currentPassword,
    newPassword,
  );

  const { response, statusCode } = ApiResponse.success(
    result,
    "Password changed successfully",
  );
  res.status(statusCode).json(response);
});

/**
 * @route   POST /api/users/push-token
 * @desc    Update expo push token
 * @access  Private
 */
export const updateExpoPushToken = asyncHandler(async (req, res) => {
  const userId = req.user.id;
  const { expoPushToken } = req.body;

  const result = await UserService.updatePushToken(userId, expoPushToken);

  const { response, statusCode } = ApiResponse.success(result);
  res.status(statusCode).json(response);
});

/**
 * @route   DELETE /api/users/account
 * @desc    Delete user account and all associated data
 * @access  Private
 */
export const deleteAccount = asyncHandler(async (req, res) => {
  const userId = req.user.id;

  const result = await UserService.deleteAccount(userId);

  const { response, statusCode } = ApiResponse.success(
    result,
    "Account deleted successfully",
  );
  res.status(statusCode).json(response);
});

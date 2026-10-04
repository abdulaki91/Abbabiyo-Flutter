import UserService from "../services/user.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";
import { emitUserUpdate } from "../events/socket.js";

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
  const { name, phoneNumber, region, zone, woreda } = req.body;
  let profilePicture = req.user.profilePicture;

  console.log("Update user request body:", req.body);
  console.log("Uploaded file:", req.file);
  console.log("Request host:", req.get("host"));
  console.log("Request protocol:", req.protocol);

  // Handle file upload
  if (req.file) {
    // Use the protocol from the request
    const host = req.get("host");
    const protocol = req.protocol;
    profilePicture = `${protocol}://${host}/uploads/${req.file.filename}`;

    console.log("New profile picture URL:", profilePicture);
  }

  const updates = {};
  if (name) updates.name = name;
  if (phoneNumber) updates.phoneNumber = phoneNumber;
  if (profilePicture) updates.profilePicture = profilePicture;
  if (region) updates.region = region;
  if (zone) updates.zone = zone;
  if (woreda) updates.woreda = woreda;

  console.log("Updates to apply:", updates);

  const updatedUser = await UserService.updateProfile(req.user.id, updates);

  console.log("Updated user profilePicture:", updatedUser.profilePicture);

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
    throw new Error("Current password and new password are required");
  }

  const updatedUser = await UserService.changePassword(
    req.user.id,
    currentPassword,
    newPassword,
  );

  const { response, statusCode } = ApiResponse.success(
    { user: updatedUser },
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

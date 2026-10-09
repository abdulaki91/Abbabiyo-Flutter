import { AppError, ERROR_CODES } from "../utils/appError.js";
import { UserModel, PostModel } from "../models/index.js";
import { removeUpload } from "../middleware/upload.middleware.js";
import AuthService from "./auth.service.js";

const UserService = {
  /**
   * Get user profile with farm locations
   */
  async getUserProfile(userId) {
    const user = await UserModel.findByIdWithFarmLocations(userId);
    if (!user) {
      throw AppError.notFound("User not found");
    }
    return user;
  },

  /**
   * Update user profile. A replaced profile picture is deleted.
   */
  async updateProfile(userId, updates) {
    // Get user
    const user = await UserModel.findById(userId);
    if (!user) {
      throw AppError.notFound("User not found");
    }

    // Update user
    const updatedUser = await UserModel.update(userId, updates);

    if (
      updates.profilePicture &&
      user.profilePicture &&
      updates.profilePicture !== user.profilePicture
    ) {
      await removeUpload(user.profilePicture);
    }
    return updatedUser;
  },

  /**
   * Change user password. Other sessions are signed out; the returned token
   * replaces the caller's.
   */
  async changePassword(userId, currentPassword, newPassword) {
    // Get user with password
    const user = await UserModel.findById(userId, true);
    if (!user) {
      throw AppError.notFound("User not found");
    }

    // Verify current password
    const isMatch = await UserModel.comparePassword(
      currentPassword,
      user.password,
    );
    if (!isMatch) {
      throw new AppError(
        "Current password is incorrect",
        400,
        ERROR_CODES.CURRENT_PASSWORD_INCORRECT,
      );
    }

    if (newPassword.length < 6) {
      throw AppError.validation("Password must be at least 6 characters");
    }

    // UserModel.update hashes the password
    const updatedUser = await UserModel.update(userId, {
      password: newPassword,
    });
    const token = await AuthService.issueToken(userId);
    return { user: updatedUser, token };
  },

  /**
   * Update expo push token
   */
  async updatePushToken(userId, expoPushToken) {
    if (!expoPushToken) {
      throw AppError.validation("Token is required");
    }

    await UserModel.update(userId, { expoPushToken });
    return { success: true, message: "Push token saved" };
  },

  /**
   * Delete user account and all associated data. Posts, comments, likes,
   * farm locations and reset codes are removed by the database (ON DELETE
   * CASCADE); uploaded files are deleted here.
   */
  async deleteAccount(userId) {
    // Get user to verify existence
    const user = await UserModel.findById(userId);
    if (!user) {
      throw AppError.notFound("User not found");
    }

    const files = [
      user.profilePicture,
      ...(await PostModel.findImagesByAuthor(userId)),
    ];

    await UserModel.delete(userId);
    await Promise.all(files.map(removeUpload));

    return { success: true, message: "Account deleted successfully" };
  },
};

export default UserService;

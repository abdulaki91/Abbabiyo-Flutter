import { AppError, ERROR_CODES } from "../utils/appError.js";
import { UserModel } from "../models/index.js";

const UserService = {
  /**
   * Get user profile with farm locations
   */
  async getUserProfile(userId) {
    const user = await UserModel.findByIdWithFarmLocations(userId);
    if (!user) {
      throw new Error("User not found");
    }
    return user;
  },

  /**
   * Update user profile
   */
  async updateProfile(userId, updates) {
    // Get user
    const user = await UserModel.findById(userId);
    if (!user) {
      throw new Error("User not found");
    }

    // Update user
    const updatedUser = await UserModel.update(userId, updates);
    return updatedUser;
  },

  /**
   * Change user password
   */
  async changePassword(userId, currentPassword, newPassword) {
    // Get user with password
    const user = await UserModel.findById(userId);
    if (!user) {
      throw new Error("User not found");
    }

    // Verify current password
    const userWithPassword = await UserModel.findByPhoneNumber(
      user.phoneNumber,
      true,
    );
    const isMatch = await UserModel.comparePassword(
      currentPassword,
      userWithPassword.password,
    );
    if (!isMatch) {
      throw new Error("Current password is incorrect");
    }

    if (newPassword.length < 6) {
      throw new AppError(
        "Password must be at least 6 characters",
        400,
        ERROR_CODES.VALIDATION_ERROR,
      );
    }

    // UserModel.update hashes the password
    const updatedUser = await UserModel.update(userId, {
      password: newPassword,
    });
    return updatedUser;
  },

  /**
   * Update expo push token
   */
  async updatePushToken(userId, expoPushToken) {
    if (!expoPushToken) {
      throw new Error("Token is required");
    }

    await UserModel.update(userId, { expoPushToken });
    return { success: true, message: "Push token saved" };
  },

  /**
   * Delete user account and all associated data
   */
  async deleteAccount(userId) {
    // Get user to verify existence
    const user = await UserModel.findById(userId);
    if (!user) {
      throw new Error("User not found");
    }

    // Delete all associated data
    // Note: You'll need to implement these delete methods in your models
    try {
      // Delete user's posts
      // await PostModel.deleteByUserId(userId);

      // Delete user's comments
      // await CommentModel.deleteByUserId(userId);

      // Delete user's farm locations
      // await FarmLocationModel.deleteByUserId(userId);

      // Finally delete the user
      await UserModel.delete(userId);

      return { success: true, message: "Account deleted successfully" };
    } catch (error) {
      throw new Error(`Failed to delete account: ${error.message}`);
    }
  },
};

export default UserService;

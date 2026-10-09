import crypto from "crypto";
import jwt from "jsonwebtoken";
import { UserModel } from "../models/index.js";
import { JWT_SECRET, JWT_EXPIRES_IN } from "../config/constants.js";
import { AppError, ERROR_CODES } from "../utils/appError.js";

/**
 * Tokens carry a stamp derived from the user's password hash (`pv`). Changing
 * or resetting the password changes the stamp, which signs out every session
 * issued before (see auth.middleware.js). Keyed with JWT_SECRET, so the stamp
 * reveals nothing about the hash.
 */
export const sessionStamp = (passwordHash) =>
  crypto
    .createHmac("sha256", JWT_SECRET)
    .update(passwordHash)
    .digest("hex")
    .slice(0, 16);

// Login answers with the same status for an unknown number and a wrong
// password; the messages are kept for app builds that match on them.
const invalidCredentials = (message) =>
  new AppError(message, 400, ERROR_CODES.INVALID_CREDENTIALS);

const AuthService = {
  /**
   * Register a new user
   */
  async signup(userData) {
    const { phoneNumber, name, password, location } = userData;
    const { region, zone, woreda } = location;

    // Validate location
    if (!region || !zone || !woreda) {
      throw AppError.validation("Please fill all location fields");
    }

    // Check if user exists
    const existingUser = await UserModel.findByPhoneNumber(phoneNumber);
    if (existingUser) {
      throw new AppError(
        "Phone number already exists",
        409,
        ERROR_CODES.PHONE_ALREADY_REGISTERED,
      );
    }

    // Create user
    const newUser = await UserModel.create({
      name,
      phoneNumber,
      password,
      region,
      zone,
      woreda,
    });

    const token = await this.issueToken(newUser.id);

    return { user: newUser, token };
  },

  /**
   * Login user
   */
  async login(phoneNumber, password) {
    // Find user with password
    const user = await UserModel.findByPhoneNumber(phoneNumber, true);
    if (!user) {
      throw invalidCredentials("Invalid phone number");
    }

    // Verify password
    const isMatch = await UserModel.comparePassword(password, user.password);
    if (!isMatch) {
      throw invalidCredentials("Wrong password");
    }

    const token = this.generateToken(user.id, user.password);

    // Remove password from response
    delete user.password;

    return { user, token };
  },

  /**
   * Generate a JWT for a user with the given password hash
   */
  generateToken(userId, passwordHash) {
    return jwt.sign({ userId, pv: sessionStamp(passwordHash) }, JWT_SECRET, {
      expiresIn: JWT_EXPIRES_IN,
    });
  },

  /**
   * Generate a JWT for a user's current password
   */
  async issueToken(userId) {
    const user = await UserModel.findById(userId, true);
    if (!user) throw AppError.notFound("User not found");
    return this.generateToken(user.id, user.password);
  },
};

export default AuthService;

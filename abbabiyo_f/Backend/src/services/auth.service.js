import jwt from "jsonwebtoken";
import { UserModel } from "../models/index.js";
import { JWT_SECRET, JWT_EXPIRES_IN } from "../config/constants.js";

const AuthService = {
  /**
   * Register a new user
   */
  async signup(userData) {
    const { phoneNumber, name, password, location } = userData;
    const { region, zone, woreda } = location;

    // Validate location
    if (!region || !zone || !woreda) {
      throw new Error("Please fill all location fields");
    }

    // Check if user exists
    const existingUser = await UserModel.findByPhoneNumber(phoneNumber);
    if (existingUser) {
      throw new Error("Phone number already exists");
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

    // Generate token
    const token = this.generateToken(newUser.id);

    return { user: newUser, token };
  },

  /**
   * Login user
   */
  async login(phoneNumber, password) {
    // Find user with password
    const user = await UserModel.findByPhoneNumber(phoneNumber, true);
    if (!user) {
      throw new Error("Invalid phone number");
    }

    // Verify password
    const isMatch = await UserModel.comparePassword(password, user.password);
    if (!isMatch) {
      throw new Error("Wrong password");
    }

    // Remove password from response
    delete user.password;

    // Generate token
    const token = this.generateToken(user.id);

    return { user, token };
  },

  /**
   * Generate JWT token
   */
  generateToken(userId) {
    return jwt.sign({ userId }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });
  },

  /**
   * Verify JWT token
   */
  verifyToken(token) {
    try {
      return jwt.verify(token, JWT_SECRET);
    } catch (error) {
      throw new Error("Invalid or expired token");
    }
  },
};

export default AuthService;

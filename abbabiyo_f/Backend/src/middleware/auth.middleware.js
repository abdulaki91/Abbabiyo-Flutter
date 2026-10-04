import jwt from "jsonwebtoken";
import { UserModel } from "../models/index.js";
import { JWT_SECRET } from "../config/constants.js";

export const authenticateUser = async (req, res, next) => {
  try {
    const token = req.header("Authorization")?.split(" ")[1];
    if (!token) {
      return res.status(401).json({
        success: false,
        error: { message: "Access denied. No token provided" },
      });
    }

    // Verify token
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = await UserModel.findById(decoded.userId);

    if (!req.user) {
      return res.status(401).json({
        success: false,
        error: { message: "User not found" },
      });
    }

    next();
  } catch (error) {
    console.error("Auth middleware error:", error);
    return res.status(401).json({
      success: false,
      error: { message: "Invalid or expired token" },
    });
  }
};

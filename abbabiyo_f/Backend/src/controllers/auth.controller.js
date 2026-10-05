import AuthService from "../services/auth.service.js";
import PasswordResetService from "../services/passwordReset.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";

/**
 * @route   POST /api/auth/signup
 * @desc    Register a new user
 * @access  Public
 */
export const signup = asyncHandler(async (req, res) => {
  const { phoneNumber, location, name, password } = req.body;

  const result = await AuthService.signup({
    phoneNumber,
    location,
    name,
    password,
  });

  const { response, statusCode } = ApiResponse.success(
    result,
    "User registered successfully",
    201,
  );
  res.status(statusCode).json(response);
});

/**
 * @route   POST /api/auth/login
 * @desc    Login user
 * @access  Public
 */
export const login = asyncHandler(async (req, res) => {
  const { phoneNumber, password } = req.body;

  const result = await AuthService.login(phoneNumber, password);

  const { response, statusCode } = ApiResponse.success(
    result,
    "Login successful",
  );
  res.status(statusCode).json(response);
});

/**
 * @route   POST /api/auth/forgot-password
 * @desc    Send a password reset code by SMS
 * @access  Public
 */
export const forgotPassword = asyncHandler(async (req, res) => {
  const { phoneNumber, language } = req.body;

  const result = await PasswordResetService.requestReset({
    phoneNumber: phoneNumber.trim(),
    language,
  });

  const { response, statusCode } = ApiResponse.success(
    result,
    "If this phone number is registered, a reset code has been sent",
  );
  res.status(statusCode).json(response);
});

/**
 * @route   POST /api/auth/reset-password
 * @desc    Set a new password with an SMS reset code
 * @access  Public
 */
export const resetPassword = asyncHandler(async (req, res) => {
  const { phoneNumber, code, newPassword } = req.body;

  await PasswordResetService.resetPassword({
    phoneNumber: phoneNumber.trim(),
    code: code.trim(),
    newPassword,
  });

  const { response, statusCode } = ApiResponse.success(
    null,
    "Password reset successfully",
  );
  res.status(statusCode).json(response);
});

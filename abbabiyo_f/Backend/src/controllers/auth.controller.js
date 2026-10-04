import AuthService from "../services/auth.service.js";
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

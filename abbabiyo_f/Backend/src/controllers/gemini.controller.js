import GeminiService from "../services/gemini.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";

/**
 * @route   POST /api/gemini/ask
 * @desc    Ask Gemini AI a question
 * @access  Public
 */
export const askGemini = asyncHandler(async (req, res) => {
  const { prompt, language } = req.body;

  const result = await GeminiService.askGemini(prompt, language);

  const { response, statusCode } = ApiResponse.success({ response: result });
  res.status(statusCode).json(response);
});

/**
 * @route   POST /api/gemini/prescribe
 * @desc    Get disease prescription from Gemini
 * @access  Public
 */
export const prescribe = asyncHandler(async (req, res) => {
  const { detectedDisease, language = "en" } = req.body;

  const prescription = await GeminiService.prescribeDisease(
    detectedDisease,
    language,
  );

  const { response, statusCode } = ApiResponse.success(prescription);
  res.status(statusCode).json(response);
});

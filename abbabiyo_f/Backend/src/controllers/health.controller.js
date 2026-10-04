import GeminiService from "../services/gemini.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";

/**
 * @route   GET /api/health/ai
 * @desc    Check AI service health
 * @access  Public
 */
export const checkAIHealth = asyncHandler(async (req, res) => {
  try {
    // Test with a simple prompt
    await GeminiService.askGemini("Hello", "en");

    const { response, statusCode } = ApiResponse.success({
      aiService: "available",
      message: "AI service is working properly",
    });
    res.status(statusCode).json(response);
  } catch (error) {
    // Return the specific AI error message
    let message = "AI service is currently unavailable";
    let statusCode = 503;

    if (error.message?.startsWith("AI_")) {
      switch (error.message) {
        case "AI_QUOTA_EXCEEDED":
          message = "AI service quota exceeded";
          statusCode = 429;
          break;
        case "AI_RATE_LIMITED":
          message = "AI service rate limited";
          statusCode = 429;
          break;
        case "AI_CONFIG_ERROR":
          message = "AI service configuration error";
          statusCode = 500;
          break;
        default:
          message = "AI service temporarily unavailable";
          statusCode = 503;
      }
    }

    const { response } = ApiResponse.error(message, statusCode);
    res.status(statusCode).json(response);
  }
});

import RecommendationService from "../services/recommendation.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";

/**
 * @route   POST /api/recommendations
 * @desc    Get farming recommendations
 * @access  Private
 */
export const getRecommendations = asyncHandler(async (req, res) => {
  const { farmerId, farmId, language = "en" } = req.body;

  // Validate required fields
  if (!farmerId) {
    const { response, statusCode } = ApiResponse.error(
      "Farmer ID is required",
      400,
    );
    return res.status(statusCode).json(response);
  }

  if (!farmId) {
    const { response, statusCode } = ApiResponse.error(
      "Farm ID is required",
      400,
    );
    return res.status(statusCode).json(response);
  }

  const recommendations = await RecommendationService.getRecommendations(
    farmerId,
    farmId,
    language,
  );

  const { response, statusCode } = ApiResponse.success(recommendations);
  res.status(statusCode).json(response);
});

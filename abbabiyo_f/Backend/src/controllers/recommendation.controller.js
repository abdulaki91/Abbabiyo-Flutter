import RecommendationService from "../services/recommendation.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";
import { AppError } from "../utils/appError.js";

/**
 * @route   POST /api/recommendations
 * @desc    Get farming recommendations for one of the signed-in user's farms
 * @access  Private
 */
export const getRecommendations = asyncHandler(async (req, res) => {
  const { farmerId, farmId, language = "en" } = req.body;

  // `farmerId` is optional; when sent it must be the signed-in user.
  if (farmerId != null && String(farmerId) !== String(req.user.id)) {
    throw AppError.forbidden("Unauthorized to get recommendations for this farmer");
  }

  if (!farmId) {
    throw AppError.validation("Farm ID is required");
  }

  const recommendations = await RecommendationService.getRecommendations(
    req.user.id,
    farmId,
    language,
  );

  const { response, statusCode } = ApiResponse.success(recommendations);
  res.status(statusCode).json(response);
});

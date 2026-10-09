import FarmLocationService from "../services/farmLocation.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";
import { AppError } from "../utils/appError.js";
import {
  emitNewFarm,
  emitFarmUpdate,
  emitFarmDelete,
} from "../events/socket.js";

// Farms always belong to the signed-in user. A `userId` in the path (kept
// for compatibility) must be theirs; one in the body is ignored.
const assertOwnUserId = (req) => {
  if (String(req.params.userId) !== String(req.user.id)) {
    throw AppError.forbidden("Unauthorized to access these farm locations");
  }
};

/**
 * @route   POST /api/farm-locations
 * @desc    Add a new farm location
 * @access  Private
 */
export const addFarmLocation = asyncHandler(async (req, res) => {
  const userId = req.user.id;
  const { name, lat, lon } = req.body;

  const result = await FarmLocationService.addFarmLocation(
    userId,
    name.trim(),
    lat,
    lon,
  );

  // Emit WebSocket event
  emitNewFarm(req.io, userId, result.farmLocations);

  const { response, statusCode } = ApiResponse.success(
    result,
    "Farm location added successfully",
  );
  res.status(statusCode).json(response);
});

/**
 * @route   PUT /api/farm-locations/:farmLocationId
 * @desc    Update a farm location
 * @access  Private
 */
export const updateFarmLocation = asyncHandler(async (req, res) => {
  const { farmLocationId } = req.params;
  const userId = req.user.id;
  const { name, lat, lon } = req.body;

  const result = await FarmLocationService.updateFarmLocation(
    userId,
    farmLocationId,
    { name: name.trim(), lat, lon },
  );

  // Emit WebSocket event
  emitFarmUpdate(req.io, userId, result.farmLocations);

  const { response, statusCode } = ApiResponse.success(
    result,
    "Farm location updated successfully",
  );
  res.status(statusCode).json(response);
});

/**
 * @route   DELETE /api/farm-locations/:userId/:farmLocationId
 * @desc    Delete a farm location
 * @access  Private
 */
export const deleteFarmLocation = asyncHandler(async (req, res) => {
  assertOwnUserId(req);
  const userId = req.user.id;
  const { farmLocationId } = req.params;

  const farmLocations = await FarmLocationService.deleteFarmLocation(
    userId,
    farmLocationId,
  );

  // Emit WebSocket event
  emitFarmDelete(req.io, userId, farmLocations);

  const { response, statusCode } = ApiResponse.success(
    { farmLocations },
    "Farm location deleted successfully",
  );
  res.status(statusCode).json(response);
});

/**
 * @route   GET /api/farm-locations/:userId
 * @desc    Get all farm locations of the signed-in user
 * @access  Private
 */
export const getAllFarmLocations = asyncHandler(async (req, res) => {
  assertOwnUserId(req);

  const farmLocations = await FarmLocationService.getAllFarmLocations(
    req.user.id,
  );

  const { response, statusCode } = ApiResponse.success({ farmLocations });
  res.status(statusCode).json(response);
});

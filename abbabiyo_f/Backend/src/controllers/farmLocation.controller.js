import FarmLocationService from "../services/farmLocation.service.js";
import { asyncHandler } from "../utils/asyncHandler.js";
import { ApiResponse } from "../utils/response.js";
import {
  emitNewFarm,
  emitFarmUpdate,
  emitFarmDelete,
} from "../events/socket.js";

/**
 * @route   POST /api/farm-locations
 * @desc    Add a new farm location
 * @access  Private
 */
export const addFarmLocation = asyncHandler(async (req, res) => {
  const { userId, name, lat, lon } = req.body;

  const result = await FarmLocationService.addFarmLocation(
    userId,
    name,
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
  const { userId, name, lat, lon } = req.body;

  const updates = {};
  if (name) updates.name = name;
  if (lat) updates.lat = lat;
  if (lon) updates.lon = lon;

  const result = await FarmLocationService.updateFarmLocation(
    userId,
    farmLocationId,
    updates,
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
  const { userId, farmLocationId } = req.params;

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
 * @desc    Get all farm locations for a user
 * @access  Public
 */
export const getAllFarmLocations = asyncHandler(async (req, res) => {
  const { userId } = req.params;

  const farmLocations = await FarmLocationService.getAllFarmLocations(userId);

  const { response, statusCode } = ApiResponse.success({ farmLocations });
  res.status(statusCode).json(response);
});

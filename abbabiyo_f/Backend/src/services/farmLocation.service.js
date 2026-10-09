import { FarmLocationModel } from "../models/index.js";
import { AppError } from "../utils/appError.js";

/**
 * Helper function to ensure lat/lon are numbers
 */
const normalizeFarmLocation = (farmLocation) => {
  if (!farmLocation) return null;
  return {
    ...farmLocation,
    lat: Number(farmLocation.lat),
    lon: Number(farmLocation.lon),
  };
};

/**
 * Helper function to normalize array of farm locations
 */
const normalizeFarmLocations = (farmLocations) => {
  return farmLocations.map(normalizeFarmLocation);
};

const FarmLocationService = {
  /**
   * Add a new farm location
   */
  async addFarmLocation(userId, name, lat, lon) {
    const newFarmLocation = await FarmLocationModel.create({
      userId,
      name,
      lat,
      lon,
    });

    // Get all farm locations for this user
    const farmLocations = await FarmLocationModel.findByUserId(userId);

    return {
      farmLocation: normalizeFarmLocation(newFarmLocation),
      farmLocations: normalizeFarmLocations(farmLocations),
    };
  },

  /**
   * Update farm location
   */
  async updateFarmLocation(userId, farmLocationId, updates) {
    // Check if farm location belongs to user
    const belongsToUser = await FarmLocationModel.belongsToUser(
      farmLocationId,
      userId,
    );

    if (!belongsToUser) {
      throw AppError.notFound("Farm location not found or unauthorized");
    }

    const updatedFarmLocation = await FarmLocationModel.update(
      farmLocationId,
      updates,
    );

    // Get all farm locations for this user
    const farmLocations = await FarmLocationModel.findByUserId(userId);

    return {
      farmLocation: normalizeFarmLocation(updatedFarmLocation),
      farmLocations: normalizeFarmLocations(farmLocations),
    };
  },

  /**
   * Delete farm location
   */
  async deleteFarmLocation(userId, farmLocationId) {
    // Check if farm location belongs to user
    const belongsToUser = await FarmLocationModel.belongsToUser(
      farmLocationId,
      userId,
    );

    if (!belongsToUser) {
      throw AppError.notFound("Farm location not found or unauthorized");
    }

    await FarmLocationModel.delete(farmLocationId);

    // Get remaining farm locations for this user
    const farmLocations = await FarmLocationModel.findByUserId(userId);

    return normalizeFarmLocations(farmLocations);
  },

  /**
   * Get all farm locations for a user
   */
  async getAllFarmLocations(userId) {
    const farmLocations = await FarmLocationModel.findByUserId(userId);
    return normalizeFarmLocations(farmLocations);
  },
};

export default FarmLocationService;

import { emitToUser } from "../socket.js";
import { SOCKET_EVENTS } from "../../config/constants.js";
import logger from "../../utils/logger.js";

/**
 * Emit new farm location event to specific user
 */
export const emitNewFarm = (userId, farmLocations) => {
  try {
    emitToUser(userId, SOCKET_EVENTS.NEW_FARM, farmLocations);
    logger.debug(`New farm event emitted to user ${userId}`);
  } catch (error) {
    logger.error("Error emitting new farm event", error);
  }
};

/**
 * Emit farm updated event to specific user
 */
export const emitFarmUpdated = (userId, farmLocations) => {
  try {
    emitToUser(userId, SOCKET_EVENTS.FARM_UPDATED, farmLocations);
    logger.debug(`Farm updated event emitted to user ${userId}`);
  } catch (error) {
    logger.error("Error emitting farm updated event", error);
  }
};

/**
 * Emit farm deleted event to specific user
 */
export const emitFarmDeleted = (userId, farmLocations) => {
  try {
    emitToUser(userId, SOCKET_EVENTS.FARM_DELETED, farmLocations);
    logger.debug(`Farm deleted event emitted to user ${userId}`);
  } catch (error) {
    logger.error("Error emitting farm deleted event", error);
  }
};

export default {
  emitNewFarm,
  emitFarmUpdated,
  emitFarmDeleted,
};

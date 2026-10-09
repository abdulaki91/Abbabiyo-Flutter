import express from "express";
import {
  addFarmLocation,
  updateFarmLocation,
  deleteFarmLocation,
  getAllFarmLocations,
} from "../controllers/farmLocation.controller.js";
import { authenticateUser } from "../middleware/auth.middleware.js";
import { validateFarmLocation } from "../middleware/validation.middleware.js";

const router = express.Router();

// Farm coordinates are private: every route acts on the signed-in user's
// farms only (see the controller).
router.post("/", authenticateUser, validateFarmLocation, addFarmLocation);
router.put(
  "/:farmLocationId",
  authenticateUser,
  validateFarmLocation,
  updateFarmLocation,
);
router.delete("/:userId/:farmLocationId", authenticateUser, deleteFarmLocation);
router.get("/:userId", authenticateUser, getAllFarmLocations);

export default router;

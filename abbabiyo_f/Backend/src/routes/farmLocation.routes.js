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

router.post("/", authenticateUser, validateFarmLocation, addFarmLocation);
router.put("/:farmLocationId", authenticateUser, updateFarmLocation);
router.delete("/:userId/:farmLocationId", authenticateUser, deleteFarmLocation);
router.get("/:userId", getAllFarmLocations);

export default router;

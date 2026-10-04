import express from "express";
import { askGemini, prescribe } from "../controllers/gemini.controller.js";

const router = express.Router();

router.post("/ask", askGemini);
router.post("/prescribe", prescribe);

export default router;

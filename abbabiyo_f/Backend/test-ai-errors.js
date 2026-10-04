#!/usr/bin/env node

/**
 * Test script to verify AI error handling
 */

import GeminiService from "./src/services/gemini.service.js";
import RecommendationService from "./src/services/recommendation.service.js";

console.log("🧪 Testing AI Error Handling...\n");

// Test 1: Test askGemini with invalid API key (simulate quota exceeded)
console.log("1. Testing askGemini error handling...");
try {
  await GeminiService.askGemini("Hello", "en");
  console.log("✅ askGemini succeeded (no error to test)");
} catch (error) {
  console.log(`❌ askGemini error: ${error.message}`);

  // Check if error code is structured
  if (error.message.startsWith("AI_")) {
    console.log("✅ Structured error code detected");
  } else {
    console.log("⚠️  Legacy error message format");
  }
}

console.log("\n2. Testing prescribeDisease error handling...");
try {
  await GeminiService.prescribeDisease("Test Disease", "en");
  console.log("✅ prescribeDisease succeeded (no error to test)");
} catch (error) {
  console.log(`❌ prescribeDisease error: ${error.message}`);

  // Check if error code is structured
  if (error.message.startsWith("AI_")) {
    console.log("✅ Structured error code detected");
  } else {
    console.log("⚠️  Legacy error message format");
  }
}

console.log("\n3. Testing recommendation service error handling...");
try {
  // This should fail because we don't have a valid farmer/farm ID
  await RecommendationService.getRecommendations("invalid", "invalid", "en");
  console.log("✅ getRecommendations succeeded (no error to test)");
} catch (error) {
  console.log(`❌ getRecommendations error: ${error.message}`);

  // Check if error code is structured (if it's an AI error)
  if (error.message.startsWith("AI_")) {
    console.log("✅ Structured AI error code detected");
  } else {
    console.log("ℹ️  Non-AI error (expected for invalid IDs)");
  }
}

console.log("\n✅ AI Error Handling Test Complete!");
console.log("\nStructured Error Codes:");
console.log("- AI_QUOTA_EXCEEDED: Daily quota limit reached");
console.log("- AI_SERVICE_UNAVAILABLE: Service temporarily unavailable");
console.log("- AI_CONFIG_ERROR: Configuration error");
console.log("- AI_RATE_LIMITED: Too many requests");
console.log("- AI_GENERAL_ERROR: Generic AI error");

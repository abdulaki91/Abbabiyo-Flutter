/**
 * Health Check Script
 * Run this to verify the backend is properly configured
 * Usage: node health-check.js
 */

import dotenv from "dotenv";
import { pool } from "./src/config/database.js";
import axios from "axios";

dotenv.config();

const checks = {
  environment: false,
  database: false,
  gemini: false,
  server: false,
};

console.log("🔍 Running health checks...\n");

// 1. Check Environment Variables
console.log("1️⃣  Checking environment variables...");
const requiredEnvVars = [
  "DB_HOST",
  "DB_USER",
  "DB_PASSWORD",
  "DB_NAME",
  "JWT_SECRET",
  "GEMINI_API_KEY",
];

const missingVars = requiredEnvVars.filter((varName) => !process.env[varName]);

if (missingVars.length === 0) {
  console.log("   ✅ All required environment variables are set");
  checks.environment = true;
} else {
  console.log("   ❌ Missing environment variables:", missingVars.join(", "));
}

// 2. Check Database Connection
console.log("\n2️⃣  Checking database connection...");
try {
  const [rows] = await pool.query("SELECT 1 as test");
  if (rows[0].test === 1) {
    console.log("   ✅ Database connection successful");
    checks.database = true;
  }
} catch (error) {
  console.log("   ❌ Database connection failed:", error.message);
}

// 3. Check Gemini API Key
console.log("\n3️⃣  Checking Gemini API configuration...");
if (process.env.GEMINI_API_KEY && process.env.GEMINI_API_KEY.length > 20) {
  console.log("   ✅ Gemini API key is configured");
  checks.gemini = true;
} else {
  console.log("   ❌ Gemini API key is missing or invalid");
}

// 4. Check if server is running (optional)
console.log("\n4️⃣  Checking if server is running...");
const port = process.env.PORT || 3000;
try {
  const response = await axios.get(`http://localhost:${port}/health`, {
    timeout: 3000,
  });
  if (response.data.success) {
    console.log("   ✅ Server is running and responding");
    checks.server = true;
  }
} catch (error) {
  console.log(
    "   ⚠️  Server is not running (this is OK if you haven't started it yet)",
  );
}

// Summary
console.log("\n" + "=".repeat(50));
console.log("📊 Health Check Summary:");
console.log("=".repeat(50));
console.log(`Environment Variables: ${checks.environment ? "✅" : "❌"}`);
console.log(`Database Connection:   ${checks.database ? "✅" : "❌"}`);
console.log(`Gemini API Key:        ${checks.gemini ? "✅" : "❌"}`);
console.log(`Server Running:        ${checks.server ? "✅" : "⚠️ "}`);
console.log("=".repeat(50));

const criticalChecks = checks.environment && checks.database && checks.gemini;

if (criticalChecks) {
  console.log(
    "\n✅ All critical checks passed! You're ready to start the server.",
  );
  console.log("\nStart the server with:");
  console.log("  npm start              (development)");
  console.log("  npm run pm2:start      (production with PM2)");
} else {
  console.log("\n❌ Some critical checks failed. Please fix the issues above.");
  process.exit(1);
}

// Close database connection
await pool.end();
process.exit(0);

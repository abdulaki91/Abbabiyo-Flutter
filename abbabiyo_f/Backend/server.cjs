/**
 * Production Server Entry Point (CommonJS)
 * This file is used for production deployments that require CommonJS
 */

require("dotenv").config();
const http = require("http");

// Import the ES module app
import("./index.js")
  .then(({ server }) => {
    console.log("✅ Production server started successfully");
  })
  .catch((error) => {
    console.error("❌ Failed to start production server:", error);
    process.exit(1);
  });

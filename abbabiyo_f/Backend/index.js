import http from "http";
import dotenv from "dotenv";

dotenv.config();

import app from "./src/app.js";
import { connectDB, pool } from "./src/config/database.js";
import { initializeSocket } from "./src/events/socket.js";
import logger from "./src/utils/logger.js";
import routes from "./src/routes/index.js";

const server = http.createServer(app);

// Initialize WebSocket
const io = initializeSocket(server);
app.set("socketio", io);

// Attach socket to all requests
app.use((req, res, next) => {
  req.io = io;
  next();
});

// Database health check
app.get("/health/db", async (req, res) => {
  try {
    await pool.query("SELECT 1");
    res.status(200).json({
      status: "ok",
      database: "connected",
      timestamp: new Date().toISOString(),
    });
  } catch (error) {
    res.status(503).json({
      status: "error",
      message: "Database health check failed",
      error: error.message,
    });
  }
});

// AI service health check
app.get("/health/ai", async (req, res) => {
  try {
    // Import here to avoid circular dependencies
    const { checkAIHealth } =
      await import("./src/controllers/health.controller.js");
    await checkAIHealth(req, res);
  } catch (error) {
    res.status(503).json({
      status: "error",
      message: "AI service health check failed",
      error: error.message,
    });
  }
});

// Mount API routes
app.use("/api", routes);

// Graceful shutdown
process.on("SIGTERM", async () => {
  logger.info("SIGTERM received, closing server gracefully");
  server.close(async () => {
    logger.info("Server closed");
    await pool.end();
    logger.info("MySQL connection closed");
    process.exit(0);
  });
});

// Initialize database connection and start server
connectDB().then(() => {
  const PORT = process.env.PORT || 3000;
  server.listen(PORT, () => {
    logger.success(
      `Server running on port ${PORT} in ${process.env.NODE_ENV || "development"} mode`,
    );
  });
});

export { app, server };

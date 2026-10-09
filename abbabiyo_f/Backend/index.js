import http from "http";
import dotenv from "dotenv";

dotenv.config();

import app from "./src/app.js";
import { checkConfig } from "./src/config/checkConfig.js";
import { connectDB, pool } from "./src/config/database.js";
import { initializeSocket } from "./src/events/socket.js";
import logger from "./src/utils/logger.js";

checkConfig();

const server = http.createServer(app);

// Initialize WebSocket
const io = initializeSocket(server);
app.set("socketio", io);

// Attach socket to all requests
app.use((req, res, next) => {
  req.io = io;
  next();
});

// Health checks (/health, /health/db, /health/ai) are defined in src/app.js.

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

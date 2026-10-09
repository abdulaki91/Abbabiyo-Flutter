import express from "express";
import compression from "compression";
import cors from "cors";
import helmet from "helmet";
import morgan from "morgan";
import path from "path";
import { fileURLToPath } from "url";
import fs from "fs";
import routes from "./routes/index.js";
import { errorHandler, notFound } from "./middleware/error.middleware.js";
import { pool } from "./config/database.js";
import { checkAIHealth } from "./controllers/health.controller.js";
import { aiHealthLimiter } from "./middleware/rateLimit.middleware.js";
import logger from "./utils/logger.js";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();

// Trust proxy (important for production behind reverse proxy)
app.set("trust proxy", 1);

// Security middleware
app.use(
  helmet({
    crossOriginResourcePolicy: { policy: "cross-origin" },
    contentSecurityPolicy: {
      directives: {
        defaultSrc: ["'self'"],
        imgSrc: ["'self'", "data:", "https:"],
      },
    },
  }),
);

// Gzip responses: many users are on slow mobile connections
app.use(compression());

// CORS configuration
const corsOrigins = process.env.CORS_ORIGIN
  ? process.env.CORS_ORIGIN.split(",").map((origin) => origin.trim())
  : "*";

app.use(
  cors({
    origin: corsOrigins,
    credentials: true,
    methods: ["GET", "POST", "PUT", "DELETE", "PATCH"],
    allowedHeaders: ["Content-Type", "Authorization"],
  }),
);

// Body parsing middleware (images are uploaded as multipart, see
// upload.middleware.js, so JSON and form bodies stay small)
app.use(express.json({ limit: "1mb" }));
app.use(express.urlencoded({ extended: true, limit: "1mb" }));

// Logging middleware
const isProduction = process.env.NODE_ENV === "production";

if (isProduction) {
  // Create logs directory if it doesn't exist
  const logsDir = path.join(__dirname, "../logs");
  if (!fs.existsSync(logsDir)) {
    fs.mkdirSync(logsDir, { recursive: true });
  }

  // Create write stream for access logs
  const accessLogStream = fs.createWriteStream(
    path.join(logsDir, "access.log"),
    { flags: "a" },
  );

  app.use(morgan("combined", { stream: accessLogStream }));
} else {
  app.use(morgan("dev"));
}

// Static files with caching
app.use(
  "/uploads",
  express.static(path.join(__dirname, "../uploads"), {
    maxAge: isProduction ? "30d" : 0,
    etag: true,
    lastModified: true,
  }),
);

// Serve delete account page
app.use(express.static(path.join(__dirname, "../public")));

// Delete account page route
app.get("/delete-account", (req, res) => {
  res.sendFile(path.join(__dirname, "../public/delete-account.html"));
});

// Privacy policy (linked from the app's Settings and the store listing)
app.get("/privacy", (req, res) => {
  res.sendFile(path.join(__dirname, "../public/privacy-policy.html"));
});

// Terms of use and community rules (accepted when registering)
app.get("/terms", (req, res) => {
  res.sendFile(path.join(__dirname, "../public/terms.html"));
});

// Moderation and monitoring page (needs ADMIN_TOKEN, see admin.routes.js)
app.get("/admin", (req, res) => {
  res.set({ "X-Robots-Tag": "noindex", "Cache-Control": "no-store" });
  res.sendFile(path.join(__dirname, "../public/admin.html"));
});

// Health checks (registered before the 404 handler so they are reachable)

// The Node.js server is up.
app.get("/health", (req, res) => {
  res.status(200).json({
    success: true,
    message: "Server is running",
    environment: process.env.NODE_ENV || "development",
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
  });
});

// The database answers a query. On failure only the MySQL error code is
// returned (e.g. ER_ACCESS_DENIED_ERROR); the full error goes to the log.
app.get("/health/db", async (req, res) => {
  try {
    await pool.query("SELECT 1");
    res.status(200).json({
      success: true,
      message: "Database connected",
      timestamp: new Date().toISOString(),
    });
  } catch (error) {
    logger.error(`Database health check failed: ${error.message}`);
    res.status(503).json({
      success: false,
      error: {
        message: "Database health check failed",
        code: error.code || "UNKNOWN",
      },
    });
  }
});

// Gemini answers a one-word prompt. Each call uses AI quota: don't poll it
// (limited to a few calls per hour for everyone).
app.get("/health/ai", aiHealthLimiter, checkAIHealth);

// API routes
app.use("/api", routes);

// 404 handler
app.use(notFound);

// Error handler
app.use(errorHandler);

export default app;

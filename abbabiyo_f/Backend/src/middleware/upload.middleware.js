import multer from "multer";
import path from "path";
import { fileURLToPath } from "url";
import fs from "fs";
import logger from "../utils/logger.js";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Ensure uploads directory exists
export const uploadsDir = path.join(__dirname, "../../uploads");
if (!fs.existsSync(uploadsDir)) {
  fs.mkdirSync(uploadsDir, { recursive: true });
}

/**
 * Deletes an uploaded file given its stored URL (`<any host>/uploads/<name>`).
 * Other URLs and missing files are ignored; only files directly inside
 * uploads/ can be removed.
 */
export const removeUpload = async (url) => {
  if (typeof url !== "string") return;
  let pathname;
  try {
    pathname = decodeURIComponent(new URL(url, "http://localhost").pathname);
  } catch {
    return;
  }
  if (!pathname.startsWith("/uploads/")) return;
  const name = path.basename(pathname);
  if (!name || name.startsWith(".")) return;
  try {
    await fs.promises.unlink(path.join(uploadsDir, name));
  } catch (error) {
    if (error.code !== "ENOENT") {
      logger.warn(`Could not delete upload ${name}: ${error.message}`);
    }
  }
};

// Configure storage
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadsDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + "-" + Math.round(Math.random() * 1e9);
    const ext = path.extname(file.originalname).toLowerCase();
    cb(null, file.fieldname + "-" + uniqueSuffix + ext);
  },
});

// File filter
const fileFilter = (req, file, cb) => {
  const allowedTypes = /jpeg|jpg|png|gif|webp/;
  const extname = allowedTypes.test(
    path.extname(file.originalname).toLowerCase(),
  );
  const mimetype = allowedTypes.test(file.mimetype);

  if (mimetype && extname) {
    return cb(null, true);
  } else {
    cb(new Error("Only image files (JPEG, PNG, GIF, WebP) are allowed"));
  }
};

// Create multer instance
export const upload = multer({
  storage,
  limits: {
    fileSize: 10 * 1024 * 1024, // 10MB limit (increased for better quality)
    files: 1, // Only one file at a time
  },
  fileFilter,
});

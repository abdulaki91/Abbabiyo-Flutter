/**
 * Simple Logger Utility
 * Can be extended with Winston or other logging libraries
 */

const isDevelopment = process.env.NODE_ENV === "development";

export const logger = {
  info: (message, meta = {}) => {
    console.log(`ℹ️  [INFO] ${message}`, isDevelopment ? meta : "");
  },

  error: (message, error = {}) => {
    console.error(`❌ [ERROR] ${message}`, isDevelopment ? error : "");
  },

  warn: (message, meta = {}) => {
    console.warn(`⚠️  [WARN] ${message}`, isDevelopment ? meta : "");
  },

  debug: (message, meta = {}) => {
    if (isDevelopment) {
      console.log(`🐛 [DEBUG] ${message}`, meta);
    }
  },

  success: (message, meta = {}) => {
    console.log(`✅ [SUCCESS] ${message}`, isDevelopment ? meta : "");
  },
};

export default logger;

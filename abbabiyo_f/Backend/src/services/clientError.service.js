import crypto from "crypto";
import ClientErrorModel from "../models/clientError.model.js";

const text = (value, max) =>
  typeof value === "string" && value.trim() ? value.trim().slice(0, max) : null;

/**
 * Groups occurrences of the same error. Uses the error type, the message
 * without numbers (ids, sizes, times) and the first stack frames. Absolute
 * addresses in obfuscated release traces change on every run and are
 * dropped; the `virt` offsets are stable within a build.
 */
export const fingerprint = ({ errorType, message, stack }) => {
  const frames = (stack || "")
    .split("\n")
    .map((line) => line.trim())
    .filter((line) => line.startsWith("#"))
    .slice(0, 6)
    .map((line) => line.replace(/\babs [0-9a-f]+\s*/i, ""));
  const normalizedMessage = (message || "").replace(/\d+/g, "#").slice(0, 300);
  return crypto
    .createHash("sha1")
    .update([errorType || "", normalizedMessage, ...frames].join("\n"))
    .digest("hex");
};

const ClientErrorService = {
  /**
   * Stores an error report from the app. Oversized fields are truncated.
   */
  async record(body, userId) {
    const error = {
      errorType: text(body.errorType, 200),
      message: text(body.message, 1000),
      stack: text(body.stack, 16000),
      context: text(body.context, 300),
      appVersion: text(body.appVersion, 32) ?? "",
      buildNumber: text(String(body.buildNumber ?? ""), 16) ?? "",
      platform: text(body.platform, 16),
      osVersion: text(body.osVersion, 160),
      locale: text(body.locale, 16),
      fatal: body.fatal === true,
      userId: userId ?? null,
    };
    error.fingerprint = fingerprint(error);

    await ClientErrorModel.record(error);
    // Cheap with the lastSeenAt index; keeps the table bounded.
    if (Math.random() < 0.05) await ClientErrorModel.deleteStale();
  },
};

export default ClientErrorService;

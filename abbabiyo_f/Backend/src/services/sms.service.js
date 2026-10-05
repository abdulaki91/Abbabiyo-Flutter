import axios from "axios";
import fs from "fs/promises";
import path from "path";
import { fileURLToPath } from "url";
import logger from "../utils/logger.js";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const OUTBOX_FILE = path.join(__dirname, "../../logs/sms-outbox.log");

/**
 * Sends SMS messages through the provider named by SMS_PROVIDER:
 *
 * - `log` (default): development only. Messages are NOT delivered; they are
 *   written to the server log and to logs/sms-outbox.log.
 * - `afromessage`: AfroMessage (Ethiopia). Requires AFROMESSAGE_TOKEN;
 *   AFROMESSAGE_IDENTIFIER_ID and AFROMESSAGE_SENDER are optional.
 */
const providers = {
  async log(to, message) {
    logger.warn(`[SMS not delivered: SMS_PROVIDER=log] to ${to}: ${message}`);
    await fs.mkdir(path.dirname(OUTBOX_FILE), { recursive: true });
    await fs.appendFile(
      OUTBOX_FILE,
      `${new Date().toISOString()}\t${to}\t${message}\n`,
    );
  },

  async afromessage(to, message) {
    const token = process.env.AFROMESSAGE_TOKEN;
    if (!token) throw new Error("AFROMESSAGE_TOKEN is not configured");

    const params = { to, message };
    if (process.env.AFROMESSAGE_IDENTIFIER_ID) {
      params.from = process.env.AFROMESSAGE_IDENTIFIER_ID;
    }
    if (process.env.AFROMESSAGE_SENDER) {
      params.sender = process.env.AFROMESSAGE_SENDER;
    }

    const { data } = await axios.get(
      process.env.AFROMESSAGE_API_URL || "https://api.afromessage.com/api/send",
      {
        params,
        headers: { Authorization: `Bearer ${token}` },
        timeout: 15000,
      },
    );
    if (data?.acknowledge !== "success") {
      throw new Error(
        `AfroMessage rejected the message: ${JSON.stringify(data?.response ?? data)}`,
      );
    }
  },
};

export const smsProviderName = () =>
  (process.env.SMS_PROVIDER || "log").trim().toLowerCase();

const SmsService = {
  async send(to, message) {
    const name = smsProviderName();
    const provider = providers[name];
    if (!provider) throw new Error(`Unknown SMS_PROVIDER "${name}"`);
    await provider(to, message);
  },
};

export default SmsService;

import crypto from "crypto";
import { UserModel } from "../models/index.js";
import PasswordResetModel from "../models/passwordReset.model.js";
import SmsService from "./sms.service.js";
import { JWT_SECRET } from "../config/constants.js";
import { AppError, ERROR_CODES } from "../utils/appError.js";
import logger from "../utils/logger.js";

export const PASSWORD_RESET = {
  CODE_TTL_SECONDS: 10 * 60,
  RESEND_AFTER_SECONDS: 60,
  MAX_CODES_PER_HOUR: 5,
  MAX_ATTEMPTS: 5,
};

/** Keyed hash, so a leaked table cannot be brute-forced offline. */
const hashCode = (userId, code) =>
  crypto
    .createHmac("sha256", JWT_SECRET)
    .update(`${userId}:${code}`)
    .digest("hex");

const resetMessage = (code, language) => {
  const minutes = PASSWORD_RESET.CODE_TTL_SECONDS / 60;
  switch (language) {
    case "am":
      return `የAbbAbiyo የይለፍ ቃል መቀየሪያ ኮድ፦ ${code}። ኮዱ ለ${minutes} ደቂቃ ብቻ ያገለግላል። ለማንም አያጋሩ።`;
    case "om":
      return `Koodii jecha darbii AbbAbiyo haaromsuu: ${code}. Daqiiqaa ${minutes} qofaaf hojjeta. Nama kamiifuu hin kenninaa.`;
    default:
      return `AbbAbiyo password reset code: ${code}. It expires in ${minutes} minutes. Do not share it with anyone.`;
  }
};

const invalidCode = () =>
  new AppError(
    "Invalid or expired reset code",
    400,
    ERROR_CODES.RESET_CODE_INVALID,
  );

const PasswordResetService = {
  /**
   * Send a 6-digit reset code by SMS. The response is the same whether or
   * not the number is registered, so it cannot be used to discover accounts.
   */
  async requestReset({ phoneNumber, language }) {
    const result = {
      expiresInSeconds: PASSWORD_RESET.CODE_TTL_SECONDS,
      resendAfterSeconds: PASSWORD_RESET.RESEND_AFTER_SECONDS,
    };

    await PasswordResetModel.deleteStale();
    const user = await UserModel.findByPhoneNumber(phoneNumber);
    if (!user) return result;

    const { secondsSinceLast, lastHour } =
      await PasswordResetModel.recentActivity(user.id);
    if (
      (secondsSinceLast !== null &&
        secondsSinceLast < PASSWORD_RESET.RESEND_AFTER_SECONDS) ||
      lastHour >= PASSWORD_RESET.MAX_CODES_PER_HOUR
    ) {
      throw new AppError(
        "Too many reset requests. Please wait before trying again.",
        429,
        ERROR_CODES.TOO_MANY_REQUESTS,
      );
    }

    const code = crypto.randomInt(0, 1_000_000).toString().padStart(6, "0");
    const resetId = await PasswordResetModel.create(
      user.id,
      hashCode(user.id, code),
      PASSWORD_RESET.CODE_TTL_SECONDS,
    );

    try {
      await SmsService.send(user.phoneNumber, resetMessage(code, language));
    } catch (error) {
      logger.error(`Password reset SMS failed: ${error.message}`);
      await PasswordResetModel.markUsed(resetId);
      throw new AppError(
        "Could not send the reset code. Please try again later.",
        503,
        ERROR_CODES.SMS_SEND_FAILED,
      );
    }

    return result;
  },

  /**
   * Set a new password with a code from requestReset. A code works once,
   * expires after CODE_TTL_SECONDS and allows MAX_ATTEMPTS wrong guesses.
   */
  async resetPassword({ phoneNumber, code, newPassword }) {
    const user = await UserModel.findByPhoneNumber(phoneNumber);
    if (!user) throw invalidCode();

    const reset = await PasswordResetModel.findActive(user.id);
    if (!reset) throw invalidCode();
    if (reset.attempts >= PASSWORD_RESET.MAX_ATTEMPTS) {
      await PasswordResetModel.markUsed(reset.id);
      throw invalidCode();
    }

    const matches = crypto.timingSafeEqual(
      Buffer.from(reset.codeHash, "hex"),
      Buffer.from(hashCode(user.id, code), "hex"),
    );
    if (!matches) {
      await PasswordResetModel.recordFailedAttempt(reset.id);
      throw invalidCode();
    }

    // Claim the code first so it can never be used twice.
    if (!(await PasswordResetModel.markUsed(reset.id))) throw invalidCode();

    await UserModel.update(user.id, { password: newPassword });
    logger.info(`Password reset completed for user ${user.id}`);
  },
};

export default PasswordResetService;

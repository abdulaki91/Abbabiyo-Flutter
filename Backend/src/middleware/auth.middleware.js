import jwt from "jsonwebtoken";
import { UserModel } from "../models/index.js";
import { JWT_SECRET } from "../config/constants.js";
import { sessionStamp } from "../services/auth.service.js";
import { ERROR_CODES } from "../utils/appError.js";

const unauthorized = (res, message, code) =>
  res.status(401).json({
    success: false,
    error: code ? { message, code } : { message },
  });

const bearerToken = (req) => req.header("Authorization")?.split(" ")[1];

/**
 * The user a token belongs to, or `{ rejected: [message, code?] }`.
 * Database errors are thrown: they must not be reported as 401, which makes
 * the app sign the user out.
 */
const resolveUser = async (token) => {
  let decoded;
  try {
    decoded = jwt.verify(token, JWT_SECRET);
  } catch {
    return { rejected: ["Invalid or expired token"] };
  }

  const user = await UserModel.findById(decoded.userId, true);
  if (!user) {
    return { rejected: ["User not found"] };
  }

  // Tokens issued before the password last changed are rejected. Tokens
  // without a stamp predate this check and stay valid until they expire.
  if (decoded.pv !== undefined && decoded.pv !== sessionStamp(user.password)) {
    return { rejected: ["Session expired", ERROR_CODES.SESSION_EXPIRED] };
  }

  delete user.password;
  return { user };
};

export const authenticateUser = async (req, res, next) => {
  const token = bearerToken(req);
  if (!token) {
    return unauthorized(res, "Access denied. No token provided");
  }

  try {
    const { user, rejected } = await resolveUser(token);
    if (rejected) return unauthorized(res, ...rejected);
    req.user = user;
    next();
  } catch (error) {
    next(error);
  }
};

/**
 * For public routes that personalise their answer when the caller is signed
 * in (e.g. leaving out blocked users). A missing or invalid token is not an
 * error: `req.user` is then null.
 */
export const optionalAuth = async (req, res, next) => {
  req.user = null;
  const token = bearerToken(req);
  if (!token) return next();

  try {
    const { user } = await resolveUser(token);
    req.user = user ?? null;
    next();
  } catch (error) {
    next(error);
  }
};

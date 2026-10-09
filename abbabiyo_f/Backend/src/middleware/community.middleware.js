import ModerationService from "../services/moderation.service.js";

/**
 * Rejects posting, commenting and editing by users banned from the
 * community. Runs before upload middleware so no file is stored.
 */
export const requireCommunityAccess = (req, res, next) => {
  try {
    ModerationService.assertCanPost(req.user);
    next();
  } catch (error) {
    next(error);
  }
};

/** `limit`/`offset` query values, capped so one request stays cheap. */
export const pageParams = (query, defaultLimit) => {
  const limit = Math.min(
    Math.max(Number.parseInt(query.limit, 10) || defaultLimit, 1),
    100,
  );
  const offset = Math.max(Number.parseInt(query.offset, 10) || 0, 0);
  return { limit, offset };
};

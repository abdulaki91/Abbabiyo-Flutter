import {
  UserModel,
  PostModel,
  CommentModel,
  ReportModel,
  BlockModel,
} from "../models/index.js";
import { removeUpload } from "../middleware/upload.middleware.js";
import { AppError, ERROR_CODES } from "../utils/appError.js";
import logger from "../utils/logger.js";

export const REPORT_REASONS = [
  "spam",
  "abuse",
  "misinformation",
  "inappropriate",
  "other",
];
export const REPORT_TARGETS = ["post", "comment", "user"];

const positiveInt = (value, fallback) => {
  const parsed = Number.parseInt(value, 10);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback;
};

/**
 * Posts and comments are hidden from everyone but their author once this
 * many different users reported them, until a moderator reviews them.
 */
export const reportHideThreshold = () =>
  positiveInt(process.env.REPORT_HIDE_THRESHOLD, 3);

/** The reported content and its author, or null when it no longer exists. */
const findTarget = async (targetType, targetId) => {
  switch (targetType) {
    case "post": {
      const post = await PostModel.findById(targetId);
      return post && { authorId: post.author.id, content: post };
    }
    case "comment": {
      const comment = await CommentModel.findById(targetId);
      return comment && { authorId: comment.author.id, content: comment };
    }
    case "user": {
      const user = await UserModel.findById(targetId);
      return (
        user && {
          authorId: user.id,
          content: {
            id: user.id,
            name: user.name,
            profilePicture: user.profilePicture,
            communityBannedAt: user.communityBannedAt,
          },
        }
      );
    }
    default:
      return null;
  }
};

const setHidden = (targetType, targetId, hidden) =>
  targetType === "post"
    ? PostModel.setHidden(targetId, hidden)
    : targetType === "comment"
      ? CommentModel.setHidden(targetId, hidden)
      : Promise.resolve();

const ModerationService = {
  /**
   * Reports a post, comment or user. Reporting the same target twice is
   * accepted but counted once.
   */
  async report(reporterId, { targetType, targetId, reason, details }) {
    const target = await findTarget(targetType, targetId);
    if (!target) {
      throw AppError.notFound(`Reported ${targetType} not found`);
    }
    if (target.authorId === reporterId) {
      throw AppError.validation("You cannot report your own content");
    }

    const created = await ReportModel.create({
      reporterId,
      targetType,
      targetId,
      reportedUserId: target.authorId,
      reason,
      details,
    });

    let hidden = false;
    if (created && targetType !== "user") {
      const reports = await ReportModel.countOpen(targetType, targetId);
      if (reports >= reportHideThreshold()) {
        await setHidden(targetType, targetId, true);
        hidden = true;
        logger.warn(
          `${targetType} ${targetId} hidden after ${reports} reports, awaiting review`,
        );
      }
    }
    return { reported: true, alreadyReported: !created, hidden };
  },

  async block(blockerId, blockedId) {
    if (blockerId === blockedId) {
      throw AppError.validation("You cannot block yourself");
    }
    if (!(await UserModel.findById(blockedId))) {
      throw AppError.notFound("User not found");
    }
    await BlockModel.block(blockerId, blockedId);
  },

  unblock: (blockerId, blockedId) => BlockModel.unblock(blockerId, blockedId),

  blockedUsers: (blockerId) => BlockModel.findBlockedBy(blockerId),

  /**
   * Rejects new posts and comments from users banned from the community.
   */
  assertCanPost(user) {
    if (user.communityBannedAt) {
      throw new AppError(
        "You can no longer post in the community",
        403,
        ERROR_CODES.COMMUNITY_BANNED,
      );
    }
  },

  /** Closes open reports of content its author deleted. */
  contentDeleted: (targetType, targetId) =>
    ReportModel.resolve(targetType, targetId, "actioned"),

  // Moderator actions (admin routes)

  /**
   * Open reports grouped by target, with the reported content.
   */
  async openReports() {
    const groups = await ReportModel.findOpenGrouped();
    return Promise.all(
      groups.map(async (group) => {
        const target = await findTarget(group.targetType, group.targetId);
        return { ...group, content: target?.content ?? null };
      }),
    );
  },

  /**
   * Resolves the open reports of a target:
   * - `dismiss`: nothing wrong; the content is shown again.
   * - `remove`: deletes the post or comment (with its image).
   * `banAuthor` also bans the author from the community.
   */
  async resolve({ targetType, targetId, action, banAuthor }) {
    const target = await findTarget(targetType, targetId);

    if (action === "dismiss") {
      if (target) await setHidden(targetType, targetId, false);
      await ReportModel.resolve(targetType, targetId, "dismissed");
    } else {
      if (target && targetType === "post") {
        await PostModel.delete(targetId);
        await removeUpload(target.content.image);
      } else if (target && targetType === "comment") {
        await CommentModel.delete(targetId);
      }
      await ReportModel.resolve(targetType, targetId, "actioned");
    }

    if (banAuthor && target) {
      await UserModel.setCommunityBan(target.authorId, true);
    }
    logger.info(
      `Moderation: ${action} ${targetType} ${targetId}${banAuthor ? " (author banned)" : ""}`,
    );
  },

  async setBan(userId, banned) {
    if (!(await UserModel.setCommunityBan(userId, banned))) {
      throw AppError.notFound("User not found");
    }
  },

  bannedUsers: () => UserModel.findCommunityBanned(),
};

export default ModerationService;

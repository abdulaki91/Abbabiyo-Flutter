import { emitToAll, emitToPost } from "../socket.js";
import { SOCKET_EVENTS } from "../../config/constants.js";
import logger from "../../utils/logger.js";

/**
 * Emit new post event to all users
 */
export const emitNewPost = (post) => {
  try {
    emitToAll(SOCKET_EVENTS.NEW_POST, post);
    logger.debug(`New post event emitted for post ${post.id}`);
  } catch (error) {
    logger.error("Error emitting new post event", error);
  }
};

/**
 * Emit post updated event to all users
 */
export const emitPostUpdated = (post) => {
  try {
    emitToAll(SOCKET_EVENTS.POST_UPDATED, post);
    logger.debug(`Post updated event emitted for post ${post.id}`);
  } catch (error) {
    logger.error("Error emitting post updated event", error);
  }
};

/**
 * Emit post deleted event to all users
 */
export const emitPostDeleted = (postId) => {
  try {
    emitToAll(SOCKET_EVENTS.POST_DELETED, { postId });
    logger.debug(`Post deleted event emitted for post ${postId}`);
  } catch (error) {
    logger.error("Error emitting post deleted event", error);
  }
};

/**
 * Emit new like event to post room
 */
export const emitNewLike = (postId, likeData) => {
  try {
    emitToPost(postId, SOCKET_EVENTS.NEW_LIKE, likeData);
    emitToAll(SOCKET_EVENTS.NEW_LIKE, likeData); // Also emit to all for feed updates
    logger.debug(`New like event emitted for post ${postId}`);
  } catch (error) {
    logger.error("Error emitting new like event", error);
  }
};

export default {
  emitNewPost,
  emitPostUpdated,
  emitPostDeleted,
  emitNewLike,
};

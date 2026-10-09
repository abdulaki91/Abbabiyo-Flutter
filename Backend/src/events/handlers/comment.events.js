import { emitToPost, emitToAll } from "../socket.js";
import { SOCKET_EVENTS } from "../../config/constants.js";
import logger from "../../utils/logger.js";

/**
 * Emit new comment event to post room and all users
 */
export const emitNewComment = (postId, comment) => {
  try {
    const eventData = { postId, comment };
    emitToPost(postId, SOCKET_EVENTS.NEW_COMMENT, eventData);
    emitToAll(SOCKET_EVENTS.NEW_COMMENT, eventData);
    logger.debug(`New comment event emitted for post ${postId}`);
  } catch (error) {
    logger.error("Error emitting new comment event", error);
  }
};

/**
 * Emit comment deleted event to post room and all users
 */
export const emitCommentDeleted = (postId, commentId) => {
  try {
    const eventData = { postId, commentId };
    emitToPost(postId, SOCKET_EVENTS.COMMENT_DELETED, eventData);
    emitToAll(SOCKET_EVENTS.COMMENT_DELETED, eventData);
    logger.debug(`Comment deleted event emitted for post ${postId}`);
  } catch (error) {
    logger.error("Error emitting comment deleted event", error);
  }
};

export default {
  emitNewComment,
  emitCommentDeleted,
};

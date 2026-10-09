import { Server } from "socket.io";
import jwt from "jsonwebtoken";
import logger from "../utils/logger.js";
import { SOCKET_EVENTS, JWT_SECRET } from "../config/constants.js";

let io = null;
const userSockets = new Map(); // userId -> socket.id
const socketUsers = new Map(); // socket.id -> userId

/**
 * Initialize Socket.IO server
 */
export const initializeSocket = (server, corsOrigins) => {
  io = new Server(server, {
    cors: {
      origin: corsOrigins,
      credentials: true,
    },
    pingTimeout: 60000,
    pingInterval: 25000,
  });

  io.on(SOCKET_EVENTS.CONNECTION, (socket) => {
    logger.info(`Socket connected: ${socket.id}`);

    // Handle user authentication: the client sends its JWT (the same token
    // as the REST API) and joins its own user room only.
    socket.on(SOCKET_EVENTS.AUTHENTICATE, (token) => {
      let userId;
      try {
        userId = jwt.verify(String(token), JWT_SECRET).userId;
      } catch {
        logger.debug(`Socket ${socket.id} sent an invalid token`);
        return;
      }
      if (userId) {
        userSockets.set(userId.toString(), socket.id);
        socketUsers.set(socket.id, userId.toString());
        socket.join(`user:${userId}`);
        logger.debug(`User ${userId} authenticated with socket ${socket.id}`);
      }
    });

    // Handle joining post room
    socket.on(SOCKET_EVENTS.JOIN_POST, (postId) => {
      socket.join(`post:${postId}`);
      logger.debug(`Socket ${socket.id} joined post room: ${postId}`);
    });

    // Handle leaving post room
    socket.on(SOCKET_EVENTS.LEAVE_POST, (postId) => {
      socket.leave(`post:${postId}`);
      logger.debug(`Socket ${socket.id} left post room: ${postId}`);
    });

    // Handle disconnection
    socket.on(SOCKET_EVENTS.DISCONNECT, () => {
      const userId = socketUsers.get(socket.id);
      if (userId) {
        userSockets.delete(userId);
        socketUsers.delete(socket.id);
        logger.debug(`User ${userId} disconnected`);
      }
      logger.info(`Socket disconnected: ${socket.id}`);
    });
  });

  logger.success("Socket.IO initialized");
  return io;
};

/**
 * Get Socket.IO instance
 */
export const getIO = () => {
  if (!io) {
    throw new Error("Socket.IO not initialized. Call initializeSocket first.");
  }
  return io;
};

/**
 * Emit event to specific user
 */
export const emitToUser = (userId, event, data) => {
  try {
    const io = getIO();
    io.to(`user:${userId}`).emit(event, data);
    logger.debug(`Emitted ${event} to user ${userId}`);
  } catch (error) {
    logger.error(`Error emitting to user ${userId}`, error);
  }
};

/**
 * Emit event to all users
 */
export const emitToAll = (event, data) => {
  try {
    const io = getIO();
    io.emit(event, data);
    logger.debug(`Emitted ${event} to all users`);
  } catch (error) {
    logger.error(`Error emitting to all users`, error);
  }
};

/**
 * Emit event to specific post room
 */
export const emitToPost = (postId, event, data) => {
  try {
    const io = getIO();
    io.to(`post:${postId}`).emit(event, data);
    logger.debug(`Emitted ${event} to post ${postId}`);
  } catch (error) {
    logger.error(`Error emitting to post ${postId}`, error);
  }
};

/**
 * Check if user is online
 */
export const isUserOnline = (userId) => {
  return userSockets.has(userId.toString());
};

/**
 * Get online users count
 */
export const getOnlineUsersCount = () => {
  return userSockets.size;
};

export default {
  initializeSocket,
  getIO,
  emitToUser,
  emitToAll,
  emitToPost,
  isUserOnline,
  getOnlineUsersCount,
};

// ============================================
// Specific Event Emitters for Controllers
// ============================================

/**
 * Post Events
 */
export const emitNewPost = (io, post) => {
  if (io) {
    io.emit(SOCKET_EVENTS.NEW_POST, post);
    logger.debug(`Emitted new post: ${post.id}`);
  }
};

export const emitPostUpdate = (io, post) => {
  if (io) {
    io.emit(SOCKET_EVENTS.POST_UPDATED, post);
    io.to(`post:${post.id}`).emit(SOCKET_EVENTS.POST_UPDATED, post);
    logger.debug(`Emitted post update: ${post.id}`);
  }
};

export const emitPostDelete = (io, postId) => {
  if (io) {
    io.emit(SOCKET_EVENTS.POST_DELETED, postId);
    io.to(`post:${postId}`).emit(SOCKET_EVENTS.POST_DELETED, postId);
    logger.debug(`Emitted post delete: ${postId}`);
  }
};

export const emitNewLike = (io, likeData) => {
  if (io) {
    io.emit(SOCKET_EVENTS.NEW_LIKE, likeData);
    io.to(`post:${likeData.postId}`).emit(SOCKET_EVENTS.NEW_LIKE, likeData);
    logger.debug(`Emitted new like on post: ${likeData.postId}`);
  }
};

/**
 * Comment Events
 */
export const emitNewComment = (io, postId, comment) => {
  if (io) {
    io.emit(SOCKET_EVENTS.NEW_COMMENT, { postId, comment });
    io.to(`post:${postId}`).emit(SOCKET_EVENTS.NEW_COMMENT, {
      postId,
      comment,
    });
    logger.debug(`Emitted new comment on post: ${postId}`);
  }
};

export const emitCommentDelete = (io, postId, commentId) => {
  if (io) {
    io.emit(SOCKET_EVENTS.COMMENT_DELETED, { postId, commentId });
    io.to(`post:${postId}`).emit(SOCKET_EVENTS.COMMENT_DELETED, {
      postId,
      commentId,
    });
    logger.debug(`Emitted comment delete: ${commentId} on post: ${postId}`);
  }
};

/**
 * Farm Location Events
 */
export const emitNewFarm = (io, userId, farmLocations) => {
  if (io) {
    io.to(`user:${userId}`).emit(SOCKET_EVENTS.NEW_FARM, farmLocations);
    logger.debug(`Emitted new farm location for user: ${userId}`);
  }
};

export const emitFarmUpdate = (io, userId, farmLocations) => {
  if (io) {
    io.to(`user:${userId}`).emit(SOCKET_EVENTS.FARM_UPDATED, farmLocations);
    logger.debug(`Emitted farm update for user: ${userId}`);
  }
};

export const emitFarmDelete = (io, userId, farmLocations) => {
  if (io) {
    io.to(`user:${userId}`).emit(SOCKET_EVENTS.FARM_DELETED, farmLocations);
    logger.debug(`Emitted farm delete for user: ${userId}`);
  }
};

/**
 * User Events
 */
export const emitUserUpdate = (io, user) => {
  if (io) {
    io.to(`user:${user.id}`).emit(SOCKET_EVENTS.USER_UPDATED, user);
    logger.debug(`Emitted user update: ${user.id}`);
  }
};

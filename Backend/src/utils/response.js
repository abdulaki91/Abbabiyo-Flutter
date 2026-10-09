/**
 * Standardized API Response Utilities
 */

export class ApiResponse {
  static success(data, message = null, statusCode = 200) {
    const response = {
      success: true,
      data,
    };

    if (message) {
      response.message = message;
    }

    // Return object with statusCode for controllers
    return { response, statusCode };
  }

  static error(message, statusCode = 500, code = null, details = null) {
    const response = {
      success: false,
      error: {
        message,
      },
    };

    if (code) {
      response.error.code = code;
    }

    if (details) {
      response.error.details = details;
    }

    // Return object with statusCode for controllers
    return { response, statusCode };
  }
}

export default ApiResponse;

export const validateSignup = (req, res, next) => {
  const { name, phoneNumber, password, location } = req.body;

  if (!name || !phoneNumber || !password || !location) {
    return res.status(400).json({
      success: false,
      error: { message: "All fields are required" },
    });
  }

  if (!location.region || !location.zone || !location.woreda) {
    return res.status(400).json({
      success: false,
      error: { message: "Complete location information is required" },
    });
  }

  if (password.length < 6) {
    return res.status(400).json({
      success: false,
      error: { message: "Password must be at least 6 characters" },
    });
  }

  next();
};

export const validateLogin = (req, res, next) => {
  const { phoneNumber, password } = req.body;

  if (!phoneNumber || !password) {
    return res.status(400).json({
      success: false,
      error: { message: "Phone number and password are required" },
    });
  }

  next();
};

export const validatePost = (req, res, next) => {
  const { text } = req.body;

  if (!text || text.trim().length === 0) {
    return res.status(400).json({
      success: false,
      error: { message: "Post text is required" },
    });
  }

  next();
};

export const validateComment = (req, res, next) => {
  const { postId, text } = req.body;

  if (!postId || !text || text.trim().length === 0) {
    return res.status(400).json({
      success: false,
      error: { message: "Post ID and comment text are required" },
    });
  }

  next();
};

export const validateFarmLocation = (req, res, next) => {
  const { userId, name, lat, lon } = req.body;

  if (!userId || !name || lat === undefined || lon === undefined) {
    return res.status(400).json({
      success: false,
      error: {
        message: "User ID, name, latitude, and longitude are required",
      },
    });
  }

  next();
};

const validationError = (res, message) =>
  res.status(400).json({
    success: false,
    error: { message, code: "VALIDATION_ERROR" },
  });

export const validateForgotPassword = (req, res, next) => {
  const { phoneNumber } = req.body;

  if (typeof phoneNumber !== "string" || phoneNumber.trim().length === 0) {
    return validationError(res, "Phone number is required");
  }

  next();
};

export const validateResetPassword = (req, res, next) => {
  const { phoneNumber, code, newPassword } = req.body;

  if (typeof phoneNumber !== "string" || phoneNumber.trim().length === 0) {
    return validationError(res, "Phone number is required");
  }
  if (typeof code !== "string" || !/^\d{6}$/.test(code.trim())) {
    return validationError(res, "Reset code must be 6 digits");
  }
  if (typeof newPassword !== "string" || newPassword.length < 6) {
    return validationError(res, "Password must be at least 6 characters");
  }

  next();
};

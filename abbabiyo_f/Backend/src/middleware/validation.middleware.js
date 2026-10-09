// Fields must be strings: mysql2 expands an object parameter into
// `key = value` pairs, which would change the meaning of a query.
const isText = (value) => typeof value === "string" && value.trim().length > 0;

export const validateSignup = (req, res, next) => {
  const { name, phoneNumber, password, location } = req.body;

  if (
    !isText(name) ||
    !isText(phoneNumber) ||
    !isText(password) ||
    !location ||
    typeof location !== "object"
  ) {
    return res.status(400).json({
      success: false,
      error: { message: "All fields are required" },
    });
  }

  if (
    !isText(location.region) ||
    !isText(location.zone) ||
    !isText(location.woreda)
  ) {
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

  if (!isText(phoneNumber) || !isText(password)) {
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

/** Name and coordinates (a `userId` in the body is ignored). */
export const validateFarmLocation = (req, res, next) => {
  const { name } = req.body;
  const lat = Number(req.body.lat);
  const lon = Number(req.body.lon);

  if (
    !isText(name) ||
    name.trim().length > 255 ||
    req.body.lat == null ||
    req.body.lon == null ||
    !Number.isFinite(lat) ||
    !Number.isFinite(lon) ||
    Math.abs(lat) > 90 ||
    Math.abs(lon) > 180
  ) {
    return validationError(
      res,
      "A name and valid latitude and longitude are required",
    );
  }

  req.body.lat = lat;
  req.body.lon = lon;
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

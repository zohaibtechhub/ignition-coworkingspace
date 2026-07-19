import { sendError } from "../utils/response.js";

export const errorHandler = (err, _req, res, _next) => {
  const statusCode = err.statusCode || 500;
  const message = err.message || "Internal server error";

  sendError(res, message, statusCode);
};

import { sendError } from "../utils/response.js";
import { verifyUserBearer } from "../utils/userToken.js";

/**
 * Allows either a valid `Authorization: Bearer <user token>` or `x-staff-key`.
 * Sets `req.authUser` to `{ userId }` or null, and `req.authStaff` to boolean.
 */
export function requireStaffOrUser(req, res, next) {
  const user = verifyUserBearer(req);
  if (user) {
    req.authUser = user;
    req.authStaff = false;
    return next();
  }

  const staffApiKey = String(process.env.STAFF_API_KEY ?? "").trim();
  if (!staffApiKey) {
    return sendError(res, "staff route key is not configured", 500);
  }

  const providedKey = String(req.headers["x-staff-key"] ?? "").trim();
  if (!providedKey || providedKey !== staffApiKey) {
    return sendError(res, "unauthorized", 401);
  }

  req.authUser = null;
  req.authStaff = true;
  next();
}

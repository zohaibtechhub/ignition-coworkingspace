import pool from "../config/database.js";
import { sendError } from "../utils/response.js";
import { verifyUserBearer } from "../utils/userToken.js";

/**
 * Allows either a valid `Authorization: Bearer <user token>` or `x-staff-key`.
 * A blocked member token is rejected so the app ends that session.
 * Sets `req.authUser` to `{ userId }` or null, and `req.authStaff` to boolean.
 */
export async function requireStaffOrUser(req, res, next) {
  try {
    const user = verifyUserBearer(req);
    if (user) {
      const [rows] = await pool.execute(
        "SELECT is_blocked FROM users WHERE id = ? LIMIT 1",
        [user.userId]
      );
      const row = rows?.[0];
      if (!row) return sendError(res, "invalid or expired token", 401);
      if (Number(row.is_blocked) === 1) return sendError(res, "account is blocked", 401);

      req.authUser = user;
      req.authStaff = false;
      return next();
    }
  } catch (error) {
    return next(error);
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

import { Router } from "express";
import bcrypt from "bcryptjs";
import pool from "../config/database.js";
import { sendSuccess, sendError } from "../utils/response.js";
import { asyncHandler } from "../middleware/asyncHandler.js";
import { signUserToken, verifyUserBearer } from "../utils/userToken.js";
import { MONTHLY_BOOKING_LIMIT, EXTRA_BOOKING_PRICE, isExtraBooking } from "../utils/bookingLimits.js";

const router = Router();

// ==========================================
// MIDDLEWARES & HELPERS
// ==========================================
const toInt = (value, fallback) => {
  const parsed = Number.parseInt(String(value ?? ""), 10);
  return Number.isNaN(parsed) ? fallback : parsed;
};

const requireStaffKey = (req, res, next) => {
  const staffApiKey = String(process.env.STAFF_API_KEY ?? "").trim();
  if (!staffApiKey) {
    return sendError(res, "staff route key is not configured", 500);
  }

  const providedKey = String(req.headers["x-staff-key"] ?? "").trim();
  if (!providedKey || providedKey !== staffApiKey) {
    return sendError(res, "unauthorized staff access", 401);
  }

  next();
};

const requireUserAuth = asyncHandler(async (req, res, next) => {
  const auth = verifyUserBearer(req);
  if (!auth) {
    return sendError(res, "invalid or expired token", 401);
  }

  const [rows] = await pool.execute(
    "SELECT id, full_name, email, branch_id, is_blocked FROM users WHERE id = ? LIMIT 1",
    [auth.userId]
  );

  const user = rows?.[0];
  if (!user) return sendError(res, "user not found", 401);
  if (Number(user.is_blocked) === 1) return sendError(res, "account is blocked", 401);

  req.user = user;
  next();
});

// ==========================================
// USER AUTH & FCM TOKEN ROUTES
// ==========================================

// User Login (Accepts optional fcmToken)
router.post(
  "/users/login",
  asyncHandler(async (req, res) => {
    const email = String(req.body?.email ?? "").trim().toLowerCase();
    const password = String(req.body?.password ?? "").trim();
    const fcmToken = req.body?.fcmToken ? String(req.body.fcmToken).trim() : null;

    if (!email || !password) {
      return sendError(res, "email and password are required", 400);
    }

    const [rows] = await pool.execute(
      `SELECT u.id, u.full_name, u.email, u.password_hash, u.branch_id, u.is_blocked, u.created_at,
              br.name AS branch_name
       FROM users u
       LEFT JOIN branches br ON br.id = u.branch_id
       WHERE u.email = ? LIMIT 1`,
      [email]
    );

    const userRow = rows?.[0];
    if (!userRow) {
      return sendError(res, "invalid email or password", 401);
    }

    const passwordMatches = await bcrypt.compare(password, userRow.password_hash);
    if (!passwordMatches) {
      return sendError(res, "invalid email or password", 401);
    }

    if (Number(userRow.is_blocked) === 1) {
      return sendError(res, "account is blocked", 403);
    }

    // Update FCM token if supplied during login
    if (fcmToken !== null) {
      await pool.execute(
        "UPDATE users SET fcm_token = ?, fcm_updated_at = NOW() WHERE id = ?",
        [fcmToken, userRow.id]
      );
    }

    let sessionToken;
    try {
      sessionToken = signUserToken(userRow.id);
    } catch {
      return sendError(res, "login is not configured (set USER_TOKEN_SECRET or STAFF_API_KEY)", 500);
    }

    sendSuccess(res, {
      id: String(userRow.id),
      name: userRow.full_name,
      email: userRow.email,
      branchId: userRow.branch_id ? String(userRow.branch_id) : null,
      branchName: userRow.branch_name ? String(userRow.branch_name) : null,
      role: "user",
      fcmToken: fcmToken,
      createdAt: userRow.created_at,
      token: sessionToken
    });
  })
);

// Save / Update / Clear FCM Token
router.put(
  "/users/fcm-token",
  requireUserAuth,
  asyncHandler(async (req, res) => {
    const fcmToken = req.body?.fcmToken ? String(req.body.fcmToken).trim() : null;

    await pool.execute(
      "UPDATE users SET fcm_token = ?, fcm_updated_at = ? WHERE id = ?",
      [fcmToken, fcmToken ? new Date() : null, req.user.id]
    );

    sendSuccess(res, {
      message: fcmToken ? "FCM token updated successfully" : "FCM token removed successfully",
      fcmToken
    });
  })
);

// Get Authenticated User Profile
router.get(
  "/users/me",
  requireUserAuth,
  asyncHandler(async (req, res) => {
    const [rows] = await pool.execute(
      `SELECT u.id, u.full_name, u.email, u.branch_id, u.fcm_token, u.created_at, br.name as branch_name
       FROM users u
       LEFT JOIN branches br ON br.id = u.branch_id
       WHERE u.id = ? LIMIT 1`,
      [req.user.id]
    );

    const user = rows[0];
    sendSuccess(res, {
      id: String(user.id),
      name: user.full_name,
      email: user.email,
      branchId: user.branch_id ? String(user.branch_id) : null,
      branchName: user.branch_name,
      fcmToken: user.fcm_token,
      createdAt: user.created_at
    });
  })
);

router.patch(
  "/users/me/password",
  requireUserAuth,
  asyncHandler(async (req, res) => {
    const currentPassword = String(req.body?.currentPassword ?? "").trim();
    const newPassword = String(req.body?.password ?? req.body?.newPassword ?? "").trim();

    if (!currentPassword || !newPassword) {
      return sendError(res, "current password and new password are required", 400);
    }
    if (newPassword.length < 6) {
      return sendError(res, "password must be at least 6 characters", 400);
    }
    if (currentPassword === newPassword) {
      return sendError(res, "choose a different password", 400);
    }

    const [rows] = await pool.execute(
      "SELECT password_hash FROM users WHERE id = ? LIMIT 1",
      [req.user.id]
    );
    const hash = rows?.[0]?.password_hash;
    if (!hash) return sendError(res, "user not found", 404);

    const matches = await bcrypt.compare(currentPassword, hash);
    if (!matches) return sendError(res, "current password is incorrect", 400);

    const passwordHash = await bcrypt.hash(newPassword, 12);
    await pool.execute("UPDATE users SET password_hash = ? WHERE id = ?", [
      passwordHash,
      req.user.id
    ]);

    sendSuccess(res, { passwordUpdated: true });
  })
);

// ==========================================
// USER BOOKINGS & REQUEST MORE ROUTES
// ==========================================

// Create a New Booking or Request Extra Booking
router.post(
  "/users/bookings",
  requireUserAuth,
  asyncHandler(async (req, res) => {
    const { bookingDate, startTime, endTime } = req.body;
    const branchId = req.body.branchId ? Number.parseInt(req.body.branchId, 10) : req.user.branch_id;

    if (!bookingDate || !startTime || !endTime) {
      return sendError(res, "bookingDate, startTime, and endTime are required", 400);
    }
    if (!branchId) {
      return sendError(res, "branchId is required", 400);
    }

    const maxBookingsPerDay = 3;
    const dayKey = String(bookingDate).slice(0, 10);

    const [dayCountRows] = await pool.execute(
      `SELECT COUNT(*) AS total
       FROM bookings
       WHERE user_id = ?
         AND booking_date = ?
         AND status IN ('pending', 'approved', 'requested_more')`,
      [req.user.id, dayKey]
    );
    if (Number(dayCountRows[0]?.total ?? 0) >= maxBookingsPerDay) {
      return sendError(
        res,
        `You can book at most ${maxBookingsPerDay} slots on the same day.`,
        400
      );
    }

    const yearMonth = dayKey.substring(0, 7);
    const [userCountRows] = await pool.execute(
      `SELECT COUNT(*) AS total
       FROM bookings
       WHERE user_id = ?
         AND DATE_FORMAT(booking_date, '%Y-%m') = ?
         AND status IN ('pending', 'approved', 'requested_more')`,
      [req.user.id, yearMonth]
    );
    const usedMonth = Number(userCountRows[0]?.total ?? 0);
    if (usedMonth >= MONTHLY_BOOKING_LIMIT && !isExtraBooking) {
      return sendError(res, "Monthly booking limit reached. Extra requests are not allowed.", 400);
    }

    let bookingStatus = "pending";
    let extraBookingFlag = 0;
    let bookingPrice = "0.00";
    if (usedMonth >= MONTHLY_BOOKING_LIMIT) {
      bookingStatus = "requested_more";
      extraBookingFlag = 1;
      bookingPrice = EXTRA_BOOKING_PRICE.toFixed(2);
    }

    const [conflictRows] = await pool.execute(
      `SELECT id FROM bookings
       WHERE branch_id = ? AND booking_date = ? AND start_time = ? AND status <> 'cancelled'
       LIMIT 1`,
      [branchId, bookingDate, startTime]
    );
    if (conflictRows.length > 0) {
      return sendError(res, "This time slot is already booked for this branch", 409);
    }

    const [result] = await pool.execute(
      `INSERT INTO bookings
        (branch_id, booking_date, start_time, end_time, status, is_extra_booking, price, user_id)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [branchId, bookingDate, startTime, endTime, bookingStatus, extraBookingFlag, bookingPrice, req.user.id]
    );

    sendSuccess(
      res,
      {
        id: String(result.insertId),
        branchId: String(branchId),
        bookingDate,
        startTime,
        endTime,
        status: bookingStatus,
        isExtraBooking: extraBookingFlag === 1,
        price: Number(bookingPrice),
        message: "Booking request submitted successfully."
      },
      201
    );
  })
);

// Get User's Bookings List & Limit Overview
router.get(
  "/users/bookings",
  requireUserAuth,
  asyncHandler(async (req, res) => {
    const page = Math.max(1, toInt(req.query.page, 1));
    const limit = Math.min(100, Math.max(1, toInt(req.query.limit, 10)));
    const offset = (page - 1) * limit;

    // Monthly usage stats
    const currentYearMonth = new Date().toISOString().substring(0, 7);
    const [userCountRows] = await pool.execute(
      `SELECT COUNT(*) AS total FROM bookings 
       WHERE user_id = ? AND DATE_FORMAT(booking_date, '%Y-%m') = ? AND status IN ('pending', 'approved', 'requested_more')`,
      [req.user.id, currentYearMonth]
    );
    const usageThisMonth = Number(userCountRows[0]?.total ?? 0);

    // Total count
    const [countRows] = await pool.execute(
      "SELECT COUNT(*) AS total FROM bookings WHERE user_id = ?",
      [req.user.id]
    );
    const total = Number(countRows[0]?.total ?? 0);

    // Fetch items
    const [itemsRows] = await pool.execute(
      `SELECT b.id, b.branch_id, b.booking_date, b.start_time, b.end_time, b.status, 
              b.is_extra_booking, b.price, b.created_at, br.name as branch_name
       FROM bookings b
       LEFT JOIN branches br ON br.id = b.branch_id
       WHERE b.user_id = ?
       ORDER BY b.booking_date DESC, b.start_time DESC
       LIMIT ? OFFSET ?`,
      [req.user.id, limit, offset]
    );

    const items = itemsRows.map((b) => ({
      id: String(b.id),
      branchId: String(b.branch_id),
      branchName: b.branch_name,
      bookingDate: b.booking_date,
      startTime: b.start_time,
      endTime: b.end_time,
      status: b.status,
      isExtraBooking: Number(b.is_extra_booking) === 1,
      price: Number(b.price),
      createdAt: b.created_at
    }));

    sendSuccess(res, {
      items,
      monthlyUsage: {
        usageThisMonth,
        maxMonthlyBookings: MONTHLY_BOOKING_LIMIT,
        extraBookingPrice: EXTRA_BOOKING_PRICE,
        extraBookingAllowed: isExtraBooking,
        limitReached: !isExtraBooking && usageThisMonth >= MONTHLY_BOOKING_LIMIT
      },
      pagination: { page, limit, total, totalPages: Math.max(1, Math.ceil(total / limit)) }
    });
  })
);

// ==========================================
// STAFF ADMINISTRATIVE USER MANAGEMENT ROUTES
// ==========================================

router.get(
  "/users/booking-remaining",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const page = Math.max(1, toInt(req.query.page, 1));
    const limit = Math.min(100, Math.max(1, toInt(req.query.limit, 20)));
    const offset = (page - 1) * limit;
    const monthRef = String(req.query.month ?? "").trim();

    let year;
    let month;
    if (/^\d{4}-\d{2}$/.test(monthRef)) {
      const parts = monthRef.split("-").map(Number);
      year = parts[0];
      month = parts[1];
    } else {
      const now = new Date();
      year = now.getFullYear();
      month = now.getMonth() + 1;
    }
    if (!year || month < 1 || month > 12) {
      return sendError(res, "month must be YYYY-MM", 400);
    }

    const staffId = Number.parseInt(String(req.headers["x-staff-id"] ?? ""), 10);
    let branchId = null;
    if (!Number.isNaN(staffId)) {
      const [staffRows] = await pool.execute(
        "SELECT role, branch_id, is_disabled FROM staff_accounts WHERE id = ? LIMIT 1",
        [staffId]
      );
      const staff = staffRows?.[0];
      if (!staff || Number(staff.is_disabled) === 1) {
        return sendError(res, "staff account not found", 401);
      }
      if (staff.role === "manager" || staff.role === "office_boy") {
        if (staff.branch_id == null) {
          return sendError(res, "your account has no branch assigned", 403);
        }
        branchId = Number(staff.branch_id);
      }
    }

    const maxPerMonth = MONTHLY_BOOKING_LIMIT;

    const whereSql = branchId == null ? "" : "WHERE u.branch_id = ?";
    const whereParams = branchId == null ? [] : [branchId];

    const [countRows] = await pool.execute(
      `SELECT COUNT(*) AS total FROM users u ${whereSql}`,
      whereParams
    );
    const total = Number(countRows?.[0]?.total ?? 0);
    const totalPages = Math.max(1, Math.ceil(total / limit));

    const [rows] = await pool.execute(
      `SELECT u.id, u.full_name, u.email, u.branch_id, u.is_blocked, br.name AS branch_name,
              COUNT(b.id) AS used_this_month
       FROM users u
       LEFT JOIN branches br ON br.id = u.branch_id
       LEFT JOIN bookings b
         ON b.user_id = u.id
        AND YEAR(b.booking_date) = ?
        AND MONTH(b.booking_date) = ?
        AND b.status IN ('pending', 'approved', 'requested_more')
       ${whereSql}
       GROUP BY u.id, u.full_name, u.email, u.branch_id, u.is_blocked, br.name
       ORDER BY used_this_month DESC, u.full_name ASC
       LIMIT ? OFFSET ?`,
      [year, month, ...whereParams, limit, offset]
    );

    const items = rows.map((row) => {
      const used = Number(row.used_this_month ?? 0);
      return {
        id: String(row.id),
        name: row.full_name,
        email: row.email,
        branchId: row.branch_id ? String(row.branch_id) : null,
        branchName: row.branch_name ?? null,
        blocked: Number(row.is_blocked) === 1,
        maxPerMonth,
        usedThisMonth: used,
        remainingThisMonth: Math.max(0, maxPerMonth - used)
      };
    });

    sendSuccess(res, {
      monthLabel: `${year}-${String(month).padStart(2, "0")}`,
      maxPerMonth,
      items,
      pagination: { page, limit, total, totalPages }
    });
  })
);

router.get(
  "/users",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const page = Math.max(1, toInt(req.query.page, 1));
    const limit = Math.min(100, Math.max(1, toInt(req.query.limit, 10)));
    const offset = (page - 1) * limit;

    const [countRows] = await pool.execute("SELECT COUNT(*) AS total FROM users");
    const total = Number(countRows?.[0]?.total ?? 0);
    const totalPages = Math.max(1, Math.ceil(total / limit));

    const [itemsRows] = await pool.execute(
      `SELECT id, full_name, email, branch_id, is_blocked, fcm_token, created_at
       FROM users
       ORDER BY id DESC
       LIMIT ? OFFSET ?`,
      [limit, offset]
    );

    const items = itemsRows.map((item) => ({
      id: String(item.id),
      name: item.full_name,
      email: item.email,
      password: "",
      branchId: item.branch_id ? String(item.branch_id) : null,
      blocked: Number(item.is_blocked) === 1,
      hasFcmToken: Boolean(item.fcm_token),
      createdAt: item.created_at
    }));

    sendSuccess(res, {
      items,
      pagination: { page, limit, total, totalPages }
    });
  })
);

router.post(
  "/users",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const fullName = String(req.body?.name ?? req.body?.full_name ?? "").trim();
    const email = String(req.body?.email ?? "").trim().toLowerCase();
    const password = String(req.body?.password ?? "").trim();
    const branchId = req.body?.branchId ? Number.parseInt(String(req.body.branchId), 10) : null;

    if (!fullName || !email || !password) {
      return sendError(res, "name, email and password are required", 400);
    }
    if (branchId !== null && Number.isNaN(branchId)) {
      return sendError(res, "branchId must be a valid number", 400);
    }

    const [existsRows] = await pool.execute("SELECT id FROM users WHERE email = ? LIMIT 1", [email]);
    if (existsRows.length > 0) {
      return sendError(res, "user email already exists", 409);
    }

    const passwordHash = await bcrypt.hash(password, 12);
    const [result] = await pool.execute(
      "INSERT INTO users (full_name, email, password_hash, branch_id, is_blocked) VALUES (?, ?, ?, ?, 0)",
      [fullName, email, passwordHash, branchId]
    );

    const [newRows] = await pool.execute(
      "SELECT id, full_name, email, branch_id, is_blocked, created_at FROM users WHERE id = ? LIMIT 1",
      [result.insertId]
    );
    const created = newRows?.[0];

    sendSuccess(
      res,
      {
        id: String(created.id),
        name: created.full_name,
        email: created.email,
        password: "",
        branchId: created.branch_id ? String(created.branch_id) : null,
        blocked: Number(created.is_blocked) === 1,
        createdAt: created.created_at
      },
      201
    );
  })
);

router.patch(
  "/users/:id",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const userId = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(userId)) return sendError(res, "invalid user id", 400);

    const fullName = String(req.body?.name ?? req.body?.full_name ?? "").trim();
    const email = String(req.body?.email ?? "").trim().toLowerCase();
    const branchId = req.body?.branchId ? Number.parseInt(String(req.body.branchId), 10) : null;

    if (!fullName || !email) {
      return sendError(res, "name and email are required", 400);
    }
    if (branchId !== null && Number.isNaN(branchId)) {
      return sendError(res, "branchId must be a valid number", 400);
    }

    const [rows] = await pool.execute("SELECT id FROM users WHERE id = ? LIMIT 1", [userId]);
    if (rows.length === 0) return sendError(res, "user not found", 404);

    const [dupRows] = await pool.execute("SELECT id FROM users WHERE email = ? AND id <> ? LIMIT 1", [email, userId]);
    if (dupRows.length > 0) {
      return sendError(res, "user email already exists", 409);
    }

    await pool.execute("UPDATE users SET full_name = ?, email = ?, branch_id = ? WHERE id = ?", [
      fullName,
      email,
      branchId,
      userId
    ]);

    const [updatedRows] = await pool.execute(
      "SELECT id, full_name, email, branch_id, is_blocked, created_at FROM users WHERE id = ? LIMIT 1",
      [userId]
    );
    const updated = updatedRows?.[0];

    sendSuccess(res, {
      id: String(updated.id),
      name: updated.full_name,
      email: updated.email,
      password: "",
      branchId: updated.branch_id ? String(updated.branch_id) : null,
      blocked: Number(updated.is_blocked) === 1,
      createdAt: updated.created_at
    });
  })
);

router.patch(
  "/users/:id/password",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const userId = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(userId)) return sendError(res, "invalid user id", 400);

    const password = String(req.body?.password ?? "").trim();
    if (!password || password.length < 6) {
      return sendError(res, "password must be at least 6 characters", 400);
    }

    const [rows] = await pool.execute("SELECT id FROM users WHERE id = ? LIMIT 1", [userId]);
    if (rows.length === 0) return sendError(res, "user not found", 404);

    const passwordHash = await bcrypt.hash(password, 12);
    await pool.execute("UPDATE users SET password_hash = ? WHERE id = ?", [passwordHash, userId]);

    sendSuccess(res, { id: String(userId), passwordUpdated: true });
  })
);

router.patch(
  "/users/:id/toggle-block",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const userId = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(userId)) return sendError(res, "invalid user id", 400);

    const [rows] = await pool.execute(
      "SELECT id, full_name, email, branch_id, is_blocked, created_at FROM users WHERE id = ? LIMIT 1",
      [userId]
    );
    const user = rows?.[0];
    if (!user) return sendError(res, "user not found", 404);

    const nextBlocked = Number(user.is_blocked) === 1 ? 0 : 1;
    await pool.execute("UPDATE users SET is_blocked = ? WHERE id = ?", [nextBlocked, userId]);

    sendSuccess(res, {
      id: String(user.id),
      name: user.full_name,
      email: user.email,
      password: "",
      branchId: user.branch_id ? String(user.branch_id) : null,
      blocked: nextBlocked === 1,
      createdAt: user.created_at
    });
  })
);

router.delete(
  "/users/:id",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const userId = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(userId)) return sendError(res, "invalid user id", 400);

    const [result] = await pool.execute("DELETE FROM users WHERE id = ?", [userId]);
    if (result.affectedRows === 0) return sendError(res, "user not found", 404);

    sendSuccess(res, { id: String(userId), deleted: true });
  })
);

export default router;
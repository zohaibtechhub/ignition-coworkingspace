import { Router } from "express";
import pool from "../config/database.js";
import { sendSuccess, sendError } from "../utils/response.js";
import { asyncHandler } from "../middleware/asyncHandler.js";
import { requireStaffOrUser } from "../middleware/requireStaffOrUser.js";

const router = Router();
const BOOKED_STATUSES = new Set(["pending", "approved"]);
const defaultWorkingDays = { mon: true, tue: true, wed: true, thu: true, fri: true, sat: false, sun: false };
const weekdayByJsDay = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"];

const toInt = (value, fallback) => {
  const parsed = Number.parseInt(String(value ?? ""), 10);
  return Number.isNaN(parsed) ? fallback : parsed;
};

const requireStaffKey = (req, res, next) => {
  const staffApiKey = String(process.env.STAFF_API_KEY ?? "").trim();
  if (!staffApiKey) return sendError(res, "staff route key is not configured", 500);
  const providedKey = String(req.headers["x-staff-key"] ?? "").trim();
  if (!providedKey || providedKey !== staffApiKey) return sendError(res, "unauthorized staff access", 401);
  next();
};

const toMinutes = (hhmm) => {
  const [h, m] = String(hhmm).slice(0, 5).split(":").map(Number);
  return h * 60 + m;
};

const toTimeLabel = (mins) => {
  const wrapped = ((mins % (24 * 60)) + 24 * 60) % (24 * 60);
  const h = Math.floor(wrapped / 60);
  const m = wrapped % 60;
  return `${String(h).padStart(2, "0")}:${String(m).padStart(2, "0")}`;
};

const getSystemTimeWindow = async () => {
  const [rows] = await pool.execute("SELECT id, default_opens_at, default_closes_at FROM system_settings ORDER BY id ASC LIMIT 1");
  const row = rows?.[0];
  if (!row) return { openMins: 9 * 60, closeMins: 18 * 60 };
  const openMins = toMinutes(row.default_opens_at);
  let closeMins = toMinutes(row.default_closes_at);
  if (closeMins <= openMins) closeMins += 24 * 60;
  return { openMins, closeMins };
};

const getSlotsForDate = async (branchId, bookingDate) => {
  const { openMins, closeMins } = await getSystemTimeWindow();

  const slots = [];
  for (let start = openMins; start + 60 <= closeMins; start += 60) {
    const end = start + 60;
    slots.push({
      startTime: toTimeLabel(start),
      endTime: toTimeLabel(end),
      label: `[${toTimeLabel(start)}-${toTimeLabel(end)}]`,
      status: "available",
      bookingId: null
    });
  }

  const [bookingRows] = await pool.execute(
    `SELECT id, start_time, status
     FROM bookings
     WHERE branch_id = ? AND booking_date = ? AND status IN ('pending', 'approved')`,
    [branchId, bookingDate]
  );

  const byStartTime = new Map(bookingRows.map((row) => [String(row.start_time).slice(0, 5), row]));
  return slots.map((slot) => {
    const row = byStartTime.get(slot.startTime);
    if (!row) return slot;
    return {
      ...slot,
      status: row.status === "pending" ? "pending" : "booked",
      bookingId: String(row.id)
    };
  });
};

const getWorkingDaysMap = async () => {
  const [settingsRows] = await pool.execute("SELECT id FROM system_settings ORDER BY id ASC LIMIT 1");
  const settingsId = settingsRows?.[0]?.id;
  if (!settingsId) return { ...defaultWorkingDays };

  const [rows] = await pool.execute(
    "SELECT weekday, is_open FROM system_setting_working_days WHERE system_settings_id = ?",
    [settingsId]
  );
  const byWeekday = new Map(rows.map((row) => [Number(row.weekday), Number(row.is_open) === 1]));
  return {
    mon: byWeekday.get(1) ?? defaultWorkingDays.mon,
    tue: byWeekday.get(2) ?? defaultWorkingDays.tue,
    wed: byWeekday.get(3) ?? defaultWorkingDays.wed,
    thu: byWeekday.get(4) ?? defaultWorkingDays.thu,
    fri: byWeekday.get(5) ?? defaultWorkingDays.fri,
    sat: byWeekday.get(6) ?? defaultWorkingDays.sat,
    sun: byWeekday.get(7) ?? defaultWorkingDays.sun
  };
};

const isWorkingDayOpen = async (bookingDate) => {
  const date = new Date(`${bookingDate}T00:00:00`);
  if (Number.isNaN(date.getTime())) return null;
  const dayKey = weekdayByJsDay[date.getDay()];
  const workingDays = await getWorkingDaysMap();
  return Boolean(workingDays[dayKey]);
};

router.get(
  "/me/booking-quota",
  requireStaffOrUser,
  asyncHandler(async (req, res) => {
    if (!req.authUser) {
      return sendError(res, "forbidden", 403);
    }
    const userId = req.authUser.userId;
    const monthRef = String(req.query.month ?? "").trim();

    let year;
    let month;
    if (/^\d{4}-\d{2}$/.test(monthRef)) {
      const parts = monthRef.split("-").map(Number);
      year = parts[0];
      month = parts[1];
    } else {
      const d = new Date();
      year = d.getFullYear();
      month = d.getMonth() + 1;
    }

    const [srows] = await pool.execute(
      "SELECT max_bookings_per_user_month FROM system_settings ORDER BY id ASC LIMIT 1"
    );
    const maxPerMonth = Number(srows?.[0]?.max_bookings_per_user_month ?? 3);

    const [crows] = await pool.execute(
      `SELECT COUNT(*) AS c FROM bookings
       WHERE user_id = ?
         AND YEAR(booking_date) = ?
         AND MONTH(booking_date) = ?
         AND status IN ('pending', 'approved')`,
      [userId, year, month]
    );
    const used = Number(crows?.[0]?.c ?? 0);
    const remaining = Math.max(0, maxPerMonth - used);

    sendSuccess(res, {
      maxPerMonth,
      usedThisMonth: used,
      remainingThisMonth: remaining,
      monthLabel: `${year}-${String(month).padStart(2, "0")}`
    });
  })
);

router.get(
  "/bookings/slots",
  requireStaffOrUser,
  asyncHandler(async (req, res) => {
    const branchId = Number.parseInt(String(req.query.branchId ?? ""), 10);
    const bookingDate = String(req.query.date ?? "").trim();
    if (Number.isNaN(branchId)) return sendError(res, "branchId is required", 400);
    if (!bookingDate) return sendError(res, "date is required", 400);
    const isOpenDay = await isWorkingDayOpen(bookingDate);
    if (isOpenDay == null) return sendError(res, "invalid date", 400);

    if (req.authUser) {
      const [ub] = await pool.execute("SELECT branch_id FROM users WHERE id = ? LIMIT 1", [req.authUser.userId]);
      const userBranchId = ub?.[0]?.branch_id != null ? Number(ub[0].branch_id) : null;
      if (userBranchId == null) {
        return sendError(res, "your account has no branch assigned", 400);
      }
      if (branchId !== userBranchId) {
        return sendError(res, "branch does not match your account", 403);
      }
    }

    if (!isOpenDay) {
      return sendSuccess(res, {
        items: [],
        isWorkingDay: false,
        message: "Selected date is not a working day."
      });
    }

    const slots = await getSlotsForDate(branchId, bookingDate);
    sendSuccess(res, { items: slots, isWorkingDay: true, message: "" });
  })
);

router.get(
  "/bookings",
  requireStaffOrUser,
  asyncHandler(async (req, res) => {
    const page = Math.max(1, toInt(req.query.page, 1));
    const limit = Math.min(100, Math.max(1, toInt(req.query.limit, 20)));
    const offset = (page - 1) * limit;

    let whereSql = "";
    const filterParams = [];

    if (req.authUser) {
      whereSql = "WHERE b.user_id = ?";
      filterParams.push(req.authUser.userId);
    } else {
      const visitorEmailFilter = String(req.query.visitorEmail ?? "")
        .trim()
        .toLowerCase();
      if (visitorEmailFilter) {
        whereSql =
          "WHERE (LOWER(IFNULL(b.visitor_email, '')) = ? OR LOWER(IFNULL(u.email, '')) = ?)";
        filterParams.push(visitorEmailFilter, visitorEmailFilter);
      }
    }

    const [countRows] = await pool.execute(
      `SELECT COUNT(*) AS total
       FROM bookings b
       LEFT JOIN users u ON u.id = b.user_id
       ${whereSql}`,
      filterParams
    );
    const total = Number(countRows?.[0]?.total ?? 0);
    const totalPages = Math.max(1, Math.ceil(total / limit));

    const [rows] = await pool.execute(
      `SELECT b.id, b.branch_id, b.booking_date, b.start_time, b.end_time, b.status, b.user_id, b.visitor_name, b.visitor_email,
              u.full_name AS user_name, u.email AS user_email, br.name AS branch_name, b.created_at
       FROM bookings b
       LEFT JOIN users u ON u.id = b.user_id
       LEFT JOIN branches br ON br.id = b.branch_id
       ${whereSql}
       ORDER BY b.booking_date DESC, b.start_time DESC, b.id DESC
       LIMIT ? OFFSET ?`,
      [...filterParams, limit, offset]
    );

    const items = rows.map((row) => ({
      id: String(row.id),
      userName: row.user_name ?? row.visitor_name ?? "—",
      userEmail: row.user_email ?? row.visitor_email ?? "",
      branchId: row.branch_id ? String(row.branch_id) : null,
      branchName: row.branch_name ?? "—",
      bookingDate: String(row.booking_date).slice(0, 10),
      startTime: String(row.start_time).slice(0, 5),
      endTime: String(row.end_time).slice(0, 5),
      timeRange: `${String(row.booking_date).slice(0, 10)} · ${String(row.start_time).slice(0, 5)}-${String(row.end_time).slice(0, 5)}`,
      status: row.status,
      createdAt: row.created_at
    }));

    sendSuccess(res, { items, pagination: { page, limit, total, totalPages } });
  })
);

router.post(
  "/bookings",
  requireStaffOrUser,
  asyncHandler(async (req, res) => {
    const branchId = Number.parseInt(String(req.body?.branchId ?? ""), 10);
    const bookingDate = String(req.body?.bookingDate ?? "").trim();
    const startTime = String(req.body?.startTime ?? "").trim();
    const endTime = String(req.body?.endTime ?? "").trim();
    let userId = req.body?.userId ? Number.parseInt(String(req.body.userId), 10) : null;
    let visitorName = String(req.body?.visitorName ?? "").trim();
    let visitorEmail = String(req.body?.visitorEmail ?? "").trim().toLowerCase();

    if (req.authUser) {
      const [urows] = await pool.execute(
        "SELECT is_blocked, branch_id FROM users WHERE id = ? LIMIT 1",
        [req.authUser.userId]
      );
      if (!urows?.[0] || Number(urows[0].is_blocked) === 1) {
        return sendError(res, "account is blocked", 403);
      }
      userId = req.authUser.userId;
      visitorName = "";
      visitorEmail = "";

      const userBranchId = urows[0].branch_id != null ? Number(urows[0].branch_id) : null;
      if (userBranchId == null) {
        return sendError(res, "your account has no branch assigned", 400);
      }
      if (branchId !== userBranchId) {
        return sendError(res, "branch does not match your account", 403);
      }

      const [srows] = await pool.execute(
        "SELECT max_bookings_per_user_month FROM system_settings ORDER BY id ASC LIMIT 1"
      );
      const maxPerMonth = Number(srows?.[0]?.max_bookings_per_user_month ?? 3);
      const y = Number.parseInt(bookingDate.slice(0, 4), 10);
      const mo = Number.parseInt(bookingDate.slice(5, 7), 10);
      if (Number.isNaN(y) || Number.isNaN(mo)) {
        return sendError(res, "invalid bookingDate", 400);
      }
      const [crows] = await pool.execute(
        `SELECT COUNT(*) AS c FROM bookings
         WHERE user_id = ?
           AND YEAR(booking_date) = ?
           AND MONTH(booking_date) = ?
           AND status IN ('pending', 'approved')`,
        [userId, y, mo]
      );
      const usedMonth = Number(crows?.[0]?.c ?? 0);
      if (usedMonth >= maxPerMonth) {
        return sendError(res, "monthly booking limit reached for this month", 403);
      }
    }

    if (Number.isNaN(branchId) || !bookingDate || !startTime || !endTime) {
      return sendError(res, "branchId, bookingDate, startTime and endTime are required", 400);
    }
    const isOpenDay = await isWorkingDayOpen(bookingDate);
    if (isOpenDay == null) return sendError(res, "invalid bookingDate", 400);
    if (!isOpenDay) return sendError(res, "selected date is not a working day", 400);
    if (!userId && !visitorName) {
      return sendError(res, "userId or visitorName is required", 400);
    }

    const [existsRows] = await pool.execute(
      "SELECT id, status FROM bookings WHERE branch_id = ? AND booking_date = ? AND start_time = ? LIMIT 1",
      [branchId, bookingDate, `${startTime}:00`]
    );
    if (existsRows.length > 0 && BOOKED_STATUSES.has(existsRows[0].status)) {
      return sendError(res, "slot already reserved", 409);
    }

    let bookingId;
    const existing = existsRows?.[0];
    if (existing && !BOOKED_STATUSES.has(String(existing.status))) {
      const existingId = Number(existing.id);
      await pool.execute(
        `UPDATE bookings
         SET end_time = ?, status = 'pending', user_id = ?, visitor_name = ?, visitor_email = ?, updated_at = NOW()
         WHERE id = ?`,
        [`${endTime}:00`, userId, userId ? null : visitorName, visitorEmail || null, existingId]
      );
      bookingId = existingId;
    } else {
      try {
        const [result] = await pool.execute(
          `INSERT INTO bookings (branch_id, booking_date, start_time, end_time, status, user_id, visitor_name, visitor_email)
           VALUES (?, ?, ?, ?, 'pending', ?, ?, ?)`,
          [branchId, bookingDate, `${startTime}:00`, `${endTime}:00`, userId, userId ? null : visitorName, visitorEmail || null]
        );
        bookingId = result.insertId;
      } catch (error) {
        if (error?.code === "ER_DUP_ENTRY") {
          return sendError(res, "slot already reserved", 409);
        }
        throw error;
      }
    }

    const [rows] = await pool.execute(
      `SELECT b.id, b.branch_id, b.booking_date, b.start_time, b.end_time, b.status, b.user_id, b.visitor_name, b.visitor_email,
              u.full_name AS user_name, u.email AS user_email, br.name AS branch_name, b.created_at
       FROM bookings b
       LEFT JOIN users u ON u.id = b.user_id
       LEFT JOIN branches br ON br.id = b.branch_id
       WHERE b.id = ? LIMIT 1`,
      [bookingId]
    );
    const row = rows[0];

    sendSuccess(
      res,
      {
        id: String(row.id),
        userName: row.user_name ?? row.visitor_name ?? "—",
        userEmail: row.user_email ?? row.visitor_email ?? "",
        branchId: row.branch_id ? String(row.branch_id) : null,
        branchName: row.branch_name ?? "—",
        bookingDate: String(row.booking_date).slice(0, 10),
        startTime: String(row.start_time).slice(0, 5),
        endTime: String(row.end_time).slice(0, 5),
        timeRange: `${String(row.booking_date).slice(0, 10)} · ${String(row.start_time).slice(0, 5)}-${String(row.end_time).slice(0, 5)}`,
        status: row.status,
        createdAt: row.created_at
      },
      201
    );
  })
);

router.patch(
  "/bookings/:id/status",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const bookingId = Number.parseInt(req.params.id, 10);
    const status = String(req.body?.status ?? "").trim();
    const allowed = new Set(["pending", "approved", "rejected", "cancelled"]);
    if (Number.isNaN(bookingId)) return sendError(res, "invalid booking id", 400);
    if (!allowed.has(status)) return sendError(res, "invalid status", 400);

    const [result] = await pool.execute("UPDATE bookings SET status = ? WHERE id = ?", [status, bookingId]);
    if (result.affectedRows === 0) return sendError(res, "booking not found", 404);

    sendSuccess(res, { id: String(bookingId), status });
  })
);

export default router;

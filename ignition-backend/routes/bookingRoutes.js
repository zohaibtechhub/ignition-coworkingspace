import { Router } from "express";
import pool from "../config/database.js";
import { sendSuccess, sendError } from "../utils/response.js";
import { asyncHandler } from "../middleware/asyncHandler.js";
import { requireStaffOrUser } from "../middleware/requireStaffOrUser.js";
import { sendToDevice, sendToMultiple, to12Hour, formatSlotRange12h } from "../utils/notification.js";
import { MONTHLY_BOOKING_LIMIT, EXTRA_BOOKING_PRICE, isExtraBooking } from "../utils/bookingLimits.js";

const router = Router();
const BOOKED_STATUSES = new Set(["pending", "approved", "requested_more"]);
/** Hard cap: members may hold at most this many active bookings on one calendar day. */
const MAX_BOOKINGS_PER_DAY = 3;
const defaultWorkingDays = { mon: true, tue: true, wed: true, thu: true, fri: true, sat: false, sun: false };
const weekdayByJsDay = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"];
/** Business timezone offset (Pakistan default) — keep slots visible until their end hour. */
const APP_TZ_OFFSET = String(process.env.APP_TZ_OFFSET ?? "+05:00").trim() || "+05:00";
/** Must match CRON_SECRET in .github/workflows/auto-approve-bookings.yml */
const CRON_SECRET = "ignition-cron-7f3a9c2e1b84d6a0e5f17c38";

const toInt = (value, fallback) => {
  const parsed = Number.parseInt(String(value ?? ""), 10);
  return Number.isNaN(parsed) ? fallback : parsed;
};

const toAppDateTime = (bookingDate, time) => {
  const date = String(bookingDate).slice(0, 10);
  let t = String(time ?? "00:00:00").trim();
  if (t.length === 5) t = `${t}:00`;
  if (t.length > 8) t = t.slice(0, 8);
  return new Date(`${date}T${t}${APP_TZ_OFFSET}`);
};

/**
 * Slot stays bookable until its end time (e.g. 18:00–19:00 until 19:00).
 * An end of 00:00 is the next midnight (23:00–00:00), not the start of the booking date.
 */
const isSlotEnded = (bookingDate, startTime, endTime) => {
  const start = toAppDateTime(bookingDate, startTime);
  let end = toAppDateTime(bookingDate, endTime);
  if (end.getTime() <= start.getTime()) {
    end = new Date(end.getTime() + 24 * 60 * 60 * 1000);
  }
  return Date.now() >= end.getTime();
};

const requireStaffKey = (req, res, next) => {
  const staffApiKey = String(process.env.STAFF_API_KEY ?? "").trim();
  if (!staffApiKey) return sendError(res, "staff route key is not configured", 500);
  const providedKey = String(req.headers["x-staff-key"] ?? "").trim();
  if (!providedKey || providedKey !== staffApiKey) return sendError(res, "unauthorized staff access", 401);
  next();
};

const BRANCH_SCOPED_ROLES = new Set(["manager", "office_boy"]);

/**
 * Manager and office boy are limited to their assigned branch.
 * Super admin, or a staff-key call with no staff id, is unscoped.
 */
const staffBranchScope = async (req) => {
  const staffId = Number.parseInt(String(req.headers["x-staff-id"] ?? ""), 10);
  if (Number.isNaN(staffId)) return { branchId: null };

  const [rows] = await pool.execute(
    "SELECT id, role, branch_id, is_disabled FROM staff_accounts WHERE id = ? LIMIT 1",
    [staffId]
  );
  const staff = rows?.[0];
  if (!staff || Number(staff.is_disabled) === 1) {
    return { error: "staff account not found", status: 401 };
  }
  if (!BRANCH_SCOPED_ROLES.has(staff.role)) return { branchId: null };
  if (staff.branch_id == null) {
    return { error: "your account has no branch assigned", status: 403 };
  }
  return { branchId: Number(staff.branch_id) };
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
     WHERE branch_id = ? AND booking_date = ? AND status IN ('pending', 'approved', 'requested_more')`,
    [branchId, bookingDate]
  );

  const byStartTime = new Map(bookingRows.map((row) => [String(row.start_time).slice(0, 5), row]));
  return slots
    .map((slot) => {
      const row = byStartTime.get(slot.startTime);
      if (!row) return slot;
      return {
        ...slot,
        status: row.status === "pending" ? "pending" : row.status === "requested_more" ? "requested_more" : "booked",
        bookingId: String(row.id)
      };
    })
    // Keep current hour until it ends: at 18:45 show 18:00–19:00; hide at 19:00.
    .filter((slot) => !isSlotEnded(bookingDate, slot.startTime, slot.endTime));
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

// Helper: Notify super admins plus staff assigned to this branch.
const notifyStaff = async (branchId, title, body, payloadData = {}) => {
  try {
    const [staffRows] = await pool.execute(
      `SELECT fcm_token
       FROM staff_accounts
       WHERE is_disabled = 0
         AND fcm_token IS NOT NULL
         AND fcm_token <> ''
         AND (role = 'super_admin' OR branch_id = ?)`,
      [branchId]
    );
    const tokens = staffRows.map((s) => s.fcm_token);
    if (tokens.length > 0) {
      await sendToMultiple(tokens, title, body, payloadData);
    }
  } catch (err) {
    console.error("Failed to notify staff:", err.message);
  }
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
    const dayRef = String(req.query.date ?? "").trim();

    let year;
    let month;
    if (/^\d{4}-\d{2}$/.test(monthRef)) {
      const parts = monthRef.split("-").map(Number);
      year = parts[0];
      month = parts[1];
    } else if (/^\d{4}-\d{2}-\d{2}$/.test(dayRef)) {
      year = Number.parseInt(dayRef.slice(0, 4), 10);
      month = Number.parseInt(dayRef.slice(5, 7), 10);
    } else {
      const d = new Date();
      year = d.getFullYear();
      month = d.getMonth() + 1;
    }

    const bookingDate = /^\d{4}-\d{2}-\d{2}$/.test(dayRef)
      ? dayRef
      : `${year}-${String(month).padStart(2, "0")}-${String(new Date().getDate()).padStart(2, "0")}`;

    const maxPerMonth = MONTHLY_BOOKING_LIMIT;
    const extraPrice = EXTRA_BOOKING_PRICE;

    const [crows] = await pool.execute(
      `SELECT COUNT(*) AS c FROM bookings
       WHERE user_id = ?
         AND YEAR(booking_date) = ?
         AND MONTH(booking_date) = ?
         AND status IN ('pending', 'approved', 'requested_more')`,
      [userId, year, month]
    );
    const used = Number(crows?.[0]?.c ?? 0);
    const remaining = Math.max(0, maxPerMonth - used);

    const [dayRows] = await pool.execute(
      `SELECT COUNT(*) AS c FROM bookings
       WHERE user_id = ?
         AND booking_date = ?
         AND status IN ('pending', 'approved', 'requested_more')`,
      [userId, bookingDate]
    );
    const usedThisDay = Number(dayRows?.[0]?.c ?? 0);
    const remainingThisDay = Math.max(0, MAX_BOOKINGS_PER_DAY - usedThisDay);

    sendSuccess(res, {
      maxPerMonth,
      usedThisMonth: used,
      remainingThisMonth: remaining,
      maxPerDay: MAX_BOOKINGS_PER_DAY,
      usedThisDay,
      remainingThisDay,
      bookingDate,
      extraBookingPrice: extraPrice,
      extraBookingAllowed: isExtraBooking,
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
    } else {
      const scope = await staffBranchScope(req);
      if (scope.error) return sendError(res, scope.error, scope.status);
      if (scope.branchId != null && branchId !== scope.branchId) {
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
    let countWhereSql = "";
    const filterParams = [];
    const countParams = [];
    const statusFilter = String(req.query.status ?? "").trim();
    const allowedStatuses = new Set(["pending", "approved", "rejected", "cancelled", "requested_more"]);

    if (req.authUser) {
      const parts = ["b.user_id = ?"];
      countParams.push(req.authUser.userId);
      filterParams.push(req.authUser.userId);
      const listParts = [...parts];
      if (allowedStatuses.has(statusFilter)) {
        listParts.push("b.status = ?");
        filterParams.push(statusFilter);
      }
      countWhereSql = `WHERE ${parts.join(" AND ")}`;
      whereSql = `WHERE ${listParts.join(" AND ")}`;
    } else {
      const scope = await staffBranchScope(req);
      if (scope.error) return sendError(res, scope.error, scope.status);

      const parts = [];
      if (scope.branchId != null) {
        parts.push("b.branch_id = ?");
        countParams.push(scope.branchId);
        filterParams.push(scope.branchId);
      }

      const visitorEmailFilter = String(req.query.visitorEmail ?? "")
        .trim()
        .toLowerCase();
      if (visitorEmailFilter) {
        parts.push("(LOWER(IFNULL(b.visitor_email, '')) = ? OR LOWER(IFNULL(u.email, '')) = ?)");
        countParams.push(visitorEmailFilter, visitorEmailFilter);
        filterParams.push(visitorEmailFilter, visitorEmailFilter);
      }

      const requestedBranch = Number.parseInt(String(req.query.branchId ?? ""), 10);
      if (!Number.isNaN(requestedBranch)) {
        if (scope.branchId != null && requestedBranch !== scope.branchId) {
          return sendError(res, "branch does not match your account", 403);
        }
        if (scope.branchId == null) {
          parts.push("b.branch_id = ?");
          countParams.push(requestedBranch);
          filterParams.push(requestedBranch);
        }
      }

      const listParts = [...parts];
      if (allowedStatuses.has(statusFilter)) {
        listParts.push("b.status = ?");
        filterParams.push(statusFilter);
      }
      if (parts.length > 0) countWhereSql = `WHERE ${parts.join(" AND ")}`;
      if (listParts.length > 0) whereSql = `WHERE ${listParts.join(" AND ")}`;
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
      `SELECT b.id, b.branch_id, b.booking_date, b.start_time, b.end_time, b.status, b.is_extra_booking, b.price, b.user_id, b.visitor_name, b.visitor_email,
              u.full_name AS user_name, u.email AS user_email, br.name AS branch_name, b.created_at
       FROM bookings b
       LEFT JOIN users u ON u.id = b.user_id
       LEFT JOIN branches br ON br.id = b.branch_id
       ${whereSql}
       ORDER BY b.booking_date DESC, b.start_time DESC, b.id DESC
       LIMIT ? OFFSET ?`,
      [...filterParams, limit, offset]
    );

    const [statusCountRows] = await pool.execute(
      `SELECT b.status, COUNT(*) AS total
       FROM bookings b
       LEFT JOIN users u ON u.id = b.user_id
       ${countWhereSql}
       GROUP BY b.status`,
      countParams
    );
    const counts = { pending: 0, requested_more: 0, approved: 0, rejected: 0, cancelled: 0, today: 0 };
    for (const row of statusCountRows) {
      if (Object.prototype.hasOwnProperty.call(counts, row.status)) {
        counts[row.status] = Number(row.total ?? 0);
      }
    }
    const todayPkt = new Date(Date.now() + 5 * 60 * 60 * 1000).toISOString().slice(0, 10);
    const todayWhere = countWhereSql
      ? `${countWhereSql} AND b.booking_date = ? AND b.status IN ('pending', 'approved', 'requested_more')`
      : `WHERE b.booking_date = ? AND b.status IN ('pending', 'approved', 'requested_more')`;
    const [todayRows] = await pool.execute(
      `SELECT COUNT(*) AS total
       FROM bookings b
       LEFT JOIN users u ON u.id = b.user_id
       ${todayWhere}`,
      [...countParams, todayPkt]
    );
    counts.today = Number(todayRows?.[0]?.total ?? 0);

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
      isExtraBooking: Number(row.is_extra_booking) === 1,
      price: Number(row.price),
      createdAt: row.created_at
    }));

    sendSuccess(res, { items, counts, pagination: { page, limit, total, totalPages } });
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

    let initialStatus = "pending";
    let extraBookingFlag = 0;
    let bookingPrice = "0.00";

    if (req.authUser) {
      const [urows] = await pool.execute(
        "SELECT is_blocked, branch_id, full_name FROM users WHERE id = ? LIMIT 1",
        [req.authUser.userId]
      );
      if (!urows?.[0] || Number(urows[0].is_blocked) === 1) {
        return sendError(res, "account is blocked", 401);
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

      const y = Number.parseInt(bookingDate.slice(0, 4), 10);
      const mo = Number.parseInt(bookingDate.slice(5, 7), 10);
      if (Number.isNaN(y) || Number.isNaN(mo) || !/^\d{4}-\d{2}-\d{2}$/.test(bookingDate)) {
        return sendError(res, "invalid bookingDate", 400);
      }

      const [dayRows] = await pool.execute(
        `SELECT COUNT(*) AS c FROM bookings
         WHERE user_id = ?
           AND booking_date = ?
           AND status IN ('pending', 'approved', 'requested_more')`,
        [userId, bookingDate]
      );
      const usedThisDay = Number(dayRows?.[0]?.c ?? 0);
      if (usedThisDay >= MAX_BOOKINGS_PER_DAY) {
        return sendError(
          res,
          `You can book at most ${MAX_BOOKINGS_PER_DAY} slots on the same day.`,
          400
        );
      }

      const [crows] = await pool.execute(
        `SELECT COUNT(*) AS c FROM bookings
         WHERE user_id = ?
           AND YEAR(booking_date) = ?
           AND MONTH(booking_date) = ?
           AND status IN ('pending', 'approved', 'requested_more')`,
        [userId, y, mo]
      );
      const usedMonth = Number(crows?.[0]?.c ?? 0);
      if (usedMonth >= MONTHLY_BOOKING_LIMIT && !isExtraBooking) {
        return sendError(res, "Monthly booking limit reached. Extra requests are not allowed.", 400);
      }

      if (usedMonth >= MONTHLY_BOOKING_LIMIT) {
        initialStatus = "requested_more";
        extraBookingFlag = 1;
        bookingPrice = EXTRA_BOOKING_PRICE.toFixed(2);
      } else {
        initialStatus = "pending";
        extraBookingFlag = 0;
        bookingPrice = "0.00";
      }
    }

    if (Number.isNaN(branchId) || !bookingDate || !startTime || !endTime) {
      return sendError(res, "branchId, bookingDate, startTime and endTime are required", 400);
    }
    if (!req.authUser) {
      const scope = await staffBranchScope(req);
      if (scope.error) return sendError(res, scope.error, scope.status);
      if (scope.branchId != null && branchId !== scope.branchId) {
        return sendError(res, "branch does not match your account", 403);
      }
    }
    const isOpenDay = await isWorkingDayOpen(bookingDate);
    if (isOpenDay == null) return sendError(res, "invalid bookingDate", 400);
    if (!isOpenDay) return sendError(res, "selected date is not a working day", 400);
    if (isSlotEnded(bookingDate, startTime, endTime)) {
      return sendError(res, "this time slot has already ended", 400);
    }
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
         SET end_time = ?, status = ?, is_extra_booking = ?, price = ?, user_id = ?, visitor_name = ?, visitor_email = ?, updated_at = NOW()
         WHERE id = ?`,
        [`${endTime}:00`, initialStatus, extraBookingFlag, bookingPrice, userId, userId ? null : visitorName, visitorEmail || null, existingId]
      );
      bookingId = existingId;
    } else {
      try {
        const [result] = await pool.execute(
          `INSERT INTO bookings (branch_id, booking_date, start_time, end_time, status, is_extra_booking, price, user_id, visitor_name, visitor_email)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
          [branchId, bookingDate, `${startTime}:00`, `${endTime}:00`, initialStatus, extraBookingFlag, bookingPrice, userId, userId ? null : visitorName, visitorEmail || null]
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
      `SELECT b.id, b.branch_id, b.booking_date, b.start_time, b.end_time, b.status, b.is_extra_booking, b.price, b.user_id, b.visitor_name, b.visitor_email,
              u.full_name AS user_name, u.email AS user_email, br.name AS branch_name, b.created_at
       FROM bookings b
       LEFT JOIN users u ON u.id = b.user_id
       LEFT JOIN branches br ON br.id = b.branch_id
       WHERE b.id = ? LIMIT 1`,
      [bookingId]
    );
    const row = rows[0];

    // Push Notification Trigger: Notify Staff of new booking/extra request
    const bookerName = row.user_name || row.visitor_name || "A user";
    const branchName = row.branch_name || "the branch";
    const start12 = to12Hour(startTime);
    const slot12 = formatSlotRange12h(startTime, endTime);
    if (initialStatus === "requested_more") {
      const extraAmount = Number(bookingPrice);
      notifyStaff(
        row.branch_id,
        `Extra booking · PKR ${extraAmount}`,
        `${bookerName} requested an EXTRA booking for PKR ${extraAmount} at ${branchName} on ${bookingDate}, ${slot12}. This is beyond the ${MONTHLY_BOOKING_LIMIT} included bookings this month.`,
        { bookingId: String(bookingId), type: "EXTRA_BOOKING_REQUEST", price: String(extraAmount) }
      );
    } else {
      notifyStaff(
        row.branch_id,
        "New Booking Request",
        `${bookerName} booked a slot for ${bookingDate} at ${start12}.`,
        { bookingId: String(bookingId), type: "NEW_BOOKING" }
      );
    }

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
        isExtraBooking: Number(row.is_extra_booking) === 1,
        price: Number(row.price),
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
    const allowed = new Set(["pending", "approved", "rejected", "cancelled", "requested_more"]);
    if (Number.isNaN(bookingId)) return sendError(res, "invalid booking id", 400);
    if (!allowed.has(status)) return sendError(res, "invalid status", 400);

    const [bookingRows] = await pool.execute(
      `SELECT b.id, b.user_id, b.branch_id, b.booking_date, b.start_time, u.fcm_token 
       FROM bookings b 
       LEFT JOIN users u ON u.id = b.user_id 
       WHERE b.id = ? LIMIT 1`,
      [bookingId]
    );

    if (bookingRows.length === 0) return sendError(res, "booking not found", 404);
    const booking = bookingRows[0];

    const scope = await staffBranchScope(req);
    if (scope.error) return sendError(res, scope.error, scope.status);
    if (scope.branchId != null && Number(booking.branch_id) !== scope.branchId) {
      return sendError(res, "branch does not match your account", 403);
    }

    await pool.execute("UPDATE bookings SET status = ? WHERE id = ?", [status, bookingId]);

    // Push Notification Trigger: Notify User of booking status change
    if (booking.fcm_token) {
      const dateStr = String(booking.booking_date).slice(0, 10);
      const timeStr = to12Hour(booking.start_time);
      sendToDevice(
        booking.fcm_token,
        "Booking Status Updated",
        `Your booking for ${dateStr} at ${timeStr} is now ${status.toUpperCase()}.`,
        { bookingId: String(bookingId), status, type: "BOOKING_STATUS_CHANGE" }
      );
    }

    sendSuccess(res, { id: String(bookingId), status });
  })
);

router.post(
  "/bookings/auto-approve",
  asyncHandler(async (req, res) => {
    const provided = String(req.headers["x-cron-key"] ?? "").trim();
    if (!provided || provided !== CRON_SECRET) return sendError(res, "unauthorized", 401);

    const [rows] = await pool.execute(
      `SELECT b.id, DATE_FORMAT(b.booking_date, '%Y-%m-%d') AS booking_date,
              DATE_FORMAT(b.start_time, '%H:%i') AS start_time,
              DATE_FORMAT(b.end_time, '%H:%i') AS end_time,
              u.fcm_token
       FROM bookings b
       LEFT JOIN users u ON u.id = b.user_id
       WHERE b.status = 'pending'`
    );

    const due = rows.filter((row) => isSlotEnded(row.booking_date, row.start_time, row.end_time));
    for (const booking of due) {
      const [result] = await pool.execute(
        "UPDATE bookings SET status = 'approved' WHERE id = ? AND status = 'pending'",
        [booking.id]
      );
      if (!result.affectedRows || !booking.fcm_token) continue;
      const timeStr = to12Hour(booking.start_time);
      sendToDevice(
        booking.fcm_token,
        "Booking Status Updated",
        `Your booking for ${booking.booking_date} at ${timeStr} is now APPROVED.`,
        { bookingId: String(booking.id), status: "approved", type: "BOOKING_STATUS_CHANGE" }
      );
    }

    sendSuccess(res, { approved: due.length });
  })
);

export default router;
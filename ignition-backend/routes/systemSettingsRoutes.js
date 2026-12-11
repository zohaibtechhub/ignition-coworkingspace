import { Router } from "express";
import pool from "../config/database.js";
import { sendSuccess, sendError } from "../utils/response.js";
import { asyncHandler } from "../middleware/asyncHandler.js";

const router = Router();
const defaultWorkingDays = { mon: true, tue: true, wed: true, thu: true, fri: true, sat: false, sun: false };
const weekdayMap = { mon: 1, tue: 2, wed: 3, thu: 4, fri: 5, sat: 6, sun: 7 };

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

const ensureDefaultSettingsRow = async () => {
  const [rows] = await pool.execute("SELECT id FROM system_settings ORDER BY id ASC LIMIT 1");
  if (rows.length > 0) {
    return rows[0].id;
  }

  const [result] = await pool.execute(
    "INSERT INTO system_settings (max_booking_hours, max_bookings_per_user_month, extra_booking_price, default_opens_at, default_closes_at) VALUES (4, 3, 0.00, '09:00:00', '18:00:00')"
  );
  const settingsId = result.insertId;

  await pool.execute(
    `INSERT INTO system_setting_working_days (system_settings_id, weekday, is_open)
     VALUES (?, 1, 1), (?, 2, 1), (?, 3, 1), (?, 4, 1), (?, 5, 1), (?, 6, 0), (?, 7, 0)
     ON DUPLICATE KEY UPDATE is_open = VALUES(is_open)`,
    [settingsId, settingsId, settingsId, settingsId, settingsId, settingsId, settingsId]
  );

  return settingsId;
};

const loadWorkingDays = async (settingsId) => {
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

router.get(
  "/system-settings",
  requireStaffKey,
  asyncHandler(async (_req, res) => {
    const settingsId = await ensureDefaultSettingsRow();
    const [rows] = await pool.execute(
      "SELECT id, max_booking_hours, max_bookings_per_user_month, extra_booking_price, default_opens_at, default_closes_at, created_at, updated_at FROM system_settings WHERE id = ? LIMIT 1",
      [settingsId]
    );

    const settings = rows[0];
    const workingDays = await loadWorkingDays(settingsId);
    sendSuccess(res, {
      id: String(settings.id),
      maxBookingHours: Number(settings.max_booking_hours),
      maxBookingsPerUserMonth: Number(settings.max_bookings_per_user_month),
      extraBookingPrice: Number(settings.extra_booking_price ?? 0),
      defaultOpensAt: String(settings.default_opens_at).slice(0, 5),
      defaultClosesAt: String(settings.default_closes_at).slice(0, 5),
      workingDays,
      createdAt: settings.created_at,
      updatedAt: settings.updated_at
    });
  })
);

router.put(
  "/system-settings",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const maxBookingHours = Number.parseInt(String(req.body?.maxBookingHours ?? ""), 10);
    const maxBookingsPerUserMonth = Number.parseInt(String(req.body?.maxBookingsPerUserMonth ?? ""), 10);
    const extraBookingPrice = Number.parseFloat(String(req.body?.extraBookingPrice ?? 100));
    const defaultOpensAt = String(req.body?.defaultOpensAt ?? "").trim();
    const defaultClosesAt = String(req.body?.defaultClosesAt ?? "").trim();
    const incomingWorkingDays = req.body?.workingDays;

    if (!Number.isInteger(maxBookingHours) || maxBookingHours < 1 || maxBookingHours > 24) {
      return sendError(res, "maxBookingHours must be between 1 and 24", 400);
    }
    if (!Number.isInteger(maxBookingsPerUserMonth) || maxBookingsPerUserMonth < 1 || maxBookingsPerUserMonth > 999) {
      return sendError(res, "maxBookingsPerUserMonth must be between 1 and 999", 400);
    }
    if (Number.isNaN(extraBookingPrice) || extraBookingPrice < 0) {
      return sendError(res, "extraBookingPrice must be a valid non-negative number", 400);
    }
    if (!/^\d{2}:\d{2}$/.test(defaultOpensAt) || !/^\d{2}:\d{2}$/.test(defaultClosesAt)) {
      return sendError(res, "defaultOpensAt and defaultClosesAt must be HH:MM format", 400);
    }
    if (!incomingWorkingDays || typeof incomingWorkingDays !== "object") {
      return sendError(res, "workingDays is required", 400);
    }

    const workingDays = {};
    for (const key of Object.keys(weekdayMap)) {
      workingDays[key] = Boolean(incomingWorkingDays[key]);
    }

    const settingsId = await ensureDefaultSettingsRow();
    await pool.execute(
      `UPDATE system_settings
       SET max_booking_hours = ?, max_bookings_per_user_month = ?, extra_booking_price = ?, default_opens_at = ?, default_closes_at = ?
       WHERE id = ?`,
      [maxBookingHours, maxBookingsPerUserMonth, extraBookingPrice, `${defaultOpensAt}:00`, `${defaultClosesAt}:00`, settingsId]
    );

    await Promise.all(
      Object.entries(weekdayMap).map(([key, weekday]) =>
        pool.execute(
          `INSERT INTO system_setting_working_days (system_settings_id, weekday, is_open)
           VALUES (?, ?, ?)
           ON DUPLICATE KEY UPDATE is_open = VALUES(is_open)`,
          [settingsId, weekday, workingDays[key] ? 1 : 0]
        )
      )
    );

    const [rows] = await pool.execute(
      "SELECT id, max_booking_hours, max_bookings_per_user_month, extra_booking_price, default_opens_at, default_closes_at, created_at, updated_at FROM system_settings WHERE id = ? LIMIT 1",
      [settingsId]
    );
    const settings = rows[0];
    const latestWorkingDays = await loadWorkingDays(settingsId);

    sendSuccess(res, {
      id: String(settings.id),
      maxBookingHours: Number(settings.max_booking_hours),
      maxBookingsPerUserMonth: Number(settings.max_bookings_per_user_month),
      extraBookingPrice: Number(settings.extra_booking_price ?? 0),
      defaultOpensAt: String(settings.default_opens_at).slice(0, 5),
      defaultClosesAt: String(settings.default_closes_at).slice(0, 5),
      workingDays: latestWorkingDays,
      createdAt: settings.created_at,
      updatedAt: settings.updated_at
    });
  })
);

export default router;
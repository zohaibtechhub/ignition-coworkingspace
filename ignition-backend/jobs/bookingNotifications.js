import cron from "node-cron";
import pool from "../config/database.js";
import { sendToDevice, sendToMultiple, formatSlotRange12h } from "../utils/notification.js";

/** Business timezone offset used when interpreting booking date/time (Pakistan default). */
const APP_TZ_OFFSET = String(process.env.APP_TZ_OFFSET ?? "+05:00").trim() || "+05:00";

const NOTIFICATION_TYPES = {
  start_soon: "start_soon",
  started: "started",
  end_soon: "end_soon",
  ended: "ended"
};

/**
 * Build a Date from booking_date + time in the app timezone.
 * @param {string|Date} bookingDate
 * @param {string} time
 */
const toAppDateTime = (bookingDate, time) => {
  const date = String(bookingDate).slice(0, 10);
  let t = String(time ?? "00:00:00").trim();
  if (t.length === 5) t = `${t}:00`;
  if (t.length > 8) t = t.slice(0, 8);
  return new Date(`${date}T${t}${APP_TZ_OFFSET}`);
};

/**
 * @returns {Promise<string[]>}
 */
const getStaffFcmTokens = async (branchId) => {
  const [rows] = await pool.execute(
    `SELECT fcm_token
     FROM staff_accounts
     WHERE is_disabled = 0
       AND fcm_token IS NOT NULL
       AND fcm_token <> ''
       AND (role = 'super_admin' OR branch_id = ?)`,
    [branchId]
  );
  return rows.map((r) => r.fcm_token).filter(Boolean);
};

/**
 * Send the same lifecycle alert to the booking user (if any)
 * and to super admins plus staff on that branch.
 */
const notifyUserAndStaff = async ({ branchId, userToken, title, body, data }) => {
  const staffTokens = await getStaffFcmTokens(branchId);
  const tasks = [];

  if (userToken) {
    tasks.push(sendToDevice(userToken, title, body, data));
  }
  if (staffTokens.length > 0) {
    tasks.push(sendToMultiple(staffTokens, title, body, data));
  }

  if (tasks.length === 0) return;
  await Promise.allSettled(tasks);
};

/**
 * Persist a sent log row. Returns false if this type was already sent (unique conflict).
 * @param {number} bookingId
 * @param {string} notificationType
 */
const markSent = async (bookingId, notificationType) => {
  try {
    await pool.execute(
      `INSERT INTO booking_notification_logs (booking_id, notification_type)
       VALUES (?, ?)`,
      [bookingId, notificationType]
    );
    return true;
  } catch (err) {
    if (err?.code === "ER_DUP_ENTRY") return false;
    throw err;
  }
};

const buildCopy = (type, booking) => {
  const name = booking.user_name || booking.visitor_name || "Guest";
  const branch = booking.branch_name || "branch";
  const date = String(booking.booking_date).slice(0, 10);
  const slot = formatSlotRange12h(booking.start_time, booking.end_time);

  switch (type) {
    case NOTIFICATION_TYPES.start_soon:
      return {
        title: "Booking starts in 10 minutes",
        body: `${name}'s booking at ${branch} (${date} · ${slot}) starts in 10 minutes.`
      };
    case NOTIFICATION_TYPES.started:
      return {
        title: "Booking started",
        body: `${name}'s booking at ${branch} (${date} · ${slot}) has started.`
      };
    case NOTIFICATION_TYPES.end_soon:
      return {
        title: "Booking ends in 10 minutes",
        body: `${name}'s booking at ${branch} (${date} · ${slot}) ends in 10 minutes.`
      };
    case NOTIFICATION_TYPES.ended:
      return {
        title: "Booking finished",
        body: `${name}'s booking at ${branch} (${date} · ${slot}) has finished.`
      };
    default:
      return { title: "Booking update", body: `${name} · ${branch} · ${slot}` };
  }
};

/**
 * Decide which lifecycle notifications are due for one booking at `now`.
 * @param {{ startAt: Date, endAt: Date }} times
 * @param {Date} now
 * @returns {string[]}
 */
const dueTypesForBooking = ({ startAt, endAt }, now) => {
  const ms = now.getTime();
  const startMs = startAt.getTime();
  const endMs = endAt.getTime();
  const tenMin = 10 * 60 * 1000;
  const endGrace = 30 * 60 * 1000;

  const due = [];

  // 10 minutes before start (until start)
  if (ms >= startMs - tenMin && ms < startMs) {
    due.push(NOTIFICATION_TYPES.start_soon);
  }

  // At start (until end — catch-up if scheduler was briefly down)
  if (ms >= startMs && ms < endMs) {
    due.push(NOTIFICATION_TYPES.started);
  }

  // 10 minutes before end (until end)
  if (ms >= endMs - tenMin && ms < endMs) {
    due.push(NOTIFICATION_TYPES.end_soon);
  }

  // At end (30-minute catch-up window)
  if (ms >= endMs && ms < endMs + endGrace) {
    due.push(NOTIFICATION_TYPES.ended);
  }

  return due;
};

/**
 * Scan approved bookings and send any due lifecycle notifications once.
 */
export const processDueBookingNotifications = async () => {
  const now = new Date();

  const [rows] = await pool.execute(
    `SELECT b.id, b.branch_id, b.booking_date, b.start_time, b.end_time, b.user_id,
            b.visitor_name, u.full_name AS user_name, u.fcm_token AS user_fcm_token,
            br.name AS branch_name
     FROM bookings b
     LEFT JOIN users u ON u.id = b.user_id
     LEFT JOIN branches br ON br.id = b.branch_id
     WHERE b.status = 'approved'
       AND b.booking_date BETWEEN (CURDATE() - INTERVAL 1 DAY) AND (CURDATE() + INTERVAL 1 DAY)`
  );

  for (const booking of rows) {
    const startAt = toAppDateTime(booking.booking_date, booking.start_time);
    const endAt = toAppDateTime(booking.booking_date, booking.end_time);
    if (Number.isNaN(startAt.getTime()) || Number.isNaN(endAt.getTime())) continue;

    const dueTypes = dueTypesForBooking({ startAt, endAt }, now);
    if (dueTypes.length === 0) continue;

    for (const type of dueTypes) {
      const claimed = await markSent(booking.id, type);
      if (!claimed) continue;

      const { title, body } = buildCopy(type, booking);
      await notifyUserAndStaff({
        branchId: booking.branch_id,
        userToken: booking.user_fcm_token,
        title,
        body,
        data: {
          bookingId: String(booking.id),
          type: `BOOKING_${type.toUpperCase()}`,
          notificationType: type
        }
      });

      console.log(
        `[BookingNotify] booking=${booking.id} type=${type} title="${title}"`
      );
    }
  }
};

/**
 * Run every minute. Safe to call once at server boot.
 */
export const startBookingNotificationScheduler = () => {
  // Prevent overlapping ticks if a run is slow.
  let running = false;

  const tick = async () => {
    if (running) return;
    running = true;
    try {
      await processDueBookingNotifications();
    } catch (err) {
      console.error("[BookingNotify] scheduler tick failed:", err.message);
    } finally {
      running = false;
    }
  };

  // Every minute
  cron.schedule("* * * * *", tick);
  console.log(
    `[BookingNotify] scheduler started (every minute, tz offset ${APP_TZ_OFFSET})`
  );

  // Run once shortly after boot to catch anything due right now.
  setTimeout(tick, 5000);
};

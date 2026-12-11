import { getMessaging } from "firebase-admin/messaging";
import app from "../config/firebase.js";

/**
 * Convert `HH:mm` / `HH:mm:ss` to 12-hour display (`9:00 AM`).
 * @param {string|null|undefined} raw
 * @returns {string}
 */
export const to12Hour = (raw) => {
  if (raw == null) return "—";
  const s = String(raw).trim();
  if (!s) return "—";

  const hm = s.length >= 5 ? s.slice(0, 5) : s;
  const parts = hm.split(":");
  if (parts.length < 2) return s;

  const hour24 = Number.parseInt(parts[0], 10);
  const minute = Number.parseInt(parts[1], 10);
  if (Number.isNaN(hour24) || Number.isNaN(minute)) return s;
  if (hour24 < 0 || hour24 > 23 || minute < 0 || minute > 59) return s;

  const period = hour24 >= 12 ? "PM" : "AM";
  const hour12 = hour24 % 12 === 0 ? 12 : hour24 % 12;
  return `${hour12}:${String(minute).padStart(2, "0")} ${period}`;
};

/**
 * Slot range for notification copy: `9:00 AM – 10:00 AM`
 * @param {string|null|undefined} start
 * @param {string|null|undefined} end
 * @returns {string}
 */
export const formatSlotRange12h = (start, end) => {
  const s = to12Hour(start);
  const e = to12Hour(end);
  if (s === "—" && e === "—") return "—";
  if (e === "—") return s;
  return `${s} – ${e}`;
};

/**
 * Send a Firebase push notification to a single FCM device token.
 */
export const sendToDevice = async (token, title, body, data = {}) => {
  if (!token) return null;

  const stringifiedData = Object.entries(data).reduce((acc, [key, val]) => {
    acc[key] = String(val);
    return acc;
  }, {});

  const message = {
    token,
    notification: {
      title,
      body,
    },
    data: stringifiedData,
    android: {
      priority: "high",
      notification: {
        sound: "default",
        channelId: "high_importance_channel",
      },
    },
    apns: {
      payload: {
        aps: {
          sound: "default",
          contentAvailable: true,
        },
      },
    },
  };

  try {
    const response = await getMessaging(app).send(message);
    console.log("[FCM Success] Sent to device:", response);
    return response;
  } catch (error) {
    console.error("[FCM Error] Failed sending to device:", error.message);
    return null;
  }
};

/**
 * Send a notification to multiple FCM device tokens simultaneously.
 */
export const sendToMultiple = async (tokens, title, body, data = {}) => {
  const validTokens = (tokens || []).filter((t) => Boolean(t) && typeof t === "string");
  if (validTokens.length === 0) return null;

  const stringifiedData = Object.entries(data).reduce((acc, [key, val]) => {
    acc[key] = String(val);
    return acc;
  }, {});

  const message = {
    tokens: validTokens,
    notification: {
      title,
      body,
    },
    data: stringifiedData,
    android: {
      priority: "high",
      notification: {
        sound: "default",
      },
    },
    apns: {
      payload: {
        aps: {
          sound: "default",
        },
      },
    },
  };

  try {
    const response = await getMessaging(app).sendEachForMulticast(message);
    console.log(
      `[FCM Multicast] Sent: ${response.successCount} succeeded, ${response.failureCount} failed.`
    );
    return response;
  } catch (error) {
    console.error("[FCM Error] Multicast failed:", error.message);
    return null;
  }
};

/**
 * Send a notification to an FCM topic.
 */
export const sendToTopic = async (topic, title, body, data = {}) => {
  if (!topic) return null;

  const stringifiedData = Object.entries(data).reduce((acc, [key, val]) => {
    acc[key] = String(val);
    return acc;
  }, {});

  const message = {
    topic,
    notification: {
      title,
      body,
    },
    data: stringifiedData,
  };

  try {
    const response = await getMessaging(app).send(message);
    console.log(`[FCM Topic] Sent to topic '${topic}':`, response);
    return response;
  } catch (error) {
    console.error(`[FCM Error] Failed sending to topic '${topic}':`, error.message);
    return null;
  }
};

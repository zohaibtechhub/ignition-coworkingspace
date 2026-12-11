import crypto from "crypto";
import bcrypt from "bcryptjs";
import nodemailer from "nodemailer";
import pool from "../config/database.js";
import { getUserTokenSecret } from "./userToken.js";

const PIN_TTL_MINUTES = 10;
const RESET_TOKEN_TTL_SECONDS = 15 * 60;
const MAX_ATTEMPTS = 5;
const RESEND_COOLDOWN_SECONDS = 60;

const isMailConfigured = () =>
  Boolean(String(process.env.SMTP_HOST ?? "").trim() && String(process.env.SMTP_FROM ?? "").trim());

/** Strip wrapping quotes so `SMTP_PASS="a#b"` works the same on every host. */
const envValue = (key, fallback = "") => {
  let value = String(process.env[key] ?? fallback).trim();
  if (
    (value.startsWith('"') && value.endsWith('"')) ||
    (value.startsWith("'") && value.endsWith("'"))
  ) {
    value = value.slice(1, -1);
  }
  return value;
};

let transporter;

const getTransporter = () => {
  if (transporter) return transporter;
  const port = Number.parseInt(envValue("SMTP_PORT", "587"), 10);
  const secureFlag = envValue("SMTP_SECURE").toLowerCase();
  const user = envValue("SMTP_USER");
  const pass = envValue("SMTP_PASS");
  const host = envValue("SMTP_HOST");
  transporter = nodemailer.createTransport({
    host,
    port: Number.isNaN(port) ? 587 : port,
    secure: secureFlag === "true" || port === 465,
    auth: user ? { user, pass } : undefined
  });
  return transporter;
};

export const sendPasswordResetPin = async (email, pin) => {
  if (!isMailConfigured()) {
    if (process.env.NODE_ENV === "production") {
      const error = new Error("password reset email is not configured");
      error.statusCode = 500;
      throw error;
    }
    console.log(`[password-reset] SMTP is not set. PIN for ${email}: ${pin}`);
    return;
  }

  await getTransporter().sendMail({
    from: envValue("SMTP_FROM") || envValue("SMTP_USER"),
    to: email,
    subject: "Your Ignition password reset PIN",
    text: `Your password reset PIN is ${pin}. It expires in ${PIN_TTL_MINUTES} minutes. If you did not ask for this, you can ignore this email.`
  });
};

export const createPasswordResetCode = async ({ email, accountType }) => {
  const pin = String(crypto.randomInt(0, 1_000_000)).padStart(6, "0");
  const codeHash = await bcrypt.hash(pin, 12);

  const [result] = await pool.execute(
    `INSERT INTO password_reset_codes (email, account_type, code_hash, expires_at)
     VALUES (?, ?, ?, DATE_ADD(NOW(), INTERVAL ? MINUTE))`,
    [email, accountType, codeHash, PIN_TTL_MINUTES]
  );

  return { id: result.insertId, pin };
};

export const invalidateOpenCodes = async (email) => {
  await pool.execute(
    "UPDATE password_reset_codes SET used_at = NOW() WHERE email = ? AND used_at IS NULL",
    [email]
  );
};

export const latestOpenCode = async (email) => {
  const [rows] = await pool.execute(
    `SELECT id, account_type, code_hash, attempts, expires_at, created_at
     FROM password_reset_codes
     WHERE email = ? AND used_at IS NULL
     ORDER BY id DESC
     LIMIT 1`,
    [email]
  );
  return rows?.[0] ?? null;
};

export const isWithinCooldown = (createdAt) => {
  const created = new Date(createdAt).getTime();
  if (Number.isNaN(created)) return false;
  return Date.now() - created < RESEND_COOLDOWN_SECONDS * 1000;
};

export const isExpired = (expiresAt) => new Date(expiresAt).getTime() <= Date.now();

export const matchesPin = (pin, codeHash) => bcrypt.compare(pin, codeHash);

export const consumeCode = async (id) => {
  await pool.execute("UPDATE password_reset_codes SET used_at = NOW() WHERE id = ? AND used_at IS NULL", [id]);
};

export const recordFailedAttempt = async (row) => {
  const nextAttempts = Number(row.attempts) + 1;
  if (nextAttempts >= MAX_ATTEMPTS) {
    await pool.execute(
      "UPDATE password_reset_codes SET attempts = ?, used_at = NOW() WHERE id = ?",
      [nextAttempts, row.id]
    );
    return true;
  }
  await pool.execute("UPDATE password_reset_codes SET attempts = ? WHERE id = ?", [nextAttempts, row.id]);
  return false;
};

const signBody = (body) => {
  const secret = getUserTokenSecret();
  if (!secret) return null;
  return crypto.createHmac("sha256", secret).update(`reset.${body}`).digest("base64url");
};

export const signResetToken = ({ codeId, email, accountType }) => {
  const secret = getUserTokenSecret();
  if (!secret) {
    const error = new Error("password reset is not configured");
    error.statusCode = 500;
    throw error;
  }
  const payload = {
    purpose: "password_reset",
    codeId: String(codeId),
    email,
    accountType,
    exp: Math.floor(Date.now() / 1000) + RESET_TOKEN_TTL_SECONDS
  };
  const body = Buffer.from(JSON.stringify(payload), "utf8").toString("base64url");
  return `${body}.${signBody(body)}`;
};

export const readResetToken = (token) => {
  const parts = String(token ?? "").trim().split(".");
  if (parts.length !== 2) return null;
  const [body, sig] = parts;
  const expected = signBody(body);
  if (!expected) return null;

  const sigBuf = Buffer.from(sig);
  const expectedBuf = Buffer.from(expected);
  if (sigBuf.length !== expectedBuf.length || !crypto.timingSafeEqual(sigBuf, expectedBuf)) {
    return null;
  }

  try {
    const payload = JSON.parse(Buffer.from(body, "base64url").toString("utf8"));
    if (payload.purpose !== "password_reset") return null;
    if (payload.accountType !== "user" && payload.accountType !== "staff") return null;
    const codeId = Number.parseInt(String(payload.codeId), 10);
    const exp = Number(payload.exp);
    if (Number.isNaN(codeId) || Number.isNaN(exp) || exp <= Math.floor(Date.now() / 1000)) return null;
    const email = String(payload.email ?? "").trim().toLowerCase();
    if (!email) return null;
    return { codeId, email, accountType: payload.accountType };
  } catch {
    return null;
  }
};

export const loadOpenCodeById = async (codeId, email) => {
  const [rows] = await pool.execute(
    `SELECT id, email, account_type, expires_at
     FROM password_reset_codes
     WHERE id = ? AND email = ? AND used_at IS NULL
     LIMIT 1`,
    [codeId, email]
  );
  return rows?.[0] ?? null;
};

export const updateAccountPassword = async ({ accountType, email, passwordHash }) => {
  if (accountType === "staff") {
    const [rows] = await pool.execute(
      "SELECT id, is_disabled FROM staff_accounts WHERE email = ? LIMIT 1",
      [email]
    );
    const staff = rows?.[0];
    if (!staff) return { ok: false, statusCode: 404, message: "account not found" };
    if (Number(staff.is_disabled) === 1) {
      return { ok: false, statusCode: 403, message: "account is disabled" };
    }
    await pool.execute("UPDATE staff_accounts SET password_hash = ? WHERE id = ?", [passwordHash, staff.id]);
    return { ok: true };
  }

  const [rows] = await pool.execute("SELECT id, is_blocked FROM users WHERE email = ? LIMIT 1", [email]);
  const user = rows?.[0];
  if (!user) return { ok: false, statusCode: 404, message: "account not found" };
  if (Number(user.is_blocked) === 1) {
    return { ok: false, statusCode: 403, message: "account is blocked" };
  }
  await pool.execute("UPDATE users SET password_hash = ? WHERE id = ?", [passwordHash, user.id]);
  return { ok: true };
};

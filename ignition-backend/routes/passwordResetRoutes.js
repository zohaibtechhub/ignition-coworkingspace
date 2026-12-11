import { Router } from "express";
import bcrypt from "bcryptjs";
import pool from "../config/database.js";
import { asyncHandler } from "../middleware/asyncHandler.js";
import { sendError, sendSuccess } from "../utils/response.js";
import {
  consumeCode,
  createPasswordResetCode,
  invalidateOpenCodes,
  isExpired,
  isWithinCooldown,
  latestOpenCode,
  loadOpenCodeById,
  matchesPin,
  readResetToken,
  recordFailedAttempt,
  sendPasswordResetPin,
  signResetToken,
  updateAccountPassword
} from "../utils/passwordReset.js";

const router = Router();

const normalizeEmail = (value) => String(value ?? "").trim().toLowerCase();

const isEmail = (email) => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);

const findAccount = async (email) => {
  const [users] = await pool.execute(
    "SELECT id, is_blocked FROM users WHERE email = ? LIMIT 1",
    [email]
  );
  if (users?.[0]) {
    return {
      accountType: "user",
      blocked: Number(users[0].is_blocked) === 1,
      blockedMessage: "account is blocked"
    };
  }

  const [staff] = await pool.execute(
    "SELECT id, is_disabled FROM staff_accounts WHERE email = ? LIMIT 1",
    [email]
  );
  if (staff?.[0]) {
    return {
      accountType: "staff",
      blocked: Number(staff[0].is_disabled) === 1,
      blockedMessage: "account is disabled"
    };
  }

  return null;
};

router.post(
  "/users/forgot-password",
  asyncHandler(async (req, res) => {
    const email = normalizeEmail(req.body?.email);
    if (!isEmail(email)) {
      return sendError(res, "enter a valid email", 400);
    }

    const account = await findAccount(email);
    if (!account) {
      return sendSuccess(res, { sent: true });
    }
    if (account.blocked) {
      return sendError(res, account.blockedMessage, 403);
    }

    const openCode = await latestOpenCode(email);
    if (openCode && !isExpired(openCode.expires_at) && isWithinCooldown(openCode.created_at)) {
      return sendError(res, "wait a minute before requesting another PIN", 429);
    }

    await invalidateOpenCodes(email);
    const created = await createPasswordResetCode({
      email,
      accountType: account.accountType
    });

    try {
      await sendPasswordResetPin(email, created.pin);
    } catch (error) {
      await pool.execute("DELETE FROM password_reset_codes WHERE id = ?", [created.id]);
      const statusCode = error.statusCode || 502;
      return sendError(res, error.message || "could not send the PIN email", statusCode);
    }

    sendSuccess(res, { sent: true });
  })
);

router.post(
  "/users/verify-pin",
  asyncHandler(async (req, res) => {
    const email = normalizeEmail(req.body?.email);
    const pin = String(req.body?.pin ?? "").trim();
    if (!isEmail(email) || !/^\d{6}$/.test(pin)) {
      return sendError(res, "email and a 6-digit PIN are required", 400);
    }

    const code = await latestOpenCode(email);
    if (!code || isExpired(code.expires_at)) {
      return sendError(res, "that PIN is not valid", 400);
    }
    if (Number(code.attempts) >= 5) {
      await consumeCode(code.id);
      return sendError(res, "too many attempts. Request a new PIN", 400);
    }

    const matches = await matchesPin(pin, code.code_hash);
    if (!matches) {
      const locked = await recordFailedAttempt(code);
      return sendError(
        res,
        locked ? "too many attempts. Request a new PIN" : "that PIN is not valid",
        400
      );
    }

    sendSuccess(res, {
      resetToken: signResetToken({
        codeId: code.id,
        email,
        accountType: code.account_type
      })
    });
  })
);

router.post(
  "/users/reset-password",
  asyncHandler(async (req, res) => {
    const password = String(req.body?.password ?? "");
    const token = readResetToken(req.body?.resetToken);
    if (!token) {
      return sendError(res, "reset session expired. Request a new PIN", 401);
    }
    if (password.trim().length < 6) {
      return sendError(res, "password must be at least 6 characters", 400);
    }

    const code = await loadOpenCodeById(token.codeId, token.email);
    if (!code || code.account_type !== token.accountType || isExpired(code.expires_at)) {
      return sendError(res, "reset session expired. Request a new PIN", 401);
    }

    const passwordHash = await bcrypt.hash(password.trim(), 12);
    const updated = await updateAccountPassword({
      accountType: token.accountType,
      email: token.email,
      passwordHash
    });
    if (!updated.ok) {
      return sendError(res, updated.message, updated.statusCode);
    }

    await consumeCode(code.id);
    sendSuccess(res, { passwordUpdated: true });
  })
);

export default router;

import { Router } from "express";
import bcrypt from "bcryptjs";
import pool from "../config/database.js";
import { sendSuccess, sendError } from "../utils/response.js";
import { asyncHandler } from "../middleware/asyncHandler.js";
import { signUserToken } from "../utils/userToken.js";

const router = Router();

router.post(
  "/users/login",
  asyncHandler(async (req, res) => {
    const email = String(req.body?.email ?? "").trim().toLowerCase();
    const password = String(req.body?.password ?? "").trim();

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
      createdAt: userRow.created_at,
      token: sessionToken
    });
  })
);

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
      `SELECT id, full_name, email, branch_id, is_blocked, created_at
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

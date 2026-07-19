import { Router } from "express";
import bcrypt from "bcryptjs";
import pool from "../config/database.js";
import { sendSuccess, sendError } from "../utils/response.js";
import { asyncHandler } from "../middleware/asyncHandler.js";

const router = Router();

const allowedRoles = new Set(["manager", "super_admin"]);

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

const toInt = (value, fallback) => {
  const parsed = Number.parseInt(String(value ?? ""), 10);
  return Number.isNaN(parsed) ? fallback : parsed;
};

router.post(
  "/staff/login",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const email = String(req.body?.email ?? "").trim().toLowerCase();
    const password = String(req.body?.password ?? "").trim();

    if (!email || !password) {
      return sendError(res, "email and password are required", 400);
    }

    const [rows] = await pool.execute(
      "SELECT id, full_name, email, password_hash, role, is_disabled, created_at FROM staff_accounts WHERE email = ? LIMIT 1",
      [email]
    );

    const staff = rows?.[0];
    if (!staff) {
      return sendError(res, "invalid email or password", 401);
    }

    const passwordMatches = await bcrypt.compare(password, staff.password_hash);
    if (!passwordMatches) {
      return sendError(res, "invalid email or password", 401);
    }

    if (Number(staff.is_disabled) === 1) {
      return sendError(res, "staff account is disabled", 403);
    }

    sendSuccess(res, {
      id: String(staff.id),
      name: staff.full_name,
      email: staff.email,
      role: staff.role,
      branchId: null,
      createdAt: staff.created_at
    });
  })
);

router.get(
  "/staff",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const page = Math.max(1, toInt(req.query.page, 1));
    const limit = Math.min(100, Math.max(1, toInt(req.query.limit, 10)));
    const role = String(req.query.role ?? "").trim();

    const params = [];
    let whereClause = "";
    if (role) {
      whereClause = "WHERE role = ?";
      params.push(role);
    }

    const [countRows] = await pool.execute(
      `SELECT COUNT(*) AS total FROM staff_accounts ${whereClause}`,
      params
    );
    const total = Number(countRows?.[0]?.total ?? 0);
    const totalPages = Math.max(1, Math.ceil(total / limit));
    const offset = (page - 1) * limit;

    const [itemsRows] = await pool.execute(
      `SELECT id, full_name, email, role, is_disabled, created_at
       FROM staff_accounts
       ${whereClause}
       ORDER BY id DESC
       LIMIT ? OFFSET ?`,
      [...params, limit, offset]
    );

    const items = itemsRows.map((item) => ({
      id: String(item.id),
      name: item.full_name,
      email: item.email,
      role: item.role,
      disabled: Number(item.is_disabled) === 1,
      branchId: null,
      createdAt: item.created_at
    }));

    sendSuccess(res, {
      items,
      pagination: { page, limit, total, totalPages }
    });
  })
);

router.post(
  "/staff",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const fullName = String(req.body?.name ?? req.body?.full_name ?? "").trim();
    const email = String(req.body?.email ?? "").trim().toLowerCase();
    const password = String(req.body?.password ?? "").trim();
    const role = String(req.body?.role ?? "manager").trim();
    const branchId = req.body?.branchId ?? null;

    if (!fullName || !email || !password) {
      return sendError(res, "name, email and password are required", 400);
    }

    if (!allowedRoles.has(role)) {
      return sendError(res, "role must be manager or super_admin", 400);
    }

    const [existsRows] = await pool.execute("SELECT id FROM staff_accounts WHERE email = ? LIMIT 1", [email]);
    if (existsRows.length > 0) {
      return sendError(res, "staff email already exists", 409);
    }

    const passwordHash = await bcrypt.hash(password, 12);
    const [result] = await pool.execute(
      "INSERT INTO staff_accounts (full_name, email, password_hash, role, is_disabled) VALUES (?, ?, ?, ?, 0)",
      [fullName, email, passwordHash, role]
    );

    const [newRows] = await pool.execute(
      "SELECT id, full_name, email, role, is_disabled, created_at FROM staff_accounts WHERE id = ? LIMIT 1",
      [result.insertId]
    );
    const created = newRows?.[0];

    sendSuccess(
      res,
      {
        id: String(created.id),
        name: created.full_name,
        email: created.email,
        role: created.role,
        disabled: Number(created.is_disabled) === 1,
        branchId,
        createdAt: created.created_at
      },
      201
    );
  })
);

router.patch(
  "/staff/:id",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const staffId = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(staffId)) return sendError(res, "invalid staff id", 400);

    const fullName = String(req.body?.name ?? req.body?.full_name ?? "").trim();
    const email = String(req.body?.email ?? "").trim().toLowerCase();
    const role = String(req.body?.role ?? "manager").trim();
    const branchId = req.body?.branchId ?? null;

    if (!fullName || !email) {
      return sendError(res, "name and email are required", 400);
    }
    if (!allowedRoles.has(role)) {
      return sendError(res, "role must be manager or super_admin", 400);
    }

    const [rows] = await pool.execute("SELECT id FROM staff_accounts WHERE id = ? LIMIT 1", [staffId]);
    if (rows.length === 0) return sendError(res, "staff not found", 404);

    const [dupRows] = await pool.execute("SELECT id FROM staff_accounts WHERE email = ? AND id <> ? LIMIT 1", [email, staffId]);
    if (dupRows.length > 0) {
      return sendError(res, "staff email already exists", 409);
    }

    await pool.execute("UPDATE staff_accounts SET full_name = ?, email = ?, role = ? WHERE id = ?", [fullName, email, role, staffId]);

    const [updatedRows] = await pool.execute(
      "SELECT id, full_name, email, role, is_disabled, created_at FROM staff_accounts WHERE id = ? LIMIT 1",
      [staffId]
    );
    const updated = updatedRows?.[0];

    sendSuccess(res, {
      id: String(updated.id),
      name: updated.full_name,
      email: updated.email,
      role: updated.role,
      disabled: Number(updated.is_disabled) === 1,
      branchId,
      createdAt: updated.created_at
    });
  })
);

router.patch(
  "/staff/:id/toggle-status",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const staffId = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(staffId)) return sendError(res, "invalid staff id", 400);

    const [rows] = await pool.execute(
      "SELECT id, full_name, email, role, is_disabled, created_at FROM staff_accounts WHERE id = ? LIMIT 1",
      [staffId]
    );
    const staff = rows?.[0];
    if (!staff) return sendError(res, "staff not found", 404);

    const nextDisabled = Number(staff.is_disabled) === 1 ? 0 : 1;
    await pool.execute("UPDATE staff_accounts SET is_disabled = ? WHERE id = ?", [nextDisabled, staffId]);

    sendSuccess(res, {
      id: String(staff.id),
      name: staff.full_name,
      email: staff.email,
      role: staff.role,
      disabled: nextDisabled === 1,
      branchId: null,
      createdAt: staff.created_at
    });
  })
);

router.delete(
  "/staff/:id",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const staffId = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(staffId)) return sendError(res, "invalid staff id", 400);

    const [result] = await pool.execute("DELETE FROM staff_accounts WHERE id = ?", [staffId]);
    if (result.affectedRows === 0) return sendError(res, "staff not found", 404);

    sendSuccess(res, { id: String(staffId), deleted: true });
  })
);

export default router;

import { Router } from "express";
import pool from "../config/database.js";
import { sendSuccess, sendError } from "../utils/response.js";
import { asyncHandler } from "../middleware/asyncHandler.js";
import { requireStaffOrUser } from "../middleware/requireStaffOrUser.js";

const router = Router();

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
  "/branches",
  requireStaffOrUser,
  asyncHandler(async (req, res) => {
    const page = Math.max(1, toInt(req.query.page, 1));
    const limit = Math.min(100, Math.max(1, toInt(req.query.limit, 10)));
    const offset = (page - 1) * limit;

    const [countRows] = await pool.execute("SELECT COUNT(*) AS total FROM branches");
    const total = Number(countRows?.[0]?.total ?? 0);
    const totalPages = Math.max(1, Math.ceil(total / limit));

    const [itemsRows] = await pool.execute(
      `SELECT id, name, created_at, updated_at
       FROM branches
       ORDER BY id DESC
       LIMIT ? OFFSET ?`,
      [limit, offset]
    );

    const items = itemsRows.map((item) => ({
      id: String(item.id),
      name: item.name,
      createdAt: item.created_at,
      updatedAt: item.updated_at
    }));

    sendSuccess(res, {
      items,
      pagination: { page, limit, total, totalPages }
    });
  })
);

router.post(
  "/branches",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const name = String(req.body?.name ?? "").trim();
    if (!name) {
      return sendError(res, "branch name is required", 400);
    }

    const [existsRows] = await pool.execute("SELECT id FROM branches WHERE LOWER(name) = LOWER(?) LIMIT 1", [name]);
    if (existsRows.length > 0) {
      return sendError(res, "branch name already exists", 409);
    }

    const [result] = await pool.execute("INSERT INTO branches (name) VALUES (?)", [name]);
    const [newRows] = await pool.execute("SELECT id, name, created_at, updated_at FROM branches WHERE id = ? LIMIT 1", [
      result.insertId
    ]);

    const created = newRows?.[0];
    sendSuccess(
      res,
      {
        id: String(created.id),
        name: created.name,
        createdAt: created.created_at,
        updatedAt: created.updated_at
      },
      201
    );
  })
);

router.patch(
  "/branches/:id",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const branchId = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(branchId)) return sendError(res, "invalid branch id", 400);

    const name = String(req.body?.name ?? "").trim();
    if (!name) {
      return sendError(res, "branch name is required", 400);
    }

    const [existsRows] = await pool.execute("SELECT id FROM branches WHERE id = ? LIMIT 1", [branchId]);
    if (existsRows.length === 0) {
      return sendError(res, "branch not found", 404);
    }

    const [dupRows] = await pool.execute("SELECT id FROM branches WHERE LOWER(name) = LOWER(?) AND id <> ? LIMIT 1", [
      name,
      branchId
    ]);
    if (dupRows.length > 0) {
      return sendError(res, "branch name already exists", 409);
    }

    await pool.execute("UPDATE branches SET name = ? WHERE id = ?", [name, branchId]);
    const [rows] = await pool.execute("SELECT id, name, created_at, updated_at FROM branches WHERE id = ? LIMIT 1", [
      branchId
    ]);
    const updated = rows?.[0];

    sendSuccess(res, {
      id: String(updated.id),
      name: updated.name,
      createdAt: updated.created_at,
      updatedAt: updated.updated_at
    });
  })
);

router.delete(
  "/branches/:id",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const branchId = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(branchId)) return sendError(res, "invalid branch id", 400);

    const [result] = await pool.execute("DELETE FROM branches WHERE id = ?", [branchId]);
    if (result.affectedRows === 0) return sendError(res, "branch not found", 404);

    sendSuccess(res, { id: String(branchId), deleted: true });
  })
);

export default router;

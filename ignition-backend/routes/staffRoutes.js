import { Router } from "express";
import bcrypt from "bcryptjs";
import pool from "../config/database.js";
import { sendSuccess, sendError } from "../utils/response.js";
import { asyncHandler } from "../middleware/asyncHandler.js";
import { signStaffToken } from "../utils/userToken.js";

const router = Router();

// Updated allowed roles to include office_boy
const allowedRoles = new Set(["manager", "super_admin", "office_boy"]);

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

// Middleware to identify currently authenticated staff member via header
const requireStaffAuth = (req, res, next) => {
  requireStaffKey(req, res, () => {
    const staffIdRaw = req.headers["x-staff-id"];
    const staffId = Number.parseInt(String(staffIdRaw ?? ""), 10);

    if (Number.isNaN(staffId)) {
      return sendError(res, "x-staff-id header is required for this operation", 401);
    }

    req.staffId = staffId;
    next();
  });
};

const toInt = (value, fallback) => {
  const parsed = Number.parseInt(String(value ?? ""), 10);
  return Number.isNaN(parsed) ? fallback : parsed;
};

const BRANCH_SCOPED_ROLES = new Set(["manager", "office_boy"]);

const staffSelect = `
  SELECT s.id, s.full_name, s.email, s.role, s.branch_id, s.is_disabled, s.fcm_token, s.created_at,
         br.name AS branch_name
  FROM staff_accounts s
  LEFT JOIN branches br ON br.id = s.branch_id
`;

const mapStaff = (row, extra = {}) => ({
  id: String(row.id),
  name: row.full_name,
  email: row.email,
  role: row.role,
  disabled: Number(row.is_disabled) === 1,
  branchId: row.branch_id != null ? String(row.branch_id) : null,
  branchName: row.branch_name ?? null,
  createdAt: row.created_at,
  ...extra
});

/** Manager and office boy must belong to one branch. Super admin may be unscoped. */
const resolveStaffBranch = async (role, rawBranchId) => {
  const missing = rawBranchId == null || String(rawBranchId).trim() === "";
  if (missing) {
    if (BRANCH_SCOPED_ROLES.has(role)) {
      return { error: "branch is required for manager and office boy", status: 400 };
    }
    return { branchId: null };
  }

  const branchId = Number.parseInt(String(rawBranchId), 10);
  if (Number.isNaN(branchId)) {
    return { error: "branchId must be a valid number", status: 400 };
  }

  const [rows] = await pool.execute("SELECT id FROM branches WHERE id = ? LIMIT 1", [branchId]);
  if (rows.length === 0) return { error: "branch not found", status: 404 };
  return { branchId: BRANCH_SCOPED_ROLES.has(role) ? branchId : null };
};

// ==========================================
// AUTH & PROFILE ROUTES
// ==========================================

// Staff Login (Accepts optional fcmToken)
router.post(
  "/staff/login",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const email = String(req.body?.email ?? "").trim().toLowerCase();
    const password = String(req.body?.password ?? "").trim();
    const fcmToken = req.body?.fcmToken ? String(req.body.fcmToken).trim() : null;

    if (!email || !password) {
      return sendError(res, "email and password are required", 400);
    }

    const [rows] = await pool.execute(
      `SELECT s.id, s.full_name, s.email, s.password_hash, s.role, s.branch_id, s.is_disabled, s.created_at,
              br.name AS branch_name
       FROM staff_accounts s
       LEFT JOIN branches br ON br.id = s.branch_id
       WHERE s.email = ? LIMIT 1`,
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

    // Save/update FCM token if provided at login
    if (fcmToken !== null) {
      await pool.execute(
        "UPDATE staff_accounts SET fcm_token = ?, fcm_updated_at = NOW() WHERE id = ?",
        [fcmToken, staff.id]
      );
    }

    let sessionToken;
    try {
      sessionToken = signStaffToken(staff.id);
    } catch {
      return sendError(res, "login is not configured (set USER_TOKEN_SECRET or STAFF_API_KEY)", 500);
    }

    sendSuccess(res, {
      ...mapStaff(staff, { fcmToken, token: sessionToken })
    });
  })
);

// Get Currently Logged-in Staff Profile
router.get(
  "/staff/me",
  requireStaffAuth,
  asyncHandler(async (req, res) => {
    const [rows] = await pool.execute(
      `${staffSelect} WHERE s.id = ? LIMIT 1`,
      [req.staffId]
    );

    const staff = rows?.[0];
    if (!staff) {
      return sendError(res, "staff account not found", 404);
    }
    if (Number(staff.is_disabled) === 1) {
      return sendError(res, "staff account is disabled", 403);
    }

    sendSuccess(res, mapStaff(staff, { fcmToken: staff.fcm_token }));
  })
);

// Save / Update / Clear Staff FCM Token
router.put(
  "/staff/fcm-token",
  requireStaffAuth,
  asyncHandler(async (req, res) => {
    const fcmToken = req.body?.fcmToken ? String(req.body.fcmToken).trim() : null;

    await pool.execute(
      "UPDATE staff_accounts SET fcm_token = ?, fcm_updated_at = ? WHERE id = ?",
      [fcmToken, fcmToken ? new Date() : null, req.staffId]
    );

    sendSuccess(res, {
      message: fcmToken ? "FCM token updated successfully" : "FCM token removed successfully",
      fcmToken
    });
  })
);

// ==========================================
// ADMIN / MANAGEMENT ROUTES
// ==========================================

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
      whereClause = "WHERE s.role = ?";
      params.push(role);
    }

    const [countRows] = await pool.execute(
      `SELECT COUNT(*) AS total FROM staff_accounts s ${whereClause}`,
      params
    );
    const total = Number(countRows?.[0]?.total ?? 0);
    const totalPages = Math.max(1, Math.ceil(total / limit));
    const offset = (page - 1) * limit;

    const [itemsRows] = await pool.execute(
      `${staffSelect}
       ${whereClause}
       ORDER BY s.id DESC
       LIMIT ? OFFSET ?`,
      [...params, limit, offset]
    );

    const items = itemsRows.map((item) => mapStaff(item, { hasFcmToken: Boolean(item.fcm_token) }));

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
      return sendError(res, "role must be manager, super_admin, or office_boy", 400);
    }

    const [existsRows] = await pool.execute("SELECT id FROM staff_accounts WHERE email = ? LIMIT 1", [email]);
    if (existsRows.length > 0) {
      return sendError(res, "staff email already exists", 409);
    }

    const resolved = await resolveStaffBranch(role, branchId);
    if (resolved.error) return sendError(res, resolved.error, resolved.status);

    const passwordHash = await bcrypt.hash(password, 12);
    const [result] = await pool.execute(
      "INSERT INTO staff_accounts (full_name, email, password_hash, role, branch_id, is_disabled) VALUES (?, ?, ?, ?, ?, 0)",
      [fullName, email, passwordHash, role, resolved.branchId]
    );

    const [newRows] = await pool.execute(`${staffSelect} WHERE s.id = ? LIMIT 1`, [result.insertId]);
    const created = newRows?.[0];

    sendSuccess(res, mapStaff(created), 201);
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
      return sendError(res, "role must be manager, super_admin, or office_boy", 400);
    }

    const [rows] = await pool.execute("SELECT id FROM staff_accounts WHERE id = ? LIMIT 1", [staffId]);
    if (rows.length === 0) return sendError(res, "staff not found", 404);

    const [dupRows] = await pool.execute("SELECT id FROM staff_accounts WHERE email = ? AND id <> ? LIMIT 1", [email, staffId]);
    if (dupRows.length > 0) {
      return sendError(res, "staff email already exists", 409);
    }

    const resolved = await resolveStaffBranch(role, branchId);
    if (resolved.error) return sendError(res, resolved.error, resolved.status);

    await pool.execute(
      "UPDATE staff_accounts SET full_name = ?, email = ?, role = ?, branch_id = ? WHERE id = ?",
      [fullName, email, role, resolved.branchId, staffId]
    );

    const [updatedRows] = await pool.execute(`${staffSelect} WHERE s.id = ? LIMIT 1`, [staffId]);
    sendSuccess(res, mapStaff(updatedRows?.[0]));
  })
);

router.patch(
  "/staff/:id/password",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const staffId = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(staffId)) return sendError(res, "invalid staff id", 400);

    const password = String(req.body?.password ?? "").trim();
    if (!password || password.length < 6) {
      return sendError(res, "password must be at least 6 characters", 400);
    }

    const [rows] = await pool.execute("SELECT id FROM staff_accounts WHERE id = ? LIMIT 1", [staffId]);
    if (rows.length === 0) return sendError(res, "staff not found", 404);

    const passwordHash = await bcrypt.hash(password, 12);
    await pool.execute("UPDATE staff_accounts SET password_hash = ? WHERE id = ?", [passwordHash, staffId]);

    sendSuccess(res, { id: String(staffId), passwordUpdated: true });
  })
);

router.patch(
  "/staff/:id/toggle-status",
  requireStaffKey,
  asyncHandler(async (req, res) => {
    const staffId = Number.parseInt(req.params.id, 10);
    if (Number.isNaN(staffId)) return sendError(res, "invalid staff id", 400);

    const [rows] = await pool.execute(`${staffSelect} WHERE s.id = ? LIMIT 1`, [staffId]);
    const staff = rows?.[0];
    if (!staff) return sendError(res, "staff not found", 404);

    const nextDisabled = Number(staff.is_disabled) === 1 ? 0 : 1;
    await pool.execute("UPDATE staff_accounts SET is_disabled = ? WHERE id = ?", [nextDisabled, staffId]);

    sendSuccess(res, mapStaff(staff, { disabled: nextDisabled === 1 }));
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
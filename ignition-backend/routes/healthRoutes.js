import { Router } from "express";
import { sendSuccess } from "../utils/response.js";
import { asyncHandler } from "../middleware/asyncHandler.js";
import { testDbConnection } from "../config/database.js";

const router = Router();

router.get("/health", asyncHandler(async (_req, res) => {
  let database = "not_configured";

  if (process.env.DB_HOST && process.env.DB_USER && process.env.DB_NAME) {
    await testDbConnection();
    database = "connected";
  }

  sendSuccess(res, { status: "ok", database, statusCode: 200 });
}));

export default router;

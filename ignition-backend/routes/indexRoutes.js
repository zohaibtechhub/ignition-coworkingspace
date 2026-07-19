import { Router } from "express";
import { sendSuccess } from "../utils/response.js";

const router = Router();

router.get("/", (_req, res) => {
  sendSuccess(res, { message: "Ignition backend is running" });
});

export default router;

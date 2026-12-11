import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import indexRoutes from "./routes/indexRoutes.js";
import healthRoutes from "./routes/healthRoutes.js";
import staffRoutes from "./routes/staffRoutes.js";
import userRoutes from "./routes/userRoutes.js";
import branchRoutes from "./routes/branchRoutes.js";
import systemSettingsRoutes from "./routes/systemSettingsRoutes.js";
import bookingRoutes from "./routes/bookingRoutes.js";
import passwordResetRoutes from "./routes/passwordResetRoutes.js";
import { notFound } from "./middleware/notFound.js";
import { errorHandler } from "./middleware/errorHandler.js";
import { startBookingNotificationScheduler } from "./jobs/bookingNotifications.js";

dotenv.config();

const app = express();
const PORT = process.env.PORT || 4000;

app.use(cors());
app.use(express.json());

app.use("/", indexRoutes);
app.use("/api", healthRoutes);
app.use("/api", staffRoutes);
app.use("/api", userRoutes);
app.use("/api", passwordResetRoutes);
app.use("/api", branchRoutes);
app.use("/api", systemSettingsRoutes);
app.use("/api", bookingRoutes);

app.use(notFound);
app.use(errorHandler);

app.listen(PORT, () => {
  console.log(`Ignition backend running on http://localhost:${PORT}`);
  startBookingNotificationScheduler();
});

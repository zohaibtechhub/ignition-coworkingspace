import dotenv from "dotenv";
import nodemailer from "nodemailer";

dotenv.config();

const to = process.argv[2] || "khanzohaib3231@gmail.com";
const host = process.env.SMTP_HOST;
const user = process.env.SMTP_USER;
const pass = process.env.SMTP_PASS;
const from = process.env.SMTP_FROM || user;
const port = Number.parseInt(String(process.env.SMTP_PORT || "587"), 10);
const secure =
  String(process.env.SMTP_SECURE || "").toLowerCase() === "true" || port === 465;

if (!host || !user || !pass || !from) {
  console.error("Missing SMTP_HOST / SMTP_USER / SMTP_PASS / SMTP_FROM in .env");
  process.exit(1);
}

const transporter = nodemailer.createTransport({
  host,
  port: Number.isNaN(port) ? 587 : port,
  secure,
  auth: { user, pass },
});

const info = await transporter.sendMail({
  from,
  to,
  subject: "Ignition SMTP test",
  text: "This is a test email from the Ignition backend. SMTP is working.",
});

console.log("SENT", info.messageId);
console.log(info.response);

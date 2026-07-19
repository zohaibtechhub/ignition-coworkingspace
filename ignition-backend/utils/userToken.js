import crypto from "crypto";

/** Prefer USER_TOKEN_SECRET in production; falls back to STAFF_API_KEY for dev. */
export const getUserTokenSecret = () =>
  String(process.env.USER_TOKEN_SECRET ?? process.env.STAFF_API_KEY ?? "").trim();

/**
 * @param {number|string} userId
 * @returns {string}
 */
export function signUserToken(userId) {
  const secret = getUserTokenSecret();
  if (!secret) {
    throw new Error("USER_TOKEN_SECRET or STAFF_API_KEY must be set for user login");
  }
  const exp = Math.floor(Date.now() / 1000) + 7 * 24 * 60 * 60;
  const payload = { sub: String(userId), typ: "user", exp };
  const body = Buffer.from(JSON.stringify(payload), "utf8").toString("base64url");
  const sig = crypto.createHmac("sha256", secret).update(body).digest("base64url");
  return `${body}.${sig}`;
}

/**
 * @param {import("express").Request} req
 * @returns {{ userId: number } | null}
 */
export function verifyUserBearer(req) {
  const secret = getUserTokenSecret();
  if (!secret) return null;

  const h = String(req.headers.authorization ?? "").trim();
  const m = /^Bearer\s+(.+)$/i.exec(h);
  if (!m) return null;

  const token = m[1].trim();
  const parts = token.split(".");
  if (parts.length !== 2) return null;

  const [bodyB64, sigB64] = parts;
  const expected = crypto.createHmac("sha256", secret).update(bodyB64).digest("base64url");
  if (expected !== sigB64) return null;

  try {
    const payload = JSON.parse(Buffer.from(bodyB64, "base64url").toString("utf8"));
    if (payload.typ !== "user" || payload.sub == null) return null;
    if (typeof payload.exp !== "number" || payload.exp < Math.floor(Date.now() / 1000)) return null;
    const userId = Number.parseInt(String(payload.sub), 10);
    if (Number.isNaN(userId)) return null;
    return { userId };
  } catch {
    return null;
  }
}

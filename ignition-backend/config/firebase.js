import { initializeApp, cert } from "firebase-admin/app";
import serviceAccount from "./notification_key.json" with { type: "json" };

const app = initializeApp({
  credential: cert(serviceAccount),
});

export default app;
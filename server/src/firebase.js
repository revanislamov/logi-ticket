const { cert, getApps, initializeApp } = require("firebase-admin/app");
const { ApiError } = require("./errors");

/** Emulyatorda açarsız, Vercel-də FIREBASE_SERVICE_ACCOUNT (JSON) ilə işləyir. */
function ensureApp() {
  if (getApps().length > 0) return;
  if (process.env.FIRESTORE_EMULATOR_HOST) {
    initializeApp({ projectId: process.env.GCLOUD_PROJECT || "demo-logi-ticket" });
    return;
  }
  const raw = process.env.FIREBASE_SERVICE_ACCOUNT;
  if (!raw) throw new ApiError(503, "not-configured");
  initializeApp({ credential: cert(JSON.parse(raw)) });
}

module.exports = { ensureApp };

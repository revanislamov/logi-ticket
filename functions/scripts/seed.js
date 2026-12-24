// Emulyatorda müdir hesabını və hər rol üçün bir test işçisini yaradır.
// Müdir birbaşa yazılır, işçilər isə tətbiqdəki kimi createUser funksiyası ilə.
const PROJECT = "demo-logi-ticket";
process.env.FIREBASE_AUTH_EMULATOR_HOST = "127.0.0.1:9099";
process.env.FIRESTORE_EMULATOR_HOST = "127.0.0.1:8080";

const { initializeApp } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");
const { FieldValue, getFirestore } = require("firebase-admin/firestore");

const { ADMIN_EMAIL, ADMIN_PASSWORD, TEST_USER_PASSWORD } = process.env;
if (!ADMIN_EMAIL || !ADMIN_PASSWORD || !TEST_USER_PASSWORD) {
  console.error(".env.local natamamdır: ADMIN_EMAIL, ADMIN_PASSWORD, TEST_USER_PASSWORD");
  process.exit(1);
}

const staff = [
  { name: "Elvin Məmmədov", email: "itlead@logi.az", role: "itLead" },
  { name: "Rəşad Quliyev", email: "bastexnik@logi.az", role: "techLead" },
  { name: "Günel Əliyeva", email: "it@logi.az", role: "it" },
  { name: "Orxan Hüseynov", email: "texnik@logi.az", role: "technician" },
  { name: "Nigar Şükürova", email: "satis@logi.az", role: "sales" },
];

async function post(url, body, token) {
  const res = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json", ...(token && { Authorization: `Bearer ${token}` }) },
    body: JSON.stringify(body),
  });
  return res.json();
}

async function main() {
  initializeApp({ projectId: PROJECT });
  const auth = getAuth();
  const account = { email: ADMIN_EMAIL, password: ADMIN_PASSWORD, displayName: "Müdir", disabled: false };
  const existing = await auth.getUserByEmail(ADMIN_EMAIL).catch(() => null);
  const admin = existing ? await auth.updateUser(existing.uid, account) : await auth.createUser(account);
  const now = FieldValue.serverTimestamp();
  await getFirestore().doc(`users/${admin.uid}`).set({
    name: "Müdir", email: ADMIN_EMAIL, role: "director", active: true,
    createdAt: now, updatedAt: now, createdBy: null,
  });
  console.log(`müdir      ${ADMIN_EMAIL}`);

  const { idToken } = await post(
    "http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo",
    { email: ADMIN_EMAIL, password: ADMIN_PASSWORD, returnSecureToken: true },
  );
  for (const person of staff) {
    const { error } = await post(
      `http://127.0.0.1:5001/${PROJECT}/europe-west3/createUser`,
      { data: { ...person, password: TEST_USER_PASSWORD } },
      idToken,
    );
    if (error && error.status !== "ALREADY_EXISTS") throw new Error(`${person.email}: ${error.message}`);
    console.log(`${person.role.padEnd(10)} ${person.email}${error ? " (var idi)" : ""}`);
  }
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});

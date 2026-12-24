const { getAuth } = require("firebase-admin/auth");
const { FieldValue, getFirestore } = require("firebase-admin/firestore");
const { HttpsError, onCall } = require("firebase-functions/v2/https");
const logger = require("firebase-functions/logger");

const ROLES = ["director", "itLead", "techLead", "it", "technician", "sales"];
const EMAIL = /^[a-z0-9._%+-]+@[a-z0-9-]+(\.[a-z0-9-]+)*\.[a-z]{2,}$/;

const users = () => getFirestore().collection("users");
const invalid = (field) => new HttpsError("invalid-argument", field, { field });

function parse(data, allowed) {
  if (data === null || typeof data !== "object" || Array.isArray(data)) throw invalid("data");
  for (const key of Object.keys(data)) if (!allowed.includes(key)) throw invalid(key);
  const out = {};
  if ("uid" in data) {
    if (typeof data.uid !== "string" || !/^[A-Za-z0-9_-]{1,128}$/.test(data.uid)) throw invalid("uid");
    out.uid = data.uid;
  }
  if ("name" in data) {
    const name = typeof data.name === "string" ? data.name.trim() : "";
    if (name.length < 2 || name.length > 80) throw invalid("name");
    out.name = name;
  }
  if ("email" in data) {
    const email = typeof data.email === "string" ? data.email.trim().toLowerCase() : "";
    if (email.length > 254 || !EMAIL.test(email)) throw invalid("email");
    out.email = email;
  }
  if ("password" in data) {
    if (typeof data.password !== "string" || data.password.length < 8 || data.password.length > 128) {
      throw invalid("password");
    }
    out.password = data.password;
  }
  if ("role" in data) {
    if (!ROLES.includes(data.role)) throw invalid("role");
    out.role = data.role;
  }
  if ("active" in data) {
    if (typeof data.active !== "boolean") throw invalid("active");
    out.active = data.active;
  }
  return out;
}

function requireFields(input, fields) {
  for (const field of fields) if (!(field in input)) throw invalid(field);
}

const isActiveDirector = (snap) => snap.get("active") === true && snap.get("role") === "director";

async function requireDirector(request) {
  if (!request.auth) throw new HttpsError("unauthenticated", "sign-in-required");
  const snap = await users().doc(request.auth.uid).get();
  if (!isActiveDirector(snap)) throw new HttpsError("permission-denied", "director-only");
  return request.auth.uid;
}

/** Müdir yeni işçi hesabı açır. */
exports.createUser = onCall(async (request) => {
  const caller = await requireDirector(request);
  const input = parse(request.data, ["name", "email", "password", "role"]);
  requireFields(input, ["name", "email", "password", "role"]);

  let account;
  try {
    account = await getAuth().createUser({
      email: input.email,
      password: input.password,
      displayName: input.name,
    });
  } catch (error) {
    if (error.code === "auth/email-already-exists") throw new HttpsError("already-exists", "email");
    if (error.code === "auth/invalid-password") throw invalid("password");
    if (error.code === "auth/invalid-email") throw invalid("email");
    throw error;
  }

  try {
    const now = FieldValue.serverTimestamp();
    await users().doc(account.uid).create({
      name: input.name,
      email: input.email,
      role: input.role,
      active: true,
      createdAt: now,
      updatedAt: now,
      createdBy: caller,
    });
  } catch (error) {
    // Profilsiz hesab qalmasın.
    await getAuth().deleteUser(account.uid);
    throw error;
  }
  logger.info("user created", { uid: account.uid, role: input.role, by: caller });
  return { uid: account.uid };
});

/** Müdir işçinin adını, rolunu dəyişir, hesabını bağlayır və ya açır. */
exports.updateUser = onCall(async (request) => {
  const caller = await requireDirector(request);
  const { uid, ...changes } = parse(request.data, ["uid", "name", "role", "active"]);
  if (!uid) throw invalid("uid");
  if (Object.keys(changes).length === 0) throw invalid("data");

  // Ən azı bir aktiv müdir həmişə qalmalıdır.
  if (uid === caller && (changes.active === false || (changes.role && changes.role !== "director"))) {
    throw new HttpsError("failed-precondition", "self-lockout");
  }

  await getFirestore().runTransaction(async (tx) => {
    const [me, target] = await tx.getAll(users().doc(caller), users().doc(uid));
    // İki müdir eyni anda bir-birini bağlaya bilməsin.
    if (!isActiveDirector(me)) throw new HttpsError("permission-denied", "director-only");
    if (!target.exists) throw new HttpsError("not-found", "user");
    tx.update(target.ref, { ...changes, updatedAt: FieldValue.serverTimestamp() });
  });

  const account = {};
  if ("name" in changes) account.displayName = changes.name;
  if ("active" in changes) account.disabled = !changes.active;
  if (Object.keys(account).length > 0) await getAuth().updateUser(uid, account);
  if (changes.active === false) await getAuth().revokeRefreshTokens(uid);
  logger.info("user updated", { uid, fields: Object.keys(changes), by: caller });
  return { uid };
});

/** Müdir işçiyə yeni parol verir. Köhnə sessiyalar bağlanır. */
exports.setUserPassword = onCall(async (request) => {
  const caller = await requireDirector(request);
  const input = parse(request.data, ["uid", "password"]);
  requireFields(input, ["uid", "password"]);
  if (!(await users().doc(input.uid).get()).exists) throw new HttpsError("not-found", "user");
  await getAuth().updateUser(input.uid, { password: input.password });
  await getAuth().revokeRefreshTokens(input.uid);
  logger.info("password reset", { uid: input.uid, by: caller });
  return { uid: input.uid };
});

const { getAuth } = require("firebase-admin/auth");
const { FieldValue } = require("firebase-admin/firestore");
const { ApiError, invalid, missing } = require("./errors");
const { db, userRef, companyManager, member } = require("./context");
const { refreshViewers } = require("./visibility");
const { deviceId } = require("./notify");
const v = require("./validate");

const LOGIN = /^[a-z0-9]+(?:[._-][a-z0-9]+)*$/;

/**
 * Firebase Auth e-poçt istəyir, istifadəçi isə yalnız ad yazır.
 * ".invalid" heç kimin ala bilmədiyi domendir: parol bərpası məktubu heç yerə getmir.
 */
const EMAIL_DOMAIN = "areaticket.invalid";
const loginEmail = (username) => `${username}@${EMAIL_DOMAIN}`;

function login(data, key = "username", max = 30) {
  const value = v.text(data, key, { min: 2, max }).toLowerCase();
  if (!LOGIN.test(value)) throw invalid(key);
  return value;
}

/** Hesab + profil. Profil yazılmasa, hesab geri silinir. */
async function openAccount({ username, name, password, write }) {
  let account;
  try {
    account = await getAuth().createUser({ email: loginEmail(username), password, displayName: name });
  } catch (error) {
    if (error.code === "auth/email-already-exists") throw new ApiError(409, "taken", "username");
    if (error.code === "auth/invalid-password") throw invalid("password");
    throw error;
  }
  try {
    await write(account.uid);
  } catch (error) {
    await getAuth().deleteUser(account.uid);
    throw error;
  }
  return account.uid;
}

/** Rolun səviyyəsi və icazəsi işçi sənədinə köçürülür: qaydalar bir sənəd oxuyur. */
function access(company, { roleId, groupId, createOverride }) {
  const role = v.own(company.roles, roleId);
  if (!role) throw invalid("roleId");
  if (groupId !== null && !v.own(company.groups, groupId)) throw invalid("groupId");
  return {
    roleId,
    level: role.level,
    groupId,
    createOverride,
    canCreate: role.level === "manager" || (createOverride ?? role.canCreate),
  };
}

const USER_FIELDS = ["companyId", "name", "roleId", "groupId", "createOverride"];

async function createUser(uid, data) {
  v.body(data, [...USER_FIELDS, "username", "password"]);
  const actor = await companyManager(uid, data);
  const name = v.text(data, "name", { min: 2, max: 80 });
  const username = `${login(data)}.${actor.company.code}`;
  const password = v.password(data);
  const rights = access(actor.company, {
    roleId: v.id(data, "roleId"),
    groupId: v.optionalId(data, "groupId"),
    createOverride: v.optionalBool(data, "createOverride"),
  });
  const now = FieldValue.serverTimestamp();
  const created = await openAccount({
    username, name, password,
    write: (id) => userRef(id).create({
      companyId: actor.companyId, name, username, ...rights,
      active: true, createdAt: now, updatedAt: now, createdBy: uid,
    }),
  });
  await refreshViewers(actor.companyId);
  return { uid: created, username };
}

async function updateUser(uid, data) {
  v.body(data, [...USER_FIELDS, "uid", "active"]);
  const actor = await companyManager(uid, data);
  const target = v.id(data, "uid");
  const name = v.text(data, "name", { min: 2, max: 80 });
  const active = v.bool(data, "active");
  const rights = access(actor.company, {
    roleId: v.id(data, "roleId"),
    groupId: v.optionalId(data, "groupId"),
    createOverride: v.optionalBool(data, "createOverride"),
  });

  await db().runTransaction(async (tx) => {
    const snap = await tx.get(userRef(target));
    if (!snap.exists || snap.get("companyId") !== actor.companyId) throw missing("user");
    const wasManager = snap.get("level") === "manager" && snap.get("active");
    if (wasManager && (!active || rights.level !== "manager")) {
      // Şirkət rəhbərsiz qalmasın. Oxu tranzaksiyadadır, paralel dəyişiklik toqquşur.
      const managers = await tx.get(db().collection("users")
        .where("companyId", "==", actor.companyId)
        .where("level", "==", "manager").where("active", "==", true));
      if (managers.size < 2) throw new ApiError(409, "last-manager");
    }
    tx.update(snap.ref, { name, active, ...rights, updatedAt: FieldValue.serverTimestamp() });
  });

  await getAuth().updateUser(target, { displayName: name, disabled: !active });
  if (!active) await getAuth().revokeRefreshTokens(target);
  await refreshViewers(actor.companyId);
  return {};
}

async function setPassword(uid, data) {
  v.body(data, ["companyId", "uid", "password"]);
  const actor = await companyManager(uid, data);
  const target = v.id(data, "uid");
  const password = v.password(data);
  const snap = await userRef(target).get();
  if (!snap.exists || snap.get("companyId") !== actor.companyId) throw missing("user");
  await getAuth().updateUser(target, { password });
  await getAuth().revokeRefreshTokens(target);
  await snap.ref.update({ resetAskedAt: FieldValue.delete() });
  return {};
}

/**
 * "Parolu unutdum": girişsiz çağırılır, parola toxunmur, yalnız sorğu qoyur.
 * Rəhbərin sorğusunu platforma admini, işçininkini şirkətinin rəhbəri görür.
 * Cavab həmişə eynidir ki, kənar adam hansı hesabın olduğunu öyrənməsin.
 */
async function requestPasswordReset(_, data) {
  v.body(data, ["username"]);
  // Tam giriş adı: ad, nöqtə və şirkətin kodu.
  const username = login(data, "username", 47);
  const { docs: [user] } = await db().collection("users")
    .where("username", "==", username).limit(1).get();
  if (user?.get("active") && !user.get("resetAskedAt")) {
    await user.ref.update({ resetAskedAt: FieldValue.serverTimestamp() });
  }
  return {};
}
requestPasswordReset.open = true;

/** Parolu dəyişmədən sorğunu bağlamaq: işçi parolu xatırlayıb və ya sorğu saxtadır. */
async function dismissReset(uid, data) {
  v.body(data, ["companyId", "uid"]);
  const actor = await companyManager(uid, data);
  const snap = await userRef(v.id(data, "uid")).get();
  if (!snap.exists || snap.get("companyId") !== actor.companyId) throw missing("user");
  await snap.ref.update({ resetAskedAt: FieldValue.delete() });
  return {};
}

async function registerDevice(uid, data) {
  v.body(data, ["token", "lang"]);
  await member(uid);
  const token = v.text(data, "token", { min: 20, max: 4096 });
  const lang = v.oneOf(data, "lang", ["az", "ru", "en"]);
  // Eyni telefonda başqa işçi girəndə köhnə işçiyə bildiriş getməsin.
  const id = deviceId(token);
  const old = await db().collectionGroup("devices").where("token", "==", token).get();
  const batch = db().batch();
  for (const doc of old.docs) if (doc.ref.parent.parent.id !== uid) batch.delete(doc.ref);
  batch.set(userRef(uid).collection("devices").doc(id), {
    token, lang, at: FieldValue.serverTimestamp(),
  });
  await batch.commit();
  return {};
}

async function removeDevice(uid, data) {
  v.body(data, ["token"]);
  const token = v.text(data, "token", { min: 20, max: 4096 });
  await userRef(uid).collection("devices").doc(deviceId(token)).delete();
  return {};
}

module.exports = {
  createUser, updateUser, setPassword, requestPasswordReset, dismissReset,
  registerDevice, removeDevice,
  openAccount, access, login, loginEmail,
};

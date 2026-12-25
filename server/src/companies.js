const { randomUUID } = require("node:crypto");
const { FieldValue } = require("firebase-admin/firestore");
const { ApiError, invalid } = require("./errors");
const { db, companyRef, userRef, companyManager, platformAdmin } = require("./context");
const { openAccount, login } = require("./accounts");
const { refreshViewers } = require("./visibility");
const v = require("./validate");

const LEVELS = ["manager", "lead", "worker", "sales"];
const CODE = /^[a-z0-9]{2,16}$/;

/** Yeni şirkətin başlanğıc rolları. Şirkət adlarını sonra özü dəyişir. */
const DEFAULT_ROLES = {
  manager: { name: "Rəhbər", level: "manager", canCreate: true },
  lead: { name: "Qrup başçısı", level: "lead", canCreate: true },
  worker: { name: "İşçi", level: "worker", canCreate: false },
  sales: { name: "Satış", level: "sales", canCreate: true },
};

async function createCompany(uid, data) {
  v.body(data, ["name", "code", "managerName", "username", "password"]);
  await platformAdmin(uid);
  const name = v.text(data, "name", { min: 2, max: 80 });
  const code = v.text(data, "code", { min: 2, max: 16 }).toLowerCase();
  if (!CODE.test(code)) throw invalid("code");
  const managerName = v.text(data, "managerName", { min: 2, max: 80 });
  const username = `${login(data)}.${code}`;
  const password = v.password(data);

  // Şirkətin ID-si kodudur: kod tək qalır və sonra dəyişmir.
  const now = FieldValue.serverTimestamp();
  const manager = await openAccount({
    username, name: managerName, password,
    write: async (id) => {
      const batch = db().batch();
      batch.create(companyRef(code), {
        name, code, active: true, roles: DEFAULT_ROLES, groups: {}, jobTypes: {},
        createdAt: now, updatedAt: now,
      });
      batch.create(companyRef(code).collection("chats").doc("general"), {
        kind: "general", members: [], taskId: null, lastText: "", lastBy: "", lastAt: now,
      });
      batch.create(userRef(id), {
        companyId: code, name: managerName, username, roleId: "manager", level: "manager",
        groupId: null, createOverride: null, canCreate: true, active: true,
        createdAt: now, updatedAt: now, createdBy: uid,
      });
      try {
        await batch.commit();
      } catch (error) {
        if (error.code === 6) throw new ApiError(409, "taken", "code");
        throw error;
      }
    },
  });
  return { companyId: code, uid: manager, username };
}

/** Şirkəti dayandırmaq və açmaq yalnız platforma adminindədir. */
async function setCompanyActive(uid, data) {
  v.body(data, ["companyId", "active"]);
  await platformAdmin(uid);
  const actor = await companyManager(uid, data);
  await companyRef(actor.companyId).update({
    active: v.bool(data, "active"), updatedAt: FieldValue.serverTimestamp(),
  });
  return {};
}

function parseItems(data, key, max, parse) {
  const list = data[key];
  if (!Array.isArray(list) || list.length > max) throw invalid(key);
  const out = {};
  for (const item of list) {
    if (item === null || typeof item !== "object") throw invalid(key);
    const id = v.has(item, "id") ? v.id(item, "id") : randomUUID().slice(0, 8);
    if (Object.hasOwn(out, id) || id === "__proto__") throw invalid(key);
    out[id] = parse(item);
  }
  return out;
}

const named = (item) => ({ name: v.text(item, "name", { min: 1, max: 60 }) });

/** Ad, iş növləri, rollar və qruplar birlikdə saxlanır. */
async function saveCompany(uid, data) {
  v.body(data, ["companyId", "name", "roles", "groups", "jobTypes"]);
  const { companyId } = await companyManager(uid, data);
  const name = v.text(data, "name", { min: 2, max: 80 });
  const roles = parseItems(data, "roles", 30, (item) => {
    const level = v.oneOf(item, "level", LEVELS);
    return { ...named(item), level, canCreate: level === "manager" || v.bool(item, "canCreate") };
  });
  const groups = parseItems(data, "groups", 50, named);
  const jobTypes = parseItems(data, "jobTypes", 100, named);

  await db().runTransaction(async (tx) => {
    const people = await tx.get(db().collection("users").where("companyId", "==", companyId));
    const users = people.docs.map((doc) => ({ ref: doc.ref, ...doc.data() }));
    // İstifadə olunan rol və qrup silinmir, yoxsa işçi icazəsiz qalar.
    if (users.some((u) => !roles[u.roleId])) throw new ApiError(409, "in-use", "roles");
    if (users.some((u) => u.groupId && !groups[u.groupId])) throw new ApiError(409, "in-use", "groups");
    if (!users.some((u) => u.active && roles[u.roleId].level === "manager")) {
      throw new ApiError(409, "last-manager");
    }
    tx.update(companyRef(companyId), {
      name, roles, groups, jobTypes, updatedAt: FieldValue.serverTimestamp(),
    });
    for (const u of users) {
      const { level, canCreate: byRole } = roles[u.roleId];
      const canCreate = level === "manager" || (u.createOverride ?? byRole);
      if (u.level !== level || u.canCreate !== canCreate) tx.update(u.ref, { level, canCreate });
    }
  });
  await refreshViewers(companyId);
  return {};
}

/** `logo` yerləşdirilmiş kvadrat, `source` sonra yenidən yerləşdirmək üçün seçilən şəklin özü. */
async function saveLogo(uid, data) {
  v.body(data, ["companyId", "logo", "source"]);
  const { companyId } = await companyManager(uid, data);
  const assets = companyRef(companyId).collection("assets");
  const at = FieldValue.serverTimestamp();
  const batch = db().batch();
  if (v.has(data, "logo")) {
    batch.set(assets.doc("logo"), { data: v.image(data.logo, "logo", v.MAX_LOGO), at });
  } else batch.delete(assets.doc("logo"));
  if (v.has(data, "logo") && v.has(data, "source")) {
    batch.set(assets.doc("logoSource"), { data: v.image(data.source, "logo", v.MAX_PHOTO), at });
  } else batch.delete(assets.doc("logoSource"));
  await batch.commit();
  return {};
}

module.exports = {
  createCompany, setCompanyActive, saveCompany, saveLogo, DEFAULT_ROLES,
};

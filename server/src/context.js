const { getAuth } = require("firebase-admin/auth");
const { getFirestore } = require("firebase-admin/firestore");
const { ApiError, denied, missing } = require("./errors");
const v = require("./validate");

const db = () => getFirestore();
const companyRef = (cid) => db().collection("companies").doc(cid);
const userRef = (uid) => db().collection("users").doc(uid);

async function identify(token) {
  if (!token) throw new ApiError(401, "sign-in");
  try {
    return (await getAuth().verifyIdToken(token)).uid;
  } catch (error) {
    if (/^auth\/(id-token|argument-error|invalid|user-disabled)/.test(error.code || "")) {
      throw new ApiError(401, "sign-in");
    }
    throw error;
  }
}

/**
 * Şirkət işçisi. Rol və aktivlik hər sorğuda bazadan oxunur, tokendən yox:
 * hesabın və ya şirkətin bağlanması dərhal işləyir.
 */
async function member(uid) {
  const snap = await userRef(uid).get();
  if (!snap.exists || snap.get("active") !== true) throw denied();
  const user = { uid, ...snap.data() };
  const company = await companyRef(user.companyId).get();
  if (!company.exists || company.get("active") !== true) throw denied();
  return { uid, user, companyId: user.companyId, company: company.data(), isAdmin: false };
}

async function isPlatformAdmin(uid) {
  return (await db().collection("admins").doc(uid).get()).exists;
}

async function platformAdmin(uid) {
  if (!(await isPlatformAdmin(uid))) throw denied();
  return { uid, isAdmin: true };
}

/**
 * Şirkəti idarə edən: ya şirkətin öz rəhbəri, ya platforma admini.
 * Rəhbər başqa şirkətin adını göndərsə belə, yalnız öz şirkətində işləyir.
 */
async function companyManager(uid, data) {
  if (v.has(data, "companyId") && (await isPlatformAdmin(uid))) {
    const companyId = v.id(data, "companyId");
    const company = await companyRef(companyId).get();
    if (!company.exists) throw missing("company");
    return { uid, companyId, company: company.data(), isAdmin: true };
  }
  const actor = await member(uid);
  if (actor.user.level !== "manager") throw denied();
  if (v.has(data, "companyId") && data.companyId !== actor.companyId) throw denied();
  return actor;
}

module.exports = { db, companyRef, userRef, identify, member, platformAdmin, companyManager };

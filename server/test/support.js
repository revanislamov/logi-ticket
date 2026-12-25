process.env.GCLOUD_PROJECT ||= "demo-logi-test";
process.env.FIREBASE_AUTH_EMULATOR_HOST ||= "127.0.0.1:9099";
process.env.FIRESTORE_EMULATOR_HOST ||= "127.0.0.1:8080";

const http = require("node:http");
const { getAuth } = require("firebase-admin/auth");
const { getFirestore } = require("firebase-admin/firestore");
const { adminActions, appActions } = require("../src/actions");
const { ensureApp } = require("../src/firebase");
const { createHandler } = require("../src/handler");

ensureApp();
const PASSWORD = "sinaq-parol-1";
// 1x1 PNG
const PNG = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==";

async function token(username) {
  const res = await fetch(
    `http://${process.env.FIREBASE_AUTH_EMULATOR_HOST}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo`,
    {
      method: "POST", headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        email: `${username}@areaticket.invalid`, password: PASSWORD, returnSecureToken: true,
      }),
    },
  );
  return (await res.json()).idToken;
}

/** Real HTTP üzərindən: marşrut, gövdə və token yoxlaması da sınanır. */
async function startApi() {
  const servers = {};
  for (const [name, actions] of Object.entries({ app: appActions, admin: adminActions })) {
    servers[name] = http.createServer(createHandler(actions));
    await new Promise((resolve) => servers[name].listen(0, "127.0.0.1", resolve));
  }
  const call = async (surface, idToken, action, data = {}) => {
    const res = await fetch(`http://127.0.0.1:${servers[surface].address().port}/api/${action}`, {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${idToken}` },
      body: JSON.stringify(data),
    });
    return { status: res.status, ...(await res.json()) };
  };
  return { call, stop: () => Object.values(servers).forEach((s) => s.close()) };
}

async function makeAdmin(username) {
  const { uid } = await getAuth().createUser({
    email: `${username}@areaticket.invalid`, password: PASSWORD,
  });
  await getFirestore().doc(`admins/${uid}`).set({ name: username });
  return token(username);
}

module.exports = { PASSWORD, PNG, token, startApi, makeAdmin, db: getFirestore(), auth: getAuth() };

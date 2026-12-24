// Emulyatorda real sorğularla: qaydalar, funksiyalar, rollar.
const assert = require("node:assert/strict");
const { readFileSync } = require("node:fs");
const { after, before, test } = require("node:test");
const { assertFails, assertSucceeds, initializeTestEnvironment } = require("@firebase/rules-unit-testing");
const { collection, deleteDoc, doc, getDoc, getDocs, setDoc, updateDoc } = require("firebase/firestore");

const PROJECT = process.env.GCLOUD_PROJECT;
const PASSWORD = "Sinaq-2026";
const ROLES = ["itLead", "techLead", "it", "technician", "sales"];
let env;
let director;
const staff = {};

const authUrl = (m) => `http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:${m}?key=demo`;
async function post(url, body, token) {
  const headers = { "Content-Type": "application/json" };
  if (token) headers.Authorization = `Bearer ${token}`;
  return (await fetch(url, { method: "POST", headers, body: JSON.stringify(body) })).json();
}
const signIn = (email, password = PASSWORD) =>
  post(authUrl("signInWithPassword"), { email, password, returnSecureToken: true });
const call = (name, data, token) =>
  post(`http://127.0.0.1:5001/${PROJECT}/europe-west3/${name}`, { data }, token);
const db = (uid) => env.authenticatedContext(uid).firestore();
const failsWith = (res, status, message) => {
  assert.equal(res.error?.status, status, JSON.stringify(res));
  if (message) assert.equal(res.error.message, message);
};

before(async () => {
  assert.match(PROJECT, /^demo-/, "yalnız demo layihəsində işləyir");
  env = await initializeTestEnvironment({
    projectId: PROJECT,
    firestore: { host: "127.0.0.1", port: 8080, rules: readFileSync(`${__dirname}/../../firebase/firestore.rules`, "utf8") },
  });
  const account = await post(authUrl("signUp"), { email: "mudir@test.az", password: PASSWORD, returnSecureToken: true });
  director = { uid: account.localId, token: account.idToken };
  await env.withSecurityRulesDisabled((c) =>
    setDoc(doc(c.firestore(), "users", director.uid), {
      name: "Müdir", email: "mudir@test.az", role: "director", active: true,
    }));
  for (const role of ROLES) {
    const email = `${role.toLowerCase()}@test.az`;
    const res = await call("createUser", { name: `İşçi ${role}`, email, password: PASSWORD, role }, director.token);
    assert.ok(res.result?.uid, JSON.stringify(res));
    const session = await signIn(email);
    staff[role] = { uid: res.result.uid, token: session.idToken, email };
  }
});
after(() => env.cleanup());

test("müdirin açdığı hər hesab giriş edir və düzgün rolla yazılır", async () => {
  for (const role of ROLES) {
    assert.ok(staff[role].token, role);
    const snap = await getDoc(doc(db(director.uid), "users", staff[role].uid));
    assert.equal(snap.data().role, role);
    assert.equal(snap.data().active, true);
    assert.equal(snap.data().createdBy, director.uid);
    assert.ok(!("password" in snap.data()));
  }
});

test("müdirdən başqa heç kim hesab açmır, dəyişmir, parol vermir", async () => {
  const fresh = { name: "Yad Adam", email: "yad@test.az", password: PASSWORD, role: "director" };
  for (const role of ROLES) {
    const { uid, token } = staff[role];
    failsWith(await call("createUser", fresh, token), "PERMISSION_DENIED");
    failsWith(await call("updateUser", { uid, role: "director" }, token), "PERMISSION_DENIED");
    failsWith(await call("setUserPassword", { uid: director.uid, password: "Ogurlanmis1" }, token), "PERMISSION_DENIED");
  }
  failsWith(await call("createUser", fresh), "UNAUTHENTICATED");
  assert.ok((await signIn("yad@test.az")).error);
});

test("özü qeydiyyatdan keçən yad adam heç nə görmür və heç nə edə bilmir", async () => {
  const stranger = await post(authUrl("signUp"), { email: "kenar@test.az", password: PASSWORD, returnSecureToken: true });
  failsWith(await call("createUser", { name: "Aa", email: "x@test.az", password: PASSWORD, role: "it" }, stranger.idToken), "PERMISSION_DENIED");
  const d = db(stranger.localId);
  await assertFails(getDocs(collection(d, "users")));
  await assertFails(getDoc(doc(d, "users", director.uid)));
  await assertFails(setDoc(doc(d, "users", stranger.localId), { name: "X", role: "director", active: true }));
});

test("qaydalar: işçi yalnız özünü, müdir hamını oxuyur, heç kim birbaşa yazmır", async () => {
  const anon = env.unauthenticatedContext().firestore();
  await assertFails(getDoc(doc(anon, "users", director.uid)));
  await assertFails(getDocs(collection(anon, "users")));
  for (const role of ROLES) {
    const { uid } = staff[role];
    const d = db(uid);
    await assertSucceeds(getDoc(doc(d, "users", uid)));
    await assertFails(getDoc(doc(d, "users", director.uid)));
    await assertFails(getDocs(collection(d, "users")));
    await assertFails(updateDoc(doc(d, "users", uid), { role: "director" }));
    await assertFails(deleteDoc(doc(d, "users", uid)));
  }
  const d = db(director.uid);
  assert.ok((await assertSucceeds(getDocs(collection(d, "users")))).size >= 6);
  await assertFails(updateDoc(doc(d, "users", staff.it.uid), { role: "sales" }));
  await assertFails(setDoc(doc(d, "basqa", "x"), { a: 1 }));
  await assertFails(getDoc(doc(d, "basqa", "x")));
});

test("səhv məlumat rədd edilir", async () => {
  const good = { name: "Test Adam", email: "yeni@test.az", password: PASSWORD, role: "it" };
  const bad = [
    [{ ...good, name: " a " }, "name"],
    [{ ...good, name: "a".repeat(81) }, "name"],
    [{ ...good, email: "email" }, "email"],
    [{ ...good, password: "1234567" }, "password"],
    [{ ...good, role: "superadmin" }, "role"],
    [{ ...good, active: false }, "active"],
    [{ name: "Test Adam" }, "email"],
    [null, "data"],
  ];
  for (const [data, field] of bad) failsWith(await call("createUser", data, director.token), "INVALID_ARGUMENT", field);
  failsWith(await call("updateUser", { uid: "../x", name: "Test" }, director.token), "INVALID_ARGUMENT", "uid");
  failsWith(await call("updateUser", { uid: "yoxdur", name: "Test" }, director.token), "NOT_FOUND");
  failsWith(await call("setUserPassword", { uid: "yoxdur", password: PASSWORD }, director.token), "NOT_FOUND");
});

test("eyni e-poçt ikinci dəfə açılmır, böyük hərf fərq etmir", async () => {
  const res = await call("createUser", { name: "Təkrar", email: " IT@Test.az ", password: PASSWORD, role: "it" }, director.token);
  failsWith(res, "ALREADY_EXISTS", "email");
});

test("müdir özünü bağlaya və ya rolunu ala bilmir", async () => {
  for (const change of [{ active: false }, { role: "it" }]) {
    failsWith(await call("updateUser", { uid: director.uid, ...change }, director.token), "FAILED_PRECONDITION", "self-lockout");
  }
});

test("rol dəyişikliyi köhnə tokenlə də dərhal işləyir", async () => {
  const lead = staff.itLead;
  assert.ok((await call("updateUser", { uid: lead.uid, role: "director" }, director.token)).result);
  await assertSucceeds(getDocs(collection(db(lead.uid), "users")));
  assert.ok((await call("updateUser", { uid: lead.uid, role: "itLead" }, director.token)).result);
  await assertFails(getDocs(collection(db(lead.uid), "users")));
  failsWith(await call("updateUser", { uid: lead.uid, name: "Yeni Ad" }, lead.token), "PERMISSION_DENIED");
});

test("bağlanan hesab girə bilmir, açılanda yenidən girir", async () => {
  const { uid, email } = staff.sales;
  assert.ok((await call("updateUser", { uid, active: false }, director.token)).result);
  assert.match((await signIn(email)).error.message, /USER_DISABLED/);
  assert.ok((await call("updateUser", { uid, active: true }, director.token)).result);
  assert.ok((await signIn(email)).idToken);
});

test("yeni parol işləyir, köhnə parol işləmir", async () => {
  const { uid, email } = staff.technician;
  assert.ok((await call("setUserPassword", { uid, password: "Tamam-yeni-1" }, director.token)).result);
  assert.ok((await signIn(email)).error);
  assert.ok((await signIn(email, "Tamam-yeni-1")).idToken);
});

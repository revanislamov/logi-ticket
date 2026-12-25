const { readFileSync } = require("node:fs");
const { after, before, test } = require("node:test");
const {
  assertFails, assertSucceeds, initializeTestEnvironment,
} = require("@firebase/rules-unit-testing");
const {
  collection, doc, getDoc, getDocs, limit, orderBy, query, setDoc, updateDoc, deleteDoc, where,
} = require("firebase/firestore");

let env;
const as = (uid) => env.authenticatedContext(uid).firestore();
const C = "companies/r1";

before(async () => {
  env = await initializeTestEnvironment({
    projectId: process.env.GCLOUD_PROJECT || "demo-logi-test",
    firestore: { host: "127.0.0.1", port: 8080, rules: readFileSync("../firebase/firestore.rules", "utf8") },
  });
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const put = (path, data) => setDoc(doc(db, path), data);
    const user = (uid, companyId, level, extra = {}) =>
      put(`users/${uid}`, { companyId, level, name: uid, canCreate: false, active: true, ...extra });
    await Promise.all([
      put(C, { name: "Bir", active: true }), put("companies/r2", { name: "İki", active: true }),
      put("companies/r3", { name: "Dayanan", active: false }), put("admins/r-admin", {}),
      user("r-boss", "r1", "manager", { canCreate: true }), user("r-usta", "r1", "worker"),
      user("r-yad", "r1", "worker"), user("r-off", "r1", "manager", { active: false }),
      user("r-boss2", "r2", "manager", { canCreate: true }), user("r-boss3", "r3", "manager"),
      put(`${C}/tasks/t1`, { viewers: ["r-usta"], open: true, createdAt: 1 }),
      put(`${C}/tasks/t1/events/e1`, { at: 1 }), put(`${C}/tasks/t1/photos/p1`, { at: 1 }),
      put("companies/r3/tasks/t3", { viewers: [], open: true, createdAt: 1 }),
      put(`${C}/customers/c1`, { name: "Müştəri" }), put(`${C}/private/counters`, { task: 1 }),
      put(`${C}/assets/logo`, { at: 1 }),
      put(`${C}/chats/general`, { kind: "general", members: [] }),
      put(`${C}/chats/general/messages/m1`, { at: 1 }),
      put(`${C}/chats/t1`, { kind: "task", members: [] }), put(`${C}/chats/t1/messages/m1`, { at: 1 }),
      put(`${C}/chats/dm_a_b`, { kind: "dm", members: ["r-usta", "r-boss"] }),
      put(`${C}/chats/dm_a_b/messages/m1`, { at: 1 }),
      put("users/r-usta/inbox/n1", { unread: 3, text: "x" }),
      put("users/r-usta/devices/d1", { token: "gizli" }),
    ]);
  });
});
after(() => env.cleanup());

const read = (uid, path) => getDoc(doc(as(uid), path));
const open = (uid, cid, ...more) => getDocs(query(
  collection(as(uid), `companies/${cid}/tasks`), ...more,
  where("open", "==", true), orderBy("createdAt", "desc"), limit(50)));

test("girişsiz heç nə oxunmur", async () => {
  const db = env.unauthenticatedContext().firestore();
  for (const path of [C, "users/r-usta", `${C}/tasks/t1`, "admins/r-admin"]) {
    await assertFails(getDoc(doc(db, path)));
  }
});

test("tapşırıq: rəhbər hamısını, işçi yalnız özününkünü görür", async () => {
  await assertSucceeds(open("r-boss", "r1"));
  await assertSucceeds(open("r-usta", "r1", where("viewers", "array-contains", "r-usta")));
  await assertFails(open("r-usta", "r1"));
  await assertFails(open("r-usta", "r1", where("viewers", "array-contains", "r-boss")));
  for (const path of [`${C}/tasks/t1`, `${C}/tasks/t1/events/e1`, `${C}/tasks/t1/photos/p1`]) {
    await assertSucceeds(read("r-usta", path));
    await assertFails(read("r-yad", path));
  }
});

test("başqa şirkət, bağlı işçi və dayandırılmış şirkət", async () => {
  for (const path of [C, `${C}/tasks/t1`, `${C}/customers/c1`, `${C}/assets/logo`,
    `${C}/chats/general/messages/m1`, "users/r-usta"]) {
    await assertFails(read("r-boss2", path));
  }
  await assertFails(open("r-boss2", "r1"));
  await assertFails(open("r-off", "r1"));
  await assertSucceeds(read("r-off", "users/r-off"));
  await assertSucceeds(read("r-boss3", "companies/r3"));
  await assertFails(open("r-boss3", "r3"));
});

test("işçi siyahısı yalnız öz şirkətinin", async () => {
  const list = (uid, cid) => getDocs(query(
    collection(as(uid), "users"), where("companyId", "==", cid), orderBy("name")));
  await assertSucceeds(list("r-usta", "r1"));
  await assertFails(list("r-usta", "r2"));
  await assertFails(getDocs(collection(as("r-boss"), "users")));
  await assertSucceeds(getDocs(collection(as("r-admin"), "users")));
});

test("admin şirkətləri görür, tapşırıq və söhbətləri yox", async () => {
  await assertSucceeds(getDocs(collection(as("r-admin"), "companies")));
  await assertFails(getDocs(collection(as("r-boss"), "companies")));
  await assertFails(open("r-admin", "r1"));
  await assertFails(read("r-admin", `${C}/chats/general/messages/m1`));
  await assertFails(read("r-boss", "admins/r-admin"));
});

test("müştəri bazası yalnız tapşırıq yarada bilənə açıqdır", async () => {
  await assertSucceeds(getDocs(collection(as("r-boss"), `${C}/customers`)));
  await assertFails(getDocs(collection(as("r-usta"), `${C}/customers`)));
});

test("söhbətlər", async () => {
  const messages = (uid, chat) => getDocs(query(
    collection(as(uid), `${C}/chats/${chat}/messages`), orderBy("at", "desc"), limit(50)));
  await assertSucceeds(messages("r-yad", "general"));
  await assertSucceeds(messages("r-usta", "dm_a_b"));
  await assertFails(messages("r-yad", "dm_a_b"));
  await assertSucceeds(messages("r-usta", "t1"));
  await assertSucceeds(messages("r-boss", "t1"));
  await assertFails(messages("r-yad", "t1"));
  await assertSucceeds(getDocs(query(
    collection(as("r-usta"), `${C}/chats`), where("members", "array-contains", "r-usta"))));
  await assertFails(getDocs(collection(as("r-usta"), `${C}/chats`)));
});

test("client heç nə yazmır, yalnız öz bildirişini oxunmuş edir", async () => {
  const boss = as("r-boss");
  await assertFails(updateDoc(doc(boss, "users/r-boss"), { level: "lead" }));
  await assertFails(updateDoc(doc(as("r-usta"), "users/r-usta"), { level: "manager" }));
  await assertFails(updateDoc(doc(boss, C), { name: "x" }));
  await assertFails(updateDoc(doc(boss, `${C}/tasks/t1`), { status: "done" }));
  await assertFails(deleteDoc(doc(boss, `${C}/tasks/t1`)));
  await assertFails(setDoc(doc(as("r-usta"), "admins/r-usta"), {}));
  await assertFails(read("r-boss", `${C}/private/counters`));
  await assertFails(read("r-usta", "users/r-usta/devices/d1"));
  await assertFails(updateDoc(doc(as("r-usta"), "users/r-usta/inbox/n1"), { unread: 0, text: "y" }));
  await assertFails(updateDoc(doc(boss, "users/r-usta/inbox/n1"), { unread: 0 }));
  await assertSucceeds(updateDoc(doc(as("r-usta"), "users/r-usta/inbox/n1"), { unread: 0 }));
});

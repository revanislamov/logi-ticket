// Nümunə şirkəti (Logi Group): işçilər, müştərilər, tapşırıqlar, mesajlar. Məlumat uydurmadır.
//   Emulyator: scripts/seed.sh        Canlı: scripts/go-live.sh (yalnız razılıqla)
// Təkrar işlədiləndə mövcud hesabların yalnız parolu yenilənir, tapşırıqlar təkrarlanmır.
const { getAuth } = require("firebase-admin/auth");
const { getFirestore } = require("firebase-admin/firestore");
const { ensureApp } = require("../src/firebase");
const accounts = require("../src/accounts");
const chats = require("../src/chats");
const companies = require("../src/companies");
const tasks = require("../src/tasks");

const { ADMIN_PASSWORD, TEST_USER_PASSWORD } = process.env;
if (!ADMIN_PASSWORD || !TEST_USER_PASSWORD) {
  console.error(".env.local natamamdır: ADMIN_PASSWORD, TEST_USER_PASSWORD");
  process.exit(1);
}

const COMPANY = "logi";
const HOUR = 3600 * 1000;

const roles = [
  { id: "manager", name: "Müdir", level: "manager", canCreate: true },
  { id: "itLead", name: "IT Lead", level: "lead", canCreate: true },
  { id: "techLead", name: "Texniklərin başçısı", level: "lead", canCreate: true },
  { id: "it", name: "IT", level: "worker", canCreate: false },
  { id: "technician", name: "Texnik", level: "worker", canCreate: false },
  { id: "sales", name: "Satış", level: "sales", canCreate: true },
];
const groups = [{ id: "itgroup", name: "IT" }, { id: "tech", name: "Yanğın sistemləri" }];
const jobTypes = [
  { id: "fire", name: "Yanğın sistemi" }, { id: "camera", name: "Kamera" },
  { id: "cable", name: "Kabel" }, { id: "server", name: "Server" },
  { id: "network", name: "Şəbəkə" }, { id: "checkup", name: "Baxış" },
];
const staff = [
  ["itlead", "Elvin Məmmədov", "itLead", "itgroup"],
  ["bastexnik", "Rəşad Quliyev", "techLead", "tech"],
  ["it", "Günel Əliyeva", "it", "itgroup"],
  ["texnik", "Orxan Hüseynov", "technician", "tech"],
  ["satis", "Nigar Şükürova", "sales", null],
];

const uidOf = async (username) =>
  (await getAuth().getUserByEmail(accounts.loginEmail(username)).catch(() => null))?.uid;

async function platformAdmin() {
  const username = process.env.ADMIN_USERNAME || "admin";
  let uid = await uidOf(username);
  if (uid) await getAuth().updateUser(uid, { password: ADMIN_PASSWORD });
  else {
    uid = (await getAuth().createUser({
      email: accounts.loginEmail(username), password: ADMIN_PASSWORD, displayName: "Admin",
    })).uid;
  }
  await getFirestore().doc(`admins/${uid}`).set({ name: "Admin" });
  return uid;
}

async function main() {
  ensureApp();
  const admin = await platformAdmin();
  console.log(`admin paneli: ${process.env.ADMIN_USERNAME || "admin"}`);

  const who = {};
  const isNew = !(await getFirestore().doc(`companies/${COMPANY}`).get()).exists;
  if (isNew) {
    who.mudir = (await companies.createCompany(admin, {
      name: "Logi Group", code: COMPANY, managerName: "Kamran Müdir", username: "mudir",
      password: TEST_USER_PASSWORD,
    })).uid;
    await companies.saveCompany(admin, { companyId: COMPANY, name: "Logi Group", roles, groups, jobTypes });
    for (const [username, name, roleId, groupId] of staff) {
      who[username] = (await accounts.createUser(admin, {
        companyId: COMPANY, username, name, roleId, groupId, password: TEST_USER_PASSWORD,
      })).uid;
    }
  } else {
    for (const username of ["mudir", ...staff.map(([u]) => u)]) {
      who[username] = await uidOf(`${username}.${COMPANY}`);
      if (who[username]) await getAuth().updateUser(who[username], { password: TEST_USER_PASSWORD });
    }
  }
  for (const username of Object.keys(who)) console.log(`tətbiq: ${username}.${COMPANY}`);
  if (!isNew) return;

  const customer = async (name, phone, address) =>
    ({ customerId: (await tasks.saveCustomer(who.mudir, { name, phone, address })).id, customerName: name, phone, address });
  const mall = await customer("Nümunə Mall", "+994 00 000 00 01", "Fətəli Xan Xoyski 14, Bakı");
  const tower = await customer("Nümunə Biznes Mərkəzi", "+994 00 000 00 02", "Neftçilər prospekti 153, Bakı");
  const depot = await customer("Nümunə Anbar", "+994 00 000 00 03", "Xətai rayonu, Bakı");

  const create = async (by, data) => (await tasks.createTask(who[by], data)).id;
  const site = { lat: 40.3777, lng: 49.892, accuracy: 12 };
  const step = (by, id, status, note) => tasks.setStatus(who[by], {
    id, status, note, ...(status === "inProgress" && { location: site }),
  });
  const now = Date.now();

  await create("mudir", {
    ...mall, text: "3-cü mərtəbədə tüstü detektorlarını dəyiş", jobTypeId: "fire", urgent: true,
    groupId: "tech", assigneeIds: [who.texnik], dueAt: now + 4 * HOUR,
  });
  const camera = await create("satis", {
    ...tower, text: "Əsas girişdəki kameranı quraşdır və yazını yoxla", jobTypeId: "camera",
    groupId: "itgroup", assigneeIds: [who.it], dueAt: now + 26 * HOUR,
  });
  await step("it", camera, "onWay");
  await step("it", camera, "inProgress");
  const cable = await create("itlead", {
    ...tower, text: "Server şkafında kabelləri yığ və nömrələ", jobTypeId: "cable",
    groupId: "itgroup", dueAt: now + 50 * HOUR,
  });
  await step("it", cable, "onWay");
  const checkup = await create("bastexnik", {
    ...depot, text: "Aylıq yanğın sistemi baxışı", jobTypeId: "checkup", groupId: "tech",
    assigneeIds: [who.texnik],
  });
  await step("texnik", checkup, "inProgress");
  await step("texnik", checkup, "blocked", "Anbarın açarı yoxdur, sahibi sabah gələcək");
  const wifi = await create("mudir", {
    ...mall, text: "Kassa zonasında Wi-Fi zəifdir, nöqtəni dəyiş", jobTypeId: "network",
    groupId: "itgroup", assigneeIds: [who.it],
  });
  await step("it", wifi, "onWay");
  await step("it", wifi, "inProgress");
  await step("it", wifi, "done", "Yeni nöqtə qoyuldu, siqnal yoxlanıldı");
  await create("satis", { text: "Yeni müştəri üçün qiymət baxışı, 2 mərtəbəli ofis" });

  const say = (by, chatId, text) => chats.sendMessage(who[by], { chatId, text });
  await say("mudir", "general", "Sabahınız xeyir! Bu gün Mall-dakı iş təcilidir.");
  await say("bastexnik", "general", "Orxan 11:00-da orada olacaq.");
  await say("texnik", checkup, "Açar üçün kimə zəng edim?");
  await say("mudir", checkup, "Nömrəni göndərirəm, sabah 10:00-da gəl.");
  await say("itlead", `dm_${[who.itlead, who.it].sort().join("_")}`, "Kabel işini sabaha saxla.");
}

main().then(() => process.exit(0), (error) => {
  console.error(error);
  process.exit(1);
});

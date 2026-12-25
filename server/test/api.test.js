const assert = require("node:assert/strict");
const { after, before, describe, test } = require("node:test");
const { PASSWORD, PNG, auth, db, makeAdmin, startApi, token } = require("./support");

const HERE = { lat: 40.4, lng: 49.8, accuracy: 12.6 };
const people = {};
let api, admin;
const app = (who, action, data) => api.call("app", people[who].token, action, data);
const task = async (id) => (await db.doc(`companies/abc/tasks/${id}`).get()).data();
const inbox = async (who) =>
  (await db.collection(`users/${people[who].uid}/inbox`).get()).docs.map((d) => d.data());

async function hire(who, roleId, groupId = null, extra = {}) {
  const res = await app("boss", "createUser", {
    name: `İşçi ${who}`, username: who, password: PASSWORD, roleId, groupId, ...extra,
  });
  assert.equal(res.status, 200, JSON.stringify(res));
  people[who] = { uid: res.uid, token: await token(res.username) };
}

before(async () => {
  api = await startApi();
  admin = await makeAdmin("platform-api");
  for (const code of ["abc", "xyz"]) {
    const res = await api.call("admin", admin, "createCompany", {
      name: `Şirkət ${code}`, code, managerName: "Rəhbər", username: "boss", password: PASSWORD,
    });
    assert.equal(res.status, 200, JSON.stringify(res));
    people[code === "abc" ? "boss" : "rival"] = { uid: res.uid, token: await token(`boss.${code}`) };
  }
  const { roles } = (await db.doc("companies/abc").get()).data();
  const saved = await app("boss", "saveCompany", {
    name: "ABC Lift",
    roles: Object.entries(roles).map(([id, r]) => ({ id, ...r })),
    groups: [{ id: "g1", name: "Lift" }, { id: "g2", name: "Kamera" }],
    jobTypes: [{ id: "j1", name: "Təmir" }],
  });
  assert.equal(saved.status, 200, JSON.stringify(saved));
  await hire("lead", "lead", "g1");
  await hire("usta", "worker", "g1");
  await hire("usta2", "worker", "g1");
  await hire("kamera", "worker", "g2");
  await hire("satis", "sales");
});
after(() => api.stop());

describe("giriş və icazə", () => {
  test("tokensiz və səhv tokenlə 401", async () => {
    assert.equal((await api.call("app", "", "createTask", { text: "x" })).status, 401);
    assert.equal((await api.call("app", "saxta", "createTask", { text: "x" })).status, 401);
  });
  test("admin əməliyyatı tətbiq API-sində yoxdur", async () => {
    const data = { name: "Yeni", code: "yeni", managerName: "Rə", username: "b", password: PASSWORD };
    assert.equal((await app("boss", "createCompany", data)).status, 404);
    assert.equal((await api.call("admin", people.boss.token, "createCompany", data)).status, 403);
    assert.equal(
      (await api.call("admin", people.boss.token, "setCompanyActive", { companyId: "abc", active: false })).status, 403);
  });
  test("rəhbər başqa şirkətə toxuna bilmir", async () => {
    const user = { name: "Yad", username: "yad", password: PASSWORD, roleId: "worker" };
    assert.equal((await app("boss", "createUser", { ...user, companyId: "xyz" })).status, 403);
    assert.equal((await app("boss", "setPassword", { uid: people.rival.uid, password: PASSWORD })).status, 404);
    const edit = { uid: people.rival.uid, name: "Oğru", active: false, roleId: "worker" };
    assert.equal((await app("boss", "updateUser", edit)).status, 404);
  });
  test("rəhbər olmayan işçi hesab və ayar dəyişmir", async () => {
    for (const who of ["lead", "usta", "satis"]) {
      assert.equal((await app(who, "createUser", {
        name: "Yad", username: "yad2", password: PASSWORD, roleId: "manager",
      })).status, 403);
      assert.equal((await app(who, "saveLogo", { logo: PNG })).status, 403);
    }
  });
  test("tutulmuş ad və kod, naməlum sahə", async () => {
    const again = await app("boss", "createUser", {
      name: "Eyni", username: "usta", password: PASSWORD, roleId: "worker",
    });
    assert.deepEqual([again.status, again.error, again.field], [409, "taken", "username"]);
    const code = await api.call("admin", admin, "createCompany", {
      name: "Eyni", code: "abc", managerName: "Rəhbər", username: "basqa", password: PASSWORD,
    });
    assert.deepEqual([code.status, code.field], [409, "code"]);
    // Uğursuz şirkətdən sahibsiz hesab qalmır.
    await assert.rejects(auth.getUserByEmail("basqa.abc@areaticket.invalid"));
    assert.equal((await app("boss", "createTask", { text: "x", viewers: ["a"] })).field, "viewers");
    assert.equal((await app("boss", "createTask", { text: "x", groupId: "constructor" })).status, 400);
  });
});

describe("tapşırıq", () => {
  const create = async (who, data) => {
    const res = await app(who, "createTask", { text: "Lift dayanıb", ...data });
    assert.equal(res.status, 200, JSON.stringify(res));
    return res.id;
  };

  test("tam axın: yarat, yola çıx, başla, şəkil və qeydlə bitir", async () => {
    const id = await create("boss", {
      assigneeIds: [people.usta.uid], jobTypeId: "j1", photos: [PNG], dueAt: Date.now() + 1e6,
    });
    assert.equal((await inbox("usta")).find((n) => n.taskId === id).kind, "assigned");
    assert.equal((await app("usta", "setStatus", { id, status: "done" })).status, 409);
    assert.equal((await app("usta", "setStatus", { id, status: "onWay" })).status, 200);
    assert.equal((await app("usta", "setStatus", { id, status: "inProgress", location: HERE })).status, 200);
    const end = await app("usta", "setStatus", { id, status: "done", note: "Dəyişdim", photos: [PNG] });
    assert.equal(end.status, 200);
    const t = await task(id);
    assert.deepEqual([t.status, t.open, t.doneBy, t.jobType], ["done", false, people.usta.uid, "Təmir"]);
    assert.equal((await db.collection(`companies/abc/tasks/${id}/photos`).get()).size, 2);
    assert.equal((await db.collection(`companies/abc/tasks/${id}/events`).get()).size, 4);
    assert.equal((await inbox("boss")).find((n) => n.taskId === id).kind, "done");

    assert.equal((await app("boss", "returnTask", { id })).status, 400);
    assert.equal((await app("usta", "returnTask", { id, note: "x" })).status, 403);
    assert.equal((await app("boss", "returnTask", { id, note: "Səs gəlir" })).status, 200);
    assert.deepEqual([(await task(id)).status, (await task(id)).doneAt], ["fresh", null]);
  });

  test("başlamaq üçün şəkil və ya yer lazımdır", async () => {
    const id = await create("boss", { assigneeIds: [people.usta.uid] });
    const go = (data) => app("usta", "setStatus", { id, status: "inProgress", ...data });
    assert.equal((await go({})).field, "arrival");
    for (const location of [
      { lat: 91, lng: 0, accuracy: 1 }, { lat: "40", lng: 49, accuracy: 1 }, { lat: 40, lng: 49 },
      { ...HERE, name: "x" }, [40, 49], "40,49",
    ]) assert.equal((await go({ location })).field, "location", JSON.stringify(location));
    assert.equal((await app("usta", "setStatus", { id, status: "onWay", location: HERE })).field, "location");
    assert.equal((await go({ photos: [PNG] })).status, 200);
    // Bitməyən işə qayıdanda təkrar təsdiq istənmir.
    await app("usta", "setStatus", { id, status: "blocked", note: "Detal yoxdur" });
    assert.equal((await go({})).status, 200);

    const other = await create("boss", { assigneeIds: [people.usta.uid] });
    assert.equal((await app("usta", "setStatus", { id: other, status: "inProgress", location: HERE })).status, 200);
    const events = await db.collection(`companies/abc/tasks/${other}/events`).where("type", "==", "inProgress").get();
    assert.deepEqual(events.docs[0].get("location"), { lat: 40.4, lng: 49.8, accuracy: 13 });
  });

  test("bitmədi: səbəb məcburidir, yenidən təyin edəndə təzələnir", async () => {
    const id = await create("boss", { assigneeIds: [people.usta.uid] });
    await app("usta", "setStatus", { id, status: "inProgress", location: HERE });
    assert.equal((await app("usta", "setStatus", { id, status: "blocked" })).field, "note");
    await app("usta", "setStatus", { id, status: "blocked", note: "Detal yoxdur" });
    assert.equal((await inbox("boss")).find((n) => n.taskId === id).kind, "blocked");
    const edit = { id, text: "Lift dayanıb", assigneeIds: [people.usta2.uid] };
    assert.equal((await app("boss", "updateTask", edit)).status, 200);
    const t = await task(id);
    assert.equal(t.status, "fresh");
    assert.ok(t.viewers.includes(people.usta2.uid) && !t.viewers.includes(people.usta.uid));
    assert.equal((await app("usta", "setStatus", { id, status: "onWay" })).status, 404);
  });

  test("bütün qrupa verilən işi qrupun hər üzvü görür, başqa qrup yox", async () => {
    const id = await create("boss", { groupId: "g1" });
    const { viewers } = await task(id);
    for (const who of ["lead", "usta", "usta2"]) assert.ok(viewers.includes(people[who].uid), who);
    assert.ok(!viewers.includes(people.kamera.uid));
    assert.equal((await app("kamera", "setStatus", { id, status: "onWay" })).status, 404);
    assert.equal((await app("usta2", "setStatus", { id, status: "onWay" })).status, 200);
  });

  test("yaratmaq icazəsi roldan və şəxsdən gəlir", async () => {
    assert.equal((await app("usta", "createTask", { text: "x" })).status, 403);
    await create("satis", {});
    await hire("icazeli", "worker", "g1", { createOverride: true });
    await create("icazeli", {});
    await hire("icazesiz", "sales", null, { createOverride: false });
    assert.equal((await app("icazesiz", "createTask", { text: "x" })).status, 403);
  });

  test("qrup başçısı yalnız öz qrupuna verir", async () => {
    await create("lead", { assigneeIds: [people.usta.uid] });
    assert.equal((await app("lead", "createTask", { text: "x", groupId: "g2" })).status, 403);
    assert.equal(
      (await app("lead", "createTask", { text: "x", assigneeIds: [people.kamera.uid] })).status, 403);
  });

  test("başqa şirkətin işçisi, müştərisi və tapşırığı keçmir", async () => {
    assert.equal(
      (await app("boss", "createTask", { text: "x", assigneeIds: [people.rival.uid] })).status, 400);
    const id = await create("boss", {});
    assert.equal((await app("rival", "setStatus", { id, status: "onWay" })).status, 404);
    const customer = await app("rival", "saveCustomer", { name: "Gizli" });
    assert.equal((await app("boss", "createTask", { text: "x", customerId: customer.id })).status, 400);
  });

  test("paralel yaradılanda nömrələr təkrarlanmır", async () => {
    const ids = await Promise.all([1, 2, 3, 4, 5].map(() => create("boss", {})));
    const numbers = await Promise.all(ids.map(async (id) => (await task(id)).number));
    assert.equal(new Set(numbers).size, 5);
  });

  test("şəkil: yalnız JPEG/PNG", async () => {
    const svg = Buffer.from("<svg onload=alert(1)>").toString("base64");
    assert.equal((await app("boss", "createTask", { text: "x", photos: [svg] })).field, "photos");
    assert.equal((await app("boss", "createTask", { text: "x", photos: Array(5).fill(PNG) })).status, 400);
  });
});

describe("işçi və şirkət ayarları", () => {
  test("qrup dəyişəndə açıq işlər yeni qrupa görə görünür", async () => {
    await hire("kocen", "worker", "g2");
    const { id } = await app("boss", "createTask", { text: "Qrup işi", groupId: "g1" });
    const move = { uid: people.kocen.uid, name: "Köçən", roleId: "worker", groupId: "g1", active: true };
    assert.equal((await app("boss", "updateUser", move)).status, 200);
    assert.ok((await task(id)).viewers.includes(people.kocen.uid));
  });
  test("bağlanan işçi dərhal işləyə bilmir", async () => {
    await hire("geden", "worker");
    const who = people.geden;
    const off = { uid: who.uid, name: "Gedən", roleId: "worker", active: false };
    assert.equal((await app("boss", "updateUser", off)).status, 200);
    // Emulyator bağlı hesabın tokenini özü rədd edir (401), canlıda profil yoxlaması (403).
    const { status } = await api.call("app", who.token, "sendMessage", { chatId: "general", text: "x" });
    assert.ok([401, 403].includes(status), String(status));
  });
  test("axırıncı rəhbər özünü bağlaya bilmir", async () => {
    const off = { uid: people.rival.uid, name: "Rəhbər", roleId: "manager", active: false };
    assert.equal((await app("rival", "updateUser", off)).error, "last-manager");
    assert.equal((await app("rival", "updateUser", { ...off, active: true, roleId: "worker" })).status, 409);
  });
  test("istifadədə olan rol silinmir, rolun icazəsi işçiyə keçir", async () => {
    const company = (await db.doc("companies/xyz").get()).data();
    const roles = Object.entries(company.roles).map(([id, r]) => ({ id, ...r }));
    const base = { name: "XYZ", groups: [], jobTypes: [] };
    const cut = await app("rival", "saveCompany", { ...base, roles: roles.filter((r) => r.id !== "manager") });
    assert.deepEqual([cut.error, cut.field], ["in-use", "roles"]);
    const made = await app("rival", "createUser", {
      name: "İşçi", username: "isci", password: PASSWORD, roleId: "worker",
    });
    const next = roles.map((r) => (r.id === "worker" ? { ...r, name: "Usta", canCreate: true } : r));
    assert.equal((await app("rival", "saveCompany", { ...base, roles: next })).status, 200);
    assert.equal((await db.doc(`users/${made.uid}`).get()).get("canCreate"), true);
  });
  test("admin şirkəti qurur və dayandırır", async () => {
    const made = await api.call("admin", admin, "createCompany", {
      name: "Dayanan", code: "stop", managerName: "Rəhbər", username: "boss", password: PASSWORD,
    });
    const boss = await token("boss.stop");
    assert.equal((await api.call("admin", admin, "saveLogo", { companyId: "stop", logo: PNG })).status, 200);
    const asset = async (id) => (await db.doc(`companies/stop/assets/${id}`).get()).exists;
    assert.deepEqual([await asset("logo"), await asset("logoSource")], [true, false]);
    await api.call("admin", admin, "saveLogo", { companyId: "stop", logo: PNG, source: PNG });
    assert.equal(await asset("logoSource"), true);
    await api.call("admin", admin, "saveLogo", { companyId: "stop" });
    assert.deepEqual([await asset("logo"), await asset("logoSource")], [false, false]);
    const user = await api.call("admin", admin, "createUser", {
      companyId: "stop", name: "Usta", username: "usta", password: PASSWORD, roleId: "worker",
    });
    assert.equal(user.username, "usta.stop");
    assert.equal((await api.call("app", boss, "createTask", { text: "x" })).status, 200);
    assert.equal(
      (await api.call("admin", admin, "setCompanyActive", { companyId: "stop", active: false })).status, 200);
    assert.equal((await api.call("app", boss, "createTask", { text: "x" })).status, 403);
    assert.ok(made.uid);
  });
  test("yeni parol köhnəni əvəz edir", async () => {
    await hire("unutqan", "worker");
    assert.equal(
      (await app("boss", "setPassword", { uid: people.unutqan.uid, password: "tam-yeni-parol" })).status, 200);
    assert.equal(await token("unutqan.abc"), undefined);
  });
  test("parolu unudan girişsiz sorğu qoyur, yeni parol sorğunu bağlayır", async () => {
    const asked = async (who) => (await db.doc(`users/${people[who].uid}`).get()).get("resetAskedAt");
    const ask = (username) => api.call("app", "", "requestPasswordReset", { username });
    const who = "itiren";
    await hire(who, "worker");
    // Olan və olmayan hesaba cavab eynidir.
    assert.deepEqual(await ask("ITIREN.abc"), await ask("yoxdur.abc"));
    const first = await asked(who);
    assert.ok(first);
    await ask("itiren.abc");
    assert.deepEqual(await asked(who), first);
    // Sorğu parolu dəyişmir.
    assert.ok(await token("itiren.abc"));

    const uid = people[who].uid;
    assert.equal((await app(who, "dismissReset", { uid })).status, 403);
    assert.equal((await app("rival", "dismissReset", { uid })).status, 404);
    assert.equal((await app("boss", "dismissReset", { uid })).status, 200);
    assert.equal(await asked(who), undefined);

    await ask("itiren.abc");
    assert.equal((await app("boss", "setPassword", { uid, password: "tam-yeni-parol" })).status, 200);
    assert.equal(await asked(who), undefined);

    // Rəhbərin parolunu platforma admini təzələyir.
    await ask("boss.xyz");
    assert.ok(await asked("rival"));
    assert.equal((await api.call("admin", admin, "setPassword", {
      companyId: "xyz", uid: people.rival.uid, password: PASSWORD,
    })).status, 200);
    assert.equal(await asked("rival"), undefined);
    assert.equal((await ask("a b")).status, 400);
    assert.equal((await api.call("app", "", "setPassword", { uid, password: PASSWORD })).status, 401);
  });
});

describe("mesajlaşma", () => {
  const dm = (a, b) => `dm_${[people[a].uid, people[b].uid].sort().join("_")}`;
  test("ümumi, ikilik və tapşırıq söhbəti", async () => {
    assert.equal((await app("usta", "sendMessage", { chatId: "general", text: "Salam" })).status, 200);
    assert.ok((await inbox("kamera")).some((n) => n.chatId === "general" && n.unread === 1));
    const chatId = dm("usta", "satis");
    assert.equal((await app("usta", "sendMessage", { chatId, text: "Ünvan?" })).status, 200);
    assert.equal((await app("satis", "sendMessage", { chatId, photo: PNG })).status, 200);
    assert.equal((await db.collection(`companies/abc/chats/${chatId}/messages`).get()).size, 2);
    const { id } = await app("boss", "createTask", { text: "Söhbətli", assigneeIds: [people.usta.uid] });
    assert.equal((await app("usta", "sendMessage", { chatId: id, text: "Gəldim" })).status, 200);
    assert.equal((await app("kamera", "sendMessage", { chatId: id, text: "x" })).status, 404);
  });
  test("hamıdan silinən mesajın yalnız izi qalır", async () => {
    const chatId = dm("usta2", "satis");
    const chat = db.doc(`companies/abc/chats/${chatId}`);
    const notice = async () => (await inbox("satis")).find((n) => n.chatId === chatId);
    const read = async (id) => (await chat.collection("messages").doc(id).get()).data();
    const remove = (who, messageIds, forAll) => app(who, "deleteMessages", { chatId, messageIds, forAll });
    await app("usta2", "sendMessage", { chatId, text: "Birinci" });
    await app("usta2", "sendMessage", { chatId, photo: PNG });
    await app("usta2", "sendMessage", { chatId, text: "Səhv mesaj" });
    const [first, photo, wrong] = (await chat.collection("messages").orderBy("at").get()).docs.map((d) => d.id);
    // Rəhbər ikilik söhbəti görmür, qarşı tərəf yad mesajı hamıdan silmir.
    assert.equal((await remove("boss", [wrong], true)).status, 404);
    assert.equal((await remove("satis", [wrong], true)).status, 403);
    assert.equal((await remove("usta2", ["yoxdur"], true)).status, 404);
    assert.equal((await remove("usta2", [], true)).status, 400);
    assert.equal((await remove("usta2", [wrong])).status, 400);

    assert.equal((await remove("usta2", [photo, wrong], true)).status, 200);
    for (const id of [photo, wrong]) {
      const { text, photo: image, deletedBy, by } = await read(id);
      assert.deepEqual([text, image, deletedBy, by], ["", null, people.usta2.uid, people.usta2.uid]);
    }
    assert.equal((await read(first)).text, "Birinci");
    assert.deepEqual([(await chat.get()).get("lastText"), (await chat.get()).get("lastDeleted")], ["", true]);
    // Üç oxunmamış mesajdan sonuncusu silindi.
    assert.deepEqual([(await notice()).text, (await notice()).unread], ["", 2]);

    await app("satis", "sendMessage", { chatId, text: "Cavab" });
    assert.equal((await chat.get()).get("lastDeleted"), undefined);
  });
  test("özündən silinən mesaj başqalarında qalır", async () => {
    const chatId = dm("usta2", "satis");
    const chat = db.doc(`companies/abc/chats/${chatId}`);
    const [last] = (await chat.collection("messages").orderBy("at", "desc").limit(1).get()).docs;
    const data = { chatId, messageIds: [last.id], forAll: false };
    assert.equal((await app("kamera", "deleteMessages", data)).status, 404);
    assert.equal((await app("usta2", "deleteMessages", data)).status, 200);
    const after = await last.ref.get();
    assert.deepEqual([after.get("text"), after.get("hiddenFor")], ["Cavab", [people.usta2.uid]]);
    assert.deepEqual((await chat.get()).get("lastHiddenFor"), [people.usta2.uid]);
    assert.equal((await inbox("usta2")).find((n) => n.chatId === chatId).text, "");
  });
  test("ümumi söhbətdə yad mesajı hamıdan yalnız rəhbər silir", async () => {
    await app("usta", "sendMessage", { chatId: "general", text: "Silinəcək" });
    const [doc] = (await db.collection("companies/abc/chats/general/messages")
      .where("text", "==", "Silinəcək").get()).docs;
    const data = { chatId: "general", messageIds: [doc.id], forAll: true };
    assert.equal((await app("lead", "deleteMessages", data)).status, 403);
    assert.equal((await app("boss", "deleteMessages", data)).status, 200);
    assert.equal((await doc.ref.get()).get("deletedBy"), people.boss.uid);
    // Köhnə mesajı silmək eyni mətnli yeni bildirişi pozmur.
    await app("usta", "sendMessage", { chatId: "general", text: "Bəli" });
    const [old] = (await db.collection("companies/abc/chats/general/messages")
      .where("text", "==", "Bəli").get()).docs;
    await app("lead", "sendMessage", { chatId: "general", text: "Bəli" });
    assert.equal(
      (await app("usta", "deleteMessages", { ...data, messageIds: [old.id] })).status, 200);
    assert.equal((await inbox("kamera")).find((n) => n.chatId === "general").text, "Bəli");
    // İkinci dəfə silmək izi dəyişmir.
    assert.equal((await app("boss", "deleteMessages", data)).status, 200);
  });
  test("yad söhbətə, başqa şirkətə və boş mesaja icazə yoxdur", async () => {
    assert.equal((await app("kamera", "sendMessage", { chatId: dm("usta", "satis"), text: "x" })).status, 404);
    assert.equal((await app("usta", "sendMessage", { chatId: dm("usta", "rival"), text: "x" })).status, 404);
    assert.equal((await app("usta", "sendMessage", { chatId: "general", text: "  " })).status, 400);
  });
});

test("aylıq hesabat", async () => {
  const month = new Date(Date.now() + 4 * 3600e3).toISOString().slice(0, 7);
  const { id } = await app("boss", "createTask", { text: "Hesabat", assigneeIds: [people.usta2.uid] });
  await app("usta2", "setStatus", { id, status: "inProgress", location: HERE });
  await app("usta2", "setStatus", { id, status: "done" });
  const all = await app("boss", "monthlyReport", { month });
  assert.equal(all.status, 200);
  assert.ok(all.done >= 1 && all.created >= all.done);
  assert.ok(all.rows.find((r) => r.uid === people.usta2.uid).done >= 1);
  const lead = await app("lead", "monthlyReport", { month });
  assert.ok(!lead.rows.some((r) => r.uid === people.kamera.uid));
  assert.equal((await app("usta", "monthlyReport", { month })).status, 403);
  assert.equal((await app("boss", "monthlyReport", { month: "2026-13" })).status, 400);
});

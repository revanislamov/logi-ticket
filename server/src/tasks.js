const { FieldValue } = require("firebase-admin/firestore");
const { ApiError, denied, invalid, missing } = require("./errors");
const { db, companyRef, member } = require("./context");
const { notify } = require("./notify");
const { peopleOf, viewersOf } = require("./visibility");
const v = require("./validate");

const now = () => FieldValue.serverTimestamp();
const MAX_PHOTOS = 4;

/** Hansı statusdan hansına keçmək olar. */
const STEPS = {
  fresh: ["onWay", "inProgress"],
  onWay: ["inProgress", "blocked"],
  inProgress: ["done", "blocked"],
  blocked: ["inProgress"],
  done: [],
};

const isLeadOf = (user, task) =>
  user.level === "lead" && task.groupId !== null && user.groupId === task.groupId;

const canEdit = (user, uid, task) =>
  user.level === "manager" || task.createdBy === uid || isLeadOf(user, task);

const canWork = (user, uid, task) =>
  user.level === "manager" || isLeadOf(user, task) || task.assigneeIds.includes(uid) ||
  (task.assigneeIds.length === 0 && task.groupId !== null && user.groupId === task.groupId);

const canSee = (user, uid, task) => user.level === "manager" || task.viewers.includes(uid);

const taskRef = (companyId, id) => companyRef(companyId).collection("tasks").doc(id);

const managersOf = (people) =>
  people.filter((p) => p.level === "manager" && p.active).map((p) => p.uid);

/** Tapşırığı idarə edənlər: yaradan, qrup başçısı, rəhbərlər. */
const supervisors = (task, people) => [
  task.createdBy,
  ...managersOf(people),
  ...people.filter((p) => p.active && isLeadOf(p, task)).map((p) => p.uid),
];

/** İşi görənlər: seçilmiş işçilər və ya bütün qrup. */
const workers = (task, people) =>
  task.assigneeIds.length > 0
    ? task.assigneeIds
    : people.filter((p) => p.active && task.groupId && p.groupId === task.groupId).map((p) => p.uid);

const TASK_FIELDS = [
  "text", "customerId", "customerName", "phone", "address", "jobTypeId", "urgent", "dueAt",
  "groupId", "assigneeIds",
];

async function parseTask(actor, data, people) {
  const { company, companyId, user } = actor;
  const fields = {
    text: v.text(data, "text", { min: 1, max: 4000 }),
    customerId: v.optionalId(data, "customerId"),
    customerName: v.text(data, "customerName", { max: 120 }),
    phone: v.text(data, "phone", { max: 40 }),
    address: v.text(data, "address", { max: 300 }),
    jobTypeId: v.optionalId(data, "jobTypeId"),
    urgent: v.optionalBool(data, "urgent") ?? false,
    dueAt: v.optionalTime(data, "dueAt"),
    groupId: v.optionalId(data, "groupId"),
    assigneeIds: v.idList(data, "assigneeIds", 30),
  };
  if (fields.groupId && !v.own(company.groups, fields.groupId)) throw invalid("groupId");
  if (fields.jobTypeId && !v.own(company.jobTypes, fields.jobTypeId)) throw invalid("jobTypeId");
  // Ad saxlanır: iş növü sonra silinsə də, köhnə tapşırıqda görünür.
  fields.jobType = fields.jobTypeId ? company.jobTypes[fields.jobTypeId].name : "";
  const active = new Map(people.filter((p) => p.active).map((p) => [p.uid, p]));
  if (fields.assigneeIds.some((id) => !active.has(id))) throw invalid("assigneeIds");
  if (user.level === "lead") {
    // Qrup başçısı yalnız öz qrupuna tapşırıq verir.
    fields.groupId ??= user.groupId;
    if (fields.groupId !== user.groupId) throw denied();
    if (fields.assigneeIds.some((id) => active.get(id).groupId !== user.groupId)) throw denied();
  }
  if (fields.customerId) {
    const customer = await companyRef(companyId).collection("customers").doc(fields.customerId).get();
    if (!customer.exists) throw invalid("customerId");
  }
  return fields;
}

function addEvent(tx, ref, uid, { type, note = "", photos = [], location = null }) {
  const event = ref.collection("events").doc();
  const photoIds = photos.map((bytes) => {
    const photo = ref.collection("photos").doc();
    tx.create(photo, { data: bytes, by: uid, at: now(), eventId: event.id });
    return photo.id;
  });
  tx.create(event, { type, note, photoIds, location, by: uid, at: now() });
}

async function createTask(uid, data) {
  v.body(data, [...TASK_FIELDS, "photos"]);
  const actor = await member(uid);
  if (!actor.user.canCreate) throw denied();
  const photos = v.photos(data, "photos", MAX_PHOTOS);
  const people = await peopleOf(actor.companyId);
  const fields = await parseTask(actor, data, people);
  const ref = companyRef(actor.companyId).collection("tasks").doc();
  const counter = companyRef(actor.companyId).collection("private").doc("counters");
  const task = { ...fields, createdBy: uid };

  await db().runTransaction(async (tx) => {
    const number = ((await tx.get(counter)).get("task") || 0) + 1;
    tx.set(counter, { task: number }, { merge: true });
    tx.create(ref, {
      ...task, number, status: "fresh", open: true, viewers: viewersOf(task, people),
      createdAt: now(), updatedAt: now(), leftAt: null, startedAt: null, doneAt: null, doneBy: null,
      lastNote: "",
    });
    addEvent(tx, ref, uid, { type: "created", photos });
    tx.create(companyRef(actor.companyId).collection("chats").doc(ref.id), {
      kind: "task", taskId: ref.id, members: [], lastText: "", lastBy: "", lastAt: now(),
    });
  });

  const to = workers(task, people);
  await notify({
    // İcraçı yoxdursa, rəhbərlər bilsin ki, təyin etmək lazımdır.
    to: to.length > 0 ? to : managersOf(people),
    key: `task_${ref.id}`, kind: "assigned", taskId: ref.id, actor: { uid, ...actor.user },
    text: fields.text,
  });
  return { id: ref.id };
}

async function updateTask(uid, data) {
  v.body(data, [...TASK_FIELDS, "id"]);
  const actor = await member(uid);
  const people = await peopleOf(actor.companyId);
  const ref = taskRef(actor.companyId, v.id(data, "id"));
  const fields = await parseTask(actor, data, people);
  const { task, added } = await db().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists || !canSee(actor.user, uid, snap.data())) throw missing("task");
    const old = snap.data();
    if (!canEdit(actor.user, uid, old)) throw denied();
    if (!old.open) throw new ApiError(409, "closed");
    const next = { ...old, ...fields };
    // "Bitmədi" olan iş yenidən təyin ediləndə təzədən başlayır.
    const restart = old.status === "blocked";
    tx.update(ref, {
      ...fields, viewers: viewersOf(next, people), updatedAt: now(),
      ...(restart && { status: "fresh", leftAt: null, startedAt: null }),
    });
    addEvent(tx, ref, uid, { type: "updated" });
    const before = new Set(workers(old, people));
    return { task: next, added: workers(next, people).filter((id) => !before.has(id)) };
  });
  const base = {
    key: `task_${ref.id}`, taskId: ref.id, actor: { uid, ...actor.user }, text: task.text,
  };
  await notify({ ...base, to: added, kind: "assigned" });
  await notify({
    ...base, to: workers(task, people).filter((id) => !added.includes(id)), kind: "updated",
  });
  return {};
}

async function setStatus(uid, data) {
  v.body(data, ["id", "status", "note", "photos", "location"]);
  const actor = await member(uid);
  const status = v.oneOf(data, "status", ["onWay", "inProgress", "done", "blocked"]);
  // Bitmədisə, səbəb məcburidir. Bitdidə qeyd və şəkil istəyə bağlıdır.
  const note = v.text(data, "note", { min: status === "blocked" ? 1 : 0, max: 2000 });
  const photos = v.photos(data, "photos", MAX_PHOTOS);
  const location = v.optionalLocation(data, "location");
  // Yer yalnız işə başlayanda, bir dəfə göndərilir.
  if (location && status !== "inProgress") throw invalid("location");
  const ref = taskRef(actor.companyId, v.id(data, "id"));
  const task = await db().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists || !canSee(actor.user, uid, snap.data())) throw missing("task");
    const old = snap.data();
    if (!canWork(actor.user, uid, old)) throw denied();
    if (!STEPS[old.status].includes(status)) throw new ApiError(409, "step");
    // Əraziyə çatdığını şəkil və ya yer göstərir. "Davam et" üçün təkrar lazım deyil.
    const arriving = status === "inProgress" && old.status !== "blocked";
    if (arriving && photos.length === 0 && !location) throw invalid("arrival");
    tx.update(ref, {
      status, open: status !== "done", updatedAt: now(), lastNote: note,
      ...(status === "onWay" && { leftAt: now() }),
      ...(status === "inProgress" && !old.startedAt && { startedAt: now() }),
      ...(status === "done" && { doneAt: now(), doneBy: uid }),
    });
    addEvent(tx, ref, uid, { type: status, note, photos, location });
    return old;
  });
  const people = await peopleOf(actor.companyId);
  await notify({
    to: supervisors(task, people), key: `task_${ref.id}`, kind: status, taskId: ref.id,
    actor: { uid, ...actor.user }, text: note || task.text,
  });
  return {};
}

/** Rəhbər bitmiş işdən narazıdırsa, səbəb yazıb geri qaytarır. */
async function returnTask(uid, data) {
  v.body(data, ["id", "note"]);
  const actor = await member(uid);
  const note = v.text(data, "note", { min: 1, max: 2000 });
  const ref = taskRef(actor.companyId, v.id(data, "id"));
  const people = await peopleOf(actor.companyId);
  const task = await db().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists || !canSee(actor.user, uid, snap.data())) throw missing("task");
    const old = snap.data();
    if (!canEdit(actor.user, uid, old)) throw denied();
    if (old.status !== "done") throw new ApiError(409, "step");
    tx.update(ref, {
      status: "fresh", open: true, updatedAt: now(), lastNote: note,
      leftAt: null, startedAt: null, doneAt: null, doneBy: null, viewers: viewersOf(old, people),
    });
    addEvent(tx, ref, uid, { type: "returned", note });
    return old;
  });
  await notify({
    to: workers(task, people), key: `task_${ref.id}`, kind: "returned", taskId: ref.id,
    actor: { uid, ...actor.user }, text: note,
  });
  return {};
}

async function saveCustomer(uid, data) {
  v.body(data, ["id", "name", "phone", "address", "note"]);
  const actor = await member(uid);
  if (!actor.user.canCreate) throw denied();
  const customers = companyRef(actor.companyId).collection("customers");
  const id = v.optionalId(data, "id");
  const fields = {
    name: v.text(data, "name", { min: 1, max: 120 }),
    phone: v.text(data, "phone", { max: 40 }),
    address: v.text(data, "address", { max: 300 }),
    note: v.text(data, "note", { max: 1000 }),
    updatedAt: now(),
  };
  if (id === null) {
    const ref = await customers.add({ ...fields, createdAt: now(), createdBy: uid });
    return { id: ref.id };
  }
  if (!(await customers.doc(id).get()).exists) throw missing("customer");
  await customers.doc(id).update(fields);
  return { id };
}

module.exports = {
  createTask, updateTask, setStatus, returnTask, saveCustomer, canSee, supervisors, workers,
};

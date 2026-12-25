const { db, companyRef } = require("./context");

/**
 * Tapşırığı görən işçilər (rəhbərlər hamısını görür, ona görə siyahıda yoxdur):
 * yaradan, icraçılar, qrupun başçısı, icraçı seçilməyibsə qrupun hamısı.
 */
function viewersOf(task, people) {
  const out = new Set([task.createdBy, ...task.assigneeIds]);
  if (task.groupId) {
    for (const p of people) {
      if (p.groupId !== task.groupId || !p.active) continue;
      if (p.level === "lead" || task.assigneeIds.length === 0) out.add(p.uid);
    }
  }
  return [...out].sort();
}

async function peopleOf(companyId) {
  const snap = await db().collection("users").where("companyId", "==", companyId).get();
  return snap.docs.map((doc) => ({ uid: doc.id, ...doc.data() }));
}

/** İşçinin qrupu və ya rolu dəyişəndə açıq tapşırıqların siyahısı yenilənir. */
async function refreshViewers(companyId) {
  const [people, open] = await Promise.all([
    peopleOf(companyId),
    companyRef(companyId).collection("tasks").where("open", "==", true).get(),
  ]);
  const stale = open.docs
    .map((doc) => ({ ref: doc.ref, now: doc.get("viewers"), next: viewersOf(doc.data(), people) }))
    .filter(({ now, next }) => now.join() !== next.join());
  for (let i = 0; i < stale.length; i += 400) {
    const batch = db().batch();
    for (const { ref, next } of stale.slice(i, i + 400)) batch.update(ref, { viewers: next });
    await batch.commit();
  }
}

module.exports = { viewersOf, peopleOf, refreshViewers };

const { denied, invalid } = require("./errors");
const { companyRef, member } = require("./context");
const { peopleOf } = require("./visibility");
const v = require("./validate");

const BAKU = 4 * 3600 * 1000;

/** "2026-12" → Bakı vaxtı ilə ayın başı və sonu. */
function monthRange(month) {
  const match = /^(20\d\d)-(0[1-9]|1[0-2])$/.exec(month);
  if (!match) throw invalid("month");
  const [year, index] = [Number(match[1]), Number(match[2]) - 1];
  return [new Date(Date.UTC(year, index, 1) - BAKU), new Date(Date.UTC(year, index + 1, 1) - BAKU)];
}

/** Aylıq hesabat: rəhbər bütün şirkəti, qrup başçısı öz qrupunu görür. */
async function monthlyReport(uid, data) {
  v.body(data, ["month"]);
  const { user, companyId } = await member(uid);
  if (!["manager", "lead"].includes(user.level)) throw denied();
  const [from, to] = monthRange(v.text(data, "month", { min: 7, max: 7 }));
  const tasks = companyRef(companyId).collection("tasks");
  const [people, created, done, open] = await Promise.all([
    peopleOf(companyId),
    tasks.where("createdAt", ">=", from).where("createdAt", "<", to).get(),
    tasks.where("doneAt", ">=", from).where("doneAt", "<", to).get(),
    tasks.where("open", "==", true).get(),
  ]);
  const mine = (snap) => snap.docs.map((d) => d.data())
    .filter((t) => user.level === "manager" || (user.groupId && t.groupId === user.groupId));

  const rows = new Map();
  const row = (id) => {
    if (!rows.has(id)) rows.set(id, { uid: id, done: 0, minutes: 0, timed: 0, open: 0, blocked: 0 });
    return rows.get(id);
  };
  for (const p of people) {
    const visible = user.level === "manager" || (user.groupId && p.groupId === user.groupId);
    if (p.active && p.level !== "sales" && visible) row(p.uid);
  }
  const finished = mine(done);
  let late = 0;
  for (const task of finished) {
    // İş bir neçə nəfərə verilibsə, hamısının hesabına yazılır.
    const team = new Set([task.doneBy, ...task.assigneeIds]);
    const start = task.startedAt || null;
    for (const id of team) {
      const r = row(id);
      r.done += 1;
      if (start) {
        r.minutes += Math.max(0, (task.doneAt.toMillis() - start.toMillis()) / 60000);
        r.timed += 1;
      }
    }
    if (task.dueAt && task.doneAt.toMillis() > task.dueAt.toMillis()) late += 1;
  }
  const waiting = mine(open);
  for (const task of waiting) {
    for (const id of task.assigneeIds) {
      row(id).open += 1;
      if (task.status === "blocked") row(id).blocked += 1;
    }
  }
  const names = new Map(people.map((p) => [p.uid, p.name]));
  return {
    created: mine(created).length,
    done: finished.length,
    late,
    open: waiting.length,
    blocked: waiting.filter((t) => t.status === "blocked").length,
    rows: [...rows.values()]
      .map(({ timed, minutes, ...r }) => ({
        ...r, name: names.get(r.uid) || "?", averageMinutes: timed ? Math.round(minutes / timed) : null,
      }))
      .sort((a, b) => b.done - a.done || a.name.localeCompare(b.name, "az")),
  };
}

module.exports = { monthlyReport, monthRange };

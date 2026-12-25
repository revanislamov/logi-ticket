const { FieldValue } = require("firebase-admin/firestore");
const { invalid, missing } = require("./errors");
const { db, companyRef, userRef, member } = require("./context");
const { notify } = require("./notify");
const { canSee, supervisors, workers } = require("./tasks");
const { peopleOf } = require("./visibility");
const v = require("./validate");

const DM = /^dm_([A-Za-z0-9-]{1,128})_([A-Za-z0-9-]{1,128})$/;

/** Söhbəti görə bilən işçilər: ümumi, tapşırıq və ya iki nəfərlik. */
async function audience(actor, chatId) {
  const { companyId, uid, user } = actor;
  if (chatId === "general") {
    const people = await peopleOf(companyId);
    return { kind: "general", members: [], to: people.filter((p) => p.active).map((p) => p.uid) };
  }
  const direct = DM.exec(chatId);
  if (direct) {
    const pair = [direct[1], direct[2]];
    if (!pair.includes(uid) || pair[0] >= pair[1]) throw missing("chat");
    const other = await userRef(pair[0] === uid ? pair[1] : pair[0]).get();
    if (!other.exists || other.get("companyId") !== companyId || !other.get("active")) {
      throw missing("chat");
    }
    return { kind: "dm", members: pair, to: pair };
  }
  const task = await companyRef(companyId).collection("tasks").doc(chatId).get();
  if (!task.exists || !canSee(user, uid, task.data())) throw missing("chat");
  const people = await peopleOf(companyId);
  return {
    kind: "task", taskId: chatId, members: [],
    to: [...supervisors(task.data(), people), ...workers(task.data(), people)],
  };
}

async function sendMessage(uid, data) {
  v.body(data, ["chatId", "text", "photo"]);
  const actor = await member(uid);
  const chatId = v.id(data, "chatId");
  const text = v.text(data, "text", { max: 2000 });
  const photo = v.has(data, "photo") ? v.image(data.photo, "photo", v.MAX_PHOTO) : null;
  if (!text && !photo) throw invalid("text");
  const { kind, taskId = null, members, to } = await audience(actor, chatId);
  const chat = companyRef(actor.companyId).collection("chats").doc(chatId);
  const at = FieldValue.serverTimestamp();
  const batch = db().batch();
  batch.set(chat, {
    kind, taskId, members, lastText: text.slice(0, 120), lastBy: uid, lastAt: at,
  });
  batch.create(chat.collection("messages").doc(), { text, photo, by: uid, at });
  await batch.commit();
  await notify({
    to, key: `chat_${chatId}`, kind: "message", chatId, taskId,
    actor: { uid, ...actor.user }, text: text || "📷",
  });
  return {};
}

module.exports = { sendMessage };

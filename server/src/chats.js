const { FieldValue } = require("firebase-admin/firestore");
const { denied, invalid, missing } = require("./errors");
const { db, companyRef, userRef, member } = require("./context");
const { notify } = require("./notify");
const { canSee, supervisors, workers } = require("./tasks");
const { peopleOf } = require("./visibility");
const v = require("./validate");

const DM = /^dm_([A-Za-z0-9-]{1,128})_([A-Za-z0-9-]{1,128})$/;

/** Bir dəfəyə silinən mesajların ən çox sayı (`chat_screen.dart`-da da eynidir). */
const MAX_DELETE = 50;

/** Söhbəti tapır və işçinin onu görə bildiyini yoxlayır. */
async function findChat({ companyId, uid, user }, chatId) {
  if (chatId === "general") return { kind: "general", members: [] };
  const direct = DM.exec(chatId);
  if (direct) {
    const members = [direct[1], direct[2]];
    if (!members.includes(uid) || members[0] >= members[1]) throw missing("chat");
    return { kind: "dm", members };
  }
  const task = await companyRef(companyId).collection("tasks").doc(chatId).get();
  if (!task.exists || !canSee(user, uid, task.data())) throw missing("chat");
  return { kind: "task", members: [], task: task.data() };
}

/** Mesajı alanlar: bütün şirkət, iki nəfər və ya tapşırığın iştirakçıları. */
async function recipients({ companyId }, { kind, members, task }) {
  if (kind === "dm") return members;
  const people = await peopleOf(companyId);
  if (kind === "general") return people.filter((p) => p.active).map((p) => p.uid);
  return [...supervisors(task, people), ...workers(task, people)];
}

/** Bağlanmış və ya başqa şirkətdəki işçiyə yazmaq olmur. */
async function requirePartner({ companyId, uid }, { kind, members }) {
  if (kind !== "dm") return;
  const other = await userRef(members[0] === uid ? members[1] : members[0]).get();
  if (!other.exists || other.get("companyId") !== companyId || !other.get("active")) {
    throw missing("chat");
  }
}

/** Şəkilli mesajın bildirişdəki mətni. */
const noticeText = (text) => text || "📷";

async function sendMessage(uid, data) {
  v.body(data, ["chatId", "text", "photo"]);
  const actor = await member(uid);
  const chatId = v.id(data, "chatId");
  const text = v.text(data, "text", { max: 2000 });
  const photo = v.has(data, "photo") ? v.image(data.photo, "photo", v.MAX_PHOTO) : null;
  if (!text && !photo) throw invalid("text");
  const found = await findChat(actor, chatId);
  await requirePartner(actor, found);
  const { kind, members } = found;
  const taskId = kind === "task" ? chatId : null;
  const chat = companyRef(actor.companyId).collection("chats").doc(chatId);
  const at = FieldValue.serverTimestamp();
  const batch = db().batch();
  batch.set(chat, {
    kind, taskId, members, lastText: text.slice(0, 120), lastBy: uid, lastAt: at,
  });
  const message = chat.collection("messages").doc();
  batch.create(message, { text, photo, by: uid, at });
  await batch.commit();
  await notify({
    to: await recipients(actor, found), key: `chat_${chatId}`, kind: "message", chatId, taskId,
    messageId: message.id, actor: { uid, ...actor.user }, text: noticeText(text),
  });
  return {};
}

/**
 * Mesajları silir, WhatsApp kimi:
 * - `forAll`: mətn və şəkil bazadan silinir, yerində "mesaj silindi" izi qalır. Hərə öz mesajını,
 *   rəhbər ümumi və tapşırıq söhbətində istənilənini.
 * - əks halda mesaj yalnız silənin özündən gizlənir.
 * Söhbət siyahısında və bildirişdə qalan surəti də silinir.
 */
async function deleteMessages(uid, data) {
  v.body(data, ["chatId", "messageIds", "forAll"]);
  const actor = await member(uid);
  const chatId = v.id(data, "chatId");
  const ids = v.idList(data, "messageIds", MAX_DELETE);
  if (ids.length === 0) throw invalid("messageIds");
  const forAll = v.bool(data, "forAll");
  const found = await findChat(actor, chatId);
  const chat = companyRef(actor.companyId).collection("chats").doc(chatId);
  const messages = chat.collection("messages");
  const newest = messages.orderBy("at", "desc").limit(1).select();
  const inboxes = [...new Set(forAll ? await recipients(actor, found) : [uid])]
    .map((id) => userRef(id).collection("inbox").doc(`chat_${chatId}`));

  await db().runTransaction(async (tx) => {
    const old = await tx.getAll(...ids.map((id) => messages.doc(id)));
    if (old.some((m) => !m.exists)) throw missing("message");
    // Artıq silinmiş mesajın izi dəyişmir.
    const gone = forAll ? old.filter((m) => !m.get("deletedBy")) : old;
    const any = actor.user.level === "manager" && found.kind !== "dm";
    if (forAll && !any && gone.some((m) => m.get("by") !== uid)) throw denied();
    const last = (await tx.get(newest)).docs[0].id;
    const notices = inboxes.length > 0 ? await tx.getAll(...inboxes) : [];

    for (const { ref } of gone) {
      tx.update(ref, forAll
        ? { text: "", photo: null, deletedBy: uid }
        : { hiddenFor: FieldValue.arrayUnion(uid) });
    }
    if (gone.some((m) => m.id === last)) {
      tx.update(chat, forAll
        ? { lastText: "", lastDeleted: true }
        : { lastHiddenFor: FieldValue.arrayUnion(uid) });
    }
    // Bildirişdə söhbətin son mesajı durur. Oxunmayıbsa, sayğac da azalır.
    for (const notice of notices) {
      if (!notice.exists || !gone.some((m) => m.id === notice.get("messageId"))) continue;
      tx.update(notice.ref, { text: "", unread: Math.max(0, notice.get("unread") - 1) });
    }
  });
  return {};
}

module.exports = { sendMessage, deleteMessages };

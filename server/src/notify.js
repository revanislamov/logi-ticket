const { createHash } = require("node:crypto");
const { FieldValue } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");
const { db, userRef } = require("./context");

/** Telefon bildirişinin başlığı, cihazın dilində. */
const TITLES = {
  az: {
    assigned: "Yeni tapşırıq", updated: "Tapşırıq dəyişdi", returned: "Tapşırıq geri qaytarıldı",
    onWay: "İşçi yola çıxdı", inProgress: "İş başladı", done: "Tapşırıq bitdi",
    blocked: "Tapşırıq bitmədi", message: "Yeni mesaj",
  },
  ru: {
    assigned: "Новая задача", updated: "Задача изменена", returned: "Задача возвращена",
    onWay: "Сотрудник выехал", inProgress: "Работа начата", done: "Задача выполнена",
    blocked: "Задача не выполнена", message: "Новое сообщение",
  },
  en: {
    assigned: "New task", updated: "Task changed", returned: "Task sent back",
    onWay: "On the way", inProgress: "Work started", done: "Task done",
    blocked: "Task not finished", message: "New message",
  },
};

const DEAD = new Set([
  "messaging/registration-token-not-registered", "messaging/invalid-registration-token",
]);

const deviceId = (token) => createHash("sha256").update(token).digest("hex").slice(0, 40);

/**
 * Tətbiq daxilində bildiriş yazır və telefona göndərir.
 * Eyni tapşırığın və ya söhbətin bildirişləri bir sənəddə yığılır.
 */
async function notify({
  to, key, kind, taskId = null, chatId = null, messageId = null, actor, text,
}) {
  const targets = [...new Set(to)].filter((uid) => uid !== actor.uid);
  if (targets.length === 0) return;
  const batch = db().batch();
  for (const uid of targets) {
    batch.set(userRef(uid).collection("inbox").doc(key), {
      kind, taskId, chatId, messageId, text: text.slice(0, 200), actorName: actor.name,
      unread: FieldValue.increment(1), at: FieldValue.serverTimestamp(),
    }, { merge: true });
  }
  await batch.commit();
  // Əsas əməliyyat artıq yazılıb, telefon bildirişinin xətası onu pozmamalıdır.
  if (process.env.FIRESTORE_EMULATOR_HOST) return;
  try {
    await push(targets, { kind, taskId, chatId, actor, text });
  } catch (error) {
    console.error("push failed", error);
  }
}

async function push(targets, { kind, taskId, chatId, actor, text }) {
  const snaps = await Promise.all(targets.map((uid) => userRef(uid).collection("devices").get()));
  const devices = snaps.flatMap((snap) => snap.docs);
  for (let i = 0; i < devices.length; i += 500) {
    const part = devices.slice(i, i + 500);
    const { responses } = await getMessaging().sendEach(part.map((doc) => ({
      token: doc.get("token"),
      notification: {
        title: (TITLES[doc.get("lang")] || TITLES.az)[kind],
        body: `${actor.name}: ${text}`.slice(0, 200),
      },
      data: { ...(taskId && { taskId }), ...(chatId && { chatId }) },
      android: { priority: "high" },
    })));
    await Promise.all(responses.map((r, n) =>
      !r.success && DEAD.has(r.error?.code) ? part[n].ref.delete() : null));
  }
}

module.exports = { notify, deviceId, TITLES };

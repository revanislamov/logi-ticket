const { ensureApp } = require("./firebase");
const { ApiError } = require("./errors");
const { identify } = require("./context");

const MAX_BODY = 4 * 1024 * 1024;

async function readBody(req) {
  // Vercel JSON gövdəni özü açır, yerli serverdə axından oxunur.
  if (req.body !== undefined) return typeof req.body === "string" ? JSON.parse(req.body) : req.body;
  const chunks = [];
  let size = 0;
  for await (const chunk of req) {
    size += chunk.length;
    if (size > MAX_BODY) throw new ApiError(413, "too-large");
    chunks.push(chunk);
  }
  return JSON.parse(Buffer.concat(chunks).toString("utf8") || "{}");
}

/**
 * `POST /api/<əməliyyat>`, `Authorization: Bearer <Firebase ID token>`.
 * Yalnız `open` işarəli əməliyyat girişsiz işləyir, ona `uid` əvəzinə `null` gedir.
 */
function createHandler(actions) {
  return async (req, res) => {
    const name = new URL(req.url, "http://local").pathname.replace(/^\/api\//, "");
    const send = (status, payload) => {
      res.statusCode = status;
      res.setHeader("Content-Type", "application/json; charset=utf-8");
      res.setHeader("Cache-Control", "no-store");
      res.end(JSON.stringify(payload));
    };
    try {
      if (req.method !== "POST") throw new ApiError(405, "method");
      if (!Object.hasOwn(actions, name)) throw new ApiError(404, "no-action");
      let data;
      try {
        data = await readBody(req);
      } catch (error) {
        throw error instanceof ApiError ? error : new ApiError(400, "invalid", "json");
      }
      ensureApp();
      const action = actions[name];
      const uid = action.open
        ? null : await identify((req.headers.authorization || "").replace(/^Bearer /, ""));
      send(200, (await action(uid, data)) || {});
    } catch (error) {
      if (error instanceof ApiError) {
        send(error.status, { error: error.code, field: error.field });
        return;
      }
      console.error(`${name} failed`, error);
      send(500, { error: "internal" });
    }
  };
}

module.exports = { createHandler };

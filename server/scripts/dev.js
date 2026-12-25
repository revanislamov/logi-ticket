// Yerli API: tətbiqin və admin panelinin əməliyyatları bir portda. Yalnız emulyatorla işləyir.
process.env.GCLOUD_PROJECT ||= "demo-logi-ticket";
process.env.FIREBASE_AUTH_EMULATOR_HOST ||= "127.0.0.1:9099";
process.env.FIRESTORE_EMULATOR_HOST ||= "127.0.0.1:8080";

const http = require("node:http");
const { adminActions, appActions } = require("../src/actions");
const { createHandler } = require("../src/handler");

const handle = createHandler({ ...appActions, ...adminActions });
const port = Number(process.env.PORT || 3737);

http.createServer((req, res) => {
  // Flutter web başqa portda açılır. Vercel-də ünvan eynidir, orada CORS yoxdur.
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Headers", "authorization, content-type");
  if (req.method === "OPTIONS") {
    res.statusCode = 204;
    res.end();
    return;
  }
  handle(req, res);
}).listen(port, "127.0.0.1", () => console.log(`API: http://127.0.0.1:${port}/api`));

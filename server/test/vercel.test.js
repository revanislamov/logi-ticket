const assert = require("node:assert/strict");
const { execFileSync } = require("node:child_process");
const { join } = require("node:path");
const { test } = require("node:test");

// Vercel yükləyicisi ESM paketi require() ilə aça bilmir. Yerli Node açır, ona görə burada söndürülür.
for (const entry of ["api-app", "api-admin"]) {
  test(`${entry} Vercel-də açılır`, () => {
    const file = join(__dirname, "..", entry, "index.js");
    const out = execFileSync(process.execPath, [
      "--no-experimental-require-module", "-p", "typeof require(process.argv[1])", file,
    ]);
    assert.equal(out.toString().trim(), "function");
  });
}

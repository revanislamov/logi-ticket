#!/usr/bin/env bash
# Qaydalar və server testi. Ayrıca, boş demo layihəsində işləyir, emulator-data dəyişmir.
# Portlar eynidir, ona görə scripts/emulators.sh bu vaxt sönülü olmalıdır.
set -euo pipefail
cd "$(dirname "$0")/.."
export JAVA_HOME="${EMULATOR_JAVA_HOME:-/usr/lib/jvm/java-25-openjdk}"
export PATH="$JAVA_HOME/bin:$PATH"
exec firebase emulators:exec --project demo-logi-test --only auth,firestore \
  "npm --prefix server test"

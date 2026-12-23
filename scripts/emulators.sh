#!/usr/bin/env bash
# Firebase Emulator Suite. "demo-" layihə ID-si canlı Firebase-ə çıxışı tam bağlayır.
#   scripts/emulators.sh
# UI: http://127.0.0.1:4000   Məlumat emulator-data/ qovluğunda saxlanır (git-ə düşmür).
set -euo pipefail
cd "$(dirname "$0")/.."

# Firestore/Storage emulyatoru JDK 25+ istəyir, sistemin standart Java-sı dəyişmir.
export JAVA_HOME="${EMULATOR_JAVA_HOME:-/usr/lib/jvm/java-25-openjdk}"
export PATH="$JAVA_HOME/bin:$PATH"
[[ -x "$JAVA_HOME/bin/java" ]] || { echo "JDK 25 tapılmadı: $JAVA_HOME" >&2; exit 1; }

mkdir -p emulator-data
exec firebase emulators:start --project demo-logi-ticket \
  --only auth,firestore,functions,storage \
  --import emulator-data --export-on-exit emulator-data

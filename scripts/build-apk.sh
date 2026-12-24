#!/usr/bin/env bash
# Telefon üçün release APK. Canlı Firebase-ə (logi-ticket-az-a272f) qoşulur.
# Android lint aləti Java 21 istəyir, sistemin standart Java-sı (17) dəyişmir.
#   scripts/build-apk.sh [platformalar]
set -euo pipefail
cd "$(dirname "$0")/.."
export JAVA_HOME="${ANDROID_JAVA_HOME:-/usr/lib/jvm/java-21-openjdk}"
[[ -x "$JAVA_HOME/bin/javac" ]] || { echo "JDK 21 tapılmadı: $JAVA_HOME" >&2; exit 1; }
exec flutter build apk --release --target-platform "${1:-android-arm64,android-arm}"

#!/usr/bin/env bash
# Android cmdline-tools yükləyir və lisenziyaları istifadəçiyə göstərir.
# Bunu istifadəçi özü işlədir: lisenziyanı yalnız insan qəbul edir.
set -euo pipefail
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
latest="$ANDROID_HOME/cmdline-tools/latest"

if [[ ! -x "$latest/bin/sdkmanager" ]]; then
  echo "Şərtlər: https://developer.android.com/studio/terms"
  read -rp "Android SDK şərtlərini oxudum və qəbul edirəm (y/N): " ok
  [[ "$ok" == [yY] ]] || { echo "Dayandırıldı."; exit 1; }
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  curl -fL --retry 3 -o "$tmp/tools.zip" https://dl.google.com/android/repository/commandlinetools-linux_latest.zip
  unzip -q "$tmp/tools.zip" -d "$tmp/x"
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  mv "$tmp/x/cmdline-tools" "$latest"
fi
"$latest/bin/sdkmanager" --sdk_root="$ANDROID_HOME" --licenses
echo "Hazırdır."

#!/usr/bin/env bash
# Emulyatorda admin və nümunə şirkəti (Logi Group) yaradır. Əvvəl scripts/emulators.sh işləməlidir.
set -euo pipefail
cd "$(dirname "$0")/.."
[[ -f .env.local ]] || { echo ".env.local yoxdur, nümunə: .env.example" >&2; exit 1; }
export GCLOUD_PROJECT=demo-logi-ticket
export FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099 FIRESTORE_EMULATOR_HOST=127.0.0.1:8080
node --env-file=.env.local server/scripts/demo.js

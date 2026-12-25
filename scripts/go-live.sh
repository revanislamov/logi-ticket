#!/usr/bin/env bash
# Canlıya keçid. YALNIZ istifadəçi razılığı ilə. Canlı Firebase-ə yazır, heç nə silmir.
#   scripts/go-live.sh <service-account.json>
# 1) Firestore qaydaları və indekslər  2) açar Vercel-ə (app, admin)
# 3) admin və Logi Group nümunəsi (.env.live parolları)  4) hər iki saytı yenidən deploy et
set -euo pipefail
cd "$(dirname "$0")/.."
key="${1:-}"
[[ -f "$key" ]] || { sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
[[ -f .env.live ]] || { echo ".env.live yoxdur (ADMIN_PASSWORD, TEST_USER_PASSWORD)" >&2; exit 1; }
key="$(realpath "$key")"
[[ "$key" != "$PWD"/* ]] || { echo "Açarı layihə qovluğundan çıxar: git-ə düşə bilər" >&2; exit 1; }
project="$(node -p 'JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).project_id' "$key")"
[[ "$project" == logi-ticket-az-a272f ]] || { echo "Açar başqa layihənindir: $project" >&2; exit 1; }
for site in app admin; do
  [[ -d "build/vercel/$site/.vercel" ]] || { echo "Əvvəl: scripts/deploy-web.sh $site" >&2; exit 1; }
done
read -rp "Canlı layihə $project dəyişəcək. Davam üçün 'beli' yaz: " answer
[[ "$answer" == beli ]] || exit 1

firebase deploy --project live --only firestore:rules,firestore:indexes
for site in app admin; do
  (cd "build/vercel/$site" && vercel env add FIREBASE_SERVICE_ACCOUNT production --force --sensitive --yes < "$key")
done
env -u FIRESTORE_EMULATOR_HOST -u FIREBASE_AUTH_EMULATOR_HOST \
  FIREBASE_SERVICE_ACCOUNT="$(cat "$key")" node --env-file=.env.live server/scripts/demo.js
scripts/deploy-web.sh app
scripts/deploy-web.sh admin
echo "Hazırdır. Açar faylını kompüterdə saxlama: $key"

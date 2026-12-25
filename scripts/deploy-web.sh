#!/usr/bin/env bash
# Web versiyanı və ya admin panelini Vercel-ə çıxarır. Yalnız istifadəçi razılığı ilə.
#   scripts/deploy-web.sh app|admin           yığ və deploy et
#   scripts/deploy-web.sh app|admin --build   yalnız yığ (build/vercel/<ad>)
# Server açarı Vercel-də FIREBASE_SERVICE_ACCOUNT adlı mühit dəyişənindədir.
set -euo pipefail
cd "$(dirname "$0")/.."
case "${1:-}" in
  app) target=lib/main.dart project=area-ticket ;;
  admin) target=lib/main_admin.dart project=area-ticket-admin ;;
  *) sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
out="build/vercel/$1"
link=$(mktemp -d); trap 'rm -rf "$link"' EXIT
[[ -d "$out/.vercel" ]] && cp -r "$out/.vercel" "$link/"

# Hər sayt öz qovluğunda yığılır ki, ikisi eyni vaxtda işləyə bilsin.
flutter build web --release -t "$target" -o "build/web-$1" --no-web-resources-cdn
rm -rf "$out"; mkdir -p "$out/public" "$out/api" "$out/src"
cp -r "build/web-$1/." "$out/public/"
cp "server/api-$1/index.js" "$out/api/index.js"
cp server/src/*.js "$out/src/"
cp server/vercel.json "$out/vercel.json"
node -e '
  const p = require("./server/package.json");
  delete p.devDependencies; delete p.scripts;
  require("fs").writeFileSync(process.argv[1], JSON.stringify(p, null, 2));
' "$out/package.json"
[[ -d "$link/.vercel" ]] && cp -r "$link/.vercel" "$out/"
[[ "${2:-}" == --build ]] && { echo "Hazırdır: $out"; exit 0; }

cd "$out"
[[ -d .vercel ]] || vercel link --yes --project "$project"
vercel deploy --prod --yes

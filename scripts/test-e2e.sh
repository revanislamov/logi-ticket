#!/usr/bin/env bash
# Uçdan-uca test. Əvvəl: scripts/emulators.sh, scripts/api.sh, scripts/seed.sh və logi_pixel açıq olmalıdır.
set -euo pipefail
cd "$(dirname "$0")/.."
[[ -f .env.local ]] || { echo ".env.local yoxdur" >&2; exit 1; }
exec flutter test integration_test -d "${1:-emulator-5554}" --dart-define-from-file=.env.local

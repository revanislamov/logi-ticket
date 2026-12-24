#!/usr/bin/env bash
# Emulyatorda müdir və test işçilərini yaradır. Əvvəl scripts/emulators.sh işləməlidir.
set -euo pipefail
cd "$(dirname "$0")/.."
[[ -f .env.local ]] || { echo ".env.local yoxdur, nümunə: .env.example" >&2; exit 1; }
node --env-file=.env.local functions/scripts/seed.js

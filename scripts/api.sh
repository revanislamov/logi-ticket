#!/usr/bin/env bash
# Yerli API (http://127.0.0.1:3737/api). Debug tətbiq buna qoşulur, emulyatorla işləyir.
set -euo pipefail
cd "$(dirname "$0")/.."
exec node server/scripts/dev.js

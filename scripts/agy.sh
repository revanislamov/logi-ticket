#!/usr/bin/env bash
# Antigravity CLI köməkçisi: promptu ayrıca git branch-da (worktree) işlədir.
#   scripts/agy.sh <prompt-faylı> [branch-adı] [timeout-saniyə]
# Cavab: docs/agy/<vaxt>-<ad>.md   Dəyişikliklər: agy/<ad> branch-ı (merge edilmir)
set -euo pipefail

usage() { sed -n '2,4p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
[[ $# -ge 1 && -f "$1" ]] || usage

root=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
prompt_file=$(realpath "$1")
name=${2:-$(basename "$prompt_file" | sed 's/\.[^.]*$//')}
limit=${3:-600}
[[ "$name" =~ ^[A-Za-z0-9_-]+$ ]] || { echo "Branch adı yanlışdır: $name" >&2; exit 2; }
[[ "$limit" =~ ^[1-9][0-9]*$ ]] || { echo "Timeout saniyə ilə olmalıdır: $limit" >&2; exit 2; }
command -v agy >/dev/null || { echo "agy tapılmadı" >&2; exit 127; }

branch="agy/$name"
tree="${XDG_CACHE_HOME:-$HOME/.cache}/logi-ticket-agy/$name"
out="$root/docs/agy/$(date +%Y%m%d-%H%M%S)-$name.md"
mkdir -p "$root/docs/agy" "$(dirname "$tree")"

if [[ ! -d "$tree" ]]; then
  if git -C "$root" show-ref --verify --quiet "refs/heads/$branch"; then
    git -C "$root" worktree add --quiet "$tree" "$branch"
  else
    git -C "$root" worktree add --quiet -b "$branch" "$tree" HEAD
  fi
fi

status=0
(
  cd "$tree"
  timeout --kill-after=15 "$((limit + 15))" \
    agy --print "$(cat "$prompt_file")" --add-dir "$tree" \
        --mode accept-edits --sandbox --print-timeout "${limit}s" </dev/null
) >"$out" 2>&1 || status=$?

echo "Cavab:  $out"
echo "Branch: $branch ($tree)"
git -C "$tree" status --short
[[ $status -eq 0 ]] || echo "agy xəta kodu: $status (124 = timeout)" >&2
exit "$status"

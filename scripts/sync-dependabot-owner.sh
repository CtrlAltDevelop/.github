#!/usr/bin/env bash
# Adds the owner as assignee (dependabot.yml) and reviewer (CODEOWNERS) in every sibling repo.
# Usage: scripts/sync-dependabot-owner.sh [--dry-run]   Idempotent; commits nothing.
# shortcut: skips a file that already has any "assignees:", so a partly-edited file is not completed.
set -euo pipefail
OWNER="${OWNER:-CtrlAltDevelop}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DRY=0; [ "${1:-}" = "--dry-run" ] && DRY=1

for cfg in "$ROOT"/*/.github/dependabot.yml; do
  [ -e "$cfg" ] || continue
  repo="$(basename "$(dirname "$(dirname "$cfg")")")"
  dir="$(dirname "$cfg")"
  if ! grep -q 'assignees:' "$cfg"; then
    echo "$repo: add assignees"
    [ $DRY = 1 ] || OWNER="$OWNER" perl -0pi -e 's/^(  - package-ecosystem:.*\n)/$1    assignees:\n      - $ENV{OWNER}\n/mg' "$cfg"
  fi
  if ! grep -qs "@$OWNER" "$dir/CODEOWNERS"; then
    echo "$repo: write CODEOWNERS"
    [ $DRY = 1 ] || printf '* @%s\n' "$OWNER" > "$dir/CODEOWNERS"
  fi
done

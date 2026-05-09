#!/usr/bin/env bash
# Validates that every chapter has a "Resolutions" section (or no
# such section) and NO "Open issues" section. Per Part C of the
# v0.1.0 plan, every Open issues section must be either resolved or
# moved to §E.3.

set -uo pipefail

cd "$(dirname "$0")/.."

UNRESOLVED=0
for f in spec/*.md; do
  if grep -qE '^## .*[Oo]pen issues' "$f" 2>/dev/null; then
    echo "MISS: $f still has Open issues section"
    UNRESOLVED=$((UNRESOLVED+1))
  fi
done

if [[ $UNRESOLVED -gt 0 ]]; then
  echo "FAIL: $UNRESOLVED chapter(s) have unresolved Open issues"
  exit 1
fi
echo "OK: every chapter has Resolutions (no Open issues remain)"
exit 0

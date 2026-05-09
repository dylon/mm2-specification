#!/usr/bin/env bash
# Validate that every "MORK-main/<file>:<line>" reference in spec/*.md and
# docs/specification/*.md resolves to a real file in the MORK-main checkout.

set -uo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
MORK_ROOT="$(cd "$HERE/.." 2>/dev/null && pwd)/MORK-main"

if [[ ! -d "$MORK_ROOT" ]]; then
  echo "SKIP: MORK-main not present at $MORK_ROOT"
  exit 77
fi

FAILED=0
TOTAL=0

# Gather candidate references: paths like `kernel/src/space.rs:1234` (with or
# without "MORK-main/" prefix).
mapfile -t refs < <(grep -hroE '(MORK-main/)?(kernel|frontend|expr|interning|experiments)/[A-Za-z0-9_./-]+\.rs(:[0-9]+(-[0-9]+)?)?' "$HERE/spec" "$HERE/docs" 2>/dev/null | sort -u)

for ref in "${refs[@]}"; do
  TOTAL=$((TOTAL+1))
  # Strip optional MORK-main/ prefix and any :<line> suffix.
  rel="${ref#MORK-main/}"
  rel="${rel%%:*}"
  if [[ ! -f "$MORK_ROOT/$rel" ]]; then
    echo "MISS $ref → $MORK_ROOT/$rel"
    FAILED=$((FAILED+1))
  fi
done

echo "xref-check: $((TOTAL-FAILED))/$TOTAL references resolved"

if [[ $FAILED -gt 0 ]]; then
  exit 1
fi
exit 0

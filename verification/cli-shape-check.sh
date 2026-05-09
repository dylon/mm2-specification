#!/usr/bin/env bash
# Snapshot mork --help and compare against docs/specification/examples/cli-help/.

set -uo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
EXAMPLES="$HERE/docs/specification/examples/cli-help"

if ! command -v mork >/dev/null 2>&1; then
  echo "SKIP: mork binary not on PATH"
  exit 77
fi

mkdir -p "$EXAMPLES"

FAILED=0
TOTAL=0
for sub in "" "run" "convert" "bench" "test"; do
  TOTAL=$((TOTAL+1))
  snap="$EXAMPLES/help-${sub:-top}.txt"
  if [[ -z "$sub" ]]; then
    out="$(mork --help 2>&1 || true)"
  else
    out="$(mork "$sub" --help 2>&1 || true)"
  fi
  if [[ -f "$snap" ]]; then
    if ! diff -q <(printf '%s\n' "$out") "$snap" >/dev/null 2>&1; then
      echo "MISS: mork ${sub:+$sub }--help differs from $snap"
      FAILED=$((FAILED+1))
    fi
  else
    # Bootstrap: write the snapshot.
    printf '%s\n' "$out" > "$snap"
    echo "BOOTSTRAP: wrote $snap"
  fi
done

echo "cli-shape-check: $((TOTAL-FAILED))/$TOTAL CLI snapshots OK"
[[ $FAILED -gt 0 ]] && exit 1 || exit 0

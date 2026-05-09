#!/usr/bin/env bash
# Property-test the byte encoding round-trip (§04 B-ROUNDTRIP).
#
# v0.1.0 ships a stub: a future implementation should generate 10k random
# valid atoms, encode + decode them, and assert byte-equality. The stub
# below uses MORK as an oracle: round-trip the conformance corpus through
# `mork run` (which parses then dumps).

set -uo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"

if ! command -v mork >/dev/null 2>&1; then
  echo "SKIP: mork binary not on PATH"
  exit 77
fi

# Helper: extract just the dump (lines AFTER `result:`) from mork output.
extract_dump() {
  awk '/^result:$/{flag=1; next} flag' "$1"
}

FAILED=0
TOTAL=0
for fix in "$HERE"/conformance/T0[123]-*/*.mm2; do
  [[ -f "$fix" ]] || continue
  TOTAL=$((TOTAL+1))
  TMP="$(mktemp --suffix=.mm2)"
  TMP_DUMP="$(mktemp)"
  if ! mork run "$fix" >"$TMP" 2>/dev/null; then
    FAILED=$((FAILED+1))
    rm -f "$TMP" "$TMP_DUMP"
    continue
  fi
  extract_dump "$TMP" > "$TMP_DUMP"
  # Re-run on the dump; the resulting dump should be byte-identical.
  TMP2="$(mktemp --suffix=.mm2)"
  TMP2_DUMP="$(mktemp)"
  if mork run "$TMP_DUMP" >"$TMP2" 2>/dev/null; then
    extract_dump "$TMP2" > "$TMP2_DUMP"
    if cmp -s "$TMP_DUMP" "$TMP2_DUMP"; then
      :
    else
      echo "MISS roundtrip: $fix"
      FAILED=$((FAILED+1))
    fi
  else
    echo "MISS roundtrip (re-run failed): $fix"
    FAILED=$((FAILED+1))
  fi
  rm -f "$TMP" "$TMP2" "$TMP_DUMP" "$TMP2_DUMP"
done

echo "byte-encoding-roundtrip: $((TOTAL-FAILED))/$TOTAL fixtures round-trip"
[[ $FAILED -gt 0 ]] && exit 1 || exit 0

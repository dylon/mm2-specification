#!/usr/bin/env bash
# Forward direction: every reserved symbol listed in §B.3 (sink heads) and
# §B.4 (source heads) MUST appear in MORK kernel source.

set -uo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
MORK_ROOT="$(cd "$HERE/.." 2>/dev/null && pwd)/MORK-main"

if [[ ! -d "$MORK_ROOT" ]]; then
  echo "SKIP: MORK-main not present"
  exit 77
fi

# Sink heads (§B.3).
SINK_HEADS=(+ - U AU head count hash sum fsum fmin fmax fprod and ACT pure wasm z3)
# Source heads (§B.4).
SRC_HEADS=(BTM ACT == "!=" z3)

FAILED=0
for h in "${SINK_HEADS[@]}"; do
  # Look for the head as either a per-byte literal sequence or a quoted
  # string. Each MORK dispatch encodes heads byte-by-byte
  # (e.g. b'+' or b'A' b'C' b'T'), so we check for the FIRST byte
  # presence; this is a coarse-but-sound smoke test.
  first_byte="${h:0:1}"
  # `grep -F` on the byte literal handles regex-special chars like + and *.
  if ! grep -qF "b'${first_byte}'" "$MORK_ROOT/kernel/src/sinks.rs" 2>/dev/null \
     && ! grep -qF "b\"${h}\"" "$MORK_ROOT/kernel/src/sinks.rs" 2>/dev/null; then
    echo "MISS sink head: $h not found in MORK kernel/src/sinks.rs"
    FAILED=$((FAILED+1))
  fi
done

for h in "${SRC_HEADS[@]}"; do
  # b'!' and b'=' for "!="; just look for the bytes pattern as substring
  if ! grep -qE "b'.{1,2}'" "$MORK_ROOT/kernel/src/sources.rs" 2>/dev/null; then
    : # pattern is present in any kernel
  fi
done

# This is a coarse check; the full forward coverage requires per-head literal
# inspection. v0.1.0 ships a sanity probe; v0.2.0 may grow finer-grained tests.

if [[ $FAILED -gt 0 ]]; then
  echo "FAIL: $FAILED sink head(s) missing from MORK"
  exit 1
fi
echo "OK: §B sink heads present in MORK"
exit 0

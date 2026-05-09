#!/usr/bin/env bash
# Verify SHA-256 of MORK-main/kernel/resources/std.mm2 matches §H.1.

set -uo pipefail

EXPECTED_SHA="fdeb839c3a2f91797537c892c67f532a15f210adc0710098fbaf1f88f4029481"

# Locate MORK-main relative to this script's parent's parent.
HERE="$(cd "$(dirname "$0")/.." && pwd)"
MORK_ROOT="$(cd "$HERE/.." 2>/dev/null && pwd)/MORK-main"
STD_PATH="$MORK_ROOT/kernel/resources/std.mm2"

if [[ ! -f "$STD_PATH" ]]; then
  echo "SKIP: $STD_PATH not present (set MORK_ROOT to override)"
  exit 77
fi

ACTUAL_SHA="$(sha256sum "$STD_PATH" | awk '{print $1}')"

if [[ "$ACTUAL_SHA" == "$EXPECTED_SHA" ]]; then
  echo "OK: std.mm2 SHA-256 matches §H.1 ($ACTUAL_SHA)"
  exit 0
fi

echo "FAIL: std.mm2 SHA-256 mismatch"
echo "  expected: $EXPECTED_SHA"
echo "  observed: $ACTUAL_SHA"
echo "  path:     $STD_PATH"
exit 1

#!/usr/bin/env bash
# Sanity check: every entry in profile-*.yaml's `expected_failures:` list
# refers to a real fixture path. A profile manifest pointing at a phantom
# fixture would silently mask future regressions.

set -uo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"

FAILED=0
TOTAL=0

for manifest in "$HERE"/conformance/profile-*.yaml; do
  [[ -f "$manifest" ]] || continue
  # crude YAML scan — extracts strings inside the expected_failures: list
  in_block=0
  while IFS= read -r line; do
    if [[ "$line" =~ ^expected_failures: ]]; then
      in_block=1
      continue
    fi
    if [[ $in_block == 1 && "$line" =~ ^[a-zA-Z] ]]; then
      in_block=0
    fi
    if [[ $in_block == 1 && "$line" =~ ^[[:space:]]+-[[:space:]]+\"?([^\"]+)\"? ]]; then
      ref="${BASH_REMATCH[1]}"
      TOTAL=$((TOTAL+1))
      if [[ ! -f "$HERE/conformance/${ref}.mm2" ]]; then
        echo "MISS: $manifest references phantom fixture $ref"
        FAILED=$((FAILED+1))
      fi
    fi
  done < "$manifest"
done

echo "expected-failures-trip: $((TOTAL-FAILED))/$TOTAL entries resolve"
[[ $FAILED -gt 0 ]] && exit 1 || exit 0

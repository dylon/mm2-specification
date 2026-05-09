#!/usr/bin/env bash
# Validates that every Parameter and Hypothesis declaration in
# mechanization/*.v has a corresponding citation entry in
# mechanization/PROOF_LOG.md.

set -uo pipefail

cd "$(dirname "$0")/.."

LOG="mechanization/PROOF_LOG.md"
if [[ ! -f "$LOG" ]]; then
  echo "FAIL: $LOG missing"
  exit 1
fi

FAILED=0

# Extract Parameter names.
mapfile -t params < <(grep -hE '^Parameter\s+\w+' mechanization/*.v 2>/dev/null \
                       | sed -E 's/^Parameter\s+(\w+).*/\1/')

# Extract Hypothesis names.
mapfile -t hyps < <(grep -hE '^\s*Hypothesis\s+\w+' mechanization/*.v 2>/dev/null \
                     | sed -E 's/^\s*Hypothesis\s+(\w+).*/\1/')

for name in "${params[@]}"; do
  if ! grep -qF "\`$name\`" "$LOG"; then
    echo "MISS: Parameter $name has no citation in $LOG"
    FAILED=$((FAILED+1))
  fi
done

for name in "${hyps[@]}"; do
  if ! grep -qF "\`$name\`" "$LOG"; then
    echo "MISS: Hypothesis $name has no citation in $LOG"
    FAILED=$((FAILED+1))
  fi
done

if [[ $FAILED -gt 0 ]]; then
  echo "FAIL: $FAILED Parameter/Hypothesis declaration(s) lack citations"
  exit 1
fi

echo "OK: every Parameter and Hypothesis is cited in $LOG"
echo "  Parameters: ${#params[@]}, Hypotheses: ${#hyps[@]}"
exit 0

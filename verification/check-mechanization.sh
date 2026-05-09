#!/usr/bin/env bash
# Coq mechanization sanity check: builds, no Admitted, axiom budget honored.

set -uo pipefail

cd "$(dirname "$0")/../mechanization"

if ! command -v coqc >/dev/null 2>&1; then
  echo "SKIP: coqc not installed"
  exit 77
fi

# Use systemd-run resource limits if available (per CLAUDE.md guidance).
RUNNER=()
if command -v systemd-run >/dev/null 2>&1 && [[ -n "${USER:-}" ]]; then
  RUNNER=(systemd-run --user --scope --quiet
          -p MemoryMax=96G -p CPUQuota=1800% -p IOWeight=30 -p TasksMax=200)
fi

echo "Building mechanization ..."
"${RUNNER[@]}" make -j1 || { echo "FAIL: coqc build"; exit 1; }

echo "Checking no Admitted ..."
make check-no-admit || { echo "FAIL: Admitted found (must be 0)"; exit 1; }

echo "Checking axiom budget ..."
make check-axiom-budget || { echo "FAIL: axiom budget violated (must be 0 global Axioms)"; exit 1; }

echo "Counting Parameters / Hypotheses (informative) ..."
make check-parameter-budget

echo "OK: mechanization clean (zero Admitted, zero global Axioms)"
exit 0

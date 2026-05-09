#!/usr/bin/env bash
# Top-level verification driver.
#
# Runs every script in this directory and aggregates pass/fail/skip per
# spec/20-conformance.md §20.6.

set -uo pipefail

cd "$(dirname "$0")"

PASS=0
FAIL=0
SKIP=0

run_phase() {
  local name="$1"
  shift
  echo
  echo "=== Phase: $name ==="
  if "$@"; then
    case $? in
      0) echo "OK: $name"; PASS=$((PASS+1));;
      77) echo "SKIP: $name"; SKIP=$((SKIP+1));;
      *) echo "FAIL: $name (rc=$?)"; FAIL=$((FAIL+1));;
    esac
  else
    rc=$?
    if [[ $rc == 77 ]]; then
      echo "SKIP: $name"; SKIP=$((SKIP+1))
    else
      echo "FAIL: $name (rc=$rc)"; FAIL=$((FAIL+1))
    fi
  fi
}

run_phase "xref-check"               ./xref-check.sh
run_phase "symbol-coverage"          ./symbol-coverage.sh
run_phase "mork-coverage"            ./mork-coverage.sh
run_phase "byte-encoding-roundtrip"  ./byte-encoding-roundtrip.sh
run_phase "feature-gate-identity"    ./feature-gate-identity.sh
run_phase "std-mm2-checksum"         ./std-mm2-checksum.sh
run_phase "cli-shape-check"          ./cli-shape-check.sh
run_phase "chapter-resolutions"      ./chapter-resolutions-check.sh
run_phase "check-citations"          ./check-citations.sh
run_phase "run-conformance (Kernel)" ./run-conformance.sh --profile Kernel
run_phase "run-conformance (Core)"   ./run-conformance.sh --profile Core --features grounding
run_phase "run-conformance (Full)"   ./run-conformance.sh --profile Full --features grounding,specialize_io
run_phase "expected-failures-trip"   ./expected-failures-trip.sh
run_phase "check-mechanization"      ./check-mechanization.sh

echo
echo "===================================================="
echo "verify-all summary: $PASS pass, $FAIL fail, $SKIP skip"
echo "===================================================="

if [[ $FAIL -gt 0 ]]; then
  exit 1
fi
exit 0

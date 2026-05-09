#!/usr/bin/env bash
# Smoke-test wrapper for run-conformance.py.
#
# Per spec/20-conformance.md §20.6, this script is a parity-only stub.
# Real comparison happens in run-conformance.py + compare.py.

set -euo pipefail

cd "$(dirname "$0")"

if ! command -v python3 >/dev/null 2>&1; then
  echo "SKIP: python3 not available"
  exit 77
fi

if ! python3 -c "import yaml" 2>/dev/null; then
  echo "SKIP: pyyaml not installed (pip install pyyaml)"
  exit 77
fi

exec python3 run-conformance.py "$@"

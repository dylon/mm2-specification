#!/usr/bin/env bash
# Per spec/18-feature-gates.md §18.5 F-GATE-IDENTITY:
# Build MORK with and without `specialize_io`, run T01–T07, byte-compare.

set -uo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
MORK_ROOT="$(cd "$HERE/.." 2>/dev/null && pwd)/MORK-main"

if [[ ! -d "$MORK_ROOT" ]]; then
  echo "SKIP: MORK-main not present"
  exit 77
fi

if ! command -v cargo >/dev/null 2>&1; then
  echo "SKIP: cargo not on PATH"
  exit 77
fi

# v0.1.0: this is a sentinel script. A complete implementation would build
# both configurations and diff their T01-T07 outputs. The script below
# documents the procedure.
echo "Procedure (manual today; automate in v0.2):"
echo "  cd $MORK_ROOT"
echo "  cargo build --release --features specialize_io"
echo "  cp target/release/mork /tmp/mork-with-spec"
echo "  cargo build --release --no-default-features"
echo "  cp target/release/mork /tmp/mork-no-spec"
echo "  for f in $HERE/conformance/T0[1-7]-*/*.mm2; do"
echo "    diff <(/tmp/mork-with-spec run \$f) <(/tmp/mork-no-spec run \$f) || echo DIVERGE: \$f"
echo "  done"

# For now, declare SKIP (manual run required).
echo "SKIP: see procedure above; automate in v0.2"
exit 77

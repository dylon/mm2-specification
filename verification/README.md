# MM2 Verification Harness

Scripts that validate spec conformance, mechanization integrity, and
cross-reference discipline.

## Top-level

| Script | Purpose |
|--------|---------|
| `verify-all.sh` | Runs every script below and aggregates pass/fail/skip |

## Conformance

| Script | Purpose |
|--------|---------|
| `run-conformance.py` | Primary harness. Runs `mork run` over each `*.mm2` fixture, dumps space, diffs against `.expected.yaml`. Honors profile manifest and feature gates. |
| `run-conformance.sh` | Smoke-test wrapper (parity-only stub; counts as `skip` if Python unavailable). |
| `compare.py` | Canonical-text comparator — parses YAML, sorts space lines, byte-exact diffs. |
| `expected-failures-trip.sh` | Asserts no expected-pass failed AND no expected-failure passed. |

## Mechanization

| Script | Purpose |
|--------|---------|
| `check-mechanization.sh` | `make -C mechanization check-no-admit && make -C mechanization check-axiom-budget` (under `systemd-run` resource limits). |

## Cross-references

| Script | Purpose |
|--------|---------|
| `xref-check.sh` | Every `mork-source-ref:` in `spec/*.md` resolves to a real file:line in MORK-main. |
| `symbol-coverage.sh` | Every §B-listed symbol appears in MORK kernel source (forward direction). |
| `mork-coverage.sh` | Every `extern "C" fn` in `pure.rs` and every kernel sink/source head appears in §B (reverse direction). |

## Surface-language conformance

| Script | Purpose |
|--------|---------|
| `byte-encoding-roundtrip.sh` | 10k random byte sequences round-trip through the textual MM2 parser and serializer; bit-exact identity required (proves §04). |
| `feature-gate-identity.sh` | Builds MORK twice (with and without `specialize_io`), runs T01–T07 against both, asserts byte-identical results (proves §18). |
| `cli-shape-check.sh` | `mork --help`, `mork run --help`, `mork convert --help` snapshots match `docs/specification/examples/cli-help/*.txt`. |

## Stdlib

| Script | Purpose |
|--------|---------|
| `std-mm2-checksum.sh` | SHA-256 of `MORK-main/kernel/resources/std.mm2` matches §H.1 (proves the bundled stdlib is unmodified). |

## Dependencies

- `python3` ≥ 3.10 (for `run-conformance.py`, `compare.py`).
- `pyyaml` (`pip install pyyaml`).
- `coqc` ≥ 8.18 (for mechanization checks).
- `cargo` + `rustup nightly` (for building MORK and FFI shared libraries).
- `sha256sum`, `grep`, `awk`, `bash`.

## How to run

```sh
# Smoke check (no Python required)
./verify-all.sh --quick

# Full pass
./verify-all.sh

# A single suite
python3 run-conformance.py --profile Kernel --suite T01

# Just mechanization
./check-mechanization.sh
```

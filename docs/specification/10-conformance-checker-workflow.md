# Conformance-checker workflow

Informative companion: how to certify that an MM2 implementation is
conformant.

## Prerequisites

- Python 3.10+ with `pyyaml` installed.
- The implementation under test, accessible via a `mork`-equivalent
  binary.
- (Optional) Rocq ≥ 8.18 for mechanization checks.
- (Optional) `cargo` for `feature-gate-identity.sh` and the
  byte-encoding fuzz harness.

## Quick check

```sh
PATH="$YOUR_BIN_DIR:$PATH" verification/verify-all.sh
```

Pass criteria for a conformant impl:
- `verify-all summary: N pass, 0 fail, M skip` for some N ≥ 12 and
  M ≥ 0 (skips for features the impl doesn't declare).
- All declared features' tests pass.

## Per-suite check

```sh
verification/run-conformance.py \
  --profile Full \
  --features grounding,specialize_io \
  --mork /path/to/mork
```

Per-test output: `PASS`, `FAIL`, `SKIP`, `XFAIL`, or `XPASS`.

## What a "conformance claim" includes

| Field | Example value |
|-------|---------------|
| Spec version | `mm2-spec-0.1.0` |
| Profile | `Kernel` / `Core` / `Full` |
| Sub-profile | `ST` (only choice in v0.1.0) |
| Features | `[grounding, specialize_io]` |
| Test summary | `94 pass / 0 fail / 0 skip` |
| Mechanization status | `Coq build clean: 0 Admitted, 0 global Axioms` |
| Diverged tests | `expected_failures: []` (or specific entries with §E.3 ref) |

## What FAILURES mean

| Test result | Interpretation |
|-------------|----------------|
| `PASS` | Implementation matches expected output byte-exactly |
| `FAIL` | Implementation diverges; either fix impl OR add to `expected_failures:` with §E.3 entry |
| `SKIP` | Test gated by feature(s) impl doesn't declare; not a failure |
| `XFAIL` | Test in `expected_failures:` failed as expected; counts as accepted divergence |
| `XPASS` | Test in `expected_failures:` unexpectedly passed; **REGRESSION** — fail-fast |

## Diverged test workflow

If your impl diverges from a fixture:
1. **Inspect the divergence.** Compare YAML expected vs.
   `mork run` actual, byte-by-byte.
2. **Decide:** is the divergence a spec ambiguity (spec PATCH), an
   impl bug (fix impl), or an accepted divergence (add to
   `expected_failures:`)?
3. **For accepted divergence:** add to your local profile manifest's
   `expected_failures:` AND open a PR to spec-side §E.3 documenting
   the divergence.
4. **For spec ambiguity:** open a PR with PATCH proposal +
   `expected_failures:` entry.

## Verifying the mechanization

```sh
verification/check-mechanization.sh
```

Pass criteria:
- `make check-no-admit` exits 0 (zero `Admitted.`).
- `make check-axiom-budget` exits 0 (zero global `Axiom`).

If your impl's mechanization adds Admitted or Axioms, it cannot
claim mm2-spec-0.1.0 conformance. Add a Hypothesis inside a
`Section` if you need to parameterize over an external assumption.

## Verifying citations

```sh
verification/check-citations.sh
```

Pass criteria: every `Parameter` and `Hypothesis` in the
mechanization has a citation entry in `mechanization/PROOF_LOG.md`
backed by either:
- A specific MORK source `file:line` reference, OR
- An industry-standard publication (Appel, Software Foundations,
  Coq stdlib lemma name).

## Verifying chapter Open issues

```sh
verification/chapter-resolutions-check.sh
```

Pass criteria: no chapter has an "Open issues" section (every
former Open issue has been resolved or migrated to §E.3).

## Verifying CLI shape

```sh
verification/cli-shape-check.sh
```

Pass criteria: `mork --help`, `mork run --help`, `mork convert --help`,
`mork bench --help`, `mork test --help` produce output identical to
the snapshots in `docs/specification/examples/cli-help/*.txt`. If
your impl's CLI differs (e.g., extra flags), bootstrap by deleting
the snapshots; re-running the script writes fresh ones. Then
manually review for spec compliance.

## Verifying stdlib integrity

```sh
verification/std-mm2-checksum.sh
```

Pass criteria: SHA-256 of `MORK-main/kernel/resources/std.mm2`
matches §H.1.

For non-MORK implementations: ship `std.mm2` byte-identical or
re-pin §H.1 to your impl's checksum (this requires a spec PATCH).

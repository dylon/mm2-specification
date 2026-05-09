# §19 — Bisimilarity

This chapter specifies the equivalence relation that defines what
"two MM2 programs are observably the same" means. The bisimilarity
criterion is the basis for the conformance suite (§20).

## 19.1 Observation tuple [N]

For a program `P` and an initial space `Σ₀`, the **observation tuple**
is

```
   obs(P, Σ₀)  :=  ⟨ Σ_f , stdout, stderr, terminates, exit_code ⟩
```

Where:

- `Σ_f` is the final space after the rewrite loop terminates (§07).
- `stdout` is the byte sequence written to standard output (§5.5).
- `stderr` is the byte sequence written to standard error.
- `terminates ∈ {true, false}` is `true` iff the loop reached
  `SCH-HALT-EMPTY` (§7.4) within the step budget.
- `exit_code ∈ ℤ` is the process exit code (§12.7).

## 19.2 B-EQUIV [N]

```
                  Σ_f^{(1)} = Σ_f^{(2)}                              (byte-equal)
                  stdout^{(1)} = stdout^{(2)}                        (byte-equal)
                  terminates^{(1)} = terminates^{(2)}
                  exit_code^{(1)} = exit_code^{(2)}                  (both 0 or both ≠ 0)
                ──────────────────────────────────────────── (B-EQUIV)
                  obs(P₁, Σ₀) ≃ obs(P₂, Σ₀)
```

Two programs are bisimilar over `Σ₀` iff their observation tuples
agree on `Σ_f` (byte-exact final space), `stdout`, `terminates`, and
`exit_code` class.

`stderr` is **not** part of the equivalence (per §19.4).

## 19.3 B-DET-OBS [N]

```
                  P is a single MM2 program
                  Σ₀ is a fixed initial space
                  steps_budget B is fixed
                  features F are fixed
                ──────────────────────────────────────────── (B-DET-OBS)
                  obs(P, Σ₀, B, F) is a function (deterministic)
```

For a single program over a single environment, the observation
tuple is uniquely determined. This follows from §11 `D-DET-MM2`.

## 19.4 B-OBS-CHANNEL [N]

The observation channels in §19.1 are partitioned:

| Channel | Compared in conformance? |
|---------|--------------------------|
| `Σ_f` | YES (byte-exact) |
| `stdout` | YES (byte-exact) |
| `terminates` | YES |
| `exit_code` | YES (zero vs. nonzero only) |
| `stderr` | NO (informational only) |

Tests MUST NOT depend on stderr content. Implementations MAY use
stderr for logging, panic messages, or telemetry without affecting
conformance.

## 19.5 Stronger than MeTTa-spec [I]

MeTTa-spec §19 defines bisimilarity as multi-set equivalence over the
finished list — two programs may produce the same atoms in different
orders and still be bisimilar.

MM2's bisimilarity is **byte-exact**: the lex-byte enumeration of
`Σ_f` is unique, so two implementations that differ in enumeration
order are NOT bisimilar. This stronger criterion is achievable
because MM2's deterministic scheduler (§07) and total lex order
(§5.3) leave no permutation freedom.

## 19.6 Conformance test interface [N]

Each conformance fixture (§20.5) declares an expected observation
tuple. The harness:

1. Runs `mork run <fixture>.mm2` to produce `(Σ_observed,
   stdout_observed, terminates_observed, exit_code_observed)`.
2. Compares against `<fixture>.expected.yaml` using §B-EQUIV.
3. Reports pass / fail / skip per `F-GATE-DECL` (§18.2).

`stderr_observed` is captured but not compared (§19.4).

## 19.7 Worked equivalence [I]

Two programs:

```mm2
;; P_A
(exec 0 (, (foo $x)) (, (bar $x)))
(foo 1) (foo 2)
```

```mm2
;; P_B (equivalent to P_A)
(foo 1) (foo 2)
(exec 0 (, (foo $x)) (, (bar $x)))
```

Both have the same `Σ₀ = { (foo 1), (foo 2), (exec 0 …) }`. Both
fire the rule once, producing `Σ_f = { (foo 1), (foo 2), (bar 1),
(bar 2) }`. `obs(P_A, ε) ≃ obs(P_B, ε)`.

A non-equivalent program:

```mm2
;; P_C (NOT equivalent to P_A — extra fact)
(exec 0 (, (foo $x)) (, (bar $x)))
(foo 1) (foo 2) (extra)
```

`Σ_f^{P_C} = { (foo 1), (foo 2), (bar 1), (bar 2), (extra) }`,
which differs from `Σ_f^{P_A}`. So `obs(P_A, ε) ≢ obs(P_C, ε)`.

## 19.8 Source reference [I]

| Definition | MORK location |
|------------|---------------|
| `Dump` (final space byte-emit) | `MORK-main/kernel/src/main.rs:dump_*_sexpr` |
| Exit code path | `MORK-main/kernel/src/main.rs:5762+` |

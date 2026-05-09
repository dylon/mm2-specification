# §07 — Scheduler ★

This chapter specifies how the MM2 runtime selects which `(exec …)`
rule fires next, and when the rewrite loop terminates.

## 7.1 The exec sub-trie [N]

All `(exec …)` rules in the space share a common byte-stream prefix
fixed by §6.1. Specifically, every encoded rule begins with

```
   PREFIX  =  [ Arity(4)  ;  SymbolSize(4)  ;  'e'  ;  'x'  ;  'e'  ;  'c' ]
           =  [ 0x04, 0xC4, 0x65, 0x78, 0x65, 0x63 ]
```

(6 bytes total). The set of encoded rules is therefore a contiguous
sub-trie of the space identified by this prefix.

```
                  Σ_exec  :=  { B ∈ Σ : B starts with PREFIX }
                ──────────────────────────────────────────── (SCH-EXEC-SUBTRIE)
                  Σ_exec is the sub-set of Σ that contains rules
```

> **Source reference [I].**
> `MORK-main/kernel/src/space.rs:1719` defines the constant `PREFIX`.

## 7.2 Locus [N]

The **locus** `ℓ` of a rule is its second child — the atom appearing
between `exec` and the pattern tuple. The locus MUST contain no
variables:

```
                  e = Expr(⟨ Sym("exec"), ℓ, π̂, τ̂ ⟩)
                ──────────────────────────────────── (SCH-LOC-NOVAR)
                  fv(ℓ) = ∅
```

Conformant implementations MUST detect a violation of `SCH-LOC-NOVAR`
and silently drop the malformed rule (see §C tier-1 silent-log-drop
class; promoted to tier-2 (Error …) atom in v0.2.0).

The locus is opaque to the scheduler: it is interpreted purely by its
encoded byte order. Programmer-level idioms for shaping the locus
(Peano-encoded counters, `clocked`, `MACRO_EXPAND`, `repeat`) are
documented in §17.

## 7.3 Dequeue order [N]

### SCH-LEX-ORDER [N]

```
                  Σ_exec ≠ ∅
                  e* := the lex-byte-smallest element of Σ_exec
                ──────────────────────────────────────────── (SCH-LEX-ORDER)
                  next-fired-rule(Σ) = e*
```

The scheduler dequeues the **lex-byte-smallest** rule from `Σ_exec`.
Lex byte order is the same total order used for `Dump` (§5.3).

This is a TOTAL order (every two distinct encoded atoms are
comparable), so the scheduler is **deterministic** — no two distinct
runs of the same program can disagree on which rule fires next.

### SCH-DEQUEUE [N]

```
                  e* = next-fired-rule(Σ)
                ─────────────────────────────────────────── (SCH-DEQUEUE)
                  Σ_step := Σ ∖ { e* } ;
                  Σ_step is the space passed to R-EXEC-FIRE
```

The scheduler removes `e*` from the space BEFORE the rule fires (per
§6.5 `R-RULE-CONSUME`). Pattern matching in §6.2 thus sees `Σ_step`,
not `Σ`.

## 7.4 Halt conditions [N]

### SCH-HALT-EMPTY [N]

```
                  Σ_exec = ∅
                ─────────────────────────────────────── (SCH-HALT-EMPTY)
                  scheduler halts with final space Σ
```

When no `(exec …)` rule remains, the rewrite loop terminates and the
runner emits the final space (§5.5).

### SCH-STEPCAP [N]

```
                  done = N  (number of steps already executed)
                  N ≥ steps-budget
                ──────────────────────────────── (SCH-STEPCAP)
                  scheduler halts with final space Σ
```

The runner's `--steps` flag (§12.2.3) imposes a budget. When the
budget is exhausted, the loop terminates regardless of remaining
rules in `Σ_exec`. Default budget: `1_000_000_000_000_000` (effectively
unbounded for short-lived programs).

## 7.5 The metta_calculus loop [N]

The complete scheduler loop:

```
   metta_calculus(Σ₀, steps_budget):
       Σ ← Σ₀
       done ← 0
       while done < steps_budget:
           if Σ_exec is empty:           // SCH-HALT-EMPTY
               break
           e* ← lex-byte-smallest(Σ_exec)   // SCH-LEX-ORDER
           Σ_step ← Σ ∖ { e* }              // SCH-DEQUEUE / R-RULE-CONSUME
           Σ ← apply R-EXEC-FIRE to e* over Σ_step   // §6
           done ← done + 1
       return (Σ, done)
```

> **Source reference [I].**
> `MORK-main/kernel/src/space.rs:1717-1748` implements
> `metta_calculus`. The inner loop is exact pseudocode of the spec.

## 7.6 Determinism [N]

The combination of `SCH-LEX-ORDER` and `R-EXEC-FIRE` (§6) gives MM2 a
**byte-exact deterministic** semantics:

```
                  Same Σ₀, same steps_budget
                ──────────────────────────────────── (D-SCH-DET)
                  metta_calculus(Σ₀, steps_budget) is functional
                  (i.e., produces a unique (Σ, done) up to byte-equality)
```

This is stronger than MeTTa's permutation-equivalence determinism: two
runs of the same MM2 program over the same initial space and the same
step budget produce **byte-identical** observations.

Proof and discussion: §11 `D-DET-MM2`.

## 7.7 Timing instrumentation [N]

When the runner is invoked with `--timing` (§12.2.4), the scheduler
inserts a `(timing <rule> <step-index> <nanoseconds>)` atom into the
space immediately after each rule fires. The `<step-index>` is the
0-based count of completed firings; `<nanoseconds>` is the elapsed
wall-time of `R-EXEC-FIRE` in nanoseconds, encoded as ASCII decimal
in a Symbol atom.

```
                  --timing flag set
                  e* fires at step k taking d ns
                ───────────────────────────────────────────── (SCH-TIMING)
                  Σ ▷ Insert ((timing e* k_decimal d_decimal))
```

Timing atoms are observable and SHOULD be filtered out of conformance
comparisons that don't care about timing.

## 7.8 Resolutions [I]

- **Locus typing.** **Resolved.** The locus is normatively opaque
  bytes for v0.1.0 (§7.2). §17 documents idiomatic loci
  informatively. v0.2.0 MAY introduce a typed priority lattice; see
  §E.3.
- **Step-budget semantics.** **Normative for v0.1.0.** When the
  budget is exhausted with rules still pending, the program
  silently caps and returns the partial result. v0.2.0 MAY add a
  "rules-pending" diagnostic atom; see §E.3.
- **Reflective rules / termination.** **Normative for v0.1.0.**
  Termination is undecidable; the spec accepts this without
  bounding rule re-emission. §17 documents the idiom catalogue
  informatively.

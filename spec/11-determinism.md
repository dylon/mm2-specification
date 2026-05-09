# §11 — Determinism

MM2 is **byte-exact deterministic**: two runs of the same program
against the same initial space and the same step budget produce
byte-identical final spaces and observation sequences.

This is stronger than MeTTa's permutation-equivalence determinism (cf.
`metta-specification` §D.1 `D-DET-MOD-PERM`), which permits
multi-set-equal but order-different finished lists. MM2's
determinism arises from the total lex byte order on encoded atoms
(§5.3) combined with the rule-consume / lex-dequeue scheduler (§07).

## 11.1 D-DET-MM2 [N]

```
                  P₁, P₂ are two MM2 programs with identical source bytes
                  Σ₀ is identical (same insertion sequence, same aux-paths)
                  steps-budget B is identical
                  feature flags are identical
                ──────────────────────────────────────────── (D-DET-MM2)
                  metta_calculus(parse(P₁), Σ₀, B)  =
                  metta_calculus(parse(P₂), Σ₀, B)   (byte-equal)
```

The output is byte-identical: same final space `Σ_f`, same `done`
count, same stdout, same exit code.

**Proof (informal sketch).** By induction on `done`:

- Base: `done = 0`. Both runs start from `Σ₀`, empty `done`. Trivial.
- Step: assume both runs have produced byte-identical state at
  `done = k`. Then:
  - The `Σ_exec` sub-trie is byte-identical (since `Σ` is).
  - `lex-byte-smallest(Σ_exec)` returns the same encoded atom by
    `SCH-LEX-ORDER` (§07).
  - `R-EXEC-FIRE` over the same rule and same space produces the
    same effects, since:
    - Pattern matching is deterministic (§08; matchers walk the trie
      in fixed lex order).
    - Bindings-set `Θ` is enumerated in fixed lex byte order (the
      iteration order of `ProductZipper`).
    - Sink/source dispatch is deterministic (§09, §10).
  - `Σ' = Σ ∖ { e* } ▷ E` is therefore byte-identical between the
    two runs.
- Therefore the state at `done = k+1` is byte-identical, and so on.
- The loop terminates at the same `done` value (either by
  `SCH-HALT-EMPTY` reached at the same step, or by `SCH-STEPCAP` at
  the same `B`).

A mechanized version is in `mechanization/Determinism.v` as theorem
`det_mm2`, which depends on the `Scheduler.v` axiom
`trie_lex_stability` (PathMap-internal property).

## 11.2 D-LEX-STABLE [N]

The lex byte order over encoded atoms is a TOTAL order. Concretely:

```
                  B₁, B₂ ∈ ByteSeq,  B₁ ≠ B₂
                ──────────────────────────────── (D-LEX-STABLE)
                  exactly one of  B₁ < B₂  or  B₂ < B₁  holds
```

This is the standard lex order over `[u8]`: shorter strings precede
their proper extensions; otherwise the comparison is byte-by-byte.
Conformant implementations MUST observe this order — e.g., when
dumping the space, when iterating `Σ_exec`, when enumerating
bindings.

## 11.3 D-NO-CONFLUENCE [I]

MM2 is NOT confluent in the rewriting sense: a rule that re-adds
itself can run forever, and the order in which rules fire affects
which other rules become applicable. The deterministic scheduler
(§07) makes the order canonical, but two different rule loci
produce different final spaces:

```
   P_A:  (exec 0 (, (foo $x))  (, (bar $x)))
   P_B:  (exec 1 (, (foo $x))  (, (bar $x)))   ;; same rule, different locus
```

Both programs reach the same final space when run individually. But
in a program that combines them with a competing rule:

```
   (exec 0 (, (foo $x))  (, (a $x)))
   (exec 1 (, (foo $x))  (, (b $x)))
   (foo 1) (foo 2)
```

The locus-`0` rule fires before the locus-`1` rule (lex order), so
both `(a 1)` and `(a 2)` are added first; then the locus-`1` rule
fires on the (already-fired) state of the space — but `(foo 1)` and
`(foo 2)` are still present (rules consume themselves, not their
matches), so `(b 1)` and `(b 2)` are also added. The final space
is `{(a 1), (a 2), (b 1), (b 2), (foo 1), (foo 2)}`. With the loci
swapped, the same final space results — but only because the rules
don't interact via their templates.

A non-confluence example: a rule that removes its own pattern.

```
   (exec 0 (, (foo $x))  (O (- (foo $x))))
   (exec 1 (, (foo $x))  (, (bar $x)))
   (foo 1)
```

Locus-0 fires first: removes `(foo 1)`. Then locus-1 fires: pattern
match against `(foo $x)` finds nothing, so `(bar 1)` is NOT added.
With loci swapped: locus-1 fires first, adds `(bar 1)`; then locus-0
fires, removes `(foo 1)`. Final spaces differ:

| Order | Final space |
|-------|-------------|
| locus-0 first | `{}` (rules consumed, `(foo 1)` removed, no `(bar 1)`) |
| locus-1 first | `{(bar 1)}` |

The deterministic scheduler resolves this by always choosing the
lex-smaller locus first; the choice of locus encoding therefore IS a
semantic decision.

## 11.4 Conformance test profile [N]

The `T06-scheduler` directory contains test fixtures designed to
expose non-determinism. Conformant implementations MUST produce
byte-identical observations across:

- Repeated runs of the same fixture.
- Identical fixtures parsed from byte-identical sources.
- Builds with and without `specialize_io` (§18.5).

`verification/feature-gate-identity.sh` automates the third check.

## 11.5 Source reference [I]

| Property | MORK location |
|----------|---------------|
| Lex-byte total order | `pathmap` crate's `to_next_val()` walker |
| Rule dequeue order | `MORK-main/kernel/src/space.rs:1721-1727` |
| Rule consumption | `MORK-main/kernel/src/space.rs:1726` |
| `transform_multi_multi_*` enumeration | `MORK-main/kernel/src/space.rs:1327-1674` |

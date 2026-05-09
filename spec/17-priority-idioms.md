# §17 — Priority-locus idioms [I]

This chapter is **informative**. It documents programmer idioms used
in MORK example programs (and the MORK kernel's own benchmarks) for
shaping the rule-locus `ℓ` (§7.2) so that the lex-byte-order
scheduler (§07 `SCH-LEX-ORDER`) produces the desired firing
sequence.

The locus is opaque to the kernel: any atom (Symbol, Variable-free
Expression) is acceptable. By choosing the locus's bytes carefully,
programmers control the firing order without any priority-queue
machinery.

## 17.1 Why idioms? [I]

The lex-byte total order on encoded atoms gives MM2 fully
deterministic scheduling (§11). But it also means programmers must
understand byte-level lex order to predict firing sequences.

Because numbers like `10` and `2` compare lex-byte as `10 < 2` (since
`'1' = 0x31 < '2' = 0x32`), naive numeric loci behave
counterintuitively. The idioms in this chapter are workarounds for
that.

## 17.2 P-LOC-LEXORDER (informative summary) [I]

```
                  ℓ₁ < ℓ₂  in lex byte order
                ─────────────────────────────────────────── (P-LOC-LEXORDER)
                  rule with locus ℓ₁ fires before rule with locus ℓ₂
                  (both rules in the same Σ_exec)
```

The complete order is given by §7.3 `SCH-LEX-ORDER`; this informal
summary makes the consequence explicit.

## 17.3 Plain-Symbol locus [I]

The simplest idiom: use a single symbol like `0`, `1`, `start`,
`end`. Firing order then follows ASCII byte order:
`0 < 1 < … < 9 < … < a < b < … < z`. This works for small numbers of
phases; `0`, `1`, `2`, `3` (single-digit) are correctly ordered.

```mm2
(exec 0 (, (input $x))     (, (phase-1 $x)))
(exec 1 (, (phase-1 $x))   (, (phase-2 $x)))
(exec 2 (, (phase-2 $x))   (, (phase-3 $x)))
```

For more than 10 phases, this idiom breaks down (`10 < 2` lex).

## 17.4 P-MACRO-EXP — Macro expansion staging [I]

For programs with many ordered phases, a tuple wrapper provides a
hierarchical locus:

```
                  ℓ = ((MACRO_EXPAND k))                     (k a Peano-encoded counter)
                ─────────────────────────────────────────── (P-MACRO-EXP)
                  rules with smaller k fire first
                  (lex-order on Peano payload)
```

Used in `decision_tree_learning.mm2:55-66`, where the macro expansion
counter sequences ~12 algorithmic stages.

## 17.5 P-CLOCKED — Clock-driven self-rescheduling [I]

For programs that must fire continuously (until a halt condition):

```
                  ℓ = (clocked $ts)                         (where $ts is a Peano-step)
                  rule template re-emits (exec (clocked (S $ts)) …)
                ─────────────────────────────────────────── (P-CLOCKED)
                  rule fires once per step;  lex order on Peano payload
                  ensures the next clock tick fires after this one's effects
```

Used in `counter_machine_5.mm2:68-73`. The reflective rule consumes
itself (§6.5 `R-RULE-CONSUME`) and re-emits with `(S $ts)` — the
Peano-successor — so that subsequent firings are lex-greater.

## 17.6 P-REPEAT — Continuous-fire idiom [I]

For programs that drive a fixpoint computation:

```
                  ℓ = repeat                                 (literal symbol)
                  rule template re-emits (exec repeat …) verbatim
                ─────────────────────────────────────────── (P-REPEAT)
                  rule fires repeatedly until its pattern matches no atoms
```

Used in `odd_even_sort.mm2:14-15`. Termination relies on the rule's
pattern eventually failing to match (e.g., when sort is complete).

## 17.7 P-LOC-PEANO — Peano counter loci [I]

Two Peano forms are common:

- `Z` = zero, encoded as the symbol `Z` (single byte).
- `(S <n>)` = successor of `n`, encoded as `Expr(⟨Sym("S"), n⟩)`.

The lex-byte order on Peano-encoded loci is consistent with
mathematical order:

```
   Z < (S Z) < (S (S Z)) < (S (S (S Z))) < …
```

(byte-by-byte: each `(S …)` adds an `Arity(2) SymbolSize(1) S` prefix
that is lex-smaller than `Z`'s encoding alone in the appropriate
position).

Used in `ancestor.mm2`, `counter_machine_5.mm2`, and many MORK
benchmark programs.

## 17.8 Mixed loci [I]

Loci can mix Symbol heads with sub-expression detail:

```
   ((priority Z) some-tag)
   ((priority (S Z)) some-tag)
   ((priority (S (S Z))) some-tag)
```

This produces a structured priority where the outer Symbol head
groups related rules and the inner Peano counter sequences them.
`ip_sudoku.mm2:51-65` uses such a structured locus to encode "phase
4, sub-step 5" as `(4 5)` (which lex-orders correctly only because
`4 < 5` as single-digit symbols).

## 17.9 Anti-pattern: numeric loci > 9 [I]

Direct decimal symbols `10`, `11`, …, `99` lex-order as
`10 < 11 < 100 < 11 < 12 < … < 99`, NOT as `10 < 11 < 12 < … < 99`.
Programs using numeric loci larger than 9 SHOULD prefer Peano
encoding (§17.7) or zero-padded fixed-width decimals (`010`, `011`, …).

## 17.10 Resolutions [I]

- **Typed locus lattice.** **Deferred to v0.2.0.** v0.1.0 keeps
  the locus opaque per §7.2; idioms documented here are
  informative.
- **Locus-equality determinism.** **Resolved.** If two distinct
  rules have the same locus, lex-byte order on the entire encoded
  rule (not just the locus) determines firing order. This is
  documented in §7.3 SCH-LEX-ORDER and is normative for v0.1.0.

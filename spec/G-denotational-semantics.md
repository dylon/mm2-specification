# §G — Denotational semantics [I]

This appendix is **informative**. It provides a parallel formulation
of the §06–§07 operational semantics in a denotational style. The
adequacy theorem `G-ADEQ` connects the two formulations.

## §G.1 Domain [I]

Let `Atom` be the set of all valid MM2 atoms (per §03).
Let `ByteSeq` be the set of all valid MM2 byte sequences
(per §04). The encoding `encode : Atom → ByteSeq` is
injective (§4.7); we therefore identify `Atom` with `ByteSeq` for
the rest of this appendix.

A **space** `Σ ∈ Pow(Atom)` is a subset of atoms.

A **rule** is an atom `e = Expr(⟨Sym("exec"), ℓ, π̂, τ̂⟩)`. Let
`Rules(Σ)` denote the subset of `Σ` consisting of rules.

## §G.2 Binding-set semantics [I]

Define the abstract binding-set operator:

```
   ⟦π̂⟧_Σ : Pow(Atom) → Pow(Bindings)
   ⟦π̂⟧_Σ  :=  { θ : θ ∈ MultiMatch(Σ, π̂) }
```

per §08 `M-MULTI`. This is the set of all bindings that satisfy the
pattern tuple against the space.

Define the **rule effect**:

```
   ⟦e⟧ : Pow(Atom) → Pow(Atom)
   ⟦e⟧(Σ)  :=  (Σ ∖ {e})  ∪  ⟦τ̂⟧(⟦π̂⟧_{Σ ∖ {e}})
```

where `⟦τ̂⟧(Θ)` is the set of atoms produced by applying every
binding in `Θ` to every template in `τ̂` and inserting (per §6.3
`R-TPL-CC`) or routing through sinks (per §6.3 `R-TPL-CO`).

## §G.3 Step function [I]

Define the **step function**:

```
   step : Pow(Atom) → Pow(Atom) ∪ {⊥}
   step(Σ)  :=  ⟦e*⟧(Σ)   if   Rules(Σ) ≠ ∅,  e* := lex-min(Rules(Σ))
              =  ⊥        otherwise   (no rules left)
```

The step function is a partial function on spaces. `⊥` represents
the halted state.

## §G.4 Multi-step iteration [I]

Define multi-step:

```
   step^0(Σ) := Σ
   step^{n+1}(Σ) := step(step^n(Σ))   if   step^n(Σ) ≠ ⊥
                 :=  ⊥                   otherwise
```

The denotational semantics of running a program `P` with step budget
`B` is:

```
   ⟦P⟧_B(Σ₀) :=  least n ≤ B such that step^n(Σ₀) is defined and
                                       step^{n+1}(Σ₀) = ⊥
                 (the final space)
```

If no such `n` exists, `⟦P⟧_B(Σ₀) = step^B(Σ₀)` (the budget-capped
result).

## §G.5 Adequacy [I]

### G-ADEQ [I]

```
                  P is a program
                  Σ₀ is an initial space
                  B is a step budget
                ──────────────────────────────────────────── (G-ADEQ)
                  ⟦P⟧_B(Σ₀)  =  metta_calculus(P, Σ₀, B).Σ_f
```

The denotational `⟦P⟧_B` agrees with the operational result of
`metta_calculus` (§07).

**Mechanization.** `mechanization/Adequacy.v` (planned for v0.1.0
release; theorem `adequacy_step`).

## §G.6 Monotonicity [I]

The step function is NOT monotone in general (rules can remove
atoms). However, restricted to programs that use only the `+` sink
(no `-` removal), `step` is monotone:

```
                  P uses only (+ ...) sinks (no -, no removal)
                ────────────────────────────────────────── (G-MONOTONE-PURE-+)
                  step  is monotone : Σ ⊆ Σ'  ⟹  step(Σ) ⊆ step(Σ')
```

For such programs, the multi-step iteration is a Kleene-style
fixpoint, and the result `⟦P⟧_∞(Σ₀)` is the least fixpoint of
`step` containing `Σ₀`.

## §G.7 Set-monoid model [I]

A space is a **set** under union (`∪`); union is associative,
commutative, idempotent, with `∅` as identity. So `(Pow(Atom), ∪,
∅)` is a commutative idempotent monoid.

The `+` sink corresponds to `Σ ∪ {(θ · template)}`. The `-` sink
corresponds to `Σ ∖ {(θ · template)}`. Together they form a
Boolean-algebraic action on the space.

The denotational picture is therefore: each rule is a partial
endofunction on `Pow(Atom)`; the program is a sequence of these
applied in lex-byte order; the result is the iterated composition
up to fixpoint or budget exhaustion.

## §G.8 Resolutions [I]

- **Domain theory for FFI.** **Deferred to v0.2.0.** v0.1.0
  treats FFI errors as silent drops in the operational
  semantics; a proper denotational lift to a partial function space
  with ⊥-propagation is reserved; see §E.3.
- **Trace semantics.** **Deferred to v0.2.0.** v0.1.0 specifies
  only the final-space denotation. A trace semantics over
  intermediate spaces is informative-only; see §E.3.

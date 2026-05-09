# §06 — Rewrite semantics ★

This chapter specifies the single rewrite directive of MM2: `(exec
<loc> <patterns> <templates>)`. All MM2 programs reduce by repeatedly
applying this directive; the scheduling (which rule fires next) is
the subject of §07.

## 6.1 Rule shape [N]

A **rule** is an atom of arity 4 whose head is the symbol `exec`:

```
                  e = Expr(⟨ Sym("exec"), ℓ, π̂, τ̂ ⟩)
                  fv(ℓ) = ∅
                  π̂ = Expr(⟨ Sym(p), π₁, …, πₙ ⟩),  p ∈ {",", "I"},  n ≥ 1
                  τ̂ = Expr(⟨ Sym(t), τ₁, …, τₘ ⟩),  t ∈ {",", "O"},  m ≥ 1
                ─────────────────────────────────────────────────────────── (R-RULE-SHAPE)
                  e is a well-formed rule with locus ℓ,
                  pattern functor p, n patterns,
                  template functor t, m templates
```

- `ℓ` is the **locus** — an arbitrary atom (Symbol, Variable, or
  Expression) used by the scheduler to order rules. `ℓ` MUST contain
  no variables (§7.2).
- `π̂` is the **pattern tuple** — an arity-`(n+1)` expression whose
  head is either the symbol `,` or `I`, followed by `n` pattern atoms
  `π₁, …, πₙ`.
- `τ̂` is the **template tuple** — an arity-`(m+1)` expression whose
  head is either the symbol `,` or `O`, followed by `m` template
  atoms `τ₁, …, τₘ`.

A rule with malformed shape (e.g., locus has free variables, pattern
functor is something other than `,` or `I`, empty pattern or template
tuple) MUST be silently dropped — see §C.2 silent-log-drop class.
v0.2.0 reserves first-class `(Error …)` atoms for these conditions.

> **Source reference [I].**
> `MORK-main/kernel/src/space.rs:1676-1714` (`interpret`) implements
> rule recognition and dispatch.

## 6.2 Pattern functor [N]

The pattern functor `p` selects whether each pattern `πᵢ` matches
against the **space** directly (`p = ","`) or via a **source head
dispatch** (`p = "I"`).

### R-PAT-CC [N]

```
                  p = ","
                  for each i ∈ {1, …, n}:  σᵢ ∈ MatchSpace(Σ, πᵢ)
                  σ₁ ⊕ σ₂ ⊕ … ⊕ σₙ ⇒ Θ
                ──────────────────────────────────────────────── (R-PAT-CC)
                  ⟨ Σ, π̂, p = "," ⟩  yields  Θ
```

Each `σᵢ` is a candidate binding from matching the `i`-th pattern
against the space (§08); they are then merged across all `n` patterns
into a bindings-set `Θ` (the conjunctive natural join).

### R-PAT-IC [N]

```
                  p = "I"
                  for each i ∈ {1, …, n}:
                      πᵢ = Expr(⟨ Sym(h), args… ⟩)  with  h ∈ SrcHeads (§09.1)
                      σᵢ ∈ SourceMatch(Σ, h, args…)
                  σ₁ ⊕ … ⊕ σₙ ⇒ Θ
                ──────────────────────────────────────────────── (R-PAT-IC)
                  ⟨ Σ, π̂, p = "I" ⟩  yields  Θ
```

Each `πᵢ` is required to be an expression whose head is a registered
source-head symbol (§09.1: `BTM`, `ACT`, `==`, `!=`, `z3`). The
source-head's matcher `SourceMatch` is invoked instead of generic
space matching.

A pattern functor `p ∈ {",", "I"}` can be **mixed**: `p = ","` allows
the patterns to be ordinary atoms matched against the space; `p = "I"`
requires the patterns to be source-head expressions.

## 6.3 Template functor [N]

The template functor `t` selects whether each template `τⱼ` is
**inserted** into the space directly (`t = ","`) or routed to a
**sink head** (`t = "O"`).

### R-TPL-CC [N]

```
                  t = ","
                  for each j ∈ {1, …, m}, for each θ ∈ Θ:
                      Insert (θ · τⱼ) into Σ
                ──────────────────────────────────── (R-TPL-CC)
                  ⟨ Σ, τ̂, t = ",", Θ ⟩  inserts m·|Θ| atoms
```

Each binding `θ ∈ Θ` is applied to each template `τⱼ` and the result
inserted into the space (per §05 `SP-INSERT`).

### R-TPL-CO [N]

```
                  t = "O"
                  for each j ∈ {1, …, m}:
                      τⱼ = Expr(⟨ Sym(h), args… ⟩)  with  h ∈ SinkHeads (§10.1)
                      for each θ ∈ Θ:
                          SinkApply(Σ, h, args…, θ)
                ──────────────────────────────────────────────── (R-TPL-CO)
                  ⟨ Σ, τ̂, t = "O", Θ ⟩  applies m·|Θ| sink effects
```

Each `τⱼ` is required to be an expression whose head is a registered
sink-head symbol (§10.1: `+`, `-`, `U`, `AU`, `head`, `count`, `hash`,
`sum`, `fsum`, `fmin`, `fmax`, `fprod`, `and`, `ACT`, `pure`, `wasm`,
`z3`). The sink-head's effect operator `SinkApply` is invoked
instead of generic space insertion.

## 6.4 Rule fire [N]

Combining the pattern and template phases:

### R-EXEC-FIRE [N]

```
                  e = Expr(⟨ Sym("exec"), ℓ, π̂, τ̂ ⟩) ∈ Σ
                  ⟨ Σ, π̂, p ⟩  yields  Θ                    (§6.2)
                  ⟨ Σ ∖ { e }, τ̂, t, Θ ⟩  has effects E       (§6.3)
                ──────────────────────────────────────────────── (R-EXEC-FIRE)
                  Σ ▷ e → (Σ ∖ { e }) ▷ E
```

The rule firing has three steps:

1. **Match** patterns against the space, computing `Θ` (§6.2).
2. **Consume** the rule itself: remove `e` from the space (§6.5).
3. **Apply** the templates to each binding `θ ∈ Θ`, mutating the
   space accordingly (§6.3).

The rule is **consumed** by step 2 — that is, after firing, the rule
atom no longer appears in the space. A rule that wishes to fire
repeatedly MUST re-add itself in its own template phase.

## 6.5 Rule consumption [N]

### R-RULE-CONSUME [N]

```
                  e ∈ Σ  is a rule (per R-RULE-SHAPE)
                  Σ ▷ e → Σ' ▷ E  per R-EXEC-FIRE
                ──────────────────────────────────────────── (R-RULE-CONSUME)
                  e ∉ Σ' (rule is consumed before templates run)
```

This is a defining feature of MM2's rewrite calculus and distinguishes
it from datalog-style fixpoint semantics. A rule that is intended to
fire continuously must explicitly re-emit itself, e.g. via a template:

```
(exec 0
  (, (parent $x $y))
  (,
    (ancestor $x $y)
    (exec 0 (, (parent $x $y)) (, (ancestor $x $y) (exec 0 ...))))) 
```

Programmer idioms for re-emission (`clocked`, `repeat`, `MACRO_EXPAND`)
are covered in §17.

## 6.6 Four (pattern, template) combinations [N]

The four combinations of `(p, t)` lower to four kernel operations:

| `p` | `t` | Kernel method | Semantics |
|-----|-----|---------------|-----------|
| `","` | `","` | `transform_multi_multi_` | All patterns match the space; all templates insert into the space |
| `"I"` | `","` | `transform_multi_multi_i` | Patterns are source-head dispatched; templates insert into the space |
| `","` | `"O"` | `transform_multi_multi_o` | Patterns match the space; templates are sink-head dispatched |
| `"I"` | `"O"` | `transform_multi_multi_io` | Patterns are source-head dispatched; templates are sink-head dispatched |

Under the `specialize_io` feature (§18.5; default ON in MORK), each
combination uses its specialized kernel method. Under
`#[cfg(not(feature = "specialize_io"))]`, all four combinations
collapse to `transform_multi_multi_io` parameterized by two boolean
flags `(no_source, no_sink)`. **The two builds MUST produce
byte-identical observations** (§18.5 `F-GATE-IDENTITY`).

> **Source reference [I].**
> `MORK-main/kernel/src/space.rs:1696-1710` (the dispatch match).
> `transform_multi_multi_*` definitions follow at lines 1327-1674.

## 6.7 Resolutions [I]

- **Empty pattern / empty template.** **Normative for v0.1.0.**
  Rules with empty pattern or template tuples are silently dropped
  per §C tier-1 silent-log-drop class. v0.2.0 reserves a tier-2
  `(Error … MalformedExec rule)` atom (§C.3).
- **Locus with free variables.** **Normative for v0.1.0.** Rules
  whose locus `ℓ` contains free variables are silently dropped.
  MORK `debug_assert!`s this in debug builds; release builds drop
  via tier-1 silent-log path. v0.2.0 reserves a tier-2
  `(Error … LocusWithVars rule)` atom (§C.3).
- **Mixed-functor combinations.** **Normative for v0.1.0.** A rule
  MUST use a single `p ∈ {",", "I"}` and a single `t ∈ {",", "O"}`
  for the entire rule; per-pattern or per-template overrides are NOT
  supported. The hypothetical `(, p₁ (I p₂))` mixed form is not legal
  and would fall under the malformed-rule silent-drop path.

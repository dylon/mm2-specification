# §08 — Pattern matching

This chapter specifies the matching judgment `a ≈ b ⊣ θ` used by §06
to derive bindings from a rule's pattern tuple against the space.

## 8.1 Bindings [N]

A **binding** `θ` is a finite partial map from variable indices to
atoms.

```
   θ : { i ∈ {0,…,63} : i appears as VarRef(i) or NewVar position } → Atom
```

The domain `dom(θ)` is the set of variable positions it mentions. The
empty binding (the function with empty domain) is `∅`.

Application of `θ` to an atom `a`, written `θ · a`, recursively
substitutes every `Var(i) ∈ dom(θ)` with `θ(i)` in `a`:

```
                  θ · Sym(s)               := Sym(s)
                  θ · Var(i)               := θ(i)        if i ∈ dom(θ)
                  θ · Var(i)               := Var(i)      if i ∉ dom(θ)
                  θ · Var(⊥@p)             := θ(⊥@p)      if (⊥@p) ∈ dom(θ)
                  θ · Var(⊥@p)             := Var(⊥@p)    otherwise
                  θ · Expr(⟨a₀, …, aₙ₋₁⟩)  := Expr(⟨θ·a₀, …, θ·aₙ₋₁⟩)
```

Where `⊥@p` denotes a fresh-variable position uniquely identified by
its byte-stream offset `p` within the enclosing top-level expression.

A binding is **idempotent** when `θ · θ · a = θ · a` for every `a`;
the matching algorithm always produces idempotent bindings (no
variable in the range references a variable in the domain).

## 8.2 α-equivalence [N]

Two atoms are α-equivalent iff they differ only in the choice of
fresh-variable positions:

```
                  ∃ permutation π of fresh-var positions:
                  apply-π-to-positions(a) = b
                ──────────────────────────────────────────── (M-ALPHA)
                  a ≡α b
```

Atom equality `=` (§3.3) is byte-exact and therefore stricter than
α-equivalence: `(f $)` parsed twice produces atoms that are
α-equivalent but not `=`-equal.

The matching judgment `≈` works modulo α: two atoms are matchable iff
some α-renaming makes them unifiable.

## 8.3 Matching judgment [N]

The matching judgment `a ≈ b ⊣ θ` reads "atom `a` matches atom `b`,
producing bindings `θ`". It is decidable (proven in
`mechanization/Matching.v`) and SYMMETRIC in the patterns:
`a ≈ b ⊣ θ` iff `b ≈ a ⊣ θ`.

### M-SYM-SYM-EQ [N]

```
                  s₁ = s₂  (byte-equal)
                ────────────────────────── (M-SYM-SYM-EQ)
                  Sym(s₁) ≈ Sym(s₂) ⊣ ∅
```

### M-SYM-SYM-NEQ [failure] [N]

```
                  s₁ ≠ s₂
                ────────────────────────────────────── (M-SYM-SYM-NEQ) [failure]
                  Sym(s₁) ≈ Sym(s₂) is not derivable
```

### M-VAR-ATOM [N]

```
                  i ∈ {⊥@p, 0, …, 63}
                ───────────────────────────────────────── (M-VAR-ATOM)
                  Var(i) ≈ a ⊣ { i ↦ a }
```

A variable matches any atom, binding the variable to that atom.

### M-EXPR-EXPR [N]

```
                  arity(a) = arity(b) = n
                  ∀ k ∈ {0,…,n−1}:  aₖ ≈ bₖ ⊣ θₖ
                  θ_total ∈  θ₀ ⊕ θ₁ ⊕ … ⊕ θₙ₋₁     (consistent merge)
                ──────────────────────────────────────────── (M-EXPR-EXPR)
                  Expr(⟨a₀, …, aₙ₋₁⟩) ≈ Expr(⟨b₀, …, bₙ₋₁⟩) ⊣ θ_total
```

Two expressions match iff they have the same arity AND each pair of
children matches AND the per-child bindings merge consistently.

### M-EXPR-EXPR-LEN-DIFF [failure] [N]

```
                  arity(a) ≠ arity(b)
                ────────────────────────────────────── (M-EXPR-EXPR-LEN-DIFF) [failure]
                  Expr(a) ≈ Expr(b) is not derivable
```

### M-CYCLE-FAIL [failure] [N]

```
                  M-VAR-ATOM produces  i ↦ a   AND   Var(i) occurs in a
                ────────────────────────────────────────────────────── (M-CYCLE-FAIL) [failure]
                  matching fails
```

The "occurs check" prevents producing a non-idempotent binding (e.g.,
`{ x ↦ Expr(⟨f, Var(x)⟩) }`). MORK's `apply` walker detects this in
`MORK-main/expr/src/lib.rs:1849-1955` (informative).

## 8.4 Bindings merge [N]

Two bindings `θ₁`, `θ₂` merge into a bindings-set `Θ`:

```
                  for each i ∈ dom(θ₁) ∩ dom(θ₂):
                      θ₁(i) ≈ θ₂(i) ⊣ σᵢ      (recursive match)
                  σ ∈  σᵢ for one i  (or ∅ if no overlap)
                  θ_merged := θ₁ ∪ θ₂ ∪ σ
                ────────────────────────────────────────── (M-MERGE)
                  θ_merged ∈  θ₁ ⊕ θ₂
```

If any overlapping variable's bindings cannot be unified, the merge
yields the empty bindings-set; matching fails for that combination.

The merge is **associative** modulo bindings-set equality:

```
                  (θ₁ ⊕ θ₂) ⊕ θ₃  =  θ₁ ⊕ (θ₂ ⊕ θ₃)
```

## 8.5 Multi-pattern conjunction [N]

In §06.2, a rule's pattern tuple `(, π₁ … πₙ)` is matched conjunctively
against the space. The reference implementation uses a `ProductZipper`
(`MORK-main/kernel/src/space.rs:1006-1200`) to evaluate this as an
`n−1`-factor join over the trie.

```
                  for each i ∈ {1, …, n}:
                      σᵢ ∈ MatchSpace(Σ, πᵢ)        (M-TRIE-MATCH)
                  θ_total ∈  σ₁ ⊕ σ₂ ⊕ … ⊕ σₙ
                ─────────────────────────────────────────── (M-MULTI)
                  ⟨ Σ, ⟨π₁, …, πₙ⟩ ⟩ yields θ_total ∈ Θ
```

The bindings-set `Θ` is the multi-set of all `θ_total` values for
which every pattern matches *some* atom in the space and the
per-pattern bindings consistently merge.

### M-TRIE-MATCH [N]

For a single pattern `π` against the space `Σ`:

```
                  encode(b) ∈ Σ  for some atom b
                  π ≈ b ⊣ σ
                ──────────────────────────────── (M-TRIE-MATCH)
                  σ ∈ MatchSpace(Σ, π)
```

The reference implementation walks the trie incrementally, descending
into branches consistent with the pattern's prefix and emitting one
binding per leaf reached (`MORK-main/kernel/src/space.rs:1006+` —
informative; the spec is the abstract `M-TRIE-MATCH` rule).

## 8.6 Variable scoping [N]

Variables in a rule's pattern and template are scoped to the **entire
rule**:

```
                  e = Expr(⟨ Sym("exec"), ℓ, π̂, τ̂ ⟩)
                  per-top-level interner I_e (§02.4) covers ℓ ∪ π̂ ∪ τ̂
                ──────────────────────────────────────────── (M-SCOPE)
                  variables in ℓ, π̂, τ̂ are interned together
```

So a `$x` appearing in `π̂` denotes the same variable as `$x` in `τ̂`.

## 8.7 Worked example [I]

Pattern `(, (parent $x $y) (parent $y $z))` against the space:

```
   { (parent alice bob), (parent bob carol), (parent bob dave) }
```

Matching produces three bindings:

```
   θ₁ = { x ↦ alice, y ↦ bob,  z ↦ carol }
   θ₂ = { x ↦ alice, y ↦ bob,  z ↦ dave  }
   θ₃ = { x ↦ bob,   y ↦ ???,  z ↦ ???   }   (bob has no parent ⇒ no second match)
```

`Θ = ⟦ θ₁, θ₂ ⟧`. `θ₃` is not produced because no `(parent $y $z)`
exists where `$y = bob`'s parent (the join fails).

## 8.8 Source reference [I]

| Definition | MORK location |
|------------|--------------|
| `apply` (substitution) | `MORK-main/expr/src/lib.rs:1849-1955` |
| `unifiable` (single-pattern check) | `MORK-main/expr/src/lib.rs:718` |
| `query_multi` (multi-pattern conjunction) | `MORK-main/kernel/src/space.rs:1006-1108` (alt: `expr` crate) |
| `query_multi_i` (multi-pattern with sources) | `MORK-main/kernel/src/space.rs:1109-1200` |
| `m_take` family (incremental trie matcher) | `MORK-main/kernel/src/space.rs:m_take` |

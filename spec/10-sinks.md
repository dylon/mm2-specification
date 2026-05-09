# §10 — Sinks ★

When a rule's template functor is `O` (§6.3 `R-TPL-CO`), each template
expression is dispatched as a **sink** rather than inserted directly
into the space. This chapter specifies the seventeen sink heads.

A sink consumes a stream of (binding-applied) atoms produced by the
match phase and applies an effect — adding to the space, removing
from the space, accumulating a reduction value, or routing to an
external system (Z3, WASM, FFI registry).

## 10.1 Sink-head registry [N]

Seventeen sink heads are reserved. A template in an `O`-functor rule
MUST have one of the following shapes; otherwise the rule is
malformed and the implementation MUST panic with `unrecognized sink`
(`MORK-main/kernel/src/sinks.rs:1275`). v0.2.0 reserves a tier-2
`(Error …)` atom for this condition (§C tier-2 `UnrecognizedSink`).

| Head | Arity | Bytestring shape | Feature | Section |
|------|-------|------------------|---------|---------|
| `+` | 2 | `(+ <expr>)` | none | §10.2 |
| `-` | 2 | `(- <expr>)` | none | §10.3 |
| `U` | 2 | `(U <expr>)` | none | §10.4 |
| `AU` | 2 | `(AU <expr>)` | none | §10.5 |
| `head` | 3 | `(head <max> <expr>)` | none | §10.6 |
| `count` | 4 | `(count <ctx> <slot> <expr>)` | none | §10.7 |
| `hash` | 4 | `(hash <ctx> <slot> <expr>)` | none | §10.8 |
| `sum` | 4 | `(sum <ctx> <slot> <expr>)` | none | §10.9 |
| `fsum` | 4 | `(fsum <ctx> <slot> <expr>)` | none | §10.10 |
| `fmin` | 4 | `(fmin <ctx> <slot> <expr>)` | none | §10.10 |
| `fmax` | 4 | `(fmax <ctx> <slot> <expr>)` | none | §10.10 |
| `fprod` | 4 | `(fprod <ctx> <slot> <expr>)` | none | §10.10 |
| `and` | 4 | `(and <ctx> <slot> <expr>)` | none | §10.11 |
| `ACT` | 3 | `(ACT <file> <expr>)` | none | §10.12 |
| `pure` | 4 | `(pure <ctx> <slot> <expr>)` | `grounding` | §10.13 |
| `wasm` | 3 | `(wasm <wat-program> <expr>)` | `wasm` | §10.14 |
| `z3` | 3 | `(z3 <instance> <decl>)` | `z3` | §10.15 |

> **Source reference [I].**
> `MORK-main/kernel/src/sinks.rs:1216-1276` (`ASink::new`) is the
> dispatch table.

## 10.2 `+` — add sink [N]

### SNK-ADD [N]

```
                  τ = Expr(⟨ Sym("+"), e ⟩)
                  for each θ ∈ Θ:
                ────────────────────────────────── (SNK-ADD)
                  Σ ▷ Insert(θ · e)         (per §05 SP-INSERT)
```

The `+` sink inserts `θ · e` (the template body with bindings applied)
into the space. Duplicate insertions are no-ops (§5.2 `SP-NOOP-DUP`).

**Effect on space.** Add. **Determinism.** Deterministic.
**Errors.** None at v0.1.0; v0.2.0 reserves shape errors.
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:157-177`.

## 10.3 `-` — remove sink [N]

### SNK-REM [N]

```
                  τ = Expr(⟨ Sym("-"), e ⟩)
                  for each θ ∈ Θ:
                ──────────────────────────────────── (SNK-REM)
                  Σ ▷ Remove(θ · e)        (per §05 SP-REMOVE)
```

The `-` sink removes `θ · e` from the space. Removing an atom not in
the space is a no-op.

**Effect on space.** Remove. **Determinism.** Deterministic.
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:304+`.

## 10.4 `U` — union sink [N]

### SNK-UNION [N]

```
                  τ = Expr(⟨ Sym("U"), e ⟩)
                  Θ = ⟦ θ₁, θ₂, …, θₖ ⟧                (k matched bindings)
                  bᵢ := θᵢ · e
                  u := unify(b₁, b₂, …, bₖ)            (most general unifier of all bᵢ)
                ────────────────────────────────────────── (SNK-UNION)
                  Σ ▷ Insert(u)            (single insertion)
```

The `U` sink computes the **most-general unifier** of all matched
template bodies and inserts that single atom into the space. If no
common unifier exists, the sink emits no insertion.

This is useful for collapsing many concrete instances into a single
abstract atom: e.g., from `{(parent alice bob), (parent bob carol)}`
the template `(U (parent $a $b))` yields `(parent $a $b)` (modulo
α-renaming).

**Effect on space.** Add (one atom). **Determinism.** Deterministic
(unifier is unique up to α-equivalence).
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:179-233`.

## 10.5 `AU` — anti-unification sink [N]

### SNK-AUNION [N]

```
                  τ = Expr(⟨ Sym("AU"), e ⟩)
                  Θ = ⟦ θ₁, …, θₖ ⟧
                  bᵢ := θᵢ · e
                  l := lgg(b₁, …, bₖ)                  (least general generalization)
                ────────────────────────────────────────── (SNK-AUNION)
                  Σ ▷ Insert(l)
```

The `AU` sink computes the **least-general generalization** (a.k.a.
anti-unification) of all matched template bodies and inserts that
atom. The LGG is the most specific atom that subsumes every `bᵢ`.

**Effect on space.** Add (one atom). **Determinism.** Deterministic.
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:235-278`.

## 10.6 `head` — head-once sink [N]

### SNK-HEAD [N]

```
                  τ = Expr(⟨ Sym("head"), Sym(max-decimal), e ⟩)
                  k := decode_decimal(max-decimal)         (e.g., "5" → 5)
                  Θ_sorted := first k of Θ in lex byte order
                ──────────────────────────────────────────── (SNK-HEAD)
                  for each θ ∈ Θ_sorted:
                      Σ ▷ Insert(θ · e)
```

The `head` sink retains only the lex-first `max` matches and inserts
those into the space. Useful for bounded-cardinality projection.

**Effect on space.** Add (≤ k atoms). **Determinism.** Deterministic
(by `D-LEX-STABLE`).
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:341-399`.

## 10.7 `count` — count reduction sink [N]

### SNK-COUNT [N]

```
                  τ = Expr(⟨ Sym("count"), ctx, slot, e ⟩)
                  Θ = matched bindings
                  N := |Θ|
                ───────────────────────────────────────────── (SNK-COUNT)
                  Σ ▷ Insert(ctx [slot ↦ Sym(N-decimal)])
```

The `count` sink counts the number of matches `|Θ|` and inserts the
context expression with `slot` bound to the ASCII-decimal
representation of `N`. The `slot` MUST be a free variable in the
context.

**Effect on space.** Add (one atom). **Determinism.** Deterministic.
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:512-516+`.

## 10.8 `hash` — hash reduction sink [N]

### SNK-HASH [N]

```
                  τ = Expr(⟨ Sym("hash"), ctx, slot, e ⟩)
                  matched group: { θ · e : θ ∈ Θ }
                  H := hash(group)                 (gxhash, MORK-internal)
                ───────────────────────────────────────────── (SNK-HASH)
                  Σ ▷ Insert(ctx [slot ↦ Sym(H-as-bytes)])
```

The `hash` sink produces a deterministic order-insensitive hash of
the matched group of atoms.

**Effect on space.** Add (one atom). **Determinism.** Deterministic.
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:595+`.

## 10.9 `sum` — integer sum reduction [N]

### SNK-SUM [N]

```
                  τ = Expr(⟨ Sym("sum"), ctx, slot, e ⟩)
                  ∀ θ ∈ Θ:  θ · e is a Sym whose bytes decode as decimal u32
                  S := Σᵢ decode_u32(θᵢ · e)
                ───────────────────────────────────────────── (SNK-SUM)
                  Σ ▷ Insert(ctx [slot ↦ Sym(S-decimal)])
```

The `sum` sink interprets each match as a `u32` ASCII-decimal,
accumulates the sum, and inserts the result. Errors if any match is
not a parseable decimal `u32`.

**Effect on space.** Add (one atom). **Determinism.** Deterministic.
**Errors.** Tier-1: panic on unparseable input.
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:802+`.

## 10.10 Float reductions: `fsum`, `fmin`, `fmax`, `fprod` [N]

### SNK-FRED-{SUM, MIN, MAX, PROD} [N]

```
                  τ = Expr(⟨ Sym(h), ctx, slot, e ⟩),  h ∈ {fsum, fmin, fmax, fprod}
                  ∀ θ ∈ Θ:  θ · e is a Sym whose payload is an
                            ASCII-decimal f64 representation
                            (e.g., "3.14", "-1e-3", "inf")
                  R := reduce(h, [parse_f64(θᵢ · e) for θᵢ ∈ Θ])
                ───────────────────────────────────────────── (SNK-FRED-h)
                  Σ ▷ Insert(ctx [slot ↦ Sym(R-as-ASCII-decimal)])
```

The four float-reduction sinks differ only in the reducer:

- `fsum`: `R := Σᵢ xᵢ`
- `fmin`: `R := minᵢ xᵢ`
- `fmax`: `R := maxᵢ xᵢ`
- `fprod`: `R := Πᵢ xᵢ`

`fsum` and `fprod` use IEEE-754 add/multiply (subject to
non-associativity); spec-3.1 MAY require Kahan summation for
determinism. v0.1.0 follows MORK behavior.

**Effect on space.** Add (one atom). **Determinism.** Deterministic
modulo IEEE-754 reduction order; conformant impls SHOULD use the
lex-byte enumeration order from §11.
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:944+`
(`FloatReductionSink<Sum>` etc.); ASCII parse via
`str::parse::<f64>` at `sinks.rs:991, 1028`; ASCII format via
`Display`/`to_string` at `sinks.rs:993, 1030`.

## 10.11 `and` — bitwise-AND reduction [N]

### SNK-AND [N]

```
                  τ = Expr(⟨ Sym("and"), ctx, slot, e ⟩)
                  ∀ θ ∈ Θ:  θ · e is a Sym with byte payload bᵢ of length k_i
                  k := min(k_i)
                  R := bitwise_and_pad(b₁[..k], b₂[..k], …, bₙ[..k])
                ───────────────────────────────────────────── (SNK-AND)
                  Σ ▷ Insert(ctx [slot ↦ Sym(R)])
```

Bitwise AND across all matched payload byte sequences, truncated to
the shortest length.

**Effect on space.** Add (one atom). **Determinism.** Deterministic.
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:692+`.

## 10.12 `ACT` — actor write sink [N]

### SNK-ACT [N]

```
                  τ = Expr(⟨ Sym("ACT"), Sym(file), e ⟩)
                  for each θ ∈ Θ:
                      (θ · e) is appended to the actor's write buffer
                  on finalize:
                      buffer is dumped to <ACT_PATH>/<file>.act
                ────────────────────────────────────────────── (SNK-ACT)
                  Σ remains unchanged;  side effect: file write
```

The `ACT` sink writes matched atoms to a sibling Arena Compact Tree
file rather than the in-memory space. Symmetric with §9.3 `SRC-ACT`.

**Effect on space.** None. **Side effect.** File write.
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:280-302`.

## 10.13 `pure` — grounded function invocation [N] [feature `grounding`]

### SNK-PURE [N]

```
                  τ = Expr(⟨ Sym("pure"), ctx, slot, e ⟩)
                  e = Expr(⟨ Sym(f), arg₁, …, argₙ ⟩)        (function call shape)
                  for each θ ∈ Θ:
                      bound_args := (θ · arg₁, …, θ · argₙ)
                      result := FFI_invoke(f, bound_args)         (per §15)
                  Σ ▷ Insert(ctx [slot ↦ result])
```

The `pure` sink invokes a function `f` from the FFI registry (§15)
and substitutes the result into the context's `slot`. The function `f`
MUST be one of the pure-fn names listed in §B.5–§B.6.

**Effect on space.** Add (one atom per binding). **Determinism.**
Deterministic (FFI functions are pure).
**Errors.** Tier-1: panic via `EvalError`. v0.2.0 reserves a tier-2
`(Error … FFIShapeMismatch)` atom.
**Feature gate.** `grounding`.
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:1054-1186`.

**Status (v0.1.0).** MORK's `PureSink::finalize`
(`MORK-main/kernel/src/sinks.rs:1054-1186`) implements only the
VarRef-substitution branch (lines 1125-1138). The fixed-payload
branch at line 1105 and the variable-arity branch at line 1114
contain `todo!()` markers — programs that route a `(pure ctx slot
e)` template through those code paths will panic at the `todo!()`
site. The VarRef-substitution branch covers the common case where
`slot` is a variable reference inside `ctx`. Conformant
implementations MUST eventually implement the full dispatch; this
is tier-1 panic per §C.1; v0.2.0 reserves a structured error and
tracks the gap in §E.3.

## 10.14 `wasm` — WASM invocation [N] [feature `wasm`]

### SNK-WASM [N]

```
                  τ = Expr(⟨ Sym("wasm"), Sym(wat_program), e ⟩)
                  for each θ ∈ Θ:
                      bound := θ · e
                      output := wasm_invoke(wat_program, bound)
                  Σ ▷ Insert(output)
```

The `wasm` sink invokes a WAT-text-encoded WebAssembly program with
the matched atom as input and inserts the program's output into the
space.

**Effect on space.** Add. **Determinism.** Deterministic if WASM is.
**Feature gate.** `wasm`.
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:402-510`.

## 10.15 `z3` — Z3 sink [N] [feature `z3`]

### SNK-Z3 [N]

```
                  τ = Expr(⟨ Sym("z3"), Sym(instance), decl ⟩)
                  for each θ ∈ Θ:
                      assert (θ · decl) into Z3 instance
```

The `z3` sink asserts a fact into a named Z3 SMT solver instance.
Used for offloading constraint satisfaction. No insertion is made
into the space.

**Effect on space.** None. **Side effect.** Z3 child-process write.
**Feature gate.** `z3`.
**Source reference [I].** `MORK-main/kernel/src/sinks.rs:1162-1191`.

## 10.16 Sink dispatch and resource model [N]

Sinks operate via a three-phase API:

1. **Construction.** `ASink::new(τ)` parses the template's first
   bytes and selects a variant.
2. **Resource request.** Each sink declares which sub-tries it will
   write to via `WriteResourceRequest::BTM(prefix)`. The kernel opens
   exclusive write zippers at those prefixes.
3. **Per-match application.** For each binding `θ`, the sink invokes
   `sink(it, path)` to apply its effect.
4. **Finalize.** After all matches, `finalize` is called once per
   sink to commit accumulated state (e.g., reduction sinks insert
   their final reduced atom).

Two sinks writing to overlapping prefixes are **subsumed** to share a
single write zipper (`MORK-main/kernel/src/space.rs:prefix_subsumption`,
informative).

## 10.17 Resolutions [I]

- **`unrecognized sink` panic.** **Normative for v0.1.0.** Tier-1
  panic per §C.1. v0.2.0 reserves a tier-2
  `(Error … UnrecognizedSink head)` atom (§C.3).
- **Float reduction order.** **Normative for v0.1.0.** Reductions
  follow lex-byte enumeration order. IEEE-754 non-associativity is
  acknowledged; Kahan summation is reserved for v0.2.0; see §E.3.
- **`U`/`AU` empty-input behavior.** **Normative for v0.1.0.** When
  `Θ = ∅`, no insertion occurs (matches MORK). The "top atom"
  alternative is reserved for v0.2.0; see §E.3.

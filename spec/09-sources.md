# §09 — Sources

When a rule's pattern functor is `I` (§6.2 `R-PAT-IC`), each pattern
expression is dispatched as a **source** rather than matched directly
against the space. This chapter specifies the five source heads.

A source produces a stream of bindings. Source dispatch occurs at rule
firing time (§6.4); each source is constructed from its pattern atom,
emits a sequence of `Resource` objects, and is consumed by the
matching engine to produce bindings just like ordinary trie matching.

## 9.1 Source-head registry [N]

Five source heads are reserved. A pattern in an `I`-functor rule MUST
have one of the following shapes; otherwise the rule is malformed and
silently dropped (§C tier-1).

| Head | Arity | Bytestring shape | Feature gate | Section |
|------|-------|------------------|--------------|---------|
| `BTM` | 2 | `(BTM <pattern>)` | none | §9.2 |
| `ACT` | 3 | `(ACT <file> <pattern>)` | none | §9.3 |
| `==` | 3 | `(== <e1> <e2>)` | none | §9.4 |
| `!=` | 3 | `(!= <e1> <e2>)` | none | §9.4 |
| `z3` | 3 | `(z3 <instance> <pattern>)` | `z3` | §9.5 |

> **Source reference [I].**
> `MORK-main/kernel/src/sources.rs:219-235` (`ASource::new`) implements
> the dispatch by exact byte-prefix match on the pattern atom.

## 9.2 BTM source [N]

```
                  π = Expr(⟨ Sym("BTM"), p ⟩)
                ───────────────────────────────────── (SRC-BTM)
                  SourceMatch(Σ, "BTM", p)  =
                  { σ : encode(b) ∈ Σ  ∧  p ≈ b ⊣ σ }
```

`BTM` source is equivalent to ordinary space matching (§08
`M-TRIE-MATCH`). Its presence in the source registry exists to make
mixed-functor rules (some patterns are sources, others are space
matches) syntactically uniform.

> **Source reference [I].**
> `MORK-main/kernel/src/sources.rs:47-68` (`BTMSource`).

## 9.3 ACT source [N]

```
                  π = Expr(⟨ Sym("ACT"), Sym(file), p ⟩)
                  file is a valid filename
                  contents of file (as parsed by Σ_act)
                ────────────────────────────────────────────── (SRC-ACT)
                  SourceMatch(Σ, "ACT", file, p)  =
                  { σ : encode(b) ∈ Σ_act  ∧  p ≈ b ⊣ σ }
```

The `ACT` (Arena Compact Tree) source reads from an external mmap'd
file `Σ_act` rather than the in-memory space `Σ`. The file path is
implementation-defined; the reference implementation looks under
`/dev/shm/<file>.act` (`MORK-main/kernel/src/space.rs:35
ACT_PATH = "/dev/shm/"`).

**Implementation-defined [I].** `ACT_PATH` is hard-coded in MORK to
`/dev/shm/`. Conformant non-Linux implementations MAY choose a
different path. v0.2.0 MAY make `ACT_PATH` configurable.

> **Source reference [I].**
> `MORK-main/kernel/src/sources.rs:70-97` (`ACTSource`).

## 9.4 Equality / inequality sources [N]

```
                  π = Expr(⟨ Sym("=="), e₁, e₂ ⟩)
                ───────────────────────────────────────── (SRC-EQ)
                  SourceMatch(Σ, "==", e₁, e₂)  =
                  { σ : e₁ ≈ e₂ ⊣ σ }

                  π = Expr(⟨ Sym("!="), e₁, e₂ ⟩)
                ───────────────────────────────────────── (SRC-NEQ)
                  SourceMatch(Σ, "!=", e₁, e₂)  =
                  { σ : ∀ θ ∈ MatchSpace(Σ, e₂):  σ ≠ θ }
```

The `==` source produces the singleton binding-set `{ σ }` if `e₁`
unifies with `e₂` (per §8.3), else the empty set. It is a unification
predicate, not a space lookup.

The `!=` source produces all bindings that DO NOT match in the space.
Concretely (per `MORK-main/kernel/src/sources.rs:131-194` `CmpSource`),
`!=` sources require one operand to be ground (already bound by
earlier patterns); MORK pins that operand and produces the
"complement" of its match against the rest of the space.

> **Source reference [I].**
> `MORK-main/kernel/src/sources.rs:131-194` (`CmpSource`).

## 9.5 Z3 source [N] [feature `z3`]

```
                  π = Expr(⟨ Sym("z3"), Sym(instance), p ⟩)
                  z3 child process exists for instance
                ────────────────────────────────────────────── (SRC-Z3)
                  SourceMatch(Σ, "z3", instance, p)  =
                  bindings derived from z3 (check-sat) results
```

The `z3` source forwards the SMT-LIB representation of `p` to a Z3
solver child process named by `instance`, parses the response on
`(check-sat)`, lifts it back into MM2 byte form, and matches against
that derived sub-space.

This source is gated on the `z3` build feature. Conformant
implementations without `z3` MUST emit an error when a `(z3 …)`
pattern appears in an `I`-functor rule's pattern tuple. v0.1.0
descriptive: MORK panics
(`MORK-main/kernel/src/sources.rs:229`); v0.2.0 reserves a tier-2
`(Error … Z3FeatureMissing)` atom.

> **Source reference [I].**
> `MORK-main/kernel/src/sources.rs:99-128` (`Z3Source`); the SMT
> child-process plumbing is in
> `MORK-main/kernel/src/space.rs:1043-1073`.

## 9.6 Source dispatch and resource model [N]

Sources are first-class in the rewrite engine:

1. **Construction.** `ASource::new(π)` examines the pattern's first
   five bytes (Arity, SymbolSize, head bytes) and selects the
   appropriate variant from §9.1. A pattern with an unrecognized head
   panics today (`unreachable!()` at
   `MORK-main/kernel/src/sources.rs:233`); v0.2.0 reserves a tier-2
   error.

2. **Resource request.** Each source emits zero or more
   `ResourceRequest` objects describing what sub-tries it needs to
   read. The kernel batches these requests and opens read zippers
   accordingly.

3. **Streaming.** During matching, the source emits bindings via the
   `Source` trait's `source` method, which yields a `PrefixZipper`
   over the requested resource.

4. **Subsumption.** Resource requests with shared prefixes are unified
   so that overlapping sources read from a common zipper
   (`MORK-main/kernel/src/space.rs:1278-1326 prefix_subsumption`).

For `T07-sources-sinks` conformance, the only externally observable
behaviour is the bindings-set produced by `SourceMatch`; the
zipper/resource plumbing is implementation-defined.

## 9.7 Resolutions [I]

- **Mixed-source pattern tuples.** **Normative for v0.1.0.** A rule
  with `p = "I"` requires EVERY pattern to be a recognized
  source-head expression. v0.2.0 MAY loosen this; see §E.3.
- **Source priority.** **Normative for v0.1.0.** Multiple sources
  are matched in the order they appear in the pattern tuple
  (left-to-right). Implementations MAY reorder for performance only
  if the observable result remains identical to the left-to-right
  order.
- **`ACT` path portability.** **Implementation-defined.** `ACT_PATH`
  defaults to `/dev/shm/` on Linux; non-Linux conformant
  implementations choose an appropriate path. v0.2.0 may make this
  configurable via CLI flag; see §E.3.

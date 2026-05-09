# §03 — Atoms

This chapter specifies the abstract atom model of MM2: the inductive
structure of atoms, their equality, and the bound on their size and
arity.

## 3.1 Atom kinds [N]

There are exactly **three** kinds of atom:

```
                  s a Symbol payload (1..=63 bytes)
                ────────────────────────────────────── (A-SYM)
                  Sym(s) is an atom

                  i ∈ ℕ  ∪  { ⊥ },   i = ⊥ for fresh vars,
                  i ∈ {0,…,63} for back-references
                ────────────────────────────────────── (A-VAR)
                  Var(i) is an atom

                  a₀, a₁, …, aₙ₋₁ are atoms,  0 ≤ n ≤ 63
                ────────────────────────────────────────── (A-EXPR)
                  Expr(⟨a₀, a₁, …, aₙ₋₁⟩) is an atom of arity n
```

There is no separate "grounded atom" kind in MM2 (cf. MeTTa's
4-kind model). Grounded values (numbers, hashes, byte strings) are
encoded as Symbol atoms whose payload bytes carry the value, and are
interpreted by **head-dispatch** in sinks (§10) and the FFI registry
(§15) — not by a distinct atom kind.

## 3.2 Variable indexing [N]

A variable atom carries one of two forms:

- **`Var(⊥)`** — a "fresh" / "new" variable, written `$` in the textual
  syntax. Its identity is determined by its **position** in the atom
  byte stream rather than any name. Two distinct `Var(⊥)` occurrences
  in the same atom are distinct variables.

- **`Var(i)`** for `i ∈ {0, …, 63}` — a "back-reference" to the
  `i`-th-introduced fresh variable of the enclosing top-level
  expression. Two `Var(i)` occurrences with the same `i` denote the
  same variable.

The indexing scheme is established by the parser per §02.4: the parser
maintains a 64-element interner mapping textual variable identifiers
(e.g., `x`, `y`, `bar`) to indices `0..=63`, and emits `NewVar` for
the first occurrence of each identifier and `VarRef(i)` for subsequent
occurrences.

## 3.3 Atom equality [N]

Atom equality is **structural and exact** at the byte level.

```
                  Sym(s₁) = Sym(s₂)  ⟺  s₁ = s₂  (byte-equal)

                  Var(⊥) = Var(⊥)  ⟺  same byte-stream position
                  Var(i) = Var(j)  ⟺  i = j

                  Expr(⟨a₀, …, aₙ₋₁⟩) = Expr(⟨b₀, …, bₘ₋₁⟩)  ⟺
                      n = m  AND  aₖ = bₖ  for all 0 ≤ k < n
```

**Note [I].** Atom equality treats two textually-equivalent atoms with
distinct fresh-var positions as distinct. For example, the atoms
`(f $)` and `(f $)` parsed independently have distinct `Var(⊥)`
positions and are therefore distinct atoms by `=`. They are however
α-equivalent (§08.2).

## 3.4 Arity bound [N]

The arity `n` of any expression atom MUST satisfy `0 ≤ n ≤ 63`. The
empty expression `Expr(⟨⟩)` (arity 0; textually `()`) is a valid atom.

```
                  e = Expr(⟨a₀, …, aₙ₋₁⟩)
                ─────────────────────────── (A-ARITY-BOUND)
                  0 ≤ arity(e) ≤ 63
```

Implementations MUST signal an error when constructing an expression
with arity > 63. The bound arises from the byte-encoding scheme
(§04.3); it is not a separate runtime limit.

## 3.5 Symbol payload bound [N]

The payload byte sequence `s` of any Symbol atom MUST satisfy
`1 ≤ |s| ≤ 63`.

```
                  a = Sym(s)
                ────────────────────────── (A-SYM-BOUND)
                  1 ≤ |s| ≤ 63
```

The lower bound (`|s| ≥ 1`) excludes the empty symbol; the byte that
would encode it is reserved for `Tag::NewVar` (see §04.2). The upper
bound is fixed by the 6-bit size field in the symbol-size tag byte
(§04.2).

## 3.6 Atom nesting depth [I]

There is no normative bound on the nesting depth of expressions. The
encoded byte stream does not include a depth header; the reference
implementation walks atoms recursively bounded by the size of the
input. Implementations MAY impose a stack-depth limit for safety, but
SHOULD prefer an iterative or stack-bounded walker that supports
arbitrary depth.

## 3.7 Free variables [N]

Define `fv(a)` as the set of variable indices `i` such that `Var(i)`
occurs in `a`, plus a (separate) count of the `Var(⊥)` occurrences.

```
                  fv(Sym(s))               := ∅
                  fv(Var(⊥))               := { ⊥ }            (a singleton multi-set tagged ⊥)
                  fv(Var(i))               := { i }
                  fv(Expr(⟨a₀, …, aₙ₋₁⟩))  := ⋃ᵢ fv(aᵢ)
```

The notation `fv(a) = ∅` is shorthand for "no variable atoms occur in
`a`"; equivalently, `a` is "ground". Ground atoms participate in
equality `=` directly without binding inference.

## 3.8 Source reference [I]

| Definition | MORK location |
|------------|--------------|
| `enum Tag` (atom kind tags) | `MORK-main/expr/src/lib.rs:91-98` |
| `Expr` newtype over `*mut u8` | `MORK-main/expr/src/lib.rs:191-195` |
| `traverse!` / `execute_loop` (atom-walker) | `MORK-main/expr/src/lib.rs:215-260` |
| Variable interning (`get_or_put`) | `MORK-main/frontend/src/bytestring_parser.rs:60-75` |

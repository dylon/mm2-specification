# §02 — Syntactic forms

This chapter specifies how the token stream from §01 is grouped into
S-expressions, and how variable identifiers are interned per
top-level expression.

## 2.1 Top-level program [N]

A program `P` is a possibly-empty sequence of top-level
S-expressions, separated by trivia (whitespace and line comments,
§1.2, §1.3).

```
                       P ::= ε  |  e P
                ─────────────────────────────── (S-PROG)
                  P is a valid top-level program
```

A program is parsed by repeatedly invoking the S-expression parser
until end-of-input is reached. There is no top-level `!` directive
marker (as in MeTTa); every top-level item is either a fact (an atom
to be inserted into the space) or an `(exec …)` rule (§06).

## 2.2 S-expression [N]

An S-expression is one of:

- a symbol token (§1.5),
- a variable token (§1.4), OR
- a parenthesized expression (§2.3).

```
                  e is a symbol token
                ──────────────────────── (S-EXPR-SYM)
                  e is an S-expression

                  e is a variable token
                ──────────────────────── (S-EXPR-VAR)
                  e is an S-expression

                  e is a parenthesized expression
                ──────────────────────────────────── (S-EXPR-EXPR)
                  e is an S-expression
```

## 2.3 Parenthesized expression [N]

A parenthesized expression is an `(`, followed by zero or more
trivia-separated child S-expressions, followed by a `)`.

```
                  k ≥ 0    e₁, …, eₖ are S-expressions
                ─────────────────────────────────────────── (S-EXPR-PAR)
                  ( e₁ e₂ … eₖ )  is a parenthesized expression
                                  of arity k
```

The empty expression `()` is legal (arity = 0). Maximum arity is **63**
(see §04.3 for the byte-encoding bound).

A parser implementation MUST signal an error if it observes more than
63 child S-expressions inside a single parenthesized expression. The
diagnostic name SHOULD be `ArityOverflow` (informative).

> **Source reference [I].**
> `MORK-main/frontend/src/bytestring_parser.rs:105-125` parses
> parenthesized expressions. The 63-arity upper bound is enforced at
> write time by `debug_assert!(a < 64)` in
> `MORK-main/expr/src/lib.rs:122`.

## 2.4 Variable interning [N]

Each top-level S-expression is parsed with a fresh **variable
interner** — a list of distinct variable identifiers seen so far in
the current top-level expression.

When the parser encounters a variable token `$<id>`:

- If `<id>` has not been seen in the current top-level expression's
  interner, the parser allocates a new index `n` for it (where `n` is
  the current size of the interner), pushes `<id>` onto the interner,
  and emits a `Tag::NewVar` byte (§04.2).

```
                  current top-level interner I = ⟨id₀, …, id_{n-1}⟩
                  id ∉ I
                  |I| < 64
                ──────────────────────────────────────────────────── (S-VAR-INTERN)
                  emit NewVar ;  I' := I ‖ ⟨id⟩
```

- If `<id>` has been seen, with index `i`, the parser emits a
  `Tag::VarRef(i)` byte.

```
                  current top-level interner I = ⟨id₀, …, id_{n-1}⟩
                  id = idᵢ for some 0 ≤ i < n
                ──────────────────────────────────────────────── (S-VAR-REF)
                  emit VarRef(i) ;  I' := I  (unchanged)
```

- If `<id>` has not been seen AND the interner is already at size 64,
  the parser MUST signal `TooManyVars` (§1.8).

```
                  current top-level interner I,  |I| = 64
                  id ∉ I
                ────────────────────────────────────────── (S-VAR-INTERN-FULL)
                  signal TooManyVars
```

The bare variable `$` (empty `<id>`) follows the same rules — its
identifier is the empty byte sequence, which collides with itself.
Therefore the FIRST bare `$` in a top-level expression emits `NewVar`,
and SUBSEQUENT bare `$`'s emit `VarRef(0)`. This may surprise users
who expect each bare `$` to denote a fresh existential. The behavior
is normatively required (mirroring MORK's `get_or_put` at
`MORK-main/frontend/src/bytestring_parser.rs:61-75`).

## 2.5 Whitespace and comments [N]

Whitespace and line-comment trivia (§1.2, §1.3) MAY appear:

- Between any two top-level S-expressions.
- Between any two child S-expressions inside a parenthesized
  expression.
- BEFORE the first child of a parenthesized expression (immediately
  after `(`).
- AFTER the last child of a parenthesized expression (immediately
  before `)`).
- Before EOF.

Whitespace MAY NOT appear:

- Between `$` and the variable identifier.
- Inside a symbol token (its bytes are taken verbatim).
- Inside a quoted symbol's payload (the surrounding `"` and the
  intervening bytes are part of the token).

## 2.6 Worked examples [I]

The source program

```
; a counter program
(parent alice bob)
(parent bob carol)
(exec 0 (, (parent $x $y)) (, (O (+ (ancestor $x $y)))))
```

parses to three top-level S-expressions:

1. `(parent alice bob)` — arity 3 expression of three bare-symbol
   children.
2. `(parent bob carol)` — same shape.
3. `(exec 0 (, (parent $x $y)) (, (O (+ (ancestor $x $y)))))` — arity 4
   expression. The variable identifiers `x` and `y` are interned at
   indices 0 and 1 within this expression. The same identifiers in the
   nested `(ancestor $x $y)` expression would re-emit `VarRef(0)` and
   `VarRef(1)` respectively, since they share the top-level interner.

## 2.7 Resolutions [I]

- **Numeric literals.** **Deferred to v0.2.0** (consistent with
  §1.9). v0.1.0 treats numeric symbols uniformly with all other
  bare symbols.
- **Top-level item separator.** **Normative for v0.1.0.** Trivia
  (whitespace + line comments) separates top-level items; no hard
  separator is required. The source `(a)(b)` is two valid top-level
  expressions on one line. This matches MORK's parser at
  `frontend/src/bytestring_parser.rs:81-159`.

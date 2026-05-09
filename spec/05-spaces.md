# §05 — Spaces

A **space** in MM2 is a finite set of byte-encoded atoms. The reference
implementation backs the space by a **PathMap** (a Patricia-trie variant
keyed on the byte encoding); this chapter abstracts over that data
structure to specify the observable semantics.

## 5.1 Definition [N]

```
                  Σ ⊆ { encode(a) : a is an atom (per §03) }
                ──────────────────────────────────────────────── (SP-DEF)
                  Σ is a space
```

A space is a SET of byte-encoded atoms. Equivalently, a space is a set
of atoms (since `encode` is injective by §4.3).

There is no global space; each MM2 program runs against a single space
that is initially empty (or pre-populated from `--aux-path` files; see
§12.4).

## 5.2 Operations [N]

### SP-INSERT [N]

```
                  a is an atom (per §03)
                ─────────────────────────────────── (SP-INSERT)
                  Σ ▷ Insert(a) → Σ ∪ { encode(a) }
```

Inserting an atom adds its byte encoding to the space.

### SP-NOOP-DUP [N]

```
                  encode(a) ∈ Σ
                ──────────────────────────────────── (SP-NOOP-DUP)
                  Σ ▷ Insert(a) → Σ
```

Inserting an atom that is already in the space is a no-op. Spaces are
sets, never multi-sets.

### SP-REMOVE [N]

```
                  encode(a) ∈ Σ
                ────────────────────────────────── (SP-REMOVE)
                  Σ ▷ Remove(a) → Σ \ { encode(a) }
```

Removing an atom that is in the space deletes it. Removing an atom that
is NOT in the space is a no-op (`Σ ▷ Remove(a) → Σ`).

### SP-OBSERVE [N]

The space is observed via two abstract operators:

```
                  encode(a) ∈ Σ
                ──────────────────── (SP-MEMBER)
                  Σ ⊨ Member(a)

                  Σ has elements
                ──────────────────────────────────── (SP-DUMP)
                  Σ ▷ Dump  produces ⟨ a₁, …, aₙ ⟩
                  in lex byte order
```

`Dump` enumerates the space in canonical lex byte order (the order
that the underlying PathMap walks its trie).

## 5.3 Lex byte order [N]

The canonical observation order is **lex byte order** over encoded
atoms. Concretely, given two encoded atoms `B₁` and `B₂`:

```
   B₁ < B₂   ⟺   B₁ is lexicographically less than B₂ as a sequence
                 of u8 values, with the shorter string ordered first
                 when one is a prefix of the other
```

This is the order produced by `PathMap::read_zipper().to_next_val()`
in MORK. Conformant implementations MUST observe atoms in this order
when dumping; tests in `T04-spaces` check this byte-exactly.

## 5.4 Initial state [N]

A program `P` starts with an initial space `Σ₀` formed by:

1. Parsing each top-level S-expression in `P` and inserting it into
   `Σ₀` via `SP-INSERT`.
2. For Core+ profiles only, additionally loading `std.mm2` (§13) per
   the auto-load policy (§13.3).
3. For each `--aux-path` file argument (§12.4), parsing each top-level
   S-expression and inserting it into `Σ₀`.

`Σ₀` then enters the rewrite loop (§07).

## 5.5 Observation channels [N]

A program's observable behaviour at termination consists of:

- **Final space** `Σ_f` — the space after the rewrite loop terminates.
  Equivalent up to lex byte order is REQUIRED; conformant
  implementations produce byte-identical dumps.
- **stdout** — any text written to standard output. In MORK, only
  certain FFI functions can write to stdout (e.g., a hypothetical
  `println` not yet implemented); the reference implementation emits
  no stdout from the rewrite loop itself in v0.1.0.
- **stderr** — Rust panic messages and `env_logger` output. Tests
  MUST NOT depend on stderr content (§19.4).
- **Exit code** — `0` for normal termination, non-zero for any panic
  (§C.1).

The bisimilarity criterion (§19) defines two MM2 programs equivalent
when they produce byte-identical dumps and stdout under any starting
space.

## 5.6 PathMap (informative) [I]

The reference implementation backs the space with the PathMap
crate at `https://github.com/luketpeterson/PathMap`. Operations have
the following observable complexities (informative):

| Operation | Complexity |
|-----------|-----------|
| `Insert(a)` | O(\|encode(a)\|) trie descent |
| `Remove(a)` | O(\|encode(a)\|) trie descent |
| `Member(a)` | O(\|encode(a)\|) trie descent |
| `Dump` (full enumeration) | O(\|Σ\|) total work |

Implementations MAY use any backing data structure; PathMap is one
choice, but a balanced BST keyed on encoded bytes, or an ordered hash
table, also satisfies the spec.

## 5.7 Space subscripting (informative) [I]

The notation `Σ[a]` denotes "the result of looking up the atom `a` in
the space". Concretely, `Σ[a] = ()` (the unit type) if `encode(a) ∈ Σ`,
and `Σ[a] = ⊥` otherwise. Spaces in MM2 are key-only (the value type
is unit), unlike MeTTa's grounded-value carrying spaces.

## 5.8 Source reference [I]

| Definition | MORK location |
|------------|--------------|
| Space struct (`btm: PathMap<()>`) | `MORK-main/kernel/src/space.rs:39` |
| `Insert` (via `btm.insert`) | `MORK-main/kernel/src/space.rs:1086+` |
| `Remove` (via `btm.remove`) | `MORK-main/kernel/src/space.rs:1726` |
| `Dump` (via `read_zipper().to_next_val()`) | `MORK-main/kernel/src/space.rs:1722` |
| `add_all_sexpr` (initial space build) | `MORK-main/kernel/src/space.rs:835-836` |
| `dump_all_sexpr` (Dump implementation) | `MORK-main/kernel/src/main.rs:dump_*_sexpr` |

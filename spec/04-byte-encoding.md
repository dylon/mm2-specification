# §04 — Byte encoding ★

This chapter specifies the canonical byte-level representation of MM2
atoms. Conformant implementations MUST produce and consume byte
streams that round-trip through the parser (§01–§02) and the
serializer (§04.4) bit-exactly.

## 4.1 Item-tag byte [N]

Every atom in the byte stream begins with a single **item-tag byte**
(`ι : u8`). The high two bits select the atom kind; the low six bits
carry a 6-bit unsigned parameter.

```
   bit:    7 6   5 4 3 2 1 0
          ┌─────┬───────────┐
          │ kind│  param    │
          └─────┴───────────┘
```

| `bits[7:6]` | Kind | Parameter `bits[5:0]` |
|-------------|------|-----------------------|
| `00` | `Tag::Arity(n)` | `n ∈ {0, …, 63}` — child count |
| `10` | `Tag::VarRef(i)` | `i ∈ {0, …, 63}` — back-reference index |
| `11` (param > 0) | `Tag::SymbolSize(k)` | `k ∈ {1, …, 63}` — payload byte count |
| `11` (param = 0) | `Tag::NewVar` | (no parameter) |
| `01` | RESERVED | — |

Equivalently:

- `0xC0` (`0b1100_0000`) = `Tag::NewVar`.
- `0xC1..=0xFF` (`0b1100_xxxx` with low 6 bits ≥ 1) = `Tag::SymbolSize(low6)`.
- `0x80..=0xBF` (`0b10xx_xxxx`) = `Tag::VarRef(low6)`.
- `0x00..=0x3F` (`0b00xx_xxxx`) = `Tag::Arity(low6)`.
- `0x40..=0x7F` (`0b01xx_xxxx`) = RESERVED.

## 4.2 Tag rules [N]

### B-TAG-NEWVAR [N]

```
                  ι = 0xC0  (binary 1100_0000)
                ──────────────────────────────── (B-TAG-NEWVAR)
                  ι decodes as Tag::NewVar
```

A `NewVar` byte introduces a fresh variable. No payload follows.

### B-TAG-SYMSZ [N]

```
                  ι = 0b11_xxxxxx ,  xxxxxx > 0
                  k := xxxxxx  ∈ {1, …, 63}
                ──────────────────────────────── (B-TAG-SYMSZ)
                  ι decodes as Tag::SymbolSize(k);
                  payload follows for exactly k bytes
```

A `SymbolSize(k)` byte begins a Symbol atom. The next exactly `k`
bytes are the payload.

### B-TAG-VARREF [N]

```
                  ι = 0b10_xxxxxx
                  i := xxxxxx  ∈ {0, …, 63}
                ────────────────────────────── (B-TAG-VARREF)
                  ι decodes as Tag::VarRef(i)
```

A `VarRef(i)` byte denotes a back-reference to the `i`-th
fresh-introduced variable in the enclosing top-level expression. No
payload follows.

### B-TAG-ARITY [N]

```
                  ι = 0b00_xxxxxx
                  n := xxxxxx  ∈ {0, …, 63}
                ──────────────────────────────── (B-TAG-ARITY)
                  ι decodes as Tag::Arity(n);
                  exactly n child atoms follow,
                  each independently encoded
```

An `Arity(n)` byte begins a parenthesized expression. The next `n`
atoms in the byte stream are its children, each independently encoded.
No close-marker is emitted; the length is fully determined by the
children's recursive sizes.

### B-RESERVED-CLASS [N]

```
                  ι = 0b01_xxxxxx
                ────────────────────────────── (B-RESERVED-CLASS)
                  ι is RESERVED;
                  conformant decoders MUST signal an error
```

A conformant decoder MUST reject any byte stream containing a byte in
the reserved class. Implementations MUST NOT silently ignore or
re-interpret reserved bytes. The reserved class is held for future
extensions (e.g., a u64-literal encoding teased in
`MORK-main/expr/src/lib.rs:97`).

The reference implementation signals via panic at
`MORK-main/expr/src/lib.rs:127-133` (the infallible `byte_item`
function) and via `Result::Err(b)` at lines 135-141 (the fallible
`maybe_byte_item`). Either form satisfies the MUST-reject
requirement for v0.1.0; v0.2.0 may require structured rejection
(via `Result` rather than panic) at every decode site (see §C
tier-2).

## 4.3 Round-trip identity [N]

Define encoding and decoding functions:

- `encode : Atom → ByteSeq` — recursively serialize an atom into a
  byte stream per §4.2.
- `decode : ByteSeq → Atom` (partial) — pre-order parse a byte stream
  into an atom per §4.2.

The round-trip identity:

```
                  a is a valid atom (per §03)
                ──────────────────────────── (B-ROUNDTRIP)
                  decode(encode(a)) = a
```

**Conformance test.** `verification/byte-encoding-roundtrip.sh`
generates 10 000 random valid atoms, encodes them, decodes them, and
asserts byte-exact identity.

## 4.4 Encoding details [N]

### 4.4.1 Symbol [N]

```
   encode(Sym(s)) := [item_byte(SymbolSize(|s|))] ‖ s
```

Where `item_byte(SymbolSize(k))` is the byte `0xC0 | k` and
`1 ≤ k = |s| ≤ 63`.

### 4.4.2 Variable [N]

```
   encode(Var(⊥)) := [0xC0]                     // single byte
   encode(Var(i)) := [item_byte(VarRef(i))]     // single byte 0x80|i
```

### 4.4.3 Expression [N]

```
   encode(Expr(⟨a₀, …, aₙ₋₁⟩)) :=
       [item_byte(Arity(n))]
     ‖ encode(a₀)
     ‖ encode(a₁)
     ‖ …
     ‖ encode(aₙ₋₁)
```

Encoding is a single byte for the tag plus the concatenation of child
encodings; total length is `1 + Σᵢ |encode(aᵢ)|`. The empty expression
encodes to a single byte `0x00`.

## 4.5 Worked examples [I]

| Atom (textual) | Encoded bytes (hex) | Notes |
|----------------|---------------------|-------|
| `()` | `00` | `Arity(0)` only |
| `foo` | `C3 66 6F 6F` | `SymbolSize(3)` then `f`,`o`,`o` |
| `(a)` | `01 C1 61` | `Arity(1)`, `SymbolSize(1)`, `a` |
| `$` | `C0` | `NewVar` |
| `($ $)` | `02 C0 80` | `Arity(2)`, `NewVar`, `VarRef(0)` (second `$` interns to `$`-empty-id back-ref) |
| `(f $x $y)` | `03 C1 66 C0 C0` | `Arity(3)`, `SymbolSize(1)` `f`, `NewVar`, `NewVar` (each `$x`/`$y` is fresh) |
| `(f $x $x)` | `03 C1 66 C0 80` | `Arity(3)`, `SymbolSize(1)` `f`, `NewVar`, `VarRef(0)` (second `$x` is back-ref) |
| `(g (h x))` | `02 C1 67 02 C1 68 C1 78` | nested expr |

The bare `$ $` example (row 5) demonstrates the per-top-level
interner: both `$` tokens have the empty identifier, which collides
with itself, so the second `$` emits `VarRef(0)` rather than another
`NewVar`.

## 4.6 Decoder algorithm (informative) [I]

Pseudocode for a recursive decoder:

```rust
fn decode(stream: &mut Cursor<&[u8]>) -> Result<Atom, Error> {
    let ι = stream.read_u8()?;
    match byte_item(ι)? {
        Tag::NewVar     => Ok(Atom::Var(VarKind::Fresh)),
        Tag::VarRef(i)  => Ok(Atom::Var(VarKind::Ref(i))),
        Tag::SymbolSize(k) => {
            let payload = stream.read_n_bytes(k as usize)?;
            Ok(Atom::Sym(payload))
        }
        Tag::Arity(n) => {
            let mut children = Vec::with_capacity(n as usize);
            for _ in 0..n {
                children.push(decode(stream)?);
            }
            Ok(Atom::Expr(children))
        }
    }
}
```

`byte_item` MUST return an error for the reserved class (§4.2
`B-RESERVED-CLASS`).

> **Source reference [I].**
> `MORK-main/expr/src/lib.rs:117-141` defines `item_byte` and
> `byte_item`. The reference implementation uses `traverse!` /
> `execute_loop` (line 215-260) for an iterative non-recursive walker
> that handles depth-bounded traversal.

## 4.7 Properties (informative) [I]

The byte encoding has these properties — proven in
`mechanization/ByteEnc.v` (theorem `byte_item_inverse`):

1. **Round-trip:** `decode(encode(a)) = a` for every valid atom `a`.
2. **Self-delimiting:** every encoded atom is uniquely parseable from
   its starting byte; no length-prefix or close-marker is needed.
3. **Pre-order traversal-friendly:** the encoded byte stream is the
   pre-order serialization of the atom tree, enabling efficient
   prefix-based indexing in a trie (§05).

## 4.8 Resolutions [I]

- **`Tag::U64` extension.** **Normative reservation for v0.1.0.**
  The entire `0b01_xxxxxx` class (bytes `0x40..=0x7F`) is reserved.
  Conformant decoders MUST reject any byte stream containing such
  a byte (per `B-RESERVED-CLASS`). v0.2.0 MAY allocate this class
  for a fixed-width integer tag, sketched in
  `MORK-main/expr/src/lib.rs:97`. See §E.3 for the v0.2.0 work item.
- **Endianness of grounded numeric symbols.** **Normative.**
  Numeric values handled by §15 FFI functions are stored as
  **big-endian fixed-width** byte payloads inside Symbol atoms
  (e.g., `i32` is 4 bytes BE). The byte encoding itself is
  endian-agnostic; only the FFI registry interprets payloads. A
  little-endian variant MAY be added under a feature flag in v0.2.0.

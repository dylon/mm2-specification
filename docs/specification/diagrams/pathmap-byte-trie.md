# PathMap byte trie layout

The space is a PathMap (Patricia-trie) keyed on the byte-encoded
atom form (§04). Schematic layout:

```
                          ┌──────────┐
                          │  ROOT    │
                          └─────┬────┘
                                │ first byte = item-tag
              ┌─────────────────┼──────────────────┐
              │                 │                  │
        Arity(n)            VarRef(i)        SymbolSize(k)
        ┌────┴────┐         ┌────┴────┐       ┌────┴────┐
        │ 0x00..  │         │ 0x80..  │       │ 0xC0..  │
        │ 0x3F    │         │ 0xBF    │       │ 0xFF    │
        └────┬────┘         └─────────┘       └────┬────┘
             │                  ▲                   │
             │                  │                   │ k payload
             ▼                  │                   ▼ bytes
      n encoded                NewVar           ┌──────────┐
      children                 (0xC0)           │  bytes   │
      follow                                    │  ...     │
                                                └────┬─────┘
                                                     │
                                                     ▼
                                                next atom
                                                (siblings)
```

## Per-atom encoding (§04.2)

| Tag byte (hex) | Bit pattern | Decode |
|----------------|-------------|--------|
| `0x00..0x3F` | `0b00xx_xxxx` | `Arity(n)` — n in [0,63] |
| `0x40..0x7F` | `0b01xx_xxxx` | RESERVED — must reject |
| `0x80..0xBF` | `0b10xx_xxxx` | `VarRef(i)` — i in [0,63] |
| `0xC0`       | `0b1100_0000` | `NewVar` |
| `0xC1..0xFF` | `0b11xx_xxxx, low6 > 0` | `SymbolSize(k)` — k in [1,63] |

## Trie insertion of `(triangle a b c)`

```
encode((triangle a b c)) =
  03                  # Arity(3)
  C8 74 72 69 61 6E 67 6C 65   # SymbolSize(8) "triangle"
  C1 61               # SymbolSize(1) "a"
  C1 62               # SymbolSize(1) "b"
  C1 63               # SymbolSize(1) "c"
```

A trie insert walks node-by-node:
1. Start at ROOT. Match byte `0x03` (Arity(3)).
2. Descend; match byte `0xC8` (SymbolSize(8)).
3. Descend through 8 payload bytes `74 72 69 67 67 6C 65`.
4. Descend; match `0xC1` (SymbolSize(1)) "a".
5. Continue for "b", "c".

Trie iteration in lex-byte order of the encoded form gives §11.2
D-LEX-STABLE.

## Cross-reference

- Trie ADT: `PathMap-master/src/trie_map.rs` (HEAD `3e4a2ba`).
- Item tags: `MORK-main/expr/src/lib.rs:91-141`.
- Space (`btm: PathMap<()>`): `MORK-main/kernel/src/space.rs:39`.

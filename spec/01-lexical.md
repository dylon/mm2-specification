# §01 — Lexical structure ★

This chapter specifies the byte-level lexical structure of MM2 source
text. The full grammar (productions assembled from these tokens) is the
subject of §02; the appendix-A BNF condenses both chapters.

The reference parser is at
`MORK-main/frontend/src/bytestring_parser.rs:78-160`.

## 1.1 Source character set [N]

MM2 source text is a sequence of **bytes** (`u8`), NOT codepoints. The
parser is byte-oriented; no Unicode classification is performed. Bytes
in the high range (`0x80..=0xFF`) are passed through verbatim as
opaque payload of symbol tokens.

A conformant implementation MUST NOT transcode source text to UTF-32 or
otherwise normalize it before lexing.

## 1.2 Whitespace [N]

The whitespace character class is exactly:

| Byte | Mnemonic | Notes |
|------|----------|-------|
| `0x20` | space | |
| `0x09` | TAB (`\t`) | |
| `0x0A` | LF (`\n`) | line terminator |

```
                c ∈ { 0x20, 0x09, 0x0A }
               ─────────────────────────── (L-WS-ATOM)
                       isWhitespace(c)
```

**Carriage return (`0x0D`, `\r`) is NOT whitespace.** A `\r` byte
encountered during tokenization is treated as an ordinary symbol byte
(see §1.5). Files saved with CRLF line endings will therefore yield
symbol tokens prefixed with `\r`. This MAY cause subtle conformance
failures on Windows-edited fixtures; conformance fixtures SHALL use LF
line endings only.

> **Source reference [I].**
> `MORK-main/frontend/src/bytestring_parser.rs:4-6` defines
> `isWhitespace`.

## 1.3 Comments [N]

A line comment begins with the byte `;` (`0x3B`) when it appears at
the start of a fresh token, and extends to the next LF (`0x0A`) byte
(or end-of-input, whichever comes first). The terminating LF is
consumed.

```
                  fresh-token-position(p)     src[p] = ';'
                  src[p, p+1, …] = ';' c₁ c₂ … cₖ '\n'
                  cᵢ ≠ '\n' for all 1 ≤ i ≤ k
                ────────────────────────────────────────────── (L-CMT-LINE)
                  comment from p to p+k+2 (inclusive of '\n')
```

A `;` byte that appears inside a symbol token (i.e., not at fresh-token
position) is an ordinary symbol byte; see §1.5.

There are NO block comments. There are NO `#` or `//` line comments.

## 1.4 Variables [N]

A variable token is the byte `$` (`0x24`) followed by a (possibly
empty) maximal run of bytes that are NEITHER `(` NOR `)` NOR
whitespace.

```
                  src[p] = '$'
                  src[p+1, …, p+1+k] = b₁ b₂ … bₖ      (k ≥ 0)
                  bᵢ ∉ { '(', ')', 0x20, 0x09, 0x0A }
                  src[p+1+k] ∈ { '(', ')', 0x20, 0x09, 0x0A } ∪ { EOF }
                ────────────────────────────────────────────────────── (L-VAR-ID)
                  variable id := b₁ b₂ … bₖ ;  token spans [p, p+1+k)
```

The variable identifier `b₁ b₂ … bₖ` is the maximal run; it is empty
when the next byte after `$` already terminates the token (i.e., bare
`$`).

The interaction between variable identifiers and the per-top-level
`Variables` interner is specified in §02.4 (`S-VAR-INTERN`,
`S-VAR-REF`).

> **Source reference [I].**
> `MORK-main/frontend/src/bytestring_parser.rs:87-104` implements
> `L-VAR-ID`.

## 1.5 Symbols [N]

A symbol token has TWO admissible forms:

### 1.5.1 Bare symbol [N]

A bare symbol is a maximal run of bytes that are NEITHER `(`, `)`,
whitespace, NOR any of the prefix-bytes that begin a different token at
fresh-token position (`;`, `$`, `"`).

```
                  src[p] ∉ { '(', ')', ';', '$', '"', 0x20, 0x09, 0x0A }
                  src[p, p+1, …, p+k-1] = b₁ b₂ … bₖ
                  bᵢ ∉ { '(', ')', 0x20, 0x09, 0x0A }   for all i
                  src[p+k] ∈ { '(', ')', 0x20, 0x09, 0x0A } ∪ { EOF }
                ───────────────────────────────────────────────────────── (L-SYM-BARE)
                  bare symbol bytes := b₁ b₂ … bₖ ;  token spans [p, p+k)
```

Note that within a bare symbol, the bytes `;`, `$`, `"` ARE permitted
(they only have special meaning at fresh-token position). For example,
`a;b` is a single symbol token of length 3, not a `a` followed by a
comment.

### 1.5.2 Quoted symbol [N]

A quoted symbol begins with a `"` (`0x22`) byte at fresh-token
position. The token extends through the matching `"` byte; backslash
(`\`, `0x5C`) escapes the next byte (any byte; no escape-sequence
interpretation is performed).

```
                  src[p] = '"'
                  src[p, p+1, …, p+k] = '"' b₁ b₂ … bₖ '"'
                  ∀ i : (bᵢ = '\\') ⇒ (bᵢ₊₁ exists)
                  ∀ i : (bᵢ ≠ '"') unless preceded by an unmatched '\\'
                ──────────────────────────────────────────────────────── (L-SYM-QUOTED)
                  quoted symbol bytes := '"' b₁ b₂ … bₖ '"' ;
                  token spans [p, p+k+2)
```

**Important [N].** The token's payload INCLUDES the surrounding `"`
bytes AND the literal `\` escape characters. No unescaping or
de-quoting is performed at lex time. A symbol token's byte payload is
exactly the bytes spanned in source.

For example, the source text `"a\nb"` (6 bytes: `"`, `a`, `\`, `n`,
`b`, `"`) lexes to a symbol token whose payload is exactly those 6
bytes. There is no LF in the payload.

This is a deliberate design choice in MORK: symbol equality is
byte-exact, and the parser preserves the user's choice of escape
spelling rather than canonicalizing it.

### 1.5.3 Symbol byte length [N]

The byte length `k` of a symbol token (bare OR quoted, including any
quote and escape bytes) MUST satisfy `1 ≤ k ≤ 63`. A conformant parser
MUST signal an error when a symbol token would exceed 63 bytes; see
§04.4 for the byte-encoding constraint that forces this bound.

The `0`-byte symbol is unrepresentable (the encoding `0xC0` is
reserved for `Tag::NewVar`; see §04.2).

> **Source reference [I].**
> `MORK-main/frontend/src/bytestring_parser.rs:127-155` implements both
> bare and quoted symbol tokenization. The 63-byte upper bound is
> enforced at write time by `debug_assert!(l < 64)` in
> `MORK-main/expr/src/lib.rs:1263`.

## 1.6 Punctuation [N]

The bytes `(` (`0x28`) and `)` (`0x29`) are reserved for expression
delimiters (§02.3). They MUST NOT appear inside any token's byte
payload.

## 1.7 Token alphabet summary [N]

The complete token alphabet of MM2:

| Token | First byte at fresh position | Body | Section |
|-------|------------------------------|------|---------|
| Whitespace | `0x20`, `0x09`, `0x0A` | (single byte; no body) | §1.2 |
| Line comment | `0x3B` (`;`) | until next LF or EOF | §1.3 |
| Variable | `0x24` (`$`) | maximal run of non-`(`, non-`)`, non-WS | §1.4 |
| Bare symbol | any other byte | maximal run of non-`(`, non-`)`, non-WS | §1.5.1 |
| Quoted symbol | `0x22` (`"`) | until next unescaped `"` | §1.5.2 |
| Open paren | `0x28` (`(`) | (single byte) | §1.6 |
| Close paren | `0x29` (`)`) | (single byte) | §1.6 |
| EOF | (no byte) | (signals end of input) | — |

Whitespace and line comments are TRIVIA: they separate tokens but do
not contribute to the parse tree.

## 1.8 Diagnostics [N]

A conformant parser MUST signal:

- `UnexpectedEOF` — when end-of-input is encountered inside an
  expression `(` … `)`, or inside a quoted symbol that lacks its closing
  `"`, or after a `\` that lacks its escaped byte.
- `UnexpectedRightBracket` — when `)` is encountered at fresh-token
  position outside any open `(` (i.e., depth = 0).
- `TooManyVars` — when a top-level expression contains more than 64
  distinct variable identifiers (see §02.4).
- `UnfinishedEscapeSequence` — when a quoted symbol's escape `\` is
  followed by EOF.
- `NotArity` — internal invariant violation; SHOULD NOT be observable
  from valid source text.
- `InputFinished` — informational; signals end of valid input.
  NOT an error.

These names are chosen to align with `ParserError` variants in
`MORK-main/frontend/src/bytestring_parser.rs:14-22` (informative).

## 1.9 Resolutions [I]

- **CRLF line endings.** **Normative for v0.1.0.** §1.2's
  whitespace set excludes `\r`. Conformance fixtures MUST use LF
  line endings. CRLF source files yield symbol tokens prefixed with
  `\r`; this is the implementation's behavior and MAY change in a
  future revision once MORK's parser is updated. See §E.3 for a
  v0.2.0 work item to relax the rule.
- **Numeric/string literal recognition.** **Deferred to v0.2.0.**
  The MM2 parser treats `42`, `3.14`, and `"hello"` uniformly with
  any other bare-or-quoted symbol. Adding typed numeric or string
  primitives at lex time is reserved for v0.2.0; see §E.3.

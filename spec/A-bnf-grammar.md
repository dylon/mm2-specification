# §A — BNF Grammar [N]

This appendix is the normative condensation of §01 (lexical), §02
(syntax), §04 (byte encoding), and §16 (JSON/CSV bridges). Where this
appendix and the chapters disagree, both are buggy and a PATCH revision
is required.

## A.1 Notation

The grammar is written in EBNF with these conventions:

- Non-terminals: `UpperCamelCase`.
- Terminal byte literals: `'<hex>'` (e.g., `'0x28'` for `(`) or `"<char>"`
  (e.g., `"("`) when the character is unambiguous in ASCII.
- Choice: `|`.
- Concatenation: implicit (whitespace separated in the grammar text).
- Optional: `?`.
- Zero-or-more: `*`.
- One-or-more: `+`.
- Byte ranges: `[<a>..<b>]`.
- Comments: `(* ... *)`.

## A.2 Textual MM2 grammar [N]

```ebnf
Program        = (Trivia | Sexpr)* EOF ;

Sexpr          = Variable | Symbol | Expression ;

Variable       = "$" VarId ;
VarId          = SymByte* ;            (* maximal run; possibly empty *)

Symbol         = QuotedSym | BareSym ;
QuotedSym      = '"' QuotedByte* '"' ;
QuotedByte     = AnyByte - ('"' | '\\')
               | '\\' AnyByte ;

BareSym        = SymByte+ ;

Expression     = "(" (Trivia | Sexpr)* ")" ;

Trivia         = Whitespace | LineComment ;
Whitespace     = "0x20" | "0x09" | "0x0A" ;          (* SP, TAB, LF only *)
LineComment    = ";" CommentByte* ("0x0A" | EOF) ;
CommentByte    = AnyByte - "0x0A" ;

SymByte        = AnyByte - ("(" | ")" | "0x20" | "0x09" | "0x0A") ;
                 (* note: ';', '$', '"' are SymByte once the lexer has
                    already entered a symbol scan; only their fresh-token
                    interpretation is special *)

AnyByte        = [0x00..0xFF] ;
EOF            = (* end of input *) ;
```

### A.2.1 Constraints not expressible in EBNF [N]

- **Symbol byte-length:** `BareSym` and `QuotedSym` token lengths MUST
  satisfy `1 ≤ length ≤ 63` bytes (§1.5.3).
- **Expression arity:** an `Expression` MUST contain at most 63
  `Sexpr` children (§2.3, §4.3).
- **Variable interner cap:** within one top-level `Sexpr`, the count
  of distinct `VarId` values MUST NOT exceed 64 (§2.4).
- **Reserved punctuation:** the bytes `(` and `)` MUST NOT appear
  inside a `BareSym` or a `Variable`'s `VarId`. They MAY appear inside
  a `QuotedSym` only if escaped by `\`.

### A.2.2 Variable interning side-channel [N]

The grammar above does not capture the parser's per-top-level variable
interner (§2.4). The two productions `S-VAR-INTERN` and `S-VAR-REF`
operate as follows:

```
First time VarId v appears in the current top-level Sexpr:
    emit Tag::NewVar byte    (interner appends v)

Subsequent occurrence of the same VarId v:
    emit Tag::VarRef(idx)    (idx = position of v in interner)
```

## A.3 Byte-encoded MM2 grammar [N]

Atoms encoded per §04 satisfy the grammar:

```ebnf
EncodedAtom    = NewVar | VarRef | Symbol | Expression ;

NewVar         = "0xC0" ;

VarRef         = ByteIn[0x80..0xBF] ;
                 (* low 6 bits = back-reference index 0..=63 *)

Symbol         = ByteIn[0xC1..0xFF] PayloadByte+ ;
                 (* tag byte 0xC0|k, k ∈ {1..63}, followed by exactly k
                    payload bytes *)

Expression     = ByteIn[0x00..0x3F] EncodedAtom* ;
                 (* tag byte 0x00|n, n ∈ {0..63}, followed by exactly n
                    encoded children *)

PayloadByte    = AnyByte ;            (* arbitrary byte values allowed *)

(* Reserved class 0x40..0x7F MUST NOT appear; conformant decoders
   reject any stream containing such a byte. *)
```

The byte stream is **self-delimiting**: each tag byte fully determines
how many bytes follow before the next atom begins.

## A.4 JSON-via-Transcriber grammar [N]

Per §16, JSON input is consumed via a `Transcriber` interface and
transduced into MM2 expressions. The accepted JSON grammar is the
standard RFC 8259 grammar; the transduction is:

```ebnf
JsonValue → MM2Atom mapping (per kernel/src/space.rs:277-315):

JsonNull          → Sym("null")
JsonBool(true)    → Sym("true")
JsonBool(false)   → Sym("false")
JsonString(s)     → Sym(s)              (* raw bytes; no quotes *)
JsonNumber(n)     → Sym(numeric_form(n))  (* see §16.4 *)
JsonArray([])     → Sym("[]")
JsonArray([x₀, …, xₙ₋₁]) → Expr(⟨ Pair(idx₀, x₀'), Pair(idx₁, x₁'), …, Pair(idxₙ₋₁, xₙ₋₁') ⟩)
                    where idxᵢ = Sym(i_decimal)  (* e.g., Sym("0"), Sym("1") *)
                          xᵢ' = Transcribe(xᵢ)
                          Pair(k, v) = Expr(⟨ k, v ⟩)         (* arity 2 *)
JsonObject({})    → Sym("{}")
JsonObject({ k₀:v₀, …, kₙ₋₁:vₙ₋₁ }) → Expr(⟨ Pair(k₀, v₀'), …, Pair(kₙ₋₁, vₙ₋₁') ⟩)
                    where vᵢ' = Transcribe(vᵢ)
```

A non-empty array or object becomes a single arity-`n` expression; each
child is a 2-arity `Pair` of key (or index) and transcribed value.

## A.5 CSV grammar [N]

Per §16.5, CSV input is line-oriented; each non-empty line becomes
one expression atom whose children are the cells.

```ebnf
CSVProgram     = (CSVRow CSVLineTerm)* CSVRow? ;
CSVRow         = CSVCell ("," CSVCell)* ;
CSVCell        = CSVBareCell | CSVQuotedCell ;
CSVBareCell    = (AnyByte - ("," | "0x0A" | "0x0D" | '"'))* ;
CSVQuotedCell  = '"' (AnyByte - '"' | '"' '"')* '"' ;
                 (* RFC 4180 doubled-quote escape *)
CSVLineTerm    = "0x0A" | "0x0D" "0x0A" | "0x0D" ;
```

Each row maps to `Expr(⟨ Sym(c₀), Sym(c₁), …, Sym(cₙ₋₁) ⟩)`; an empty
row maps to `Sym("")` (informative; current MORK rejects empty cells).

## A.6 Productions cross-reference [I]

| Production | Defining section |
|------------|------------------|
| `Program` | §02.1 |
| `Sexpr` | §02.2 |
| `Variable` | §01.4 + §02.4 |
| `BareSym` | §01.5.1 |
| `QuotedSym` | §01.5.2 |
| `Expression` | §02.3 |
| `Whitespace` | §01.2 |
| `LineComment` | §01.3 |
| `NewVar`, `VarRef`, `Symbol`, `Expression` (encoded) | §04.2 |
| `JsonValue → MM2Atom` | §16 |
| `CSVRow` | §16.5 |

## A.7 Error productions [I]

The parser raises diagnostics (per §1.8) for:

- Open paren without matching close (`UnexpectedEOF`).
- Bare close paren (`UnexpectedRightBracket`).
- Quoted symbol without closing quote (`UnexpectedEOF` or `UnfinishedEscapeSequence`).
- More than 64 distinct variable identifiers in one top-level expression
  (`TooManyVars`).
- Symbol token longer than 63 bytes (`SymbolOverflow` — informative
  diagnostic name).
- Expression arity exceeding 63 (`ArityOverflow` — informative
  diagnostic name).

These error productions are not in the grammar above; they are
side-conditions checked at parse time and signaled per §1.8.

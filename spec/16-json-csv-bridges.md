# §16 — JSON / CSV bridges

MM2 supports two non-MM2 input formats: JSON and CSV. This chapter
specifies their transduction into MM2 byte-encoded atoms.

## 16.1 JSON via Transcriber [N]

The JSON parser (`MORK-main/frontend/src/json_parser.rs`) emits parse
events through a `Transcriber` trait:

```rust
trait Transcriber {
    fn descend_index(&mut self);
    fn ascend_index(&mut self);
    fn write_empty_array(&mut self);
    fn descend_key(&mut self);
    fn ascend_key(&mut self);
    fn write_empty_object(&mut self);
    fn write_string(&mut self, s: &str);
    fn write_number(&mut self, neg: bool, mantissa: u64, exponent: i64);
    fn write_true(&mut self);
    fn write_false(&mut self);
    fn write_null(&mut self);
    fn begin(&mut self);
    fn end(&mut self);
}
```

The reference space-transcriber is at
`MORK-main/kernel/src/space.rs:277-315 (SpaceTranscriber)`.

## 16.2 J-OBJ-PAIR [N]

```
                  JSON object  { k₀:v₀, k₁:v₁, …, kₙ₋₁:vₙ₋₁ }, n ≥ 1
                  vᵢ' := transcribe(vᵢ) per §16
                ─────────────────────────────────────────────── (J-OBJ-PAIR)
                  Expr(⟨ Pair(Sym(k₀), v₀'),
                         Pair(Sym(k₁), v₁'),
                         …,
                         Pair(Sym(kₙ₋₁), vₙ₋₁') ⟩)
```

Where `Pair(a, b) := Expr(⟨ a, b ⟩)` (an arity-2 expression).

A non-empty object becomes an arity-`n` expression of arity-2 pair
children, each pair carrying a key (Symbol) and a transcribed value.

## 16.3 J-ARR-PAIR [N]

```
                  JSON array  [v₀, v₁, …, vₙ₋₁], n ≥ 1
                  vᵢ' := transcribe(vᵢ)
                  idxᵢ := Sym(decimal_string(i))                 (e.g., Sym("0"), Sym("1"))
                ─────────────────────────────────────────────── (J-ARR-PAIR)
                  Expr(⟨ Pair(idx₀, v₀'),
                         Pair(idx₁, v₁'),
                         …,
                         Pair(idxₙ₋₁, vₙ₋₁') ⟩)
```

Arrays are encoded with explicit decimal-string indices, mirroring
the JS-object semantics but preserving order.

## 16.4 J-NUM-EXP [N]

```
                  JSON number  ⟨ neg : bool ; mantissa : u64 ; exponent : i64 ⟩
                  text_form := canonicalize_decimal(neg, mantissa, exponent)
                ───────────────────────────────────────────── (J-NUM-EXP)
                  Sym(text_form)
```

JSON numbers are stored as Symbol atoms whose payload is the canonical
decimal string. The MORK parser emits a structured representation
(neg/mantissa/exponent); conformant implementations MAY use any
canonicalization that round-trips byte-equal across the same input.

## 16.5 J-EMPTY [N]

```
                  JSON empty array  []           →  Sym("[]")
                  JSON empty object  {}           →  Sym("{}")
                  JSON null                       →  Sym("null")
                  JSON true                       →  Sym("true")
                  JSON false                      →  Sym("false")
```

These five primitives become specific Symbol atoms.

## 16.6 CSV via load_csv [N]

The CSV parser is at `MORK-main/kernel/src/space.rs:509+ (load_csv)`.
The format is RFC 4180 with these specifics:

### CSV-ROW [N]

```
                  one CSV row  c₀, c₁, …, cₙ₋₁
                ────────────────────────────────────────── (CSV-ROW)
                  Expr(⟨ Sym(c₀), Sym(c₁), …, Sym(cₙ₋₁) ⟩)
```

Each non-empty CSV row becomes an arity-`n` expression of Symbol
children, where each cell's bytes are the symbol's payload.

CSV reading is currently NOT wired into `mork convert` (the
`Format::CSV` enum is declared but the dispatch is incomplete; see
§12.3.1). v0.1.0 normatively specifies the format; the implementation
landing of this is left to a future MORK release.

## 16.7 Round-trip behavior (informative) [I]

Round-trip identity is NOT guaranteed for JSON/CSV across the
transduction:

- A JSON number `0.1` may transcribe to `"0.1"` and re-emit as
  `"1e-1"` or `"0.1"` depending on the writer's canonicalization.
- A CSV cell containing embedded quotes is transduced to a Symbol
  with quotes stripped; re-emission may add them back inconsistently.

Conformant implementations MUST produce byte-identical TRANSDUCTION
results from byte-identical inputs (i.e., `Σ₀ = transcribe(input)` is
deterministic), but need not preserve a round-trip identity.

## 16.8 Source reference [I]

| Definition | MORK location |
|------------|---------------|
| JSON parser | `MORK-main/frontend/src/json_parser.rs` |
| `SpaceTranscriber` | `MORK-main/kernel/src/space.rs:277-315` |
| `load_csv` | `MORK-main/kernel/src/space.rs:509+` |
| `mork convert` dispatch | `MORK-main/kernel/src/main.rs:5908-6004` |

## 16.9 Resolutions [I]

- **CSV input wiring.** **MORK gap, tracked in §E.3.** v0.1.0
  normatively specifies CSV input format; landing is reserved for
  v0.2.0.
- **JSON number canonicalization.** **Normative for v0.1.0.** Any
  canonical form is acceptable provided it's deterministic for the
  same input. Round-trip identity (parse → emit → parse) is NOT
  required.
- **CRLF in CSV.** **Normative for v0.1.0.** The CSV reader accepts
  both CRLF and LF line terminators (per RFC 4180); the MM2 lexer
  (§1.2) accepts only LF. The two parsers are distinct: CSV input
  is converted to MM2 atoms by `load_csv`, not parsed by the MM2
  lexer.

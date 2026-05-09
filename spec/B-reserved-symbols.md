# §B — Reserved Symbols [N]

This appendix is the normative catalogue of every symbol whose
behaviour is fixed by the spec. Programs MAY shadow these symbols
locally (e.g., via a `(my-foo …)` fact that happens to use the name
`+`), but the kernel will still interpret the symbol per its
catalogue entry whenever the byte payload appears in the head
position of a recognized sink/source/exec construct.

The catalogue is split into eight tables; cross-references to defining
chapters are normative.

## §B.1 Parser tokens (informative) [I]

The following bytes are reserved at fresh-token position by the
lexical grammar (§01). They are NOT symbols in the abstract sense;
they delimit other tokens.

| Byte | Role | Section |
|------|------|---------|
| `(` (`0x28`) | Open expression | §1.6 |
| `)` (`0x29`) | Close expression | §1.6 |
| `;` (`0x3B`) | Begin line comment | §1.3 |
| `$` (`0x24`) | Begin variable | §1.4 |
| `"` (`0x22`) | Begin quoted symbol | §1.5.2 |
| `0x20`, `0x09`, `0x0A` | Whitespace | §1.2 |

## §B.2 Exec / I / O directives [N]

| Symbol | Arity | Bytestring shape | Role | Section |
|--------|-------|------------------|------|---------|
| `exec` | (head) | `(exec ℓ π̂ τ̂)` arity 4 | Rewrite rule head | §06 |
| `,` | (head) | `(, e₁ … eₙ)` | Pattern/template tuple constructor | §06.2, §06.3 |
| `I` | (head) | `(I e₁ … eₙ)` | Source-side tuple marker | §06.2 |
| `O` | (head) | `(O e₁ … eₙ)` | Sink-side tuple marker | §06.3 |

## §B.3 Sink heads [N]

| Symbol | Arity | Section | Feature |
|--------|-------|---------|---------|
| `+` | 2 | §10.2 add | — |
| `-` | 2 | §10.3 remove | — |
| `U` | 2 | §10.4 union | — |
| `AU` | 2 | §10.5 anti-union | — |
| `head` | 3 | §10.6 head-once | — |
| `count` | 4 | §10.7 count | — |
| `hash` | 4 | §10.8 hash | — |
| `sum` | 4 | §10.9 sum | — |
| `fsum` | 4 | §10.10 float sum | — |
| `fmin` | 4 | §10.10 float min | — |
| `fmax` | 4 | §10.10 float max | — |
| `fprod` | 4 | §10.10 float prod | — |
| `and` | 4 | §10.11 bitwise AND | — |
| `ACT` | 3 | §10.12 actor write | — |
| `pure` | 4 | §10.13 grounded invoke | `grounding` |
| `wasm` | 3 | §10.14 wasm invoke | `wasm` |
| `z3` | 3 | §10.15 z3 sink | `z3` |

## §B.4 Source heads [N]

| Symbol | Arity | Section | Feature |
|--------|-------|---------|---------|
| `BTM` | 2 | §9.2 trie source | — |
| `ACT` | 3 | §9.3 actor read | — |
| `==` | 3 | §9.4 equality | — |
| `!=` | 3 | §9.4 inequality | — |
| `z3` | 3 | §9.5 z3 source | `z3` |

## §B.5 Pure-function generic helpers [N] [feature `grounding`]

These ten functions are the cross-type helpers. Section §15 specifies
the FFI ABI; this catalogue specifies the names and arities.

| Name | Arity | Description |
|------|-------|-------------|
| `ifnz` | 3 or 5 | `(ifnz <symbol> then <nz-expr> [else <z-expr>])`. A symbol is FALSE iff every byte is `0x00`; else TRUE. |
| `tuple` | n | Build `Expr(⟨arg₁, …, argₙ⟩)` from `n` args |
| `reverse_symbol` | 1 | Reverse the byte order of a symbol's payload |
| `collapse_symbol` | n | Concatenate `n` symbol payloads into one |
| `explode_symbol` | 1 | Split a symbol into a tuple of single-byte symbols |
| `hash_expr` | 1 | gxhash of an expression's encoded bytes |
| `encode_hex` | 1 | Hex-encode a symbol's payload |
| `decode_hex` | 1 | Hex-decode a symbol; errors on non-hex input |
| `encode_base64url` | 1 | Base64URL-encode a symbol's payload |
| `decode_base64url` | 1 | Base64URL-decode a symbol; errors on non-base64URL input |

> **Source reference [I].** `MORK-main/kernel/src/pure.rs:868-881`.

## §B.6 Pure-function typed ladders [N] [feature `grounding`]

Each typed family ships a uniform set of operations. Within a
family, the operation name is **`<op>_<type>`** for nullary/unary/
binary verbs, **`<verb>_<type>`** for variadic reductions, OR
**`<type>_<conv>`** for casts and conversions. The catalogue is
authoritative; family membership is determined by registration in
`MORK-main/kernel/src/pure.rs::register`.

### §B.6.1 Unsigned-integer family `u8`, `u16`, `u32`, `u64`, `u128` [N]

For each `T ∈ {u8, u16, u32, u64, u128}` (=  20 verbs × 5 types =
100 functions), and additional `u32_eq`:

| Name | Arity | Type signature | Description |
|------|-------|----------------|-------------|
| `T_zeros` | 0 | `() → Sym(T-payload)` | Zero literal |
| `T_ones` | 0 | `() → Sym(T-payload)` | All-ones literal |
| `T_not` | 1 | `Sym → Sym` | bitwise NOT |
| `T_swap_bytes` | 1 | `Sym → Sym` | byte-swap (endian flip) |
| `T_leading_zeros` | 1 | `Sym → Sym` | count leading zero bits |
| `T_leading_ones` | 1 | `Sym → Sym` | count leading one bits |
| `T_count_zeros` | 1 | `Sym → Sym` | popcount of zeros |
| `T_count_ones` | 1 | `Sym → Sym` | popcount of ones |
| `T_reverse_bits` | 1 | `Sym → Sym` | bit-reverse |
| `T_nand` | 2 | `Sym × Sym → Sym` | NAND |
| `T_andn` | 2 | `Sym × Sym → Sym` | AND-NOT |
| `T_nor` | 2 | `Sym × Sym → Sym` | NOR |
| `T_xor` | 2 | `Sym × Sym → Sym` | XOR |
| `T_xnor` | 2 | `Sym × Sym → Sym` | XNOR |
| `T_shl` | 2 | `Sym × Sym → Sym` | shift-left (errors on overflow) |
| `T_shr` | 2 | `Sym × Sym → Sym` | shift-right (errors on overflow) |
| `T_ternarylogic` | 4 | `Sym × Sym × Sym × Sym → Sym` | 256-row truth-table evaluator |
| `T_and` | n | `Sym × … → Sym` | n-ary AND |
| `T_or` | n | `Sym × … → Sym` | n-ary OR |
| `T_parity` | n | `Sym × … → Sym` | n-ary XOR (parity) |

Special: **`u32_eq`** (arity 2) — equality predicate on `u32`-payloads,
returning `Sym([0x01])` for equal and `Sym([0x00])` for unequal.

> **Source reference [I].** `MORK-main/kernel/src/pure.rs:887-991`
> (with `u32_eq` at line 929).

### §B.6.2 Signed-integer family `i8`, `i16`, `i32`, `i64`, `i128` [N]

For each `T ∈ {i8, i16, i32, i64, i128}`, the registry contains
13 per-type verbs (`T_one` + 8 unary/binary/ternary +
4 variadic reductions), 4 signed-→-signed casts (`T_as_iM` for
`M ≠ T`), 2 signed-→-float casts (`T_as_fM` for `M ∈ {f32, f64}`),
and 2 string conversions (`T_from_string`, `T_to_string`) — that
is 21 functions per type and 105 functions total across the five
signed types:

| Name | Arity | Type signature | Description |
|------|-------|----------------|-------------|
| `T_one` | 0 | `() → Sym(T-payload)` | Constant 1 |
| `neg_T` | 1 | `Sym → Sym` | Negate (errors on min-value) |
| `abs_T` | 1 | `Sym → Sym` | Absolute value |
| `signum_T` | 1 | `Sym → Sym` | Sign function (-1, 0, 1) |
| `sub_T` | 2 | `Sym × Sym → Sym` | Subtraction (errors on overflow) |
| `div_T` | 2 | `Sym × Sym → Sym` | Division (errors on /0 or overflow) |
| `mod_T` | 2 | `Sym × Sym → Sym` | Modulo (errors on /0) |
| `pow_T` | 2 | `Sym × Sym → Sym` | Power (errors on overflow) |
| `clamp_T` | 3 | `Sym × Sym × Sym → Sym` | Clamp `x` to `[lo, hi]` |
| `sum_T` | n | `Sym × … → Sym` | n-ary sum |
| `product_T` | n | `Sym × … → Sym` | n-ary product |
| `max_T` | n | `Sym × … → Sym` | n-ary max |
| `min_T` | n | `Sym × … → Sym` | n-ary min |
| `T_as_iM` | 1 | `Sym(iN) → Sym(iM)` | Sign-extending cast across signed types (M ∈ {i8,i16,i32,i64,i128}) |
| `T_as_fM` | 1 | `Sym(iN) → Sym(fM)` | Cast to float (M ∈ {f32, f64}) |
| `T_from_string` | 1 | `Sym(ASCII-decimal) → Sym(T-payload)` | Parse decimal |
| `T_to_string` | 1 | `Sym(T-payload) → Sym(ASCII-decimal)` | Format decimal |

> **Source reference [I].** `MORK-main/kernel/src/pure.rs:993-1101`.

### §B.6.3 Float family `f32`, `f64` [N]

For each `T ∈ {f32, f64}`:

| Name | Arity | Type signature | Description |
|------|-------|----------------|-------------|
| `inf_T` | 0 | `() → Sym` | +∞ |
| `neginf_T` | 0 | `() → Sym` | −∞ |
| `e_T` | 0 | `() → Sym` | Euler's number |
| `pi_T` | 0 | `() → Sym` | π |
| `tau_T` | 0 | `() → Sym` | τ = 2π |
| `phi_T` | 0 | `() → Sym` | φ (golden ratio) |
| `to_radians_T` | 1 | `Sym → Sym` | Degrees → radians |
| `to_degrees_T` | 1 | `Sym → Sym` | Radians → degrees |
| `sin_T`, `cos_T`, `tan_T` | 1 | `Sym → Sym` | Trigonometric |
| `asin_T`, `acos_T`, `atan_T` | 1 | `Sym → Sym` | Inverse trig |
| `sinh_T`, `cosh_T`, `tanh_T` | 1 | `Sym → Sym` | Hyperbolic |
| `asinh_T`, `acosh_T`, `atanh_T` | 1 | `Sym → Sym` | Inverse hyperbolic |
| `neg_T`, `abs_T`, `floor_T`, `ceil_T`, `round_T`, `sqrt_T`, `cbrt_T`, `exp_T`, `exp2_T`, `ln_T`, `log2_T`, `log10_T`, `trunc_T`, `recip_T`, `fract_T`, `signum_T` | 1 | `Sym → Sym` | Standard unary |
| `copysign_T` | 2 | `Sym × Sym → Sym` | IEEE-754 copysign |
| `powf_T` | 2 | `Sym × Sym → Sym` | Float exponent |
| `powi_T` | 2 | `Sym(T) × Sym(i32) → Sym(T)` | Integer exponent |
| `sub_T` | 2 | `Sym × Sym → Sym` | Subtraction |
| `div_T` | 2 | `Sym × Sym → Sym` | Division |
| `atan2_T` | 2 | `Sym × Sym → Sym` | Two-arg arctan |
| `hypot_T` | 2 | `Sym × Sym → Sym` | √(x² + y²) without overflow |
| `clamp_T` | 3 | `Sym × Sym × Sym → Sym` | Clamp |
| `sum_T`, `product_T`, `max_T`, `min_T` | n | `Sym × … → Sym` | Variadic reductions |
| `T_as_iM` | 1 | `Sym(T) → Sym(iM)` | Cast to signed int (M ∈ {i8,i16,i32,i64,i128}) |
| `T_as_fM` | 1 | `Sym(T) → Sym(fM)` | Cast between floats (M ∈ {f32, f64}, M ≠ T) |
| `T_from_string` | 1 | `Sym(ASCII-decimal) → Sym(T)` | Parse |
| `T_to_string` | 1 | `Sym(T) → Sym(ASCII-decimal)` | Format |

> **Source reference [I].** `MORK-main/kernel/src/pure.rs:1103-1215`.

## §B.7 std.mm2 reserved heads [N]

| Symbol | Role | Section |
|--------|------|---------|
| `std` | Top-level head of every fact in `std.mm2` | §13 |
| `get` | Sub-head; identifies a tuple-projection rule | §13 |

## §B.8 Programmer-idiom symbols (informative) [I]

The following symbols appear in MORK example programs but are NOT
reserved by the kernel. Programs MAY redefine them. Listed for
reader cross-reference and to avoid accidental name collisions in
new conformance fixtures:

| Symbol | Idiom | Source |
|--------|-------|--------|
| `MACRO_EXPAND` | Locus-shape priority idiom | §17.4; `decision_tree_learning.mm2:55-66` |
| `clocked` | Locus-shape clock idiom | §17.5; `counter_machine_5.mm2:68-73` |
| `repeat` | Locus-shape repeat idiom | §17.6; `odd_even_sort.mm2:14-15` |
| `S` | Peano-successor head | §17.7; `ancestor.mm2`, `counter_machine_5.mm2` |
| `Z` | Peano-zero | §17.7 |
| `IC` | Increment / counter convention | informative |
| `R` | "Remove" or "Result" convention | informative |
| `petri` | Petri-net example head | informative |
| `phase` | Pipeline-phase idiom | informative |
| `result` | Result wrapper convention | informative |
| `Line`, `Transitive`, `Straight`, `Reverse` | Toy-example heads | `transitive.mm2`, `ancestor.mm2` |

These idiom names are NOT load-bearing on the kernel and a future
revision MAY repurpose them; programs SHOULD therefore choose stable
identifiers in production code.

## §B.9 Symbol → defining section index [I]

| Symbol | Section |
|--------|---------|
| `exec` | §06 |
| `,` | §06.2/§06.3 |
| `I` | §06.2 |
| `O` | §06.3 |
| `+` | §10.2 |
| `-` | §10.3 |
| `U` | §10.4 |
| `AU` | §10.5 |
| `head` | §10.6 |
| `count` | §10.7 |
| `hash` | §10.8 |
| `sum` | §10.9 |
| `fsum`, `fmin`, `fmax`, `fprod` | §10.10 |
| `and` | §10.11 |
| `ACT` | §9.3, §10.12 |
| `pure` | §10.13 |
| `wasm` | §10.14 |
| `z3` | §9.5, §10.15 |
| `BTM` | §9.2 |
| `==`, `!=` | §9.4 |
| `std`, `get` | §13 |
| Generic helpers | §B.5 |
| Typed pure-fn ladders | §B.6 |

A conformant implementation MUST recognize every symbol in §B.2–§B.7
in its prescribed shape. Recognition of §B.8 symbols is purely
syntactic — they are ordinary symbols with no special kernel
behaviour.

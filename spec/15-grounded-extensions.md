# §15 — Grounded extensions ★ [feature `grounding`]

The `(pure …)` sink (§10.13) invokes a **grounded function** from a
runtime-extensible **FFI registry**. This chapter normatively
specifies the C ABI for grounded functions, the registration protocol,
and the per-type pure-fn ladders shipped with the reference
implementation.

The complete pure-fn name catalogue is in Appendix B (§B.5 generic
helpers, §B.6 typed ladders). This chapter specifies *how* such
functions are called and the contract every conformant grounded
function MUST satisfy.

## 15.1 The C ABI [N]

A grounded function is a Rust extern-C function of type:

```c
// equivalent C declaration
typedef enum {
  EvalError_NotEnoughSpace = 0,
  EvalError_Msg = 1,
  // payload encoding is implementation-defined
} EvalErrorTag;

typedef struct {
  EvalErrorTag tag;
  /* discriminator-dependent payload */
} EvalError;

typedef int (*FuncPtr)(
    void *expr_source,    /* mut ExprSource ABI */
    void *expr_sink       /* mut ExprSink ABI   */
);
```

Concretely, the Rust type signature (normative; treat the C form as
an informative cast):

```rust
extern "C" fn(
    src:  *mut ExprSource,
    sink: *mut ExprSink,
) -> Result<(), EvalError>
```

The reference declaration is at
`MORK-main/experiments/eval-ffi/src/lib.rs:13-37`.

### G-INVOKE [N]

```
                  f registered in EvalScope under name N
                  args  = (a₁, …, aₙ)  (template's bound expression children)
                  src   = ExprSource over args
                  sink  = ExprSink for output
                  f(src, sink) returns Ok
                ──────────────────────────────────────────── (G-INVOKE)
                  output := bytes drained from sink
                  the calling (pure …) sink uses output as the result
```

The function reads its input atoms from the `ExprSource`, writes its
output atom into the `ExprSink`, and returns `Ok(())`. On error, it
returns `Err(EvalError::*)`; the kernel currently silently drops
errors and continues (§C tier-1).

## 15.2 ExprSource and ExprSink [N]

### 15.2.1 ExprSource [N]

`ExprSource` is the input-atom reader. Its public ABI:

```rust
unsafe fn consume_head(s: *mut ExprSource) -> Result<&[u8], EvalError>;
unsafe fn consume_head_check(s: *mut ExprSource, expected: &[u8])
    -> Result<usize, EvalError>;
unsafe fn consume_i32(s: *mut ExprSource) -> Result<i32, EvalError>;
unsafe fn consume_f32(s: *mut ExprSource) -> Result<f32, EvalError>;
unsafe fn consume<T: DeserializableExpr>(s: *mut ExprSource) -> Result<T, EvalError>;
```

`consume_head` reads the head Symbol of the next expression and
returns its byte payload. `consume_head_check` reads the head and
verifies it equals `expected`, returning the call's argument count.
`consume_i32` and `consume_f32` read a `Sym` whose payload is
exactly 4 bytes big-endian for the corresponding numeric type.

Wider numeric types (`i64`, `f64`, `u8`/`u16`/`u32`/`u64`/`u128`,
`i8`/`i16`/`i128`) are read via the generic `consume::<T>` plus
implementations of the `DeserializableExpr` trait in
`mork-expr`. Each type's `DeserializableExpr` impl decodes from a
big-endian fixed-width Symbol payload of `size_of::<T>()` bytes.

> **Source reference [I].**
> `MORK-main/experiments/eval-ffi/src/source.rs` defines
> `consume_head` (line 90), `consume_head_check` (line 110),
> `consume_i32` (line 121), `consume_f32` (line 137), and the
> generic `consume::<T>` (line 152). The `DeserializableExpr` trait
> lives in `MORK-main/expr/src/macros.rs`.

### 15.2.2 ExprSink [N]

`ExprSink` is the output-atom writer. Its public ABI:

```rust
unsafe fn write(s: *mut ExprSink, item: SourceItem) -> Result<(), EvalError>;
unsafe fn extend_from_slice(s: *mut ExprSink, bytes: &[u8])
    -> Result<(), EvalError>;
```

Where `SourceItem` is the dispatch payload defined in `mork-expr`:

```rust
pub enum SourceItem<'a> {
    Tag(Tag),           // emit a tag byte (NewVar, VarRef(i), SymbolSize(k), Arity(n))
    Symbol(&'a [u8]),   // emit a Symbol atom: tag SymbolSize(|payload|) + payload bytes
}
```

Writing an arity-`n` expression is `write(SourceItem::Tag(
Tag::Arity(n)))` followed by `n` further atom writes. Writing a
fresh variable is `write(SourceItem::Tag(Tag::NewVar))`. Writing a
back-reference is `write(SourceItem::Tag(Tag::VarRef(i)))`. Writing
a Symbol is `write(SourceItem::Symbol(&payload))`.

The MM2 byte encoding (§04) constrains symbol payloads to 1..=63
bytes. Conformant FFI implementations SHOULD validate this at the
sink layer; pure-fn helpers in `MORK-main/kernel/src/pure.rs:795`
raise `EvalError::Msg("new symbol can not be larger than 63
bytes")` when constructing oversize payloads. v0.2.0 reserves
normative validation at the sink layer (currently a `debug_assert!`
only in `experiments/eval-ffi/src/sink.rs:66`; see §E.3).

After writing arity-`n`, the sink expects exactly `n` further atom
writes (recursively); the kernel does not enforce this — undefined
behavior results from sinks that write malformed structures.

> **Source reference [I].**
> `MORK-main/experiments/eval-ffi/src/sink.rs` defines `write`
> (lines 57-72), `extend_from_slice` (line 75+), `new`,
> `with_capacity`, and `finish`. `SourceItem` is defined in
> `MORK-main/expr/src/lib.rs`.

## 15.3 EvalError [N]

```rust
pub enum EvalError {
    NotEnoughSpace,                 // sink overflow
    Msg { ptr: *const u8, len: usize }, // static C-string slice
}
```

### G-ERROR [N]

```
                  f returns Err(e)
                  e ∈ { NotEnoughSpace, Msg{ptr, len} }
                ────────────────────────────────────────── (G-ERROR)
                  the calling (pure …) sink emits no insertion
                  (kernel logs at debug level and continues)
```

The error is semantically a "this match contributes no result";
other matches in the same firing continue normally.

v0.2.0 reserves a tier-2 `(Error … FFIShapeMismatch)` atom replacing
this silent drop with first-class diagnostic output.

## 15.4 EvalScope and registration [N]

The runtime maintains a registry `EvalScope` mapping function names
(UTF-8 strings of length ≤ 63 bytes when encoded) to `FuncPtr`
plus a `FuncType`:

```rust
pub enum FuncType {
    Pure,    // result substitutes for the call
    Macro,   // result is itself an expression to re-evaluate
}

impl EvalScope {
    pub fn add_func(&mut self, name: &str, ptr: FuncPtr, ty: FuncType);
}
```

Names are UTF-8 by type; non-UTF-8 names are rejected at the type
level. Internally the registry hashes the name's UTF-8 byte form,
so a Symbol atom with the same byte payload as `name.as_bytes()`
dispatches to this function.

### G-REGISTER [N]

```
                  scope.add_func(name, ptr, ty)
                ────────────────────────────────────────── (G-REGISTER)
                  scope[name] := (ptr, ty)
```

The reference implementation registers all built-in pure-fns at
startup via `MORK-main/kernel/src/pure.rs::register`
(line 868+).

External hosts (e.g., third-party shared libraries loaded via
`dlopen`) register their own functions through the same `add_func`
API. The C ABI of `FuncPtr` is the **normative interop contract**.

> **Source reference [I].**
> `MORK-main/experiments/eval/src/lib.rs:32-150` defines `EvalScope`.

## 15.5 Built-in pure-fn families [N]

The reference implementation ships with 5 pure-fn families:

| Family | Type set | Section |
|--------|----------|---------|
| Generic helpers | various | §B.5 |
| Unsigned integers | `u8 u16 u32 u64 u128` | §B.6.1 |
| Signed integers | `i8 i16 i32 i64 i128` | §B.6.2 |
| Floats | `f32 f64` | §B.6.3 |

Each family's complete name list is in Appendix B; the rest of this
section establishes per-family invariants.

### G-PURE-FAM-NUMERIC [N]

For every numeric pure-fn `f`:

- The function name is the concatenation `<op>_<type>` (e.g.,
  `sum_i32`, `product_f64`, `u8_count_ones`). Some functions use the
  inverted form `<type>_<op>` (e.g., `i32_from_string`,
  `f64_to_string`, `u8_andn`); the catalogue in §B.6 is authoritative.
- Numeric symbols are stored as **big-endian fixed-width** byte
  payloads inside Symbol atoms. `i32` is 4 bytes; `f64` is 8 bytes;
  etc.
- Conversions between numeric types use sign-extending or
  zero-extending semantics matching Rust's `as` operator.
- The `_from_string` family parses an ASCII-decimal symbol into the
  corresponding numeric type. The `_to_string` family formats in the
  inverse direction.

### G-PURE-FAM-CONST [N]

Nullary numeric constants (`zeros`, `ones`, `inf`, `pi`, etc.) emit a
fixed-width payload symbol in canonical big-endian form.

### G-PURE-FAM-VARIADIC [N]

Variadic reductions (`sum`, `product`, `max`, `min`, `and`, `or`,
`parity`) accept an arity-N expression of fixed-width payload symbols
and return a single fixed-width payload symbol.

## 15.6 Dispatch by head [N]

The `(pure ctx slot e)` sink (§10.13) reads `e` as the FFI call:

```
                  e = Expr(⟨ Sym(f), arg₁, …, argₙ ⟩)
                  scope[f] = (ptr, ty)
                ──────────────────────────────────────── (G-DISPATCH-HEAD)
                  invoke ptr(src=ExprSource over args, sink=ExprSink)
                  on Ok: substitute sink's bytes for slot in ctx
                  on Err: skip this binding
```

If `scope[f]` is undefined (the head is not registered), the kernel
panics today (`unrecognized pure call`) — v0.2.0 reserves a tier-2
`(Error … UnknownPureFn)` atom.

## 15.7 The `'` quote pseudo-function [N]

A reserved name `'` (apostrophe, single byte `0x27`) is auto-registered
by `EvalScope::new` as a quote operator that returns its argument
verbatim:

```
                  e = Expr(⟨ Sym("'"), arg ⟩)
                ──────────────────────────────── (G-QUOTE)
                  invoke produces output := arg
```

This allows MM2 programs to suppress one level of FFI evaluation
inside a `(pure …)` template.

> **Source reference [I].**
> `MORK-main/experiments/eval/src/lib.rs:14, 56`.

## 15.8 Macro-typed functions [I]

A function registered with `FuncType::Macro` returns an EXPRESSION
that is itself fed back to `EvalScope::eval` (recursive). This is
useful for `tuple` (§B.5) which builds n-ary expressions from
arguments. Macro-typed functions are observable as pure-typed up to
fixpoint; the spec normatively requires fixpoint termination, but
does not require any specific evaluation strategy beyond one
recursive re-evaluation per macro return.

## 15.9 Resolutions [I]

- **Error model promotion.** **Resolved per §C tier-2.** v0.1.0
  documents silent-drop semantics descriptively; v0.2.0 reserves
  first-class `(Error … FFIShapeMismatch fn)` atoms (§C.3).
- **Pure-fn versioning.** **Normative for v0.1.0.** Each
  kernel-required FFI fn pins to a MINOR version (§21.2);
  impl-defined extensions are allowed under §18. The §B.6
  catalogue is normative-required for Core+ profiles.
- **Big-endian payload.** **Normative for v0.1.0.** All numeric
  payloads are big-endian fixed-width. Little-endian or ULEB-128
  variants are reserved for v0.2.0 under a feature flag; see §E.3.

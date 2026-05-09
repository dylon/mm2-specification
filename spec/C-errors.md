# §C — Error taxonomy [N]

This appendix specifies how MM2 implementations report failure modes.
v0.1.0 adopts a **two-tier policy**:

- **Tier 1 (descriptive of MORK-main today).** Documents every panic
  site, log-drop site, FFI `EvalError`, and parser `ParserError` in
  the reference implementation. Conformant implementations MUST
  eventually eliminate panics; the corresponding entries below
  identify *which conditions a future tier-2 (Error …) atom would
  cover*.
- **Tier 2 (reserved for v0.2.0).** Defines a first-class
  `(Error <atom> <code> <message>)` atom emitted to a designated
  diagnostic locus. Conformant implementations starting at v0.2.0
  MUST emit such atoms.

## §C.1 Tier-1 class taxonomy [N]

Every observable failure in v0.1.0 falls into one of five classes.

### §C.1.1 Class C.1 — Panic [N]

The Rust process aborts with an unhandled panic. Stderr carries the
panic message; exit code is non-zero.

| Site | Trigger | v0.1.0 requirement | Tier-2 reservation |
|------|---------|--------------------|---------------------|
| `kernel/src/sinks.rs:1275` `panic!("unrecognized sink")` | Template head not in §B.3 | Conformant impls SHALL eliminate by v1.0 | `(Error … UnrecognizedSink head)` |
| `kernel/src/sinks.rs:1261` `panic!("MORK was not built with the wasm feature")` | `(wasm …)` template under impl without `wasm` feature | SHALL eliminate by v1.0 | `(Error … FeatureMissing wasm)` |
| `kernel/src/sinks.rs:1267` `panic!("MORK was not built with the grounding feature")` | `(pure …)` template under impl without `grounding` | SHALL eliminate by v1.0 | `(Error … FeatureMissing grounding)` |
| `kernel/src/sinks.rs:1273` `panic!("MORK was not built with the z3 feature")` | `(z3 …)` template under impl without `z3` | SHALL eliminate by v1.0 | `(Error … FeatureMissing z3)` |
| `kernel/src/sources.rs:229` `panic!("MORK was not built with the z3 feature")` | `(z3 …)` source under impl without `z3` | SHALL eliminate by v1.0 | `(Error … FeatureMissing z3)` |
| `kernel/src/sinks.rs:285` `panic!("act not the right shape")` | `(ACT …)` template malformed | SHALL eliminate | `(Error … MalformedSink ACT)` |
| `kernel/src/sources.rs:78` `panic!("act not the right shape")` | `(ACT …)` source malformed | SHALL eliminate | `(Error … MalformedSource ACT)` |
| `kernel/src/sources.rs:109` `panic!("z3 not the right shape …")` | Malformed `(z3 …)` source | SHALL eliminate | `(Error … MalformedSource z3)` |
| `kernel/src/sources.rs:171` `panic!("comparator not implemented")` | Source head other than `==` / `!=` reaches `CmpSource` | SHALL eliminate | (kernel-internal; not user-visible if §B obeyed) |
| `kernel/src/space.rs:1100` `.expect("z3: command not found")` | Z3 child process missing on PATH | SHALL eliminate | `(Error … Z3BinaryMissing)` |
| `kernel/src/space.rs:1045` `panic!("non existent z3 {instance}")` | Z3 instance referenced before creation | SHALL eliminate | `(Error … Z3InstanceUnknown instance)` |
| `kernel/src/sources.rs:233` `unreachable!()` | Source head not in §B.4 | SHALL eliminate | `(Error … UnrecognizedSource head)` |
| `kernel/src/space.rs:852` `panic!("{:?}", other)` | Top-level parser-error fallthrough: any `ParserError` other than `InputFinished` (e.g., `TooManyVars`, `UnexpectedEOF`, `UnexpectedRightBracket`, `UnfinishedEscapeSequence`, `NotArity`); see §C.1.4 | SHALL eliminate by propagating via `Result` | `(Error … ParseError variant)` |
| `kernel/src/main.rs:6003` `panic!("unsupported conversion")` | `mork convert <ifmt> <ofmt>` with `(ifmt, ofmt)` not in §12.3.1's wired set | SHALL eliminate by emitting an informative diagnostic | `(Error … UnsupportedConversion ifmt ofmt)` |

### §C.1.2 Class C.2 — Silent log drop [N]

The kernel logs to `env_logger` at `error!` / `warn!` / `debug!`
level, then continues. Programs MUST NOT depend on log content
(§19.4).

| Site | Trigger | v0.1.0 requirement | Tier-2 reservation |
|------|---------|--------------------|---------------------|
| `kernel/src/space.rs:1730` `debug!(…not interpreting…)` | `interpret` returned `Err` (rule shape malformed) | Tests MUST NOT depend on log content | `(Error … MalformedExec rule)` |
| `kernel/src/space.rs:1684` `debug!(target: "interpret", "interpreting {…}", …)` | Per-rule trace at fire time | Informational | (none — pure trace) |
| `kernel/src/space.rs:1686` `trace!(target: "interpret", "on space {…}", …)` | Per-step space-content dump (debug-build only) | Informational | (none — pure trace) |

### §C.1.3 Class C.3 — EvalError (FFI) [N]

A grounded function returns `Err(EvalError::*)` to the calling
`(pure …)` sink. The kernel skips that binding and continues.

| `EvalError` variant | Trigger | v0.1.0 requirement | Tier-2 reservation |
|---------------------|---------|--------------------|---------------------|
| `NotEnoughSpace` | Sink output buffer exhausted | Skip binding; continue | `(Error … FFISpaceExhausted f)` |
| `Msg{ptr, len}` carrying various static C-strings: | | | |
| `"div 0"` | Integer/float division by zero | Skip; continue | `(Error … DivisionByZero f)` |
| `"shl overflow"`, `"shr overflow"` | Shift count exceeds type width | Skip; continue | `(Error … ShiftOverflow f)` |
| `"invalid symbol size of i32"` etc. | Numeric typed read on wrong-size payload | Skip; continue | `(Error … FFIShapeMismatch f size)` |
| `"only takes one argument"`, `"shaped …"` | Arity or shape mismatch | Skip; continue | `(Error … FFIShapeMismatch f shape)` |
| `"head is not a symbol"` | First child of FFI call is not a Symbol | Skip; continue | `(Error … FFIShapeMismatch f)` |
| `"new symbol can not be larger than 63 bytes"` | Sink writes a symbol > 63 bytes | Skip; continue | `(Error … SymbolOverflow f)` |
| `"failed to consume <T>"` | Source consumed wrong-tag atom | Skip; continue | `(Error … FFIShapeMismatch f T)` |
| `"only parses symbols"` | `_from_string` called on non-Symbol | Skip; continue | `(Error … FFIShapeMismatch f)` |
| `"ifnz no else branch"` | `(ifnz <sym> then <e>)` with sym = 0 and no else | Skip; continue | `(Error … IfnzNoElse)` |

### §C.1.4 Class C.4 — Parser error [N]

The textual parser raises a `ParserError` variant. The reference
implementation `unwrap()`s, causing a panic; conformant impls MUST
propagate via `Result`.

| `ParserError` variant | Trigger | Tier-2 reservation |
|-----------------------|---------|---------------------|
| `TooManyVars` | > 64 distinct variable identifiers in one top-level expression | `(Error … ParseTooManyVars n)` |
| `UnexpectedEOF` | EOF inside expression / quoted symbol / escape | `(Error … ParseUnexpectedEOF position)` |
| `NotArity` | Internal invariant violation; SHOULD NOT occur from valid source | `(Error … ParseInternal)` |
| `UnexpectedRightBracket` | Bare `)` outside any open expression | `(Error … ParseUnexpectedClose position)` |
| `UnfinishedEscapeSequence` | `\` inside quoted symbol followed by EOF | `(Error … ParseUnfinishedEscape)` |
| `InputFinished` | Informational; signals end of valid input | (NOT an error) |

> **Source reference [I].**
> `MORK-main/frontend/src/bytestring_parser.rs:14-22`.

### §C.1.5 Class C.5 — Format mismatch [N]

`mork convert <ifmt> <ofmt> …` warns to stdout if the input file's
extension does not match `<ifmt>`, then proceeds. This is purely
informative.

> **Source reference [I].**
> `MORK-main/kernel/src/main.rs:5908-6004`.

## §C.2 Diagnostic locus (tier-2, reserved) [N]

v0.2.0 reserves the diagnostic locus

```
   PREFIX_error  =  [ Arity(2) , SymbolSize(5) , 'e' , 'r' , 'r' , 'o' , 'r' ]
                =  [ 0x02, 0xC5, 0x65, 0x72, 0x72, 0x6F, 0x72 ]
```

A conformant v0.2.0 implementation routes every error to a sub-trie
under this prefix:

```
   (error <code-symbol> <argument-tuple>)
```

For example: `(error UnrecognizedSink (foo))`.

The structure mirrors MeTTa-spec §C; v0.2.0 will normatively require
each Class C.1–C.4 entry above to emit a corresponding `(error …)`
atom rather than panic or silently drop.

## §C.3 Tier-2 anticipated codes (informative) [I]

| Code | Type signature | Replaces tier-1 |
|------|----------------|------------------|
| `UnrecognizedSink` | `Sym(head)` | C.1 panic |
| `UnrecognizedSource` | `Sym(head)` | C.1 unreachable |
| `MalformedExec` | `Expr(rule)` | C.2 silent log |
| `MalformedSink` | `Sym(head)` | C.1 panic |
| `MalformedSource` | `Sym(head)` | C.1 panic |
| `FeatureMissing` | `Sym(feature)` | C.1 panic |
| `FFIShapeMismatch` | `Sym(fn) Expr(args)` | C.3 EvalError |
| `FFISpaceExhausted` | `Sym(fn)` | C.3 NotEnoughSpace |
| `DivisionByZero` | `Sym(fn)` | C.3 EvalError |
| `ShiftOverflow` | `Sym(fn)` | C.3 EvalError |
| `SymbolOverflow` | `Sym(fn) Sym(payload-prefix)` | C.3 EvalError |
| `IfnzNoElse` | `Sym(symbol)` | C.3 EvalError |
| `ParseTooManyVars` | `Sym(n-decimal)` | C.4 ParserError |
| `ParseUnexpectedEOF` | `Sym(pos-decimal)` | C.4 ParserError |
| `ParseUnexpectedClose` | `Sym(pos-decimal)` | C.4 ParserError |
| `ParseUnfinishedEscape` | `Sym(pos-decimal)` | C.4 ParserError |
| `Z3BinaryMissing` | `Sym("z3")` | C.1 panic |
| `Z3InstanceUnknown` | `Sym(instance)` | C.1 panic |
| `UnknownPureFn` | `Sym(fn)` | C.1 (would-be panic) |

## §C.4 Test fixture errors block [N]

The conformance YAML schema (§20.5) carries an `errors:` list. For
v0.1.0 fixtures, this list MUST be empty (since errors are panics or
silent drops, not first-class atoms). v0.2.0 fixtures MAY enumerate
expected `(error …)` atoms.

## §C.5 Resolutions [I]

- **Granularity of diagnostic atoms.** **Resolved per §C.3 tier-2
  catalogue.** Each error has a unique code; sub-cases (e.g.,
  `MalformedExec` for empty pattern vs. locus-with-vars) are
  reserved as distinct codes in v0.2.0.
- **Locus for diagnostics under multi-rule firing.** **Resolved
  per §C.2.** Multiple diagnostics in one firing produce a
  multiset of `(error …)` atoms routed to the diagnostic locus
  prefix.
- **Recoverable vs. fatal errors.** **Deferred to v0.2.0.** v0.1.0
  treats all panics as fatal. v0.2.0 may introduce a
  fatal/recoverable distinction; parser errors fatal, FFI shape
  errors recoverable; see §E.3.

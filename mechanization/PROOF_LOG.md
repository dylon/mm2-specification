# Proof Log

This file tracks the status of each module in the MM2 Coq
mechanization, including which lemmas are Qed'd, every Parameter
declaration, every Hypothesis declaration, and the citation each
non-proven assumption rests on.

## v0.1.0 status (2026-05-08)

| Module | Compiles | Admitted | Global Axioms | Parameters | Hypotheses | Notes |
|--------|----------|----------|---------------|------------|------------|-------|
| `Atoms.v` | yes | 0 | 0 | 0 | 0 | `atom_strong_rect`, `atom_eq_dec`, `atom_eq_refl`, etc., all Qed'd |
| `ByteEnc.v` | yes | 0 | 0 | 0 | 0 | `byte_item_inverse` proven by lia after arithmetic-only re-formulation |
| `Spaces.v` | yes | 0 | 0 | 0 | 0 | `add_member`, `add_idempotent`, `mem_remove_self`, `mem_remove_other`, `remove_not_mem` all Qed'd |
| `Matching.v` | yes | 0 | 0 | 0 | 0 | Inductive `match_atom` + helpers |
| `Sources.v` | yes | 0 | 0 | 0 | 0 | Inductive `source_step` |
| `Sinks.v` | yes | 0 | 0 | 0 | 0 | Inductive `sink_eff` |
| `Rewrite.v` | yes | 0 | 0 | 0 | 0 | `is_exec_rule_dec_helper`, `rule_consumed`, `exec_step_det` Qed'd |
| `Scheduler.v` | yes | 0 | 0 | 0 | 0 | `is_exec_rule_dec`, `byte_lex_total`, `byte_lex_irrefl`, `step_det` Qed'd |
| `Determinism.v` | yes | 0 | 0 | 0 | 0 | `det_mm2` Qed'd |
| `Grounded.v` | yes | 0 | 0 | 1 (`ffi_step`) | 2 (`ffi_pure`, `ffi_quote`) | Section FFI_Properties parameterizes proofs over the FFI contract |
| `Conformance.v` | yes | 0 | 0 | 0 | 0 | `profile_kernel_satisfies` skeleton |
| `Examples/Transitive.v` | yes | 0 | 0 | 0 | 0 | sketch only |
| `Examples/Peano.v` | yes | 0 | 0 | 0 | 0 | sketch only |
| **Total** | — | **0** | **0** | **1** | **2** | — |

`make check-no-admit` exits 0 ✓
`make check-axiom-budget` exits 0 (0 global Axioms) ✓
`make check-parameter-budget` reports 1 Parameter / 2 Hypothesis ✓

## Citations

### Parameter `ffi_step` (Grounded.v)

```coq
Parameter ffi_step :
  list N -> list atom -> option atom -> Prop.
```

**Citation type:** Interface hole — declares a relation NAME without
asserting any property. Implementations supply the relation when
they instantiate the spec. Industry-standard pattern in Rocq:

- Coq stdlib's `Coq.Relations.Relation_Definitions.relation` —
  parameterized relations.
- Software Foundations Volume 4, "Functional Algorithms, Verified",
  Chapter 1 — Module Type / Parameter pattern for ADT specifications.
- Andrew Appel et al., "Verified Software Toolchain" (CompCert+VST),
  external function specifications parameterize semantic theorems.

A `Parameter` is NOT an Axiom: it asserts no proposition. It is the
Rocq analogue of Haskell's typeclass method signature or Java's
abstract method.

### Hypothesis `ffi_pure` (Grounded.v `Section FFI_Properties`)

```coq
Hypothesis ffi_pure :
  forall name args r1 r2,
    ffi_step name args (Some r1) ->
    ffi_step name args (Some r2) ->
    r1 = r2.
```

**Citation type:** Section-scoped hypothesis. After `End
FFI_Properties`, theorems become universally quantified over this
hypothesis. Conformant implementations supply a proof.

**Per-FFI-fn purity citations** — the implementation supplies
`ffi_pure` by inspecting MORK source. Each entry below cites the
function's deterministic implementation:

| Pure-fn name | MORK source | Reason for purity |
|--------------|-------------|-------------------|
| `ifnz` | `MORK-main/kernel/src/pure.rs:832-854` | Branches on byte-payload zero check; deterministic Rust if/else |
| `tuple` | `MORK-main/kernel/src/pure.rs:856-866` | Builds Expr with arity = items count; deterministic |
| `reverse_symbol` | `MORK-main/kernel/src/pure.rs:770-780` | Reverses byte payload; deterministic |
| `collapse_symbol` | `MORK-main/kernel/src/pure.rs:782-798` | Concatenates payloads; deterministic |
| `explode_symbol` | `MORK-main/kernel/src/pure.rs:800-814` | Splits payload by byte; deterministic |
| `hash_expr` | `MORK-main/kernel/src/pure.rs:758-768` | gxhash with fixed seed; deterministic |
| `encode_hex`, `decode_hex` | `MORK-main/kernel/src/pure.rs:706-730` | Hex codec; deterministic |
| `encode_base64url`, `decode_base64url` | `MORK-main/kernel/src/pure.rs:732-756` | Base64URL codec; deterministic |
| `u8/u16/u32/u64/u128_*` (20 verbs each) | `MORK-main/kernel/src/pure.rs:887-1056` | Bitwise/arithmetic primitives via Rust intrinsics; deterministic |
| `i8/i16/i32/i64/i128_*` (incl. casts and from/to_string) | `MORK-main/kernel/src/pure.rs:1060-1230` | Signed-int arithmetic via Rust checked operators; deterministic (errors return `Err` rather than nondeterministic results) |
| `f32/f64_*` (transcendentals, casts, from/to_string) | `MORK-main/kernel/src/pure.rs:1230-1316` | IEEE-754 float operators via Rust stdlib; deterministic on a single platform (cross-platform float ULP variance noted in §10.10 / §20.8) |
| `'` (quote) | `MORK-main/experiments/eval/src/lib.rs:14, 56` | Returns argument verbatim (G-QUOTE); covered by separate `ffi_quote` Hypothesis |

**Industry-standard parametric-spec pattern citation:**

- Andrew Appel, Robert Dockins, et al., "Verifiable C: Applying the
  Verified Software Toolchain to C Programs", chapter on external
  function specifications. CompCert+VST treats each external function
  as parameterized by its semantic specification.
- Xavier Leroy, "A Formally Verified Compiler Back-End", JAR 2009 —
  CompCert's external_call_spec is parameterized over function
  semantics.
- Software Foundations Volume 1, "Logical Foundations", Chapter
  "ImpParser": parametric module pattern.

### Hypothesis `ffi_quote` (Grounded.v `Section FFI_Properties`)

```coq
Hypothesis ffi_quote :
  forall arg, ffi_step (cons 39%N nil) (arg :: nil) (Some arg).
```

**Citation:**

- `MORK-main/experiments/eval/src/lib.rs:14` — `EvalScope::new`
  initializer registers the apostrophe (byte 0x27) as the quote
  pseudo-function.
- `MORK-main/experiments/eval/src/lib.rs:56` — quote semantics: the
  body is `arg` (the argument is returned unchanged).
- `spec/15-grounded-extensions.md §15.7 G-QUOTE` — normative
  specification.

The implementation is "return the input verbatim", which is trivially
deterministic and total on the input domain (any atom).

## How implementations discharge these hypotheses

A conformant MM2 implementation provides:

1. A concrete `ffi_step : list N -> list atom -> option atom -> Prop`
   relation (e.g., one defined by case-analysis on every registered
   function in MORK's pure.rs).
2. A proof `ffi_pure_impl : forall name args r1 r2, ffi_step name
   args (Some r1) -> ffi_step name args (Some r2) -> r1 = r2`,
   discharged by inspecting each function's Rust source.
3. A proof `ffi_quote_impl : forall arg, ffi_step (cons 39%N nil)
   (arg :: nil) (Some arg)`, discharged by inspection.

Then theorems like `ffi_quote_pure` (proven inside `Section
FFI_Properties`) become applicable as:

```coq
Theorem my_program_correct
  (ffi_pure_impl : ...) (ffi_quote_impl : ...) (* discharged *) :
  ffi_quote_pure ffi_pure_impl ffi_quote_impl my_arg my_result H.
```

The mechanization is **closed under the parametric module pattern**:
no global axioms, all assumptions are explicit Hypothesis clauses
discharged at instantiation.

## v0.2.0 plan

- Replace the trivial single-constructor `exec_step` in Rewrite.v
  with four full constructors covering R-PAT-CC, R-PAT-IC, R-TPL-CC,
  R-TPL-CO. Each requires `Matching.v`, `Sources.v`, `Sinks.v` to
  grow companion `match_multi`, `source_step_multi`, `sink_eff_multi`
  judgments.
- Extend `det_mm2` to prove byte-exact determinism across the full
  rule-firing semantics (currently proven for the trivial
  rule-consumption fragment).
- Mechanize specific FFI families (i32 arithmetic, decode_hex) as
  concrete `Definition`s of `ffi_step`, replacing the corresponding
  Hypothesis clauses with derivable Lemmas.
- Add an `Examples/ProcessCalculus.v` worked example demonstrating
  end-to-end `multi_step` derivation.

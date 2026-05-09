# Reading paths

Pick the path that matches what you're trying to accomplish.

## Path A: write a parser

You want to take `.mm2` source text and produce byte-encoded atoms.

1. **§01 lexical.** What characters / bytes are tokens? Whitespace,
   comments, symbols, variables.
2. **§02 syntax.** How do tokens combine into atoms? S-expression
   grammar, variable interner.
3. **§04 byte encoding.** What's the canonical byte format? Tag
   bits, payload layout, round-trip identity.
4. **§A BNF grammar.** Concise reference for parser tables.

After this, you can write a parser AND a serializer; running
`verification/byte-encoding-roundtrip.sh` validates them.

## Path B: write a kernel

You want to run MM2 programs against a space, applying rewrite rules.

1. **§05 spaces.** Set semantics, lex byte order, observation forms.
2. **§06 rewrite semantics.** The `(exec …)` rule shape and four
   pattern/template functor combinations.
3. **§07 scheduler.** Trie-prefix lex-order dequeue, halt conditions.
4. **§08 matching.** Multi-pattern conjunction, bindings merge,
   α-equivalence.
5. **§09 sources / §10 sinks.** Per-head dispatch tables.
6. **§11 determinism.** Byte-exact functional behavior.
7. **§14 concurrency.** Currently ST-only; MT reserved.

Run `verification/run-conformance.py --profile Kernel` to validate.

## Path C: add a grounded function

You want to extend MM2 with a new typed primitive (e.g., a
cryptographic hash, a tensor op, a SQL query interface).

1. **§15 grounded extensions.** The C ABI for FFI registration.
2. **§B.5 generic helpers.** Existing built-in helper names you
   should not collide with.
3. **§B.6 typed ladders.** Existing per-type primitive names.
4. **§10.13 `pure` sink.** How users invoke your function.

Register via `EvalScope::add_func` in your loader; users call via
`(pure ctx slot (your_function args…))`. The byte payload format
for numeric arguments is fixed-width big-endian per §15.5.

## Path D: certify conformance

You want to claim "my impl conforms to mm2-spec-0.1.0 / Profile / Sub-
profile / Features".

1. **§00.3 conformance classes.** Pick Kernel / Core / Full.
2. **§14.1 sub-profile taxonomy.** Pick ST (only choice in v0.1.0).
3. **§18 feature gates.** Declare your supported feature set.
4. **§19 bisimilarity.** Understand byte-exact comparison.
5. **§20 conformance.** Test directories, fixture YAML schema,
   profile manifests.
6. **§C errors.** Tier-1 panic policy (eliminate by v1.0).

Run `verification/verify-all.sh` against your impl. The harness
returns 0 when every test passes (or is appropriately skipped).

## Path E: prove a property

You want to formally prove something about MM2 (e.g., "my dialect
preserves termination", "my compiler from λ-calculus is sound").

1. **§D metamathematics.** Property labels and informal proof
   sketches.
2. **§G denotational semantics.** Set-monoid model.
3. **`mechanization/_CoqProject`.** Coq modules to build on.
4. **`mechanization/PROOF_LOG.md`.** Open Admitted markers and
   axiom citations.

Use the existing modules as a base; add your dialect's properties
in a new module.

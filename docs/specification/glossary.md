# Glossary (informative)

Cross-reference aid. The normative glossary is `spec/F-glossary.md`.
This file pre-loads selected key terms for readers who want a quick
lookup before diving into the full spec.

| Term | One-line definition | Spec section |
|------|---------------------|--------------|
| Atom | One of: Symbol, Variable, Expression. The fundamental unit of MM2 data. | §03 |
| Arity | The number of children of an Expression atom (range 0..=63). | §3.4 |
| Bisimilarity | Byte-exact equivalence of observation tuples. | §19 |
| Byte encoding | The 1-byte-tag-plus-payload representation of atoms. | §04 |
| Conformance profile | One of Kernel / Core / Full. | §0.3 |
| Determinism | Two runs of the same program produce byte-identical observations. | §11 |
| Exec | The single rewrite directive of MM2. `(exec ℓ π̂ τ̂)`. | §06 |
| Feature gate | An optional capability declared in the conformance manifest. | §18 |
| FFI registry | The set of grounded functions accessible via `(pure ...)` sinks. | §15 |
| Functor | The first child symbol of a pattern (`,`/`I`) or template (`,`/`O`) tuple. | §06.2-§06.3 |
| Lex byte order | The total order on byte sequences. | §5.3, §11.2 |
| Locus | The variable-free atom in `(exec ℓ ...)`'s second slot. | §7.2 |
| Pattern | An atom in a rule's pattern tuple. | §06.2 |
| PathMap | The Patricia-trie ADT backing the space. | §5.6 |
| Reserved symbol | A symbol whose behaviour is fixed by the spec. | §B |
| Rewrite | Applying a rule's templates with bindings to mutate the space. | §06 |
| Rule | An atom of shape `(exec ℓ π̂ τ̂)`. | §06.1 |
| Scheduler | The component that selects the next rule to fire. | §07 |
| Sink | A template-side dispatch head (e.g., `+`, `pure`). | §10 |
| Source | A pattern-side dispatch head (e.g., `BTM`, `==`). | §09 |
| Space | A finite set of byte-encoded atoms; the runtime state. | §05 |
| Sub-profile | Concurrency level (ST / MT-Shared / MT-Snapshot / MT-Partitioned). | §14 |
| Symbol atom | A 1..=63-byte payload atom. | §03 |
| Template | An atom in a rule's template tuple. | §06.3 |
| Tier-1 / tier-2 errors | Two-tier error policy. | §C |
| Variable atom | One of `Var(⊥)` (fresh) or `Var(i)` (back-reference). | §03 |

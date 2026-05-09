# §F — Glossary [I]

| Term | Definition |
|------|------------|
| **Arity** | The number of children of an Expression atom. Range `0..=63`. §3.4. |
| **Atom** | One of: Symbol, Variable, Expression. The fundamental unit of MM2 data. §03. |
| **BTM** | "Bytes Trie Map" — the PathMap-backed concrete witness of a Space. §05; pattern source §9.2. |
| **Binding** | A finite partial map from variable indices to atoms. §8.1. |
| **Bisimilarity** | The equivalence relation on programs based on byte-exact observation tuples. §19. |
| **Byte encoding** | The 1-byte-tag-plus-payload representation of atoms. §04. |
| **Byte-exact determinism** | The property that two runs produce byte-identical observations. §11. |
| **Conformance profile** | One of Kernel / Core / Full. §0.3. |
| **Delta** | An `(O <head> args…)` template form representing a single sink-side effect. §06.3. |
| **Determinism** | The property that the rewrite loop is a function from `(P, Σ₀, B, F)` to `(Σ_f, done)`. §11. |
| **Dump** | The canonical lex-byte-ordered enumeration of a space. §5.5. |
| **EvalScope** | The runtime FFI registry mapping function names to `extern "C"` pointers. §15.4. |
| **Exec** | The single rewrite directive of MM2. `(exec ℓ π̂ τ̂)`. §06. |
| **Expression atom** | An arity-`n` aggregate of `n` child atoms. §03. |
| **Feature gate** | An optional capability declared in the conformance manifest. §18. |
| **Fresh variable** | A `Var(⊥)` atom introduced by parser tag `NewVar`. §3.2. |
| **Functor** | The first child symbol of a pattern or template tuple: `,`, `I`, or `O`. §06.2-§06.3. |
| **FFI registry** | The set of grounded functions accessible via `(pure …)` sinks. §15. |
| **Grounded function** | An external `extern "C"` function registered in EvalScope. §15. |
| **Item-tag byte** | The first byte of every encoded atom; selects atom kind via high 2 bits. §4.1. |
| **Lex byte order** | The total order on byte sequences (shorter-precedes, then byte-by-byte). §5.3, §11.2. |
| **Locus** | The variable-free atom in `(exec ℓ …)`'s second slot, used by the scheduler for ordering. §7.2. |
| **MetaCalculus** | The rewrite-loop function that applies `(exec …)` rules in lex-byte order. §07. |
| **MORK** | The reference implementation of MM2; "MeTTa Optimal Reduction Kernel". |
| **MM2** | The bytecode-substrate language specified by this document. |
| **NewVar** | The byte-encoding tag for a fresh variable: byte `0xC0`. §4.2. |
| **Observation tuple** | The 5-tuple `⟨Σ_f, stdout, stderr, terminates, exit_code⟩` produced by running a program. §19.1. |
| **PathMap** | The Patricia-trie-variant data structure backing the space; external Rust crate. §5.6. |
| **Pattern** | An atom in a rule's pattern tuple, matched against the space. §06.2. |
| **Pattern functor** | `,` or `I` — the first child of the pattern tuple. §06.2. |
| **Pattern matching** | The process of finding bindings such that a pattern matches some atom in the space. §08. |
| **Pure function** | A grounded function registered with `FuncType::Pure`. §15. |
| **Reflective rule** | A rule whose template re-emits the same rule (or a similar one). §17. |
| **Reserved symbol** | A symbol whose behaviour is fixed by the spec. §B. |
| **Rewrite** | The process of applying a rule's templates to the bindings produced by its patterns. §06. |
| **Rule** | An atom of shape `(exec ℓ π̂ τ̂)`; the only kernel-recognized rewrite directive. §06.1. |
| **Scheduler** | The component of the kernel that selects the next rule to fire. §07. |
| **Sink** | A template-side dispatch head; e.g., `+`, `-`, `pure`. §10. |
| **Sink head** | The first child symbol of a sink template; e.g., `+`, `count`. §10.1. |
| **Source** | A pattern-side dispatch head; e.g., `BTM`, `==`, `z3`. §09. |
| **Source head** | The first child symbol of a source pattern; e.g., `BTM`, `ACT`. §9.1. |
| **Space** | A finite set of byte-encoded atoms; the runtime state of an MM2 program. §05. |
| **Step budget** | The `--steps N` upper bound on rewrite-loop iterations. §7.4. |
| **Sub-profile** | Concurrency level (ST / MT-Shared / MT-Snapshot / MT-Partitioned), orthogonal to profile. §14. |
| **Symbol atom** | A 1..=63-byte payload atom. §03. |
| **Tag** | The 4-element enumeration `{NewVar, VarRef(i), SymbolSize(k), Arity(n)}` distinguishing atom kinds at the byte level. §4.1. |
| **Template** | An atom in a rule's template tuple, applied with bindings to mutate the space. §06.3. |
| **Template functor** | `,` or `O` — the first child of the template tuple. §06.3. |
| **Tier-1 / tier-2 errors** | Two-tier error policy. Tier-1: descriptive (panics today). Tier-2: prescriptive `(Error …)` atoms (v0.2.0). §C. |
| **Transcriber** | The trait used by JSON/CSV bridges to emit byte-encoded MM2 atoms. §16. |
| **Trie sub-trie** | A contiguous lex-byte-prefix slice of a PathMap. §07. |
| **Trivia** | Whitespace and line comments — token-separating but non-semantic. §02.5. |
| **Tuple constructor `,`** | The head of a pattern or template tuple in `(, …)` form. §06.2. |
| **Variable atom** | One of `Var(⊥)` (fresh) or `Var(i)` (back-reference). §03. |
| **VarRef(i)** | The byte-encoding tag for a back-referenced variable: byte `0x80 \| i`. §4.2. |
| **Whitespace** | The bytes `0x20`, `0x09`, `0x0A`. CR (`0x0D`) is NOT whitespace. §1.2. |

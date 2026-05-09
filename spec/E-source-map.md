# §E — Source map [I]

This appendix maps spec sections to MORK-main source locations. It is
informative; cross-references in normative chapters override this
table when they conflict.

## §E.1 Spec section → MORK source

| Spec § | MORK file:line | Symbol(s) |
|--------|----------------|-----------|
| §01 lexical | `frontend/src/bytestring_parser.rs:4-12` | `isWhitespace`, `isDigit` |
| §01 lexical | `frontend/src/bytestring_parser.rs:81-159` | `Parser::sexpr` |
| §02 syntax | `frontend/src/bytestring_parser.rs:24-28` | `Context`, `Variables` |
| §02 syntax | `frontend/src/bytestring_parser.rs:60-75` | `Context::get_or_put` (interner) |
| §03 atoms | `expr/src/lib.rs:91-98` | `enum Tag` |
| §03 atoms | `expr/src/lib.rs:191-195` | `struct Expr` |
| §04 byte enc | `expr/src/lib.rs:117-141` | `item_byte`, `byte_item`, `maybe_byte_item` |
| §04 byte enc | `expr/src/lib.rs:215-260` | `traverse!`, `execute_loop` |
| §05 spaces | `kernel/src/space.rs:39` | `Space` struct (`btm: PathMap<()>`) |
| §05 spaces | `kernel/src/space.rs:1086+` | `add` / `insert` |
| §05 spaces | `kernel/src/space.rs:1726` | `remove` (in scheduler context) |
| §05 spaces | `kernel/src/space.rs:835-836, 860-861` | `add_all_sexpr`, `add_all_metta` |
| §06 rewrite | `kernel/src/space.rs:1676-1714` | `Space::interpret` |
| §06 rewrite | `kernel/src/space.rs:1327-1408` | `transform_multi_multi_` |
| §06 rewrite | `kernel/src/space.rs:1408-1487` | `transform_multi_multi_i` |
| §06 rewrite | `kernel/src/space.rs:1489-1580` | `transform_multi_multi_o` |
| §06 rewrite | `kernel/src/space.rs:1582-1674` | `transform_multi_multi_io` |
| §07 scheduler | `kernel/src/space.rs:1717-1748` | `metta_calculus` |
| §07 scheduler | `kernel/src/space.rs:1719` | `PREFIX` constant |
| §07 scheduler | `kernel/src/space.rs:1722-1727` | dequeue + remove + interpret loop |
| §08 matching | `expr/src/lib.rs:718` | `unifiable` |
| §08 matching | `expr/src/lib.rs:1849-1955` | `apply` (substitution) |
| §08 matching | `kernel/src/space.rs:1006-1108` | `query_multi` |
| §08 matching | `kernel/src/space.rs:1109-1200` | `query_multi_i` |
| §08 matching | `kernel/src/space.rs (m_take family)` | trie-incremental matchers |
| §09 sources | `kernel/src/sources.rs:8-12, 197-211` | `enum ASource` variants |
| §09 sources | `kernel/src/sources.rs:219-235` | `ASource::new` (head dispatch) |
| §09 sources | `kernel/src/sources.rs:47-68` | `BTMSource` |
| §09 sources | `kernel/src/sources.rs:70-97` | `ACTSource` |
| §09 sources | `kernel/src/sources.rs:131-194` | `CmpSource` (== / !=) |
| §09 sources | `kernel/src/sources.rs:99-128` | `Z3Source` |
| §10 sinks | `kernel/src/sinks.rs:1216-1276` | `ASink::new` (head dispatch) |
| §10 sinks | `kernel/src/sinks.rs:157-177` | `AddSink` (+) |
| §10 sinks | `kernel/src/sinks.rs:304+` | `RemoveSink` (-) |
| §10 sinks | `kernel/src/sinks.rs:179-233` | `USink` |
| §10 sinks | `kernel/src/sinks.rs:235-278` | `AUSink` |
| §10 sinks | `kernel/src/sinks.rs:341-399` | `HeadSink` |
| §10 sinks | `kernel/src/sinks.rs:512-516+` | `CountSink` |
| §10 sinks | `kernel/src/sinks.rs:595+` | `HashSink` |
| §10 sinks | `kernel/src/sinks.rs:802+` | `SumSink` |
| §10 sinks | `kernel/src/sinks.rs:944+` | `FloatReductionSink` |
| §10 sinks | `kernel/src/sinks.rs:692+` | `AndSink` |
| §10 sinks | `kernel/src/sinks.rs:280-302` | `ACTSink` |
| §10 sinks | `kernel/src/sinks.rs:1054-1160` | `PureSink` |
| §10 sinks | `kernel/src/sinks.rs:402-510` | `WASMSink` |
| §10 sinks | `kernel/src/sinks.rs:1162-1191` | `Z3Sink` |
| §11 determinism | `kernel/src/space.rs:1721-1727` | trie-prefix lex order |
| §12 runner | `kernel/src/main.rs:5713-5719` | `Cli` struct |
| §12 runner | `kernel/src/main.rs:5721-5758` | `Commands` enum |
| §12 runner | `kernel/src/main.rs:5878-5907` | `Commands::Run` handler |
| §12 runner | `kernel/src/main.rs:5908-6004` | `Commands::Convert` handler |
| §13 stdlib | `kernel/resources/std.mm2:1-253` | std.mm2 text |
| §14 concurrency | `kernel/src/space.rs:719-722, 1086-1090, 1337-1424` | zipper concurrency primitives |
| §15 grounded FFI | `experiments/eval/src/lib.rs:32-150` | `EvalScope`, `add_func` |
| §15 grounded FFI | `experiments/eval-ffi/src/lib.rs:13-37` | `FuncPtr`, `EvalError`, `FuncType` |
| §15 grounded FFI | `experiments/eval-ffi/src/source.rs:121-180` | `consume_*` family |
| §15 grounded FFI | `experiments/eval-ffi/src/sink.rs` | `write_*` family |
| §15 grounded FFI | `kernel/src/pure.rs:868+` | `register` (in-tree pure-fn registry) |
| §15 grounded FFI | `experiments/eval-examples/src/lib.rs:3-30` | sample external FFI provider |
| §16 bridges | `frontend/src/json_parser.rs` | JSON parser |
| §16 bridges | `kernel/src/space.rs:277-315` | `SpaceTranscriber` |
| §16 bridges | `kernel/src/space.rs:509+` | `load_csv` |
| §17 idioms | `kernel/src/main.rs:232-396, 2355, 3547-3551` | benchmark programs (informative) |
| §18 features | `kernel/Cargo.toml:[features]` | feature declarations |
| §18 features | `kernel/src/sinks.rs:1261, 1267, 1273` | feature-gate panic sites |
| §18 features | `kernel/src/space.rs:1679-1683` | `periodic_merkleize` use |
| §18 features | `kernel/src/space.rs:1695-1710` | `specialize_io` dispatch |
| §19 bisimilarity | `kernel/src/main.rs:dump_*_sexpr` | final-space dump |

## §E.2 Reverse function-to-section index

The exhaustive function-to-section reverse index is reserved for
v0.2.0 (see §E.3); v0.1.0 ships only the forward map at §E.1, which
already covers the load-bearing kernel/frontend/expr/experiments
functions cited by every normative chapter. A reverse index would
help readers navigate from a MORK source file to the spec section
that normates it; producing one mechanically from §E.1 is on the
v0.2.0 work list.

## §E.3 Surface behaviour NOT yet implemented in MORK-main

This table tracks every v0.2.0+ work item that came out of v0.1.0's
"Resolutions" sections. Each row references the chapter where the
deferral was decided.

| Behaviour | Spec section | v0.2.0 plan |
|-----------|--------------|-------------|
| `std.mm2` auto-load for Core/Full | §13.7 | MORK auto-loads `std.mm2` for Core/Full profiles |
| Panic elimination (§C.1 tier-1 sites) | §C.1 | All ~30 panic sites become `Result::Err`; tier-2 `(Error …)` atoms |
| First-class `(Error …)` atoms | §C.2, §C.3 | Reserved diagnostic locus; tier-2 catalogue |
| MT-Shared / MT-Snapshot / MT-Partitioned | §14 | PathMap substrate exists; scheduler branches by sub-profile |
| `mork repl` | §12.9 | Interactive REPL with prompt/commands spec |
| `--instrumentation N` formal semantics | §12.2.5 | Specific telemetry values per N |
| CSV input wiring in `mork convert` | §12.3.1, §16.6 | `Format::CSV` arm wired; CSV→MM2 transduction normative |
| Configurable `ACT_PATH` | §9.3, §10.12 | CLI flag or env var; non-Linux defaults |
| Parser `Result` propagation | §C.4 | MORK propagates parser errors via `Result`, not panic |
| Numeric literal recognition at parser level | §1.9, §2.7 | Typed numeric primitives (`Tag::U64` candidate) |
| `Tag::U64` allocation in reserved class | §4.8 | Allocate `0b01_xxxxxx` for fixed-width integer literal |
| Little-endian numeric payloads | §4.8, §15.9 | Endianness feature flag |
| Kahan summation for float reductions | §10.17 | Order-stable float reductions |
| `(merkle-root)` sink head | §18.10 | Expose `periodic_merkleize` results |
| Typed locus lattice | §17.10 | `Locus = Sym ⊕ Peano ⊕ Tagged` as primitive |
| `precision_ulp:` field consumption | §20.8 | Float precision tolerance |
| `stderr_contains:` mode | §20.8 | Per-test stderr substring match |
| MT sub-profile execution in harness | §20.8 | Per-sub-profile dispatch in `run-conformance.py` |
| MORK `mm2-spec-version` metadata | §21.7 | MORK declares which spec version it targets |
| Domain-theoretic FFI lift with ⊥ | §G.8 | Partial-function denotational lift |
| Trace semantics over intermediate spaces | §G.8 | Per-step trace denotation |
| Distributed Atom Space sub-profile | §14.8 | DAS analogue mirroring MeTTa-spec §21.3.1 |
| `(top atom)` for empty `U`/`AU` | §10.17 | Insert explicit top atom on empty input |
| Recoverable vs. fatal error distinction | §C.5 | Parser fatal; FFI shape recoverable |
| Sub-case error codes (`MalformedExec` granularity) | §C.5 | Distinct codes for empty-pattern vs. locus-with-vars vs. ... |
| Mixed-source pattern tuples (`(I (BTM …) (parent …))`) | §9.7 | Pattern tuple may mix space and source patterns |
| Future stdlib files (`arith.mm2`, `lists.mm2`, `strings.mm2`) | §13.6 | Each gets its own appendix entry + auto-load policy |
| `PureSink::finalize` full implementation | §10.13 | Replace `todo!()` at `sinks.rs:1105, 1114` with the fixed-payload and variable-arity branches |
| Atom-level `byte_item_inverse` | §D.3 | Mechanize `decode(encode(a)) = a` for whole Sym/Var/Expr atoms; v0.1.0 only proves the single-tag fragment |
| `match_apply_consistent` lemma | §D.4 | Prove §D.4 D-MATCH-CORRECT inside `mechanization/Matching.v` |
| `match_complete` lemma | §D.5 | Prove §D.5 D-MATCH-COMPLETE inside `mechanization/Matching.v` |
| Full `Rewrite.exec_step` constructors | §06.4 | Replace the trivial single-constructor `exec_step` with R-EXEC-CC-CC, R-EXEC-IC-CC, R-EXEC-CC-CO, R-EXEC-IC-CO |
| Full `Determinism.det_mm2` | §D.1 | Extend determinism proof from rule-consumption fragment to the four `R-EXEC-FIRE` constructors |
| `Scheduler.step` lex-byte-min discipline | §07.3 | Rewrite Coq `step` to dequeue lex-byte-smallest (currently uses `rules_in sp`'s head); align with `byte_lex_total` |
| `Matching.match_atom` consistent merge | §08.4 | Replace naive `b1 ++ b2` with consistent-merge `θ₁ ⊕ θ₂` and add `merge_bindings` helper |
| Sources/Sinks full constructor coverage | §09, §10 | Mechanize the remaining 2 source heads (ACT, z3) and 15 sink heads (U, AU, head, count, hash, sum, fsum, fmin, fmax, fprod, and, ACT, pure, wasm, z3) |
| `§E.2` reverse function-to-section index | §E.2 | Mechanically derive the inverse of §E.1 (~60 entries) so readers can navigate MORK source → spec section |
| `T11-priority-idioms/counter_machine` fixture | docs/specification/examples/counter-machine.md | Extract a cycle-bounded variant of `counter_machine_5.mm2` so the worked example points at a runnable conformance fixture |
| Internal Cargo features (`neo4j`, `interning`, `no_search`) | §18.1 | Either promote to normative under named gates or remove from MORK |
| Sink-layer 63-byte symbol enforcement | §15.2.2 | Replace `debug_assert!` at `eval-ffi/src/sink.rs:66` with structured `EvalError` |

## §E.4 MORK commit pin [I]

| Field | Value |
|-------|-------|
| Repository | `https://github.com/trueagi-io/MORK` |
| Branch | `main` |
| Commit | `4cef6f77c9712ddeef0d55ae751d249f89385e9c` |
| Commit message | `Merge pull request #49 from trueagi-io/unification_test_laws` |
| Pinned at | 2026-05-08 |

A future spec revision MAY re-pin to a later MORK commit; the
diff between commits MUST be reviewed and reflected in the spec
changelog (§21.5).

## §E.5 PathMap dependency [I]

MORK depends on the PathMap crate at version `0.3.0` from
`/home/dylon/Workspace/f1r3fly.io/PathMap/`. The trie-byte-stability
property (`mechanization/Scheduler.v` axiom `trie_lex_stability`)
relies on PathMap's correctness; PathMap itself is not mechanized in
this spec.

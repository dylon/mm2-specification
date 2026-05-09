# Chapter map (§01–§22)

Informative quick-reference for the 23 chapters in `spec/`. Each
entry: scope, normative status, primary rule labels.

## Front matter
- **§00 Preamble [I/N mix].** Versioning, profiles, RFC 2119, §0.11
  per-op template.

## Surface language
- **§01 Lexical [N].** ASCII-byte lexer; whitespace = `{0x20, 0x09,
  0x0A}`. Rules: `L-WS-ATOM`, `L-CMT-LINE`, `L-SYM-BARE`,
  `L-SYM-QUOTED`, `L-VAR-ID`.
- **§02 Syntax [N].** S-expression grammar; per-top-level Variables
  interner. Rules: `S-EXPR-{SYM,VAR,EXPR,PAR}`, `S-PROG`,
  `S-VAR-INTERN`, `S-VAR-REF`, `S-VAR-INTERN-FULL`.
- **§03 Atoms [N].** Three kinds (Symbol, Variable, Expression);
  arity bound; symbol bound. Rules: `A-SYM`, `A-VAR`, `A-EXPR`,
  `A-ARITY-BOUND`, `A-SYM-BOUND`.
- **§04 Byte encoding [N] ★.** 1-byte item-tag scheme. Rules:
  `B-TAG-NEWVAR`, `B-TAG-SYMSZ`, `B-TAG-VARREF`, `B-TAG-ARITY`,
  `B-RESERVED-CLASS`, `B-ROUNDTRIP`.

## Operational core
- **§05 Spaces [N].** Set-semantic spaces; PathMap-backed. Rules:
  `SP-DEF`, `SP-INSERT`, `SP-NOOP-DUP`, `SP-REMOVE`, `SP-MEMBER`,
  `SP-DUMP`.
- **§06 Rewrite semantics [N] ★.** `(exec ℓ π̂ τ̂)` rule shape; four
  (pattern, template) functor combinations. Rules: `R-RULE-SHAPE`,
  `R-PAT-CC`, `R-PAT-IC`, `R-TPL-CC`, `R-TPL-CO`, `R-EXEC-FIRE`,
  `R-RULE-CONSUME`.
- **§07 Scheduler [N] ★.** Trie-prefix lex-order dequeue. Rules:
  `SCH-EXEC-SUBTRIE`, `SCH-LOC-NOVAR`, `SCH-LEX-ORDER`,
  `SCH-DEQUEUE`, `SCH-HALT-EMPTY`, `SCH-STEPCAP`, `SCH-TIMING`.
- **§08 Matching [N].** Multi-pattern unification. Rules:
  `M-ALPHA`, `M-SYM-SYM-EQ`, `M-SYM-SYM-NEQ` (failure),
  `M-VAR-ATOM`, `M-EXPR-EXPR`, `M-EXPR-EXPR-LEN-DIFF` (failure),
  `M-CYCLE-FAIL` (failure), `M-MERGE`, `M-MULTI`, `M-TRIE-MATCH`,
  `M-SCOPE`.

## Sources, sinks, FFI
- **§09 Sources [N].** Pattern-side dispatch. Rules: `SRC-BTM`,
  `SRC-ACT`, `SRC-EQ`, `SRC-NEQ`, `SRC-Z3`.
- **§10 Sinks [N] ★.** Template-side dispatch. Rules:
  `SNK-{ADD,REM,UNION,AUNION,HEAD,COUNT,HASH,SUM,FRED-h,AND,ACT,PURE,WASM,Z3}`.
- **§15 Grounded extensions [N].** FFI ABI + registry. Rules:
  `G-INVOKE`, `G-ERROR`, `G-REGISTER`, `G-PURE-FAM-NUMERIC`,
  `G-PURE-FAM-CONST`, `G-PURE-FAM-VARIADIC`, `G-DISPATCH-HEAD`,
  `G-QUOTE`.

## Determinism, runner, stdlib, concurrency
- **§11 Determinism [N].** Byte-exact determinism. Rules:
  `D-DET-MM2`, `D-LEX-STABLE`, `D-NO-CONFLUENCE`.
- **§12 Runner [N].** `mork bench/test/run/convert` CLI. Rules:
  `CLI-RUN`, `CLI-CONV`, `CLI-AUX-LOAD`, `CLI-OUT-DEFAULT`.
- **§13 Stdlib `std.mm2` [N].** 253 tuple-projection facts.
  Rules: `STD-GET-N-K`, `STD-AUTOLOAD-CORE`, `STD-LOAD-AUX`.
- **§14 Concurrency [N].** ST sub-profile required; MT-* reserved.
  Rules: `C-ST-LINEARIZE`, `C-MT-{SHARED-INVARIANT,SNAPSHOT,PARTITIONED}`
  (RESERVED).

## Bridges, idioms, gates, conformance, versioning, meta
- **§16 JSON/CSV bridges [N].** Transcribers. Rules: `J-OBJ-PAIR`,
  `J-ARR-PAIR`, `J-NUM-EXP`, `J-EMPTY`, `CSV-ROW`.
- **§17 Priority idioms [I].** Locus-shape conventions. Rules:
  `P-LOC-LEXORDER`, `P-MACRO-EXP`, `P-CLOCKED`, `P-REPEAT`,
  `P-LOC-PEANO`.
- **§18 Feature gates [N].** Feature-flag taxonomy. Rules:
  `F-GATE-DECL`, `F-GATE-OBSERVABLE`, `F-GATE-IDENTITY`.
- **§19 Bisimilarity [N].** Byte-exact observation equivalence.
  Rules: `B-EQUIV`, `B-DET-OBS`, `B-OBS-CHANNEL`.
- **§20 Conformance [N].** T01–T13 test taxonomy. Rules:
  `T-TEST-PAIR`, `T-PROFILE-MAP`, `T-FEATURE-GATE`.
- **§21 Versioning [N].** SemVer policy. Rules: `V-MAJOR`,
  `V-MINOR`, `V-PATCH`, `V-PIN`.
- **§22 Meta-architecture [I].** Design rationale.

## Star-marked chapters

The `★` marker indicates load-bearing chapters:
- §04 byte-encoding
- §06 rewrite semantics
- §07 scheduler
- §10 sinks

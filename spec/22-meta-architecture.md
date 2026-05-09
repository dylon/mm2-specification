# §22 — Meta-architecture [I]

This chapter is **informative**. It captures design rationale for
several MM2 choices that may be surprising to readers familiar with
MeTTa or other rewriting languages.

## 22.1 Why bytecode-first? [I]

MeTTa's reference implementation (HE) parses MeTTa source into AST
atoms and interprets them via a 13-instruction kernel. Each
instruction is a structured Atom with metadata.

MM2 takes the opposite approach: source text compiles directly to a
flat byte stream (§04), and the rewrite engine works on byte-prefix
matching against a trie. There is no intermediate AST; even rule
shape recognition (§06.1) is a byte-level prefix match.

The trade-off:

- **Pro.** PathMap-style trie operations are extremely fast for
  prefix-keyed lookup; the byte encoding aligns with this so that
  every lookup, insert, remove, and pattern match reduces to
  trie operations. This is MORK's main performance story.
- **Pro.** The byte encoding (1-byte tag + payload) is dense and
  cache-friendly; expressions of arity ≤ 63 fit in compact regions.
- **Con.** No first-class types. Every numeric value is a byte
  payload; type-correctness is checked only at sink/FFI head dispatch.
- **Con.** No bidirectional type system; programs that rely on
  type-driven dispatch in MeTTa must be re-encoded as head-driven
  dispatch in MM2.

MM2 is therefore a **substrate** language: a fast, low-level rewriting
calculus. Higher-level languages (MeTTa, Datalog, Prolog) can compile
TO MM2 the way they compile to LLVM IR.

## 22.2 Why no REPL? [I]

MORK is batch-only because its key performance feature — trie-prefix
write-locking on `(exec …)` rules — works best when the entire
rule set is loaded up-front. An interactive REPL would serialize each
rule one at a time, defeating prefix-subsumption optimizations.

A future MT sub-profile might revisit this: with per-thread spaces
(MT-Partitioned), one thread could host an interactive REPL while
another runs the batch loop.

## 22.3 Why no carry-atom kernel? [I]

MeTTa's kernel instructions (`eval`, `chain`, `unify`, …) are atoms
that carry both the program and runtime metadata; the kernel walks
them as a directed graph during evaluation.

MM2's kernel has one directive `(exec …)` that contains no metadata:
the locus is opaque, the patterns are just atoms, the templates are
just atoms with sink/source heads. There is no equivalent of
MeTTa's "Plan" stack or "Configuration" tuple — the entire runtime
state is the **space itself**.

This means MM2 programs are declarative in a stricter sense:
running the rewrite loop is observationally equivalent to taking
the space's deterministic fixpoint under the union-of-rule-effects
operator.

## 22.4 Why deterministic scheduling? [I]

MeTTa permits non-deterministic evaluation order; observations are
multi-set up to permutation. MM2's lex-byte-prefix scheduler removes
this freedom.

Determinism matters for:

- **Reproducible benchmarks.** Two runs of the same program produce
  byte-identical traces.
- **Bisimilarity testing.** §19 can use byte-exact comparison rather
  than expensive multi-set normalization.
- **Mechanization.** Coq proofs are simpler when behaviour is
  uniquely determined (no `exists` over schedule choices).

The cost: programmers must understand byte-lex order to predict
firing sequences (hence §17 priority idioms).

## 22.5 Why head-dispatch sinks/sources? [I]

MeTTa registers grounded operations into a typed registry; the
type system dispatches at evaluation time. MM2 has no type system,
so dispatch is on the head SYMBOL of the template/pattern: `(+ x)`
goes to the add sink, `(pure ...)` goes to the FFI registry, etc.

This is conceptually similar to a Lisp macro system:
- MM2 surface programs are just S-expressions.
- The kernel pattern-matches on the head bytes to decide what each
  expression does.
- Programmers can compose new behaviour by writing rules whose
  templates use existing sink/source heads.

## 22.6 Why `(exec …)` rule consumption? [I]

MeTTa rules are persistent: once `(= a b)` is added, it stays in
the space and applies indefinitely. MM2 rules are ephemeral: a
fired rule is removed before its templates execute.

Trade-off:
- **Pro.** Rule-rewrite-rules become first-class: a rule whose
  template emits a new `(exec …)` self-replaces. This enables
  reflective scheduling (§17 idioms) without extra machinery.
- **Pro.** The `Σ_exec` sub-trie shrinks monotonically (modulo
  re-emission), making termination easier to reason about.
- **Con.** Persistent rules require explicit re-emission in the
  template, adding boilerplate.

MORK chose the ephemeral semantics because the reflective use case
(self-modifying schedulers, macros, fixpoint drivers) is so common
in the MORK benchmarks that the boilerplate of persistent rules
would dominate program text.

## 22.7 The std.mm2 fact-only design [I]

The bundled stdlib `std.mm2` (§13, §H) is striking in what it
DOESN'T contain: no `if`, no `let`, no `case`, no `cons` — just
253 lines of arity-`n` tuple-projection facts.

This is by design. Anything beyond projection is either:
- a kernel directive (§06–§10), where the spec has full control,
  OR
- an FFI extension (§15), where the host language registers
  behaviour.

The "stdlib" exists only to bridge a gap in the kernel: there is no
`(get tuple k)` directive, so we model it as a fact-database lookup.
Adding more "stdlib facts" to MM2 would conflict with the
philosophy: complexity should live in `(pure …)` FFI calls or in
user-written rules, not in a side-channel fact dump.

## 22.8 Why two parsers (text and JSON)? [I]

The textual parser (§01–§02) is the canonical MM2 surface. The JSON
parser (§16) exists because JSON is a frequent ingestion format —
ML datasets, web APIs, configuration files. Rather than require
users to write a JSON-to-MM2 transducer, MORK ships one in the
kernel.

CSV (§16.6) follows the same logic. Both bridges produce byte-encoded
atoms in the standard MM2 format; once ingested, JSON-derived and
CSV-derived atoms are indistinguishable from textually-authored ones.

## 22.9 Looking ahead [I]

MM2 v0.2.0 priorities (informative):

1. First-class `(Error …)` atoms (§C tier-2).
2. Auto-load of `std.mm2` for Core+ profiles in MORK.
3. Configurable `ACT_PATH` (cross-platform).
4. Specification of `--instrumentation N` semantics.
5. MT-Shared sub-profile (with §14.13 primitives sketch).

MM2 v1.0 priorities (informative):

1. Stable byte-encoding format (`Tag::U64` allocation in the
   reserved class).
2. Stable FFI ABI (currently extern-C; v1.0 SHOULD pin a target
   triple's ABI).
3. Full MT sub-profile suite with deterministic-MT proofs.

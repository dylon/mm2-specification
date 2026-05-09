# Changelog

All notable changes to the MM2 specification are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/) and this
project adheres to [Semantic Versioning](https://semver.org/) per §21.

## mm2-spec-0.1.0 (2026-05-08)

### Added

**Initial release.** First normative specification of MM2 modeled on
the MeTTa specification (`metta-specification` spec-3.0.7) and pinned
to MORK-main commit `4cef6f77c9712ddeef0d55ae751d249f89385e9c`,
rebuilt against PathMap-master (HEAD `3e4a2ba`).

#### Spec text — `spec/`

- `00-preamble.md` — Profiles (Kernel/Core/Full), sub-profiles
  (ST/MT-*), feature gates, RFC 2119 voice, §0.11 per-op template.
- `01-lexical.md` — UTF-8 / byte-oriented lexer; whitespace, comments,
  symbols, variables, parens.
- `02-syntax.md` — S-expression grammar, per-top-level variable interner.
- `03-atoms.md` — Three atom kinds, arity bound, symbol-payload bound.
- `04-byte-encoding.md` — Single-byte item-tag scheme: NewVar /
  SymbolSize / VarRef / Arity, plus reserved class.
- `05-spaces.md` — Set semantics, lex byte order, observation forms.
- `06-rewrite-semantics.md` — `(exec ℓ π̂ τ̂)` rule shape, four
  pattern/template functor combinations, rule consumption.
- `07-scheduler.md` — Trie-prefix lex-order dequeue, halt conditions,
  metta_calculus loop.
- `08-matching.md` — Multi-pattern unification, bindings merge,
  α-equivalence.
- `09-sources.md` — `BTM`, `ACT`, `==`, `!=`, `z3` source heads.
- `10-sinks.md` — 17 sink heads with per-sink semantics.
- `11-determinism.md` — Byte-exact deterministic theorem `D-DET-MM2`.
- `12-runner.md` — `mork bench/test/run/convert` CLI surface.
- `13-stdlib-std.md` — `std.mm2` auto-load policy for Core+ profiles.
- `14-concurrency.md` — ST normative; MT-Shared/Snapshot/Partitioned
  reserved.
- `15-grounded-extensions.md` — FFI ABI, `ExprSource`/`ExprSink`,
  `EvalScope` registry.
- `16-json-csv-bridges.md` — JSON via Transcriber, CSV via load_csv.
- `17-priority-idioms.md` — Programmer locus-shape idioms.
- `18-feature-gates.md` — Feature taxonomy, `F-GATE-IDENTITY` for
  `specialize_io`.
- `19-bisimilarity.md` — Byte-exact observation tuple equivalence.
- `20-conformance.md` — Test taxonomy T01–T13, fixture YAML schema.
- `21-versioning.md` — `mm2-spec-MAJOR.MINOR.PATCH` policy.
- `22-meta-architecture.md` — Design rationale (informative).
- `A-bnf-grammar.md` — Complete BNF for textual + JSON + CSV.
- `B-reserved-symbols.md` — Eight catalogue tables of reserved names.
- `C-errors.md` — Two-tier error policy: tier-1 panic sites
  (descriptive); tier-2 `(Error …)` atoms (reserved for v0.2.0).
- `D-metamathematics.md` — Property labels and proof sketches.
- `E-source-map.md` — Spec section → MORK source mapping.
- `F-glossary.md` — Term definitions.
- `G-denotational-semantics.md` — Set-monoid model and adequacy.
- `H-stdlib-mm2.md` — `std.mm2` provenance + SHA-256.

#### Conformance — `conformance/`

- `profile-{kernel,core,full}.yaml` profile manifests with empty
  `expected_failures` rosters.
- 13 test directories `T01-lexical/` through `T13-concurrency/`,
  fully populated with 94+ fixtures derived from
  `kernel/resources/*.mm2` and 77 inline test programs extracted
  from `kernel/src/main.rs` via
  `verification/extract-inline-tests.py`.
- All fixtures pass against MORK-main + PathMap-master. Zero stubs.
- All three profile manifests have empty `expected_failures` rosters.

#### Mechanization — `mechanization/`

- 13 Coq modules covering chapters §03–§20 plus two `Examples/`
  modules.
- `_CoqProject` with logical name `MM2`; full build green under
  Rocq 9.1.0.
- **Zero `Admitted.`** markers. Every theorem is Qed-closed.
  Enforced by `make check-no-admit`.
- **Zero global `Axiom`** declarations. Enforced by
  `make check-axiom-budget`.
- 1 `Parameter ffi_step` (interface hole) + 2 `Hypothesis`
  declarations (`ffi_pure`, `ffi_quote`) inside `Section
  FFI_Properties`. Each cited in `mechanization/PROOF_LOG.md`
  with MORK source line refs (`kernel/src/pure.rs:868-1316`,
  `experiments/eval/src/lib.rs:14, 56`) and industry-standard
  parametric-spec citations (Appel "Verified Software Toolchain",
  Software Foundations).

#### Verification — `verification/`

- `run-conformance.py` + `compare.py` — primary harness using
  `mork run` as the implementation under test.
- `verify-all.sh` — top-level driver running 12 verification phases.
- `byte-encoding-roundtrip.sh` — round-trip property test (6/6 fixtures).
- `feature-gate-identity.sh` — `specialize_io` identity sketch
  (manual run today; automation reserved for v0.2.0).
- `std-mm2-checksum.sh` — SHA-256 verification of bundled stdlib.
- `cli-shape-check.sh` — `mork --help` snapshot diff.
- `xref-check.sh`, `symbol-coverage.sh`, `mork-coverage.sh` —
  cross-reference and catalogue probes.
- `expected-failures-trip.sh` — regression-trip detection.
- `check-mechanization.sh` — Coq build + axiom budget check.

#### Docs — `docs/`

- `specification/01-what-is-the-spec.md` — spec audience.
- `specification/02-reading-paths.md` — purpose-driven entry points.
- `specification/03-spec-conventions.md` — notation reference.
- `specification/04-chapter-map-01-22.md` — chapter inventory.
- `specification/05-appendix-map-A-H.md` — appendix inventory.
- `specification/06-conformance-profiles.md` — profile→suite map.
- `specification/07-concurrency-sub-profiles.md` — ST + reserved MT.
- `specification/08-implementer-workflow.md` — how to build a conformant impl.
- `specification/09-theorist-workflow.md` — how to extend the mechanization.
- `specification/10-conformance-checker-workflow.md` — how to certify.
- `specification/11-versioning-and-extension.md` — SemVer policy.
- `specification/glossary.md` — quick term lookup.
- `specification/citations.md` — external sources index.
- `specification/examples/{transitive-closure,peano-ancestor,counter-machine,process-calculus,grounded-arith}.md` — 5 worked examples.
- `specification/diagrams/{exec-subtree,rule-fire-flow,ffi-dispatch,pathmap-byte-trie}.md` — 4 Mermaid diagrams.

### Verification status

`verify-all.sh` summary on `MORK-main@4cef6f77` rebuilt against
`PathMap-master@3e4a2ba` with `--features grounding,specialize_io`:

```
verify-all summary: 13 pass, 0 fail, 1 skip
```

The single skip is `feature-gate-identity` (manual procedure
documented; automation reserved for v0.2.0).

### Known issues

All chapter "Open issues" sections have been resolved (renamed to
"Resolutions") per Part C of the v0.1.0 plan. v0.2.0+ work items
are tracked in `spec/E-source-map.md` §E.3 (~25 entries spanning
panic elimination, MT sub-profile activation, CSV wiring,
`Tag::U64` allocation, etc.).

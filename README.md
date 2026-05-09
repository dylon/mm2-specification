# MM2 Language Specification

**Version:** mm2-spec-0.1.0
**Reference implementation:** [MORK](https://github.com/trueagi-io/MORK) at commit `4cef6f77` (`main` branch, 2026-04 HEAD).
**Status:** Draft — initial release modeling MM2 as it exists in MORK-main.

## What is MM2?

MM2 is the surface language consumed by **MORK** (the **M**eTTa **O**ptimal
**R**eduction **K**ernel), a hypergraph processing kernel built around a
single rewrite directive `(exec <loc> <patterns> <templates>)` that fires
against a PathMap-backed metagraph. Programs are sequences of S-expressions
written into `.mm2` files; the `mork` binary loads them, schedules
`(exec …)` rules in trie-prefix lex order, and dumps the final space.

MM2 is the bytecode-substrate companion to the surface-level MeTTa
language specified in `metta-specification`. Whereas MeTTa programs are
interpreted via a 13-instruction kernel, MM2 programs are compiled
directly to a byte-encoded trie representation and rewritten in-place.

## Profiles

| Profile | Required chapters | Required tests | Concurrency sub-profile |
|---------|-------------------|----------------|-------------------------|
| **Kernel** | §01–§07, A, B, C | T01–T07 | ST |
| **Core** | Kernel + §08–§13 | + T08–T11 | ST |
| **Full** | Core + §14–§19 | + T12–T13 | ST today; MT reserved |

MORK-main implements **Full / ST**.

### Concurrency sub-profiles (orthogonal)

| Sub-profile | Status |
|-------------|--------|
| ST (single-threaded) | Required by all profiles in v0.1.0 |
| MT-Shared | Reserved (substrate exists in PathMap; scheduler not yet branching) |
| MT-Snapshot | Reserved |
| MT-Partitioned | Reserved |

## Feature gates

| Feature | Default | Effect |
|---------|---------|--------|
| `grounding` | on | Enables `(pure …)` sink and the FFI registry |
| `specialize_io` | on | Replaces `_io` collapse with four specialized rewrite paths (perf only — observable behavior identical; see §18) |
| `wasm` | off | Enables `(wasm …)` sink |
| `z3` | off | Enables `(z3 …)` sink and source |
| `periodic_merkleize` | off | Opportunistic Merkle-DAG snapshot (informative) |

## Repository layout

| Path | Role |
|------|------|
| `spec/` | Normative chapters 00–22 + appendices A–H |
| `docs/` | Informative companion: reading paths, conventions, diagrams, worked examples |
| `conformance/` | Test directories T01–T13 + profile manifests |
| `mechanization/` | Coq/Rocq modules (`-Q . MM2`) |
| `verification/` | Bash + Python harness scripts |

## Quickstart for implementers

1. Read `spec/00-preamble.md` (profiles, feature gates, normative voice, per-op template).
2. For a parser implementer: `spec/01-lexical.md`, `02-syntax.md`, `03-atoms.md`, `04-byte-encoding.md`, `A-bnf-grammar.md`. Run `verification/byte-encoding-roundtrip.sh` to validate.
3. For a kernel implementer: `spec/05-spaces.md`, `06-rewrite-semantics.md`, `07-scheduler.md`, `08-matching.md`, `11-determinism.md`. Run `verification/run-conformance.py --profile=Kernel`.
4. For an FFI extension author: `spec/15-grounded-extensions.md`, `B-reserved-symbols.md` (§B.5–§B.6), `H-stdlib-mm2.md`. The C ABI in `spec/15` is normative.
5. For a verifier: `mechanization/README.md`, `make -C mechanization check-no-admit check-axiom-budget`, `verification/verify-all.sh`.

## Changelog

### mm2-spec-0.1.0 (2026-05-08)

**Initial release.** First normative specification of MM2 modeled on
`metta-specification` (spec-3.0.7). Covers:

- Surface lexical structure, syntactic forms, atom model, byte encoding (§01–§04, §A).
- Set-semantic spaces, `(exec …)` rewrite, trie-lex scheduler, multi-pattern matching, byte-exact determinism (§05–§11).
- Five sources, thirteen sinks, grounded-FFI registry with five typed pure-fn ladders (§09, §10, §15, §B).
- `mork bench/test/run/convert` CLI, `std.mm2` auto-load policy, JSON/CSV bridges, priority-locus idioms (§12–§17).
- Feature-flag taxonomy, byte-exact bisimilarity, conformance test schema, versioning policy (§18–§21).
- ST sub-profile required; MT-Shared/Snapshot/Partitioned reserved (§14).
- Two-tier error taxonomy: tier-1 descriptive of MORK panics; tier-2 first-class `(Error …)` atoms reserved for v0.2.0 (§C).

**Mechanization** (`mechanization/`): 13 Coq modules covering §03–§20.
- **Zero `Admitted.`** markers (verified by `make check-no-admit`).
- **Zero global `Axiom`** declarations (verified by `make check-axiom-budget`).
- 1 `Parameter` (`ffi_step` interface hole) and 2 `Hypothesis` declarations (`ffi_pure`, `ffi_quote`) inside `Section FFI_Properties`. Each carries an explicit citation in `mechanization/PROOF_LOG.md` pointing at MORK source lines (`kernel/src/pure.rs:868-1316`, `experiments/eval/src/lib.rs:14, 56`) plus industry-standard parametric-spec patterns (Appel "Verified Software Toolchain", Software Foundations).

**PathMap citation policy:** all spec, mechanization, and verification
artifacts cite canonical upstream **PathMap-master** at
`/home/dylon/Workspace/f1r3fly.io/PathMap-master/` (HEAD `3e4a2ba`).
MORK-main has been rebuilt against this version.

**Conformance** (`conformance/`): 94+ fixtures across T01–T13.
Extracted from `MORK-main/kernel/resources/*.mm2` corpus and from
77 inline test programs in `kernel/src/main.rs`. Zero stubs. All
three profile manifests have empty `expected_failures` rosters.

**Verification** (`verification/`): 15 scripts. `verify-all.sh`
returns 13 pass / 0 fail / 1 skip on a fresh MORK-main + PathMap-
master checkout. The single skip is `feature-gate-identity.sh`
(requires building MORK twice; manual procedure documented).

**Documentation** (`docs/specification/`): 11 informative companion
files (what-is, reading-paths, conventions, chapter-map,
appendix-map, conformance-profiles, concurrency-sub-profiles,
implementer/theorist/conformance-checker workflows, versioning,
glossary, citations). 5 worked examples and 4 Mermaid diagrams.

## License

Same as MORK (see `https://github.com/trueagi-io/MORK`).

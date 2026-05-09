# §00 — Preamble

**Spec version:** mm2-spec-0.1.0 (released 2026-05-08).
**Reference implementation:** MORK at commit `4cef6f77` (`main` branch
HEAD on 2026-05-08; `Merge pull request #49 from
trueagi-io/unification_test_laws`).

## 0.1 Scope and audience [I]

This document specifies **MM2**, the surface language consumed by MORK
(the **M**eTTa **O**ptimal **R**eduction **K**ernel), as implemented by
the MORK reference implementation pinned at the commit above.

MM2 is the bytecode-substrate companion to MeTTa. Whereas MeTTa programs
are evaluated via a 13-instruction kernel (`metta-specification` §06), MM2
programs are compiled directly to a byte-encoded trie representation and
rewritten in-place via a single rewrite directive `(exec <loc>
<patterns> <templates>)`. There is no eval/chain/unify kernel and no
bidirectional type system.

The three intended audiences are:

- **Parser implementers** — for whom §01 lexical, §02 syntax, §03 atoms,
  §04 byte encoding, and Appendix A are central.
- **Kernel implementers** — for whom §05 spaces, §06 rewrite semantics,
  §07 scheduler, §08 matching, §09 sources, §10 sinks, §11 determinism,
  §14 concurrency, and Appendix B are central.
- **FFI extension authors** — for whom §15 grounded extensions, §18
  feature gates, and Appendix B (especially §B.5–§B.6) are central.

## 0.2 Normative vs informative [N]

Each paragraph, figure, rule, and table in this document carries an
implicit or explicit label:

- **[N] Normative** — a conforming implementation MUST exhibit the
  specified behaviour.
- **[I] Informative** — provided for understanding, rationale, or
  cross-reference. Not binding on implementations.

Unlabelled text in **semantic content sections** (§01–§21, Appendix A,
B, C) is normative by default; unlabelled text in **rationale/appendix
sections** (Appendix D, E, F, G, H) is informative by default.

Examples, unless explicitly labelled "Normative example", are
informative.

## 0.3 Conformance classes [N]

Three profiles are defined.

- **Kernel.** An implementation that supports the complete textual
  parser, atom model, byte encoding, set-semantic spaces, `(exec …)`
  rewrite directive with all four (pattern functor, template functor)
  combinations, trie-prefix-lex scheduler, and byte-exact determinism.
  Required sections: §01–§07, Appendix A, B, C. Required conformance
  tests: T01–T07.

- **Core.** Kernel plus the complete pattern-matching engine (§08), the
  bundled `std.mm2` (§13) auto-loaded as per §13.3, the grounded-FFI
  registry (§15), and the priority-locus idioms (§17). Required
  conformance tests: Kernel's + T08–T11.

- **Full.** Core plus concurrency reservation (§14), feature-flagged
  capability sinks (§18), bisimilarity-conformance reporting (§19), the
  conformance schema (§20), and versioning policy (§21). Required
  conformance tests: Core's + T12, T13.

An implementation MUST declare its profile. It SHALL NOT claim
conformance to a profile it does not fully support.

**Concurrency sub-profile.** Orthogonal to Kernel/Core/Full, an
implementation declares a concurrency sub-profile per §14.2: **ST**
(single-threaded, default and only required option in v0.1.0),
**MT-Shared** (concurrent threads with shared spaces under per-cycle
linearization — RESERVED), **MT-Snapshot** (MT-Shared with
conjunctive-query atomicity — RESERVED), or **MT-Partitioned**
(concurrent threads with one-thread-owns-one-space discipline —
RESERVED). MT-* sub-profiles are not yet exercised by any conformance
suite in v0.1.0; they are reserved for a future spec revision once the
MORK scheduler branches on them.

**Feature gates (distinct from sub-profiles).** Some sink/source heads
are gated on **optional features** that an implementation MAY or MAY NOT
provide. Feature gates are orthogonal to both the profile (Kernel /
Core / Full) and the concurrency sub-profile. The currently-defined
feature gates are:

- **`grounding`** — Enables the `(pure …)` sink and the FFI registry.
  REQUIRED for Core conformance.
- **`specialize_io`** — Replaces the `_io` collapse in the rewrite
  engine with four specialized rewrite paths. PERFORMANCE-ONLY: §18.5
  asserts byte-exact identity of observable behaviour with and without
  this feature. REQUIRED for Full conformance (so that
  `feature-gate-identity.sh` in `verification/` can run).
- **`wasm`** — Enables the `(wasm …)` sink (§10.13). OPTIONAL.
- **`z3`** — Enables the `(z3 …)` sink (§10.14) and source (§09.5).
  OPTIONAL.
- **`periodic_merkleize`** — Opportunistic Merkle-DAG snapshot.
  Informative; does not affect any normative observation. OPTIONAL.

Feature gates are declared in the conformance manifest's `features:`
block (§20.4). Conformance tests targeting a gated feature are SKIPPED
on implementations that omit it.

## 0.4 Versioning [N]

- The spec version is independent of any MORK version.
- The spec is **pinned** to a specific MORK commit (see §00 header);
  breaking changes to MORK after that commit do not automatically
  change the spec.
- Semantic versioning applies: `MAJOR.MINOR.PATCH`.
  - `MAJOR` bump: any change that could cause a previously-conforming
    implementation to no longer conform.
  - `MINOR` bump: strictly additive changes (new sink/source heads, new
    pure-fn families, new tests, new profiles, new feature gates).
  - `PATCH` bump: clarifications, typo fixes, notation adjustments that
    do not change the set of conforming implementations.

## 0.5 Notation conventions

### 0.5.1 Metavariables [N]

The following metavariable conventions are used throughout the document
unless explicitly overridden locally:

| Metavariable    | Ranges over |
|-----------------|-------------|
| `a, b, c, t, u` | atoms |
| `s, s₁, s₂`     | symbol atoms |
| `x, y, z`       | variable atoms |
| `e`             | expression atoms |
| `P`             | programs (sequences of top-level S-expressions) |
| `Σ`             | space (a set of byte-encoded expressions) |
| `θ, σ, ρ`       | bindings (finite partial maps from variables to atoms) |
| `Θ`             | bindings-set (multi-set of bindings) |
| `ℓ`             | locus (the second child of an `(exec …)` atom; opaque to the kernel) |
| `π`             | pattern (an atom appearing in a `(exec ℓ (, π₁ … πₙ) …)` rule's pattern slot) |
| `τ`             | template (an atom appearing in the template slot) |
| `δ`             | delta (an `(O <head> args…)` template form) |
| `ι`             | item-tag byte (one of `NewVar`, `SymbolSize(n)`, `VarRef(i)`, `Arity(n)`) |
| `f`             | grounded function name (a Symbol whose head appears in the FFI registry) |
| `B`             | byte sequence (the `Vec<u8>` representation of an atom) |

There is no separate metavariable for "type" because MM2 has no
type system in the MeTTa sense.

### 0.5.2 Inference rules [N]

Inference rules take the standard horizontal-bar form:

```
       premise₁     premise₂     …     premiseₙ
      ────────────────────────────────────────── (RULE-NAME)  [side condition]
                       conclusion
```

All rules are named in `SMALL-CAPS-WITH-HYPHENS`. Rule names are unique
across the entire spec and are used in proofs, Coq mechanisations, and
conformance test references.

### 0.5.3 Judgments [N]

Judgments have fixed shapes. The main judgments of this spec are:

| Judgment | Meaning | Defined in |
|----------|---------|------------|
| `B ⇝ a` | Byte sequence `B` decodes to atom `a` | §04 |
| `a ⤳ B` | Atom `a` encodes to byte sequence `B` | §04 |
| `a ≈ b ⊣ θ` | Atom `a` matches atom `b`, producing bindings `θ` | §08 |
| `θ · a` | Application of bindings `θ` to atom `a` | §08 |
| `θ₁ ⊕ θ₂ ⇒ Θ` | Merging `θ₁` with `θ₂` yields bindings-set `Θ` | §08 |
| `Σ ▷ R → Σ'` | Space `Σ` reduced via rule `R` produces space `Σ'` | §06, §07 |
| `Σ ⇒* Σ'` | Multi-step rewrite reaching final space `Σ'` | §07 |
| `f(B) ⇓ B'` | FFI function `f` applied to bytes `B` produces `B'` | §15 |

**Failure-rule convention [N].** A rule whose conclusion denotes the
*absence* of a derivation is marked with the `[failure]` annotation
immediately after the rule name. Such rules are proof-system stubs:
in a mechanization, they correspond to negation-as-absence.

### 0.5.4 Set and list notation [N]

- `{ e₁, …, eₙ }` — a set.
- `⟨ e₁, …, eₙ ⟩` — an ordered tuple or sequence.
- `⟦ e₁, …, eₙ ⟧` — a multiset (a.k.a. bag).
- `ε` — the empty sequence / empty multiset / empty set.
- `a :: 𝓛` — cons of `a` onto list `𝓛`.
- `𝓛 ++ 𝓛'` — concatenation of lists / multisets.
- `a ∈ S`, `a ∉ S` — membership.
- `fv(a)` — the set of free variable atoms occurring in atom `a`.
- `dom(θ)` — domain of `θ` (the variables it mentions).
- `B ‖ B'` — concatenation of byte sequences.

### 0.5.5 Special-purpose notation [N]

- `★` in a section title — indicates a core section (particularly dense
  or load-bearing). Informative decoration.
- `[exec ℓ; π̂; τ̂]` — informal display form of an `(exec ℓ <patterns>
  <templates>)` rule, where `π̂` is the tuple of patterns and `τ̂` is the
  tuple of templates.

### 0.5.6 Pseudocode [N]

Pseudocode fragments appear in `monospace block` style and use Rust-like
syntax. Pseudocode is **informative** unless the enclosing section
explicitly declares otherwise: pseudocode inside §15 grounded-FFI per-op
semantics **is normative** alongside any inference rules.

## 0.6 Relationship to prior documents [I]

No prior normative document for MM2 exists. The closest informal sources
are:

- The MORK README at `MORK-main/README.md` (high-level overview).
- The MORK wiki linked from that README (examples and tutorials).
- Comments inside `MORK-main/kernel/src/space.rs:81-91, 1676-1677` and
  per-sink shape comments in `MORK-main/kernel/src/sinks.rs`.
- The corpus of `.mm2` examples under `MORK-main/kernel/resources/`.

This document supersedes those informal sources for the purpose of
specifying conformant implementations. Where this document disagrees
with MORK behaviour, the disagreement is noted in Appendix C (errors),
Appendix E §E.3 (surface behaviour not yet implemented), or in the
chapter's own "Open issues" subsection.

## 0.7 Relationship to MeTTa-spec [I]

`metta-specification` (spec-3.0.x) is the parent document for the MeTTa
surface language. MM2 is a structurally analogous specification for the
**bytecode substrate**. Where the two documents would naturally
overlap, MM2 inherits the convention but specializes the semantics:

- MeTTa's atom model has 4 kinds (Symbol, Variable, Expression,
  Grounded). MM2 has 3 (Symbol, Variable, Expression); grounded values
  are encoded as byte-payload Symbols and dispatched at sink/source head
  match time (§15).
- MeTTa's kernel has 13 instructions. MM2's kernel has 1 directive
  (`exec`) with 4 specialized lowerings.
- MeTTa has bidirectional types. MM2 has no static types; rule
  applicability is decided purely by structural matching on the
  byte-encoded trie.
- MeTTa has a module system. MM2 does not; programs are flat sequences
  of S-expressions.
- MeTTa's stdlib spans §11–§16 and is rich. MM2's stdlib is the single
  file `std.mm2` (§13, §H), which contributes only arity-1..22
  tuple-projection facts; everything else lives in the FFI registry
  (§15).

## 0.8 Reading order of normative sections [I]

Normative sections SHOULD be read in the order they are numbered
(§01 → §22). Appendix A (BNF grammar) is a normative condensation of
§01, §02, §16. Appendix B (reserved symbols) is a normative catalogue
of symbols introduced across §06–§17. Appendix C (error taxonomy) is a
normative two-tier catalogue.

Appendices D (metamathematics), E (source map), F (glossary), G
(denotational semantics), and H (`std.mm2` text) are informative.

## 0.9 Character encoding of the spec itself [N]

All spec files are UTF-8. Mathematical notation uses Unicode characters
listed in the Coq/Rocq standard library (`≈ ⊣ ⊢ ⟨ ⟩ ⟦ ⟧ Σ θ σ ρ μ φ ★
⇒ → ∈ ∉ ⊕ ∅ ⤳ ⇝ ▷ ⇓ ‖`). Any other non-ASCII character is display-only
and is defined in Appendix F.

## 0.10 Document conventions summary [I]

- Sections numbered `§NN` with zero-padded double-digit ids.
- Appendices lettered `A`–`H`.
- Rule names in `SMALL-CAPS-WITH-HYPHENS`.
- Conformance tests referenced as `T0N-topic/NNN-test-name`.
- Cross-references to MORK source: absolute path + line range, in the
  per-chapter "Source reference" tables. Always informative.
- Per-operation specs in §10 sinks, §15 grounded extensions, and §B.5–
  §B.6 use the fixed template described in §0.11.

## 0.11 Per-operation template [N]

Every sink head (§10), source head (§09), and FFI function (§15) is
specified using this template:

```
### Operation name  (e.g. `+` or `decode_hex`)

**Bytestring shape.** [Arity(N)] [SymSize(K)] head args…
**Arity.** N
**Position.** Sink (template-side) | Source (pattern-side) | FFI (inside `pure` sink)
**Semantics.** Prose + inference rule(s) (RULE-NAME labels in §10/§09/§15).
**Effect on space.** Pure | Add | Remove | Add+Remove | None (FFI only)
**Determinism.** Deterministic | Multi-set output | Stateful
**Errors.** (List every error pattern; cross-reference Appendix C tier-1 panic site or tier-2 (Error …) atom.)
**Example.** (Normative example: program → final space.)
**Conformance tests.** Tnn-topic/nnn-test-name, …
**Source reference.** MORK-main/path/to/file.rs:LINE (informative).
**Feature gate.** none | grounding | wasm | z3 (where applicable)
```

Any operation whose template entries are missing from §09, §10, or §15
is considered **unspecified**, and conformance test harnesses MUST treat
divergence between implementations for unspecified operations as
non-conforming **only** if the operation's name is listed in Appendix B
(reserved symbols).

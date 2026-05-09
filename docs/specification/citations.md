# Citations

Informative companion. Lists every external source the
mm2-specification depends on.

## Reference implementation

- **MORK.** `/home/dylon/Workspace/f1r3fly.io/MORK-main/` at commit
  `4cef6f77c9712ddeef0d55ae751d249f89385e9c` (`main` branch HEAD on
  2026-05-08; "Merge pull request #49 from
  trueagi-io/unification_test_laws"). Upstream:
  `https://github.com/trueagi-io/MORK`.
- **MORK build dependency.** `pathmap` 0.3.0 from
  `/home/dylon/Workspace/f1r3fly.io/PathMap-master/` (HEAD
  `3e4a2ba`, "Merge pull request #35 from
  Adam-Vandervorst/zipper_join_n"). MORK has been rebuilt against
  this canonical upstream as of 2026-05-08.

## Modeled-after spec

- **MeTTa Specification (`metta-specification`)**, spec-3.0.7.
  Located at `/home/dylon/Workspace/f1r3fly.io/metta-specification/`.
  Used as the structural template for chapter manifest, normativity
  conventions, profile/sub-profile design, conformance schema.

## Industry-standard publications

### Coq / Rocq stdlib

Used throughout `mechanization/`:

- **`Coq.NArith.BinNat`** — `N` arithmetic, `N.eqb`, `N.lor`,
  `N.land`, `N.compare`. Used in `Atoms.v`, `ByteEnc.v`,
  `Scheduler.v`.
- **`Coq.NArith.Ndigits`** — bit-decomposition lemmas (`N.bits_inj_iff`,
  `N.lor_spec`, `N.land_spec`). Used in proof rationale for
  `byte_item_inverse`.
- **`Coq.Lists.List`** — `length`, `combine`, `forallb`, `filter`,
  `list_eq_dec`. Used in `Atoms.v`, `Spaces.v`.
- **`Coq.Arith`** — `Nat.eqb`, `le_dec`, `Nat.compare`. Used in
  `Atoms.v`.
- **`Coq.Lia`** — linear integer arithmetic decision procedure. Used
  in `ByteEnc.v` for the round-trip proof.
- **`Coq.Bool`** — boolean lemmas. Used in `Atoms.v`.

### Industry-standard formal-verification idioms

- **Andrew Appel et al., "Verifiable C: Applying the Verified
  Software Toolchain to C Programs"** — Section/Hypothesis
  parametric specification pattern. Used in
  `mechanization/Grounded.v` to parameterize FFI properties.
- **Xavier Leroy, "A Formally Verified Compiler Back-End", JAR
  2009** — CompCert's `external_call_spec` is parameterized over
  external function semantics. Same pattern as our `ffi_step`.
- **Software Foundations Volume 1, "Logical Foundations"** —
  parametric module pattern. Used as authority for the Section/
  Hypothesis style in `Grounded.v`.
- **Software Foundations Volume 4, "Functional Algorithms,
  Verified"** — Module Type / Parameter pattern for ADT
  specifications.
- **Chris Okasaki, "Purely Functional Data Structures" (1998),
  Patricia trie chapter** — abstract spec of trie ADT we treat as
  the canonical model behind PathMap.

## RFC / external standards

- **RFC 2119 / RFC 8174.** Normative voice (MUST / SHOULD / MAY).
  Used throughout `spec/*.md`.
- **RFC 4180.** Common Format and MIME Type for Comma-Separated
  Values (CSV) Files. Used in §16.5 / §A.5.
- **RFC 8259.** JavaScript Object Notation (JSON) Data Interchange
  Format. Used in §16.4 / §A.4.
- **IEEE 754-2008.** Floating-point arithmetic. Used in §10.10
  float reductions and §B.6.3 float ladder.

## Source-code citations index

(See `mechanization/PROOF_LOG.md` for the per-fn / per-axiom
citation table.)

| Citation type | Where used |
|---------------|------------|
| MORK source `file:line` | spec/E-source-map.md, mechanization/PROOF_LOG.md |
| PathMap-master | spec/05-spaces.md, spec/E-source-map.md, mechanization/Spaces.v, mechanization/PROOF_LOG.md |
| Coq stdlib lemma name | mechanization/PROOF_LOG.md |
| Industry-standard pattern | mechanization/Grounded.v, mechanization/PROOF_LOG.md |
| RFC / IEEE standard | spec/16-json-csv-bridges.md, spec/A-bnf-grammar.md, spec/10-sinks.md |

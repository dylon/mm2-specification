# Appendix map (§A–§H)

Informative quick-reference for the 8 appendices.

## §A — BNF Grammar [N]

Normative condensation of §01, §02, §04, and §16. Where chapter
text and §A disagree, both are buggy and a PATCH revision is
required. Productions cross-referenced in §A.6.

## §B — Reserved Symbols [N]

Eight tables:
- §B.1 Parser tokens (informative).
- §B.2 Exec / I / O directives: `exec`, `,`, `I`, `O`.
- §B.3 Sink heads: `+`, `-`, `U`, `AU`, `head`, `count`, `hash`,
  `sum`, `fsum`, `fmin`, `fmax`, `fprod`, `and`, `ACT`, `pure`,
  `wasm`, `z3`.
- §B.4 Source heads: `BTM`, `ACT`, `==`, `!=`, `z3`.
- §B.5 Pure-fn generic helpers: `ifnz`, `tuple`, `reverse_symbol`,
  ...
- §B.6 Per-type pure-fn ladders (u8/u16/u32/u64/u128, i8..i128,
  f32, f64).
- §B.7 std.mm2 reserved heads: `std`, `get`.
- §B.8 Programmer-idiom symbols (informative): `MACRO_EXPAND`,
  `clocked`, `repeat`, `S`, `Z`, `IC`, ...

## §C — Error Taxonomy [N]

Two-tier policy:
- **Tier 1 (descriptive).** Five panic-derived classes documented
  per MORK behavior; conformance requires elimination by v1.0.
- **Tier 2 (prescriptive, reserved for v0.2.0).** First-class
  `(Error <atom> <code> <message>)` atoms routed to a designated
  diagnostic locus (§C.2). Catalogue in §C.3.

## §D — Metamathematics [I]

Property labels and proof sketches. Mechanized in
`mechanization/` per Part A of the v0.1.0 plan.

Key labels:
- `D-DET-MM2` — byte-exact determinism (Determinism.v).
- `D-LEX-STABLE` — total lex byte order (Atoms.v).
- `D-PARSE-INVERSE` — round-trip identity (ByteEnc.v).
- `D-MATCH-CORRECT`, `D-MATCH-COMPLETE` (Matching.v).
- `D-RULE-CONSUME` (Rewrite.v).
- `D-FFI-PURE` (Grounded.v Section).

## §E — Source Map [I]

Spec-section → MORK source line mapping. §E.1 forward map; §E.2
reverse function-to-section index; §E.3 surface-behavior NOT yet
implemented (v0.2.0 work items); §E.4 MORK commit pin; §E.5
PathMap-master canonical reference.

## §F — Glossary [I]

Term definitions (~70 entries). Cross-reference aid; not normative.

## §G — Denotational Semantics [I]

Set-monoid model: Space ∈ Pow(Atom); rules are partial endofunctions;
multi-step is iterated composition. Adequacy theorem `G-ADEQ` links
denotational to operational §06–§07.

## §H — Bundled `std.mm2` [I]

Provenance + SHA-256 of the bundled stdlib file. `std.mm2` itself
is normative-by-§13-bisimilarity for Core+ profiles.

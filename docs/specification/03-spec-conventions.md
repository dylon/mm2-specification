# Spec conventions

This document is informative. It establishes the visual and notational
conventions used throughout `spec/*.md`.

## Section numbering

- Chapters: `§NN` with zero-padded double-digit ids: §00, §01, …, §22.
- Appendices: `§A`, `§B`, …, `§H`.
- Sub-sections: decimal, e.g., `§6.4.2`. Up to four levels deep.

## Normativity tags

Every section heading carries a tag in square brackets:

- **[N] normative** — a conformant implementation MUST exhibit the
  specified behaviour.
- **[I] informative** — provided for understanding; not binding.

A section without an explicit tag inherits its enclosing chapter's
default per §0.2 (semantic chapters default to N; appendix D, E, F,
G, H default to I).

## Inference rules

Rules are typeset as horizontal-bar inference forms:

```
       premise₁     premise₂
      ──────────────────────── (RULE-NAME)  [side condition]
                conclusion
```

Rule names are `SMALL-CAPS-WITH-HYPHENS`, unique across the entire
spec. Failure rules carry `[failure]` immediately after the rule
name; they are negation-as-absence in mechanizations.

Rule-name prefixes by chapter:

| Prefix | Chapter / Topic |
|--------|-----------------|
| `L-` | §01 lexical |
| `S-` | §02 syntax |
| `A-` | §03 atoms |
| `B-` | §04 byte encoding (also §C errors when prefix is "C-") |
| `SP-` | §05 spaces |
| `R-` | §06 rewrite |
| `SCH-` | §07 scheduler |
| `M-` | §08 matching |
| `SRC-` | §09 sources |
| `SNK-` | §10 sinks |
| `D-` | §11 determinism, §D metamathematics |
| `CLI-` | §12 runner |
| `STD-` | §13 stdlib std.mm2 |
| `C-` (concurrency) | §14 concurrency |
| `G-` | §15 grounded FFI |
| `J-`, `CSV-` | §16 JSON / CSV bridges |
| `P-` | §17 priority idioms |
| `F-` | §18 feature gates |
| `B-` (bisim) | §19 bisimilarity |
| `T-` | §20 conformance |
| `V-` | §21 versioning |

(Some prefixes are reused; chapter context disambiguates.)

## Metavariables

Per §0.5.1: `a, b, c, t, u` for atoms; `s` for symbol; `x, y, z` for
variable atoms; `e` for expression atom; `Σ` for space; `θ, σ, ρ` for
bindings; `Θ` for bindings-set; `ℓ` for locus; `π` for pattern; `τ`
for template; `B` for byte sequence; `ι` for item-tag byte.

## Cross-references

- Within-chapter: bare section numbers, e.g., "see §6.4".
- Across-chapters: full §NN, e.g., "(per §10 SNK-ADD)".
- To MORK source: `MORK-main/<path>.<ext>:<line>` or
  `MORK-main/<path>.<ext>:<start>-<end>`. Always informative.

## Tables

GitHub-flavoured pipe tables. Use them for:

- Metavariable inventories.
- Reserved-symbol catalogues.
- Per-feature requirements.
- Source references at the end of each chapter.

## Examples

- **Informative example:** indented fenced code block, no special
  marker. Reader is permitted to ignore.
- **Normative example:** prefaced with `**Normative example:**` in
  bold; conformant impls MUST agree with the example output.

## Greek and special unicode

The spec uses these unicode characters (subset of the Coq/Rocq
stdlib):

```
≈ ⊣ ⊢ ⟨ ⟩ ⟦ ⟧ Σ θ σ ρ μ φ ★ ⇒ → ∈ ∉ ⊕ ∅ ⤳ ⇝ ▷ ⇓ ‖
```

Any other non-ASCII glyph is display-only and defined in §F glossary.

## Star marks

A `★` after a section title indicates a particularly dense or
load-bearing section. Decorative; not normative.

## Code blocks

- ` ```mm2 ` — MM2 source.
- ` ```ebnf ` — EBNF grammar.
- ` ```rust ` — Rust pseudocode (informative unless declared otherwise).
- ` ```yaml ` — YAML schema or fixture content.

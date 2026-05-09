# What is the MM2 specification?

MM2 is the surface language consumed by MORK (the **M**eTTa **O**ptimal
**R**eduction **K**ernel). This document — the MM2 specification —
normatively describes what a conformant MM2 implementation MUST do
when it parses, evaluates, and emits MM2 programs.

## Audience

The spec has three audiences:

1. **Parser implementers.** People building tools that read `.mm2`
   files and emit byte-encoded atoms. The relevant sections are §01
   (lexical), §02 (syntax), §03 (atoms), §04 (byte encoding), and
   appendix A (BNF grammar).
2. **Kernel implementers.** People building MM2 runtimes — alternate
   evaluators, embeddable libraries, distributed runners. Relevant
   sections: §05–§11 (operational semantics), §14 (concurrency),
   §19 (bisimilarity), §20 (conformance), and appendix C (errors).
3. **FFI extension authors.** People writing grounded functions that
   plug into MM2 via the `(pure …)` sink. Relevant sections: §15
   (grounded extensions), §18 (feature gates), and appendix B.5–B.6
   (reserved pure-fn names).

## Companion documents

The normative spec sits in `spec/`. This `docs/specification/`
directory contains informative companions:

- `01-what-is-the-spec.md` — this file.
- `02-reading-paths.md` — purpose-driven entry points by audience.
- `03-spec-conventions.md` — section numbering, normativity tags,
  notation reference.
- `examples/` — long-form annotated MM2 programs (worked examples).
- `diagrams/` — visual aids (PathMap layout, exec trie, etc.).

## How to use the spec

Start with `spec/00-preamble.md` (profiles, notation, per-op
template). Then jump to the section that matches your task:

- **Implementing a parser?** Read §01 → §02 → §04 → §A.
- **Implementing the kernel?** Read §05 → §06 → §07 → §08 → §11.
- **Adding a sink?** Read §10, §B.3.
- **Adding a grounded function?** Read §15, §B.5, §B.6.
- **Verifying conformance?** Read §19 → §20 → appendix C.

The chapter map (`04-chapter-map-01-22.md`) ties all of these together.

## Status

mm2-spec-0.1.0 is the **first released version**. The mechanization
(`mechanization/`) is Qed-closed: zero `Admitted` markers and zero
global `Axiom` declarations (verified by
`make check-no-admit && make check-axiom-budget`); the only
parametric assumptions are 1 `Parameter` (`ffi_step` interface
hole) and 2 `Hypothesis` declarations (`ffi_pure`, `ffi_quote`)
inside `Section FFI_Properties`, each cited in
`mechanization/PROOF_LOG.md`. The reference implementation MORK
pinned at `4cef6f77` (rebuilt against PathMap-master HEAD `3e4a2ba`)
is fully covered by the spec; future MORK and spec divergences are
tracked in §E.3.

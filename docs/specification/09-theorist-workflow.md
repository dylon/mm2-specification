# Theorist workflow

Informative companion: how to extend or prove against the
mechanization.

## Layout

```
mechanization/
├── _CoqProject              # `-Q . MM2`; module list in dependency order
├── README.md
├── PROOF_LOG.md             # citation table for Parameter / Hypothesis
├── Makefile / Makefile.coq
├── Atoms.v                  # §03
├── ByteEnc.v                # §04
├── Spaces.v                 # §05
├── Matching.v               # §08
├── Sources.v                # §09
├── Sinks.v                  # §10
├── Rewrite.v                # §06
├── Scheduler.v              # §07
├── Determinism.v            # §11
├── Grounded.v               # §15 (Section FFI_Properties)
├── Conformance.v            # §20
└── Examples/{Transitive,Peano}.v
```

## Build

```sh
cd mechanization
rocq makefile -f _CoqProject -o Makefile.coq   # or: coq_makefile
make -j1                                        # under systemd-run for proof load
make check-no-admit                             # MUST pass: zero Admitted
make check-axiom-budget                         # MUST pass: zero global Axioms
make check-parameter-budget                     # informative: counts Parameter / Hypothesis
```

Under load, prefer `systemd-run --user --scope -p MemoryMax=96G -p
CPUQuota=1800% make -j1` to bound memory.

## Mandate: zero Admitted, zero global Axioms

v0.1.0 ships with:
- 0 `Admitted.` markers.
- 0 global `Axiom` declarations.
- 1 `Parameter` (`ffi_step` interface hole in Grounded.v).
- 2 `Hypothesis` declarations inside `Section FFI_Properties` (`ffi_pure`,
  `ffi_quote`).

Each `Parameter` and `Hypothesis` carries a CITATION comment in
`PROOF_LOG.md` pointing at MORK source lines and/or industry-standard
publications (Coq stdlib, Appel "Verified Software Toolchain",
Software Foundations).

Future patches MUST preserve this invariant. `verify-all.sh` runs
`check-mechanization.sh` which fails if any Admitted appears.

## Adding a new theorem

1. Write the theorem in the relevant module (e.g., `Spaces.v` for
   space properties).
2. Use Coq stdlib lemmas as building blocks (`N.lt_irrefl`,
   `Nat.eqb_refl`, `list_eq_dec`, etc.).
3. If you need a property that requires inspection of MORK source:
   either prove it in Coq directly, OR add a `Hypothesis` inside an
   existing or new `Section`, AND add a CITATION comment in
   `PROOF_LOG.md`.
4. Never add a global `Axiom`.
5. Run `make check-no-admit` and `make check-axiom-budget`.

## Adding a new module

1. Create `NewModule.v` following the comment-block style of
   existing modules (chapter ref, intent, `All proofs are Qed-closed.
   No Admitted. No Axioms.`).
2. Add an entry in `_CoqProject`.
3. Add a row in `PROOF_LOG.md` mapping module → spec chapter.
4. Run `rocq makefile -f _CoqProject -o Makefile.coq && make`.

## Mechanizing additional FFI fns

The `Grounded.v` Section pattern parameterizes over `ffi_step`. To
mechanize a SPECIFIC FFI function (e.g., `i32_from_string`):

1. Define a concrete `Definition i32_from_string : list atom -> option atom`
   in a new module `Examples/I32FromString.v`.
2. Prove `i32_from_string_pure : forall args r1 r2, i32_from_string args = Some r1 -> i32_from_string args = Some r2 -> r1 = r2`.
3. Show that the concrete definition discharges the relevant
   slice of the parameterized `ffi_step` Hypothesis.

## Discharging the FFI hypotheses

A conformant implementation provides:

```coq
Definition my_ffi_step : list N -> list atom -> option atom -> Prop := ...
Lemma my_ffi_pure : forall name args r1 r2, my_ffi_step name args (Some r1) -> my_ffi_step name args (Some r2) -> r1 = r2.
Lemma my_ffi_quote : forall arg, my_ffi_step (cons 39%N nil) (arg :: nil) (Some arg).
```

Then use `Section`-scoped theorems by supplying `my_ffi_pure` and
`my_ffi_quote` as arguments.

## Property labels

Each chapter's normative claims are tagged with `D-`-prefixed labels
in `spec/D-metamathematics.md`. Theorems in the mechanization mirror
these labels:
- `D-DET-MM2` ↔ `Determinism.det_mm2`
- `D-LEX-STABLE` ↔ `Scheduler.byte_lex_total`
- `D-PARSE-INVERSE` ↔ `ByteEnc.byte_item_inverse`
- `D-MATCH-CORRECT` ↔ `Matching.match_atom_apply_consistent` (planned)
- `D-RULE-CONSUME` ↔ `Rewrite.rule_consumed`
- `D-FFI-PURE` ↔ `Grounded.ffi_pure` Hypothesis

## v0.2.0 priorities (theorist side)

1. Mechanize the four full `exec_step` constructors (R-PAT-CC,
   R-PAT-IC, R-TPL-CC, R-TPL-CO).
2. Strengthen `det_mm2` from rule-consumption-only to full rewrite.
3. Mechanize specific FFI fns (i32 arithmetic, decode_hex).
4. Add `Examples/ProcessCalculus.v` worked end-to-end derivation.

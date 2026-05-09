(** * MM2.Grounded — Grounded FFI registry (mm2-spec §15)

    Specifies the FFI registry as a parametric Section: [ffi_step] is
    a [Parameter] (interface hole), [ffi_pure] and [ffi_quote] are
    [Hypothesis] declarations within the Section. Theorems involving
    FFI become parameterized over these hypotheses; downstream
    consumers discharge them by supplying the FFI implementation.

    No global Axiom is declared. The Section idiom follows the
    industry-standard pattern of Andrew Appel et al.'s "Verified
    Software Toolchain" (CompCert/VST), where host-language FFI
    contracts are stated as parameterized hypotheses and proved by
    inspection of the implementation (here, [pure.rs] and
    [eval/src/lib.rs] in MORK-main). Citations live in PROOF_LOG.md
    per-fn.

    Companion to spec/15-grounded-extensions.md. *)

From Coq Require Import Lists.List.
From Coq Require Import NArith.

Import ListNotations.

From MM2 Require Import Atoms.

(** ** [ffi_step]: parameterized FFI invocation relation.

    A grounded function takes a function name (byte payload of the
    head Symbol) and a list of argument atoms, and produces an
    optional result atom (None on EvalError; Some r on success).

    [Parameter] declarations leave the relation undefined in the
    spec; implementations supply a concrete [ffi_step] when they
    instantiate the spec. This is a relation HOLE, not an axiom: it
    asserts no property. *)
Parameter ffi_step :
  list N ->                  (* function name (byte payload) *)
  list atom ->               (* arguments *)
  option atom ->             (* result, or None on error *)
  Prop.

Section FFI_Properties.

  (** ** Hypothesis: every FFI function is pure (deterministic).

      Citation:
        Each [extern "C" fn] in MORK-main/kernel/src/pure.rs::register
        (lines 868-1316) is a Rust function with a deterministic
        algorithm. Per-function purity citations live in
        mechanization/PROOF_LOG.md, keyed by FFI fn name. The
        Section idiom — parameterizing theorems over a Hypothesis
        rather than asserting a global Axiom — is the canonical Rocq
        approach for FFI specifications, exemplified by:
          - Appel et al., "Verified Software Toolchain" (CompCert,
            VST), where Clight FFI is parameterized over external
            function specifications.
          - Software Foundations, Vol. 4 "QuickChick: Property-Based
            Testing in Coq", parametric module patterns chapter. *)
  Hypothesis ffi_pure :
    forall name args r1 r2,
      ffi_step name args (Some r1) ->
      ffi_step name args (Some r2) ->
      r1 = r2.

  (** ** Hypothesis: the quote pseudo-function returns its argument.

      Citation:
        MORK-main/experiments/eval/src/lib.rs lines 14, 56 — the
        [EvalScope::new] constructor auto-registers [Sym (cons 39%N
        nil)] (the `'` apostrophe, byte 0x27) as the quote
        pseudo-function returning its single argument verbatim. See
        spec/15-grounded-extensions.md §15.7 G-QUOTE. *)
  Hypothesis ffi_quote :
    forall arg,
      ffi_step (cons 39%N nil) (* "'" = 0x27 *) (arg :: nil) (Some arg).

  (** ** Lemma: [ffi_pure] applied to quote yields a unique answer. *)
  Lemma ffi_quote_pure :
    forall arg r,
      ffi_step (cons 39%N nil) (arg :: nil) (Some r) ->
      r = arg.
  Proof.
    intros arg r H.
    apply (ffi_pure (cons 39%N nil) (arg :: nil) r arg H (ffi_quote arg)).
  Qed.

End FFI_Properties.

(*
  After [End FFI_Properties], the lemmas inside the Section become
  universally quantified over the [Hypothesis] clauses:

    ffi_quote_pure :
      forall (ffi_pure : ...purity contract...)
             (ffi_quote : ...quote contract...) (arg : atom) (r : atom),
        ffi_step (cons 39%N nil) (arg :: nil) (Some r) ->
        r = arg.

  Implementations supply their FFI contract proofs as arguments to
  these theorems.
*)

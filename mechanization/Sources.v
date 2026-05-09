(** * MM2.Sources — Pattern source heads (mm2-spec §09)

    Mechanizes the per-source matching judgments: BTM (trie-match),
    ACT (external file), == / != (equality predicates), Z3 (gated).
    Companion to spec/09-sources.md. *)

From Coq Require Import Lists.List.
From Coq Require Import NArith.

Import ListNotations.

From MM2 Require Import Atoms Matching Spaces.

Inductive source_step : atom -> space -> bindings -> Prop :=
| SRC_BTM :
    forall pat sp b a,
      mem a sp = true ->
      match_atom pat a b ->
      source_step (Expr [Sym (cons 66%N (cons 84%N (cons 77%N nil))); pat])
                  sp b
| SRC_EQ :
    forall e1 e2 b sp,
      match_atom e1 e2 b ->
      source_step (Expr [Sym (cons 61%N (cons 61%N nil)); e1; e2]) sp b
| SRC_NEQ :
    forall e1 e2 sp,
      (forall b, ~ match_atom e1 e2 b) ->
      source_step (Expr [Sym (cons 33%N (cons 61%N nil)); e1; e2]) sp [].
(** Symbol payloads above use the byte-codes:
      "BTM" = [66, 84, 77]   (B=0x42, T=0x54, M=0x4D)
      "==" = [61, 61]
      "!=" = [33, 61]
*)

(* AXIOM-CITE: ACT_external (file-based source)
   ───────────────────────────────────────────────
   The ACT source reads from an external mmap'd file. v0.1.0 axiomatizes
   the correspondence; future revisions may model ACT files as opaque
   spaces drawn from an ambient name resolution. *)

(* AXIOM-CITE: Z3_oracle (feature `z3`)
   ───────────────────────────────────────
   The Z3 source consults an external SMT solver. Its results are
   parameterized by the solver's behavior; v0.1.0 axiomatizes them. *)

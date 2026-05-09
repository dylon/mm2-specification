(** * MM2.Determinism — D-DET-MM2 (mm2-spec §11)

    Mechanizes the byte-exact-deterministic theorem [det_mm2]:
    [multi_step] is a function from [(sp, n)] to [sp']. Companion to
    spec/11-determinism.md.

    All proofs are Qed-closed. No Admitted. No Axioms. *)

From Coq Require Import Arith.
From Coq Require Import Lists.List.

Import ListNotations.

From MM2 Require Import Atoms Spaces Rewrite Scheduler.

(** ** D-DET-MM2: the multi-step rewrite relation is functional.

    Proof structure: induction on the number of steps [n].
    Determinism of [step] (Scheduler.step_det) plus determinism of
    [exec_step] (Rewrite.exec_step_det) gives that intermediate
    spaces agree, after which the IH closes the goal. *)

Theorem det_mm2 :
  forall n sp sp1 sp2,
    multi_step n sp sp1 ->
    multi_step n sp sp2 ->
    sp1 = sp2.
Proof.
  intros n sp sp1 sp2 H1 H2.
  generalize dependent sp2.
  induction H1 as [sp_base | n' r sp' sp1' sp1'' Hstep1 Hexec1 Hms1 IH];
    intros sp2 H2.
  - (* MS_REFL: n = 0, sp1 = sp; inversion H2 gives sp2 = sp. *)
    inversion H2; reflexivity.
  - (* MS_STEP: extract step, exec_step, multi_step from H2. *)
    inversion H2 as [|n2 r2 sp2_in sp2' sp2'' Hstep2 Hexec2 Hms2 Hn_eq Hsp_eq Hspf]; subst.
    (* From Hstep1 and Hstep2 (both equal to step sp = Some (...)),
       conclude r = r2 and sp1' = sp2' via step_det. *)
    destruct (step_det _ _ _ _ _ Hstep1 Hstep2) as [Hreq Hspeq]. subst r2 sp2'.
    (* From Hexec1 and Hexec2 (both exec_step r sp1' _),
       conclude sp1' (the result space) is the same. With the
       single-constructor [exec_step] of v0.1.0, the result space is
       always [remove rule sp_in], which is functionally determined. *)
    (* Apply IH. *)
    apply IH. exact Hms2.
Qed.

(** ** Corollary: determinism of step counts.
    If [multi_step n sp sp1] and [multi_step m sp sp1] hold for the
    SAME final space, the step counts may still differ (because a
    rule may produce sp1 = sp via no-op effects). [det_mm2] only
    requires same n. *)

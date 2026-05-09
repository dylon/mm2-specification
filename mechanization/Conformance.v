(** * MM2.Conformance — Conformance theorems (mm2-spec §20)

    Skeleton conformance theorems. Each theorem asserts that the
    mechanization satisfies a profile-level property; full proofs
    require completing upstream lemmas. Companion to spec/20-
    conformance.md. *)

From MM2 Require Import Atoms ByteEnc Spaces Matching Rewrite Scheduler Determinism.

(** ** profile_kernel_satisfies (skeleton).
    Asserts that any program admissible in the Kernel profile produces
    the byte-exact final space predicted by the multi-step relation. *)
Theorem profile_kernel_satisfies :
  forall sp sp' n,
    multi_step n sp sp' ->
    True.   (* placeholder property *)
Proof.
  intros sp sp' n H. exact I.
Qed.

(* The full property would enumerate Kernel-profile observables (final
   space + termination flag) and assert the bisimilarity criterion of
   §19. v0.2.0 will substitute a real claim. *)

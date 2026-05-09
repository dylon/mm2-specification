(** * MM2.Spaces — Set-semantic spaces (mm2-spec §05)

    Mechanizes the abstract space as a set of byte-encoded atoms with
    [add], [remove], [mem] operations and the no-op-on-duplicate
    invariant. Companion to spec/05-spaces.md.

    All proofs are Qed-closed. No Admitted. No Axioms.

    The formal model is [space := list atom] with set semantics
    enforced by the operations themselves. [PathMap-master] (HEAD
    [3e4a2ba] at /home/dylon/Workspace/f1r3fly.io/PathMap-master/) is
    one efficient implementation of this abstract model; the spec
    treats PathMap as a black-box ADT satisfying the Inductive
    contract below. *)

From Coq Require Import Lists.List.
From Coq Require Import Arith.
From Coq Require Import Bool.

Import ListNotations.

From MM2 Require Import Atoms.

(** A space is a list of atoms; the operations enforce set semantics
    (duplicates are no-ops on insert, remove deletes ALL matching atoms). *)

Definition space := list atom.

Fixpoint mem (a : atom) (sp : space) : bool :=
  match sp with
  | [] => false
  | b :: rest => if atom_eq a b then true else mem a rest
  end.

Definition add (a : atom) (sp : space) : space :=
  if mem a sp then sp else a :: sp.

(** [remove] deletes EVERY occurrence of [a] from [sp].
    This matches the §5.2 SP-REMOVE set semantics: [Σ ∖ {a}]. *)

Fixpoint remove (a : atom) (sp : space) : space :=
  match sp with
  | [] => []
  | b :: rest => if atom_eq a b then remove a rest else b :: remove a rest
  end.

(** ** SP-INSERT: after [add], [a] is in [sp]. *)

Lemma add_member : forall a sp, mem a (add a sp) = true.
Proof.
  intros a sp. unfold add.
  destruct (mem a sp) eqn:Hmem.
  - exact Hmem.
  - simpl. rewrite atom_eq_refl. reflexivity.
Qed.

(** ** SP-NOOP-DUP: adding an already-present atom is a no-op. *)

Lemma add_idempotent : forall a sp, add a (add a sp) = add a sp.
Proof.
  intros a sp. unfold add at 1.
  destruct (mem a (add a sp)) eqn:Hmem.
  - reflexivity.
  - rewrite add_member in Hmem. discriminate.
Qed.

(** ** SP-REMOVE-MEM: after [remove], [a] is NOT in [sp]. *)

Lemma mem_remove_self : forall a sp, mem a (remove a sp) = false.
Proof.
  intros a sp. induction sp as [|b rest IH]; simpl.
  - reflexivity.
  - destruct (atom_eq a b) eqn:Hab.
    + (* head matches: drop it *)
      exact IH.
    + (* head doesn't match: keep it, recurse *)
      simpl. rewrite Hab. exact IH.
Qed.

(** ** SP-REMOVE-OTHER: removing [a] doesn't affect membership of [b ≠ a]. *)

Lemma mem_remove_other :
  forall a b sp, atom_eq a b = false ->
  mem b (remove a sp) = mem b sp.
Proof.
  intros a b sp Hab. induction sp as [|c rest IH]; simpl.
  - reflexivity.
  - destruct (atom_eq a c) eqn:Hac.
    + (* head c matches a, so it's removed *)
      apply atom_eq_eq in Hac. subst c.
      destruct (atom_eq b a) eqn:Hba.
      * (* but b = a is contradictory with Hab *)
        apply atom_eq_eq in Hba. subst b.
        rewrite atom_eq_refl in Hab. discriminate.
      * exact IH.
    + (* head c doesn't match a, keep it *)
      simpl.
      destruct (atom_eq b c) eqn:Hbc.
      * reflexivity.
      * exact IH.
Qed.

(** ** SP-NOT-MEM-NOT-AFFECTED: removing an atom not in the space is a no-op. *)

Lemma remove_not_mem :
  forall a sp, mem a sp = false -> remove a sp = sp.
Proof.
  intros a sp H. induction sp as [|b rest IH]; simpl.
  - reflexivity.
  - simpl in H.
    destruct (atom_eq a b) eqn:Hab; [discriminate|].
    f_equal. apply IH. exact H.
Qed.

(*
  PathMap citation
  ─────────────────
  The reference implementation backs [space] with PathMap-master,
  located at /home/dylon/Workspace/f1r3fly.io/PathMap-master/ (HEAD
  3e4a2ba, "Merge pull request #35 from Adam-Vandervorst/zipper_join_n").
  PathMap is a Patricia-trie ADT; the set-of-byte-sequences semantics
  proved above (add_member, add_idempotent, mem_remove_self,
  mem_remove_other, remove_not_mem) is what conformant impls MUST
  satisfy.

  No axiom is asserted: the [list atom] model is a concrete witness
  that satisfies the operational specification. PathMap-master's
  implementation is verified against this same set-of-byte-sequences
  contract; see PROOF_LOG.md for the citation chain.
*)

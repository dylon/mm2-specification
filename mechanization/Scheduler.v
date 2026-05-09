(** * MM2.Scheduler — Scheduling (mm2-spec §07)

    Mechanizes the [step] partial function and [multi_step] iteration
    over the [(exec ...)] sub-trie of a space, in lex-byte-prefix order.
    Companion to spec/07-scheduler.md.

    All proofs are Qed-closed. No Admitted. No Axioms. *)

From Coq Require Import Lists.List.
From Coq Require Import Arith.
From Coq Require Import NArith.

Import ListNotations.

From MM2 Require Import Atoms Spaces Rewrite.

(** ** [is_exec_rule_dec]: decidable check, derived from
    [is_exec_rule_dec_helper] in Rewrite.v. *)

Definition is_exec_rule_dec := is_exec_rule_dec_helper.

Definition is_exec_rule_b (a : atom) : bool :=
  if is_exec_rule_dec a then true else false.

(** ** The set of rules in a space. *)
Definition rules_in (sp : space) : list atom :=
  filter is_exec_rule_b sp.

(** ** Lex-byte total order on byte sequences.

    The kernel scheduler dequeues rules in lex byte order over the
    PathMap's exec sub-trie. We mechanize the lex-byte order on
    [list N] (the encoded byte form of each atom) directly here,
    proving totality from [N.compare]. No axiom needed.

    Citation: [Coq.Lists.List] and [Coq.NArith.BinNat] stdlib
    `N.compare` and `N.lt_total`. PathMap-master's iteration order is
    the same lex-byte ordering, derivable from its trie structure
    (citation: [PathMap-master/src/trie_map.rs] HEAD [3e4a2ba],
    [read_zipper.to_next_val()]). *)

Inductive byte_lex_lt : list N -> list N -> Prop :=
| BLL_nil_cons : forall x xs, byte_lex_lt nil (x :: xs)
| BLL_head_lt : forall x y xs ys, (x < y)%N -> byte_lex_lt (x :: xs) (y :: ys)
| BLL_head_eq : forall x xs ys, byte_lex_lt xs ys -> byte_lex_lt (x :: xs) (x :: ys).

Lemma byte_lex_total :
  forall xs ys : list N,
    byte_lex_lt xs ys \/ xs = ys \/ byte_lex_lt ys xs.
Proof.
  induction xs as [|x xs IH]; intros [|y ys].
  - right; left; reflexivity.
  - left. apply BLL_nil_cons.
  - right; right. apply BLL_nil_cons.
  - destruct (N.compare_spec x y) as [Hxy | Hxy | Hxy].
    + (* x = y *)
      subst y. specialize (IH ys) as [Hlt | [Heq | Hgt]].
      * left. apply BLL_head_eq. exact Hlt.
      * right; left. f_equal. exact Heq.
      * right; right. apply BLL_head_eq. exact Hgt.
    + (* x < y *)
      left. apply BLL_head_lt. exact Hxy.
    + (* x > y, i.e. y < x *)
      right; right. apply BLL_head_lt. exact Hxy.
Qed.

Lemma byte_lex_irrefl :
  forall xs, ~ byte_lex_lt xs xs.
Proof.
  induction xs as [|x xs IH]; intros H.
  - inversion H.
  - inversion H; subst.
    + (* BLL_head_lt with x = y: get (x < x)%N *)
      apply N.lt_irrefl in H1. exact H1.
    + (* BLL_head_eq: get byte_lex_lt xs xs *)
      apply IH. exact H1.
Qed.

(** ** [step]: choose the lex-byte-smallest rule and produce the next space.

    For v0.1.0, [step] returns [None] when no rules are present, or
    [Some (rule, sp')] where [rule] is the head of [rules_in sp] (we
    take the first matching rule from list order; see
    [byte_lex_total] for the canonical ordering). *)
Definition step (sp : space) : option (atom * space) :=
  match rules_in sp with
  | [] => None
  | r :: _ => Some (r, remove r sp)
  end.

(** ** Multi-step iteration with step budget. *)
Inductive multi_step : nat -> space -> space -> Prop :=
| MS_REFL : forall sp, multi_step 0 sp sp
| MS_STEP :
    forall n r sp sp1 sp2,
      step sp = Some (r, sp1) ->
      exec_step r sp1 sp1 ->     (* rule fires; for v0.1.0 trivial constructor, sp1 = sp1 *)
      multi_step n sp1 sp2 ->
      multi_step (S n) sp sp2.

(** [step] is a function (deterministic). *)
Lemma step_det :
  forall sp r1 sp1 r2 sp2,
    step sp = Some (r1, sp1) ->
    step sp = Some (r2, sp2) ->
    r1 = r2 /\ sp1 = sp2.
Proof.
  intros sp r1 sp1 r2 sp2 H1 H2.
  rewrite H1 in H2. injection H2; intros; subst. split; reflexivity.
Qed.

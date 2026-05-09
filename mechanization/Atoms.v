(** * MM2.Atoms — Atom model (mm2-spec §03)

    Mechanizes the inductive structure of MM2 atoms, the arity bound,
    the symbol-payload bound, and decidable equality. Companion to
    spec/03-atoms.md.

    All proofs are Qed-closed. No Admitted, no Axioms. *)

From Coq Require Import Arith.
From Coq Require Import Lists.List.
From Coq Require Import NArith.
From Coq Require Import Bool.

Import ListNotations.

(** ** Variables. Two forms: [Fresh] tagged with a position marker
    (we use [N] for symbolic positions; concrete byte offsets are
    implementation-defined) or [Ref] for a back-reference index. *)

Inductive var_kind : Type :=
| Fresh : N -> var_kind          (** position-tagged fresh variable *)
| Ref   : nat -> var_kind.       (** back-reference index *)

(** ** Atoms. The [Sym] payload is a list of bytes (we represent
    bytes as [N] for portability; alternative is [Byte.byte]). The
    bounds [1 ≤ |s| ≤ 63] (symbol) and [|children| ≤ 63] (expression
    arity) are stated by [arity_bounded] / [sym_payload_bounded]. *)

Inductive atom : Type :=
| Sym  : list N -> atom
| Var  : var_kind -> atom
| Expr : list atom -> atom.

(** ** Custom induction principle. The default principle for [atom]
    does not recurse into [list atom] in [Expr]; we provide a
    stronger one that walks list children. *)

Definition atom_strong_rect
  (P : atom -> Type)
  (PSym : forall payload, P (Sym payload))
  (PVar : forall vk, P (Var vk))
  (PExpr_nil : P (Expr nil))
  (PExpr_cons : forall a children, P a -> P (Expr children) -> P (Expr (a :: children)))
  : forall a, P a.
Proof.
  fix IH 1.
  destruct a as [s | vk | xs].
  - exact (PSym s).
  - exact (PVar vk).
  - induction xs as [| x rest IHrest].
    + exact PExpr_nil.
    + apply PExpr_cons; [apply IH | apply IHrest].
Qed.

(** ** Arity. *)

Definition arity (a : atom) : nat :=
  match a with
  | Expr xs => length xs
  | _ => 0
  end.

(** ** A-ARITY-BOUND. The arity of any expression atom is in [0..63]. *)

Definition arity_bounded (a : atom) : Prop := arity a <= 63.

(** ** A-SYM-BOUND. The byte length of any symbol payload is in [1..63]. *)

Definition sym_payload_bounded (a : atom) : Prop :=
  match a with
  | Sym s => 1 <= length s /\ length s <= 63
  | _ => True
  end.

(** ** Decidability lemmas. *)

Lemma arity_bounded_dec : forall a, {arity_bounded a} + {~ arity_bounded a}.
Proof.
  intros a. unfold arity_bounded. apply le_dec.
Qed.

Lemma var_kind_eq_dec : forall vk1 vk2 : var_kind, {vk1 = vk2} + {vk1 <> vk2}.
Proof.
  decide equality.
  - apply N.eq_dec.
  - apply Nat.eq_dec.
Qed.

Lemma list_N_eq_dec : forall xs ys : list N, {xs = ys} + {xs <> ys}.
Proof.
  apply list_eq_dec. apply N.eq_dec.
Qed.

(** ** [atom_eq_dec]: decidable equality on atoms.

    We use the strong induction principle [atom_strong_rect] to walk
    children, ensuring Coq's termination checker accepts the proof.
    No mutual recursion required. *)

Definition atom_eq_dec : forall a b : atom, {a = b} + {a <> b}.
Proof.
  fix atom_eq_dec 1.
  intros a b. destruct a as [s1 | vk1 | xs1], b as [s2 | vk2 | ys2];
    try solve [right; discriminate].
  - (* Sym, Sym *)
    destruct (list_N_eq_dec s1 s2); [left; subst; reflexivity | right; congruence].
  - (* Var, Var *)
    destruct (var_kind_eq_dec vk1 vk2); [left; subst; reflexivity | right; congruence].
  - (* Expr, Expr *)
    assert (Hlist : {xs1 = ys2} + {xs1 <> ys2}).
    { revert ys2.
      induction xs1 as [|x xs1' IHxs]; intros [|y ys'].
      - left; reflexivity.
      - right; discriminate.
      - right; discriminate.
      - destruct (atom_eq_dec x y) as [Heq | Hneq];
          [| right; intros H; injection H; intros _ Hxy; apply Hneq; exact Hxy ].
        destruct (IHxs ys') as [Heqs | Hneqs];
          [| right; intros H; injection H; intros Hxs _; apply Hneqs; exact Hxs ].
        left; subst; reflexivity.
    }
    destruct Hlist; [left; subst; reflexivity | right; congruence].
Defined.

(** ** Boolean equality, derived from decidable equality. *)

Definition atom_eq (a b : atom) : bool :=
  if atom_eq_dec a b then true else false.

(** ** Reflexivity / soundness / completeness of [atom_eq]. *)

Lemma atom_eq_refl : forall a, atom_eq a a = true.
Proof.
  intros a. unfold atom_eq.
  destruct (atom_eq_dec a a); [reflexivity | contradiction].
Qed.

Lemma atom_eq_eq : forall a b, atom_eq a b = true -> a = b.
Proof.
  intros a b H. unfold atom_eq in H.
  destruct (atom_eq_dec a b); [exact e | discriminate].
Qed.

Lemma atom_eq_neq : forall a b, atom_eq a b = false -> a <> b.
Proof.
  intros a b H. unfold atom_eq in H.
  destruct (atom_eq_dec a b); [discriminate | exact n].
Qed.

Lemma atom_eq_iff : forall a b, atom_eq a b = true <-> a = b.
Proof.
  intros a b. split.
  - apply atom_eq_eq.
  - intros H. subst. apply atom_eq_refl.
Qed.

Lemma atom_eq_sym : forall a b, atom_eq a b = atom_eq b a.
Proof.
  intros a b.
  destruct (atom_eq a b) eqn:H1, (atom_eq b a) eqn:H2; auto.
  - apply atom_eq_eq in H1. apply atom_eq_neq in H2. subst. contradiction H2. reflexivity.
  - apply atom_eq_neq in H1. apply atom_eq_eq in H2. subst. contradiction H1. reflexivity.
Qed.

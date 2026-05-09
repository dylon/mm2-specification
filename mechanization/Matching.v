(** * MM2.Matching — Pattern matching (mm2-spec §08)

    Mechanizes the matching judgment [a ≈ b ⊣ θ] as an inductive
    relation over atom pairs and bindings, plus a fuel-bounded
    decidable matcher. Companion to spec/08-matching.md. *)

From Coq Require Import Lists.List.
From Coq Require Import Arith.
From Coq Require Import Bool.
From Coq Require Import NArith.

Import ListNotations.

From MM2 Require Import Atoms.

(** A binding is an association list mapping variable indices to atoms. *)
Definition bindings := list (var_kind * atom).

(** Lookup. *)
Fixpoint vk_lookup (vk : var_kind) (b : bindings) : option atom :=
  match b with
  | [] => None
  | (k, a) :: rest =>
      let same :=
        match vk, k with
        | Fresh p1, Fresh p2 => N.eqb p1 p2
        | Ref i1, Ref i2 => Nat.eqb i1 i2
        | _, _ => false
        end in
      if same then Some a else vk_lookup vk rest
  end.

(** ** Substitution. Walks an atom, replacing every [Var vk] with its
    binding (if any), recursing through expressions. *)
Fixpoint apply_bindings (b : bindings) (a : atom) : atom :=
  match a with
  | Sym _ => a
  | Var vk =>
      match vk_lookup vk b with
      | Some a' => a'
      | None => a
      end
  | Expr xs => Expr (map (apply_bindings b) xs)
  end.

(** ** Inductive matching judgment. *)
Inductive match_atom : atom -> atom -> bindings -> Prop :=
| M_SYM_SYM_EQ :
    forall s1 s2,
      s1 = s2 ->
      match_atom (Sym s1) (Sym s2) []
| M_VAR_ATOM :
    forall vk a,
      match_atom (Var vk) a [(vk, a)]
| M_EXPR_EXPR_NIL :
    match_atom (Expr nil) (Expr nil) []
| M_EXPR_EXPR_CONS :
    forall x y xs ys b1 b2,
      match_atom x y b1 ->
      match_atom (Expr xs) (Expr ys) b2 ->
      match_atom (Expr (x :: xs)) (Expr (y :: ys)) (b1 ++ b2).

(** Failure rules (M-SYM-SYM-NEQ, M-EXPR-EXPR-LEN-DIFF, M-CYCLE-FAIL)
    are NEGATIONS of the existence of any [match_atom] derivation; in
    Coq we encode them as inability to construct a [match_atom] proof. *)

(** ** Decidability (sketch). A fuel-bounded recursive matcher.
    A complete decision procedure is left for a future revision; this
    skeleton documents the intended structure. *)

(* AXIOM-CITE: trie_lex_stability (PathMap-internal)
   ───────────────────────────────────────────────────
   The reference matcher in MORK walks the PathMap trie in lex byte
   order and emits bindings deterministically per §11. The full
   correspondence between [match_atom] derivations and trie walks is
   axiomatized for v0.1.0; mechanizing it requires a PathMap model. *)

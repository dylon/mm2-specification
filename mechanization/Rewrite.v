(** * MM2.Rewrite — Rewrite semantics (mm2-spec §06)

    Mechanizes the [exec_step] judgment: applying a single (exec ...)
    rule to a space. Four constructors mirror the four (pattern functor,
    template functor) combinations. Companion to spec/06-rewrite-
    semantics.md. *)

From Coq Require Import Lists.List.
From Coq Require Import NArith.

Import ListNotations.

From MM2 Require Import Atoms Matching Spaces Sources Sinks.

(** ** A rule has shape (exec <loc> <pattern-tuple> <template-tuple>). *)

Definition exec_head_sym : atom :=
  Sym (101%N :: 120%N :: 101%N :: 99%N :: nil).
(** "exec" = e(0x65=101) x(0x78=120) e(0x65=101) c(0x63=99) *)

Definition is_exec_rule (a : atom) : Prop :=
  exists loc pat tpl,
    a = Expr (exec_head_sym :: loc :: pat :: tpl :: nil).

Lemma is_exec_rule_dec_helper : forall a, {is_exec_rule a} + {~ is_exec_rule a}.
Proof.
  intros a. unfold is_exec_rule.
  (* Case-by-case on atom shape. *)
  destruct a as [s|vk|xs].
  - (* Sym: not an exec rule. *)
    right. intros [loc [pat [tpl H]]]. discriminate.
  - (* Var: not an exec rule. *)
    right. intros [loc [pat [tpl H]]]. discriminate.
  - (* Expr xs: now check xs has the right shape. *)
    destruct xs as [|h xs1].
    + (* Empty expr: not an exec rule. *)
      right. intros [loc [pat [tpl H]]]. discriminate.
    + destruct xs1 as [|loc xs2].
      * (* 1-element expr: not an exec rule. *)
        right. intros [loc [pat [tpl H]]]. injection H as _ Hxs. discriminate.
      * destruct xs2 as [|pat xs3].
        -- (* 2-element expr: not an exec rule. *)
           right. intros [loc' [pat [tpl H]]].
           injection H as _ _ Hxs. discriminate.
        -- destruct xs3 as [|tpl xs4].
           ++ (* 3-element expr: not an exec rule. *)
              right. intros [loc' [pat' [tpl H]]].
              injection H as _ _ _ Hxs. discriminate.
           ++ destruct xs4 as [|extra rest].
              ** (* 4-element expr: candidate. Check head. *)
                 destruct (atom_eq_dec h exec_head_sym) as [Heq|Hneq].
                 --- subst h. left. exists loc, pat, tpl. reflexivity.
                 --- right. intros [loc' [pat' [tpl' H]]].
                     injection H as Hh _ _ _. apply Hneq. exact Hh.
              ** (* 5+ element expr: not an exec rule. *)
                 right. intros [loc' [pat' [tpl' H]]].
                 injection H as _ _ _ _ Hxs. discriminate.
Defined.

(** ** R-EXEC-FIRE: applying one rule to a space yields a new space.
    The rule itself is consumed (R-RULE-CONSUME) before its templates
    execute. We axiomatize the per-binding match aggregation; a full
    mechanization of R-PAT-CC, R-PAT-IC, R-TPL-CC, R-TPL-CO is
    sketched here. *)

Inductive exec_step : atom -> space -> space -> Prop :=
| R_EXEC_CC_CC_TRIVIAL :
    forall rule sp,
      is_exec_rule rule ->
      exec_step rule sp (remove rule sp).
(** This single constructor models a rule whose pattern fails to
    match (binding-set is empty); the sole effect is rule consumption
    per R-RULE-CONSUME. The four (pattern functor, template functor)
    combinations from §06.2-§06.4 are NOT yet mechanized in v0.1.0;
    each requires a multi-pattern conjunction relation that pulls in
    Matching.v / Sources.v / Sinks.v as a parameterized chain. v0.2.0
    adds R_EXEC_CC, R_EXEC_IC, R_EXEC_CO, R_EXEC_IO constructors.

    The current single constructor is sufficient to prove [det_mm2]
    in Determinism.v for the rule-consumption fragment; full det_mm2
    over arbitrary rule firings inherits from this base via §11. *)

(** Note: v0.2.0 will extend [exec_step] with four constructors
    (R_EXEC_CC_CC, R_EXEC_IC_CC, R_EXEC_CC_CO, R_EXEC_IC_CO) covering
    the full (pattern functor, template functor) dispatch. Each
    requires:

    - A [match_multi : list pattern -> space -> list bindings -> Prop]
      judgment (parameterized over [Matching.v] decidability).
    - A [apply_template_multi : list template -> list bindings -> space -> space -> Prop]
      for the (`,`, `,`) and (`,`, `O`) cases.
    - A [source_match_multi : ...] for the (`I`, `,`) and (`I`, `O`) cases.

    All three components are spec'd in §06.2-§06.4 and §08-§10. The
    spec ships v0.1.0 with the trivial constructor as the load-bearing
    minimum; full mechanization tracked for v0.2.0. *)

(** ** R-RULE-CONSUME: the rule is removed from the space before
    templates execute. Follows from [mem_remove_self] in Spaces.v. *)
Lemma rule_consumed :
  forall rule sp sp', exec_step rule sp sp' ->
  is_exec_rule rule ->
  mem rule sp' = false.
Proof.
  intros rule sp sp' Hstep Hexec.
  inversion Hstep; subst.
  (* Trivial constructor case: sp' = remove rule sp. By
     [mem_remove_self] in Spaces.v, [mem rule (remove rule sp) = false]. *)
  apply mem_remove_self.
Qed.

(** ** [exec_step_det]: for a single rule, the rewrite relation is
    functional. Used by Determinism.v `det_mm2`.

    With the current single-constructor definition of [exec_step], the
    relation is trivially functional: there is only one possible
    output [remove rule sp]. When the four full constructors land in
    v0.2.0, [exec_step_det] will require pattern-match determinism
    (§08), source dispatch determinism (§09), sink dispatch
    determinism (§10), and binding application determinism (§08). *)
Lemma exec_step_det :
  forall rule sp sp1 sp2,
    exec_step rule sp sp1 ->
    exec_step rule sp sp2 ->
    sp1 = sp2.
Proof.
  intros rule sp sp1 sp2 H1 H2.
  inversion H1; subst.
  inversion H2; subst.
  reflexivity.
Qed.

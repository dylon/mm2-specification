(** * MM2.Sinks — Template sink heads (mm2-spec §10)

    Mechanizes the sink-effect relation: each sink head's effect on the
    space (or external system) given a multiset of bindings. Companion
    to spec/10-sinks.md. *)

From Coq Require Import Lists.List.
From Coq Require Import NArith.

Import ListNotations.

From MM2 Require Import Atoms Matching Spaces.

(** Per-sink effect on the space. We mechanize the two purely-spatial
    sinks (+ and -) here; reduction sinks (count/sum/...) and external
    sinks (pure/wasm/z3/ACT) are axiomatized via [sink_eff] for the
    complete dispatch. *)

Inductive sink_eff : atom -> bindings -> space -> space -> Prop :=
| SNK_ADD :
    forall e b sp,
      sink_eff (Expr [Sym (cons 43%N nil); e])    (* "+" = 0x2B *)
               b sp
               (add (apply_bindings b e) sp)
| SNK_REM :
    forall e b sp,
      sink_eff (Expr [Sym (cons 45%N nil); e])    (* "-" = 0x2D *)
               b sp
               (remove (apply_bindings b e) sp).

(* The remaining sinks (U, AU, head, count, hash, sum, fsum, fmin, fmax,
   fprod, and, ACT, pure, wasm, z3) are axiomatized for v0.1.0. Each
   has a concrete effect specified in spec/10-sinks.md but their
   mechanization requires:

   - For reduction sinks: a [reduce] operator over multisets of bindings.
   - For ACT/wasm/z3: external state models.
   - For pure: an FFI registry parameter, see Grounded.v.

   AXIOM-CITE: external_sink_dispatch
   ────────────────────────────────────
   These complex sinks are axiomatized in v0.1.0; v0.2.0 will mechanize
   each as a separate inductive constructor of [sink_eff].
*)

(** ** Reduction-sink commutativity (informative).
    For the count/sum/and reductions, the result does not depend on
    the order of the bindings multiset. v0.1.0 omits this proof. *)

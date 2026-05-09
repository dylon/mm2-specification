(** * MM2.Examples.Transitive — Worked example (transitive.mm2)

    Mechanized run of the transitive-closure program from
    MORK-main/kernel/resources/transitive.mm2 (also conformance/T05-
    rewrite/100-transitive-closure.mm2). v0.1.0 sketches the structure;
    a full proof must wait for Rewrite.v's mechanization to complete. *)

From MM2 Require Import Atoms Spaces Rewrite Scheduler.

(* The transitive.mm2 program:
     (triangle a b c)
     (triangle b c d)
     (triangle c d e)
     (exec 0 (, (triangle $a $b $c)) (, (edge $a $b) (edge $b $c) (edge $a $c)))
     (exec 1 (, (edge $a $b) (edge $b $c)) (, (edge $a $c)))
     (exec 2 (, (edge $a $b) (edge $b $c) (edge $a $c)) (, (triangle $a $b $c)))

   Expected behaviour: rules fire in lex order 0 → 1 → 2; final space
   contains the original triangles + all transitive edges + all
   triangles derivable from those edges.

   v0.1.0 leaves this as a sketch; v0.2.0 will fully construct the
   initial space, run [multi_step], and assert byte-equality to the
   expected final space. *)

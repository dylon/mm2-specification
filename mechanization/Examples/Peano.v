(** * MM2.Examples.Peano — Worked example (Peano addition with priority loci)

    Mechanized run of a Peano-priority program demonstrating §17.7
    P-LOC-PEANO. v0.1.0 sketches the structure. *)

From MM2 Require Import Atoms Spaces Rewrite Scheduler.

(* A simple Peano addition program with reflective rules:
     (target Z (S (S Z)))
     (exec Z
       (, (target Z $b))
       (, (sum $b)))
     (exec (S Z)
       (, (target (S $a) $b))
       (, (target $a (S $b))
          (exec (S Z) (, (target (S $a) $b)) (, (target $a (S $b))))))

   Expected behaviour: the (S Z) rule recursively decrements the first
   argument and increments the second, until the first argument
   reaches Z, at which point the Z rule fires and inserts the sum.

   v0.1.0 leaves this as a sketch. *)

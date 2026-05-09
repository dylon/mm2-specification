# Worked example: process calculus (self-rewriting rules)

Walk-through of `process_calculus_reverse` (`MORK-main/kernel/src/
main.rs:320-356`, extracted to `conformance/T11-priority-idioms/
201-process-calculus-reverse.mm2`).

## What it shows

A program that **rewrites its own rules**. The outermost `(exec
(IC 0 1 ...) ...)` rule pattern-matches OTHER `(exec ...)` rules
in the space, transforming them while it runs.

## Source (abbreviated)

```mm2
(exec (IC 0 1  (S (S (S (S (S (S (S (S (S (S Z)))))))))) )
               (, (exec (IC $x $y (S $c)) $sp $st)
                  ((exec $x) $p $t))
               (, (exec (IC $y $x $c) $sp $st)
                  (exec (R $x) $p $t)))

((exec 0)
      (, (petri (! $channel $payload))
         (petri (? $channel $payload $body)) )
      (, (petri $body)))
((exec 1)
      (, (petri (| $lprocess $rprocess)))
      (, (petri $lprocess)
         (petri $rprocess)))

(petri (? (add $ret) ((S $x) $y) (| (! (add (PN $x $y)) ($x $y))
                                    (? (PN $x $y) $z (! $ret (S $z)))  )  ))
(petri (? (add $ret) (Z $y) (! $ret $y)))
(petri (! (add result) ( (S (S Z)) (S (S Z)) )))
```

## Mechanics

The outer rule has locus `(IC 0 1 (S (S (S ... Z))))`. Pattern
matches:
- An `(exec (IC $x $y (S $c)) $sp $st)` — finds a sibling exec rule
  at any IC priority with at least one `S` left in the counter.
- An `((exec $x) $p $t)` — finds an "atomic" exec rule (in the form
  `((exec N))` rather than `(exec (IC...))`).

Templates re-emit:
- `(exec (IC $y $x $c) $sp $st)` — the sibling rule, with x and y
  swapped, and one `S` decremented.
- `(exec (R $x) $p $t)` — the atomic rule, with locus rewritten to
  `(R $x)`.

This is **rule-rewriting**: the templates produce new `(exec ...)`
atoms that ARE rules, and the kernel will dispatch them in turn.

## Why is this informative?

§17 documents this idiom. The `(IC ...)` rule's purpose is to drive
a controlled rewrite of the per-step exec rules. Once the inner `S`
counter reaches zero, the IC rule no longer matches, and the
process-calculus computation (`petri` reductions for π-calculus
synchronization) takes over.

## Final state

`mork run` on this fixture produces the reduced petri-net state
where the `(! (add result) ...)` operation has been resolved to
`(! result (S (S (S (S Z)))))` (i.e., 2 + 2 = 4 in Peano).

Verifies §06 (rule rewriting), §17 (priority idioms), and §11
(determinism under reflective rules).

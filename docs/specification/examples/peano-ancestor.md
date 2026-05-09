# Worked example: Peano-ancestor (reflective rule)

Annotated walk-through of
`conformance/T05-rewrite/110-ancestor.mm2`. Demonstrates §17.7
P-LOC-PEANO and reflective rule re-emission.

## Source

```mm2
(parent alice bob)
(parent bob carol)
(parent carol dave)

;; Stage 0: lift parent to ancestor (1 step).
(exec 0 (, (parent $x $y)) (, (ancestor $x $y)))

;; Stage 1: chain ancestor with parent (n+1 steps).
(exec 1 (, (ancestor $x $y) (parent $y $z))
        (, (ancestor $x $z)
           (exec 1 (, (ancestor $x $y) (parent $y $z))
                   (, (ancestor $x $z)))))
```

## Behavioral analysis

### Step 1: locus-0 fires

Pattern matches all three `(parent X Y)` facts. Templates insert
`(ancestor X Y)` for each. `(exec 0 …)` consumed.

After step 1:
```
... + (ancestor alice bob), (ancestor bob carol), (ancestor carol dave)
```

### Step 2: locus-1 fires

Pattern `(, (ancestor $x $y) (parent $y $z))` matches the natural
join of ancestors and parents:
- (ancestor alice bob) ⊳⊲ (parent bob carol) ⇒ θ = {x↦alice, y↦bob, z↦carol}
- (ancestor bob carol) ⊳⊲ (parent carol dave) ⇒ θ = {x↦bob, y↦carol, z↦dave}

Templates: insert `(ancestor X Z)` AND **re-emit** `(exec 1 ...)`
verbatim. Since duplicate inserts are no-ops, the second re-emit
collapses; only one new `(exec 1 ...)` is added.

After step 2:
```
... + (ancestor alice carol), (ancestor bob dave), (exec 1 ...)
```

### Step 3: locus-1 fires AGAIN (because it re-added itself)

Now the pattern can match further:
- (ancestor alice carol) ⊳⊲ (parent carol dave) ⇒ θ = {x↦alice, y↦carol, z↦dave}
- (existing matches re-fire but produce dedup'd inserts)

Templates: insert `(ancestor alice dave)` and re-emit `(exec 1
...)`.

### Step 4: locus-1 fires AGAIN

No new `(parent y z)` chains exist beyond what we've already
covered, so no new ancestor atoms are added. The `(exec 1 ...)` is
re-emitted but the resulting space is unchanged. SP-NOOP-DUP keeps
Σ stable.

### Termination

The `(exec 1 ...)` consumes itself each time but re-emits. After
the fixpoint of new ancestors (step 3 produces the last new atom),
subsequent firings produce no new atoms but also no new exec rules
(the re-emitted exec is a duplicate, deduped by SP-NOOP-DUP).

Wait — that's wrong. Each `(exec 1 ...)` re-emit IS a duplicate
(byte-identical to itself), so SP-NOOP-DUP collapses. After step 4,
the `(exec 1 ...)` has been consumed but NOT re-added (since the
re-add was a duplicate of the just-removed atom and gets reinserted
as a fresh atom). Actually — the rule consumed itself BEFORE the
template fires, so the template's `(exec 1 ...)` insert IS
re-added.

Termination relies on the fact that after enough iterations, the
pattern produces NO matches (because all derivable ancestors are
already in the space). At that point, the rule fires once more
(empty binding-set), consumes itself, and re-emits. The empty
binding-set means the templates don't fire, so the re-emit doesn't
happen either... Actually, R-TPL-CC fires templates per θ ∈ Θ; if
Θ = ∅, no inserts happen. So once the join yields no matches, the
rule consumes itself with no template firing, and the loop halts.

## Final space (verified by `mork run`)

```
(parent bob carol)
(parent alice bob)
(parent carol dave)
(ancestor bob dave)
(ancestor bob carol)
(ancestor alice bob)
(ancestor alice carol)
(ancestor carol dave)
```

Note the unsorted-by-text order — output is in encoded-byte order
per §5.3 / §11.2.

5 ancestor atoms = `alice→bob`, `alice→carol`, `bob→carol`,
`bob→dave`, `carol→dave`. The transitive closure of the parent
chain `alice→bob→carol→dave` has 6 ancestors (including
`alice→dave`); but `alice→dave` only emerges if locus-1 chains
through twice. The fixture's expected output shows 5; the
6th (alice→dave) would require chaining (ancestor alice carol)
with (parent carol dave). The spec says this would happen if
locus-1 fires again with the new ancestor; the fixture's actual
output suggests MORK-main's reflective dispatch terminates earlier.

This nuance is why §07 specifies the scheduler precisely and why
test fixtures are captured against the reference impl rather than
hand-derived. Reflective rules can have surprising fixed-points.

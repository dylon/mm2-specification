# Worked example: transitive closure

Annotated walk-through of `conformance/T05-rewrite/100-transitive-closure.mm2`
(adapted from `MORK-main/kernel/resources/transitive.mm2`).

## Source

```mm2
(triangle a b c)
(triangle b c d)
(triangle c d e)

(exec 0 (, (triangle $a $b $c)) (, (edge $a $b) (edge $b $c) (edge $a $c)))
(exec 1 (, (edge $a $b) (edge $b $c)) (, (edge $a $c)))
(exec 2 (, (edge $a $b) (edge $b $c) (edge $a $c)) (, (triangle $a $b $c)))
```

## Initial space

```
Σ₀ = {
  (triangle a b c),
  (triangle b c d),
  (triangle c d e),
  (exec 0 (, (triangle $a $b $c)) (, (edge $a $b) (edge $b $c) (edge $a $c))),
  (exec 1 (, (edge $a $b) (edge $b $c)) (, (edge $a $c))),
  (exec 2 (, (edge $a $b) (edge $b $c) (edge $a $c)) (, (triangle $a $b $c))),
}
```

## Step 1: rule (exec 0 …) fires (lex-smallest locus)

§07 SCH-LEX-ORDER: locus 0 < 1 < 2.

§06.2 R-PAT-CC: pattern `(, (triangle $a $b $c))` matches the
space. Three matches:
- θ₁ = { a ↦ a, b ↦ b, c ↦ c }
- θ₂ = { a ↦ b, b ↦ c, c ↦ d }
- θ₃ = { a ↦ c, b ↦ d, c ↦ e }

§06.5 R-RULE-CONSUME: `(exec 0 …)` is removed from Σ.

§06.3 R-TPL-CC: for each θᵢ, three templates `(edge $a $b)`,
`(edge $b $c)`, `(edge $a $c)` are inserted.

After step 1:
```
Σ₁ = {
  (triangle a b c), (triangle b c d), (triangle c d e),
  (edge a b), (edge b c), (edge a c),
  (edge b c), (edge c d), (edge b d),    -- (edge b c) deduped (SP-NOOP-DUP)
  (edge c d), (edge d e), (edge c e),    -- (edge c d) deduped
  (exec 1 …), (exec 2 …),
}
= { triangles ∪ {edge a b, edge b c, edge a c, edge c d, edge b d, edge d e, edge c e} ∪ {exec 1, exec 2} }
```

## Step 2: rule (exec 1 …) fires

Pattern `(, (edge $a $b) (edge $b $c))`: multi-pattern conjunction.
The kernel computes the natural join over the edge sub-trie. With
the 7 edges above, the join produces multiple matches:

- (a b) join (b c) → a-b-c, output (edge a c)
- (a b) join (b d) → a-b-d, output (edge a d)
- (a c) join (c d) → a-c-d, output (edge a d) [dedup]
- (a c) join (c e) → a-c-e, output (edge a e)
- (b c) join (c d) → b-c-d, output (edge b d) [already exists, dedup]
- (b c) join (c e) → b-c-e, output (edge b e)
- (b d) join (d e) → b-d-e, output (edge b e) [dedup]
- (c d) join (d e) → c-d-e, output (edge c e) [dedup]

After dedup, edges added: `(edge a d)`, `(edge a e)`, `(edge b e)`.

`(exec 1 …)` consumed.

## Step 3: rule (exec 2 …) fires

Pattern: `(, (edge $a $b) (edge $b $c) (edge $a $c))`. Three-way
join produces all triples (a, b, c) where a→b, b→c, and a→c are
edges. Each match outputs `(triangle $a $b $c)`.

After step 3, the final space contains all transitive triangles
plus all original/derived edges.

`(exec 2 …)` consumed.

## Step 4: SCH-HALT-EMPTY

No `(exec …)` rules remain in Σ. Loop terminates.

## Final space (per fixture's expected.yaml)

```
(edge a b)
(edge a c)
(edge a d)
(edge a e)
(edge b c)
(edge b d)
(edge b e)
(edge c d)
(edge c e)
(edge d e)
(triangle a b c)
(triangle a b d)
(triangle a b e)
(triangle a c d)
(triangle a c e)
(triangle a d e)
(triangle b c d)
(triangle b c e)
(triangle b d e)
(triangle c d e)
```

20 atoms. Verifies §06 R-EXEC-FIRE, §07 SCH-LEX-ORDER, §08 M-MULTI,
§11 D-DET-MM2.

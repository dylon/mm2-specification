# Rule-fire flow diagram

Sequence of operations when an `(exec …)` rule fires.

```
                       ┌─────────────────────┐
                       │   Σ contains rule   │
                       │  e = (exec ℓ π̂ τ̂)  │
                       └──────────┬──────────┘
                                  │ SCH-LEX-ORDER
                                  │ (e is lex-smallest in Σ_exec)
                                  ▼
                       ┌─────────────────────┐
                       │  SCH-DEQUEUE +      │
                       │  R-RULE-CONSUME     │
                       │   Σ' ← Σ ∖ { e }   │
                       └──────────┬──────────┘
                                  │
                                  ▼
                       ┌─────────────────────┐
                       │  Examine functors:  │
                       │  p ∈ {",", "I"}     │
                       │  t ∈ {",", "O"}     │
                       └──────┬──────┬───────┘
                              │      │
                ┌─────────────┘      └─────────────┐
                ▼                                  ▼
       ┌────────────────┐                ┌────────────────┐
       │ p = ","        │                │ p = "I"        │
       │ R-PAT-CC       │                │ R-PAT-IC       │
       │ MatchSpace(Σ', │                │ SourceMatch    │
       │   π̂)           │                │   per §09      │
       └────────┬───────┘                └────────┬───────┘
                │                                 │
                └──────────────┬──────────────────┘
                               │ produces Θ ⊆ Bindings
                               ▼
                    ┌──────────────────────┐
                    │  for each θ ∈ Θ:     │
                    └──────┬──────┬────────┘
                           │      │
              ┌────────────┘      └────────────┐
              ▼                                ▼
    ┌──────────────────┐               ┌──────────────────┐
    │ t = ","          │               │ t = "O"          │
    │ R-TPL-CC         │               │ R-TPL-CO         │
    │ Σ' ▷ Insert      │               │ SinkApply per    │
    │   (θ · τⱼ)       │               │   §10            │
    └────────┬─────────┘               └────────┬─────────┘
             │                                  │
             └──────────────┬───────────────────┘
                            ▼
                  ┌────────────────────┐
                  │  Updated Σ''       │
                  │  return to caller  │
                  └────────────────────┘
```

References: §06.4 R-EXEC-FIRE, §06.2 R-PAT-CC/R-PAT-IC, §06.3
R-TPL-CC/R-TPL-CO, §07.3 SCH-LEX-ORDER, §07.5 SCH-DEQUEUE.

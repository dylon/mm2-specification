# Exec sub-trie diagram

The `(exec …)` sub-trie within PathMap, keyed by the 6-byte prefix
defined in §07.1.

## Layout

```
┌────────────────────────────────────────────────────────────────────┐
│ Space (PathMap of byte-encoded atoms)                              │
│                                                                    │
│   ╭──────────────────╮                                            │
│   │  PREFIX = bytes  │                                            │
│   │  04 C4 65 78 65 63│  ← Arity(4) + SymSize(4) + 'e' 'x' 'e' 'c'│
│   ╰────────┬─────────╯                                            │
│            │                                                       │
│   ┌────────┴────────────────────────────────────────────────┐     │
│   │                                                          │     │
│   ▼                                                          ▼     │
│  exec sub-trie                                       other atoms   │
│  ┌─────────────────────────────────┐                              │
│  │  (exec ℓ₁ π̂₁ τ̂₁) ── lex-smallest│                              │
│  │  (exec ℓ₂ π̂₂ τ̂₂)               │                              │
│  │  (exec ℓ₃ π̂₃ τ̂₃)               │                              │
│  │           ⋮                     │                              │
│  │  (exec ℓₙ π̂ₙ τ̂ₙ) ── lex-largest │                              │
│  └─────────────────────────────────┘                              │
└────────────────────────────────────────────────────────────────────┘
```

## How the scheduler walks it

```
┌──────────────────────────────────────────────────────────┐
│ metta_calculus(Σ₀, steps_budget):                       │
│   Σ ← Σ₀                                                │
│   done ← 0                                              │
│   while done < steps_budget:                            │
│       ┌──────────────────────────────────────┐         │
│       │ rz ← read_zipper_at(Σ, PREFIX)       │         │
│       │ if not rz.to_next_val():             │         │
│       │     break    # SCH-HALT-EMPTY        │         │
│       │ e* ← rz.into_path()                  │         │
│       │ Σ.remove(e*)  # SCH-DEQUEUE          │         │
│       │ Σ ← apply_exec(e*, Σ)                │         │
│       │ done ← done + 1                      │         │
│       └──────────────────────────────────────┘         │
│   return Σ, done                                        │
└──────────────────────────────────────────────────────────┘
```

§07.5 metta_calculus loop. Each iteration: read the lex-smallest
encoded atom under PREFIX, remove it, apply, repeat.

Cross-reference: `MORK-main/kernel/src/space.rs:1717-1748`.

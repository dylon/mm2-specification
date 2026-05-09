# Worked example: counter machine

Walk-through of the counter-machine encoding at
`MORK-main/kernel/resources/counter_machine_5.mm2`. v0.1.0's
fixture-extraction pass skipped this program (it timed out under
the 30-second harness budget); a future revision MAY add it to
`conformance/T11-priority-idioms/` once a smaller cycle-bounded
variant is available. The walk-through below references the
upstream file directly.

## Setup

A 2-counter machine with 10 instructions, encoded as `(step k …)`
facts under a `(clocked $ts)` reflective driver.

## Locus shape

The driver rule has locus `(clocked Z)` initially and re-emits
itself with `(clocked (S $ts))` to advance the "clock". This is
§17.5 P-CLOCKED.

```mm2
(exec (clocked Z)
      (, (state $pc $r0 $r1)
         (step $pc $instr))
      (, (next-state ...)
         (exec (clocked (S Z)) ...)))
```

By Peano-encoding the clock as `Z, (S Z), (S (S Z)), ...`, the
loci compare lex-byte-correctly: `Z` < `(S Z)` < `(S (S Z))`,
ensuring step k+1 fires after step k.

## Why Peano (not decimal)?

§17.7 P-LOC-PEANO. Decimal `0`, `1`, ..., `10`, `11` lex-orders
incorrectly (`10 < 2` because the byte `'1'` precedes `'2'`).
Peano encoding sidesteps this:
- `Z` encodes as `[SymbolSize(1)] Z` (2 bytes).
- `(S Z)` encodes as `[Arity(2)] [SymbolSize(1)] S [SymbolSize(1)] Z` (6 bytes).
- `(S (S Z))` encodes as longer, so byte-lex preserves order.

Shorter encodings come before longer ones when prefixes agree.
Successor `(S X)` adds a `[Arity(2) SymbolSize(1) S]` prefix
relative to `X`; this prefix expands the encoding, not its prefix
order. So `Z < (S Z) < (S (S Z))` lex-byte.

## Verification

Run against the upstream MORK file:
```
mork run /home/dylon/Workspace/f1r3fly.io/MORK-main/kernel/resources/counter_machine_5.mm2
```

Final space contains the post-halt state of the counter machine.

Verifies §07 SCH-LEX-ORDER and §17.5 P-CLOCKED in concert.

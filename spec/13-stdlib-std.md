# §13 — Stdlib `std.mm2`

The bundled MM2 stdlib is a single file: `std.mm2`. It contributes a
fact database of arity-1..22 tuple-projection rules. There is no
other "stdlib" — every other operation is either a kernel directive
(§06–§10) or an FFI extension (§15).

The complete file text is reproduced verbatim in Appendix H.

## 13.1 Definition [N]

For every `n ∈ {1, …, 22}` and every `k ∈ {0, …, n−1}`, `std.mm2`
contains the ground fact

```
   (std (get ($x0 $x1 … $xₙ₋₁) k $xₖ))
```

where each `$xᵢ` is a distinct variable. The total number of facts is
`Σ_{n=1}^{22} n = 253`.

## 13.2 STD-GET-N-K [N]

```
                  n ∈ {1, …, 22} ;  k ∈ {0, …, n−1}
                ────────────────────────────────────── (STD-GET-N-K)
                  std.mm2 contains
                  (std (get ($x0 $x1 … $xₙ₋₁) k $xₖ))
```

A program that pattern-matches `(std (get $tuple $k $val))` against
the space therefore obtains, for each known tuple-arity `n`, the
projection of the `k`-th element. This is MM2's equivalent of a
type-class-style indexed accessor.

## 13.3 Auto-load policy [N]

### STD-AUTOLOAD-CORE [N]

```
                  impl declares profile P
                  P ∈ {Core, Full}
                ──────────────────────────────────────── (STD-AUTOLOAD-CORE)
                  Σ₀ ⊇ parse_top_level(read("std.mm2"))
                  (i.e., std.mm2 is loaded into the initial space
                  before the rewrite loop starts)
```

Core and Full profile implementations MUST auto-load `std.mm2`. The
file SHOULD be located adjacent to the runner binary, in a
spec-defined `lib/` directory, or in an implementation-defined
location; v0.1.0 does not normatively specify the path resolution.

### STD-LOAD-AUX [N]

```
                  impl declares profile P = Kernel
                  user passes --aux-path path-to-std.mm2
                ──────────────────────────────── (STD-LOAD-AUX)
                  Σ₀ ⊇ parse_top_level(read(path-to-std.mm2))
```

In the Kernel profile, `std.mm2` is opt-in: it loads only when the
user passes it explicitly via `--aux-path`. The Kernel profile then
behaves identically to Core/Full for programs that do load `std.mm2`,
and identically to a no-stdlib environment for programs that don't.

## 13.4 Worked example [I]

A program

```mm2
(point 3 4)
(exec 0
  (, (point $x $y) (std (get ($x $y) 1 $second)))
  (, (the-y-coordinate-is $second)))
```

In a Core profile (auto-load), the initial space includes
`(std (get ($x0 $x1) 1 $x1))` (and the rest of `std.mm2`). The
rule's pattern matches both atoms with `θ = { x ↦ 3, y ↦ 4,
$second ↦ 4 }`, and inserts `(the-y-coordinate-is 4)` into the space.

In a Kernel profile without `--aux-path`, the rule's pattern fails
(no `std` atoms); the rule fires once with empty `Θ` and inserts
nothing.

## 13.5 Verification [N]

`verification/std-mm2-checksum.sh` confirms that the implementation's
shipped `std.mm2` is byte-identical to the SHA-256 in §H.1. Conformant
Core+ implementations MUST pass this check.

## 13.6 Future stdlib growth [I]

Future MM2 revisions (v0.2.0+) MAY introduce additional bundled stdlib
files. Each file:

- Gets its own appendix entry (analogous to §H.1) with provenance and
  SHA-256.
- Specifies its own auto-load policy (per profile).
- May introduce new reserved symbols, which would require a MINOR
  spec bump per §21 versioning.

v0.1.0 ships only `std.mm2`.

## 13.7 Source reference [I]

| Definition | MORK location |
|------------|---------------|
| `std.mm2` text | `MORK-main/kernel/resources/std.mm2:1-253` |
| Auto-load (current MORK) | NOT IMPLEMENTED in MORK-main; users must pass `--aux-path` |

**Note [I].** As of MORK commit `4cef6f77`, MORK does NOT auto-load
`std.mm2` for any profile — the file is opt-in via `--aux-path` even
in what would be Core/Full mode. The spec normatively requires
auto-load for Core+; this is a divergence between MORK and the spec
that v0.2.0 MAY require MORK to fix. See §E.3 surface behaviour
not yet implemented.

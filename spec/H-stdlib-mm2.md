# §H — Bundled `std.mm2` [I]

This appendix carries the verbatim text of the bundled MM2 stdlib file
`std.mm2`. The file is a pure fact database of arity-1..22
tuple-projection facts; loading it makes `(std (get <tuple> <k> $kth))`
queries available to programs.

The Core profile (§13.3) auto-loads this file; the Kernel profile
loads it only when an explicit `--aux-path std.mm2` argument is
provided.

## §H.1 Provenance [N]

| Field | Value |
|-------|-------|
| Source | `MORK-main/kernel/resources/std.mm2` |
| Commit | `4cef6f77c9712ddeef0d55ae751d249f89385e9c` |
| Bundle date | 2026-05-08 |
| Line count | 253 |
| SHA-256 | `fdeb839c3a2f91797537c892c67f532a15f210adc0710098fbaf1f88f4029481` |

The verification harness `verification/std-mm2-checksum.sh`
recomputes the SHA-256 against the MORK-main checkout and asserts
identity.

## §H.2 Conformance requirement [N]

A Core+ profile implementation MUST ship `std.mm2` byte-identical to
the source above. The auto-load behavior is specified in §13.3
(`STD-AUTOLOAD-CORE`).

A Kernel profile implementation MAY omit the file entirely; programs
that use `(std (get …))` queries become non-conformant in that
profile.

## §H.3 File contents (informative — full text reproduced) [I]

The complete `std.mm2` is 253 lines of facts of the form

```
(std (get ($x0 $x1 … $xₙ₋₁) k $xₖ))
```

for every `n ∈ {1, …, 22}` and every `k ∈ {0, …, n−1}`. The bundle
ships verbatim; conformance checking MUST validate via SHA-256 (§H.1)
rather than embedding the full text in the spec.

The structural pattern is illustrated by the first 22 lines of the
file:

```mm2
(std (get ($x0) 0 $x0))
(std (get ($x0 $x1) 0 $x0))
(std (get ($x0 $x1) 1 $x1))
(std (get ($x0 $x1 $x2) 0 $x0))
(std (get ($x0 $x1 $x2) 1 $x1))
(std (get ($x0 $x1 $x2) 2 $x2))
(std (get ($x0 $x1 $x2 $x3) 0 $x0))
(std (get ($x0 $x1 $x2 $x3) 1 $x1))
(std (get ($x0 $x1 $x2 $x3) 2 $x2))
(std (get ($x0 $x1 $x2 $x3) 3 $x3))
;; ... continues through arity 22 ...
```

The complete catalogue contains
`Σ_{n=1}^{22} n = 22·23/2 = 253` rules.

## §H.4 Future stdlib growth [I]

Future revisions of MM2 (v0.2.0+) MAY add additional bundled stdlib
files (e.g., `arith.mm2`, `lists.mm2`, `strings.mm2`) under
`MORK-main/kernel/resources/`. Each such file would be assigned its
own appendix entry analogous to §H.1, with its own SHA-256 and
auto-load policy.

v0.1.0 ships only `std.mm2`.

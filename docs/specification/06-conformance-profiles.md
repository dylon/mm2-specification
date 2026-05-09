# Conformance profiles

Informative companion to spec §0.3, §14.1, §18, §20.

## Three profiles

A conformant implementation declares EXACTLY ONE profile:

| Profile | Required spec sections | Required test suites |
|---------|------------------------|----------------------|
| **Kernel** | §01–§07, A, B, C | T01–T07 |
| **Core** | Kernel + §08, §13, §15, §17 | + T08–T11 |
| **Full** | Core + §14, §18, §19, §20 | + T12, T13 |

Profiles nest strictly: Kernel ⊂ Core ⊂ Full.

## Concurrency sub-profile (orthogonal)

Independent of the profile:

| Sub-profile | v0.1.0 | Description |
|-------------|--------|-------------|
| ST | REQUIRED | Single-threaded |
| MT-Shared | RESERVED | Concurrent threads, shared spaces, per-cycle linearization |
| MT-Snapshot | RESERVED | MT-Shared + atomically-consistent multi-pattern reads |
| MT-Partitioned | RESERVED | Per-thread spaces, no sharing |

v0.1.0 implementations declare ST; T13-concurrency is ST-trivial.

## Feature gates (orthogonal to both)

| Feature | Default | Required by | Effect |
|---------|---------|-------------|--------|
| `grounding` | on | Core, Full | Enables `(pure …)` sink and FFI registry |
| `specialize_io` | on | Full | Performance-only; F-GATE-IDENTITY enforces observable identity |
| `wasm` | off | (none) | Enables `(wasm …)` sink |
| `z3` | off | (none) | Enables `(z3 …)` sink + source |
| `periodic_merkleize` | off | (none) | Informative; no observable effect |

## Declaring a profile

An implementation that runs the conformance harness declares its
profile via `python3 verification/run-conformance.py --profile P
--features f1,f2,...`. Tests check applicability via §18.2
F-GATE-DECL: a test runs only when its `features:` list is a subset
of the implementation's declared features.

## Test → suite mapping

```
T01-lexical → §01 → Kernel
T02-syntax → §02 → Kernel
T03-byte-encoding → §04 → Kernel
T04-spaces → §05 → Kernel
T05-rewrite → §06 → Kernel
T06-scheduler → §07 → Kernel
T07-sources-sinks → §09, §10 → Kernel
T08-grounded-ffi → §15 → Core (requires `grounding`)
T09-cli → §12 → Core
T10-bridges → §16 → Core
T11-priority-idioms → §17 → Core
T12-feature-gates → §18 → Full
T13-concurrency → §14 → Full
```

## Expected failures

Each profile manifest has an `expected_failures: []` roster. v0.1.0
ships empty rosters for all three profiles.

When MORK and the spec diverge on a specific test, that test goes
into the manifest's roster with a reference to §E.3. The harness
then accepts a "fail" as `xfail` (counts toward neither pass nor
fail) AND fails fast if an `expected_failures` entry unexpectedly
passes (`xpass`).

## Implementation declaration

A v0.1.0 conformance claim looks like:

```
mm2-spec-0.1.0 / Full / ST / [grounding, specialize_io]
```

The `verify-all.sh` harness exits 0 when:
- Every required test passes (or is appropriately gated).
- Every fixture in T01–T13 is consistent with the implementation's
  declared sub-profile.
- `mechanization/` builds clean (zero Admitted, zero global Axioms).
- Cross-references resolve.
- §B catalogue is consistent with MORK source.
- `cli-shape-check.sh` snapshots match.
- `std-mm2-checksum.sh` matches §H.1.

# Concurrency sub-profiles

Informative companion to spec §14.

## v0.1.0: ST only

The single-threaded (ST) sub-profile is the only one supported in
v0.1.0. The reference implementation MORK is single-threaded; the
rewrite loop `metta_calculus` (§07) is a sequential function.

## Reserved sub-profiles (v0.2.0+)

Three multi-threaded sub-profiles are reserved as skeletons:

### MT-Shared

Multiple threads concurrently apply rules. Per-cycle linearization
(at any instant, the set of currently-firing rules has
non-overlapping template prefixes). Final-space observation must be
byte-identical to *some* sequential schedule (the implementation
chooses which).

Required substrate: PathMap's `zipper_head`,
`write_zipper_at_exclusive_path`, per-prefix locking. PathMap-master
provides these primitives today; MORK's scheduler does not yet
branch on them.

### MT-Snapshot

MT-Shared + multi-pattern reads observe a consistent snapshot
even across long-running conjunctions. Concurrent writers MUST
defer visible commits until each in-flight read snapshot completes.

### MT-Partitioned

Each thread owns one space; never shares with other threads.
Inter-thread communication via explicit channels (a primitive not
yet specified).

## Future DAS sub-profile

A Distributed Atom Space sub-profile mirroring MeTTa-spec §21.3.1
(vector clocks, eventual consistency, per-link causal consistency)
is on the v0.2.0+ roadmap; see §E.3.

## Determinism under MT

§11 D-DET-MM2 specifies byte-exact determinism unconditionally for
ST. Future MT sub-profiles MAY weaken this to "byte-identical to
some sequential schedule" (deterministic up to schedule choice).
The exact relaxation is reserved for v0.2.0.

## Why was MT not normative in v0.1.0?

- MORK's scheduler is sequential. There is no implementation against
  which to validate a normative MT specification.
- Substrate exists in PathMap-master (`zipper_head`, etc.) but the
  consumer side (MORK) hasn't lifted into MT yet.
- MeTTa-spec lifted MT-* to normative only after the corresponding
  HE primitives shipped; MM2-spec follows the same discipline.

When MORK's MT scheduler lands, MT-Shared will become normative for
Full conformance, and the harness's `run-conformance.py` will gain
per-sub-profile dispatch.

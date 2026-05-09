# §14 — Concurrency

This chapter specifies the concurrency model of MM2. **v0.1.0
normatively requires the ST (single-threaded) sub-profile.** The
MT-Shared / MT-Snapshot / MT-Partitioned sub-profiles are RESERVED
for a future spec revision; their sections in this chapter are
placeholder skeletons describing the planned shape.

## 14.1 Sub-profile taxonomy [N]

| Sub-profile | Status in v0.1.0 |
|-------------|------------------|
| ST (single-threaded) | REQUIRED by all profiles |
| MT-Shared | RESERVED |
| MT-Snapshot | RESERVED |
| MT-Partitioned | RESERVED |

Conformant v0.1.0 implementations declare the ST sub-profile. The
T13-concurrency suite contains ST-trivial fixtures (every fixture
runs single-threaded and matches its expected observation) plus
skeleton MT placeholders that all `pass` trivially under ST.

## 14.2 ST sub-profile [N]

### C-ST-LINEARIZE [N]

```
                  impl declares sub-profile ST
                ──────────────────────────────────────── (C-ST-LINEARIZE)
                  every R-EXEC-FIRE step happens at a single linearization point
                  no concurrent rule application
                  no concurrent space mutation
                  no concurrent FFI invocation
```

The rewrite loop `metta_calculus` (§07) is a sequential function:
one rule fires, all its sink effects commit, then the next rule
fires.

`mork run` is single-threaded in v0.1.0
(`MORK-main/kernel/src/main.rs` does NOT spawn worker threads for
the rewrite loop). Tokio runtime exists for neo4j ingestion only
(`MORK-main/kernel/src/space.rs:657-659, 713-715, 785-787`) and is
`current_thread`-scoped — it does not introduce parallelism into
rule application.

## 14.3 PathMap thread-safety substrate [I]

The PathMap crate provides primitives that would enable future
multi-threaded operation:

| Primitive | Use case |
|-----------|----------|
| `BytesTrieMap::zipper_head()` | Ownership-typed hub for branching multiple zippers |
| `write_zipper_at_exclusive_path(prefix)` | Open a write zipper rooted at `prefix` with exclusive write access to that sub-trie |
| `read_zipper_at_borrowed_path(prefix)` | Open a read zipper at `prefix`; multiple readers may coexist |
| Per-path-prefix locking | Coarse-grained concurrency via path partitioning |

A future MT sub-profile would use these primitives to allow:

- Multiple non-overlapping `(exec …)` rules to fire in parallel
  (each owning an exclusive write zipper at its template prefixes).
- Read-only patterns to fire concurrently with non-conflicting
  writes.

> **Source reference [I].**
> `MORK-main/kernel/src/space.rs:719-722, 1086-1090, 1337-1424,
> 1503, 1596` — uses of `zipper_head` /
> `write_zipper_at_exclusive_path`.

## 14.4 MT-Shared sub-profile (RESERVED) [N]

### C-MT-SHARED-INVARIANT (RESERVED) [N]

```
                  impl declares sub-profile MT-Shared
                ──────────────────────────────── (C-MT-SHARED-INVARIANT)  [RESERVED]
                  multiple worker threads concurrently apply rules
                  per-cycle linearization: at any instant, the set of
                  rules currently firing all have non-overlapping
                  template prefixes
                  observation: the final space is byte-identical to
                  some serial schedule
```

The MT-Shared sub-profile would extend C-ST-LINEARIZE by allowing
parallel rule firing under a non-overlapping-prefix discipline. The
canonical observation must remain byte-identical to *some* sequential
schedule (the implementation chooses which).

**Status [I].** Reserved skeleton. No reference implementation
exercises this. v0.1.0 conformance does not test MT-Shared.

## 14.5 MT-Snapshot sub-profile (RESERVED) [N]

MT-Snapshot would add: each rule's pattern matching observes a
**consistent snapshot** of the space, even across long-running
multi-pattern conjunctions. Concurrent writers MUST defer their
visible commits until each in-flight read snapshot completes.

This is a stronger guarantee than MT-Shared: under MT-Shared, a
multi-pattern rule could observe a partially-updated space; under
MT-Snapshot, it would observe an atomically-consistent one.

**Status [I].** Reserved skeleton.

## 14.6 MT-Partitioned sub-profile (RESERVED) [N]

MT-Partitioned would offer the strongest isolation: each thread
owns one space and never shares with other threads. Inter-thread
communication is via explicit channels (a primitive not yet
specified).

This is closer to actor-style concurrency than to MT-Shared's
shared-mutable-space.

**Status [I].** Reserved skeleton.

## 14.7 §14.13 primitives (RESERVED) [N]

The MeTTa-spec equivalent §21.13 introduces concurrency primitives
(barriers, mailboxes, etc.). v0.1.0 reserves §14.13 for analogous
primitives once any MT sub-profile is required by a profile. No
primitives are defined in v0.1.0.

## 14.8 Resolutions [I]

- **MT pivot timing.** **Resolved.** v0.1.0 ships §14 MT
  sub-profile sections as Reserved skeletons. Promotion to
  normative is reserved for v0.2.0+ once MORK's scheduler branches
  on sub-profile; see §E.3.
- **Determinism under MT.** **Resolved.** Future MT sub-profiles
  MAY weaken to "byte-identical to *some* sequential schedule"
  (deterministic up to schedule choice). v0.1.0 ST sub-profile
  retains §11 D-DET-MM2 byte-exact determinism unconditionally.
- **DAS analogue.** **Deferred to v0.2.0+.** A Distributed Atom
  Space sub-profile mirroring MeTTa-spec §21.3.1 is reserved; see
  §E.3.

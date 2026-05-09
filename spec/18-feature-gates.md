# §18 — Feature gates

This chapter normatively specifies the five feature gates of MM2 and
their interaction with the conformance profiles. Feature gates are
declared in the conformance manifest's `features:` block (§20.4); a
test targeting a gated feature is SKIPPED on implementations that
omit it.

## 18.1 Feature taxonomy [N]

| Feature | Default | Required by | Effect |
|---------|---------|-------------|--------|
| `grounding` | on | Core, Full | Enables `(pure …)` sink (§10.13) and `EvalScope` registry (§15) |
| `specialize_io` | on | Full | Replaces `_io` collapse with four specialized rewrite paths (§6.6) — PERFORMANCE-ONLY |
| `wasm` | off | none | Enables `(wasm …)` sink (§10.14) |
| `z3` | off | none | Enables `(z3 …)` sink (§10.15) and source (§9.5) |
| `periodic_merkleize` | off | none | Opportunistic Merkle-DAG snapshot of the space; informative |

**Internal-only features.** MORK's `kernel/Cargo.toml` declares
three features beyond the five normative gates above: `neo4j`,
`interning`, and `no_search`. These are MORK-internal /
experimental gates that do NOT affect MM2 conformance: they are not
part of the conformance manifest, they have no observable effect
on the v0.1.0 normative behaviors specified in §06–§17, and
implementations MAY ignore them. v0.2.0 MAY promote one or more to
normative status; see §E.3.

## 18.2 F-GATE-DECL [N]

```
                  impl declares profile P and features F
                  test t requires features F_t ⊆ F
                ─────────────────────────────────────────── (F-GATE-DECL)
                  t is APPLICABLE to impl
                  (otherwise SKIP)
```

A test is applicable iff every feature in its `features:` list is
present in the implementation's declared feature set.

## 18.3 F-GATE-OBSERVABLE [N]

```
                  feature F enables sink/source head h
                  test t uses h with feature F enabled
                ─────────────────────────────────────────── (F-GATE-OBSERVABLE)
                  impl MUST produce the spec'd behavior for h
```

When a feature is enabled, the corresponding sink/source heads MUST
behave per §09 / §10 / §15. When disabled, the kernel MUST signal an
error before any state change occurs (today: a hard panic; v0.2.0:
`(Error … FeatureMissing)` atom).

## 18.4 The `grounding` feature [N]

The `grounding` feature enables the `(pure …)` sink and the FFI
registry §15. With `grounding` disabled:

- Building a `(pure …)` template panics at sink dispatch time
  (`MORK-main/kernel/src/sinks.rs:1267`); no insertion occurs.
- All §B.5–§B.6 pure-fn names are unrecognized.

`grounding` is REQUIRED for Core conformance. A Kernel-profile
implementation MAY omit it; programs using `(pure …)` then become
non-conformant on a Kernel impl.

## 18.5 The `specialize_io` feature ★ [N]

`specialize_io` is **performance-only**: turning it off MUST NOT
change any observable.

### F-GATE-IDENTITY [N]

```
                  impl_A: specialize_io = on,  all other features = F
                  impl_B: specialize_io = off, all other features = F
                  P is any MM2 program
                ───────────────────────────────────────────── (F-GATE-IDENTITY)
                  observe(P, impl_A) = observe(P, impl_B)        (byte-equal)
```

`observe(P, impl)` denotes the byte-exact final space + stdout of `P`
under `impl` (§5.5).

This is enforced by `verification/feature-gate-identity.sh`, which:
1. Builds MORK twice — once with `--features specialize_io`, once
   without (default).
2. Runs every T01–T07 fixture against both builds.
3. Diffs the two output streams byte-by-byte.

A divergence indicates a bug in MORK, not in the spec.

> **Source reference [I].**
> `MORK-main/kernel/src/space.rs:1695-1710` shows the dispatch under
> both feature configurations. The collapse path lives at lines
> 1703-1709.

## 18.6 The `wasm` feature [N]

The `wasm` feature enables `(wasm <wat-program> <expr>)` sinks
(§10.14). Without `wasm`:

- Constructing a `(wasm …)` template panics at dispatch time
  (`MORK-main/kernel/src/sinks.rs:1261`).
- T07-sources-sinks tests carrying a `wasm` head are SKIPPED.

`wasm` is OPTIONAL across all profiles.

## 18.7 The `z3` feature [N]

The `z3` feature enables both `(z3 <instance> <decl>)` sinks
(§10.15) AND `(z3 <instance> <pattern>)` sources (§9.5). Without
`z3`:

- Constructing a `(z3 …)` sink or source panics at dispatch time
  (`MORK-main/kernel/src/sinks.rs:1273`,
  `MORK-main/kernel/src/sources.rs:229`).
- T07-sources-sinks tests carrying a `z3` head are SKIPPED.

The reference implementation requires the `z3` binary in `$PATH`;
absence triggers a runtime panic (`MORK-main/kernel/src/space.rs:1100`).

`z3` is OPTIONAL across all profiles.

## 18.8 The `periodic_merkleize` feature [I]

When enabled, the kernel periodically (every 10 seconds, hard-coded)
calls `btm.merkleize()` on the underlying PathMap to produce a
Merkle-DAG snapshot. This is **purely informative**: no observation
depends on it. Tests do not exercise this feature.

> **Source reference [I].**
> `MORK-main/kernel/src/space.rs:1679-1683`.

## 18.9 Conformance manifest interaction [N]

Each profile manifest (`conformance/profile-{kernel,core,full}.yaml`,
§20) carries a `features:` block listing required features:

```yaml
profile: Core
features: [grounding]
```

A test fixture's `features:` block (§20.5) lists features it needs:

```yaml
profile: Core
features: [grounding]
```

The harness's matching rule (`F-GATE-DECL`):

- Test is APPLICABLE iff `test.features ⊆ impl.declared_features`.
- Test is SKIPPED otherwise (counts neither pass nor fail).

## 18.10 Resolutions [I]

- **`periodic_merkleize` becoming observable.** **Deferred to
  v0.2.0.** v0.1.0 keeps the feature informative; a `(merkle-root)`
  sink head MAY be added in v0.2.0.
- **Adding a new feature.** **Resolved per §21.2 V-MINOR.** A new
  feature gate is a MINOR version bump.
- **Feature-set maximality.** **Normative for v0.1.0.** Exactly
  the five features defined here. Impl-defined extensions require a
  future spec revision.

# Versioning and extension

Informative companion to spec §21.

## Version policy

`mm2-spec-MAJOR.MINOR.PATCH`:

| Bump | When |
|------|------|
| `MAJOR` | Any change that could cause a previously-conforming impl to no longer conform |
| `MINOR` | Strictly additive: new sink head, new pure-fn family, new feature gate, new test suite, new profile |
| `PATCH` | Clarifications, typo fixes, notation adjustments that don't change the set of conforming impls |

## Pinned reference impl

The spec is **pinned** to a specific MORK commit. v0.1.0 is pinned
at `4cef6f77`. Breaking changes to MORK after the pinned commit do
NOT automatically change the spec.

## Extension surfaces

Implementations MAY extend MM2 along these axes WITHOUT requiring a
spec MAJOR bump (they propose to a future MINOR):

1. **New sink heads.** Register a new template-side dispatch head.
   The kernel must continue to support all §B.3 sinks; extensions
   add new ones.
2. **New source heads.** Same, for pattern-side dispatch.
3. **New pure-fn families.** Add new typed ladders (e.g., a `complex`
   family) by registering them in the FFI registry.
4. **New feature gates.** Add a new optional capability with its own
   feature-gate name. Tests target the new feature via §18.2
   F-GATE-DECL.
5. **Concurrency sub-profiles.** When MORK lifts to MT, the spec
   promotes MT-Shared (and beyond) to normative; this is a MINOR.
6. **Profile additions.** A new profile (e.g., `Embedded`,
   `RealTime`) may be added if it forms a strict subset/superset of
   existing profiles.

Extensions that BREAK existing conformance (e.g., changing the byte
encoding, removing a sink head, tightening normative behavior) are
MAJOR-only.

## How to propose an extension

1. **Write an RFC** with motivation, proposed wording, and
   conformance impact.
2. **Author a v0.x.y PATCH** if it's a clarification, MINOR if
   additive, MAJOR if breaking. Increment as appropriate in
   `README.md` changelog.
3. **Update the spec text:** chapter sections, Appendix B catalogue,
   §C error codes (if applicable), §E source map.
4. **Add conformance fixtures** under `conformance/T??/` exercising
   the new behavior.
5. **Mechanize** the change in `mechanization/` if it's a
   normative claim, OR add §E.3 entry if mechanization is deferred.
6. **Update verification scripts** if needed.
7. **Run `verify-all.sh`** to ensure backward compatibility.

## Backward compatibility within v0.x

Within the v0.x line:
- MINOR releases are strictly additive. A v0.1.x impl SHOULD pass
  all v0.1.0 tests.
- PATCH releases don't change the set of conforming impls.

When v0.x → v1.0 happens, breaking changes are permitted; the
v0-to-v1 migration guide will accompany the v1.0 release.

## Versioning of the FFI registry

Adding a new pure-fn (e.g., a `tan2_f64` variant) is a MINOR. The
§B.6 catalogue is normative-required for Core+ profiles, so each
new fn must:
- Be registered in `EvalScope::add_func` per §15.4 G-REGISTER.
- Carry an entry in §B.6.
- Have purity citation in `mechanization/PROOF_LOG.md`.
- Be tested in `conformance/T08-grounded-ffi/`.

Impl-defined extensions to the FFI registry are allowed under §18:
implementations may register additional pure-fns NOT in §B.6, but
spec-conformance only depends on the §B.6 catalogue.

## Spec / MORK lockstep (v0.2.0 plan)

In v0.2.0, MORK MAY add a `mm2-spec-version` metadata field
declaring which spec version it targets. The harness will then
verify this matches the declared profile. Today this is implicit
(MORK targets whichever spec version pins to its commit hash).

## When does MM2 freeze?

When MM2 reaches v1.0:
- The byte encoding (§04) is permanently fixed.
- The sink/source head set is permanently fixed (subject to MAJOR).
- The FFI ABI is permanently fixed.
- The std.mm2 contents are permanently fixed.
- The test corpus is permanently fixed.

v0.x is "the API is settling"; v1.0 is "the API is settled".

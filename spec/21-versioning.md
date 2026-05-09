# §21 — Versioning

The spec follows semantic versioning: `mm2-spec-MAJOR.MINOR.PATCH`.

## 21.1 V-MAJOR [N]

A `MAJOR` bump occurs when ANY change could cause a previously-
conforming implementation to no longer conform. Examples:

- Removing a sink or source head from §B (§10/§09).
- Changing the byte-encoding scheme (§04).
- Tightening a normative constraint (e.g., requiring CR to be
  whitespace, where it was previously not).
- Renaming a reserved symbol.

## 21.2 V-MINOR [N]

A `MINOR` bump occurs for strictly additive changes that DO NOT break
a previously-conforming implementation. Examples:

- Adding a new sink or source head.
- Adding a new pure-fn family.
- Adding a new feature gate.
- Adding a new test suite (`T14-…`).
- Adding a new conformance profile (e.g., `Embedded`).
- Promoting a tier-1 panic to a tier-2 `(Error …)` atom (since
  conformance previously required panic-elimination).

## 21.3 V-PATCH [N]

A `PATCH` bump occurs for clarifications that DO NOT change the set
of conforming implementations. Examples:

- Typo fixes.
- Notation adjustments.
- Adding informative examples or open-issue text.
- Strengthening an inference rule's side conditions (where the
  strengthening was implicit before).
- Updating cross-references to MORK source line numbers.
- Audit-driven divergence corrections.

## 21.4 V-PIN [N]

The spec is **pinned** to a specific MORK commit. The pinned commit
is recorded in the spec's `README.md` (§00 header). Breaking changes
to MORK after the pinned commit do NOT automatically change the spec;
spec updates require an explicit revision per §21.1–§21.3.

## 21.5 Changelog conventions [N]

The `README.md` carries a dated changelog. Each entry:

- Begins with the spec version and release date.
- States the bump class (PATCH / MINOR / MAJOR).
- Lists every section, appendix, and Coq module touched.
- Lists every conformance test added, removed, or modified.
- Cross-references any Appendix E §E.3 entries (surface behaviour
  not yet implemented).

## 21.6 Implementation declaration [N]

A conformant implementation declares both:

1. The MM2 spec version it targets (e.g., `mm2-spec-0.1.0`).
2. The profile it claims (Kernel / Core / Full).
3. The concurrency sub-profile (ST / MT-* future).
4. The feature set (subset of `[grounding, specialize_io, wasm, z3,
   periodic_merkleize]`).

Conformance is checked against the declared (version, profile,
sub-profile, features) tuple.

## 21.7 Resolutions [I]

- **Stable-API guarantee horizon.** **Normative.** Within v0.x,
  MINOR releases are additive only; PATCH releases are
  clarifications. v0.x → v1.0 MAY introduce breaking changes.
- **Spec / MORK lockstep.** **Resolved.** The spec is pinned to a
  MORK commit; MORK MAY add a `mm2-spec-version` metadata field in
  v0.2.0; see §E.3.

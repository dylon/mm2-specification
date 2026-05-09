# §20 — Conformance

This chapter specifies the conformance test suite, fixture schema,
and profile→suite mapping.

## 20.1 Test suite taxonomy [N]

| Suite | Spec chapter(s) |
|-------|-----------------|
| `T01-lexical` | §01 |
| `T02-syntax` | §02 |
| `T03-byte-encoding` | §04 |
| `T04-spaces` | §05 |
| `T05-rewrite` | §06 |
| `T06-scheduler` | §07 |
| `T07-sources-sinks` | §09, §10 |
| `T08-grounded-ffi` | §15 |
| `T09-cli` | §12 |
| `T10-bridges` | §16 |
| `T11-priority-idioms` | §17 |
| `T12-feature-gates` | §18 |
| `T13-concurrency` | §14 |

## 20.2 Profile→suite mapping [N]

| Profile | Required suites |
|---------|-----------------|
| Kernel | T01–T07 |
| Core | Kernel + T08–T11 |
| Full | Core + T12, T13 |

## 20.3 Fixture pair shape [N]

Each test is a fixture pair under `conformance/T0N-name/`:

```
NNN-test-name.mm2              # the program (input)
NNN-test-name.expected.yaml    # the expected observation
```

`NNN` is a 3-digit decimal serial within the suite, allowing up to
1000 fixtures per suite. `test-name` is a kebab-case slug.

## 20.4 Profile manifest [N]

Each profile manifest at `conformance/profile-{kernel,core,full}.yaml`
has the schema:

```yaml
profile: <Kernel | Core | Full>
notes: |
  free-form rationale
features: [<feature-name>, ...]   # required features (REQUIRED)
expected_failures: ["TXX-name/NNN-test-name", ...]  # known divergences
```

A test directory listed in a profile's required suites MUST be
present in the implementation's checkout; missing suites count as
fail.

`expected_failures` is the per-impl roster of known divergences
between MORK and the spec. For mm2-spec-0.1.0, all three rosters
start empty.

## 20.5 Fixture YAML schema [N]

```yaml
final_space: |
  ; one atom per line, in canonical lex byte order
  (atom₁)
  (atom₂)
  …
stdout: ""           # byte-exact stdout
stderr: ""           # informational; NOT compared
errors: []           # tier-2 (Error ...) atoms; v0.1.0: empty
terminates: true     # SCH-HALT-EMPTY reached
steps_used: <integer> # informational; NOT compared
profile: <Kernel | Core | Full>
sub_profile: <ST | MT-Shared | MT-Snapshot | MT-Partitioned>
features: [<required-features>]
tags: [<informative-tags>]
precision_ulp: 0     # for float-bearing tests; 0 = bit-exact
```

### T-TEST-PAIR [N]

```
                  fixture path = conformance/TXX-NAME/NNN-name.mm2
                  expected path = conformance/TXX-NAME/NNN-name.expected.yaml
                  expected.yaml is well-formed per §20.5
                ──────────────────────────────────────────── (T-TEST-PAIR)
                  test (fixture, expected) is part of suite TXX-NAME
```

### T-PROFILE-MAP [N]

```
                  profile manifest declares profile P
                  P maps to required suites S(P) per §20.2
                ─────────────────────────────────────────── (T-PROFILE-MAP)
                  every fixture in S(P) MUST exist
                  every test in S(P) MUST be applicable per §18 F-GATE-DECL
```

### T-FEATURE-GATE [N]

Per §18.2 `F-GATE-DECL`. A fixture's `features` list determines
applicability.

## 20.6 Comparison semantics [N]

The harness `verification/run-conformance.py`:

1. Run `mork run <fixture>.mm2` capturing stdout, stderr, exit code.
2. Parse `<fixture>.expected.yaml` and the produced `Σ_f`.
3. Sort the produced `Σ_f` in canonical lex byte order; sort
   `final_space` in the YAML the same way.
4. Compare `final_space`, `stdout`, `terminates`, `exit_code`-class
   per §19 `B-EQUIV`.
5. Report `pass` / `fail` / `skip`.

The `compare.py` library implements this comparison.

## 20.7 Expected failures [N]

A profile manifest's `expected_failures` roster is a list of
`TXX-NAME/NNN-name` strings. The harness:

- Treats each as a known divergence: a `fail` becomes `xfail` (counts
  toward neither pass nor fail).
- Treats a `pass` for an entry in the roster as `xpass` — a
  REGRESSION (the test was expected to fail but passed); the harness
  exits non-zero.

Maintainers update the roster when fixing or accepting divergences.

## 20.8 Resolutions [I]

- **Float precision.** **Normative for v0.1.0.** Bit-exact float
  comparison. The `precision_ulp:` field is reserved for v0.2.0;
  see §E.3.
- **stderr comparison.** **Normative for v0.1.0.** Excluded
  entirely. v0.2.0 may add a `stderr_contains: [...]` mode; see
  §E.3.
- **Sub-profile execution.** **Deferred to v0.2.0.** ST is the
  only sub-profile in v0.1.0. MT sub-profile execution requires
  the harness to learn per-sub-profile dispatch; see §E.3.

# MM2 Conformance Test Corpus

Each test is a fixture pair:

```
TXX-name/NNN-test-name.mm2          # the program (input)
TXX-name/NNN-test-name.expected.yaml # the expected observation
```

`run-conformance.py` (in `verification/`) runs each `.mm2` through
`mork run` and compares the dumped final space + side-channels against
the YAML.

## Fixture YAML schema

```yaml
final_space: |
  ; one atom per line, in canonical lex byte order
  (Line a b)
  (Transitive a b)
stdout: ""
stderr: ""
errors: []           # tier-2 (Error ...) atoms; expected to be empty until v0.2.0
terminates: true     # MUST be true unless the test is a non-termination probe
steps_used: 9        # informative; not normatively compared
profile: Kernel      # one of Kernel | Core | Full
sub_profile: ST      # one of ST | MT-Shared | MT-Snapshot | MT-Partitioned
features: []         # required features — test SKIPPED if impl lacks any
tags: []             # informative grouping
precision_ulp: 0     # for float-bearing tests; 0 = bit-exact
```

## Profile → suite map

| Profile | Required suites |
|---------|-----------------|
| Kernel | T01–T07 |
| Core | Kernel + T08–T11 |
| Full | Core + T12, T13 |

## Suite directory roles

| Directory | Spec chapter(s) |
|-----------|-----------------|
| `T01-lexical/` | §01 |
| `T02-syntax/` | §02 |
| `T03-byte-encoding/` | §04 |
| `T04-spaces/` | §05 |
| `T05-rewrite/` | §06 |
| `T06-scheduler/` | §07 |
| `T07-sources-sinks/` | §09, §10 |
| `T08-grounded-ffi/` | §15 |
| `T09-cli/` | §12 |
| `T10-bridges/` | §16 |
| `T11-priority-idioms/` | §17 |
| `T12-feature-gates/` | §18 |
| `T13-concurrency/` | §14 |

## Comparison rules

1. **Final space**: parsed line-by-line; each line MUST be a valid
   top-level S-expression. The harness sorts both expected and observed
   in canonical lex byte order before comparing — so write `final_space`
   in canonical order to match what `run-conformance.py` will produce.
2. **stdout / stderr**: byte-exact match (modulo trailing newline).
3. **terminates**: `true` ⇒ MORK exits within the step budget; `false` ⇒
   MORK still has live `(exec …)` rules at step exhaustion.
4. **errors**: empty in v0.1.0; reserved for v0.2.0 first-class
   `(Error …)` atoms (§C tier-2).
5. **profile / sub_profile / features**: feature gating is OR-of-features
   — a test runs only when the implementation declares all required
   features.

## Where do these fixtures come from?

Two sources:
1. The 9 non-empty `.mm2` files under
   `MORK-main/kernel/resources/`, mapped per §20.3 of the spec.
2. ~50 inline test programs extracted from
   `MORK-main/kernel/src/main.rs` (the `bench` and `test` subcommands).

Each fixture should carry a `# Source: <ref>` comment at the top of the
`.mm2` file pointing back to its origin.

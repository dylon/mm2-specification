# §12 — Runner

This chapter specifies the command-line interface of the MM2 runner.
The reference implementation is the `mork` binary built from
`MORK-main/kernel/`. Conformant implementations MUST accept the
command-line surface described here; output formats MUST follow
§5.5 / §19.

## 12.1 Subcommand structure [N]

```
mork <subcommand> [flags] [args...]
```

The four subcommands:

| Subcommand | Purpose | Section |
|------------|---------|---------|
| `bench` | Run hard-coded benchmarks (informative; no normative behavior) | §12.5 |
| `test` | Run internal unit-test harness (informative) | §12.6 |
| `run` | Execute a `.mm2` program file | §12.2 |
| `convert` | Format conversion between mm2/metta/json/csv/paths | §12.3 |

`bench` and `test` are informative; conformance focuses on `run` and
`convert`. The `T09-cli` test suite covers `run` argument handling and
`convert` format pairs.

## 12.2 `mork run` [N]

```
mork run <input-path>
         [--steps N]
         [--instrumentation N]
         [--timing]
         [--aux-path PATH]...
         [output-path]
```

### CLI-RUN [N]

```
                  input-path is a readable file
                  steps_budget := --steps argument (default 1_000_000_000_000_000)
                ──────────────────────────────────────────────── (CLI-RUN)
                  Σ₀ := parse_top_level(read(input-path))
                  for each --aux-path P in command-line order:
                      Σ₀ := Σ₀ ∪ parse_top_level(read(P))
                  if profile is Core or Full and std.mm2 is auto-loaded (§13.3):
                      Σ₀ := Σ₀ ∪ parse_top_level(read("std.mm2"))
                  (Σ_f, done) := metta_calculus(Σ₀, steps_budget)
                  if output-path provided:
                      write Dump(Σ_f) to output-path
                  else:
                      write Dump(Σ_f) to stdout
```

### 12.2.1 Input-path argument [N]

Required. A path to a `.mm2` source file. The file MUST be UTF-8 (or
byte-clean; per §1.1 MM2 is byte-oriented). The reference
implementation memory-maps the file (`mmap`); conformant
implementations MAY read it ordinarily.

### 12.2.2 Output-path argument [N]

Optional. If provided, the final-space dump is written to this path
(creating or truncating). If omitted, the dump goes to stdout.

### 12.2.3 `--steps N` [N]

Sets the step budget (§7.4 `SCH-STEPCAP`). `N` is a decimal integer.
Default: `1_000_000_000_000_000` (effectively unbounded).

### 12.2.4 `--timing` [N]

When set, the scheduler emits timing atoms after each rule firing
per §7.7 `SCH-TIMING`.

### 12.2.5 `--instrumentation N` [N]

A free integer parameter passed to MORK's instrumentation hooks. The
spec normatively requires that `N = 0` means "no instrumentation"
and produces no observable side effects beyond the base rewrite. Any
nonzero value is implementation-defined in v0.1.0; v0.2.0 may
formalize specific values.

### 12.2.6 `--aux-path PATH` [N]

Additional `.mm2` (or supported-format) files to merge into `Σ₀`
before the rewrite loop starts. May appear multiple times. Files are
merged in command-line order. Duplicate atoms are silently
de-duplicated (§5.2 `SP-NOOP-DUP`).

### CLI-AUX-LOAD [N]

```
                  --aux-path P appears in argv
                ───────────────────────────────────────── (CLI-AUX-LOAD)
                  Σ₀ ▷ Insert each top-level S-expression of read(P)
```

## 12.3 `mork convert` [N]

```
mork convert <input-format> <output-format> <pattern> <template>
             [-i N]
             <input-path>
             [output-path]
```

### CLI-CONV [N]

```
                  input-format ∈ supported_formats
                  output-format ∈ supported_formats
                  pattern, template are MM2 expressions
                ────────────────────────────────────── (CLI-CONV)
                  Σ_in := parse_input_format(input-format, read(input-path))
                  Σ_filtered := { (θ · template) : θ ∈ MatchSpace(Σ_in, pattern) }
                  emit_output_format(output-format, Σ_filtered, output-path or stdout)
```

`convert` performs a **single transformation**: it reads the input
file in `<input-format>`, matches each atom against `<pattern>`,
applies bindings to `<template>`, and writes the resulting atoms in
`<output-format>`. There is no `(exec …)` rewriting in `convert` —
only one match-and-substitute pass.

### 12.3.1 Supported formats [N]

| Format | Read | Write | Section |
|--------|------|-------|---------|
| `metta` | yes | yes | (informative — MeTTa S-expression syntax) |
| `mm2` | yes | yes | §02 |
| `json` | yes | yes | §16 |
| `csv` | yes (TODO; not yet wired in v0.1.0 of MORK) | no | §16.5 |
| `paths` | yes | yes | (informative — direct PathMap byte stream) |
| `upath` | no | yes | (informative — un-prefixed paths) |
| `act` | no | yes | (informative — Arena Compact Tree binary) |

The MORK reference implementation supports the format pairs:

- `metta → {metta, act, paths}`
- `paths → {metta, act, paths}`
- `json → {metta, act, paths, upaths}`

CSV in/out is reserved (the `Format::CSV` enum exists but is not yet
wired into the dispatch — see `MORK-main/kernel/src/main.rs:5710-5711,
5918-6003`). Conformant implementations MAY refuse format pairs not
yet wired.

## 12.4 `--aux-path` parameter handling [N]

`--aux-path` can be specified zero or more times. The spec requires
that:

1. Files are loaded in **command-line order**.
2. Each file's top-level S-expressions are inserted into `Σ₀` per
   §05 `SP-INSERT`.
3. If an `--aux-path` file is itself an `.mm2` file containing
   `(exec …)` rules, those rules participate in the rewrite loop on
   equal footing with rules from the main input.

There is NO separate "library mode" or "import-and-don't-run"
distinction; an `--aux-path` file is functionally equivalent to
prepending its contents to the main input.

## 12.5 `mork bench` (informative) [I]

`mork bench [only]` runs internal benchmark fixtures. The optional
`only` argument selects: `default`, `all`, `sinks`, or specific names
(`taxi_lts`, `counter_machine`, `transitive`, `clique`,
`finite_domain`, `process_calculus`, `tile_puzzle_states`,
`exponential`, `exponential_fringe`, `odd_even_sort`, `logic_query`,
`logic_query_act`, `flybase`).

This subcommand exists for performance-regression tracking and is
informative for conformance.

> **Source reference [I].**
> `MORK-main/kernel/src/main.rs:5767-5794`.

## 12.6 `mork test` (informative) [I]

`mork test` runs an internal unit-test harness. The exact behavior is
implementation-defined; conformance does not depend on this
subcommand.

> **Source reference [I].**
> `MORK-main/kernel/src/main.rs:5795-5877`.

## 12.7 Exit codes [N]

| Code | Meaning |
|------|---------|
| 0 | Successful run (loop terminated normally; output written) |
| ≠ 0 | Any panic — see §C tier-1 |

A future spec revision (v0.2.0) MAY introduce structured exit codes
(e.g., `1` = parse error, `2` = sink panic).

## 12.8 stdout / stderr [N]

### CLI-OUT-DEFAULT [N]

```
                  no output-path argument
                ───────────────────────────────────────── (CLI-OUT-DEFAULT)
                  emit Dump(Σ_f) to stdout
```

`stderr` carries `env_logger` output (controllable via `RUST_LOG`)
and Rust panic messages. Tests MUST NOT depend on stderr content
(§19.4).

## 12.9 Resolutions [I]

- **CSV input wiring.** **MORK gap, tracked in §E.3.** v0.1.0
  normatively specifies CSV input (§16.6); MORK landing is reserved
  for v0.2.0.
- **`--instrumentation` semantics.** **Normative for v0.1.0.**
  `N=0` means no instrumentation; `N>0` is implementation-defined.
  v0.2.0 may formalize specific values; see §E.3.
- **`mork repl`.** **Deferred to v0.2.0.** No interactive REPL
  exists in MORK-main; spec is silent on REPL syntax. See §E.3.
- **Path resolution.** **Implementation-defined.** Relative paths
  resolve against the current working directory. XDG-style search
  paths (`~/.mm2/aux/std.mm2`) reserved for v0.2.0; see §E.3.

# MM2 Mechanization

Coq/Rocq mechanization of the normative chapters of `mm2-spec`. Logical
name `MM2`; builds via `coq_makefile -f _CoqProject -o Makefile.coq`.

## Module manifest

| Module | Spec § | Highlights | Axioms |
|--------|--------|-----------|--------|
| `Atoms.v` | §03 | `Inductive atom`; `arity_bounded` | none |
| `ByteEnc.v` | §04 | `Inductive tag`; `item_byte`/`byte_item`; `byte_item_inverse` | none |
| `Spaces.v` | §05 | `space := list atom`; `add`/`remove`/`mem`; `add_idempotent` | `pathmap_correctness` |
| `Matching.v` | §08 | `Inductive match_atom`; multi-pattern composition; decidability | none |
| `Sources.v` | §09 | `Inductive source_step` | `z3_source_oracle` (gated) |
| `Sinks.v` | §10 | `Inductive sink_eff`; reduction-sink commutativity | none |
| `Rewrite.v` | §06 | `Inductive exec_step`; four constructors | none |
| `Scheduler.v` | §07 | `step` partial fn; `multi_step`; `trie_lex_order_total` | `trie_lex_stability` |
| `Determinism.v` | §11 | `det_mm2` | inherits |
| `Grounded.v` | §15 | `Parameter ffi_step` (opaque) | `ffi.<name>` per FFI fn |
| `Conformance.v` | §20 | `profile_kernel_satisfies` skeleton | inherits |
| `Examples/Transitive.v` | §06 | mechanized `transitive.mm2` run | inherits |
| `Examples/Peano.v` | §17 | Peano-priority addition | inherits |

## Targets

- `make` — build everything (delegates to `Makefile.coq`).
- `make check-no-admit` — fails if any `.v` has `Admitted.`.
- `make check-axiom-budget` — fails if axiom count > 8.
- `make clean` — remove all `.vo*`/`.glob`/`.aux` plus `Makefile.coq*`.

## Resource limits

When rebuilding under load, prefer:

```
systemd-run --user --scope -p MemoryMax=96G -p CPUQuota=1800% \
    -p IOWeight=30 -p TasksMax=200 make -j1
```

Use `-j1` for memory-intensive modular proofs.

## Axiom-cite ledger

See `PROOF_LOG.md` — every `Axiom` carries a `(* AXIOM-CITE: <ref> *)`
comment with file:line into the cited source (PathMap, Z3, FFI registry).

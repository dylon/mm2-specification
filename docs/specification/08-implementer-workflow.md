# Implementer workflow

Informative companion: how to build a conformant MM2 implementation.

## Step 1: Pick a profile

- **Kernel.** Cheapest entry: 7 chapters + 3 appendices. T01–T07
  test suites. No FFI, no `(pure …)`. Suitable for educational or
  embedded use.
- **Core.** Adds matching, stdlib, FFI registry. T08–T11. Full
  pure-fn ladder must be implementable.
- **Full.** Adds concurrency reservation, feature gates, bisim
  reporting. T12–T13. v0.1.0 only requires ST sub-profile.

## Step 2: Read the spec in this order

1. `spec/00-preamble.md` — profiles, voice, per-op template.
2. `spec/01-lexical.md` → `02-syntax.md` → `03-atoms.md` →
   `04-byte-encoding.md` → `A-bnf-grammar.md`. Build a parser.
3. `spec/05-spaces.md` → `06-rewrite-semantics.md` →
   `07-scheduler.md` → `08-matching.md` → `11-determinism.md`.
   Build a kernel.
4. `spec/09-sources.md` → `10-sinks.md` → `B-reserved-symbols.md`.
   Implement the sink/source dispatch.
5. (Core+) `spec/15-grounded-extensions.md` → `B-reserved-symbols.md`
   §B.5–§B.6. Implement the FFI registry.
6. `spec/19-bisimilarity.md` → `20-conformance.md`. Run the
   harness.

## Step 3: Build incrementally

Suggested phases:

**Phase 1: Parser.**
- Implement `isWhitespace`, comment lexer, symbol lexer, variable
  interner.
- Run `verification/byte-encoding-roundtrip.sh` to validate
  parser+serializer round-trip.

**Phase 2: Kernel.**
- Implement `Space::add`, `remove`, `mem`, `dump`.
- Implement `(exec ℓ π̂ τ̂)` recognition and four (pat, tpl)
  combinations.
- Implement trie-prefix lex-order scheduler.
- Run `verification/run-conformance.py --profile Kernel`.

**Phase 3: Sources/sinks.**
- Implement all 5 source heads from §09.
- Implement all 13 sink heads from §10 (skip wasm/z3 if features
  off).
- Run T07 tests.

**Phase 4: FFI.**
- Implement EvalScope and the FFI ABI from §15.
- Register all §B.5 helpers and §B.6 ladders.
- Run T08 tests.

**Phase 5: Bridges + CLI.**
- Implement JSON/CSV transcriber per §16.
- Implement `mork run / convert / bench / test` CLI per §12.
- Run T09–T11 tests.

**Phase 6: Feature gates + bisim.**
- Implement feature-flag declaration; `specialize_io` identity.
- Run T12–T13 tests.

## Step 4: Run the harness

```sh
PATH="$YOUR_BIN_DIR:$PATH" verification/verify-all.sh
```

Expected exit 0 with summary `12+ pass / 0 fail / 0 skip` (or
expected skips for features your impl doesn't declare).

## Step 5: Submit a conformance claim

Update `conformance/profile-{kernel,core,full}.yaml` with:
- Your impl's name and version (in `notes:`).
- The features you support.
- The `expected_failures: []` roster (any tests you can't pass).

For each entry in `expected_failures:`, file a §E.3 entry describing
the divergence.

## Common pitfalls

- **CR/LF.** §1.2 excludes CR from whitespace. Files saved with CRLF
  produce surprise tokens. Fixtures use LF only.
- **Lex byte order.** §5.3 / §11.2. Two atoms with different-length
  symbol prefixes order by SymbolSize byte (shorter precedes), NOT
  by displayed string.
- **Variable interner per top-level.** §02.4. Each top-level
  expression gets a fresh interner; bare `$` interns under empty key.
- **Rule consumption.** §06.5 R-RULE-CONSUME. A fired rule is
  removed BEFORE its templates execute. Rules that wish to fire
  again MUST re-emit themselves.
- **Locus opaqueness.** §07.2. `<loc>` is bytes for the scheduler;
  programs may shape it however (Peano counters, MACRO_EXPAND, etc.;
  see §17), but the kernel sees only bytes.
- **Sink errors are silent (v0.1.0).** §C.1, §C.2. Tier-1 panics or
  log-drops; v0.2.0 reserves first-class error atoms.

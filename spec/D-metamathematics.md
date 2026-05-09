# §D — Metamathematics [I]

This appendix is informative. It states the metamathematical
properties that MM2 satisfies, with proofs sketched here and
mechanized in `mechanization/`.

## §D.1 D-DET-MM2 — byte-exact determinism [I]

**Statement.** For every MM2 program `P`, every initial space `Σ₀`,
every step budget `B`, and every feature set `F`:

```
   metta_calculus(P, Σ₀, B, F)  is a function
```

That is, the multi-step rewrite relation is **functional**: a unique
final space and step count is produced.

**Mechanization.** `mechanization/Determinism.v` theorem `det_mm2`.
Depends on `Scheduler.v` lemmas `byte_lex_total` and
`byte_lex_irrefl` (Qed-closed; no axioms). v0.1.0 mechanizes the
rule-consumption fragment of `det_mm2` (the trivial `exec_step`
constructor); the full byte-exact determinism over the four (p, t)
`R-EXEC-FIRE` constructors is reserved for v0.2.0 (see
`mechanization/PROOF_LOG.md` v0.2.0 plan).

**Proof sketch.** §11.1.

## §D.2 D-LEX-STABLE — total lex byte order [I]

**Statement.** The lex byte order over encoded atoms is a TOTAL order:
for any two distinct encoded atoms `B₁ ≠ B₂`, either `B₁ < B₂` or
`B₂ < B₁` holds (and these are mutually exclusive).

**Mechanization.** `mechanization/Scheduler.v` lemma
`byte_lex_total` (paired with `byte_lex_irrefl`); both Qed-closed.

## §D.3 D-PARSE-INVERSE — parse / encode round-trip [I]

**Statement.** For every atom `a` representable in MM2:

```
   decode(encode(a)) = a            (byte-equal)
```

And for every byte sequence `B` that is a valid MM2 encoding:

```
   encode(decode(B)) = B
```

**Mechanization.** `mechanization/ByteEnc.v` theorem
`byte_item_inverse` proves the round-trip at the **single-tag**
level (one item-tag byte at a time, on the well-formed tag domain
`tag_wf`). The atom-level extension via structural induction on
`atom` (decode(encode(a)) = a for whole Sym/Var/Expr atoms,
including payload bytes and child sequences) is sketched in this
appendix but reserved for v0.2.0 mechanization. See
`mechanization/PROOF_LOG.md` v0.2.0 plan.

**Proof sketch.** Each tag's encoder/decoder pair is locally
inverse; structural induction on atom shape extends this to whole
expressions.

## §D.4 D-MATCH-CORRECT — match correctness [I]

**Statement.** If `a ≈ b ⊣ θ` (per §08), then:

```
   θ · a  ≡α  θ · b              (α-equivalent after substitution)
```

**Mechanization.** Deferred to v0.2.0. v0.1.0 mechanizes the
`match_atom` inductive judgment in `mechanization/Matching.v` but
does not prove `match_apply_consistent`. See
`mechanization/PROOF_LOG.md` v0.2.0 plan.

## §D.5 D-MATCH-COMPLETE — match completeness [I]

**Statement.** If `θ · a ≡α θ · b` for some idempotent `θ`, then
there exists `θ'` with `θ' ≤ θ` (`dom θ' ⊆ dom θ`) such that
`a ≈ b ⊣ θ'`.

**Mechanization.** Deferred to v0.2.0. v0.1.0 mechanizes the
`match_atom` inductive judgment in `mechanization/Matching.v` but
does not prove `match_complete`. See `mechanization/PROOF_LOG.md`
v0.2.0 plan.

## §D.6 D-RULE-CONSUME — rule consumption invariant [I]

**Statement.** Let `e` be a rule (per §06.1). After firing `e`:

```
   e ∉ Σ' = (Σ ∖ {e}) ▷ effects(e)
```

provided `e` is not re-emitted in any of `e`'s template effects.

**Mechanization.** `mechanization/Rewrite.v` theorem
`rule_consumed`.

## §D.7 D-NO-CONFLUENCE — non-confluence example [I]

**Statement.** MM2 is not confluent. There exist two rule sets
`R₁, R₂` and an initial space `Σ₀` such that the final spaces
under `R₁ ∪ Σ₀` and `R₂ ∪ Σ₀` differ in a way that depends on
locus assignment.

**Discussion.** §11.3 worked example. v0.1.0 does not mechanize this
property.

## §D.8 D-LOCAL-FIXPOINT — single-rule fixpoint [I]

**Statement.** A rule `e` whose pattern's bindings, when applied to
its template, produce only atoms that ALREADY exist in the space
(i.e., no `Σ`-changing effects), fires exactly ONCE then is consumed.

**Mechanization.** Implicit in `Rewrite.v` (no separate theorem;
follows from `rule_consumed`).

## §D.9 D-FFI-PURE — FFI purity [I]

**Statement.** Every grounded function `f` registered with
`FuncType::Pure` (§15.4) is a pure function of its byte input:

```
   f(B₁) = f(B₂)  whenever  B₁ = B₂           (functional)
   no side effect on Σ, on the host, or on any other state
```

**Caveat.** Macro-typed functions (`FuncType::Macro`) MAY return
expressions that the kernel re-evaluates; these are not pure in the
strict sense but are confluent up to fixpoint.

**Mechanization.** Treated as an axiom per FFI fn in
`Grounded.v`; not separately proven in v0.1.0.

## §D.10 D-FEATURE-IDENTITY — feature observability [I]

**Statement.** Two builds of MM2 differing only in the
`specialize_io` feature produce byte-identical observations on every
program.

**Mechanization.** Not mechanized in v0.1.0; see §18.5
`F-GATE-IDENTITY`. Verified empirically by
`verification/feature-gate-identity.sh`.

## §D.11 Open metamathematical questions [I]

- **Termination decidability.** Whether MM2 program termination is
  decidable for restricted rule shapes (e.g., rules whose templates
  produce only smaller-locus rules) is an open theoretical question.
- **Confluence under deterministic scheduling.** Even though MM2 is
  not confluent in the rewriting sense (§D.7), the deterministic
  scheduler enforces a single canonical reduction; whether this is
  "confluence by stipulation" is a definitional question.
- **Bisimulation up to observation.** §19's byte-exact bisimulation
  is stronger than necessary for many use cases. A weaker
  bisimulation up to observation classes (e.g., set-equality of
  final space modulo timing atoms) would be useful for some
  conformance fixtures; v0.1.0 does not pursue this.

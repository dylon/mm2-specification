Atoms.vo Atoms.glob Atoms.v.beautified Atoms.required_vo: Atoms.v /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Atoms.vos Atoms.vok Atoms.required_vos: Atoms.v /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
ByteEnc.vo ByteEnc.glob ByteEnc.v.beautified ByteEnc.required_vo: ByteEnc.v /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
ByteEnc.vos ByteEnc.vok ByteEnc.required_vos: ByteEnc.v /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Spaces.vo Spaces.glob Spaces.v.beautified Spaces.required_vo: Spaces.v Atoms.vo /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Spaces.vos Spaces.vok Spaces.required_vos: Spaces.v Atoms.vos /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Matching.vo Matching.glob Matching.v.beautified Matching.required_vo: Matching.v Atoms.vo /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Matching.vos Matching.vok Matching.required_vos: Matching.v Atoms.vos /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Sources.vo Sources.glob Sources.v.beautified Sources.required_vo: Sources.v Atoms.vo Matching.vo Spaces.vo /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Sources.vos Sources.vok Sources.required_vos: Sources.v Atoms.vos Matching.vos Spaces.vos /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Sinks.vo Sinks.glob Sinks.v.beautified Sinks.required_vo: Sinks.v Atoms.vo Matching.vo Spaces.vo /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Sinks.vos Sinks.vok Sinks.required_vos: Sinks.v Atoms.vos Matching.vos Spaces.vos /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Rewrite.vo Rewrite.glob Rewrite.v.beautified Rewrite.required_vo: Rewrite.v Atoms.vo Matching.vo Sinks.vo Sources.vo Spaces.vo /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Rewrite.vos Rewrite.vok Rewrite.required_vos: Rewrite.v Atoms.vos Matching.vos Sinks.vos Sources.vos Spaces.vos /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Scheduler.vo Scheduler.glob Scheduler.v.beautified Scheduler.required_vo: Scheduler.v Atoms.vo Rewrite.vo Spaces.vo /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Scheduler.vos Scheduler.vok Scheduler.required_vos: Scheduler.v Atoms.vos Rewrite.vos Spaces.vos /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Determinism.vo Determinism.glob Determinism.v.beautified Determinism.required_vo: Determinism.v Atoms.vo Rewrite.vo Scheduler.vo Spaces.vo /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Determinism.vos Determinism.vok Determinism.required_vos: Determinism.v Atoms.vos Rewrite.vos Scheduler.vos Spaces.vos /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Grounded.vo Grounded.glob Grounded.v.beautified Grounded.required_vo: Grounded.v Atoms.vo /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Grounded.vos Grounded.vok Grounded.required_vos: Grounded.v Atoms.vos /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Conformance.vo Conformance.glob Conformance.v.beautified Conformance.required_vo: Conformance.v Atoms.vo ByteEnc.vo Determinism.vo Matching.vo Rewrite.vo Scheduler.vo Spaces.vo /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Conformance.vos Conformance.vok Conformance.required_vos: Conformance.v Atoms.vos ByteEnc.vos Determinism.vos Matching.vos Rewrite.vos Scheduler.vos Spaces.vos /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Examples/Transitive.vo Examples/Transitive.glob Examples/Transitive.v.beautified Examples/Transitive.required_vo: Examples/Transitive.v Atoms.vo Rewrite.vo Scheduler.vo Spaces.vo /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Examples/Transitive.vos Examples/Transitive.vok Examples/Transitive.required_vos: Examples/Transitive.v Atoms.vos Rewrite.vos Scheduler.vos Spaces.vos /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Examples/Peano.vo Examples/Peano.glob Examples/Peano.v.beautified Examples/Peano.required_vo: Examples/Peano.v Atoms.vo Rewrite.vo Scheduler.vo Spaces.vo /home/dylon/.opam/default/lib/rocq-runtime/rocqworker
Examples/Peano.vos Examples/Peano.vok Examples/Peano.required_vos: Examples/Peano.v Atoms.vos Rewrite.vos Scheduler.vos Spaces.vos /home/dylon/.opam/default/lib/rocq-runtime/rocqworker

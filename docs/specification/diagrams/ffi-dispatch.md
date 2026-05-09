# FFI dispatch flow

Sequence of operations when a `(pure ctx slot e)` template fires.

```
                       ┌─────────────────────┐
                       │  template          │
                       │  (pure ctx slot e) │
                       │  fires per binding θ│
                       └──────────┬──────────┘
                                  │ SNK-PURE per §10.13
                                  ▼
                       ┌─────────────────────┐
                       │  Compute            │
                       │   bound_e := θ · e │
                       │  Extract head:      │
                       │   bound_e =         │
                       │     (Sym(name)      │
                       │      arg₁ … argₙ)   │
                       └──────────┬──────────┘
                                  │ G-DISPATCH-HEAD
                                  ▼
                       ┌─────────────────────┐
                       │  Look up name in    │
                       │  EvalScope:         │
                       │    fn ← scope[name] │
                       └──────┬──────┬───────┘
                              │      │
                  found?─────┘      └────missing
                    │                       │
                    ▼                       ▼
          ┌─────────────────┐    ┌──────────────────┐
          │ Construct       │    │ Tier-1 panic     │
          │  ExprSource     │    │ (v0.2.0 reserves  │
          │  over args.     │    │  tier-2 error    │
          │ Construct empty │    │  atom)           │
          │  ExprSink.      │    └──────────────────┘
          │ Invoke fn(src,  │
          │  sink).         │
          └──────────┬──────┘
                     │ G-INVOKE per §15.1
                     ▼
          ┌─────────────────┐
          │  Result?        │
          └──┬──────────┬───┘
             │          │
        Ok(()) ───┐    └─── Err(EvalError)
                  │              │
                  ▼              ▼ G-ERROR per §15.3
       ┌─────────────────┐    ┌──────────────────┐
       │ Drain sink →    │    │ Skip this θ;     │
       │  output bytes.  │    │ continue with    │
       │ Substitute into │    │  next binding.   │
       │  ctx[slot ↦ out]│    └──────────────────┘
       │ Insert into Σ.  │
       └─────────────────┘
```

References: §10.13 SNK-PURE, §15.1 G-INVOKE, §15.3 G-ERROR, §15.6
G-DISPATCH-HEAD, §B.5 / §B.6 reserved pure-fn names.

The FFI ABI (extern "C" fn) is normative per §15.1 and is the
canonical interop contract for third-party grounded extensions.

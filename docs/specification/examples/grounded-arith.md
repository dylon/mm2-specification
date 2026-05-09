# Worked example: grounded arithmetic via `(pure …)` sink

Walk-through of the FFI invocation pattern using
`conformance/T08-grounded-ffi/201-sink-pure-basic.mm2` as the
template.

## Source

```mm2
(A 0 123)
(A 1 racecar)
(A 2 "nipson anomemata me monan opsin")

(exec 0 (, (A $i $s))
        (O (pure (B $i $rs) $rs (reverse_symbol $s))))
```

## What happens

§06 R-EXEC-FIRE with `t = "O"` (template functor) routes templates
through sink dispatch.

§10.13 SNK-PURE: the `(pure ctx slot e)` template invokes a
grounded function. Here:
- `ctx = (B $i $rs)` — the wrapping expression.
- `slot = $rs` — the variable to bind to the FFI result.
- `e = (reverse_symbol $s)` — the FFI call.

§15.6 G-DISPATCH-HEAD: `e`'s head Symbol `reverse_symbol` looks up
in EvalScope, returning the FFI fn `reverse_symbol` from
`MORK-main/kernel/src/pure.rs:770-780`.

For each θ ∈ Θ matching the pattern `(, (A $i $s))`:
- θ · `(reverse_symbol $s)` = `(reverse_symbol <bound-symbol>)`.
- FFI invocation produces the reversed byte payload.
- Result `r` is substituted into `slot = $rs` of `ctx`.
- The result expression `(B θ($i) <reversed>)` is inserted.

## Per-binding execution

For (A 0 123):
- `$i ↦ 0`, `$s ↦ 123` (Symbol `123`, payload bytes `0x31 0x32 0x33`).
- `reverse_symbol` payload-reverses → bytes `0x33 0x32 0x31` → Symbol `321`.
- Insert `(B 0 321)`.

For (A 1 racecar):
- `$s ↦ racecar` (palindrome). Reversed = `racecar`.
- Insert `(B 1 racecar)`.

For (A 2 "nipson anomemata me monan opsin"):
- (Greek palindrome.) Reversed = `"nispo nanom em atamemona nospin"`.
- Insert `(B 2 "nispo nanom em atamemona nospin")`.

## Final space

```
(A 0 123)
(A 1 racecar)
(A 2 "nipson anomemata me monan opsin")
(B 0 321)
(B 1 racecar)
(B 2 "nispo nanom em atamemona nospin")
```

Verifies §06 R-TPL-CO (template functor `O`), §10.13 SNK-PURE, §15
G-INVOKE / G-DISPATCH-HEAD, §B.5 `reverse_symbol` registration.

## Note on quoted symbols

The third atom's payload includes literal quote bytes (`"nipson...
opsin"` is a Symbol whose payload INCLUDES the surrounding `"`
bytes per §1.5.2). The reverse operation reverses the entire byte
sequence including the quotes, but since the quote characters
appear at both ends of the payload, the reversed payload still
ends with them.

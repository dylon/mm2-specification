(** * MM2.ByteEnc — Byte encoding (mm2-spec §04)

    Mechanizes the 1-byte item-tag scheme: NewVar / SymbolSize(k) /
    VarRef(i) / Arity(n), and proves [byte_item ∘ item_byte = id] on
    the well-formed domain. Companion to spec/04-byte-encoding.md.

    All proofs are Qed-closed. No Admitted. No Axioms. *)

From Coq Require Import Arith.
From Coq Require Import Bool.
From Coq Require Import NArith.
From Coq Require Import Lia.

(** ** Tag enumeration. *)

Inductive tag : Type :=
| TNewVar    : tag
| TVarRef    : nat -> tag        (** index in [0..63] *)
| TSymbolSize: nat -> tag        (** size  in [1..63] *)
| TArity     : nat -> tag.       (** arity in [0..63] *)

Definition tag_param (t : tag) : nat :=
  match t with
  | TNewVar => 0
  | TVarRef i => i
  | TSymbolSize k => k
  | TArity n => n
  end.

(** ** Well-formed tag. *)

Definition tag_wf (t : tag) : Prop :=
  match t with
  | TNewVar => True
  | TVarRef i => i <= 63
  | TSymbolSize k => 1 <= k /\ k <= 63
  | TArity n => n <= 63
  end.

(** ** Encoding.

    The bit layout is:
      - bits[7:6] = `00` and value in [0,63] → Arity(n)
      - bits[7:6] = `01` (value [64,127]) → RESERVED
      - bits[7:6] = `10` (value [128,191]) → VarRef(i = b - 128)
      - bit byte = `0xC0` exactly → NewVar
      - bits[7:6] = `11` and low6 > 0 (value [193,255]) → SymbolSize(k = b - 192)

    We use arithmetic addition instead of bitwise OR; the two are
    equivalent for our value ranges because the high-bit constants
    (0x80, 0xC0) and the low-6-bit values do not overlap. This
    presentation lets [lia] discharge the round-trip proof. *)

Definition item_byte (t : tag) : N :=
  match t with
  | TNewVar => 192%N                              (* 0xC0 *)
  | TSymbolSize k => (192 + N.of_nat k)%N         (* k ∈ [1,63] *)
  | TVarRef i => (128 + N.of_nat i)%N             (* i ∈ [0,63] *)
  | TArity n => N.of_nat n                        (* n ∈ [0,63] *)
  end.

(** ** Decoding. Returns [Some t] when the byte is valid; [None] for
    the reserved class [64..127]. *)

Definition byte_item (b : N) : option tag :=
  if (b =? 192)%N then Some TNewVar
  else if (192 <? b)%N then
    Some (TSymbolSize (N.to_nat (b - 192)))
  else if (128 <=? b)%N then
    if (b <? 192)%N then
      Some (TVarRef (N.to_nat (b - 128)))
    else
      Some TNewVar  (* unreachable since b =? 192 was handled *)
  else if (b <? 64)%N then
    Some (TArity (N.to_nat b))
  else
    None.  (* reserved class [64, 128) *)

(** ** B-ROUNDTRIP: round-trip on well-formed tags. *)

Lemma byte_item_inverse :
  forall t, tag_wf t -> byte_item (item_byte t) = Some t.
Proof.
  intros t Hwf. destruct t as [|i|k|n].
  - (* TNewVar *)
    simpl. unfold byte_item.
    rewrite N.eqb_refl. reflexivity.
  - (* TVarRef i, with i <= 63 *)
    simpl in Hwf.
    unfold item_byte, byte_item.
    assert (Hi : (N.of_nat i < 64)%N) by lia.
    assert (Hb : ((128 + N.of_nat i) =? 192)%N = false) by (apply N.eqb_neq; lia).
    rewrite Hb.
    assert (Hb2 : (192 <? 128 + N.of_nat i)%N = false) by (apply N.ltb_ge; lia).
    rewrite Hb2.
    assert (Hb3 : (128 <=? 128 + N.of_nat i)%N = true) by (apply N.leb_le; lia).
    rewrite Hb3.
    assert (Hb4 : (128 + N.of_nat i <? 192)%N = true) by (apply N.ltb_lt; lia).
    rewrite Hb4.
    f_equal. f_equal.
    rewrite <- (Nnat.Nat2N.id i) at 2.
    f_equal. lia.
  - (* TSymbolSize k, with 1 <= k <= 63 *)
    simpl in Hwf. destruct Hwf as [Hk1 Hk2].
    unfold item_byte, byte_item.
    assert (Hk : (1 <= N.of_nat k)%N) by lia.
    assert (Hk' : (N.of_nat k <= 63)%N) by lia.
    assert (Hb : ((192 + N.of_nat k) =? 192)%N = false) by (apply N.eqb_neq; lia).
    rewrite Hb.
    assert (Hb2 : (192 <? 192 + N.of_nat k)%N = true) by (apply N.ltb_lt; lia).
    rewrite Hb2.
    f_equal. f_equal.
    rewrite <- (Nnat.Nat2N.id k) at 2.
    f_equal. lia.
  - (* TArity n, with n <= 63 *)
    simpl in Hwf.
    unfold item_byte, byte_item.
    assert (Hn : (N.of_nat n < 64)%N) by lia.
    assert (Hb : (N.of_nat n =? 192)%N = false) by (apply N.eqb_neq; lia).
    rewrite Hb.
    assert (Hb2 : (192 <? N.of_nat n)%N = false) by (apply N.ltb_ge; lia).
    rewrite Hb2.
    assert (Hb3 : (128 <=? N.of_nat n)%N = false) by (apply N.leb_gt; lia).
    rewrite Hb3.
    assert (Hb4 : (N.of_nat n <? 64)%N = true) by (apply N.ltb_lt; lia).
    rewrite Hb4.
    f_equal. f_equal.
    apply Nnat.Nat2N.id.
Qed.

(** ** Reserved-class rejection. *)

Lemma byte_item_reserved :
  forall b : N, (64 <= b)%N -> (b < 128)%N -> byte_item b = None.
Proof.
  intros b H1 H2. unfold byte_item.
  assert (Hb : (b =? 192)%N = false) by (apply N.eqb_neq; lia).
  rewrite Hb.
  assert (Hb2 : (192 <? b)%N = false) by (apply N.ltb_ge; lia).
  rewrite Hb2.
  assert (Hb3 : (128 <=? b)%N = false) by (apply N.leb_gt; lia).
  rewrite Hb3.
  assert (Hb4 : (b <? 64)%N = false) by (apply N.ltb_ge; lia).
  rewrite Hb4.
  reflexivity.
Qed.

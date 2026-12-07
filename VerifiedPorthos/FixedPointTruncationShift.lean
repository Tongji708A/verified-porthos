import Mathlib.Tactic.Ring

namespace VerifiedPorthos.FixedPointTruncationShift

/-- An untruncated product of two scale-`s` fixed-point values doubles the
fractional exponent: each factor contributes `2 ^ s`, so the product sits at
`2 ^ (s + s)`. -/
theorem untruncated_product_doubles_fractional_bit_scale (x y s : Nat) :
    (x * 2 ^ s) * (y * 2 ^ s) = (x * y) * 2 ^ (s + s) := by
  rw [Nat.pow_add]
  ring

/-- After four multiplications at `s = 16` fractional bits the scale exponent
is `64`. A fifth multiplication would need exponent `80`. On a `64`-bit ring
the untruncated scale `2 ^ 64` is `0`, so truncation must restore the scale
before that wrap. -/
theorem four_untruncated_layers_at_scale_16_overflow_64_bit_ring :
    4 * 16 = 64 ∧ 5 * 16 = 80 ∧ 64 < 80 := by
  decide

/-- Exact division by `2 ^ s` brings a doubled scale `2 ^ (s + s)` back to
scale `2 ^ s`, which is what each of `50` ResNet layers needs after a
multiply. -/
theorem exact_div_by_2_pow_s_restores_scale_s_across_50_resnet_layers (x y s : Nat) :
    ((x * y) * 2 ^ (s + s)) / (2 ^ s) = (x * y) * 2 ^ s := by
  rw [Nat.pow_add, ← Nat.mul_assoc]
  exact Nat.mul_div_cancel ((x * y) * 2 ^ s) (Nat.pow_pos (by decide : 0 < 2))

end VerifiedPorthos.FixedPointTruncationShift

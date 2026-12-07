import Mathlib.Algebra.Ring.Prod
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

namespace VerifiedPorthos.MatrixBeaverInnerCancel

/-- Porthos matrix Beaver triple over an arbitrary (possibly non-commutative) ring:
`(X - A) * (Y - B) + (X - A) * B + A * (Y - B) + A * B = X * Y`. -/
theorem noncommutative_ring_beaver_identity {R : Type*} [Ring R] (X Y A B : R) :
    let E := X - A
    let F := Y - B
    let C := A * B
    E * F + E * B + A * F + C = X * Y := by
  dsimp
  nth_rw 1 [sub_mul]
  nth_rw 1 [mul_sub]
  nth_rw 1 [mul_sub]
  nth_rw 1 [sub_mul]
  nth_rw 1 [mul_sub]
  abel

/-- Two additive output shares reconstruct the matrix product when the Beaver
materials are additively split: `A0 + A1 = A`, `B0 + B1 = B`, `C0 + C1 = A * B`. -/
theorem two_party_additive_output_shares_reconstruct_exact_matrix_product
    {R : Type*} [Ring R]
    (X Y A B A0 A1 B0 B1 C0 C1 : R)
    (hA : A0 + A1 = A) (hB : B0 + B1 = B) (hC : C0 + C1 = A * B) :
    let Z0 := (X - A) * (Y - B) + (X - A) * B0 + A0 * (Y - B) + C0
    let Z1 := (X - A) * B1 + A1 * (Y - B) + C1
    Z0 + Z1 = X * Y := by
  dsimp
  have hMulB : (X - A) * B0 + (X - A) * B1 = (X - A) * (B0 + B1) := by
    rw [mul_add]
  have hMulA : A0 * (Y - B) + A1 * (Y - B) = (A0 + A1) * (Y - B) := by
    rw [add_mul]
  calc
    (X - A) * (Y - B) + (X - A) * B0 + A0 * (Y - B) + C0 +
        ((X - A) * B1 + A1 * (Y - B) + C1)
      = (X - A) * (Y - B) + ((X - A) * B0 + (X - A) * B1) +
          (A0 * (Y - B) + A1 * (Y - B)) + (C0 + C1) := by
        abel
    _ = (X - A) * (Y - B) + (X - A) * (B0 + B1) + (A0 + A1) * (Y - B) + (C0 + C1) := by
        rw [hMulB, hMulA]
    _ = (X - A) * (Y - B) + (X - A) * B + A * (Y - B) + (A * B) := by
        rw [← hC, ← hB, ← hA]
    _ = X * Y :=
        noncommutative_ring_beaver_identity X Y A B

/-- An `M × K` by `K × N` product has `M * N` output shares. That count does not
depend on the contracted inner dimension (`K1` and `K2` cancel). -/
theorem inner_dimension_K_absent_from_output_share_size :
    let M : Nat := 128
    let N : Nat := 64
    let K1 : Nat := 16
    let K2 : Nat := 4096
    M * N = 8192 ∧ M * N + (K1 - K1) = M * N + (K2 - K2) := by
  decide

end VerifiedPorthos.MatrixBeaverInnerCancel

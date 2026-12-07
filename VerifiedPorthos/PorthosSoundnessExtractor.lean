import Mathlib.Data.Int.Basic
import Mathlib.Tactic.NormNum

namespace VerifiedPorthos.PorthosSoundnessExtractor

/-- ResNet-50 convolution as an im2col GEMM: `M` output channels, `K` kernel
flattening, `N` spatial positions. -/
def resnet50ConvM : Nat := 256
def resnet50ConvK : Nat := 1152
def resnet50ConvN : Nat := 196

/-- Scalar Beaver: one triple per output entry of the outer product, so the
online material scales with `M * K * N`. -/
def scalarBeaverTripleCount (M K N : Nat) : Nat := M * K * N

/-- Porthos Matrix-Beaver: parties reveal the masked factors `E` (`M × K`) and
`F` (`K × N`) and one additive share `C₁` of the triple product (`M × N`). -/
def matrixBeaverElements (M K N : Nat) : Nat :=
  M * K + K * N + M * N

/-- `57802752 / 570880 = 101`: Matrix-Beaver sends 101 times fewer elements
than a scalar Beaver triple for this ResNet-50 convolution. -/
theorem resnet50_conv_im2col_matrix_beaver_saves_101x_elements_over_scalar_beaver :
    scalarBeaverTripleCount resnet50ConvM resnet50ConvK resnet50ConvN = 57802752 ∧
    matrixBeaverElements resnet50ConvM resnet50ConvK resnet50ConvN = 570880 ∧
    scalarBeaverTripleCount resnet50ConvM resnet50ConvK resnet50ConvN /
        matrixBeaverElements resnet50ConvM resnet50ConvK resnet50ConvN = 101 := by
  decide

/-- Row-major `2 × 2` integer matrix, stored as `(a, b, c, d)`. -/
abbrev Mat2 : Type := Int × Int × Int × Int

def add2 (P Q : Mat2) : Mat2 :=
  match P, Q with
  | (a, b, c, d), (e, f, g, h) => (a + e, b + f, c + g, d + h)

def sub2 (P Q : Mat2) : Mat2 :=
  match P, Q with
  | (a, b, c, d), (e, f, g, h) => (a - e, b - f, c - g, d - h)

/-- `(a, b, c, d) * (e, f, g, h) = (ae+bg, af+bh, ce+dg, cf+dh)`. -/
def mul2 (P Q : Mat2) : Mat2 :=
  match P, Q with
  | (a, b, c, d), (e, f, g, h) =>
    (a * e + b * g, a * f + b * h, c * e + d * g, c * f + d * h)

def porthosX : Mat2 := (1, 2, 0, 1)
def porthosA : Mat2 := (0, 0, 0, 0)
def porthosB : Mat2 := (1, 0, 3, 1)
def porthosY : Mat2 := porthosB

/-- Masked factors of the Porthos online phase. Here `A = 0` and `Y = B`, so
`E = X`, `F = 0`, and `C = A * B = 0`. -/
def porthosE : Mat2 := sub2 porthosX porthosA
def porthosF : Mat2 := sub2 porthosY porthosB
def porthosC : Mat2 := mul2 porthosA porthosB

/-- Correct online term is `E * B + A * F + C`. Swapping to `B * E` yields a
different matrix, so the non-commutative order is mandatory. -/
theorem swapping_E_times_B_to_B_times_E_corrupts_2x2_matrix_product :
    porthosE = porthosX ∧
    porthosF = (0, 0, 0, 0) ∧
    porthosC = (0, 0, 0, 0) ∧
    add2 (add2 (mul2 porthosE porthosB) (mul2 porthosA porthosF)) porthosC =
      mul2 porthosX porthosY ∧
    mul2 porthosX porthosB = (7, 2, 3, 1) ∧
    mul2 porthosX porthosY = (7, 2, 3, 1) ∧
    mul2 porthosB porthosE = (1, 2, 3, 7) ∧
    mul2 porthosB porthosX = (1, 2, 3, 7) ∧
    mul2 porthosB porthosE ≠ (7, 2, 3, 1) := by
  decide

/-- The online reconstruction `E * B + A * F + C` equals `X * Y`. Replacing the
first product by `B * E` no longer reconstructs the product. -/
lemma porthos_online_order_EB_plus_AF_matches_XY_but_BE_does_not :
    add2 (add2 (mul2 porthosE porthosB) (mul2 porthosA porthosF)) porthosC =
      mul2 porthosX porthosY ∧
    add2 (add2 (mul2 porthosB porthosE) (mul2 porthosA porthosF)) porthosC ≠
      mul2 porthosX porthosY := by
  decide

end VerifiedPorthos.PorthosSoundnessExtractor

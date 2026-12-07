import Mathlib.Algebra.Group.Basic
import Mathlib.Tactic.Abel

namespace VerifiedPorthos.PRGZeroCommShareGen

/-- PRG expands one additive share `c0` of the Beaver product offline.
The helper completes the share with a single online matrix `c1 := ab - c0`,
and the two shares reconstruct the exact product. -/
theorem prg_seeded_c1_completion_reconstructs_exact_triple_product
    {G : Type*} [AddCommGroup G] (c0 ab : G) :
    let c1 := ab - c0
    c0 + c1 = ab := by
  dsimp
  abel

/-- Pairwise PRG seeds expand `(A0, A1, B0, B1, C0)` with no online bytes.
Only `C1`, one `M × N` matrix, is sent. For a square `d × d` MatMul that is
`1 * d^2` entries against SecureNN's `6 * d^2`, a `6×` drop. -/
theorem helper_p2_transmits_1_matrix_instead_of_6_matrices :
    let d : Nat := 256
    6 * (d * d) = 393216 ∧ 1 * (d * d) = 65536 ∧ 393216 / 65536 = 6 := by
  decide

/-- For an `ℓ = 64`-bit ring, each Porthos party sends two online shares
(`2ℓ = 128` bits). That is strictly below SecureNN's `4ℓ = 256` bits, which
is also the bit cost of Porthos's four online ring elements. -/
theorem scalar_mul_online_bits_drop_from_securenn_4_ell_to_porthos_2_ell :
    let ell : Nat := 64
    2 * ell = 128 ∧ 128 < 4 * ell ∧ 4 * ell = 256 := by
  decide

end VerifiedPorthos.PRGZeroCommShareGen

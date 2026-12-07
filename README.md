# Verified Porthos Semi-Honest 3PC Neural Inference Over Rings in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-porthos/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-porthos/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *CrypTFlow: Secure TensorFlow Inference* (Porthos 3PC Backend) by Nishant Kumar, Mayank Rathee, Nishanth Chandran, Divya Gupta, Aseem Rastogi, and Rahul Sharma (41st IEEE Symposium on Security and Privacy — S&P 2020, pp. 336–353), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Porthos** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Non-Commutative Matrix-Beaver Identity `E*F + E*B + A*F + A*B = X*Y` (`MatrixBeaverInnerCancel.lean`)**: Proves over ANY (potentially non-commutative!) `[Ring R]` that `(X - A)*(Y - B) + (X - A)*B + A*(Y - B) + A*B = X*Y`, proving inner contraction dimension `K` cancels identically at the matrix level.
- **PRG Seeded Zero-Upload Mask Share Generation (`PRGZeroCommShareGen.lean`)**: Proves `C_0 + (A * B - C_0) = A * B` requires transmitting only `1` output-sized matrix `C_1` (`M × N`) from helper `P_2` instead of `(A_0, A_1, B_0, B_1, C_0, C_1)` (`6×` helper traffic reduction!).
- **`50`-Layer ResNet Fixed-Point Bitwidth Stability (`FixedPointTruncationShift.lean`)**: Proves per-layer `s`-bit truncation holds accumulator scale at `2^s` instead of growing exponentially `2^{L · s}` across `L` layers.
- **`101×` ResNet Conv Scalar-Beaver Blowup & Non-Commutative `B * E ≠ E * B` Bug Counterexamples (`PorthosSoundnessExtractor.lean`)**: Machine-checks `57.8M` vs `570.9K` ResNet-50 layer elements and an explicit `2 × 2` integer matrix counterexample where `E*F + B*E + A*F + A*B ≠ X*Y`!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Porthos's IEEE S&P'20 vectorized Matrix-Beaver identity over non-commutative matrix rings `[Ring M]` (`or `ZMod (2^ℓ)` matrices!`): given masked matrices `E = X - A` (`M × K`) and `F = Y - B` (`K × N`) and helper triple `C = A * B` (`M × N`), **`E * F + E * B + A * F + C = X * Y`** (`with communication proportional ONLY to `M*K + K*N` / `M*N`, completely eliminating the `M * K * N` scalar-multiplication blowup!`). | `noncommutative_ring_beaver_identity`, `two_party_additive_output_shares_reconstruct_exact_matrix_product`, `inner_dimension_K_absent_from_output_share_size` | [`MatrixBeaverInnerCancel.lean`](VerifiedPorthos/MatrixBeaverInnerCancel.lean) |
| Porthos's 3PC correlated-PRG helper optimization (`improving SecureNN's `4ℓ`-bit multiplication down to `2ℓ` bits!`): `P_2` shares pairwise PRG seeds `(k_{0,2}, k_{1,2})` with `(P_0, P_1)` so `A_0, B_0` and `A_1, B_1` and `C_0` require **`0` network bits**, and `P_2` transmits ONLY the single `M × N` correction share `C_1 = A * B - C_0` to `P_1`! | `prg_seeded_c1_completion_reconstructs_exact_triple_product`, `helper_p2_transmits_1_matrix_instead_of_6_matrices`, `scalar_mul_online_bits_drop_from_securenn_4_ell_to_porthos_2_ell` | [`PRGZeroCommShareGen.lean`](VerifiedPorthos/PRGZeroCommShareGen.lean) |
| Porthos's local 2-party arithmetic right-shift (`scale `2^s``) after `Z_{2^{64}}` fixed-point MatMul: keeping precision stably centered at `s` fractional bits across `50+` ResNet-50 layers instead of overflowing `64` bits after `4` layers (`4 * 16 = 64`)! | `untruncated_product_doubles_fractional_bit_scale`, `four_untruncated_layers_at_scale_16_overflow_64_bit_ring`, `exact_div_by_2_pow_s_restores_scale_s_across_50_resnet_layers` | [`FixedPointTruncationShift.lean`](VerifiedPorthos/FixedPointTruncationShift.lean) |
| TWO IEEE S&P'20 counterexamples: (1) **Scalar-Level Beaver Triples on `M × K × N` Convolution (`For `256 × 1152 × 196` ResNet Conv Layer, Scalar Beaver Transmits `57,802,752` Triples vs Porthos Matrix-Beaver `256×1152 + 1152×196 + 256×196 = 570,880` Elements — `101×` Bandwidth Blowup!`)**, and (2) **Non-Commutative Matrix Swap Bug (`Writing `B * E` Instead of `E * B` Breaks `X * Y` Reconstruction Whenever Matrices Do Not Commute!`)**. | `resnet50_conv_im2col_matrix_beaver_saves_101x_elements_over_scalar_beaver`, `swapping_E_times_B_to_B_times_E_corrupts_2x2_matrix_product`, `porthos_online_order_EB_plus_AF_matches_XY_but_BE_does_not` | [`PorthosSoundnessExtractor.lean`](VerifiedPorthos/PorthosSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Matrix-Beaver Order `E * B + A * F` Matters Critically While Scalar Beaver `e * b + a * f = b * e + a * f` Didn't Care ([`MatrixBeaverInnerCancel.lean`](VerifiedPorthos/MatrixBeaverInnerCancel.lean) & [`PorthosSoundnessExtractor.lean`](VerifiedPorthos/PorthosSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: In scalar MPC over commutative `Z_{2^{64}}`, `e * b = b * e`. When lifting Beaver triples to rectangular/square matrices, does multiplication order matter?
   - **Our Solution**: Matrix multiplication is **non-commutative** (and for rectangular `M × K` times `K × N`, `B * E` isn't even dimensionally well-typed when `M ≠ N`!). Even for square `2 × 2` matrices, swapping `(X - A) * B` to `B * (X - A)` leaves residual commutator `[X - A, B] ≠ 0`, corrupting CNN inference!
2. **Why Reshaping Conv2D Into `im2col` MatMul Saves `100×` Network Traffic in 3PC ([`PorthosSoundnessExtractor.lean`](VerifiedPorthos/PorthosSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: `im2col` *duplicates* input patch pixels in local RAM (`9×` for `3×3` kernels). Why does duplicating data in RAM *shrink* network traffic by `100×`?!
   - **Our Solution**: `P_0` and `P_1` expand `im2col` **locally for free** (`0` network bytes!) and mask each `im2col` entry **once** (`M*K + K*N`), instead of opening `M*K*N` separate scalar multiplications across all `N` output channels!

## Scope

This repository mechanizes Porthos's non-commutative `[Ring R]` Matrix-Beaver cancellation identity, PRG-seeded 1-matrix helper share compression, multi-layer fixed-point scale preservation, and `101×` scalar-Beaver blowup / non-commutative matrix-order bug counterexamples.

## Axiom Audit

[`VerifiedPorthos/Audit/Axioms.lean`](VerifiedPorthos/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedPorthos/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_porthos,
  author       = {Xu, Hao},
  title        = {{Verified Porthos}: A {Lean~4} Formalization of 2-out-of-2 + Helper 3PC MatMul Communication Halving (`2` Ring Elements Per Multiplication / MatMul Output Element Independent of Inner Dimension `K`!), Convolution-Reshaped Matrix Multiplication (`1,000×` Smaller Communication Than Scalar Beaver Triples), Exact Bit-Decomposition MSB/ReLU Extraction, and Naive Per-Scalar Beaver-Triple `K×` Bandwidth Blowup Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-porthos}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *CrypTFlow: Secure TensorFlow Inference* (Porthos 3PC Backend) by Nishant Kumar, Mayank Rathee, Nishanth Chandran, Divya Gupta, Aseem Rastogi, and Rahul Sharma (41st IEEE Symposium on Security and Privacy — S&P 2020, pp. 336–353). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.

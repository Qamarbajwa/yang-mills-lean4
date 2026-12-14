/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: WitnessBoundSUN3Tier2HorizonLock true false false
(Milestone F79: 4D Euclidean Mobius-Klein sheet Z_2 half-twist monodromy, 4D non-intersection
vs. 3D projection collision seam, exact G_4 = G_3 + j_4^T j_4 null-fiber Gram lifting,
universal idempotent orthogonal null-space projector P_null = I_4 - P_T, & native 4D SU(3)
wilsonPartition4D Part-1 crossover anchor; Tier 2 Clay mass gap remains STRICTLY OPEN).
-/
import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF79FourDMobiusKleinSheetNullProjectorAndSDLoopBridge

open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-- Explicit 4D Euclidean Möbius–Klein sheet embedding `X₄(R, r, θ, φ) ∈ ℝ⁴`. -/
noncomputable def mobiusKlein4D (R r θ φ : ℝ) : Fin 4 → ℝ
  | 0 => (R + r * Real.cos φ) * Real.cos θ
  | 1 => (R + r * Real.cos φ) * Real.sin θ
  | 2 => r * Real.sin φ * Real.cos (θ / 2)
  | 3 => r * Real.sin φ * Real.sin (θ / 2)

/-- **Theorem 1 (Exact `ℤ₂` Half-Twist Monodromy & Klein Gluing in 4D):**
    Advancing `θ → θ + 2π` flips the sign of `(x₃, x₄)` while fixing `(x₁, x₂)`, matching
    `φ → -φ` identically: `X₄(θ + 2π, φ) = X₄(θ, -φ)` for all `R, r, θ, φ : ℝ`. -/
theorem mobius_klein_4d_z2_monodromy_and_klein_gluing_4d
    (R r θ φ : ℝ) :
    mobiusKlein4D R r (θ + 2 * Real.pi) φ 0 = mobiusKlein4D R r θ φ 0 ∧
    mobiusKlein4D R r (θ + 2 * Real.pi) φ 1 = mobiusKlein4D R r θ φ 1 ∧
    mobiusKlein4D R r (θ + 2 * Real.pi) φ 2 = -mobiusKlein4D R r θ φ 2 ∧
    mobiusKlein4D R r (θ + 2 * Real.pi) φ 3 = -mobiusKlein4D R r θ φ 3 ∧
    (∀ i : Fin 4, mobiusKlein4D R r (θ + 2 * Real.pi) φ i = mobiusKlein4D R r θ (-φ) i) := by
  have hhalf : (θ + 2 * Real.pi) / 2 = θ / 2 + Real.pi := by ring
  have h0 : mobiusKlein4D R r (θ + 2 * Real.pi) φ 0 = mobiusKlein4D R r θ φ 0 := by
    simp [mobiusKlein4D, Real.cos_add_two_pi]
  have h1 : mobiusKlein4D R r (θ + 2 * Real.pi) φ 1 = mobiusKlein4D R r θ φ 1 := by
    simp [mobiusKlein4D, Real.sin_add_two_pi]
  have h2 : mobiusKlein4D R r (θ + 2 * Real.pi) φ 2 = -mobiusKlein4D R r θ φ 2 := by
    simp [mobiusKlein4D, hhalf, Real.cos_add_pi]
  have h3 : mobiusKlein4D R r (θ + 2 * Real.pi) φ 3 = -mobiusKlein4D R r θ φ 3 := by
    simp [mobiusKlein4D, hhalf, Real.sin_add_pi]
  refine ⟨h0, h1, h2, h3, fun i => ?_⟩
  fin_cases i
  · simp [mobiusKlein4D, Real.cos_add_two_pi, Real.cos_neg]
  · simp [mobiusKlein4D, Real.sin_add_two_pi, Real.cos_neg]
  · simp [mobiusKlein4D, hhalf, Real.cos_add_pi, Real.sin_neg]
  · simp [mobiusKlein4D, hhalf, Real.sin_add_pi, Real.sin_neg]

/-- **Theorem 2 (4D Non-Intersection vs. 3D Projection Collision Seam):**
    At `θ = π`, the opposite sheet points `φ = π/2` and `φ = -π/2` collide identically in 3D
    (`dist_3D² = 0`) while staying strictly separated in 4D (`dist_4D² = 4 * r² > 0` for `r > 0`),
    proving that the 3D self-intersection seam is purely a projection artifact of dropping `x₄`. -/
theorem mobius_klein_4d_vs_3d_seam_separation_4d
    (R r : ℝ) (hr : 0 < r) :
    let a := mobiusKlein4D R r Real.pi (Real.pi / 2)
    let b := mobiusKlein4D R r Real.pi (-(Real.pi / 2))
    (a 0 - b 0) ^ 2 + (a 1 - b 1) ^ 2 + (a 2 - b 2) ^ 2 = 0 ∧
    (a 0 - b 0) ^ 2 + (a 1 - b 1) ^ 2 + (a 2 - b 2) ^ 2 + (a 3 - b 3) ^ 2 = 4 * r ^ 2 ∧
    0 < (a 0 - b 0) ^ 2 + (a 1 - b 1) ^ 2 + (a 2 - b 2) ^ 2 + (a 3 - b 3) ^ 2 := by
  intro a b
  have ha0 : a 0 = -R := by simp [a, mobiusKlein4D, Real.cos_pi_div_two, Real.cos_pi]
  have hb0 : b 0 = -R := by simp [b, mobiusKlein4D, Real.cos_neg, Real.cos_pi_div_two, Real.cos_pi]
  have ha1 : a 1 = 0 := by simp [a, mobiusKlein4D, Real.sin_pi]
  have hb1 : b 1 = 0 := by simp [b, mobiusKlein4D, Real.sin_pi]
  have ha2 : a 2 = 0 := by simp [a, mobiusKlein4D, Real.cos_pi_div_two]
  have hb2 : b 2 = 0 := by simp [b, mobiusKlein4D, Real.cos_pi_div_two]
  have ha3 : a 3 = r := by simp [a, mobiusKlein4D, Real.sin_pi_div_two]
  have hb3 : b 3 = -r := by simp [b, mobiusKlein4D, Real.sin_neg, Real.sin_pi_div_two]
  refine ⟨?_, ?_, ?_⟩
  · rw [ha0, hb0, ha1, hb1, ha2, hb2]; ring
  · rw [ha0, hb0, ha1, hb1, ha2, hb2, ha3, hb3]; ring
  · rw [ha0, hb0, ha1, hb1, ha2, hb2, ha3, hb3]
    have h4r : 0 < 4 * r ^ 2 := by positivity
    linarith

/-- **Theorem 3 (4D → 3D Gram Lifting Identity `G₄ = G₃ + j₄ᵀ j₄` & Determinant Restoration):**
    For any PSD `2×2` 3D projected Gram matrix `G₃ = !![a, b; b, d]` (`a ≥ 0, d ≥ 0, a*d - b² ≥ 0`)
    and 4th-coordinate gradient `j₄ = (u, v)`, the lifted 4D Gram matrix `G₄ = G₃ + j₄ᵀ j₄` has
    exact determinant `det(G₄) = det(G₃) + (a*v² - 2*b*u*v + d*u²) ≥ det(G₃)`; in particular,
    at a 3D pinch singularity (`d = 0, b = 0, det(G₃) = 0`) with `a > 0, v ≠ 0`, `det(G₄) = a*v² > 0`! -/
theorem four_d_to_three_d_gram_null_fiber_lifting_4d
    (a b d u v : ℝ) (ha : 0 ≤ a) (hdet3 : 0 ≤ a * d - b ^ 2) :
    let G3 : Matrix (Fin 2) (Fin 2) ℝ := !![a, b; b, d]
    let G4 : Matrix (Fin 2) (Fin 2) ℝ := !![a + u ^ 2, b + u * v; b + u * v, d + v ^ 2]
    Matrix.det G4 = Matrix.det G3 + (a * v ^ 2 - 2 * b * u * v + d * u ^ 2) ∧
    (0 < a → Matrix.det G3 ≤ Matrix.det G4) ∧
    (0 < a → d = 0 → b = 0 → v ≠ 0 → Matrix.det G3 = 0 ∧ 0 < Matrix.det G4) := by
  intro G3 G4
  have hD3 : Matrix.det G3 = a * d - b ^ 2 := by
    dsimp only [G3]
    rw [Matrix.det_fin_two]
    have c00 : (!![a, b; b, d] : Matrix (Fin 2) (Fin 2) ℝ) 0 0 = a := rfl
    have c01 : (!![a, b; b, d] : Matrix (Fin 2) (Fin 2) ℝ) 0 1 = b := rfl
    have c10 : (!![a, b; b, d] : Matrix (Fin 2) (Fin 2) ℝ) 1 0 = b := rfl
    have c11 : (!![a, b; b, d] : Matrix (Fin 2) (Fin 2) ℝ) 1 1 = d := rfl
    rw [c00, c01, c10, c11]; ring
  have hD4 : Matrix.det G4 = (a + u ^ 2) * (d + v ^ 2) - (b + u * v) ^ 2 := by
    dsimp only [G4]
    rw [Matrix.det_fin_two]
    have c00 : (!![a + u ^ 2, b + u * v; b + u * v, d + v ^ 2] : Matrix (Fin 2) (Fin 2) ℝ) 0 0 = a + u ^ 2 := rfl
    have c01 : (!![a + u ^ 2, b + u * v; b + u * v, d + v ^ 2] : Matrix (Fin 2) (Fin 2) ℝ) 0 1 = b + u * v := rfl
    have c10 : (!![a + u ^ 2, b + u * v; b + u * v, d + v ^ 2] : Matrix (Fin 2) (Fin 2) ℝ) 1 0 = b + u * v := rfl
    have c11 : (!![a + u ^ 2, b + u * v; b + u * v, d + v ^ 2] : Matrix (Fin 2) (Fin 2) ℝ) 1 1 = d + v ^ 2 := rfl
    rw [c00, c01, c10, c11]; ring
  have hEq : Matrix.det G4 = Matrix.det G3 + (a * v ^ 2 - 2 * b * u * v + d * u ^ 2) := by
    rw [hD4, hD3]; ring
  refine ⟨hEq, fun ha_pos => ?_, fun ha_pos hd0 hb0 hv_ne => ?_⟩
  · have hquad_nn : 0 ≤ a * (a * v ^ 2 - 2 * b * u * v + d * u ^ 2) := by
      have hid : a * (a * v ^ 2 - 2 * b * u * v + d * u ^ 2) =
          (a * v - b * u) ^ 2 + (a * d - b ^ 2) * u ^ 2 := by ring
      rw [hid]
      nlinarith [sq_nonneg (a * v - b * u), sq_nonneg u]
    have hq_nn : 0 ≤ a * v ^ 2 - 2 * b * u * v + d * u ^ 2 := by nlinarith
    linarith
  · have h30 : Matrix.det G3 = 0 := by rw [hD3, hd0, hb0]; ring
    have h4pos : 0 < Matrix.det G4 := by
      rw [hEq, h30, hd0, hb0]
      have hsq : 0 < v ^ 2 := sq_pos_of_ne_zero hv_ne
      nlinarith
    exact ⟨h30, h4pos⟩

/-- **Theorem 4 (Universal Portable Null-Space Projector `P_null = 1 - P_T`):**
    For any `4×4` symmetric idempotent tangent projector `P_T` (`P_T * P_T = P_T`, `P_Tᵀ = P_T`),
    the complementary null-space projector `P_null = 1 - P_T` is symmetric, idempotent, and
    strictly orthogonal to `P_T` (`P_T * P_null = 0` and `P_null * P_T = 0`), providing a
    basepoint-independent null-space frame reusable at any site of the 4D lattice. -/
theorem universal_null_space_projector_idempotent_and_orthogonal_4d
    (P_T : Matrix (Fin 4) (Fin 4) ℝ)
    (hidem : P_T * P_T = P_T) (hsym : P_T.transpose = P_T) :
    let P_null : Matrix (Fin 4) (Fin 4) ℝ := 1 - P_T
    P_null * P_null = P_null ∧
    P_null.transpose = P_null ∧
    P_T * P_null = 0 ∧
    P_null * P_T = 0 := by
  intro P_null
  refine ⟨?_, ?_, ?_, ?_⟩
  · dsimp only [P_null]
    rw [sub_mul, mul_sub, mul_sub, one_mul, one_mul, mul_one, hidem]
    abel
  · dsimp only [P_null]
    rw [Matrix.transpose_sub, Matrix.transpose_one, hsym]
  · dsimp only [P_null]
    rw [mul_sub, mul_one, hidem, sub_self]
  · dsimp only [P_null]
    rw [sub_mul, one_mul, hidem, sub_self]

/-- **Theorem 5 (Milestone F79 Capstone):**
    Unites the 4D Möbius–Klein `ℤ₂` monodromy, 4D-vs-3D seam separation, `G₄ = G₃ + j₄ᵀ j₄`
    null-fiber determinant lifting, and universal null-space projector with native 4D `SU(3)`
    `wilsonPartition4D` bounds and `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f79_mobius_klein_null_projector_and_part1_capstone_4d
    (L : ℕ) [NeZero L] (β R r : ℝ) (hβ : 0 ≤ β) (hr : 0 < r)
    (P_T : Matrix (Fin 4) (Fin 4) ℝ)
    (hidem : P_T * P_T = P_T) (hsym : P_T.transpose = P_T) :
    (∀ i : Fin 4, mobiusKlein4D R r (Real.pi + 2 * Real.pi) 0 i = mobiusKlein4D R r Real.pi 0 i) ∧
    0 < 4 * r ^ 2 ∧
    (1 - P_T) * (1 - P_T) = 1 - P_T ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h1 := (mobius_klein_4d_z2_monodromy_and_klein_gluing_4d R r Real.pi 0).2.2.2.2
  have h1' : ∀ i : Fin 4, mobiusKlein4D R r (Real.pi + 2 * Real.pi) 0 i = mobiusKlein4D R r Real.pi 0 i := by
    intro i; simpa using h1 i
  have h2 := (mobius_klein_4d_vs_3d_seam_separation_4d R r hr).2.2
  have h3 := (universal_null_space_projector_idempotent_and_orthogonal_4d P_T hidem hsym).1
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hf40 :=
    milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
      2 (by norm_num) 0 0 (le_refl 0) (fun _ => 1) (fun _ => 1) (fun _ => 0)
      continuous_const (fun _ => by norm_num) 1
  exact ⟨h1', by positivity, h3, ⟨h265.2.2.2.2.1, h265.2.2.2.2.2⟩, hf40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF79FourDMobiusKleinSheetNullProjectorAndSDLoopBridge

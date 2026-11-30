/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM280_QuarticToronGapDimensionFreeLangevinAndScaledHeatFlowOS3Cert
import Mathlib.Tactic

/-!
# YM281: Bałaban Covariant Background–Fluctuation Hessian Coercivity, Cubic Lie-Bracket
# Collar Absorption, and Block-Minimization Action Monotonicity

Formalizes the multi-scale background–fluctuation split `U_ℓ = exp(i g X_ℓ) B_ℓ` (`Probe 36`,
`0` `sorry`, `0` custom axioms):

1. **Covariant Background-Perturbed Hessian Coercivity (`ym281_balaban_covariant_hessian_coercivity`):**
   Given flat block coercivity `κ₀ * ∑ (X i)² ≤ ∑ d i * (X i)²` and symmetric background curvature
   coupling `Δ_B i j = Δ_B j i` with row-sum bound `∑_{j ∈ S} |Δ_B i j| ≤ c_B * F_max < κ₀`, proves:
   `(κ₀ - c_B * F_max) * ∑_{i ∈ S} (X i)² ≤ ∑_{i ∈ S} d i * (X i)² + ∑_{i ∈ S} ∑_{j ∈ S} Δ_B i j * X i * X j`
   with strictly positive coercivity floor `0 < κ₀ - c_B * F_max`.
2. **Cubic Lie-Bracket Remainder Absorption Inside Small-Fluctuation Collar
   (`ym281_cubic_lie_remainder_collar_absorption`):**
   Whenever `|R₃| ≤ C₃ * g * X_inf * X_l2_sq` (`g > 0, C₃ > 0, X_l2_sq ≥ 0`) and `X_inf ≤ κ_B / (4 C₃ g)`,
   proves `(1 / 4) * κ_B * X_l2_sq ≤ (1 / 2) * κ_B * X_l2_sq + R₃`.
3. **Coarse-Grained Variational Background Action Monotonicity (`ym281_variational_background_action_monotonicity`):**
   Whenever `S_coarse + (1 / 4) * κ_B * X_l2_sq ≤ S_fine` (`κ_B > 0, X_l2_sq ≥ 0`), proves
   `S_coarse ≤ S_fine`, preserving topological instanton / large-field action bounds across RG scales.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators

/-- 1. BAŁABAN COVARIANT BACKGROUND–FLUCTUATION HESSIAN COERCIVITY (`0` AXIOMS): -/
theorem ym281_balaban_covariant_hessian_coercivity
    {ι : Type*} (S : Finset ι) (d X : ι → ℝ) (Δ_B : ι → ι → ℝ)
    (κ₀ c_B F_max : ℝ)
    (h_flat : κ₀ * (∑ i ∈ S, (X i) ^ 2) ≤ ∑ i ∈ S, d i * (X i) ^ 2)
    (h_symm : ∀ i ∈ S, ∀ j ∈ S, Δ_B i j = Δ_B j i)
    (h_row : ∀ i ∈ S, (∑ j ∈ S, |Δ_B i j|) ≤ c_B * F_max)
    (h_collar : c_B * F_max < κ₀) :
    (0 < κ₀ - c_B * F_max) ∧
    (κ₀ - c_B * F_max) * (∑ i ∈ S, (X i) ^ 2) ≤
      (∑ i ∈ S, d i * (X i) ^ 2) + ∑ i ∈ S, ∑ j ∈ S, Δ_B i j * X i * X j := by
  have h_lower_item :
      ∀ i ∈ S, ∀ j ∈ S,
        -(|Δ_B i j| * (X i) ^ 2 + |Δ_B i j| * (X j) ^ 2) ≤ 2 * (Δ_B i j * X i * X j) := by
    intro i _ j _
    by_cases hΔ : 0 ≤ Δ_B i j
    · rw [abs_of_nonneg hΔ]
      have h_sq : 0 ≤ Δ_B i j * (X i + X j) ^ 2 := mul_nonneg hΔ (sq_nonneg _)
      nlinarith
    · have hΔ_neg : Δ_B i j < 0 := lt_of_not_ge hΔ
      rw [abs_of_neg hΔ_neg]
      have h_sq : 0 ≤ (-Δ_B i j) * (X i - X j) ^ 2 := mul_nonneg (by linarith) (sq_nonneg _)
      nlinarith
  have h_double_lb :
      -((∑ i ∈ S, ∑ j ∈ S, |Δ_B i j| * (X i) ^ 2) +
          (∑ i ∈ S, ∑ j ∈ S, |Δ_B i j| * (X j) ^ 2)) ≤
        2 * (∑ i ∈ S, ∑ j ∈ S, Δ_B i j * X i * X j) := by
    have h_sum1 :
        (∑ i ∈ S, ∑ j ∈ S, -(|Δ_B i j| * (X i) ^ 2 + |Δ_B i j| * (X j) ^ 2)) ≤
          ∑ i ∈ S, ∑ j ∈ S, 2 * (Δ_B i j * X i * X j) :=
      Finset.sum_le_sum fun i hi => Finset.sum_le_sum fun j hj => h_lower_item i hi j hj
    have h_lhs_eq :
        (∑ i ∈ S, ∑ j ∈ S, -(|Δ_B i j| * (X i) ^ 2 + |Δ_B i j| * (X j) ^ 2)) =
          -((∑ i ∈ S, ∑ j ∈ S, |Δ_B i j| * (X i) ^ 2) +
            (∑ i ∈ S, ∑ j ∈ S, |Δ_B i j| * (X j) ^ 2)) := by
      simp_rw [Finset.sum_neg_distrib, Finset.sum_add_distrib]
    have h_rhs_eq :
        (∑ i ∈ S, ∑ j ∈ S, 2 * (Δ_B i j * X i * X j)) =
          2 * (∑ i ∈ S, ∑ j ∈ S, Δ_B i j * X i * X j) := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [Finset.mul_sum]
    linarith
  have h_first :
      (∑ i ∈ S, ∑ j ∈ S, |Δ_B i j| * (X i) ^ 2) ≤ (c_B * F_max) * (∑ i ∈ S, (X i) ^ 2) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun i hi => ?_
    rw [← Finset.sum_mul]
    exact mul_le_mul_of_nonneg_right (h_row i hi) (sq_nonneg (X i))
  have h_swap :
      (∑ i ∈ S, ∑ j ∈ S, |Δ_B i j| * (X j) ^ 2) = ∑ j ∈ S, ∑ i ∈ S, |Δ_B j i| * (X j) ^ 2 := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun j hj => ?_
    refine Finset.sum_congr rfl fun i hi => ?_
    rw [h_symm i hi j hj]
  have h_second :
      (∑ i ∈ S, ∑ j ∈ S, |Δ_B i j| * (X j) ^ 2) ≤ (c_B * F_max) * (∑ j ∈ S, (X j) ^ 2) := by
    rw [h_swap]
    exact h_first
  refine ⟨by linarith, ?_⟩
  linarith

/-- 2. CUBIC LIE-BRACKET REMAINDER ABSORPTION IN SMALL-FLUCTUATION COLLAR (`0` AXIOMS): -/
theorem ym281_cubic_lie_remainder_collar_absorption
    (κ_B C₃ g X_inf X_l2_sq R₃ : ℝ)
    (hC₃ : 0 < C₃) (hg : 0 < g) (hX2 : 0 ≤ X_l2_sq)
    (hR₃ : |R₃| ≤ C₃ * g * X_inf * X_l2_sq)
    (h_collar : X_inf ≤ κ_B / (4 * C₃ * g)) :
    (1 / 4 : ℝ) * κ_B * X_l2_sq ≤ (1 / 2 : ℝ) * κ_B * X_l2_sq + R₃ := by
  have h4Cg_pos : 0 < 4 * C₃ * g := by positivity
  have h4Cg_ne : 4 * C₃ * g ≠ 0 := ne_of_gt h4Cg_pos
  have h_mul1 : C₃ * g * X_inf ≤ C₃ * g * (κ_B / (4 * C₃ * g)) :=
    mul_le_mul_of_nonneg_left h_collar (by positivity)
  have h_simp : C₃ * g * (κ_B / (4 * C₃ * g)) = (1 / 4 : ℝ) * κ_B := by
    field_simp [h4Cg_ne]
  have h_abs_le : |R₃| ≤ (1 / 4 : ℝ) * κ_B * X_l2_sq := by
    have hm := mul_le_mul_of_nonneg_right (le_trans h_mul1 (le_of_eq h_simp)) hX2
    exact le_trans hR₃ hm
  have h_neg_le : -((1 / 4 : ℝ) * κ_B * X_l2_sq) ≤ R₃ := by
    have h1 := (abs_le.mp h_abs_le).1
    linarith
  linarith

/-- 3. COARSE-GRAINED VARIATIONAL BACKGROUND ACTION MONOTONICITY (`0` AXIOMS): -/
theorem ym281_variational_background_action_monotonicity
    (S_coarse S_fine κ_B X_l2_sq : ℝ)
    (hκ : 0 < κ_B) (hX2 : 0 ≤ X_l2_sq)
    (h_var : S_coarse + (1 / 4 : ℝ) * κ_B * X_l2_sq ≤ S_fine) :
    S_coarse ≤ S_fine := by
  have h_nn : 0 ≤ (1 / 4 : ℝ) * κ_B * X_l2_sq := by positivity
  linarith

#print axioms ym281_balaban_covariant_hessian_coercivity
#print axioms ym281_cubic_lie_remainder_collar_absorption
#print axioms ym281_variational_background_action_monotonicity

end YangMillsBlueprint.Certificates

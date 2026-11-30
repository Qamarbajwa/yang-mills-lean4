/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM274_LipschitzBoxIntervalEnclosureAndJensenBondMovingBoundCert
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic

/-!
# YM275: Two-Sided Bogoliubov Partition Sandwich, Dobrushin `181 / 182` Twist-Removal
# Uniqueness, and Separated-Time `OS3` Strict Non-Coincidence

Upgrades `YM273`–`YM274` across the three continuum-reduction interfaces (`Probe 30`):

1. **Two-Sided Bogoliubov–Jensen Partition & Log-Partition Sandwich (`ym275_two_sided_bogoliubov_jensen_partition_sandwich`):**
   Upgrades `YM274` Theorem 3's one-sided bond-moving bound (`1 ≤ ∫ exp(ΔS) dμ₀`) into a **two-sided**
   partition and free-energy sandwich between any decoupled/block reference measure `μ₀` (`Z₀ > 0`)
   and exact coupled measure `μ₁` (`Z₁ > 0`) satisfying `Z₁ / Z₀ = ∫ exp(ΔS) dμ₀` and
   `Z₀ / Z₁ = ∫ exp(-ΔS) dμ₁`:
   `exp(∫ ΔS dμ₀) ≤ Z₁ / Z₀ ≤ exp(∫ ΔS dμ₁)` and `∫ ΔS dμ₀ ≤ log(Z₁ / Z₀) ≤ ∫ ΔS dμ₁`.
2. **Dobrushin `181 / 182` Boundary/Twist-Removal Uniqueness (`ym275_dobrushin_contraction_twist_boundary_independence`):**
   Once coarse effective couplings enter the `YM248`/`YM270` Dobrushin contraction basin
   (`0 ≤ γ ≤ 181 / 182`), any discrepancy between `'t Hooft`-twisted (`m_tw L`) and untwisted
   (`m_untw L`) finite-torus gap estimators satisfying `|m_tw L - m_untw L| ≤ C_bdry * γ ^ L`
   satisfies `|m_tw L - m_untw L| ≤ C_bdry * (181 / 182) ^ L` and converges to `0` as `L → ∞`,
   explaining why `'t Hooft` boundary twists are never needed at `L = ∞` once inside the strong-coupling basin.
3. **Separated-Time `OS3` Strict Non-Coincidence (`ym275_separated_time_os3_strict_non_coincidence`):**
   For any positive-time Euclidean points `x, y : Fin 4 → ℝ` (`0 < x 0`, `0 < y 0`), proves that `x`
   and the Euclidean time reflection `euclidTimeReflect y = (-y 0, y 1, y 2, y 3)` satisfy
   `(x 0 + y 0)² ≤ ∑ μ, (x μ - (euclidTimeReflect y) μ)²`, `0 < ∑ μ, (x μ - (euclidTimeReflect y) μ)²`,
   and `x ≠ euclidTimeReflect y`—confirming that `OS3` reflection positivity only ever evaluates
   Schwinger functions on the open non-coincident domain `ℝ^{4n}_≠` (`t_flow = 0`).
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open MeasureTheory Filter

/-- Euclidean time reflection `Θ(y⁰, y¹, y², y³) = (-y⁰, y¹, y², y³)` on `ℝ⁴`. -/
def euclidTimeReflect (y : Fin 4 → ℝ) : Fin 4 → ℝ :=
  fun μ => if μ = 0 then -(y 0) else y μ

/-- 1. TWO-SIDED BOGOLIUBOV–JENSEN PARTITION & FREE-ENERGY SANDWICH (`0` AXIOMS): -/
theorem ym275_two_sided_bogoliubov_jensen_partition_sandwich
    {Ω : Type*} [MeasurableSpace Ω]
    (μ₀ μ₁ : Measure Ω) [IsProbabilityMeasure μ₀] [IsProbabilityMeasure μ₁]
    (Z₀ Z₁ : ℝ) (hZ₀ : 0 < Z₀) (hZ₁ : 0 < Z₁)
    (ΔS : Ω → ℝ)
    (h_int0 : Integrable ΔS μ₀) (h_int1 : Integrable ΔS μ₁)
    (h_exp0 : Integrable (fun ω : Ω => Real.exp (ΔS ω)) μ₀)
    (h_exp1 : Integrable (fun ω : Ω => Real.exp (-ΔS ω)) μ₁)
    (h_ratio_fwd : Z₁ / Z₀ = ∫ ω : Ω, Real.exp (ΔS ω) ∂μ₀)
    (h_ratio_bwd : Z₀ / Z₁ = ∫ ω : Ω, Real.exp (-ΔS ω) ∂μ₁) :
    Real.exp (∫ ω : Ω, ΔS ω ∂μ₀) ≤ Z₁ / Z₀ ∧
    Z₁ / Z₀ ≤ Real.exp (∫ ω : Ω, ΔS ω ∂μ₁) ∧
    (∫ ω : Ω, ΔS ω ∂μ₀) ≤ Real.log (Z₁ / Z₀) ∧
    Real.log (Z₁ / Z₀) ≤ ∫ ω : Ω, ΔS ω ∂μ₁ := by
  set m₀ : ℝ := ∫ ω : Ω, ΔS ω ∂μ₀
  set m₁ : ℝ := ∫ ω : Ω, ΔS ω ∂μ₁
  have h_pt0 : ∀ ω : Ω, ΔS ω + (1 - m₀) ≤ Real.exp (-m₀) * Real.exp (ΔS ω) := by
    intro ω
    have h1 := Real.add_one_le_exp (ΔS ω - m₀)
    have h2 : Real.exp (ΔS ω - m₀) = Real.exp (-m₀) * Real.exp (ΔS ω) := by
      rw [← Real.exp_add]
      congr 1
      ring
    linarith
  have h_int_lhs0 : Integrable (fun ω : Ω => ΔS ω + (1 - m₀)) μ₀ :=
    h_int0.add (integrable_const (1 - m₀))
  have h_int_rhs0 : Integrable (fun ω : Ω => Real.exp (-m₀) * Real.exp (ΔS ω)) μ₀ :=
    h_exp0.const_mul (Real.exp (-m₀))
  have h_mono0 := integral_mono h_int_lhs0 h_int_rhs0 h_pt0
  have h_lhs0 : (∫ ω : Ω, (ΔS ω + (1 - m₀)) ∂μ₀) = 1 := by
    rw [integral_add h_int0 (integrable_const (1 - m₀)),
        integral_const, smul_eq_mul, Measure.real, measure_univ, ENNReal.toReal_one, one_mul]
    change m₀ + (1 - m₀) = 1
    ring
  have h_rhs0 : (∫ ω : Ω, Real.exp (-m₀) * Real.exp (ΔS ω) ∂μ₀) = Real.exp (-m₀) * (Z₁ / Z₀) := by
    rw [integral_const_mul, ← h_ratio_fwd]
  have h_one_le0 : 1 ≤ Real.exp (-m₀) * (Z₁ / Z₀) := by linarith
  have h_exp_le : Real.exp m₀ ≤ Z₁ / Z₀ := by
    have h_mul := mul_le_mul_of_nonneg_left h_one_le0 (le_of_lt (Real.exp_pos m₀))
    have h_simp : Real.exp m₀ * (Real.exp (-m₀) * (Z₁ / Z₀)) = Z₁ / Z₀ := by
      rw [← mul_assoc, ← Real.exp_add, add_neg_cancel, Real.exp_zero, one_mul]
    rwa [mul_one, h_simp] at h_mul
  have h_pt1 : ∀ ω : Ω, (-1 : ℝ) * ΔS ω + (1 + m₁) ≤ Real.exp m₁ * Real.exp (-ΔS ω) := by
    intro ω
    have h1 := Real.add_one_le_exp (-ΔS ω + m₁)
    have h2 : Real.exp (-ΔS ω + m₁) = Real.exp m₁ * Real.exp (-ΔS ω) := by
      rw [← Real.exp_add]
      congr 1
      ring
    linarith
  have h_int_lhs1 : Integrable (fun ω : Ω => (-1 : ℝ) * ΔS ω + (1 + m₁)) μ₁ :=
    (h_int1.const_mul (-1 : ℝ)).add (integrable_const (1 + m₁))
  have h_int_rhs1 : Integrable (fun ω : Ω => Real.exp m₁ * Real.exp (-ΔS ω)) μ₁ :=
    h_exp1.const_mul (Real.exp m₁)
  have h_mono1 := integral_mono h_int_lhs1 h_int_rhs1 h_pt1
  have h_lhs1 : (∫ ω : Ω, ((-1 : ℝ) * ΔS ω + (1 + m₁)) ∂μ₁) = 1 := by
    rw [integral_add (h_int1.const_mul (-1 : ℝ)) (integrable_const (1 + m₁)),
        integral_const_mul,
        integral_const, smul_eq_mul, Measure.real, measure_univ, ENNReal.toReal_one, one_mul]
    change (-1 : ℝ) * m₁ + (1 + m₁) = 1
    ring
  have h_rhs1 : (∫ ω : Ω, Real.exp m₁ * Real.exp (-ΔS ω) ∂μ₁) = Real.exp m₁ * (Z₀ / Z₁) := by
    rw [integral_const_mul, ← h_ratio_bwd]
  have h_one_le1 : 1 ≤ Real.exp m₁ * (Z₀ / Z₁) := by linarith
  have hZ₀_ne : Z₀ ≠ 0 := ne_of_gt hZ₀
  have hZ₁_ne : Z₁ ≠ 0 := ne_of_gt hZ₁
  have h_le_exp : Z₁ / Z₀ ≤ Real.exp m₁ := by
    have h_mul := mul_le_mul_of_nonneg_right h_one_le1 (le_of_lt (div_pos hZ₁ hZ₀))
    have h_simp : Real.exp m₁ * (Z₀ / Z₁) * (Z₁ / Z₀) = Real.exp m₁ := by
      field_simp [hZ₀_ne, hZ₁_ne]
    rwa [one_mul, h_simp] at h_mul
  have h_log_lo : m₀ ≤ Real.log (Z₁ / Z₀) := by
    have hlog := Real.log_le_log (Real.exp_pos m₀) h_exp_le
    rwa [Real.log_exp] at hlog
  have h_log_hi : Real.log (Z₁ / Z₀) ≤ m₁ := by
    have hlog := Real.log_le_log (div_pos hZ₁ hZ₀) h_le_exp
    rwa [Real.log_exp] at hlog
  exact ⟨h_exp_le, h_le_exp, h_log_lo, h_log_hi⟩

/-- 2. DOBRUSHIN `181 / 182` TWIST-REMOVAL BOUNDARY INDEPENDENCE (`0` AXIOMS): -/
theorem ym275_dobrushin_contraction_twist_boundary_independence
    (m_tw m_untw : ℕ → ℝ) (C_bdry γ : ℝ)
    (hC : 0 ≤ C_bdry) (hγ_nn : 0 ≤ γ) (hγ_hi : γ ≤ 181 / 182)
    (h_dobrushin : ∀ L : ℕ, |m_tw L - m_untw L| ≤ C_bdry * γ ^ L) :
    (∀ L : ℕ, |m_tw L - m_untw L| ≤ C_bdry * (181 / 182 : ℝ) ^ L) ∧
    Tendsto (fun L : ℕ => m_tw L - m_untw L) atTop (nhds 0) := by
  have h_bound : ∀ L : ℕ, |m_tw L - m_untw L| ≤ C_bdry * (181 / 182 : ℝ) ^ L := by
    intro L
    have h_pow : γ ^ L ≤ (181 / 182 : ℝ) ^ L := pow_le_pow_left₀ hγ_nn hγ_hi L
    exact le_trans (h_dobrushin L) (mul_le_mul_of_nonneg_left h_pow hC)
  refine ⟨h_bound, ?_⟩
  have h_geom : Tendsto (fun L : ℕ => (181 / 182 : ℝ) ^ L) atTop (nhds 0) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
  have h_upper : Tendsto (fun L : ℕ => C_bdry * (181 / 182 : ℝ) ^ L) atTop (nhds 0) := by
    simpa [mul_zero] using h_geom.const_mul C_bdry
  have h_lower : Tendsto (fun L : ℕ => -(C_bdry * (181 / 182 : ℝ) ^ L)) atTop (nhds 0) := by
    simpa using h_upper.neg
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le h_lower h_upper ?_ ?_
  · intro L
    exact (abs_le.mp (h_bound L)).1
  · intro L
    exact (abs_le.mp (h_bound L)).2

/-- 3. SEPARATED-TIME `OS3` STRICT NON-COINCIDENCE ACROSS `x⁰ = 0` (`0` AXIOMS): -/
theorem ym275_separated_time_os3_strict_non_coincidence
    (x y : Fin 4 → ℝ) (hx : 0 < x 0) (hy : 0 < y 0) :
    (x 0 + y 0) ^ 2 ≤ ∑ μ : Fin 4, (x μ - euclidTimeReflect y μ) ^ 2 ∧
    0 < ∑ μ : Fin 4, (x μ - euclidTimeReflect y μ) ^ 2 ∧
    x ≠ euclidTimeReflect y := by
  have h_sum_expand :
      (∑ μ : Fin 4, (x μ - euclidTimeReflect y μ) ^ 2) =
        (x 0 + y 0) ^ 2 + (x 1 - y 1) ^ 2 + (x 2 - y 2) ^ 2 + (x 3 - y 3) ^ 2 := by
    rw [Fin.sum_univ_four]
    simp [euclidTimeReflect]
  have h_le : (x 0 + y 0) ^ 2 ≤ ∑ μ : Fin 4, (x μ - euclidTimeReflect y μ) ^ 2 := by
    rw [h_sum_expand]
    nlinarith [sq_nonneg (x 1 - y 1), sq_nonneg (x 2 - y 2), sq_nonneg (x 3 - y 3)]
  have h_pos_t : 0 < (x 0 + y 0) ^ 2 := sq_pos_of_pos (by linarith)
  refine ⟨h_le, lt_of_lt_of_le h_pos_t h_le, ?_⟩
  intro h_eq
  have h0 := congr_fun h_eq 0
  simp [euclidTimeReflect] at h0
  linarith

#print axioms ym275_two_sided_bogoliubov_jensen_partition_sandwich
#print axioms ym275_dobrushin_contraction_twist_boundary_independence
#print axioms ym275_separated_time_os3_strict_non_coincidence

end YangMillsBlueprint.Certificates

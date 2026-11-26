import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import RiemannBlueprint.PipelineStageL111UDCRung5A4DIsoperimetricCollarAndUniformDLRPeierls

/-!
Pipeline Stage L112 — Hop 105 (Rung 5B / Contract C115): Iterated Multi-Cube DLR Contour Suppression
(`exp(-k * sigma_lg * beta)`), Kotecky-Preiss Pinned Polymer Geometric `tsum` Convergence
(`rPoly <= min(a, r_target)`), and Small-Field `(11 / 24) * theta^2` Quadratic Coercivity.

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.style.emptyLine false

namespace RiemannBlueprint.PipelineStageL112UDCRung5BKoteckyPreissPolymerTreeAndSmallFieldCoercivity

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set

section Rung5BKoteckyPreissAndSmallField

/-- 1. ITERATED DLR CONTOUR MULTIPLICATIVE EXPONENTIAL BOUND:
       When each conditioned mesoscopic large-field cube contributes factor `<= exp(-sigma_lg * beta)`
       (proven uniformly over exterior configurations in Stage `L111`), an `m`-cube contour has
       iterated weight `(exp(-sigma_lg * beta))^m = exp(-(m : R) * (sigma_lg * beta))`! -/
theorem dlr_iterated_contour_exponential_bound
    (p_cube σ_lg β : ℝ) (m : ℕ)
    (hp0 : 0 ≤ p_cube) (hp_exp : p_cube ≤ Real.exp (-(σ_lg * β))) :
    p_cube ^ m ≤ Real.exp (-((m : ℝ) * (σ_lg * β))) := by
  have h1 : p_cube ^ m ≤ (Real.exp (-(σ_lg * β))) ^ m := pow_le_pow_left₀ hp0 hp_exp m
  have h2 : (Real.exp (-(σ_lg * β))) ^ m = Real.exp (-((m : ℝ) * (σ_lg * β))) := by
    rw [← Real.exp_nat_mul]
    congr 1
    ring
  linarith

/-- 2. UNCONDITIONAL KOTECKY-PREISS PINNED POLYMER GEOMETRIC `tsum` CONVERGENCE (`hPoly` OF `YM188`):
       For ANY lattice animal coordination constant `μ_lat >= 1` (`μ_lat = 160` in 4D, independent of `L`),
       Peierls exponent `σ_lg > 0`, Kotecky-Preiss weight `a > 0`, and target remainder ceiling
       `r_target > 0` (such as `r_target = (1/2) * (absFPara - deltaFDiam)` in `YM188`), there exists
       an EXPLICIT `L`-INDEPENDENT threshold `β_KP > 0` such that for ALL `β >= β_KP`:
       (a) Per-cube weighted ratio `q := μ_lat * exp(-(σ_lg * β - a))` satisfies `0 < q < 1` (`q <= 1/2`),
       (b) The pinned polymer series `fun m : N => q ^ (m + 1)` is `Summable`, and
       (c) `∑' m : N, q ^ (m + 1) <= min a r_target` (discharging both Kotecky-Preiss `< a` and `YM188` `hPoly`)! -/
theorem kotecky_preiss_pinned_polymer_tsum_convergence
    (μ_lat σ_lg a r_target : ℝ)
    (hμ : 1 ≤ μ_lat) (hσ : 0 < σ_lg) (ha : 0 < a) (hr : 0 < r_target) :
    ∃ β_KP : ℝ, 0 < β_KP ∧ ∀ β : ℝ, β_KP ≤ β →
      let q := μ_lat * Real.exp (-(σ_lg * β - a))
      0 < q ∧ q ≤ 1 / 2 ∧
      Summable (fun m : ℕ => q ^ (m + 1)) ∧
      (∑' m : ℕ, q ^ (m + 1)) ≤ min a r_target := by
  let δ_cap : ℝ := min (1 / 2) (min a r_target / 2)
  have hmin_pos : 0 < min a r_target := lt_min ha hr
  have hδ_pos : 0 < δ_cap := lt_min (by norm_num) (by positivity)
  have hμ_pos : 0 < μ_lat := lt_of_lt_of_le zero_lt_one hμ
  let β_KP : ℝ := (a + Real.log (μ_lat / δ_cap)) / σ_lg + 1
  have h_ratio_gt1 : 1 < μ_lat / δ_cap := by
    have hδ_le : δ_cap ≤ 1 / 2 := min_le_left _ _
    have h1 : δ_cap < μ_lat := by linarith
    exact (one_lt_div hδ_pos).mpr h1
  have hlog_pos : 0 < Real.log (μ_lat / δ_cap) := Real.log_pos h_ratio_gt1
  have hβ_KP_pos : 0 < β_KP := by dsimp [β_KP]; positivity
  refine ⟨β_KP, hβ_KP_pos, ?_⟩
  intro β hβ
  dsimp only
  let q := μ_lat * Real.exp (-(σ_lg * β - a))
  have hq_pos : 0 < q := mul_pos hμ_pos (Real.exp_pos _)
  have h_arg_ge : Real.log (μ_lat / δ_cap) ≤ σ_lg * β - a := by
    have hβ_gt : (a + Real.log (μ_lat / δ_cap)) / σ_lg ≤ β := by
      dsimp [β_KP] at hβ
      linarith
    have hm := (div_le_iff₀ hσ).mp hβ_gt
    linarith
  have h_exp_le : Real.exp (-(σ_lg * β - a)) ≤ δ_cap / μ_lat := by
    have h1 : -(σ_lg * β - a) ≤ -Real.log (μ_lat / δ_cap) := by linarith
    have h2 := Real.exp_le_exp.mpr h1
    have h3 : Real.exp (-Real.log (μ_lat / δ_cap)) = δ_cap / μ_lat := by
      rw [Real.exp_neg, Real.exp_log (div_pos hμ_pos hδ_pos), inv_div]
    linarith
  have hq_le_δ : q ≤ δ_cap := by
    dsimp [q]
    have hm := mul_le_mul_of_nonneg_left h_exp_le (le_of_lt hμ_pos)
    have hc : μ_lat * (δ_cap / μ_lat) = δ_cap := mul_div_cancel₀ δ_cap (ne_of_gt hμ_pos)
    linarith
  have hq_le_half : q ≤ 1 / 2 := le_trans hq_le_δ (min_le_left _ _)
  have hq_lt1 : q < 1 := by linarith
  have h_sum_geom : Summable (fun m : ℕ => q ^ m) := summable_geometric_of_lt_one (le_of_lt hq_pos) hq_lt1
  have h_fn_eq : (fun m : ℕ => q ^ (m + 1)) = (fun m : ℕ => q * q ^ m) := by
    funext m; ring
  have h_summable : Summable (fun m : ℕ => q ^ (m + 1)) := by
    rw [h_fn_eq]
    exact h_sum_geom.mul_left q
  have h_tsum_val : (∑' m : ℕ, q ^ (m + 1)) = q / (1 - q) := by
    rw [h_fn_eq, tsum_mul_left, tsum_geometric_of_lt_one (le_of_lt hq_pos) hq_lt1]
    ring
  have h_tsum_le_2q : q / (1 - q) ≤ 2 * q := by
    have h1mq_pos : 0 < 1 - q := by linarith
    rw [div_le_iff₀ h1mq_pos]
    nlinarith
  have h2δ_le : 2 * δ_cap ≤ min a r_target := by
    have hle : δ_cap ≤ min a r_target / 2 := min_le_right _ _
    linarith
  refine ⟨hq_pos, hq_le_half, h_summable, ?_⟩
  rw [h_tsum_val]
  linarith

/-- 3. UNCONDITIONAL REAL TRIGONOMETRIC SMALL-FIELD `(11 / 24) * θ^2` QUADRATIC COERCIVITY:
       Via half-angle identity `1 - cos θ = 2 * sin^2(θ / 2)` and `Real.sin_gt_sub_cube`:
       (a) For ALL `θ : R`, `0 <= 1 - Real.cos θ <= θ^2 / 2`;
       (b) For ALL `θ : R` in the small-field neighborhood `|θ| <= 1`,
           `(11 / 24) * θ^2 <= (529 / 1152) * θ^2 <= 1 - Real.cos θ`! -/
theorem small_field_real_cos_quadratic_coercivity :
    (∀ θ : ℝ, 0 ≤ 1 - Real.cos θ ∧ 1 - Real.cos θ ≤ θ ^ 2 / 2) ∧
    (∀ θ : ℝ, |θ| ≤ 1 → (11 / 24 : ℝ) * θ ^ 2 ≤ 1 - Real.cos θ) := by
  have h_half_id : ∀ θ : ℝ, 1 - Real.cos θ = 2 * (Real.sin (|θ| / 2)) ^ 2 := by
    intro θ
    have h2 : 2 * (|θ| / 2) = |θ| := by ring
    calc 1 - Real.cos θ
      _ = 1 - Real.cos |θ| := by rw [Real.cos_abs]
      _ = 1 - Real.cos (2 * (|θ| / 2)) := by rw [h2]
      _ = 1 - (2 * (Real.cos (|θ| / 2)) ^ 2 - 1) := by rw [Real.cos_two_mul]
      _ = 2 * (1 - (Real.cos (|θ| / 2)) ^ 2) := by ring
      _ = 2 * (Real.sin (|θ| / 2)) ^ 2 := by rw [Real.sin_sq]
  refine ⟨fun θ => ?_, fun θ hθ => ?_⟩
  · refine ⟨by linarith [Real.cos_le_one θ], ?_⟩
    rw [h_half_id θ]
    have habs : |Real.sin (|θ| / 2)| ≤ |(|θ| / 2)| := Real.abs_sin_le_abs
    have hsq : (Real.sin (|θ| / 2)) ^ 2 ≤ (|θ| / 2) ^ 2 := by
      have hm := pow_le_pow_left₀ (abs_nonneg _) habs 2
      rw [sq_abs, sq_abs] at hm
      exact hm
    have hsq_th : (|θ| / 2) ^ 2 = θ ^ 2 / 4 := by
      calc (|θ| / 2) ^ 2 = (|θ| ^ 2) / 4 := by ring
        _ = θ ^ 2 / 4 := by rw [sq_abs]
    linarith
  · by_cases h0 : θ = 0
    · subst h0; simp
    · rw [h_half_id θ]
      have hx_pos : 0 < |θ| / 2 := div_pos (abs_pos.mpr h0) zero_lt_two
      have hx_le : |θ| / 2 ≤ 1 / 2 := by linarith
      have h_sin_gt := Real.sin_gt_sub_cube hx_pos
      have hx2_le : (|θ| / 2) ^ 2 ≤ 1 / 4 := by nlinarith
      have h_lin_lb : (23 / 24 : ℝ) * (|θ| / 2) ≤ |θ| / 2 - (|θ| / 2) ^ 3 / 6 := by nlinarith
      have h_sin_ge : (23 / 24 : ℝ) * (|θ| / 2) ≤ Real.sin (|θ| / 2) := le_trans h_lin_lb (le_of_lt h_sin_gt)
      have h_lhs_nn : 0 ≤ (23 / 24 : ℝ) * (|θ| / 2) := by positivity
      have h_sq_ge : ((23 / 24 : ℝ) * (|θ| / 2)) ^ 2 ≤ (Real.sin (|θ| / 2)) ^ 2 :=
        pow_le_pow_left₀ h_lhs_nn h_sin_ge 2
      have h_expand : 2 * (((23 / 24 : ℝ) * (|θ| / 2)) ^ 2) = (529 / 1152 : ℝ) * (|θ| ^ 2) := by ring
      rw [sq_abs] at h_expand
      have h529 : (11 / 24 : ℝ) * θ ^ 2 ≤ (529 / 1152 : ℝ) * θ ^ 2 := by
        have hsq0 : 0 ≤ θ ^ 2 := sq_nonneg θ
        nlinarith
      linarith

end Rung5BKoteckyPreissAndSmallField

end RiemannBlueprint.PipelineStageL112UDCRung5BKoteckyPreissPolymerTreeAndSmallFieldCoercivity

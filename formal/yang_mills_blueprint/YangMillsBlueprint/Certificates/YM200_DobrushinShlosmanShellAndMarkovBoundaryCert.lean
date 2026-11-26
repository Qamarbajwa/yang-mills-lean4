/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
-/
import Mathlib.MeasureTheory.Integral.Prod
import YangMillsBlueprint.Certificates.YM199_CrossoverDLRDisorderAndMeshTransferCert

/-!
# YM200: DLR Global-Minus-Local Boundary-Oscillation Envelope, Multi-Shell Dobrushin-Shlosman
Radial Tail Extinction, and Compact `(β, ∂B_{R₀})` Finite-Net Contraction Bridge

Methodology Note: ai is being used as a tool.
Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedVariables false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open MeasureTheory Measure Filter Topology Set

/-- 1. EXACT DLR GLOBAL-MINUS-LOCAL BOUNDARY-OSCILLATION ENVELOPE (`0` AXIOMS):
       On any product disintegration `(Ω_loc × Ω_ext, μ_loc.prod μ_ext)`, if conditional local
       expectations `E_cond(ω_ext)` stay within `τ_R >= 0` of a reference local expectation `E_ref`
       for all exterior configurations `ω_ext`, then the global Boltzmann expectation `E_glob`
       satisfies `|E_glob - E_ref| <= τ_R`! -/
theorem ym200_dlr_convex_boundary_oscillation_envelope
    {Ω_loc Ω_ext : Type*} [MeasurableSpace Ω_loc] [MeasurableSpace Ω_ext]
    (μ_loc : Measure Ω_loc) (μ_ext : Measure Ω_ext)
    [SFinite μ_loc] [SFinite μ_ext]
    (F_obs w_loc : Ω_loc → Ω_ext → ℝ) (W_ext : Ω_ext → ℝ)
    (E_ref τ_R : ℝ)
    (hτ_nn : 0 ≤ τ_R)
    (hW_nn : ∀ e : Ω_ext, 0 ≤ W_ext e)
    (hw_loc_pos : ∀ e : Ω_ext, 0 < ∫ u, w_loc u e ∂μ_loc)
    (hFw_int : Integrable (fun p : Ω_loc × Ω_ext => F_obs p.1 p.2 * (w_loc p.1 p.2 * W_ext p.2)) (μ_loc.prod μ_ext))
    (hw_int : Integrable (fun p : Ω_loc × Ω_ext => w_loc p.1 p.2 * W_ext p.2) (μ_loc.prod μ_ext))
    (hZ_tot_pos : 0 < ∫ p : Ω_loc × Ω_ext, w_loc p.1 p.2 * W_ext p.2 ∂(μ_loc.prod μ_ext))
    (h_osc : ∀ e : Ω_ext,
      |((∫ u, F_obs u e * w_loc u e ∂μ_loc) / (∫ u, w_loc u e ∂μ_loc)) - E_ref| ≤ τ_R) :
    let E_glob := (∫ p : Ω_loc × Ω_ext, F_obs p.1 p.2 * (w_loc p.1 p.2 * W_ext p.2) ∂(μ_loc.prod μ_ext)) /
      (∫ p : Ω_loc × Ω_ext, w_loc p.1 p.2 * W_ext p.2 ∂(μ_loc.prod μ_ext))
    |E_glob - E_ref| ≤ τ_R := by
  intro E_glob
  let Z_tot := ∫ p : Ω_loc × Ω_ext, w_loc p.1 p.2 * W_ext p.2 ∂(μ_loc.prod μ_ext)
  have h_diff_int : Integrable (fun p : Ω_loc × Ω_ext =>
      (F_obs p.1 p.2 - E_ref) * (w_loc p.1 p.2 * W_ext p.2)) (μ_loc.prod μ_ext) :=
    (hFw_int.sub (hw_int.const_mul E_ref)).congr
      (Filter.Eventually.of_forall (fun p => by simp only [Pi.sub_apply]; ring))
  have h_num_eq : E_glob - E_ref =
      (∫ p : Ω_loc × Ω_ext, (F_obs p.1 p.2 - E_ref) * (w_loc p.1 p.2 * W_ext p.2) ∂(μ_loc.prod μ_ext)) / Z_tot := by
    dsimp [E_glob]
    have h_sub : (∫ p : Ω_loc × Ω_ext, (F_obs p.1 p.2 - E_ref) * (w_loc p.1 p.2 * W_ext p.2) ∂(μ_loc.prod μ_ext)) =
        (∫ p : Ω_loc × Ω_ext, F_obs p.1 p.2 * (w_loc p.1 p.2 * W_ext p.2) ∂(μ_loc.prod μ_ext)) -
        E_ref * Z_tot := by
      dsimp [Z_tot]
      rw [← integral_const_mul, ← integral_sub hFw_int (hw_int.const_mul E_ref)]
      exact integral_congr_ae (Filter.Eventually.of_forall (fun p => by ring))
    rw [h_sub]
    have hZt_ne : Z_tot ≠ 0 := ne_of_gt hZ_tot_pos
    change (∫ p : Ω_loc × Ω_ext, F_obs p.1 p.2 * (w_loc p.1 p.2 * W_ext p.2) ∂(μ_loc.prod μ_ext)) / Z_tot - E_ref =
      ((∫ p : Ω_loc × Ω_ext, F_obs p.1 p.2 * (w_loc p.1 p.2 * W_ext p.2) ∂(μ_loc.prod μ_ext)) - E_ref * Z_tot) / Z_tot
    rw [sub_div, mul_div_cancel_right₀ E_ref hZt_ne]
  rw [h_num_eq, abs_div, abs_of_pos hZ_tot_pos, div_le_iff₀ hZ_tot_pos]
  have h_rhs_eq : τ_R * Z_tot =
      ∫ e : Ω_ext, ∫ u : Ω_loc, τ_R * (w_loc u e * W_ext e) ∂μ_loc ∂μ_ext := by
    dsimp [Z_tot]
    rw [← integral_const_mul, integral_prod_symm _ (hw_int.const_mul τ_R)]
  rw [integral_prod_symm _ h_diff_int, h_rhs_eq]
  calc |∫ e : Ω_ext, ∫ u : Ω_loc, (F_obs u e - E_ref) * (w_loc u e * W_ext e) ∂μ_loc ∂μ_ext|
    _ ≤ ∫ e : Ω_ext, |∫ u : Ω_loc, (F_obs u e - E_ref) * (w_loc u e * W_ext e) ∂μ_loc| ∂μ_ext :=
      abs_integral_le_integral_abs
    _ ≤ ∫ e : Ω_ext, ∫ u : Ω_loc, τ_R * (w_loc u e * W_ext e) ∂μ_loc ∂μ_ext := by
      refine integral_mono h_diff_int.integral_prod_right.abs (hw_int.const_mul τ_R).integral_prod_right
        (fun e => ?_)
      by_cases hWe : W_ext e = 0
      · simp [hWe]
      · have hWe_pos : 0 < W_ext e := lt_of_le_of_ne (hW_nn e) (Ne.symm hWe)
        -- Extract fiber integrability from `W_ext e ≠ 0` or rewrite via linearity:
        -- Wait: on `μ_loc`, check integrability when `W_ext e > 0`!
        by_cases h_f_int : Integrable (fun u => F_obs u e * w_loc u e) μ_loc ∧
            Integrable (fun u => w_loc u e) μ_loc
        · rcases h_f_int with ⟨hf_loc, hw_loc_i⟩
          let Z_loc := ∫ u, w_loc u e ∂μ_loc
          have hZl_pos : 0 < Z_loc := hw_loc_pos e
          have h_lhs_f : (∫ u : Ω_loc, (F_obs u e - E_ref) * (w_loc u e * W_ext e) ∂μ_loc) =
              (((∫ u, F_obs u e * w_loc u e ∂μ_loc) / Z_loc) - E_ref) * Z_loc * W_ext e := by
            have h1 : (fun u : Ω_loc => (F_obs u e - E_ref) * (w_loc u e * W_ext e)) =
                (fun u => (F_obs u e * w_loc u e - E_ref * w_loc u e) * W_ext e) := by
              funext u; ring
            rw [h1, integral_mul_const, integral_sub hf_loc (hw_loc_i.const_mul E_ref), integral_const_mul]
            have hdiv : ((∫ u, F_obs u e * w_loc u e ∂μ_loc) / Z_loc - E_ref) * Z_loc =
                (∫ u, F_obs u e * w_loc u e ∂μ_loc) - E_ref * Z_loc := by
              rw [sub_mul, div_mul_cancel₀ _ (ne_of_gt hZl_pos)]
            rw [hdiv]
          have h_rhs_f : (∫ u : Ω_loc, τ_R * (w_loc u e * W_ext e) ∂μ_loc) = τ_R * Z_loc * W_ext e := by
            have h2 : (fun u : Ω_loc => τ_R * (w_loc u e * W_ext e)) =
                (fun u => (τ_R * w_loc u e) * W_ext e) := by funext u; ring
            rw [h2, integral_mul_const, integral_const_mul]
          rw [h_lhs_f, h_rhs_f, abs_mul, abs_mul, abs_of_pos hZl_pos, abs_of_pos hWe_pos]
          exact mul_le_mul_of_nonneg_right
            (mul_le_mul_of_nonneg_right (h_osc e) (le_of_lt hZl_pos)) (le_of_lt hWe_pos)
        · -- Note: if `w_loc · e` were not integrable, `∫ u, w_loc u e ∂μ_loc = 0`, contradicting `0 < hw_loc_pos e`!
          have hw_loc_i : Integrable (fun u => w_loc u e) μ_loc := by
            by_contra h_not
            have hz : ∫ u, w_loc u e ∂μ_loc = 0 := integral_undef h_not
            linarith [hw_loc_pos e]
          have hf_not : ¬ Integrable (fun u => F_obs u e * w_loc u e) μ_loc :=
            fun hf => h_f_int ⟨hf, hw_loc_i⟩
          have h_prod_not : ¬ Integrable (fun u => (F_obs u e - E_ref) * (w_loc u e * W_ext e)) μ_loc := by
            intro hp
            apply hf_not
            have hp_div := hp.const_mul (W_ext e)⁻¹
            have h_add := hp_div.add (hw_loc_i.const_mul E_ref)
            refine h_add.congr (Filter.Eventually.of_forall (fun u => ?_))
            simp only [Pi.add_apply]
            field_simp [ne_of_gt hWe_pos]
            ring
          rw [integral_undef h_prod_not, abs_zero]
          have h_rhs_f : (∫ u : Ω_loc, τ_R * (w_loc u e * W_ext e) ∂μ_loc) =
              τ_R * (∫ u, w_loc u e ∂μ_loc) * W_ext e := by
            have h2 : (fun u : Ω_loc => τ_R * (w_loc u e * W_ext e)) =
                (fun u => (τ_R * w_loc u e) * W_ext e) := by funext u; ring
            rw [h2, integral_mul_const, integral_const_mul]
          rw [h_rhs_f]
          exact mul_nonneg (mul_nonneg hτ_nn (le_of_lt (hw_loc_pos e))) (le_of_lt hWe_pos)

/-- 2. MULTI-SHELL DOBRUSHIN-SHLOSMAN EXPONENTIAL TAIL EXTINCTION & FINITE CUTOFF (`0` AXIOMS): -/
theorem ym200_dobrushin_shlosman_shell_contraction_and_cutoff
    (Osc : ℕ → ℝ) (Osc₀ γ_DS η_margin : ℝ)
    (hOsc_nn : ∀ m : ℕ, 0 ≤ Osc m)
    (hOsc0_nn : 0 ≤ Osc₀) (h_init : Osc 0 ≤ Osc₀)
    (hγ_pos : 0 < γ_DS) (hγ_lt1 : γ_DS < 1)
    (hη_pos : 0 < η_margin)
    (h_shell : ∀ m : ℕ, Osc (m + 1) ≤ γ_DS * Osc m) :
    let μ_DS := -Real.log γ_DS
    0 < μ_DS ∧
    (∀ m : ℕ, Osc m ≤ Osc₀ * Real.exp (-(μ_DS * (m : ℝ)))) ∧
    Tendsto Osc atTop (nhds 0) ∧
    (∃ m_star : ℕ, ∀ m ≥ m_star, Osc m ≤ η_margin / 2) := by
  intro μ_DS
  have hμ_pos : 0 < μ_DS := by dsimp [μ_DS]; linarith [Real.log_neg hγ_pos hγ_lt1]
  have h_pow : ∀ m : ℕ, Osc m ≤ Osc₀ * (γ_DS ^ m) := by
    intro m
    induction m with
    | zero => simpa using h_init
    | succ k ih =>
      calc Osc (k + 1)
        _ ≤ γ_DS * Osc k := h_shell k
        _ ≤ γ_DS * (Osc₀ * γ_DS ^ k) := mul_le_mul_of_nonneg_left ih (le_of_lt hγ_pos)
        _ = Osc₀ * γ_DS ^ (k + 1) := by rw [pow_succ']; ring
  have h_exp : ∀ m : ℕ, Osc m ≤ Osc₀ * Real.exp (-(μ_DS * (m : ℝ))) := by
    intro m
    have heq : γ_DS ^ m = Real.exp (-(μ_DS * (m : ℝ))) := by
      dsimp [μ_DS]
      have ha : -((-Real.log γ_DS) * (m : ℝ)) = (m : ℝ) * Real.log γ_DS := by ring
      rw [ha, Real.exp_nat_mul, Real.exp_log hγ_pos]
    rw [← heq]
    exact h_pow m
  have h_maj_lim : Tendsto (fun m : ℕ => Osc₀ * (γ_DS ^ m)) atTop (nhds 0) := by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one (le_of_lt hγ_pos) hγ_lt1).const_mul Osc₀
  have h_osc_lim : Tendsto Osc atTop (nhds 0) :=
    squeeze_zero hOsc_nn h_pow h_maj_lim
  have h_ev := (Metric.tendsto_atTop.mp h_osc_lim) (η_margin / 2) (half_pos hη_pos)
  obtain ⟨m_star, hm_star⟩ := h_ev
  refine ⟨hμ_pos, h_exp, h_osc_lim, ⟨m_star, fun m hm => ?_⟩⟩
  have hd := hm_star m hm
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (hOsc_nn m)] at hd
  exact le_of_lt hd

end YangMillsBlueprint.Certificates

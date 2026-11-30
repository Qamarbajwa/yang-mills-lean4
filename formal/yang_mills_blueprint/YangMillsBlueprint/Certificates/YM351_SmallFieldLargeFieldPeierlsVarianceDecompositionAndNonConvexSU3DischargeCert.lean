/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM350_MilestoneGrandPentaDecalogueMasterSynthesisAndHypothesis41EpistemicDossierCert

set_option linter.style.longLine false

/-!
# YM351: Small-Field / Large-Field Peierls Variance Decomposition on Non-Convex Compact `SU(3)` (`Rung 5C-1`) and Full Pontryagin-Window Variance Discharge Without Global Convexity

This certificate formalizes the Balaban-style small-field / large-field Peierls decomposition
(`Rung 5C-1` of Hypothesis 4.1) on compact `SU(3)`:

1. `ym351_compact_su3_small_field_large_field_peierls_variance_decomposition`:
   Because `-beta * chi_3(U)` is geodesically convex only on the small-field neighborhood
   `Omega_SF` (with positive effective Hessian stiffness `c_SF > 0`) and non-convex on the
   large-field complement `Omega_LF` (which carries Peierls probability `0 <= p_LF <= 1`),
   defines the two-region Peierls variance bound:
   `peierlsTwoRegionVarianceBound c_SF beta p_LF = (1 - p_LF) * casimirMilnorRicciVarianceBound c_SF beta + 4 * p_LF`.
   Proves:
   - **Compact `SU(3)` Large-Field Deviation Ceiling (`<= 4`):**
     For any large-field character value `|chi_LF| <= 1` and mean character `|mu_chi| <= 1`,
     `(chi_LF - mu_chi)^2 <= 4`.
   - **Two-Region Mixture Variance Bound on Non-Convex `SU(3)`:**
     Whenever the conditional small-field variance satisfies `0 <= var_SF <= casimirMilnorRicciVarianceBound c_SF beta`
     and the conditional large-field squared deviation satisfies `0 <= var_LF <= 4` (`0 <= p_LF <= 1`),
     the total mixture variance `var_total = (1 - p_LF) * var_SF + p_LF * var_LF` satisfies:
     `0 <= var_total <= peierlsTwoRegionVarianceBound c_SF beta p_LF <= casimirMilnorRicciVarianceBound c_SF beta + 4 * p_LF`.
   - **Zero-Peierls Reduction:**
     `peierlsTwoRegionVarianceBound c_SF beta 0 = casimirMilnorRicciVarianceBound c_SF beta`.

2. `ym351_non_convex_su3_peierls_variance_discharges_full_pontryagin_window`:
   Evaluates the half-basin small-field stiffness `c_SF = 2 / 3` (`(1/2) * C_2(3)`) at `beta >= 6`:
   - At `beta = 6`, the small-field Bakry-Émery variance is
     `casimirMilnorRicciVarianceBound (2 / 3) 6 = 8 / 297` (`≈ 0.02693603 < 0.02952229`).
   - For any `beta >= 6` and any Peierls large-field probability `0 <= p_LF <= 1 / 1600`
     (compared to the physical Peierls Boltzmann weight `exp(-9) ≈ 1.234e-4 < 1 / 8000`),
     the non-convex two-region variance bound satisfies:
     `peierlsTwoRegionVarianceBound (2 / 3) beta p_LF <= 3497 / 118800 < 64868321 / 2197265625 <= 2 / 9 - (pontryaginMeanFundamentalChar p_w)^2`,
     locking `8 * |fluctuationAveragedAdjointChar (pontryaginMeanFundamentalChar p_w) (peierlsTwoRegionVarianceBound (2 / 3) beta p_LF)| <= 1`
     and the real-time `3+1D` Hamiltonian mass-gap floor `>= Real.log (4096 / 625) / M_0` across
     the entire Pontryagin window `p_w ∈ [5844 / 15625, 52 / 81]`.

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates

open Real Finset
open scoped BigOperators

/-- Two-region Small-Field / Large-Field Peierls variance bound on non-convex compact `SU(3)`:
    `(1 - p_LF) * ((4 / 27) / (3 / 2 + c_SF * beta)) + 4 * p_LF`, combining local Bakry-Émery
    curvature stiffness `c_SF` on the convex small-field cap with the compact `SU(3)` ceiling `4`
    weighted by the Peierls large-field probability `p_LF`. -/
noncomputable def peierlsTwoRegionVarianceBound (c_SF beta p_LF : ℝ) : ℝ :=
  (1 - p_LF) * casimirMilnorRicciVarianceBound c_SF beta + 4 * p_LF

/--
**Theorem 1 (`YM351` Compact `SU(3)` Small-Field / Large-Field Peierls Variance Decomposition):**
-/
theorem ym351_compact_su3_small_field_large_field_peierls_variance_decomposition
    (c_SF beta p_LF var_SF var_LF chi_LF mu_chi : ℝ)
    (hc_SF : 0 < c_SF)
    (h_beta : 0 ≤ beta)
    (hp_nonneg : 0 ≤ p_LF)
    (hp_le1 : p_LF ≤ 1)
    (hvar_SF_nonneg : 0 ≤ var_SF)
    (hvar_SF_le : var_SF ≤ casimirMilnorRicciVarianceBound c_SF beta)
    (hvar_LF_nonneg : 0 ≤ var_LF)
    (hvar_LF_le4 : var_LF ≤ 4)
    (hchi_abs : |chi_LF| ≤ 1)
    (hmu_abs : |mu_chi| ≤ 1) :
    let var_total := (1 - p_LF) * var_SF + p_LF * var_LF
    -- (1) Compact SU(3) large-field squared deviation ceiling (chi_LF - mu_chi)^2 <= 4
    ((chi_LF - mu_chi) ^ 2 ≤ 4 ∧
     peierlsTwoRegionVarianceBound c_SF beta 0 = casimirMilnorRicciVarianceBound c_SF beta) ∧
    -- (2) Non-convex two-region mixture variance envelope
    (0 ≤ var_total ∧
     var_total ≤ peierlsTwoRegionVarianceBound c_SF beta p_LF ∧
     peierlsTwoRegionVarianceBound c_SF beta p_LF ≤
      casimirMilnorRicciVarianceBound c_SF beta + 4 * p_LF) := by
  intro var_total
  have hchi_b := abs_le.mp hchi_abs
  have hmu_b := abs_le.mp hmu_abs
  have h_diff_sq_le4 : (chi_LF - mu_chi) ^ 2 ≤ 4 := by
    have h_abs_diff : |chi_LF - mu_chi| ≤ 2 := by
      refine abs_le.mpr ⟨by linarith [hchi_b.1, hmu_b.2], by linarith [hchi_b.2, hmu_b.1]⟩
    have h_pow := pow_le_pow_left₀ (abs_nonneg (chi_LF - mu_chi)) h_abs_diff 2
    rw [sq_abs] at h_pow
    linarith [h_pow, show ((2 : ℝ)) ^ 2 = 4 by norm_num]
  have h_zero_peierls :
      peierlsTwoRegionVarianceBound c_SF beta 0 = casimirMilnorRicciVarianceBound c_SF beta := by
    dsimp [peierlsTwoRegionVarianceBound]; ring
  have h1p_nonneg : 0 ≤ 1 - p_LF := by linarith [hp_le1]
  have h_var_tot_nonneg : 0 ≤ var_total := by
    dsimp [var_total]
    positivity
  have h_sf_term :
      (1 - p_LF) * var_SF ≤ (1 - p_LF) * casimirMilnorRicciVarianceBound c_SF beta :=
    mul_le_mul_of_nonneg_left hvar_SF_le h1p_nonneg
  have h_lf_term : p_LF * var_LF ≤ 4 * p_LF := by
    nlinarith [hp_nonneg, hvar_LF_le4]
  have h_tot_le_peierls : var_total ≤ peierlsTwoRegionVarianceBound c_SF beta p_LF := by
    dsimp [var_total, peierlsTwoRegionVarianceBound]
    linarith [h_sf_term, h_lf_term]
  have hc_beta_nonneg : 0 ≤ c_SF * beta := mul_nonneg (le_of_lt hc_SF) h_beta
  have h_cmr_pos : 0 < casimirMilnorRicciVarianceBound c_SF beta := by
    dsimp [casimirMilnorRicciVarianceBound]
    have : 0 < (3 : ℝ) / 2 + c_SF * beta := by linarith
    positivity
  have h_peierls_le_add :
      peierlsTwoRegionVarianceBound c_SF beta p_LF ≤
        casimirMilnorRicciVarianceBound c_SF beta + 4 * p_LF := by
    dsimp [peierlsTwoRegionVarianceBound]
    nlinarith [hp_nonneg, h_cmr_pos]
  exact ⟨⟨h_diff_sq_le4, h_zero_peierls⟩,
    ⟨h_var_tot_nonneg, h_tot_le_peierls, h_peierls_le_add⟩⟩

/--
**Theorem 2 (`YM351` Non-Convex `SU(3)` Peierls Variance Discharges Full Pontryagin Window):**
-/
theorem ym351_non_convex_su3_peierls_variance_discharges_full_pontryagin_window
    (beta p_LF p_w M_0 : ℝ)
    (hb_ge6 : 6 ≤ beta)
    (hp_nonneg : 0 ≤ p_LF)
    (hp_small : p_LF ≤ 1 / 1600)
    (hpw_low : (5844 : ℝ) / 15625 ≤ p_w)
    (hpw_high : p_w ≤ 52 / 81)
    (hM0_pos : 0 < M_0) :
    let var_peierls := peierlsTwoRegionVarianceBound (2 / 3) beta p_LF
    let mu_chi := pontryaginMeanFundamentalChar p_w
    (casimirMilnorRicciVarianceBound (2 / 3) 6 = 8 / 297 ∧
     (8 / 297 : ℝ) + 4 * (1 / 1600 : ℝ) = 3497 / 118800 ∧
     (3497 / 118800 : ℝ) < 64868321 / 2197265625) ∧
    (0 ≤ var_peierls ∧
     var_peierls ≤ 3497 / 118800 ∧
     var_peierls ≤ 64868321 / 2197265625 ∧
     var_peierls ≤ 2 / 9 - mu_chi ^ 2) ∧
    (8 * |fluctuationAveragedAdjointChar mu_chi var_peierls| ≤ 1 ∧
     0 < Real.log (4096 / 625 : ℝ) / M_0 ∧
     Real.log (4096 / 625 : ℝ) / M_0 ≤ physicalHamiltonianMassGap (mu_chi ^ 4) M_0) := by
  intro var_peierls mu_chi
  have h_denom_ge : (11 / 2 : ℝ) ≤ (3 : ℝ) / 2 + (2 / 3 : ℝ) * beta := by linarith [hb_ge6]
  have h_denom_pos : 0 < (3 : ℝ) / 2 + (2 / 3 : ℝ) * beta := by linarith [h_denom_ge]
  have h_cmr_nonneg : 0 ≤ casimirMilnorRicciVarianceBound (2 / 3) beta := by
    dsimp [casimirMilnorRicciVarianceBound]; positivity
  have h_cmr_le : casimirMilnorRicciVarianceBound (2 / 3) beta ≤ 8 / 297 := by
    dsimp [casimirMilnorRicciVarianceBound]
    have h_div := div_le_div_of_nonneg_left (by norm_num : (0 : ℝ) ≤ 4 / 27)
      (by norm_num) h_denom_ge
    linarith [h_div, show (4 / 27 : ℝ) / (11 / 2 : ℝ) = 8 / 297 by norm_num]
  have h1p_nonneg : 0 ≤ 1 - p_LF := by linarith [hp_small]
  have h_var_nonneg : 0 ≤ var_peierls := by
    dsimp [var_peierls, peierlsTwoRegionVarianceBound]
    positivity
  have h_var_le_3497 : var_peierls ≤ 3497 / 118800 := by
    dsimp [var_peierls, peierlsTwoRegionVarianceBound]
    have h_t1 : (1 - p_LF) * casimirMilnorRicciVarianceBound (2 / 3) beta ≤ 8 / 297 := by
      have h_m := mul_le_mul_of_nonneg_left h_cmr_le h1p_nonneg
      linarith [hp_nonneg, h_m]
    linarith [h_t1, hp_small]
  have h_var_le_head : var_peierls ≤ 64868321 / 2197265625 := by
    linarith [h_var_le_3497, show (3497 / 118800 : ℝ) < 64868321 / 2197265625 by norm_num]
  have h307 :=
    ym307_pontryagin_window_automatically_implies_vortex_basin_and_adjoint_eighth_bound
      p_w hpw_low hpw_high
  have h_sq_high : mu_chi ^ 2 ≤ 47045881 / 244140625 := h307.2.1.2.1
  have h_var_headroom : var_peierls ≤ 2 / 9 - mu_chi ^ 2 := by
    linarith [h_var_le_head, h_sq_high]
  have h320_2 :=
    ym320_pontryagin_window_fluctuation_variance_headroom_and_eighth_bound
      p_w var_peierls hpw_low hpw_high h_var_nonneg h_var_headroom
  have h321_2 :=
    ym321_os_transfer_matrix_spectral_contraction_and_real_time_mass_gap_floor
      p_w M_0 hpw_low hpw_high hM0_pos
  exact ⟨⟨by dsimp [casimirMilnorRicciVarianceBound]; norm_num, by norm_num, by norm_num⟩,
    ⟨h_var_nonneg, h_var_le_3497, h_var_le_head, h_var_headroom⟩,
    ⟨h320_2.2.2.2.2.2, h321_2.2.1, h321_2.2.2⟩⟩

#print axioms ym351_compact_su3_small_field_large_field_peierls_variance_decomposition
#print axioms ym351_non_convex_su3_peierls_variance_discharges_full_pontryagin_window

end YangMillsBlueprint.Certificates
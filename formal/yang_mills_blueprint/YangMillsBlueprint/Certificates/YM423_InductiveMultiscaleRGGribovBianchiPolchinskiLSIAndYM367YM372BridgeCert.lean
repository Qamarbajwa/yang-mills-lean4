/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM422_FinNModesOSReflectionGramMatrixAndCasimirSpectralLifetimeSumBridgeCert

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates.YM423

open Real Finset
open scoped BigOperators

/-!
# YM423: Inductive Multiscale RG Partial-Sum Reserve & `YM367`/`YM372` Bianchi–Zwanziger–Gribov Bridge
1. Proves inductively over `K : ℕ` that the exact finite geometric partial sum
   `∑ k ∈ Finset.range K, eps0_res * (625 / 4096 : ℚ)^k < 1 / 189` whenever `0 ≤ eps0_res ≤ 1157 / 258048`,
   keeping the cumulative sum with `YM407`'s `1178 / 3591` strictly below `1 / 3` for all finite RG depths `K`.
2. Directly connects this partial-sum theorem to `YM367`'s `7`-to-`45` Bianchi `700 / 3591` KL bound and
   `YM372`'s Zwanziger–Gribov infrared operator floor & FMD representative orbit quotient.
-/

/-- Theorem 1 (Inductive Finite-`K` Multiscale Geometric RG Partial-Sum Reserve Bound):
    For all RG depth counts `K : ℕ` and initial scale-0 residual defect `0 ≤ eps0_res ≤ 1157 / 258048`,
    the partial sum stays strictly below `1 / 189`, keeping the triple sum strictly below `1 / 3`. -/
theorem ym423_finite_range_k_geometric_rg_partial_sum_bound
    (K : ℕ) (eps0_res : ℚ)
    (h_nonneg : 0 ≤ eps0_res)
    (h_le : eps0_res ≤ YM413.residualScale0GribovThreshold) :
    0 ≤ (Finset.range K).sum (fun k => eps0_res * (625 / 4096 : ℚ) ^ k) ∧
    (Finset.range K).sum (fun k => (625 / 4096 : ℚ) ^ k) < 4096 / 3471 ∧
    (Finset.range K).sum (fun k => eps0_res * (625 / 4096 : ℚ) ^ k) <
      YM407.polchinskiGribovReserveMargin ∧
    YM407.combinedBianchiPolchinskiLSIEnvelope +
      (Finset.range K).sum (fun k => eps0_res * (625 / 4096 : ℚ) ^ k) <
      YM407.roughIslandCoveringCeiling := by
  have h_tele : ∀ M : ℕ,
      (1 - (625 / 4096 : ℚ)) * (Finset.range M).sum (fun k => (625 / 4096 : ℚ) ^ k) =
        1 - (625 / 4096 : ℚ) ^ M := by
    intro M
    induction M with
    | zero => simp
    | succ m ih =>
        rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
        ring
  let S_K : ℚ := (Finset.range K).sum (fun k => (625 / 4096 : ℚ) ^ k)
  have hS_nonneg : 0 ≤ S_K :=
    Finset.sum_nonneg (fun k _ => pow_nonneg (by norm_num) k)
  have h_pow_pos : (0 : ℚ) < (625 / 4096 : ℚ) ^ K := pow_pos (by norm_num) K
  have hS_lt : S_K < 4096 / 3471 := by
    have hK := h_tele K
    have h_scale : (3471 / 4096 : ℚ) * S_K = 1 - (625 / 4096 : ℚ) ^ K := by
      dsimp [S_K]
      linarith [hK]
    linarith [h_scale, h_pow_pos]
  have h_sum_eq :
      (Finset.range K).sum (fun k => eps0_res * (625 / 4096 : ℚ) ^ k) = eps0_res * S_K := by
    dsimp [S_K]
    rw [← Finset.mul_sum]
  have h_sum_nonneg : 0 ≤ (Finset.range K).sum (fun k => eps0_res * (625 / 4096 : ℚ) ^ k) := by
    rw [h_sum_eq]
    exact mul_nonneg h_nonneg hS_nonneg
  have h_le_thresh : eps0_res ≤ 1157 / 258048 := by
    have h413 := YM413.ym413_residual_scale0_gribov_threshold_exact
    linarith [h_le, h413.1]
  have h_step1 : eps0_res * S_K ≤ (1157 / 258048 : ℚ) * S_K :=
    mul_le_mul_of_nonneg_right h_le_thresh hS_nonneg
  have h_step2 : (1157 / 258048 : ℚ) * S_K < (1157 / 258048 : ℚ) * (4096 / 3471 : ℚ) :=
    mul_lt_mul_of_pos_left hS_lt (by norm_num)
  have h407 := YM407.ym407_polchinski_lsi_fits_inside_gribov_bianchi_covering_margin
  have h_sum_lt_res :
      (Finset.range K).sum (fun k => eps0_res * (625 / 4096 : ℚ) ^ k) <
        YM407.polchinskiGribovReserveMargin := by
    rw [h_sum_eq]
    linarith [h_step1, h_step2, h407.2.2.2.2.1,
      show (1157 / 258048 : ℚ) * (4096 / 3471 : ℚ) = 1 / 189 by norm_num]
  have h_below_third :
      YM407.combinedBianchiPolchinskiLSIEnvelope +
        (Finset.range K).sum (fun k => eps0_res * (625 / 4096 : ℚ) ^ k) <
        YM407.roughIslandCoveringCeiling := by
    dsimp [YM407.polchinskiGribovReserveMargin, YM407.roughIslandCoveringCeiling,
      YM407.combinedBianchiPolchinskiLSIEnvelope, YM407.sevenBianchiKLCeiling,
      YM407.polchinskiMultiscaleLSICeiling] at *
    linarith [h_sum_lt_res]
  exact ⟨h_sum_nonneg, hS_lt, h_sum_lt_res, h_below_third⟩

/-- Theorem 2 (`YM367` Bianchi + `YM372` Zwanziger–Gribov FMD + `YM407`/`YM423` Inductive Bridge): -/
theorem ym423_ym367_ym372_zwanziger_bianchi_polchinski_structural_bridge
    (N0 N K_ref N_rough K_rg N_copies : ℕ)
    (beta_uv E_fill S_cov delta_beta a_0 p_w p_sq gamma_G m_IR O_inv : ℝ)
    (eps0_res : ℚ)
    (kl_step : ℕ → ℝ)
    (hN0 : 1 ≤ N0)
    (h_ge : K_ref ≤ N)
    (hN_rough : 1 ≤ N_rough)
    (h_cov_gap : S_cov + Real.log 3 ≤ beta_uv * E_fill)
    (hdb_ge : (14 / 25 : ℝ) ≤ delta_beta)
    (ha0_pos : 0 < a_0)
    (hp_low : (5844 : ℝ) / 15625 ≤ p_w)
    (hp_high : p_w ≤ 52 / 81)
    (hkl_nonneg : ∀ j ∈ Finset.range (N - K_ref), 0 ≤ kl_step j)
    (hkl_7bianchi : ∀ j ∈ Finset.range (N - K_ref),
      kl_step j ≤ sevenBianchiBalabanStepSeed (deepUVRunningCoupling 6 delta_beta (j + 1)))
    (hp_sq_nonneg : 0 ≤ p_sq)
    (hgamma_pos : 0 < gamma_G)
    (hm_ir_pos : 0 < m_IR)
    (heps_nonneg : 0 ≤ eps0_res)
    (heps_le : eps0_res ≤ YM413.residualScale0GribovThreshold) :
    (Finset.range (N - K_ref)).sum kl_step ≤ 700 / 3591 ∧
    roughIslandCoveringFactor beta_uv E_fill S_cov N_rough ≤ 1 / 3 ∧
    0 < zwanzigerGribovOperatorEigenvalue p_sq gamma_G m_IR ∧
    (Finset.univ : Finset (Fin (N_copies + 1))).sum
      (fun c => fmdRepresentativeWeight N_copies c * O_inv) = O_inv ∧
    YM407.combinedBianchiPolchinskiLSIEnvelope +
      (Finset.range K_rg).sum (fun k => eps0_res * (625 / 4096 : ℚ) ^ k) <
      YM407.roughIslandCoveringCeiling := by
  have h367 :=
    ym367_matched_shooting_7_bianchi_multiscale_relative_entropy_and_gap_transfer
      N0 N K_ref N_rough beta_uv E_fill S_cov delta_beta a_0 p_w kl_step
      hN0 h_ge hN_rough h_cov_gap hdb_ge ha0_pos hp_low hp_high hkl_nonneg hkl_7bianchi
  have h372_1 :=
    ym372_zwanziger_gribov_horizon_gap_eliminates_faddeev_popov_zero_mode
      p_sq gamma_G m_IR hp_sq_nonneg hgamma_pos hm_ir_pos
  have h372_2 :=
    ym372_fundamental_modular_domain_indicator_eliminates_gribov_copy_overcounting
      N_copies O_inv
  have h423_1 := ym423_finite_range_k_geometric_rg_partial_sum_bound K_rg eps0_res heps_nonneg heps_le
  exact ⟨h367.1.2.2.1, h367.2.1, h372_1.2.1, h372_2.2.2, h423_1.2.2.2⟩

end YangMillsBlueprint.Certificates.YM423

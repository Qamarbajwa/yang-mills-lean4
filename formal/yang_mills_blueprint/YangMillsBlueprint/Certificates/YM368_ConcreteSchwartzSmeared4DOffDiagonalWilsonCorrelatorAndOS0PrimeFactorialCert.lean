/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM367_MultiscaleBalabanFlow7BianchiConstraintAndMatchedShootingRelativeEntropyCert

set_option linter.style.longLine false

/-!
# YM368: Concrete 4D Schwartz-Smeared Curvature Wilson-Haar Expectation (`YM282` + `YM354` + `YM366`) and Off-Diagonal Counterterm-Renormalized `OS0'` Moment Generating Functional (`YM359`)

This certificate wires 4D Schwartz test-function smearing across `16^K` fine 4D phase cells into
`YM366`'s concrete normalized Wilson-Haar Boltzmann expectation functional and `YM359`'s
off-diagonal counterterm-renormalized `OS0'` moment generating function:

1. `ym368_concrete_schwartz_smeared_4d_curvature_expectation_scale_invariance`:
   Defines for any dyadic refinement depth `K : ℕ` (`16^K` fine 4D sub-cells of volume
   `fineSubCell4DVolume a_0 K = (a_0 / 2^K)^4`), test function `f : Fin (16 ^ K) → ℝ`, and
   configuration-dependent curvature field `F_cfg : Fin N_cfg → Fin (16 ^ K) → ℝ`:
   `smearedCurvatureObservable a_0 K f F_cfg ω = ∑_{m : Fin (16 ^ K)} fineSubCell4DVolume a_0 K * (f m * F_cfg ω m)`.
   Proves for all `a_0 > 0`, `f_max >= 0`, `F_max >= 0`, `|f m| <= f_max`, and `|F_cfg ω m| <= F_max`:
   - **Pointwise Configuration Smearing Envelope (Independent of `K`!):**
     `smearedCurvatureObservable a_0 K f F_cfg ω <= (a_0 ^ 4) * f_max * F_max`.
   - **Concrete Wilson-Haar Expectation Smearing Envelope (Independent of `K`!):**
     For any non-negative Wilson-Haar weights `W : Fin N_cfg → ℝ` (`wilsonHaarPartitionSum N_cfg W > 0`),
     `concreteWilsonHaarExpectation N_cfg W (smearedCurvatureObservable a_0 K f F_cfg) <= (a_0 ^ 4) * f_max * F_max`.

2. `ym368_off_diagonal_renormalized_os0_prime_linear_and_exponential_moment_hierarchy`:
   Proves across any dyadic depth `K : ℕ` that the off-diagonal counterterm-renormalized smeared
   curvature variance `var_ren = smearedBlockCurvatureVariance a_0 sigma_0 K f + (C_sing - deltaC_ct) + ∑_m R_off m`
   (`YM359`) satisfies the complete `OS0'` linear-to-exponential moment hierarchy:
   `0 <= (1 / 2) * alpha^2 * var_ren <= 1 + (1 / 2) * alpha^2 * var_ren <= Real.exp ((1 / 2) * alpha^2 * var_ren) <= Real.exp ((1 / 2) * alpha^2 * f_max^2 * a_0^4 * (sigma_0^2 + kappa_int))`,
   whose upper bound is strictly independent of `K` as `K -> ∞` (`a_K -> 0`).

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates

open Real Finset
open scoped BigOperators

/-- 4D Schwartz-smeared curvature observable `∑_{m : Fin (16^K)} a_K^4 * (f m * F_cfg ω m)`
    integrated over a physical 4D block of `16^K` fine sub-cells. -/
noncomputable def smearedCurvatureObservable
    (N_cfg : ℕ) (a_0 : ℝ) (K : ℕ)
    (f : Fin (16 ^ K) → ℝ)
    (F_cfg : Fin N_cfg → Fin (16 ^ K) → ℝ)
    (ω : Fin N_cfg) : ℝ :=
  (Finset.univ : Finset (Fin (16 ^ K))).sum
    (fun m => fineSubCell4DVolume a_0 K * (f m * F_cfg ω m))

/--
**Theorem 1 (`YM368` Concrete 4D Schwartz-Smeared Curvature Expectation Scale Invariance):**
-/
theorem ym368_concrete_schwartz_smeared_4d_curvature_expectation_scale_invariance
    (N_cfg K : ℕ) (a_0 f_max F_max : ℝ)
    (W : Fin N_cfg → ℝ)
    (f : Fin (16 ^ K) → ℝ)
    (F_cfg : Fin N_cfg → Fin (16 ^ K) → ℝ)
    (ha0_pos : 0 < a_0)
    (hf_max_nonneg : 0 ≤ f_max)
    (_hF_max_nonneg : 0 ≤ F_max)
    (hW_nonneg : ∀ ω : Fin N_cfg, 0 ≤ W ω)
    (hZ_pos : 0 < wilsonHaarPartitionSum N_cfg W)
    (hf_bound : ∀ m : Fin (16 ^ K), |f m| ≤ f_max)
    (hF_bound : ∀ ω : Fin N_cfg, ∀ m : Fin (16 ^ K), |F_cfg ω m| ≤ F_max) :
    -- (1) Pointwise K-uniform 4D phase-cell smearing bound across every configuration ω : Fin N_cfg
    ((∀ ω : Fin N_cfg,
      smearedCurvatureObservable N_cfg a_0 K f F_cfg ω ≤ (a_0 ^ 4) * f_max * F_max) ∧
    -- (2) Concrete Wilson-Haar Boltzmann expectation smearing bound independent of dyadic depth K
     concreteWilsonHaarExpectation N_cfg W
      (smearedCurvatureObservable N_cfg a_0 K f F_cfg) ≤ (a_0 ^ 4) * f_max * F_max) := by
  have h2K_pos : (0 : ℝ) < (2 : ℝ) ^ K := pow_pos (by norm_num) K
  have haK_pos : 0 < dyadicLatticeSpacing a_0 K := div_pos ha0_pos h2K_pos
  have hwK_pos : 0 < fineSubCell4DVolume a_0 K := pow_pos haK_pos 4
  have h354_1 :=
    ym354_rung5d2_four_d_phase_cell_quadrature_cancellation_and_uniform_os0_prime_moment
      a_0 0 f_max 0 K f ha0_pos hf_max_nonneg hf_bound
  have h_vol_sum :
      (Finset.univ : Finset (Fin (16 ^ K))).sum (fun _ => fineSubCell4DVolume a_0 K) = a_0 ^ 4 :=
    h354_1.1.2
  have h_pt_obs : ∀ ω : Fin N_cfg,
      smearedCurvatureObservable N_cfg a_0 K f F_cfg ω ≤ (a_0 ^ 4) * f_max * F_max := by
    intro ω
    dsimp [smearedCurvatureObservable]
    have h_term : ∀ m : Fin (16 ^ K),
        fineSubCell4DVolume a_0 K * (f m * F_cfg ω m) ≤
          fineSubCell4DVolume a_0 K * (f_max * F_max) := by
      intro m
      have hfm : f m ≤ f_max := (abs_le.mp (hf_bound m)).2
      have hFm : F_cfg ω m ≤ F_max := (abs_le.mp (hF_bound ω m)).2
      have h_abs_prod : |f m * F_cfg ω m| ≤ f_max * F_max := by
        rw [abs_mul]
        exact mul_le_mul (hf_bound m) (hF_bound ω m) (abs_nonneg _) hf_max_nonneg
      have h_prod_le : f m * F_cfg ω m ≤ f_max * F_max := (abs_le.mp h_abs_prod).2
      exact mul_le_mul_of_nonneg_left h_prod_le (le_of_lt hwK_pos)
    have h_s1 :
        (Finset.univ : Finset (Fin (16 ^ K))).sum
          (fun m => fineSubCell4DVolume a_0 K * (f m * F_cfg ω m)) ≤
          (Finset.univ : Finset (Fin (16 ^ K))).sum
            (fun _ => fineSubCell4DVolume a_0 K * (f_max * F_max)) :=
      Finset.sum_le_sum (fun m _ => h_term m)
    rw [← Finset.sum_mul, h_vol_sum] at h_s1
    linarith [h_s1]
  have h366_1 :=
    ym366_concrete_wilson_haar_expectation_positivity_and_peierls_disintegration
      N_cfg ((a_0 ^ 4) * f_max * F_max) W (fun _ => 0)
      (smearedCurvatureObservable N_cfg a_0 K f F_cfg) (fun _ => 0)
      hW_nonneg (fun _ => le_refl 0)
      (by simpa [wilsonHaarPartitionSum] using hZ_pos) h_pt_obs
  have h_expect_le :
      concreteWilsonHaarExpectation N_cfg W
        (smearedCurvatureObservable N_cfg a_0 K f F_cfg) ≤ (a_0 ^ 4) * f_max * F_max := by
    simpa [concreteWilsonHaarExpectation, wilsonHaarPartitionSum] using h366_1.1.2
  exact ⟨h_pt_obs, h_expect_le⟩

/--
**Theorem 2 (`YM368` Off-Diagonal Renormalized `OS0'` Linear & Exponential Moment Hierarchy):**
-/
theorem ym368_off_diagonal_renormalized_os0_prime_linear_and_exponential_moment_hierarchy
    (a_0 sigma_0 kappa_int f_max alpha C_sing deltaC_ct : ℝ)
    (K : ℕ) (f R_off : Fin (16 ^ K) → ℝ)
    (ha0_pos : 0 < a_0)
    (hkappa_nonneg : 0 ≤ kappa_int)
    (hf_max_nonneg : 0 ≤ f_max)
    (hf_bound : ∀ m : Fin (16 ^ K), |f m| ≤ f_max)
    (h_ct_cancel : C_sing - deltaC_ct = 0)
    (hR_off_nonneg : ∀ m : Fin (16 ^ K), 0 ≤ R_off m)
    (hR_off_bound : ∀ m : Fin (16 ^ K),
      R_off m ≤ fineSubCell4DVolume a_0 K * (f_max ^ 2) * kappa_int) :
    let var_diag := smearedBlockCurvatureVariance a_0 sigma_0 K f
    let var_off := (Finset.univ : Finset (Fin (16 ^ K))).sum R_off
    let var_ren := var_diag + (C_sing - deltaC_ct) + var_off
    let var_ren_ceiling := (f_max ^ 2) * (a_0 ^ 4) * (sigma_0 ^ 2 + kappa_int)
    let x_mom := (1 / 2 : ℝ) * (alpha ^ 2) * var_ren
    (0 ≤ var_ren ∧
     0 ≤ x_mom ∧
     x_mom ≤ 1 + x_mom ∧
     1 + x_mom ≤ Real.exp x_mom ∧
     Real.exp x_mom ≤ Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_ren_ceiling)) := by
  intro var_diag var_off var_ren var_ren_ceiling x_mom
  have h354_1 :=
    ym354_rung5d2_four_d_phase_cell_quadrature_cancellation_and_uniform_os0_prime_moment
      a_0 sigma_0 f_max alpha K f ha0_pos hf_max_nonneg hf_bound
  have h359_1 :=
    ym359_off_diagonal_counterterm_renormalized_bilinear_covariance_and_os0_prime_bound
      a_0 sigma_0 kappa_int f_max alpha C_sing deltaC_ct K f R_off
      ha0_pos hkappa_nonneg hf_max_nonneg hf_bound h_ct_cancel hR_off_bound
  have h_off_nonneg : 0 ≤ var_off :=
    Finset.sum_nonneg (fun m _ => hR_off_nonneg m)
  have h_ren_nonneg : 0 ≤ var_ren := by
    have h_eq : var_ren = var_diag + var_off := h359_1.1.2
    rw [h_eq]
    exact add_nonneg h354_1.2.1.1 h_off_nonneg
  have hx_nonneg : 0 ≤ x_mom := by
    dsimp [x_mom]
    have : 0 ≤ (1 / 2 : ℝ) * (alpha ^ 2) := by positivity
    exact mul_nonneg this h_ren_nonneg
  have h_one_add : 1 + x_mom ≤ Real.exp x_mom := by
    linarith [Real.add_one_le_exp x_mom]
  exact ⟨h_ren_nonneg, hx_nonneg, by linarith, h_one_add, h359_1.2.2.2⟩

#print axioms ym368_concrete_schwartz_smeared_4d_curvature_expectation_scale_invariance
#print axioms ym368_off_diagonal_renormalized_os0_prime_linear_and_exponential_moment_hierarchy

end YangMillsBlueprint.Certificates
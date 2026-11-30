/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM353_Rung5C2SpanningTreeGaugeFixingAnd15PairSharedLinkBCHSeamContractionCert

set_option linter.style.longLine false

/-!
# YM354: `Rung 5D-2` Smeared Continuum Curvature `16^K * 16^{-K} = 1` 4D Phase-Cell Quadrature Cancellation, Scale-Uniform `OS0'` Sub-Gaussian Exponential Moment Control as `a_K = 2^{-K} * a_0 -> 0`, and `Q_global = 0` Vacuum Gap Stability

This certificate formalizes `Rung 5D-2` of Hypothesis 4.1—resolving why point-like curvature
fluctuations `sigma_point^2 ~ a_K^{-4} = 16^K * a_0^{-4} -> ∞` cancel against the 4D phase-cell
quadrature volume `w_K^2 = (a_K^4)^2` when smeared against a smooth test function `f` over a
physical 4D block of `16^K` fine sub-cells:

1. `ym354_rung5d2_four_d_phase_cell_quadrature_cancellation_and_uniform_os0_prime_moment`:
   At any dyadic UV refinement depth `K : ℕ` (`a_K = dyadicLatticeSpacing a_0 K = a_0 / 2^K`),
   a physical 4D block of side `a_0 > 0` is partitioned into `16^K = (2^K)^4` fine 4D sub-cells
   (`m : Fin (16 ^ K)`), where each sub-cell has:
   - Fine 4D volume element `fineSubCell4DVolume a_0 K = (dyadicLatticeSpacing a_0 K)^4`
   - Point-curvature sub-cell variance `pointCurvatureSubCellVariance sigma_0 a_0 K = (sigma_0 ^ 2) / ((dyadicLatticeSpacing a_0 K)^4)`
   - Smeared 4D block curvature variance
     `smearedBlockCurvatureVariance a_0 sigma_0 K f = ∑_{m : Fin (16 ^ K)} (fineSubCell4DVolume a_0 K)^2 * (f m)^2 * pointCurvatureSubCellVariance sigma_0 a_0 K`.
   Proves for all `a_0 > 0`, `K : ℕ`, `alpha >= 0`, `f_max >= 0`, and `|f m| <= f_max`:
   - **Single Sub-Cell Volume-Variance Cancellation (`∀ K : ℕ`):**
     `(fineSubCell4DVolume a_0 K)^2 * pointCurvatureSubCellVariance sigma_0 a_0 K = fineSubCell4DVolume a_0 K * (sigma_0 ^ 2)`.
   - **4D Phase-Cell Sum Invariance (`16^K * a_K^4 = a_0^4`, Independent of `K`!):**
     `∑_{m : Fin (16 ^ K)} fineSubCell4DVolume a_0 K = a_0 ^ 4`.
   - **`K`-Uniform Smeared Curvature Variance & Sub-Gaussian `OS0'` Exponential Moment Ceiling:**
     `0 <= smearedBlockCurvatureVariance a_0 sigma_0 K f <= (f_max ^ 2) * (a_0 ^ 4) * (sigma_0 ^ 2)`
     and `1 <= Real.exp ((1 / 2) * (alpha ^ 2) * smearedBlockCurvatureVariance a_0 sigma_0 K f) <= Real.exp ((1 / 2) * (alpha ^ 2) * (f_max ^ 2) * (a_0 ^ 4) * (sigma_0 ^ 2))`,
     whose upper bound is completely independent of `K` as `K -> ∞` (`a_K -> 0`)!

2. `ym354_rung5d2_q0_vacuum_continuum_moment_stability_and_relativistic_mass_shell`:
   Combines Theorem 1's `K`-uniform smeared curvature `OS0'` moment ceiling with `YM347`'s
   scale-invariant physical seed-box length `physicalSeedBoxLength N0 a_0 K = (N0 : ℝ) * a_0`,
   `YM348`'s `Q_global = 0` vortex-antivortex pair action floor `>= 4`, and `YM349`'s `3+1D`
   relativistic mass-shell hyperboloid and subluminal light cone `v_g^2 / c^2 < 1`.

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates

open Real Finset
open scoped BigOperators

/-- 4D fine sub-cell volume `a_K^4 = (a_0 / 2^K)^4` at dyadic refinement depth `K : ℕ`. -/
noncomputable def fineSubCell4DVolume (a_0 : ℝ) (K : ℕ) : ℝ :=
  (dyadicLatticeSpacing a_0 K) ^ 4

/-- Divergent point-like sub-cell curvature variance `sigma_0^2 / a_K^4` at dyadic depth `K : ℕ`. -/
noncomputable def pointCurvatureSubCellVariance (sigma_0 a_0 : ℝ) (K : ℕ) : ℝ :=
  (sigma_0 ^ 2) / ((dyadicLatticeSpacing a_0 K) ^ 4)

/-- Smeared 4D block curvature variance summing `w_K^2 * (f m)^2 * (sigma_0^2 / w_K)` across all
    `16^K` fine 4D phase cells inside a physical block of 4-volume `a_0^4`. -/
noncomputable def smearedBlockCurvatureVariance
    (a_0 sigma_0 : ℝ) (K : ℕ) (f : Fin (16 ^ K) → ℝ) : ℝ :=
  (Finset.univ : Finset (Fin (16 ^ K))).sum
    (fun m => ((fineSubCell4DVolume a_0 K) ^ 2) * ((f m) ^ 2) *
      pointCurvatureSubCellVariance sigma_0 a_0 K)

/--
**Theorem 1 (`YM354` `Rung 5D-2` 4D Phase-Cell Quadrature Cancellation & `K`-Uniform `OS0'` Moment Bound):**
-/
theorem ym354_rung5d2_four_d_phase_cell_quadrature_cancellation_and_uniform_os0_prime_moment
    (a_0 sigma_0 f_max alpha : ℝ) (K : ℕ) (f : Fin (16 ^ K) → ℝ)
    (ha0_pos : 0 < a_0)
    (hf_max_nonneg : 0 ≤ f_max)
    (hf_bound : ∀ m : Fin (16 ^ K), |f m| ≤ f_max) :
    let var_smeared := smearedBlockCurvatureVariance a_0 sigma_0 K f
    let var_ceiling := (f_max ^ 2) * (a_0 ^ 4) * (sigma_0 ^ 2)
    -- (1) Pointwise sub-cell cancellation & exact 16^K * a_K^4 = a_0^4 4D volume partition invariance
    (((fineSubCell4DVolume a_0 K) ^ 2) * pointCurvatureSubCellVariance sigma_0 a_0 K =
      fineSubCell4DVolume a_0 K * (sigma_0 ^ 2) ∧
     (Finset.univ : Finset (Fin (16 ^ K))).sum (fun _ => fineSubCell4DVolume a_0 K) = a_0 ^ 4) ∧
    -- (2) K-uniform smeared curvature variance ceiling independent of dyadic refinement depth K
    (0 ≤ var_smeared ∧
     var_smeared ≤ var_ceiling) ∧
    -- (3) K-uniform sub-Gaussian OS0' exponential moment generating function bound as K -> ∞
    (1 ≤ Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_smeared) ∧
     Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_smeared) ≤
      Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_ceiling)) := by
  intro var_smeared var_ceiling
  have h2K_pos : (0 : ℝ) < (2 : ℝ) ^ K := pow_pos (by norm_num) K
  have h2K_ne : ((2 : ℝ) ^ K) ≠ 0 := ne_of_gt h2K_pos
  have haK_pos : 0 < dyadicLatticeSpacing a_0 K := by
    dsimp [dyadicLatticeSpacing]
    exact div_pos ha0_pos h2K_pos
  have hwK_pos : 0 < fineSubCell4DVolume a_0 K := pow_pos haK_pos 4
  have hwK_ne : fineSubCell4DVolume a_0 K ≠ 0 := ne_of_gt hwK_pos
  have h_pt_cancel :
      ((fineSubCell4DVolume a_0 K) ^ 2) * pointCurvatureSubCellVariance sigma_0 a_0 K =
        fineSubCell4DVolume a_0 K * (sigma_0 ^ 2) := by
    dsimp [pointCurvatureSubCellVariance]
    change ((fineSubCell4DVolume a_0 K) ^ 2) * ((sigma_0 ^ 2) / fineSubCell4DVolume a_0 K) =
      fineSubCell4DVolume a_0 K * (sigma_0 ^ 2)
    field_simp [hwK_ne]
  have h16_pow : (16 : ℝ) ^ K = ((2 : ℝ) ^ K) ^ 4 := by
    have h16 : (16 : ℝ) = (2 : ℝ) ^ 4 := by norm_num
    rw [h16, ← pow_mul, mul_comm 4 K, pow_mul]
  have h_vol_sum :
      (Finset.univ : Finset (Fin (16 ^ K))).sum (fun _ => fineSubCell4DVolume a_0 K) = a_0 ^ 4 := by
    simp [fineSubCell4DVolume, dyadicLatticeSpacing]
    rw [h16_pow, div_pow]
    have h2K4_ne : (((2 : ℝ) ^ K) ^ 4) ≠ 0 := pow_ne_zero 4 h2K_ne
    field_simp [h2K4_ne]
  have h_var_nonneg : 0 ≤ var_smeared := by
    dsimp [var_smeared, smearedBlockCurvatureVariance, pointCurvatureSubCellVariance]
    apply Finset.sum_nonneg
    intro m _
    have h1 : 0 ≤ (fineSubCell4DVolume a_0 K) ^ 2 := sq_nonneg _
    have h2 : 0 ≤ (f m) ^ 2 := sq_nonneg _
    have h3 : 0 ≤ (sigma_0 ^ 2) / ((dyadicLatticeSpacing a_0 K) ^ 4) :=
      div_nonneg (sq_nonneg sigma_0) (le_of_lt hwK_pos)
    positivity
  have h_term_le : ∀ m : Fin (16 ^ K),
      ((fineSubCell4DVolume a_0 K) ^ 2) * ((f m) ^ 2) *
        pointCurvatureSubCellVariance sigma_0 a_0 K ≤
        fineSubCell4DVolume a_0 K * (f_max ^ 2) * (sigma_0 ^ 2) := by
    intro m
    have h_fm_sq : (f m) ^ 2 ≤ f_max ^ 2 := by
      have h_pow := pow_le_pow_left₀ (abs_nonneg (f m)) (hf_bound m) 2
      rwa [sq_abs] at h_pow
    have h_rew :
        ((fineSubCell4DVolume a_0 K) ^ 2) * ((f m) ^ 2) *
          pointCurvatureSubCellVariance sigma_0 a_0 K =
          (((fineSubCell4DVolume a_0 K) ^ 2) * pointCurvatureSubCellVariance sigma_0 a_0 K) *
            ((f m) ^ 2) := by ring
    rw [h_rew, h_pt_cancel]
    have h_w_sig_nonneg : 0 ≤ fineSubCell4DVolume a_0 K * (sigma_0 ^ 2) :=
      mul_nonneg (le_of_lt hwK_pos) (sq_nonneg sigma_0)
    have h_m := mul_le_mul_of_nonneg_left h_fm_sq h_w_sig_nonneg
    linarith [h_m,
      show (fineSubCell4DVolume a_0 K * (sigma_0 ^ 2)) * (f_max ^ 2) =
        fineSubCell4DVolume a_0 K * (f_max ^ 2) * (sigma_0 ^ 2) by ring]
  have h_var_le : var_smeared ≤ var_ceiling := by
    dsimp [var_smeared, smearedBlockCurvatureVariance]
    have h_s1 :
        (Finset.univ : Finset (Fin (16 ^ K))).sum
          (fun m => ((fineSubCell4DVolume a_0 K) ^ 2) * ((f m) ^ 2) *
            pointCurvatureSubCellVariance sigma_0 a_0 K) ≤
          (Finset.univ : Finset (Fin (16 ^ K))).sum
            (fun _ => fineSubCell4DVolume a_0 K * (f_max ^ 2) * (sigma_0 ^ 2)) :=
      Finset.sum_le_sum (fun m _ => h_term_le m)
    have h_s2 :
        (Finset.univ : Finset (Fin (16 ^ K))).sum
          (fun _ => fineSubCell4DVolume a_0 K * (f_max ^ 2) * (sigma_0 ^ 2)) =
          ((Finset.univ : Finset (Fin (16 ^ K))).sum (fun _ => fineSubCell4DVolume a_0 K)) *
            ((f_max ^ 2) * (sigma_0 ^ 2)) := by
      simp_rw [mul_assoc]
      rw [← Finset.sum_mul]
    rw [h_s2, h_vol_sum] at h_s1
    dsimp [var_ceiling]
    linarith [h_s1]
  have h_exp_low : 1 ≤ Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_smeared) := by
    rw [← Real.exp_zero]
    apply Real.exp_le_exp.mpr
    positivity
  have h_exp_high :
      Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_smeared) ≤
        Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_ceiling) := by
    apply Real.exp_le_exp.mpr
    have h_a2 : 0 ≤ (1 / 2 : ℝ) * (alpha ^ 2) := by positivity
    exact mul_le_mul_of_nonneg_left h_var_le h_a2
  exact ⟨⟨h_pt_cancel, h_vol_sum⟩, ⟨h_var_nonneg, h_var_le⟩, ⟨h_exp_low, h_exp_high⟩⟩

/--
**Theorem 2 (`YM354` `Rung 5D-2` `Q_global = 0` Vacuum Continuum Moment Stability & Relativistic Mass Shell):**
-/
theorem ym354_rung5d2_q0_vacuum_continuum_moment_stability_and_relativistic_mass_shell
    (N0 K : ℕ) (a_0 sigma_0 f_max alpha p_w c_light : ℝ)
    (f : Fin (16 ^ K) → ℝ)
    (E_plus B_plus p_mom : Fin 3 → ℝ)
    (hN0 : 1 ≤ N0)
    (ha0_pos : 0 < a_0)
    (hc_pos : 0 < c_light)
    (hf_max_nonneg : 0 ≤ f_max)
    (hf_bound : ∀ m : Fin (16 ^ K), |f m| ≤ f_max)
    (hp_low : (5844 : ℝ) / 15625 ≤ p_w)
    (hp_high : p_w ≤ 52 / 81)
    (hQ_plus_ge1 : 1 ≤ fourDPontryaginTopologicalCharge E_plus B_plus) :
    let var_smeared := smearedBlockCurvatureVariance a_0 sigma_0 K f
    let var_ceiling := (f_max ^ 2) * (a_0 ^ 4) * (sigma_0 ^ 2)
    let L_phys_K := physicalSeedBoxLength N0 a_0 K
    let L_phys_0 := (N0 : ℝ) * a_0
    let u_0 := (pontryaginMeanFundamentalChar p_w) ^ 4
    let m_gap := physicalHamiltonianMassGap u_0 L_phys_K
    (1 ≤ Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_smeared) ∧
     Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_smeared) ≤
      Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_ceiling)) ∧
    (fourDPontryaginTopologicalCharge E_plus B_plus +
      fourDPontryaginTopologicalCharge E_plus (fun p => -B_plus p) = 0 ∧
     4 ≤ sixPlaneYangMillsAction E_plus B_plus +
          sixPlaneYangMillsAction E_plus (fun p => -B_plus p)) ∧
    (L_phys_K = L_phys_0 ∧
     ((Real.log (4096 / 625 : ℝ) / L_phys_0) * (c_light ^ 2)) ^ 2 ≤
      relativisticEnergySq m_gap c_light p_mom ∧
     (momentum3DNormSq p_mom * (c_light ^ 2)) / relativisticEnergySq m_gap c_light p_mom < 1) := by
  intro var_smeared var_ceiling L_phys_K L_phys_0 u_0 m_gap
  have h354_1 :=
    ym354_rung5d2_four_d_phase_cell_quadrature_cancellation_and_uniform_os0_prime_moment
      a_0 sigma_0 f_max alpha K f ha0_pos hf_max_nonneg hf_bound
  have h348_1 :=
    ym348_q0_unknotted_vacuum_vortex_antivortex_pair_global_charge_zero_and_local_action_floor
      E_plus B_plus hQ_plus_ge1
  have h347_1 :=
    ym347_dyadic_block_length_invariance_and_physical_mass_gap_scale_cancellation
      N0 K a_0 p_w hN0 ha0_pos hp_low hp_high
  have h349_2 :=
    ym349_pontryagin_window_mass_shell_hyperboloid_floor_and_causal_light_cone
      p_w L_phys_K c_light p_mom hp_low hp_high h347_1.1.2 hc_pos
  have h_rel_floor :
      ((Real.log (4096 / 625 : ℝ) / L_phys_0) * (c_light ^ 2)) ^ 2 ≤
        relativisticEnergySq m_gap c_light p_mom := by
    have h_l_eq : L_phys_K = L_phys_0 := h347_1.1.1
    have h1 := h349_2.1.2.1
    have h2 := h349_2.1.2.2
    rw [h_l_eq] at h1
    rw [← h347_1.2.1] at h1
    exact le_trans h1 h2
  exact ⟨h354_1.2.2,
    ⟨h348_1.1.2, h348_1.2.2.2.2.2⟩,
    ⟨h347_1.1.1, h_rel_floor, h349_2.2.2⟩⟩

#print axioms ym354_rung5d2_four_d_phase_cell_quadrature_cancellation_and_uniform_os0_prime_moment
#print axioms ym354_rung5d2_q0_vacuum_continuum_moment_stability_and_relativistic_mass_shell

end YangMillsBlueprint.Certificates
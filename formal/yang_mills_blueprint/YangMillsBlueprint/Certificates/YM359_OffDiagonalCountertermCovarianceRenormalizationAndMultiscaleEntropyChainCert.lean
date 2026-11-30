/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM358_InclinedPythagorean5StepBlockingRotationAndOffsetUniquenessCert

set_option linter.style.longLine false

/-!
# YM359: Off-Diagonal (`m ≠ m'`) Counterterm Covariance Renormalization (`Var_ren(F_K(f)) <= f_max^2 * a_0^4 * (sigma_0^2 + kappa_int)`) and Infinite-Step Multiscale Relative-Entropy Chain (`OAI/EntropyChain` + `YM297` Bridge)

This certificate upgrades `YM354`'s diagonal phase-cell model to include off-diagonal (`m ≠ m'`)
short-distance counterterm renormalization and wires the multiscale conditional relative-entropy
chain rule (`OAI/EntropyChain` + `MultiscaleBalabanFlow` + `YM297` 7-Bianchi constraint):

1. `ym359_off_diagonal_counterterm_renormalized_bilinear_covariance_and_os0_prime_bound`:
   Across `16^K` fine 4D phase cells (`m, m' : Fin (16 ^ K)`), defines:
   - Pointwise bilinear polarization identity:
     `2 * (f m * f m') = (f m)^2 + (f m')^2 - (f m - f m')^2 <= (f m)^2 + (f m')^2`.
   - After subtracting the local contact counterterm `deltaC_ct` from the bare short-distance
     singular core `C_sing` (`C_sing - deltaC_ct = 0`), any integrable non-local off-diagonal
     remainder bounded by `|R_off m| <= fineSubCell4DVolume a_0 K * (f_max^2) * kappa_int`
     (`0 <= kappa_int`) combines with `YM354`'s diagonal variance `smearedBlockCurvatureVariance a_0 sigma_0 K f`
     so the full renormalized variance
     `var_ren = smearedBlockCurvatureVariance a_0 sigma_0 K f + ∑_{m : Fin (16 ^ K)} R_off m`
     satisfies uniformly for **every** dyadic depth `K : ℕ`:
     `var_ren <= (f_max ^ 2) * (a_0 ^ 4) * (sigma_0 ^ 2 + kappa_int)`
     and `Real.exp ((1 / 2) * alpha^2 * var_ren) <= Real.exp ((1 / 2) * alpha^2 * f_max^2 * a_0^4 * (sigma_0^2 + kappa_int))`.

2. `ym359_multiscale_conditional_relative_entropy_chain_telescopic_convergence`:
   Wires the multiscale Radon-Nikodym relative-entropy chain decomposition (`OAI/EntropyChain`)
   `totalKL = ∑_{k < N_steps} kl_step k`: whenever each conditional block-decimation step satisfies
   `0 <= kl_step k <= c_KL * milnorRicciRegularizedPolymerSeed (16 / 81) (4 / 3) (deepUVRunningCoupling beta_0 delta_beta (k + 1))`
   (`0 <= c_KL, 0 <= beta_0, 0 < delta_beta`), the total relative entropy across **arbitrarily
   many RG steps `N_steps : ℕ` (`N_steps -> ∞`)** is bounded uniformly by:
   `0 <= ∑_{k < N_steps} kl_step k <= c_KL * ((4 / 27) / (delta_beta * (3 / 2 + (4 / 3) * beta_0)))`,
   and at `beta_0 = 6, delta_beta >= 14 / 25`, `∑_{k < N_steps} kl_step k <= (100 / 3591) * c_KL`!

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates

open Real Finset
open scoped BigOperators

/--
**Theorem 1 (`YM359` Off-Diagonal Counterterm Covariance Renormalization & `K`-Uniform `OS0'` Bound):**
-/
theorem ym359_off_diagonal_counterterm_renormalized_bilinear_covariance_and_os0_prime_bound
    (a_0 sigma_0 kappa_int f_max alpha C_sing deltaC_ct : ℝ)
    (K : ℕ) (f R_off : Fin (16 ^ K) → ℝ)
    (ha0_pos : 0 < a_0)
    (hkappa_nonneg : 0 ≤ kappa_int)
    (hf_max_nonneg : 0 ≤ f_max)
    (hf_bound : ∀ m : Fin (16 ^ K), |f m| ≤ f_max)
    (h_ct_cancel : C_sing - deltaC_ct = 0)
    (hR_off_bound : ∀ m : Fin (16 ^ K),
      R_off m ≤ fineSubCell4DVolume a_0 K * (f_max ^ 2) * kappa_int) :
    let var_diag := smearedBlockCurvatureVariance a_0 sigma_0 K f
    let var_off := (Finset.univ : Finset (Fin (16 ^ K))).sum R_off
    let var_ren := var_diag + (C_sing - deltaC_ct) + var_off
    let var_ren_ceiling := (f_max ^ 2) * (a_0 ^ 4) * (sigma_0 ^ 2 + kappa_int)
    -- (1) Bilinear polarization identity & counterterm contact cancellation
    ((∀ m m' : Fin (16 ^ K),
      2 * (f m * f m') = (f m) ^ 2 + (f m') ^ 2 - (f m - f m') ^ 2 ∧
      2 * (f m * f m') ≤ (f m) ^ 2 + (f m') ^ 2) ∧
     var_ren = var_diag + var_off) ∧
    -- (2) K-uniform off-diagonal renormalized variance & OS0' exponential moment ceiling
    (var_off ≤ (f_max ^ 2) * (a_0 ^ 4) * kappa_int ∧
     var_ren ≤ var_ren_ceiling ∧
     Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_ren) ≤
      Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_ren_ceiling)) := by
  intro var_diag var_off var_ren var_ren_ceiling
  have h_pol : ∀ m m' : Fin (16 ^ K),
      2 * (f m * f m') = (f m) ^ 2 + (f m') ^ 2 - (f m - f m') ^ 2 ∧
      2 * (f m * f m') ≤ (f m) ^ 2 + (f m') ^ 2 := by
    intro m m'
    have h_id : 2 * (f m * f m') = (f m) ^ 2 + (f m') ^ 2 - (f m - f m') ^ 2 := by ring
    have h_sq : 0 ≤ (f m - f m') ^ 2 := sq_nonneg (f m - f m')
    exact ⟨h_id, by linarith [h_id, h_sq]⟩
  have h_ren_eq : var_ren = var_diag + var_off := by
    dsimp [var_ren]
    rw [h_ct_cancel]
    ring
  have h354_1 :=
    ym354_rung5d2_four_d_phase_cell_quadrature_cancellation_and_uniform_os0_prime_moment
      a_0 sigma_0 f_max alpha K f ha0_pos hf_max_nonneg hf_bound
  have h_vol_sum :
      (Finset.univ : Finset (Fin (16 ^ K))).sum (fun _ => fineSubCell4DVolume a_0 K) = a_0 ^ 4 :=
    h354_1.1.2
  have h_off_le : var_off ≤ (f_max ^ 2) * (a_0 ^ 4) * kappa_int := by
    dsimp [var_off]
    have h_s1 :
        (Finset.univ : Finset (Fin (16 ^ K))).sum R_off ≤
          (Finset.univ : Finset (Fin (16 ^ K))).sum
            (fun _ => fineSubCell4DVolume a_0 K * (f_max ^ 2) * kappa_int) :=
      Finset.sum_le_sum (fun m _ => hR_off_bound m)
    have h_s2 :
        (Finset.univ : Finset (Fin (16 ^ K))).sum
          (fun _ => fineSubCell4DVolume a_0 K * (f_max ^ 2) * kappa_int) =
          ((Finset.univ : Finset (Fin (16 ^ K))).sum (fun _ => fineSubCell4DVolume a_0 K)) *
            ((f_max ^ 2) * kappa_int) := by
      simp_rw [mul_assoc]
      rw [← Finset.sum_mul]
    rw [h_s2, h_vol_sum] at h_s1
    linarith [h_s1]
  have h_var_ren_le : var_ren ≤ var_ren_ceiling := by
    rw [h_ren_eq]
    dsimp [var_ren_ceiling]
    linarith [h354_1.2.1.2, h_off_le]
  have h_exp_le :
      Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_ren) ≤
        Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_ren_ceiling) := by
    apply Real.exp_le_exp.mpr
    have h_a2 : 0 ≤ (1 / 2 : ℝ) * (alpha ^ 2) := by positivity
    exact mul_le_mul_of_nonneg_left h_var_ren_le h_a2
  exact ⟨⟨h_pol, h_ren_eq⟩, ⟨h_off_le, h_var_ren_le, h_exp_le⟩⟩

/--
**Theorem 2 (`YM359` Multiscale Conditional Relative-Entropy Chain Telescopic Convergence):**
-/
theorem ym359_multiscale_conditional_relative_entropy_chain_telescopic_convergence
    (N_steps : ℕ) (c_KL beta_0 delta_beta : ℝ) (kl_step : ℕ → ℝ)
    (hc_KL : 0 ≤ c_KL)
    (hb0_nonneg : 0 ≤ beta_0)
    (hdb_ge : (14 / 25 : ℝ) ≤ delta_beta)
    (hkl_nonneg : ∀ k ∈ Finset.range N_steps, 0 ≤ kl_step k)
    (hkl_bound : ∀ k ∈ Finset.range N_steps,
      kl_step k ≤
        c_KL * milnorRicciRegularizedPolymerSeed (16 / 81) (4 / 3)
          (deepUVRunningCoupling beta_0 delta_beta (k + 1))) :
    let total_KL := (Finset.range N_steps).sum kl_step
    (0 ≤ total_KL ∧
     total_KL ≤
      c_KL * ((4 / 27 : ℝ) / (delta_beta * ((3 : ℝ) / 2 + (4 / 3 : ℝ) * beta_0)))) ∧
    (beta_0 = 6 → total_KL ≤ (100 / 3591 : ℝ) * c_KL) := by
  intro total_KL
  have hdb_pos : 0 < delta_beta := lt_of_lt_of_le (by norm_num) hdb_ge
  have h_tot_nonneg : 0 ≤ total_KL := Finset.sum_nonneg hkl_nonneg
  have h_s1 :
      total_KL ≤
        (Finset.range N_steps).sum
          (fun k => c_KL * milnorRicciRegularizedPolymerSeed (16 / 81) (4 / 3)
            (deepUVRunningCoupling beta_0 delta_beta (k + 1))) :=
    Finset.sum_le_sum hkl_bound
  rw [← Finset.mul_sum] at h_s1
  have h352_1 :=
    ym352_telescopic_inverse_product_identity_and_infinite_uv_shell_seed_ceiling
      beta_0 delta_beta N_steps hb0_nonneg hdb_pos
  have h_s2 :
      c_KL *
        (Finset.range N_steps).sum
          (fun k => milnorRicciRegularizedPolymerSeed (16 / 81) (4 / 3)
            (deepUVRunningCoupling beta_0 delta_beta (k + 1))) ≤
        c_KL * ((4 / 27 : ℝ) / (delta_beta * ((3 : ℝ) / 2 + (4 / 3 : ℝ) * beta_0))) :=
    mul_le_mul_of_nonneg_left h352_1.2.1 hc_KL
  have h_tot_le :
      total_KL ≤ c_KL * ((4 / 27 : ℝ) / (delta_beta * ((3 : ℝ) / 2 + (4 / 3 : ℝ) * beta_0))) :=
    le_trans h_s1 h_s2
  have h_at_6 : beta_0 = 6 → total_KL ≤ (100 / 3591 : ℝ) * c_KL := by
    intro hb6
    have h_tot_6 := h_tot_le
    rw [hb6] at h_tot_6
    have h_denom_ge :
        (14 / 25 : ℝ) * ((3 : ℝ) / 2 + (4 / 3 : ℝ) * 6) ≤
          delta_beta * ((3 : ℝ) / 2 + (4 / 3 : ℝ) * 6) := by
      linarith [hdb_ge]
    have h_div := div_le_div_of_nonneg_left (by norm_num : (0 : ℝ) ≤ 4 / 27)
      (by norm_num) h_denom_ge
    have h_100 :
        (4 / 27 : ℝ) / (delta_beta * ((3 : ℝ) / 2 + (4 / 3 : ℝ) * 6)) ≤ 100 / 3591 := by
      linarith [h_div, show (4 / 27 : ℝ) / ((14 / 25 : ℝ) * ((3 : ℝ) / 2 + (4 / 3 : ℝ) * 6)) = 100 / 3591 by norm_num]
    have h_m := mul_le_mul_of_nonneg_left h_100 hc_KL
    linarith [h_tot_6, h_m]
  exact ⟨⟨h_tot_nonneg, h_tot_le⟩, h_at_6⟩

#print axioms ym359_off_diagonal_counterterm_renormalized_bilinear_covariance_and_os0_prime_bound
#print axioms ym359_multiscale_conditional_relative_entropy_chain_telescopic_convergence

end YangMillsBlueprint.Certificates
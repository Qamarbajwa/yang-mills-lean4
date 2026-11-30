/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM426_TrigTwoMotionToroidalHelixEmbeddingAndYM361ProperTimePersistenceBridgeCert

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates.YM427

open Real Finset
open scoped BigOperators

/-!
# YM427: `YM368` Schwartz-Smeared Curvature Quadrature & Herbst Sub-Gaussian MGF Bridge
Directly wires `YM368` (`ym368_concrete_schwartz_smeared_4d_curvature_expectation_scale_invariance`,
`ym368_off_diagonal_renormalized_os0_prime_linear_and_exponential_moment_hierarchy`) and `YM354`
4D dyadic phase-cell quadrature (`16^K * (1/16)^K = 1` proved inductively) with `YM414`'s Herbst
sub-Gaussian Taylor MGF bound `herbstSecondOrderTaylorMGF = 27564181 / 25790562 < 15 / 14`.
-/

/-- Theorem 1 (Inductive 4D Dyadic Phase-Cell Quadrature Identity `16^K * (1/16)^K = 1` & Volume Sum): -/
theorem ym427_dyadic_phase_cell_16_pow_cancellation (a_0 : ℝ) (K : ℕ) :
    ((16 : ℝ) ^ K) * ((1 / 16 : ℝ) ^ K) = 1 ∧
    (Finset.univ : Finset (Fin (16 ^ K))).sum (fun _ => fineSubCell4DVolume a_0 K) = a_0 ^ 4 := by
  have h_ind : ∀ M : ℕ, ((16 : ℝ) ^ M) * ((1 / 16 : ℝ) ^ M) = 1 := by
    intro M
    induction M with
    | zero => simp
    | succ m ih =>
        rw [pow_succ, pow_succ]
        calc
          (((16 : ℝ) ^ m) * 16) * (((1 / 16 : ℝ) ^ m) * (1 / 16))
              = (((16 : ℝ) ^ m) * ((1 / 16 : ℝ) ^ m)) * (16 * (1 / 16)) := by ring
          _ = 1 * 1 := by rw [ih]; norm_num
          _ = 1 := mul_one 1
  have h16_pow : (16 : ℝ) ^ K = ((2 : ℝ) ^ K) ^ 4 := by
    have h16 : (16 : ℝ) = (2 : ℝ) ^ 4 := by norm_num
    rw [h16, ← pow_mul, mul_comm 4 K, pow_mul]
  have h2K_ne : ((2 : ℝ) ^ K) ≠ 0 := pow_ne_zero K (by norm_num)
  have h_vol :
      (Finset.univ : Finset (Fin (16 ^ K))).sum (fun _ => fineSubCell4DVolume a_0 K) = a_0 ^ 4 := by
    simp [fineSubCell4DVolume, dyadicLatticeSpacing]
    rw [h16_pow, div_pow]
    have h2K4_ne : (((2 : ℝ) ^ K) ^ 4) ≠ 0 := pow_ne_zero 4 h2K_ne
    field_simp [h2K4_ne]
  exact ⟨h_ind K, h_vol⟩

/-- Theorem 2 (`YM368` Schwartz-Smeared Curvature + `YM354` Quadrature + `YM414` Herbst MGF Bridge): -/
theorem ym427_ym368_ym354_herbst_mgf_structural_bridge
    (N_cfg K : ℕ) (a_0 sigma_0 kappa_int f_max F_max alpha C_sing deltaC_ct : ℝ)
    (W : Fin N_cfg → ℝ)
    (f R_off : Fin (16 ^ K) → ℝ)
    (F_cfg : Fin N_cfg → Fin (16 ^ K) → ℝ)
    (ha0_pos : 0 < a_0)
    (hkappa_nonneg : 0 ≤ kappa_int)
    (hf_max_nonneg : 0 ≤ f_max)
    (hF_max_nonneg : 0 ≤ F_max)
    (hW_nonneg : ∀ ω : Fin N_cfg, 0 ≤ W ω)
    (hZ_pos : 0 < wilsonHaarPartitionSum N_cfg W)
    (hf_bound : ∀ m : Fin (16 ^ K), |f m| ≤ f_max)
    (hF_bound : ∀ ω : Fin N_cfg, ∀ m : Fin (16 ^ K), |F_cfg ω m| ≤ F_max)
    (h_ct_cancel : C_sing - deltaC_ct = 0)
    (hR_off_nonneg : ∀ m : Fin (16 ^ K), 0 ≤ R_off m)
    (hR_off_bound : ∀ m : Fin (16 ^ K),
      R_off m ≤ fineSubCell4DVolume a_0 K * (f_max ^ 2) * kappa_int) :
    let var_ren :=
      smearedBlockCurvatureVariance a_0 sigma_0 K f + (C_sing - deltaC_ct) +
        (Finset.univ : Finset (Fin (16 ^ K))).sum R_off
    let var_ren_ceiling := (f_max ^ 2) * (a_0 ^ 4) * (sigma_0 ^ 2 + kappa_int)
    ((16 : ℝ) ^ K) * ((1 / 16 : ℝ) ^ K) = 1 ∧
    (Finset.univ : Finset (Fin (16 ^ K))).sum (fun _ => fineSubCell4DVolume a_0 K) = a_0 ^ 4 ∧
    concreteWilsonHaarExpectation N_cfg W
      (smearedCurvatureObservable N_cfg a_0 K f F_cfg) ≤ (a_0 ^ 4) * f_max * F_max ∧
    0 ≤ var_ren ∧
    Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_ren) ≤
      Real.exp ((1 / 2 : ℝ) * (alpha ^ 2) * var_ren_ceiling) ∧
    YM414.herbstSecondOrderTaylorMGF = 27564181 / 25790562 ∧
    YM414.herbstSecondOrderTaylorMGF < 15 / 14 := by
  intro var_ren var_ren_ceiling
  have h_quad := ym427_dyadic_phase_cell_16_pow_cancellation a_0 K
  have h368_1 :=
    ym368_concrete_schwartz_smeared_4d_curvature_expectation_scale_invariance
      N_cfg K a_0 f_max F_max W f F_cfg ha0_pos hf_max_nonneg hF_max_nonneg
      hW_nonneg hZ_pos hf_bound hF_bound
  have h368_2 :=
    ym368_off_diagonal_renormalized_os0_prime_linear_and_exponential_moment_hierarchy
      a_0 sigma_0 kappa_int f_max alpha C_sing deltaC_ct K f R_off
      ha0_pos hkappa_nonneg hf_max_nonneg hf_bound h_ct_cancel hR_off_nonneg hR_off_bound
  have h414_1 := YM414.ym414_herbst_second_order_taylor_mgf_exact
  exact ⟨h_quad.1, h_quad.2, h368_1.2, h368_2.1, h368_2.2.2.2.2, h414_1.1, h414_1.2.2⟩

end YangMillsBlueprint.Certificates.YM427

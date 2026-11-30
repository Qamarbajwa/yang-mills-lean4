/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM326_IntervalBasedOneLoopLandingDyadicProjectiveInvarianceAndFinalBoundarySynthesisCert

/-!
# YM327: Two-Loop Asymptotic-Freedom Interval Landing and Continuous UV Entrance Coupling Band

Formalizes why the open Casimir interval margin `(1 / 2) * ln 3 - Delta_poly` (`YM326`) simultaneously
absorbs the 5-shell two-loop asymptotic-freedom correction `delta_2loop` and a continuous band of
UV entrance couplings `beta_0`, locking `fiveShellTwoLoopPerturbedCoupling` inside `[3 * ln 3, 4 * ln 3]`.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/-- Five-shell two-loop perturbed seed-box coupling
    `beta_0 - 5 * delta_1loop - delta_2loop + R_tot`. -/
noncomputable def fiveShellTwoLoopPerturbedCoupling
    (beta_0 delta_1loop delta_2loop R_tot : ℝ) : ℝ :=
  beta_0 - 5 * delta_1loop - delta_2loop + R_tot

/--
**Theorem 1 (`YM327` Two-Loop AF Shift Absorbs Within Open Casimir Interval Margin):**
Whenever `(c_sheet * (beta_0 - 5 * delta_1loop)) * Theta^2` sits in `[3 * ln 3 + M_tot, 4 * ln 3 - M_tot]`
where `M_tot = Delta_2loop + Delta_poly <= (1 / 2) * ln 3`, any two-loop shift `|c_sheet * delta_2loop * Theta^2| <= Delta_2loop`
and polymer remainder `|c_sheet * R_tot * Theta^2| <= Delta_poly` keep `(c_sheet * beta_5_2loop) * Theta^2`
inside `[3 * ln 3, 4 * ln 3]`, locking `w(N0) ∈ [1/3, 1]`, `p(N0) ∈ [5844/15625, 52/81]`, `u_0 <= 625/4096`,
and `8 * |chi_8| <= 80 / 81` for all `N0 >= 1`.
-/
theorem ym327_two_loop_shift_absorbs_within_open_casimir_interval_margin
    (beta_0 delta_1loop delta_2loop R_tot Delta_2loop Delta_poly c_sheet Theta : ℝ) (N0 : ℕ)
    (hN0 : 1 ≤ N0)
    (_hD2_nonneg : 0 ≤ Delta_2loop) (_hDp_nonneg : 0 ≤ Delta_poly)
    (h_budget : Delta_2loop + Delta_poly ≤ (1 / 2 : ℝ) * Real.log 3)
    (h_1loop_low :
      3 * Real.log 3 + (Delta_2loop + Delta_poly) ≤
        (c_sheet * (beta_0 - 5 * delta_1loop)) * (Theta ^ 2))
    (h_1loop_high :
      (c_sheet * (beta_0 - 5 * delta_1loop)) * (Theta ^ 2) ≤
        4 * Real.log 3 - (Delta_2loop + Delta_poly))
    (h_2loop_bound : |c_sheet * delta_2loop * (Theta ^ 2)| ≤ Delta_2loop)
    (h_rem_bound : |c_sheet * R_tot * (Theta ^ 2)| ≤ Delta_poly) :
    let beta_5_2loop := fiveShellTwoLoopPerturbedCoupling beta_0 delta_1loop delta_2loop R_tot
    let S_twist_N0 := continuumVortexSheetTwistAction (c_sheet * beta_5_2loop) Theta N0
    let w_N0 := vortexFreeEnergyFugacity S_twist_N0 (3 * Real.log 3)
    let p_N0 := (2 / 3 : ℝ) * (1 - (1 - 6 * (w_N0 ^ 2) / ((1 + 2 * w_N0) ^ 2)) ^ 3)
    (0 ≤ (1 / 2 : ℝ) * Real.log 3 - (Delta_2loop + Delta_poly) ∧
     3 * Real.log 3 ≤ (c_sheet * beta_5_2loop) * (Theta ^ 2) ∧
     (c_sheet * beta_5_2loop) * (Theta ^ 2) ≤ 4 * Real.log 3) ∧
    ((1 : ℝ) / 3 ≤ w_N0 ∧
     w_N0 ≤ 1 ∧
     (5844 : ℝ) / 15625 ≤ p_N0 ∧
     p_N0 ≤ 52 / 81 ∧
     (pontryaginMeanFundamentalChar p_N0) ^ 4 ≤ 625 / 4096 ∧
     8 * |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_N0)| ≤ 80 / 81) := by
  intro beta_5_2loop S_twist_N0 w_N0 p_N0
  have h2_abs := abs_le.mp h_2loop_bound
  have hr_abs := abs_le.mp h_rem_bound
  have h_expand :
      (c_sheet * beta_5_2loop) * (Theta ^ 2) =
        (c_sheet * (beta_0 - 5 * delta_1loop)) * (Theta ^ 2) -
          c_sheet * delta_2loop * (Theta ^ 2) +
          c_sheet * R_tot * (Theta ^ 2) := by
    dsimp [beta_5_2loop, fiveShellTwoLoopPerturbedCoupling]
    ring
  have h_act_low : 3 * Real.log 3 ≤ (c_sheet * beta_5_2loop) * (Theta ^ 2) := by
    linarith [h_expand, h_1loop_low, h2_abs.2, hr_abs.1]
  have h_act_high : (c_sheet * beta_5_2loop) * (Theta ^ 2) ≤ 4 * Real.log 3 := by
    linarith [h_expand, h_1loop_high, h2_abs.1, hr_abs.2]
  have h308_3 :=
    ym308_continuum_n0_invariant_vortex_free_energy_window_ln27_to_ln81
      (c_sheet * beta_5_2loop) Theta N0 hN0 h_act_low h_act_high
  refine ⟨⟨by linarith [h_budget], h_act_low, h_act_high⟩,
    ⟨h308_3.2.1, h308_3.2.2.1, h308_3.2.2.2.1, h308_3.2.2.2.2.1,
     h308_3.2.2.2.2.2.1, h308_3.2.2.2.2.2.2⟩⟩

/--
**Theorem 2 (`YM327` Continuous UV Entrance Coupling Band `beta_0` Locks 5-Shell Vortex Window):**
Given any midpoint reference coupling `beta_ref` calibrated at `(7/2) * ln 3`, any UV entrance coupling
`beta_0` within the continuous band `|c_sheet * (beta_0 - beta_ref) * Theta^2| <= M_band`, together
with `|c_sheet * delta_2loop * Theta^2| <= Delta_2loop` and `|c_sheet * R_tot * Theta^2| <= Delta_poly`
satisfying `M_band + Delta_2loop + Delta_poly <= (1 / 2) * Real.log 3`, keeps the 2-loop perturbed
action inside `[3 * ln 3, 4 * ln 3]` and locks `w(N0), p(N0), u_0`, and `8 * |chi_8| <= 80 / 81`.
-/
theorem ym327_continuous_uv_entrance_coupling_band_locks_five_shell_vortex_window
    (beta_ref beta_0 delta_1loop delta_2loop R_tot M_band Delta_2loop Delta_poly c_sheet Theta : ℝ)
    (N0 : ℕ)
    (hN0 : 1 ≤ N0)
    (h_ref_mid : (c_sheet * (beta_ref - 5 * delta_1loop)) * (Theta ^ 2) = (7 / 2 : ℝ) * Real.log 3)
    (h_band_tol : |c_sheet * (beta_0 - beta_ref) * (Theta ^ 2)| ≤ M_band)
    (h_2loop_bound : |c_sheet * delta_2loop * (Theta ^ 2)| ≤ Delta_2loop)
    (h_rem_bound : |c_sheet * R_tot * (Theta ^ 2)| ≤ Delta_poly)
    (h_total_budget : M_band + Delta_2loop + Delta_poly ≤ (1 / 2 : ℝ) * Real.log 3) :
    let beta_5_2loop := fiveShellTwoLoopPerturbedCoupling beta_0 delta_1loop delta_2loop R_tot
    let S_twist_N0 := continuumVortexSheetTwistAction (c_sheet * beta_5_2loop) Theta N0
    let w_N0 := vortexFreeEnergyFugacity S_twist_N0 (3 * Real.log 3)
    let p_N0 := (2 / 3 : ℝ) * (1 - (1 - 6 * (w_N0 ^ 2) / ((1 + 2 * w_N0) ^ 2)) ^ 3)
    (3 * Real.log 3 ≤ (c_sheet * beta_5_2loop) * (Theta ^ 2) ∧
     (c_sheet * beta_5_2loop) * (Theta ^ 2) ≤ 4 * Real.log 3) ∧
    ((1 : ℝ) / 3 ≤ w_N0 ∧
     w_N0 ≤ 1 ∧
     (5844 : ℝ) / 15625 ≤ p_N0 ∧
     p_N0 ≤ 52 / 81 ∧
     (pontryaginMeanFundamentalChar p_N0) ^ 4 ≤ 625 / 4096 ∧
     8 * |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_N0)| ≤ 80 / 81) := by
  intro beta_5_2loop S_twist_N0 w_N0 p_N0
  have hb_abs := abs_le.mp h_band_tol
  have h2_abs := abs_le.mp h_2loop_bound
  have hr_abs := abs_le.mp h_rem_bound
  have h_expand :
      (c_sheet * beta_5_2loop) * (Theta ^ 2) =
        (c_sheet * (beta_ref - 5 * delta_1loop)) * (Theta ^ 2) +
          c_sheet * (beta_0 - beta_ref) * (Theta ^ 2) -
          c_sheet * delta_2loop * (Theta ^ 2) +
          c_sheet * R_tot * (Theta ^ 2) := by
    dsimp [beta_5_2loop, fiveShellTwoLoopPerturbedCoupling]
    ring
  have h_act_low : 3 * Real.log 3 ≤ (c_sheet * beta_5_2loop) * (Theta ^ 2) := by
    linarith [h_expand, h_ref_mid, hb_abs.1, h2_abs.2, hr_abs.1, h_total_budget]
  have h_act_high : (c_sheet * beta_5_2loop) * (Theta ^ 2) ≤ 4 * Real.log 3 := by
    linarith [h_expand, h_ref_mid, hb_abs.2, h2_abs.1, hr_abs.2, h_total_budget]
  have h308_3 :=
    ym308_continuum_n0_invariant_vortex_free_energy_window_ln27_to_ln81
      (c_sheet * beta_5_2loop) Theta N0 hN0 h_act_low h_act_high
  exact ⟨⟨h_act_low, h_act_high⟩, h308_3.2⟩

#print axioms ym327_two_loop_shift_absorbs_within_open_casimir_interval_margin
#print axioms ym327_continuous_uv_entrance_coupling_band_locks_five_shell_vortex_window

end YangMillsBlueprint.Certificates

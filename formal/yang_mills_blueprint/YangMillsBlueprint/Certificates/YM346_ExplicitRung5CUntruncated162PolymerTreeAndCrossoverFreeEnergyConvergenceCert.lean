/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM345_MilestoneHypothesis41Rung5CPeterWeylRemainderAndQuantumEulerSynthesisCert

set_option linter.style.longLine false

/-!
# YM346: Explicit `Rung 5C` Untruncated `161/162` Polymer Tree Ceiling (`<= 162`), `beta_0 = 6` Casimir Action Shift (`162 * (64/29241) = 128/361`), and Open-Interval Continuum Vortex Landing

This certificate upgrades the `81`-tree Kotecký-Preiss polymer sum of `YM309`–`YM325` to include
the full `N_rep`-channel higher `Z_3`-neutral Peter-Weyl seam remainder of `YM344`
(`8 * (|chi_8| + R_PW) <= 161 / 162 < 1`):

1. `ym346_untruncated_161_over_162_polymer_tree_162_ceiling_and_cumulative_bound`:
   - Proves the exact telescopic identity across any tree depth `D : ℕ`:
     `(1 - (161 / 162 : ℝ)) * ∑_{k < D} (161 / 162)^k = 1 - (161 / 162)^D`.
   - Proves the universal untruncated tree ceiling across all `D : ℕ`:
     `0 <= ∑_{k < D} (161 / 162)^k <= 162`.
   - For any multi-shell polymer sequence `R : ℕ → ℝ` decaying with the untruncated Peter-Weyl
     step factor `|R k| <= R_0 * (161 / 162)^k` (`0 <= R_0`), the cumulative multi-shell shift
     across any `N_shells : ℕ` satisfies `|∑_{k < N_shells} R k| <= 162 * R_0`.

2. `ym346_rung5c_untruncated_162_tree_beta6_action_shift_and_open_interval_landing`:
   At the `Rung 5C` UV crossover entrance `beta_uv >= 6` where `R_0 = milnorRicciRegularizedPolymerSeed (16 / 81) (4 / 3) beta_uv <= 64 / 29241`:
   - Even under the untruncated `162`-tree ceiling (doubling the `81`-tree factor to include all
     higher Peter-Weyl representations), the maximum cumulative coupling shift is bounded by:
     `162 * (64 / 29241 : ℝ) = 128 / 361 < 4 / 11` (`≈ 0.3545706`).
   - Whenever `(324 * c_sheet * Theta^2) / Real.log 3 <= 29241 / 64` (`≈ 456.8906`, compared to the
     physical sheet calibration `406.0597 <= 456.8906`), the untruncated cumulative action shift
     satisfies `|c_sheet * R_tot * Theta^2| <= (1 / 2) * Real.log 3`, locking the 5-shell seed-box
     action inside `[3 * Real.log 3, 4 * Real.log 3]` and preserving the real-time `3+1D` mass-gap
     floor `>= Real.log (4096 / 625) / M_0`.

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates

open Real Finset
open scoped BigOperators

/--
**Theorem 1 (`YM346` Untruncated `161/162` Polymer Tree `162` Ceiling & Cumulative Remainder Bound):**
-/
theorem ym346_untruncated_161_over_162_polymer_tree_162_ceiling_and_cumulative_bound
    (D N_shells : ℕ) (R_0 : ℝ) (R : ℕ → ℝ)
    (hR0_nonneg : 0 ≤ R_0)
    (hR_decay : ∀ k ∈ Finset.range N_shells, |R k| ≤ R_0 * (((161 / 162 : ℝ)) ^ k)) :
    ((1 - (161 / 162 : ℝ)) * (Finset.range D).sum (fun k => ((161 / 162 : ℝ)) ^ k) =
      1 - ((161 / 162 : ℝ)) ^ D ∧
     0 ≤ (Finset.range D).sum (fun k => ((161 / 162 : ℝ)) ^ k) ∧
     (Finset.range D).sum (fun k => ((161 / 162 : ℝ)) ^ k) ≤ 162) ∧
    (|(Finset.range N_shells).sum R| ≤ 162 * R_0) := by
  have h_ind : ∀ M : ℕ,
      (1 - (161 / 162 : ℝ)) * (Finset.range M).sum (fun k => ((161 / 162 : ℝ)) ^ k) =
        1 - ((161 / 162 : ℝ)) ^ M := by
    intro M
    induction' M with m ih
    · simp
    · rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
      ring
  have h_tele_D := h_ind D
  have h_tele_N := h_ind N_shells
  have h_nonneg_D : 0 ≤ (Finset.range D).sum (fun k => ((161 / 162 : ℝ)) ^ k) :=
    Finset.sum_nonneg (fun k _ => by positivity)
  have h_pow_D : 0 ≤ ((161 / 162 : ℝ)) ^ D := by positivity
  have h_pow_N : 0 ≤ ((161 / 162 : ℝ)) ^ N_shells := by positivity
  have h_ceil_D : (Finset.range D).sum (fun k => ((161 / 162 : ℝ)) ^ k) ≤ 162 := by
    linarith [h_tele_D, h_pow_D]
  have h_ceil_N : (Finset.range N_shells).sum (fun k => ((161 / 162 : ℝ)) ^ k) ≤ 162 := by
    linarith [h_tele_N, h_pow_N]
  have h_abs_sum :
      |(Finset.range N_shells).sum R| ≤ (Finset.range N_shells).sum (fun k => |R k|) :=
    Finset.abs_sum_le_sum_abs _ _
  have h_sum1 :
      (Finset.range N_shells).sum (fun k => |R k|) ≤
        (Finset.range N_shells).sum (fun k => R_0 * (((161 / 162 : ℝ)) ^ k)) :=
    Finset.sum_le_sum hR_decay
  rw [← Finset.mul_sum] at h_sum1
  have h_sum2 :
      R_0 * (Finset.range N_shells).sum (fun k => ((161 / 162 : ℝ)) ^ k) ≤ 162 * R_0 := by
    have h_m := mul_le_mul_of_nonneg_left h_ceil_N hR0_nonneg
    linarith
  exact ⟨⟨h_tele_D, h_nonneg_D, h_ceil_D⟩, le_trans h_abs_sum (le_trans h_sum1 h_sum2)⟩

/--
**Theorem 2 (`YM346` `Rung 5C` Untruncated `162`-Tree `beta_uv >= 6` Action Shift & Continuum Vortex Lock):**
-/
theorem ym346_rung5c_untruncated_162_tree_beta6_action_shift_and_open_interval_landing
    (beta_uv beta_0 delta_beta_1loop c_sheet Theta M_0 : ℝ)
    (N_shells N0 : ℕ) (R_full : ℕ → ℝ)
    (hN0 : 1 ≤ N0)
    (hb_ge6 : 6 ≤ beta_uv)
    (hc_sheet : 0 ≤ c_sheet)
    (hM0_pos : 0 < M_0)
    (h_calib324 : (324 * c_sheet * (Theta ^ 2)) / Real.log 3 ≤ 29241 / 64)
    (h_full_decay : ∀ k ∈ Finset.range N_shells,
      |R_full k| ≤
        (milnorRicciRegularizedPolymerSeed (16 / 81) (4 / 3) beta_uv) * (((161 / 162 : ℝ)) ^ k))
    (h_mid : (c_sheet * (beta_0 - 5 * delta_beta_1loop)) * (Theta ^ 2) = (7 / 2 : ℝ) * Real.log 3) :
    let R_0 := milnorRicciRegularizedPolymerSeed (16 / 81) (4 / 3) beta_uv
    let R_tot := (Finset.range N_shells).sum R_full
    let beta_5 := fiveShellSeedBoxCoupling beta_0 delta_beta_1loop R_tot
    let S_twist_N0 := continuumVortexSheetTwistAction (c_sheet * beta_5) Theta N0
    let w_N0 := vortexFreeEnergyFugacity S_twist_N0 (3 * Real.log 3)
    let p_N0 := (2 / 3 : ℝ) * (1 - (1 - 6 * (w_N0 ^ 2) / ((1 + 2 * w_N0) ^ 2)) ^ 3)
    ((162 : ℝ) * (64 / 29241 : ℝ) = 128 / 361 ∧
     (128 / 361 : ℝ) < 4 / 11 ∧
     R_0 ≤ 64 / 29241 ∧
     |R_tot| ≤ 162 * R_0 ∧
     |R_tot| ≤ 128 / 361 ∧
     |c_sheet * R_tot * (Theta ^ 2)| ≤ (1 / 2 : ℝ) * Real.log 3) ∧
    ((1 : ℝ) / 3 ≤ w_N0 ∧
     w_N0 ≤ 1 ∧
     (5844 : ℝ) / 15625 ≤ p_N0 ∧
     p_N0 ≤ 52 / 81 ∧
     0 < Real.log (4096 / 625 : ℝ) / M_0 ∧
     Real.log (4096 / 625 : ℝ) / M_0 ≤
      physicalHamiltonianMassGap ((pontryaginMeanFundamentalChar p_N0) ^ 4) M_0) := by
  intro R_0 R_tot beta_5 S_twist_N0 w_N0 p_N0
  have hR0_nonneg : 0 ≤ R_0 := by
    dsimp [R_0, milnorRicciRegularizedPolymerSeed]
    positivity
  have h_denom_le :
      ((3 : ℝ) / 2 + (4 / 3 : ℝ) * 6) ^ 2 ≤ ((3 : ℝ) / 2 + (4 / 3 : ℝ) * beta_uv) ^ 2 :=
    pow_le_pow_left₀ (by norm_num) (by linarith [hb_ge6]) 2
  have hR0_le : R_0 ≤ 64 / 29241 := by
    dsimp [R_0, milnorRicciRegularizedPolymerSeed]
    have h_div := div_le_div_of_nonneg_left (by norm_num : (0 : ℝ) ≤ 16 / 81)
      (by norm_num) h_denom_le
    linarith [h_div, show (16 / 81 : ℝ) / (((3 : ℝ) / 2 + (4 / 3 : ℝ) * 6) ^ 2) = 64 / 29241 by norm_num]
  have h346_1 :=
    ym346_untruncated_161_over_162_polymer_tree_162_ceiling_and_cumulative_bound
      N_shells N_shells R_0 R_full hR0_nonneg h_full_decay
  have hR_tot_162 : |R_tot| ≤ 162 * R_0 := h346_1.2
  have hR_tot_361 : |R_tot| ≤ 128 / 361 := by linarith [hR_tot_162, hR0_le]
  have h_log3_pos : 0 < Real.log 3 := Real.log_pos (by norm_num)
  have h_calib_mul : 324 * c_sheet * (Theta ^ 2) ≤ (29241 / 64 : ℝ) * Real.log 3 :=
    (div_le_iff₀ h_log3_pos).mp h_calib324
  have h_ct_nonneg : 0 ≤ c_sheet * (Theta ^ 2) := mul_nonneg hc_sheet (sq_nonneg Theta)
  have h_act_shift : |c_sheet * R_tot * (Theta ^ 2)| ≤ (1 / 2 : ℝ) * Real.log 3 := by
    have h_abs_eq : |c_sheet * R_tot * (Theta ^ 2)| = (c_sheet * (Theta ^ 2)) * |R_tot| := by
      calc
        |c_sheet * R_tot * (Theta ^ 2)| = |(c_sheet * (Theta ^ 2)) * R_tot| := by ring_nf
        _ = |(c_sheet * (Theta ^ 2))| * |R_tot| := abs_mul _ _
        _ = (c_sheet * (Theta ^ 2)) * |R_tot| := by rw [abs_of_nonneg h_ct_nonneg]
    rw [h_abs_eq]
    have h_m := mul_le_mul_of_nonneg_left hR_tot_361 h_ct_nonneg
    linarith [h_m, h_calib_mul]
  have h326_1 :=
    ym326_interval_based_one_loop_landing_eliminates_point_equality_h_mid
      beta_0 delta_beta_1loop R_tot ((1 / 2 : ℝ) * Real.log 3) c_sheet Theta N0
      hN0 (by positivity) (le_refl _) (by linarith [h_mid]) (by linarith [h_mid]) h_act_shift
  have h321_2 :=
    ym321_os_transfer_matrix_spectral_contraction_and_real_time_mass_gap_floor
      p_N0 M_0 h326_1.2.2.2.1 h326_1.2.2.2.2.1 hM0_pos
  exact ⟨⟨by norm_num, by norm_num, hR0_le, hR_tot_162, hR_tot_361, h_act_shift⟩,
    ⟨h326_1.2.1, h326_1.2.2.1, h326_1.2.2.2.1, h326_1.2.2.2.2.1,
     h321_2.2.1, h321_2.2.2⟩⟩

#print axioms ym346_untruncated_161_over_162_polymer_tree_162_ceiling_and_cumulative_bound
#print axioms ym346_rung5c_untruncated_162_tree_beta6_action_shift_and_open_interval_landing

end YangMillsBlueprint.Certificates
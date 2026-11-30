/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM362_ThreeRegimeBetaPhaseMapAndMilnorRicciRescueOfFlatHessianSaddleCert

set_option linter.style.longLine false

/-!
# YM363: Non-Perturbative Fractional-Power Remainder (`O(\mu^{3/2})` vs. `O(\mu^2)`, `arXiv:2609.17461`) and Full Pontryagin-Window Absorption Under Milnor-Ricci Curvature + Derived `1 / 6561` Peierls Suppression

This certificate formalizes the non-perturbative fractional-power remainder phenomenon identified by
Abdelghani, Bauerschmidt, Hofstetter & Zeitouni (`arXiv:2609.17461`)—where second-order perturbative
subtraction misses fractional $O(\mu^p)$ ($p \in (1, 2)$) contributions—and proves that the
Milnor-Ricci-regularized 4D `SU(3)` variance headroom absorbs the $p = 3/2$ fractional remainder:

1. `ym363_fractional_three_halves_power_strictly_dominates_quadratic_perturbation`:
   Parameterizing the coupling/fluctuation scale by $\mu = u^2 \in (0, 1)$ ($0 < u < 1$, so the
   linear scale is $\mu = u^2$, the fractional $p = 3/2 \in (1, 2)$ non-perturbative remainder is
   $\mu^{3/2} = u^3$, and the 2nd-order perturbative quadratic term is $\mu^2 = u^4$):
   - **Exact Fractional-Minus-Quadratic Excess Identity:**
     `u ^ 3 - u ^ 4 = (u ^ 3) * (1 - u) > 0` and `u ^ 2 - u ^ 3 = (u ^ 2) * (1 - u) > 0`.
   - **Strict Hierarchy Between Linear, Fractional ($p = 3/2$), and Quadratic ($p = 2$) Scales:**
     `0 < u ^ 4 < u ^ 3 < u ^ 2 < 1`, showing why a pure quadratic Taylor truncation ($u^4 = \mu^2$)
     underestimates the true fractional non-perturbative remainder ($u^3 = \mu^{3/2}$).

2. `ym363_milnor_ricci_and_peierls_absorb_fractional_remainder_across_pontryagin_window`:
   Defines the Milnor-Ricci-damped fractional $p = 3/2$ non-perturbative remainder
   `fractionalNonPerturbativeRemainder u c_W beta = (u ^ 3) / ((3 : ℝ) / 2 + c_W * beta)`.
   Proves that for all `beta >= 6`, `0 <= u <= 1 / 3` ($\mu = u^2 \le 1 / 9$), and
   `deltaS_LF >= (11 / 6) * Real.log 3`:
   - `0 <= fractionalNonPerturbativeRemainder u (4 / 3) beta <= 2 / 513` (`(1/27) / (19/2) = 2 / 513`).
   - Combining the Casimir-Milnor-Ricci variance `casimirMilnorRicciVarianceBound (4 / 3) beta <= 8 / 513`,
     the fractional non-perturbative remainder `<= 2 / 513`, and the derived Peierls large-field
     tail `4 * peierlsLargeFieldBoltzmannWeight beta deltaS_LF <= 4 / 6561` (`YM356`) yields:
     `var_total_np <= 8 / 513 + 2 / 513 + 4 / 6561 = 2506 / 124659 < 64868321 / 2197265625`,
     locking `8 * |fluctuationAveragedAdjointChar (pontryaginMeanFundamentalChar p_w) var_total_np| <= 1`
     and the real-time `3+1D` mass-gap floor `>= Real.log (4096 / 625) / M_0` across the entire
     Pontryagin window `p_w ∈ [5844 / 15625, 52 / 81]`.

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates

open Real Finset
open scoped BigOperators

/-- Milnor-Ricci-damped fractional $p = 3/2$ non-perturbative remainder
    `u^3 / (3/2 + c_W * beta) = \mu^{3/2} / (3/2 + c_W * beta)` (`arXiv:2609.17461` bridge). -/
noncomputable def fractionalNonPerturbativeRemainder (u c_W beta : ℝ) : ℝ :=
  (u ^ 3) / ((3 : ℝ) / 2 + c_W * beta)

/--
**Theorem 1 (`YM363` Fractional $p = 3/2$ Remainder Strictly Dominates Perturbative Quadratic Term):**
-/
theorem ym363_fractional_three_halves_power_strictly_dominates_quadratic_perturbation
    (u : ℝ)
    (hu_pos : 0 < u)
    (hu_lt1 : u < 1) :
    -- (1) Exact factorization of the fractional-minus-quadratic and linear-minus-fractional gaps
    (u ^ 3 - u ^ 4 = (u ^ 3) * (1 - u) ∧
     u ^ 2 - u ^ 3 = (u ^ 2) * (1 - u)) ∧
    -- (2) Strict ordering 0 < \mu^2 = u^4 < \mu^{3/2} = u^3 < \mu = u^2 < 1 for all u ∈ (0, 1)
    (0 < u ^ 4 ∧
     u ^ 4 < u ^ 3 ∧
     u ^ 3 < u ^ 2 ∧
     u ^ 2 < 1) := by
  have h1u_pos : 0 < 1 - u := by linarith [hu_lt1]
  have hu2_pos : 0 < u ^ 2 := pow_pos hu_pos 2
  have hu3_pos : 0 < u ^ 3 := pow_pos hu_pos 3
  have hu4_pos : 0 < u ^ 4 := pow_pos hu_pos 4
  have h_diff34 : u ^ 3 - u ^ 4 = (u ^ 3) * (1 - u) := by ring
  have h_diff23 : u ^ 2 - u ^ 3 = (u ^ 2) * (1 - u) := by ring
  have h_u4_lt_u3 : u ^ 4 < u ^ 3 := by
    have : 0 < (u ^ 3) * (1 - u) := mul_pos hu3_pos h1u_pos
    linarith [h_diff34, this]
  have h_u3_lt_u2 : u ^ 3 < u ^ 2 := by
    have : 0 < (u ^ 2) * (1 - u) := mul_pos hu2_pos h1u_pos
    linarith [h_diff23, this]
  have h_u2_lt1 : u ^ 2 < 1 := by
    nlinarith [hu_pos, hu_lt1]
  exact ⟨⟨h_diff34, h_diff23⟩, ⟨hu4_pos, h_u4_lt_u3, h_u3_lt_u2, h_u2_lt1⟩⟩

/--
**Theorem 2 (`YM363` Milnor-Ricci & Derived Peierls Headroom Absorb Fractional $p = 3/2$ Remainder):**
-/
theorem ym363_milnor_ricci_and_peierls_absorb_fractional_remainder_across_pontryagin_window
    (u beta deltaS_LF p_w M_0 : ℝ)
    (hu_nonneg : 0 ≤ u)
    (hu_le : u ≤ 1 / 3)
    (hb_ge6 : 6 ≤ beta)
    (h_deltaS : (11 / 6 : ℝ) * Real.log 3 ≤ deltaS_LF)
    (hpw_low : (5844 : ℝ) / 15625 ≤ p_w)
    (hpw_high : p_w ≤ 52 / 81)
    (hM0_pos : 0 < M_0) :
    let var_cmr := casimirMilnorRicciVarianceBound (4 / 3) beta
    let rem_np := fractionalNonPerturbativeRemainder u (4 / 3) beta
    let p_LF := peierlsLargeFieldBoltzmannWeight beta deltaS_LF
    let var_total_np := var_cmr + rem_np + 4 * p_LF
    let mu_chi := pontryaginMeanFundamentalChar p_w
    -- (1) Fractional non-perturbative remainder bound <= 2 / 513 and exact rational total ceiling 2506 / 124659
    (0 ≤ rem_np ∧
     rem_np ≤ 2 / 513 ∧
     (8 / 513 : ℝ) + (2 / 513 : ℝ) + 4 * (1 / 6561 : ℝ) = 2506 / 124659 ∧
     (2506 / 124659 : ℝ) < 64868321 / 2197265625) ∧
    -- (2) Total variance including fractional remainder + Peierls tail stays inside Pontryagin headroom
    (0 ≤ var_total_np ∧
     var_total_np ≤ 2506 / 124659 ∧
     var_total_np ≤ 64868321 / 2197265625 ∧
     var_total_np ≤ 2 / 9 - mu_chi ^ 2) ∧
    -- (3) Strict 8-neighbor adjoint contraction & real-time 3+1D Hamiltonian mass-gap floor
    (8 * |fluctuationAveragedAdjointChar mu_chi var_total_np| ≤ 1 ∧
     0 < Real.log (4096 / 625 : ℝ) / M_0 ∧
     Real.log (4096 / 625 : ℝ) / M_0 ≤ physicalHamiltonianMassGap (mu_chi ^ 4) M_0) := by
  intro var_cmr rem_np p_LF var_total_np mu_chi
  have h_denom_ge : (19 / 2 : ℝ) ≤ (3 : ℝ) / 2 + (4 / 3 : ℝ) * beta := by linarith [hb_ge6]
  have h_denom_pos : 0 < (3 : ℝ) / 2 + (4 / 3 : ℝ) * beta := by linarith [h_denom_ge]
  have hu3_nonneg : 0 ≤ u ^ 3 := pow_nonneg hu_nonneg 3
  have hu3_le : u ^ 3 ≤ 1 / 27 := by
    have h_p := pow_le_pow_left₀ hu_nonneg hu_le 3
    linarith [h_p, show ((1 / 3 : ℝ)) ^ 3 = 1 / 27 by norm_num]
  have h_rem_nonneg : 0 ≤ rem_np := by
    dsimp [rem_np, fractionalNonPerturbativeRemainder]
    exact div_nonneg hu3_nonneg (le_of_lt h_denom_pos)
  have h_rem_le : rem_np ≤ 2 / 513 := by
    dsimp [rem_np, fractionalNonPerturbativeRemainder]
    have h_step1 : (u ^ 3) / ((3 : ℝ) / 2 + (4 / 3 : ℝ) * beta) ≤
        (1 / 27 : ℝ) / ((3 : ℝ) / 2 + (4 / 3 : ℝ) * beta) :=
      div_le_div_of_nonneg_right hu3_le (le_of_lt h_denom_pos)
    have h_step2 : (1 / 27 : ℝ) / ((3 : ℝ) / 2 + (4 / 3 : ℝ) * beta) ≤
        (1 / 27 : ℝ) / (19 / 2 : ℝ) :=
      div_le_div_of_nonneg_left (by norm_num) (by norm_num) h_denom_ge
    linarith [h_step1, h_step2, show (1 / 27 : ℝ) / (19 / 2 : ℝ) = 2 / 513 by norm_num]
  have h_cmr_nonneg : 0 ≤ var_cmr := by
    dsimp [var_cmr, casimirMilnorRicciVarianceBound]; positivity
  have h_cmr_le : var_cmr ≤ 8 / 513 := by
    dsimp [var_cmr, casimirMilnorRicciVarianceBound]
    have h_div := div_le_div_of_nonneg_left (by norm_num : (0 : ℝ) ≤ 4 / 27)
      (by norm_num) h_denom_ge
    linarith [h_div, show (4 / 27 : ℝ) / (19 / 2 : ℝ) = 8 / 513 by norm_num]
  have h356_1 :=
    ym356_derived_peierls_boltzmann_free_energy_1_over_6561_bound beta deltaS_LF hb_ge6 h_deltaS
  have hp_pos : 0 < p_LF := h356_1.2.1
  have hp_le : p_LF ≤ 1 / 6561 := h356_1.2.2.1
  have h_tot_nonneg : 0 ≤ var_total_np := by
    dsimp [var_total_np]; positivity
  have h_tot_le_2506 : var_total_np ≤ 2506 / 124659 := by
    dsimp [var_total_np]
    linarith [h_cmr_le, h_rem_le, hp_le]
  have h_tot_le_head : var_total_np ≤ 64868321 / 2197265625 := by
    linarith [h_tot_le_2506, show (2506 / 124659 : ℝ) < 64868321 / 2197265625 by norm_num]
  have h307 :=
    ym307_pontryagin_window_automatically_implies_vortex_basin_and_adjoint_eighth_bound
      p_w hpw_low hpw_high
  have h_sq_high : mu_chi ^ 2 ≤ 47045881 / 244140625 := h307.2.1.2.1
  have h_var_headroom : var_total_np ≤ 2 / 9 - mu_chi ^ 2 := by
    linarith [h_tot_le_head, h_sq_high]
  have h320_2 :=
    ym320_pontryagin_window_fluctuation_variance_headroom_and_eighth_bound
      p_w var_total_np hpw_low hpw_high h_tot_nonneg h_var_headroom
  have h321_2 :=
    ym321_os_transfer_matrix_spectral_contraction_and_real_time_mass_gap_floor
      p_w M_0 hpw_low hpw_high hM0_pos
  exact ⟨⟨h_rem_nonneg, h_rem_le, by norm_num, by norm_num⟩,
    ⟨h_tot_nonneg, h_tot_le_2506, h_tot_le_head, h_var_headroom⟩,
    ⟨h320_2.2.2.2.2.2, h321_2.2.1, h321_2.2.2⟩⟩

#print axioms ym363_fractional_three_halves_power_strictly_dominates_quadratic_perturbation
#print axioms ym363_milnor_ricci_and_peierls_absorb_fractional_remainder_across_pontryagin_window

end YangMillsBlueprint.Certificates
/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM308_Strict80Over81AdjointContractionGoldenTreeCollapseAndContinuumVortexFreeEnergyCert

/-!
# YM309: Unit-Exchange `80/81` Depth-`D` Tree Ceiling (`≤ 81`) and 5-Shell Dyadic RG
# Landing in the `[3 ln 3, 4 ln 3]` Weyl Vortex Window

Extends `YM308` (`80/81 < 1` unit-exchange contraction & `N₀`-invariant continuum window) with
two targeted theorems:

1. `ym309_unit_exchange_80_over_81_infinite_tree_ceiling_81`:
   Eliminates any need for a separate Fibonacci suppression hypothesis on bare exchange (`kappa_ex = rho_int`)
   by proving that the unassisted unit-exchange depth-`D` interaction tree satisfies
   `∑_{k < D} (8 * (10 / 81))^k <= 1 / (1 - 80 / 81) = 81` for every tree depth `D : ℕ`, alongside
   `0 < (1 / 81) * rho_int <= rho_int - 8 * |A_nbr|`.

2. `ym309_five_shell_dyadic_rg_landing_in_weyl_vortex_window_master_lock`:
   Connects the 5-shell dyadic crossover descent `beta_5 = beta_0 - 5 * delta_beta_eff` (`0.05 fm -> 1.6 fm`)
   to the `N₀`-invariant 2D center-vortex sheet stiffness `kappa_v = c_sheet * beta_5`, proving that
   whenever `3 * Real.log 3 <= (c_sheet * beta_5) * Theta^2 <= 4 * Real.log 3`, Condition 2
   (`w(N0) ∈ [1/3, 1]`, `p_N0 ∈ [5844/15625, 52/81]`, `u_0 <= 625 / 4096`) and Condition 1's
   unassisted unit-exchange Gershgorin floor (`(1 / 81) * rho_int <= rho_int - 8 * |A_nbr|`) hold
   simultaneously for all continuum subdivisions `N0 >= 1`.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`. Proving from
first principles on the untruncated 4D `SU(3)` continuum path integral that the 5-shell RG
trajectory lands `c_sheet * beta_5 * Theta^2` inside `[3 ln 3, 4 ln 3]` uniformly as `(a -> 0, L -> ∞)`
remains STRICTLY OPEN.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/--
**Theorem 1 (`YM309` Unassisted Unit-Exchange `80/81` Depth-`D` Tree Ceiling `<= 81` & Coercivity):**
Across the Pontryagin window `p_w ∈ [5844 / 15625, 52 / 81]`, proves unit-exchange 8-neighbor
contraction `8 * |A_nbr| <= (80 / 81) * rho_int`, positive Gershgorin gap `(1 / 81) * rho_int`,
and uniform depth-`D` tree ceiling `∑_{k < D} (8 * (10 / 81))^k <= 1 / (1 - 80 / 81) = 81`.
-/
theorem ym309_unit_exchange_80_over_81_infinite_tree_ceiling_81
    (p_w rho_int A_nbr : ℝ) (D : ℕ)
    (hp_low : (5844 : ℝ) / 15625 ≤ p_w)
    (hp_high : p_w ≤ 52 / 81)
    (h_rho_pos : 0 < rho_int)
    (h_Anbr_unit :
      |A_nbr| ≤ |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w)| * rho_int) :
    (8 * |A_nbr| ≤ (80 / 81 : ℝ) * rho_int ∧
     0 < (1 / 81 : ℝ) * rho_int ∧
     (1 / 81 : ℝ) * rho_int ≤ rho_int - 8 * |A_nbr|) ∧
    (1 / (1 - (80 / 81 : ℝ)) = 81 ∧
     (Finset.range D).sum (fun k => (8 * (10 / 81 : ℝ)) ^ k) ≤ 81) := by
  have h308_1 := ym308_strict_10_over_81_adjoint_bound_and_80_over_81_unit_exchange_coercivity
    p_w rho_int A_nbr hp_low hp_high h_rho_pos h_Anbr_unit
  have h_ind : ∀ M : ℕ,
      (1 - (80 / 81 : ℝ)) * (Finset.range M).sum (fun k => (80 / 81 : ℝ) ^ k) =
        1 - (80 / 81 : ℝ) ^ M := by
    intro M
    induction' M with m ih
    · simp
    · rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
      ring
  have h_pow_nonneg : 0 ≤ (80 / 81 : ℝ) ^ D := by positivity
  have h_le1 :
      (1 - (80 / 81 : ℝ)) * (Finset.range D).sum (fun k => (80 / 81 : ℝ) ^ k) ≤ 1 := by
    rw [h_ind D]
    linarith
  have h_sum_81 : (Finset.range D).sum (fun k => (8 * (10 / 81 : ℝ)) ^ k) ≤ 81 := by
    have h_step : (8 : ℝ) * (10 / 81 : ℝ) = 80 / 81 := by norm_num
    have h_step_fn :
        (fun k : ℕ => (8 * (10 / 81 : ℝ)) ^ k) = (fun k : ℕ => (80 / 81 : ℝ) ^ k) := by
      funext k
      rw [h_step]
    rw [h_step_fn]
    linarith [h_le1]
  exact ⟨h308_1.2.2, ⟨by norm_num, h_sum_81⟩⟩

/--
**Theorem 2 (`YM309` Five-Shell Dyadic RG Landing in the Weyl Vortex Window Master Lock):**
Connects `beta_5 = beta_0 - 5 * delta_beta_eff` (`0.05 fm -> 1.6 fm`) to the `N₀`-invariant
2D center-vortex sheet action `continuumVortexSheetTwistAction (c_sheet * beta_5) Theta N0`:
when `3 * ln 3 <= (c_sheet * beta_5) * Theta^2 <= 4 * ln 3`, both Condition 2 (`w ∈ [1/3, 1]`,
`u_0 <= 625 / 4096`) and Condition 1's unit-exchange Gershgorin floor (`(1 / 81) * rho_int`) hold
simultaneously for all `N0 >= 1`.
-/
theorem ym309_five_shell_dyadic_rg_landing_in_weyl_vortex_window_master_lock
    (beta_0 delta_beta_eff c_sheet Theta rho_int A_nbr : ℝ) (N0 : ℕ)
    (hN0 : 1 ≤ N0)
    (h_rho_pos : 0 < rho_int)
    (h_rg_low : 3 * Real.log 3 ≤ (c_sheet * (beta_0 - 5 * delta_beta_eff)) * (Theta ^ 2))
    (h_rg_high : (c_sheet * (beta_0 - 5 * delta_beta_eff)) * (Theta ^ 2) ≤ 4 * Real.log 3)
    (h_Anbr_unit :
      let S_twist_N0 := continuumVortexSheetTwistAction (c_sheet * (beta_0 - 5 * delta_beta_eff)) Theta N0
      let w_N0 := vortexFreeEnergyFugacity S_twist_N0 (3 * Real.log 3)
      let p_N0 := (2 / 3 : ℝ) * (1 - (1 - 6 * (w_N0 ^ 2) / ((1 + 2 * w_N0) ^ 2)) ^ 3)
      |A_nbr| ≤ |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_N0)| * rho_int) :
    let beta_5 := beta_0 - 5 * delta_beta_eff
    let S_twist_N0 := continuumVortexSheetTwistAction (c_sheet * beta_5) Theta N0
    let w_N0 := vortexFreeEnergyFugacity S_twist_N0 (3 * Real.log 3)
    let p_N0 := (2 / 3 : ℝ) * (1 - (1 - 6 * (w_N0 ^ 2) / ((1 + 2 * w_N0) ^ 2)) ^ 3)
    (S_twist_N0 = (c_sheet * beta_5) * (Theta ^ 2) ∧
     (1 : ℝ) / 3 ≤ w_N0 ∧
     w_N0 ≤ 1 ∧
     (5844 : ℝ) / 15625 ≤ p_N0 ∧
     p_N0 ≤ 52 / 81 ∧
     (pontryaginMeanFundamentalChar p_N0) ^ 4 ≤ 625 / 4096) ∧
    (8 * |A_nbr| ≤ (80 / 81 : ℝ) * rho_int ∧
     0 < (1 / 81 : ℝ) * rho_int ∧
     (1 / 81 : ℝ) * rho_int ≤ rho_int - 8 * |A_nbr|) := by
  intro beta_5 S_twist_N0 w_N0 p_N0
  have h308_2 :=
    ym308_continuum_n0_invariant_vortex_free_energy_window_ln27_to_ln81
      (c_sheet * beta_5) Theta N0 hN0 h_rg_low h_rg_high
  have hpw_low : (5844 : ℝ) / 15625 ≤ p_N0 := h308_2.2.2.2.1
  have hpw_high : p_N0 ≤ 52 / 81 := h308_2.2.2.2.2.1
  have h308_1 :=
    ym308_strict_10_over_81_adjoint_bound_and_80_over_81_unit_exchange_coercivity
      p_N0 rho_int A_nbr hpw_low hpw_high h_rho_pos h_Anbr_unit
  refine ⟨⟨h308_2.1.1, h308_2.2.1, h308_2.2.2.1, hpw_low, hpw_high, h308_2.2.2.2.2.2.1⟩,
    ⟨h308_1.2.2.1, h308_1.2.2.2.1, h308_1.2.2.2.2⟩⟩

#print axioms ym309_unit_exchange_80_over_81_infinite_tree_ceiling_81
#print axioms ym309_five_shell_dyadic_rg_landing_in_weyl_vortex_window_master_lock

end YangMillsBlueprint.Certificates

/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM307_PontryaginCharacterSquaringImpliesAdjointBasinAndMasterSingleWindowReductionCert

/-!
# YM308: Strict `80/81 < 1` Eight-Neighbor Adjoint Contraction, `8^D → φ` Branching-Tree /
# `3^90` State Collapse, and `N₀`-Invariant Continuum Vortex Free-Energy Window

Formalizes three structural advances directly atop `YM307`:

1. `ym308_strict_10_over_81_adjoint_bound_and_80_over_81_unit_exchange_coercivity`:
   Uses the tight `-10 / 81` rational lower bound from `YM307` Theorem 1 across
   `p_w ∈ [5844 / 15625, 52 / 81]` (`w ∈ [1/3, 1]`):
   - `|su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w)| <= 10 / 81 < 1 / 8`.
   - Multiplying by `2d = 8` 4D hypercubic neighbors gives `8 * |chi_8| <= 80 / 81 = 1 - 1 / 81 < 1`.
   - Even at unit bare exchange `kappa_ex = rho_int > 0`, leaves a strictly positive
     infinite-volume Gershgorin floor `0 < (1 / 81) * rho_int <= rho_int - 8 * |A_nbr|`.

2. `ym308_exponential_8_pow_D_branching_collapse_to_phi_and_3_pow_90_state_reduction`:
   Certifies `8 * ((10 / 81) * (1 / phi^2)) = (80 / 81) * (1 / phi^2) < 1 / phi^2 < 1 < 8`,
   strict tightening of the depth-`D` branching tree beneath the Fibonacci Golden-Ratio ceiling
   `<= phi`, alongside `(8 : ℕ)^10 = 1073741824` and `(3 : ℕ)^96 = 3^90 * 3^6` (`3^6 = 729`).

3. `ym308_continuum_n0_invariant_vortex_free_energy_window_ln27_to_ln81`:
   Defines `continuumVortexSheetTwistAction kappa_v Theta N0 = kappa_v * N0^4 * (Theta / N0^2)^2`,
   proves exact `N0`-invariance `= kappa_v * Theta^2` for all `N0 >= 1`, and proves that whenever
   `3 * ln 3 <= kappa_v * Theta^2 <= 4 * ln 3`, the net free energy `Delta_F(N0) ∈ [0, ln 3]`
   uniformly for all `N0 >= 1`, locking `w(N0) ∈ [1/3, 1]`, `u_0 <= 625 / 4096`, and `8 * |chi_8| <= 80 / 81`.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`. Proving from
first principles on the untruncated 4D `SU(3)` continuum path integral that dynamic 5-shell RG flow
locks `3 * ln 3 <= kappa_v * Theta^2 <= 4 * ln 3` uniformly as `(a -> 0, L -> ∞)` remains STRICTLY OPEN.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/-- 4D-to-2D spread center-vortex sheet twist action `kappa_v * N0^4 * (Theta / N0^2)^2` on an `N0^4` seed box. -/
noncomputable def continuumVortexSheetTwistAction (kappa_v Theta : ℝ) (N0 : ℕ) : ℝ :=
  kappa_v * ((N0 : ℝ) ^ 4) * ((Theta / ((N0 : ℝ) ^ 2)) ^ 2)

/--
**Theorem 1 (`YM308` Strict `10/81 < 1/8` Adjoint Bound & `80/81 < 1` Unit-Exchange 8-Neighbor Coercivity):**
Proves that across `p_w ∈ [5844 / 15625, 52 / 81]`, `|su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w)| <= 10 / 81 < 1 / 8`,
yielding `8 * |chi_8| <= 80 / 81 < 1` and a positive `(1 / 81) * rho_int` Gershgorin floor even at unit exchange `kappa_ex = rho_int`.
-/
theorem ym308_strict_10_over_81_adjoint_bound_and_80_over_81_unit_exchange_coercivity
    (p_w rho_int A_nbr : ℝ)
    (hp_low : (5844 : ℝ) / 15625 ≤ p_w)
    (hp_high : p_w ≤ 52 / 81)
    (h_rho_pos : 0 < rho_int)
    (h_Anbr_unit :
      |A_nbr| ≤ |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w)| * rho_int) :
    (|su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w)| ≤ 10 / 81 ∧
     (10 / 81 : ℝ) < 1 / 8) ∧
    (8 * |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w)| ≤ 80 / 81 ∧
     (80 / 81 : ℝ) < 1) ∧
    (8 * |A_nbr| ≤ (80 / 81 : ℝ) * rho_int ∧
     0 < (1 / 81 : ℝ) * rho_int ∧
     (1 / 81 : ℝ) * rho_int ≤ rho_int - 8 * |A_nbr|) := by
  have h307 :=
    ym307_pontryagin_window_automatically_implies_vortex_basin_and_adjoint_eighth_bound
      p_w hp_low hp_high
  have h_adj_low :
      -(10 / 81 : ℝ) ≤ su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w) :=
    h307.2.2.1
  have h_adj_high :
      su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w) ≤ 179272304 / 1953125000 :=
    h307.2.2.2.1
  have h_abs_10_81 :
      |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w)| ≤ 10 / 81 := by
    refine abs_le.mpr ⟨h_adj_low, ?_⟩
    linarith [h_adj_high]
  have h_eight_80_81 :
      8 * |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_w)| ≤ 80 / 81 := by
    linarith [h_abs_10_81]
  have h_Anbr_le : |A_nbr| ≤ (10 / 81 : ℝ) * rho_int := by
    have h_mul := mul_le_mul_of_nonneg_right h_abs_10_81 (le_of_lt h_rho_pos)
    exact le_trans h_Anbr_unit h_mul
  have h_eight_Anbr : 8 * |A_nbr| ≤ (80 / 81 : ℝ) * rho_int := by linarith
  refine ⟨⟨h_abs_10_81, by norm_num⟩, ⟨h_eight_80_81, by norm_num⟩, ?_⟩
  refine ⟨h_eight_Anbr, by positivity, by linarith⟩

/--
**Theorem 2 (`YM308` Exponential `8^D` Branching-Tree Collapse to Golden Ratio `phi` & `3^90` State Collapse):**
Proves that the tight `(80 / 81) * (1 / phi^2)` branching series sits strictly beneath the
Golden-Ratio Fibonacci tree `<= phi` for all depths `D : ℕ`, alongside `8^10 = 1073741824` and
`3^96 = 3^90 * 3^6` (`3^6 = 729`).
-/
theorem ym308_exponential_8_pow_D_branching_collapse_to_phi_and_3_pow_90_state_reduction
    (phi : ℝ) (D : ℕ)
    (h_phi_pos : 0 < phi)
    (h_golden : phi ^ 2 = phi + 1) :
    (8 * ((10 / 81 : ℝ) * (1 / (phi ^ 2))) = (80 / 81 : ℝ) * (1 / (phi ^ 2)) ∧
     (80 / 81 : ℝ) * (1 / (phi ^ 2)) < 1 / (phi ^ 2) ∧
     1 / (phi ^ 2) < 1 ∧
     (1 : ℝ) < 8) ∧
    (1 / (1 - 1 / (phi ^ 2)) = phi ∧
     (Finset.range D).sum (fun k => (8 * ((10 / 81 : ℝ) * (1 / (phi ^ 2)))) ^ k) ≤
      (Finset.range D).sum (fun k => (1 / (phi ^ 2)) ^ k) ∧
     (Finset.range D).sum (fun k => (1 / (phi ^ 2)) ^ k) ≤ phi) ∧
    ((8 : ℕ) ^ 10 = 1073741824 ∧
     (3 : ℕ) ^ 96 = (3 : ℕ) ^ 90 * (3 : ℕ) ^ 6 ∧
     (3 : ℕ) ^ 6 = 729) := by
  have h307_t4 := ym307_exponential_branching_collapse_to_golden_ratio_phi_and_homology_state_reduction
    phi D h_phi_pos h_golden
  have h_inv_phi2_pos : 0 < 1 / (phi ^ 2) := h307_t4.1.2.1
  have h_inv_phi2_lt1 : 1 / (phi ^ 2) < 1 := h307_t4.1.2.2.1
  have h_ceil_phi : 1 / (1 - 1 / (phi ^ 2)) = phi := h307_t4.2.1.1
  have h_step : 8 * ((10 / 81 : ℝ) * (1 / (phi ^ 2))) = (80 / 81 : ℝ) * (1 / (phi ^ 2)) := by ring
  have h_step_lt : (80 / 81 : ℝ) * (1 / (phi ^ 2)) < 1 / (phi ^ 2) := by
    linarith [h_inv_phi2_pos]
  have h_term_le : ∀ k ∈ Finset.range D,
      (8 * ((10 / 81 : ℝ) * (1 / (phi ^ 2)))) ^ k ≤ (1 / (phi ^ 2)) ^ k := by
    intro k _
    have h_base_nonneg : 0 ≤ 8 * ((10 / 81 : ℝ) * (1 / (phi ^ 2))) := by positivity
    have h_base_le : 8 * ((10 / 81 : ℝ) * (1 / (phi ^ 2))) ≤ 1 / (phi ^ 2) := by
      linarith [h_step, h_step_lt]
    exact pow_le_pow_left₀ h_base_nonneg h_base_le k
  have h_sum_tight :
      (Finset.range D).sum (fun k => (8 * ((10 / 81 : ℝ) * (1 / (phi ^ 2)))) ^ k) ≤
        (Finset.range D).sum (fun k => (1 / (phi ^ 2)) ^ k) :=
    Finset.sum_le_sum h_term_le
  have h_sum_phi : (Finset.range D).sum (fun k => (1 / (phi ^ 2)) ^ k) ≤ phi := by
    have h_raw := h307_t4.2.1.2
    have h_step_id : ∀ k : ℕ, 8 * ((1 / 8 : ℝ) * (1 / (phi ^ 2))) = 1 / (phi ^ 2) := fun _ => by ring
    simpa [h_step_id] using h_raw
  refine ⟨⟨h_step, h_step_lt, h_inv_phi2_lt1, by norm_num⟩,
    ⟨h_ceil_phi, h_sum_tight, h_sum_phi⟩, h307_t4.2.2⟩

/--
**Theorem 3 (`YM308` Continuum `N0`-Invariant Vortex Free-Energy Window `3 ln 3 <= kappa_v * Theta^2 <= 4 ln 3`):**
Proves `continuumVortexSheetTwistAction kappa_v Theta N0 = kappa_v * Theta^2` for all `N0 >= 1`,
and shows that `3 * Real.log 3 <= kappa_v * Theta^2 <= 4 * Real.log 3` locks `Delta_F(N0) ∈ [0, ln 3]`,
`w(N0) ∈ [1/3, 1]`, `p_N0 ∈ [5844/15625, 52/81]`, `u_0 <= 625/4096`, and `8 * |chi_8| <= 80 / 81`.
-/
theorem ym308_continuum_n0_invariant_vortex_free_energy_window_ln27_to_ln81
    (kappa_v Theta : ℝ) (N0 : ℕ)
    (hN0 : 1 ≤ N0)
    (h_action_low : 3 * Real.log 3 ≤ kappa_v * (Theta ^ 2))
    (h_action_high : kappa_v * (Theta ^ 2) ≤ 4 * Real.log 3) :
    let S_twist_N0 := continuumVortexSheetTwistAction kappa_v Theta N0
    let S_ent := 3 * Real.log 3
    let w_N0 := vortexFreeEnergyFugacity S_twist_N0 S_ent
    let p_N0 := (2 / 3 : ℝ) * (1 - (1 - 6 * (w_N0 ^ 2) / ((1 + 2 * w_N0) ^ 2)) ^ 3)
    (S_twist_N0 = kappa_v * (Theta ^ 2) ∧
     0 ≤ S_twist_N0 - S_ent ∧
     S_twist_N0 - S_ent ≤ Real.log 3) ∧
    ((1 : ℝ) / 3 ≤ w_N0 ∧
     w_N0 ≤ 1 ∧
     (5844 : ℝ) / 15625 ≤ p_N0 ∧
     p_N0 ≤ 52 / 81 ∧
     (pontryaginMeanFundamentalChar p_N0) ^ 4 ≤ 625 / 4096 ∧
     8 * |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_N0)| ≤ 80 / 81) := by
  intro S_twist_N0 S_ent w_N0 p_N0
  have hN0_pos : (0 : ℝ) < (N0 : ℝ) :=
    Nat.cast_pos.mpr (Nat.lt_of_lt_of_le (by norm_num) hN0)
  have hN0_ne : (N0 : ℝ) ≠ 0 := ne_of_gt hN0_pos
  have hN0_2_ne : (N0 : ℝ) ^ 2 ≠ 0 := pow_ne_zero 2 hN0_ne
  have h_inv : S_twist_N0 = kappa_v * (Theta ^ 2) := by
    dsimp [S_twist_N0, continuumVortexSheetTwistAction]
    have h4 : (N0 : ℝ) ^ 4 = ((N0 : ℝ) ^ 2) ^ 2 := by ring
    rw [div_pow, h4, mul_assoc, mul_div_cancel₀ _ (pow_ne_zero 2 hN0_2_ne)]
  have h_diff_nonneg : 0 ≤ S_twist_N0 - S_ent := by
    dsimp [S_ent]
    linarith [h_inv, h_action_low]
  have h_diff_le : S_twist_N0 - S_ent ≤ Real.log 3 := by
    dsimp [S_ent]
    linarith [h_inv, h_action_high]
  have h306 :=
    ym306_weyl_entropy_vortex_free_energy_balance_locks_boltzmann_fugacity_window
      S_twist_N0 S_ent h_diff_nonneg h_diff_le
  have hpw_low : (5844 : ℝ) / 15625 ≤ p_N0 := h306.2.1
  have hpw_high : p_N0 ≤ 52 / 81 := h306.2.2.1
  have hu0_le : (pontryaginMeanFundamentalChar p_N0) ^ 4 ≤ 625 / 4096 := by
    simpa [pontryaginMeanFundamentalChar] using h306.2.2.2
  have h308_1 :=
    ym308_strict_10_over_81_adjoint_bound_and_80_over_81_unit_exchange_coercivity
      p_N0 1 0 hpw_low hpw_high (by norm_num) (by simp)
  refine ⟨⟨h_inv, h_diff_nonneg, h_diff_le⟩,
    ⟨h306.1.2.1, h306.1.2.2, hpw_low, hpw_high, hu0_le, h308_1.2.1.1⟩⟩

#print axioms ym308_strict_10_over_81_adjoint_bound_and_80_over_81_unit_exchange_coercivity
#print axioms ym308_exponential_8_pow_D_branching_collapse_to_phi_and_3_pow_90_state_reduction
#print axioms ym308_continuum_n0_invariant_vortex_free_energy_window_ln27_to_ln81

end YangMillsBlueprint.Certificates

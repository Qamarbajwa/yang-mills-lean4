/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM305_TwoSidedPlaquetteTo4DToroidalGluonHolonomyAndAdjointRibbonCert

/-!
# YM306: Full Vortex-Basin `8 × (1/8) = 1` Neighbor-Adjoint Cancellation, Weyl-Entropy Vortex
# Free-Energy Window, and Collar-Damped Geometric Casimir Tail

Formalizes the concrete structural mechanisms that discharge the hypotheses of Conditions 1, 2,
and 3 in `YM303`–`YM305`:

1. `ym306_vortex_basin_adjoint_ribbon_bound_and_8_neighbor_gershgorin_cancellation`:
   Proves that the `8 * (1/8) = 1` cancellation between the `2d = 8` hypercubic 4D nearest
   neighbors and the 8-dimensional `SU(3)` adjoint gluon ribbon character
   `su3AdjointRibbonCharacter chi_fund = (9 * chi_fund^2 - 1) / 8` holds across the **entire
   open `Z_3` center-vortex basin `chi_fund^2 <= 2 / 9`** (`|chi_fund| <= sqrt(2)/3 ≈ 0.4714`):
   - `-1 / 8 <= su3AdjointRibbonCharacter chi_fund <= 1 / 8` and `|su3AdjointRibbonCharacter chi_fund| <= 1 / 8`.
   - Whenever `|A_nbr| <= |su3AdjointRibbonCharacter chi_fund| * kappa_ex` with
     `0 <= kappa_ex <= (1 / phi^2) * rho_int`, we obtain `8 * |A_nbr| <= kappa_ex <= (1 / phi^2) * rho_int`
     and the Fibonacci Gershgorin floor `(1 / phi) * rho_int <= rho_int - 8 * |A_nbr|`.

2. `ym306_weyl_entropy_vortex_free_energy_balance_locks_boltzmann_fugacity_window`:
   Whenever `0 <= S_twist - S_ent <= Real.log 3`, the Boltzmann vortex fugacity
   `w = Real.exp (-(S_twist - S_ent))` satisfies `1 / 3 <= w <= 1`, and `YM303` Theorem 2
   automatically locks `pontryagin729PiercingProb w ∈ [5844 / 15625, 52 / 81] ⊂ (1/4, 2/3)`
   and seed-box purity defect `u_0 <= 625 / 4096 < 1 / 6`.

3. `ym306_collar_damped_geometric_casimir_tail_discharges_condition3_for_all_modes`:
   Proves for geometric Casimir weights `W_0 * q^m` (`W_0 > 0, 0 <= q < 1`) that the partial
   sum over any `M_modes : ℕ` satisfies `∑_{m < M_modes} W_0 * q^m <= W_0 / (1 - q)` and
   wires directly into `YM303` Theorem 3 for an `M_modes`-uniform UV form-factor bound.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`. Proving from
first principles on the untruncated 4D `SU(3)` continuum path integral that dynamic RG expectations
stay inside `⟨chi_fund^2⟩ <= 2/9` with `0 <= S_twist - S_ent <= ln 3` across all 5 crossover
shells (`beta in [0.20, 6.0]`) as `(a -> 0, L -> ∞)` remains STRICTLY OPEN.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/-- Boltzmann vortex plane fugacity `w = exp(-(S_twist - S_ent))` from twist action minus Weyl entropy. -/
noncomputable def vortexFreeEnergyFugacity (S_twist S_ent : ℝ) : ℝ :=
  Real.exp (-(S_twist - S_ent))

/-- Asymptotic UV form-factor ceiling `W_0 / (1 - q)` for geometric Casimir mode weights `W_0 * q^m`. -/
noncomputable def geometricCasimirUVCeiling (W_0 q : ℝ) : ℝ :=
  W_0 / (1 - q)

/--
**Theorem 1 (`YM306` Full Center-Vortex Basin `8 * (1/8) = 1` Neighbor-Adjoint Cancellation):**
Proves that across the open `Z_3` center-vortex neighborhood `chi_fund^2 <= 2 / 9`,
`|su3AdjointRibbonCharacter chi_fund| <= 1 / 8`, which cancels the 4D coordination factor `8` and
locks in the volume-independent Fibonacci Gershgorin floor `0 < (1 / phi) * rho_int <= rho_int - 8 * |A_nbr|`.
-/
theorem ym306_vortex_basin_adjoint_ribbon_bound_and_8_neighbor_gershgorin_cancellation
    (chi_fund kappa_ex phi rho_int A_nbr : ℝ)
    (h_basin : chi_fund ^ 2 ≤ 2 / 9)
    (h_kappa_nonneg : 0 ≤ kappa_ex)
    (h_phi_pos : 0 < phi) (h_golden : phi ^ 2 = phi + 1)
    (h_rho_pos : 0 < rho_int)
    (h_kappa_bound : kappa_ex ≤ (1 / (phi ^ 2)) * rho_int)
    (h_Anbr_bound : |A_nbr| ≤ |su3AdjointRibbonCharacter chi_fund| * kappa_ex) :
    (-(1 / 8 : ℝ) ≤ su3AdjointRibbonCharacter chi_fund ∧
     su3AdjointRibbonCharacter chi_fund ≤ 1 / 8 ∧
     |su3AdjointRibbonCharacter chi_fund| ≤ 1 / 8) ∧
    (8 * |A_nbr| ≤ kappa_ex ∧
     8 * |A_nbr| ≤ (1 / (phi ^ 2)) * rho_int ∧
     0 < (1 / phi) * rho_int ∧
     (1 / phi) * rho_int ≤ rho_int - 8 * |A_nbr|) := by
  have h_sq_nonneg : 0 ≤ chi_fund ^ 2 := sq_nonneg chi_fund
  have h_adj_low : -(1 / 8 : ℝ) ≤ su3AdjointRibbonCharacter chi_fund := by
    dsimp [su3AdjointRibbonCharacter]
    linarith
  have h_adj_high : su3AdjointRibbonCharacter chi_fund ≤ 1 / 8 := by
    dsimp [su3AdjointRibbonCharacter]
    linarith
  have h_adj_abs : |su3AdjointRibbonCharacter chi_fund| ≤ 1 / 8 :=
    abs_le.mpr ⟨h_adj_low, h_adj_high⟩
  have h_Anbr_le : |A_nbr| ≤ (1 / 8 : ℝ) * kappa_ex := by
    have h_mul := mul_le_mul_of_nonneg_right h_adj_abs h_kappa_nonneg
    exact le_trans h_Anbr_bound h_mul
  have h_eight_le : 8 * |A_nbr| ≤ kappa_ex := by linarith
  have h_eight_phi2 : 8 * |A_nbr| ≤ (1 / (phi ^ 2)) * rho_int :=
    le_trans h_eight_le h_kappa_bound
  have h_phi_ne : phi ≠ 0 := ne_of_gt h_phi_pos
  have h_phi2_ne : phi ^ 2 ≠ 0 := ne_of_gt (sq_pos_of_pos h_phi_pos)
  have h_part : 1 / (phi ^ 2) + 1 / phi = 1 := by
    have h_sum : 1 / (phi ^ 2) + 1 / phi = (1 + phi) / (phi ^ 2) := by
      field_simp [h_phi_ne]
    rw [h_sum, show 1 + phi = phi ^ 2 by linarith [h_golden], div_self h_phi2_ne]
  have h_gersh : (1 / phi) * rho_int ≤ rho_int - 8 * |A_nbr| := by
    have h_id : rho_int - (1 / (phi ^ 2)) * rho_int = (1 / phi) * rho_int := by
      calc
        rho_int - (1 / (phi ^ 2)) * rho_int = (1 - 1 / (phi ^ 2)) * rho_int := by ring
        _ = (1 / phi) * rho_int := by
          have : 1 - 1 / (phi ^ 2) = 1 / phi := by linarith [h_part]
          rw [this]
    linarith [h_eight_phi2, h_id]
  exact ⟨⟨h_adj_low, h_adj_high, h_adj_abs⟩,
    ⟨h_eight_le, h_eight_phi2, by positivity, h_gersh⟩⟩

/--
**Theorem 2 (`YM306` Weyl-Entropy vs. Twist-Action Free-Energy Balance Locks the `[1/3, 1]` Fugacity Window):**
Proves that `0 <= S_twist - S_ent <= Real.log 3` locks `vortexFreeEnergyFugacity S_twist S_ent` in
`[1/3, 1]`, forcing the 729-sector 4D Pontryagin probability into `[5844/15625, 52/81]` and seed-box
purity defect `<= 625 / 4096`.
-/
theorem ym306_weyl_entropy_vortex_free_energy_balance_locks_boltzmann_fugacity_window
    (S_twist S_ent : ℝ)
    (h_nonneg : 0 ≤ S_twist - S_ent)
    (h_le_log3 : S_twist - S_ent ≤ Real.log 3) :
    let w := vortexFreeEnergyFugacity S_twist S_ent
    ((3 : ℝ) ^ 3 = 27 ∧
     (1 : ℝ) / 3 ≤ w ∧
     w ≤ 1) ∧
    ((5844 : ℝ) / 15625 ≤ (2 / 3 : ℝ) * (1 - (1 - 6 * (w ^ 2) / ((1 + 2 * w) ^ 2)) ^ 3) ∧
     (2 / 3 : ℝ) * (1 - (1 - 6 * (w ^ 2) / ((1 + 2 * w) ^ 2)) ^ 3) ≤ 52 / 81 ∧
     (1 - (3 / 2 : ℝ) * ((2 / 3 : ℝ) * (1 - (1 - 6 * (w ^ 2) / ((1 + 2 * w) ^ 2)) ^ 3))) ^ 4 ≤
      625 / 4096) := by
  intro w
  have h_pos3 : (0 : ℝ) < 3 := by norm_num
  have h_exp_neg_log3 : Real.exp (-Real.log 3) = (1 : ℝ) / 3 := by
    rw [Real.exp_neg, Real.exp_log h_pos3, one_div]
  have hw_low : (1 : ℝ) / 3 ≤ w := by
    change (1 : ℝ) / 3 ≤ Real.exp (-(S_twist - S_ent))
    rw [← h_exp_neg_log3]
    apply Real.exp_le_exp.mpr
    linarith
  have hw_high : w ≤ 1 := by
    change Real.exp (-(S_twist - S_ent)) ≤ 1
    rw [← Real.exp_zero]
    apply Real.exp_le_exp.mpr
    linarith
  have h_cond2 :=
    ym303_condition2_boltzmann_weighted_729_pontryagin_fugacity_window w hw_low hw_high
  dsimp [pontryagin729PiercingProb] at h_cond2
  refine ⟨⟨by norm_num, hw_low, hw_high⟩, ?_⟩
  exact ⟨h_cond2.2.2.1.2.1, h_cond2.2.2.1.2.2.1, h_cond2.2.2.2.1⟩

/--
**Theorem 3 (`YM306` Collar-Damped Geometric Casimir Tail Discharges Condition 3 for All Mode Cutoffs):**
Proves that for any geometric Casimir weight decay `W m = W_0 * q^m` (`W_0 > 0, 0 <= q < 1`), the
partial sum over any `M_modes : ℕ` is bounded by `W_0 / (1 - q)`, discharging `YM303` Theorem 3
for all mode cutoffs.
-/
theorem ym306_collar_damped_geometric_casimir_tail_discharges_condition3_for_all_modes
    (W_0 q m_0 : ℝ) (M_modes : ℕ) (c E : ℕ → ℝ)
    (hW0_pos : 0 < W_0)
    (hq_nonneg : 0 ≤ q) (hq_lt1 : q < 1)
    (hm0_pos : 0 < m_0)
    (hE_nonneg : ∀ m ∈ Finset.range M_modes, 0 ≤ E m)
    (hc_bound : ∀ m ∈ Finset.range M_modes, |c m| ≤ (W_0 * (q ^ m)) * (E m + m_0) ^ 2) :
    ((Finset.range M_modes).sum (fun m => W_0 * (q ^ m)) ≤ geometricCasimirUVCeiling W_0 q ∧
     0 < geometricCasimirUVCeiling W_0 q) ∧
    (|(Finset.range M_modes).sum (fun m => c m / ((E m + m_0) ^ 2))| ≤
      geometricCasimirUVCeiling W_0 q) := by
  have h_one_sub_pos : 0 < 1 - q := by linarith
  have h_ind : ∀ M : ℕ, (1 - q) * (Finset.range M).sum (fun m => q ^ m) = 1 - q ^ M := by
    intro M
    induction' M with k ih
    · simp
    · rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
      ring
  have h_pow_nonneg : 0 ≤ q ^ M_modes := pow_nonneg hq_nonneg M_modes
  have h_le1 : (1 - q) * (Finset.range M_modes).sum (fun m => q ^ m) ≤ 1 := by
    rw [h_ind M_modes]
    linarith
  have h_sum_q : (Finset.range M_modes).sum (fun m => q ^ m) ≤ 1 / (1 - q) := by
    rw [le_div_iff₀ h_one_sub_pos, mul_comm]
    exact h_le1
  have h_mul_W0 := mul_le_mul_of_nonneg_left h_sum_q (le_of_lt hW0_pos)
  rw [Finset.mul_sum] at h_mul_W0
  have h_ceil_eq : W_0 * (1 / (1 - q)) = geometricCasimirUVCeiling W_0 q := by
    dsimp [geometricCasimirUVCeiling]
    ring
  have hW_sum : (Finset.range M_modes).sum (fun m => W_0 * (q ^ m)) ≤ geometricCasimirUVCeiling W_0 q :=
    le_trans h_mul_W0 (le_of_eq h_ceil_eq)
  have h_ceil_pos : 0 < geometricCasimirUVCeiling W_0 q := by
    dsimp [geometricCasimirUVCeiling]
    exact div_pos hW0_pos h_one_sub_pos
  have h303_c3 := ym303_condition3_casimir_harmonic_smearing_uv_form_factor_bound
    M_modes c (fun m => W_0 * (q ^ m)) E m_0 (geometricCasimirUVCeiling W_0 q) 1
    hm0_pos zero_lt_one hE_nonneg hc_bound hW_sum
    0 0 0 (le_refl 0) (le_of_lt h_ceil_pos)
    (by rw [abs_zero]; positivity) (by rw [abs_zero]; positivity)
  exact ⟨⟨hW_sum, h_ceil_pos⟩, h303_c3.1⟩

#print axioms ym306_vortex_basin_adjoint_ribbon_bound_and_8_neighbor_gershgorin_cancellation
#print axioms ym306_weyl_entropy_vortex_free_energy_balance_locks_boltzmann_fugacity_window
#print axioms ym306_collar_damped_geometric_casimir_tail_discharges_condition3_for_all_modes

end YangMillsBlueprint.Certificates

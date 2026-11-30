/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM310_Minimal4DCollarVortexLockAndFiveShellPolymerRGLandingCert

/-!
# YM311: Centered 5-Shell Polymer-Remainder `(1/2) ln 3` Tolerance, Minimal 4D Collar
# Midpoint Calibration, and Master Synthesis of `YM301`–`YM310`

Centers the 5-shell 1-loop asymptotic-freedom descent at the midpoint `(7 / 2) * ln 3` of the
`[3 ln 3, 4 ln 3]` Weyl vortex free-energy window and reduces Conditions 1, 2, and 3 to a single
cumulative 5-shell polymer remainder tolerance `|c_sheet * R_tot * Theta^2| <= (1 / 2) * ln 3`:

1. `ym311_centered_five_shell_polymer_remainder_half_log3_tolerance`:
   Proves that under midpoint centering `(c_sheet * (beta_0 - 5 * delta_beta_1loop)) * Theta^2 = (7/2) * ln 3`,
   any `R_tot` satisfying `|c_sheet * R_tot * Theta^2| <= (1/2) * ln 3` keeps the perturbed
   `N0`-invariant seed-box action in `[3 ln 3, 4 ln 3]`, locking `w(N0) ∈ [1/3, 1]`,
   `p(N0) ∈ [5844 / 15625, 52 / 81]`, `u_0 <= 625 / 4096`, and `8 * |chi_8| <= 80 / 81` for all
   `N0 >= 1`—while certifying the zero-trust supercritical guard (`> (1/2) * ln 3 ==> > ln 3`).

2. `ym311_minimal_4d_collar_energy_anchors_midpoint_vortex_stiffness`:
   Calibrates the minimal 4th-dimensional collar equilibrium `E_min = (5/4) * sigma_3d * tau_min`
   (`YM304` Thm 2) to the midpoint `(gamma_collar * E_min) * Theta^2 = (7/2) * ln 3` and proves that
   any collar-damped polymer perturbation `|delta_poly * Theta^2| <= (1/2) * ln 3` locks the
   continuum vortex action in `[3 ln 3, 4 ln 3]` for all `N0 >= 1`.

3. `ym311_milestone_three_hundred_eleven_master_single_remainder_gate5_synthesis`:
   Unites `T^4_2` homology (`45` Bianchi cubes, `6` 2-tori, `729` sectors, `3^96 = 3^90 * 3^6`),
   Hopf 3D sphere projection (`X1^2 + X2^2 + X3^2 = 1`), minimal 4D collar equilibrium, Conditions 1–3,
   and both branching-tree ceilings (`<= phi` and `<= 81`) under the single `(1/2) * ln 3` tolerance.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`. Proving from
first principles on the untruncated 4D `SU(3)` continuum Wilson-Haar path integral that the
cumulative 5-shell non-Gaussian polymer remainder satisfies `|c_sheet * R_tot * Theta^2| <= (1/2) * ln 3`
uniformly as `(a -> 0, L -> ∞)` remains STRICTLY OPEN.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/-- Perturbed 5-shell seed-box coupling `(beta_0 - 5 * delta_beta_1loop) + R_tot`. -/
noncomputable def fiveShellPerturbedCoupling (beta_0 delta_beta_1loop R_tot : ℝ) : ℝ :=
  (beta_0 - 5 * delta_beta_1loop) + R_tot

/--
**Theorem 1 (`YM311` Centered 5-Shell Polymer-Remainder `(1/2) ln 3` Tolerance & Supercritical Guard):**
When the 1-loop seed-box action sits at `(7 / 2) * Real.log 3`, any remainder satisfying
`|c_sheet * R_tot * Theta^2| <= (1/2) * ln 3` preserves all Condition 1–2 window bounds for all
`N0 >= 1`, whereas any supercritical remainder `> (1/2) * ln 3` breaks the `ln 3` free-energy ceiling.
-/
theorem ym311_centered_five_shell_polymer_remainder_half_log3_tolerance
    (beta_0 delta_beta_1loop R_tot R_super c_sheet Theta : ℝ) (N0 : ℕ)
    (hN0 : 1 ≤ N0)
    (h_mid : (c_sheet * (beta_0 - 5 * delta_beta_1loop)) * (Theta ^ 2) = (7 / 2 : ℝ) * Real.log 3)
    (h_rem_tol : |c_sheet * R_tot * (Theta ^ 2)| ≤ (1 / 2 : ℝ) * Real.log 3)
    (h_rem_super : (1 / 2 : ℝ) * Real.log 3 < c_sheet * R_super * (Theta ^ 2)) :
    let beta_5 := fiveShellPerturbedCoupling beta_0 delta_beta_1loop R_tot
    let S_twist_N0 := continuumVortexSheetTwistAction (c_sheet * beta_5) Theta N0
    let w_N0 := vortexFreeEnergyFugacity S_twist_N0 (3 * Real.log 3)
    let p_N0 := (2 / 3 : ℝ) * (1 - (1 - 6 * (w_N0 ^ 2) / ((1 + 2 * w_N0) ^ 2)) ^ 3)
    (3 * Real.log 3 ≤ (c_sheet * beta_5) * (Theta ^ 2) ∧
     (c_sheet * beta_5) * (Theta ^ 2) ≤ 4 * Real.log 3) ∧
    (0 ≤ S_twist_N0 - 3 * Real.log 3 ∧
     S_twist_N0 - 3 * Real.log 3 ≤ Real.log 3 ∧
     (1 : ℝ) / 3 ≤ w_N0 ∧
     w_N0 ≤ 1 ∧
     (5844 : ℝ) / 15625 ≤ p_N0 ∧
     p_N0 ≤ 52 / 81 ∧
     (pontryaginMeanFundamentalChar p_N0) ^ 4 ≤ 625 / 4096 ∧
     8 * |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_N0)| ≤ 80 / 81) ∧
    (Real.log 3 <
      (c_sheet * fiveShellPerturbedCoupling beta_0 delta_beta_1loop R_super) * (Theta ^ 2) -
        3 * Real.log 3) := by
  intro beta_5 S_twist_N0 w_N0 p_N0
  have h_abs := abs_le.mp h_rem_tol
  have h_expand :
      (c_sheet * beta_5) * (Theta ^ 2) =
        (c_sheet * (beta_0 - 5 * delta_beta_1loop)) * (Theta ^ 2) +
          c_sheet * R_tot * (Theta ^ 2) := by
    dsimp [beta_5, fiveShellPerturbedCoupling]
    ring
  have h_act_low : 3 * Real.log 3 ≤ (c_sheet * beta_5) * (Theta ^ 2) := by
    linarith [h_expand, h_mid, h_abs.1]
  have h_act_high : (c_sheet * beta_5) * (Theta ^ 2) ≤ 4 * Real.log 3 := by
    linarith [h_expand, h_mid, h_abs.2]
  have h308_3 :=
    ym308_continuum_n0_invariant_vortex_free_energy_window_ln27_to_ln81
      (c_sheet * beta_5) Theta N0 hN0 h_act_low h_act_high
  have h_expand_super :
      (c_sheet * fiveShellPerturbedCoupling beta_0 delta_beta_1loop R_super) * (Theta ^ 2) =
        (c_sheet * (beta_0 - 5 * delta_beta_1loop)) * (Theta ^ 2) +
          c_sheet * R_super * (Theta ^ 2) := by
    dsimp [fiveShellPerturbedCoupling]
    ring
  have h_super_break :
      Real.log 3 <
        (c_sheet * fiveShellPerturbedCoupling beta_0 delta_beta_1loop R_super) * (Theta ^ 2) -
          3 * Real.log 3 := by
    linarith [h_expand_super, h_mid, h_rem_super]
  refine ⟨⟨h_act_low, h_act_high⟩,
    ⟨h308_3.1.2.1, h308_3.1.2.2, h308_3.2.1, h308_3.2.2.1, h308_3.2.2.2.1,
     h308_3.2.2.2.2.1, h308_3.2.2.2.2.2.1, h308_3.2.2.2.2.2.2⟩,
    h_super_break⟩

/--
**Theorem 2 (`YM311` Minimal 4th-Dimensional Collar Energy Anchors Midpoint Vortex Stiffness):**
Calibrates `gamma_collar * sigma_3d * tau_min * Theta^2 = (14 / 5) * ln 3` so that
`(gamma_collar * E_min) * Theta^2 = (7 / 2) * ln 3`, proving any `|delta_poly * Theta^2| <= (1/2) * ln 3`
locks the `N0`-invariant continuum vortex action inside `[3 ln 3, 4 ln 3]` for all `N0 >= 1`.
-/
theorem ym311_minimal_4d_collar_energy_anchors_midpoint_vortex_stiffness
    (A_uv sigma_3d tau_min tau gamma_collar delta_poly Theta : ℝ) (N0 : ℕ)
    (hA_pos : 0 < A_uv) (h_sigma_pos : 0 < sigma_3d)
    (htau_min_pos : 0 < tau_min) (htau_pos : 0 < tau)
    (h_eq : 4 * A_uv = sigma_3d * (tau_min ^ 5))
    (hN0 : 1 ≤ N0)
    (h_calib : gamma_collar * sigma_3d * tau_min * (Theta ^ 2) = (14 / 5 : ℝ) * Real.log 3)
    (h_poly_tol : |delta_poly * (Theta ^ 2)| ≤ (1 / 2 : ℝ) * Real.log 3) :
    let E_min := fourthDimensionStressEnergy A_uv sigma_3d tau_min
    let kappa_v := gamma_collar * E_min + delta_poly
    let S_twist_N0 := continuumVortexSheetTwistAction kappa_v Theta N0
    (E_min = (5 / 4 : ℝ) * sigma_3d * tau_min ∧
     E_min ≤ fourthDimensionStressEnergy A_uv sigma_3d tau ∧
     (gamma_collar * E_min) * (Theta ^ 2) = (7 / 2 : ℝ) * Real.log 3) ∧
    (3 * Real.log 3 ≤ kappa_v * (Theta ^ 2) ∧
     kappa_v * (Theta ^ 2) ≤ 4 * Real.log 3 ∧
     0 ≤ S_twist_N0 - 3 * Real.log 3 ∧
     S_twist_N0 - 3 * Real.log 3 ≤ Real.log 3) := by
  intro E_min kappa_v S_twist_N0
  have h_collar :=
    ym304_minimal_4th_dimension_collar_variational_equilibrium
      A_uv sigma_3d tau_min tau tau hA_pos h_sigma_pos htau_min_pos htau_pos h_eq htau_pos (le_refl tau)
  have hE_eval : E_min = (5 / 4 : ℝ) * sigma_3d * tau_min := h_collar.1.1
  have h_mid_eval : (gamma_collar * E_min) * (Theta ^ 2) = (7 / 2 : ℝ) * Real.log 3 := by
    calc
      (gamma_collar * E_min) * (Theta ^ 2)
          = (5 / 4 : ℝ) * (gamma_collar * sigma_3d * tau_min * (Theta ^ 2)) := by
            rw [hE_eval]; ring
      _ = (7 / 2 : ℝ) * Real.log 3 := by
            rw [h_calib]; ring
  have h_abs := abs_le.mp h_poly_tol
  have h_kv_expand :
      kappa_v * (Theta ^ 2) = (gamma_collar * E_min) * (Theta ^ 2) + delta_poly * (Theta ^ 2) := by
    dsimp [kappa_v]; ring
  have h_low : 3 * Real.log 3 ≤ kappa_v * (Theta ^ 2) := by
    linarith [h_kv_expand, h_mid_eval, h_abs.1]
  have h_high : kappa_v * (Theta ^ 2) ≤ 4 * Real.log 3 := by
    linarith [h_kv_expand, h_mid_eval, h_abs.2]
  have h308_3 :=
    ym308_continuum_n0_invariant_vortex_free_energy_window_ln27_to_ln81
      kappa_v Theta N0 hN0 h_low h_high
  exact ⟨⟨hE_eval, h_collar.2.1, h_mid_eval⟩,
    ⟨h_low, h_high, h308_3.1.2.1, h308_3.1.2.2⟩⟩

/--
**Theorem 3 (`YM311` Master Synthesis Under Single `(1/2) ln 3` Polymer-Remainder Tolerance):**
Unites `T^4_2` homology, Hopf 3D sphere projection, minimal 4D collar equilibrium, Condition 2,
Condition 1's `80/81` contraction and dual branching-tree ceilings (`<= phi` and `<= 81`), and
Condition 3's `M_modes`-uniform geometric Casimir ceiling under `|c_sheet * R_tot * Theta^2| <= (1/2) * ln 3`.
-/
theorem ym311_milestone_three_hundred_eleven_master_single_remainder_gate5_synthesis
    (A_uv sigma_3d tau_min tau beta_0 delta_beta_1loop R_tot c_sheet Theta
     phi rho_int A_nbr W_0 q m_0 x1 x2 x3 x4 : ℝ)
    (N0 D M_modes : ℕ) (c E : ℕ → ℝ)
    (hA_pos : 0 < A_uv) (h_sigma_pos : 0 < sigma_3d)
    (htau_min_pos : 0 < tau_min) (htau_pos : 0 < tau)
    (h_eq : 4 * A_uv = sigma_3d * (tau_min ^ 5))
    (hN0 : 1 ≤ N0)
    (h_mid : (c_sheet * (beta_0 - 5 * delta_beta_1loop)) * (Theta ^ 2) = (7 / 2 : ℝ) * Real.log 3)
    (h_rem_tol : |c_sheet * R_tot * (Theta ^ 2)| ≤ (1 / 2 : ℝ) * Real.log 3)
    (h_phi_pos : 0 < phi) (h_golden : phi ^ 2 = phi + 1)
    (h_rho_pos : 0 < rho_int)
    (h_Anbr_unit :
      let beta_5 := fiveShellPerturbedCoupling beta_0 delta_beta_1loop R_tot
      let S_twist_N0 := continuumVortexSheetTwistAction (c_sheet * beta_5) Theta N0
      let w_N0 := vortexFreeEnergyFugacity S_twist_N0 (3 * Real.log 3)
      let p_N0 := (2 / 3 : ℝ) * (1 - (1 - 6 * (w_N0 ^ 2) / ((1 + 2 * w_N0) ^ 2)) ^ 3)
      |A_nbr| ≤ |su3AdjointRibbonCharacter (pontryaginMeanFundamentalChar p_N0)| * rho_int)
    (hW0_pos : 0 < W_0) (hq_nonneg : 0 ≤ q) (hq_lt1 : q < 1) (hm0_pos : 0 < m_0)
    (hE_nonneg : ∀ m ∈ Finset.range M_modes, 0 ≤ E m)
    (hc_bound : ∀ m ∈ Finset.range M_modes, |c m| ≤ (W_0 * (q ^ m)) * (E m + m_0) ^ 2)
    (h_s3 : (x1 ^ 2 + x2 ^ 2) + (x3 ^ 2 + x4 ^ 2) = 1) :
    let beta_5 := fiveShellPerturbedCoupling beta_0 delta_beta_1loop R_tot
    let S_twist_N0 := continuumVortexSheetTwistAction (c_sheet * beta_5) Theta N0
    let w_N0 := vortexFreeEnergyFugacity S_twist_N0 (3 * Real.log 3)
    let p_N0 := (2 / 3 : ℝ) * (1 - (1 - 6 * (w_N0 ^ 2) / ((1 + 2 * w_N0) ^ 2)) ^ 3)
    ((64 : ℕ) - 19 = 45 ∧
     (96 : ℕ) - 45 - 45 = 6 ∧
     (3 : ℕ) ^ 96 = (3 : ℕ) ^ 90 * (3 : ℕ) ^ 6 ∧
     (3 : ℕ) ^ 6 = 729 ∧
     hopfProjX1 x1 x2 x3 x4 ^ 2 + hopfProjX2 x1 x2 x3 x4 ^ 2 + hopfProjX3 x1 x2 x3 x4 ^ 2 = 1 ∧
     fourthDimensionStressEnergy A_uv sigma_3d tau_min = (5 / 4 : ℝ) * sigma_3d * tau_min ∧
     fourthDimensionStressEnergy A_uv sigma_3d tau_min ≤
      fourthDimensionStressEnergy A_uv sigma_3d tau) ∧
    ((1 : ℝ) / 3 ≤ w_N0 ∧
     w_N0 ≤ 1 ∧
     (5844 : ℝ) / 15625 ≤ p_N0 ∧
     p_N0 ≤ 52 / 81 ∧
     (pontryaginMeanFundamentalChar p_N0) ^ 4 ≤ 625 / 4096) ∧
    (8 * |A_nbr| ≤ (80 / 81 : ℝ) * rho_int ∧
     0 < (1 / 81 : ℝ) * rho_int ∧
     (1 / 81 : ℝ) * rho_int ≤ rho_int - 8 * |A_nbr| ∧
     (Finset.range D).sum (fun k => (8 * ((10 / 81 : ℝ) * (1 / (phi ^ 2)))) ^ k) ≤ phi ∧
     (Finset.range D).sum (fun k => (8 * (10 / 81 : ℝ)) ^ k) ≤ 81) ∧
    (|(Finset.range M_modes).sum (fun m => c m / ((E m + m_0) ^ 2))| ≤
      geometricCasimirUVCeiling W_0 q) := by
  intro beta_5 S_twist_N0 w_N0 p_N0
  have h304_1 := ym304_infinite_3d_slice_grassmannian_stress_cancellation_and_minimal_4d_mode x1 x2 x3 x4 h_s3
  have h305_1 := ym305_two_sided_plaquette_edge_gluing_to_4d_clifford_donut 0 0 1
  have h_collar :=
    ym304_minimal_4th_dimension_collar_variational_equilibrium
      A_uv sigma_3d tau_min tau tau hA_pos h_sigma_pos htau_min_pos htau_pos h_eq htau_pos (le_refl tau)
  have h_abs := abs_le.mp h_rem_tol
  have h_expand :
      (c_sheet * beta_5) * (Theta ^ 2) =
        (c_sheet * (beta_0 - 5 * delta_beta_1loop)) * (Theta ^ 2) +
          c_sheet * R_tot * (Theta ^ 2) := by
    dsimp [beta_5, fiveShellPerturbedCoupling]
    ring
  have h_act_low : 3 * Real.log 3 ≤ (c_sheet * beta_5) * (Theta ^ 2) := by
    linarith [h_expand, h_mid, h_abs.1]
  have h_act_high : (c_sheet * beta_5) * (Theta ^ 2) ≤ 4 * Real.log 3 := by
    linarith [h_expand, h_mid, h_abs.2]
  have h308_3 :=
    ym308_continuum_n0_invariant_vortex_free_energy_window_ln27_to_ln81
      (c_sheet * beta_5) Theta N0 hN0 h_act_low h_act_high
  have hpw_low : (5844 : ℝ) / 15625 ≤ p_N0 := h308_3.2.2.2.1
  have hpw_high : p_N0 ≤ 52 / 81 := h308_3.2.2.2.2.1
  have hu0_le : (pontryaginMeanFundamentalChar p_N0) ^ 4 ≤ 625 / 4096 := h308_3.2.2.2.2.2.1
  have h308_1 :=
    ym308_strict_10_over_81_adjoint_bound_and_80_over_81_unit_exchange_coercivity
      p_N0 rho_int A_nbr hpw_low hpw_high h_rho_pos h_Anbr_unit
  have h308_2 :=
    ym308_exponential_8_pow_D_branching_collapse_to_phi_and_3_pow_90_state_reduction
      phi D h_phi_pos h_golden
  have h_tree_phi :
      (Finset.range D).sum (fun k => (8 * ((10 / 81 : ℝ) * (1 / (phi ^ 2)))) ^ k) ≤ phi :=
    le_trans h308_2.2.1.2.1 h308_2.2.1.2.2
  have h310_1 := ym310_unit_exchange_81_tree_ceiling_without_fibonacci_damping D
  have h306_3 :=
    ym306_collar_damped_geometric_casimir_tail_discharges_condition3_for_all_modes
      W_0 q m_0 M_modes c E hW0_pos hq_nonneg hq_lt1 hm0_pos hE_nonneg hc_bound
  refine ⟨⟨h304_1.2.2.2.2, h305_1.2.2.2.2.2.2, h308_2.2.2.2.1, h308_2.2.2.2.2,
      h304_1.2.1.1, h_collar.1.1, h_collar.2.1⟩,
    ⟨h308_3.2.1, h308_3.2.2.1, hpw_low, hpw_high, hu0_le⟩,
    ⟨h308_1.2.2.1, h308_1.2.2.2.1, h308_1.2.2.2.2, h_tree_phi, h310_1.2.2.2⟩,
    h306_3.2⟩

#print axioms ym311_centered_five_shell_polymer_remainder_half_log3_tolerance
#print axioms ym311_minimal_4d_collar_energy_anchors_midpoint_vortex_stiffness
#print axioms ym311_milestone_three_hundred_eleven_master_single_remainder_gate5_synthesis

end YangMillsBlueprint.Certificates

/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM402_MultiscalePolchinskiBakryEmeryLogSobolevCompositionAndHerbstSubGaussianCert

set_option linter.style.longLine false

/-!
# YM403: Explicit 4D Wilson Area-Law String Tension (`\sigma_str(p_w, L_0) >= \ln(4096/625) / (4 * L_0^2) > 0`), Deconfined Toron Valley Contrast (`\sigma_str(0, L_0) = 0`), and Scale-Invariant Linear Confining Quark Potential `V_conf(R) = \sigma_str * R`

This certificate (promoted into Decalogue XI Part 1 from the archived Wilson area-law branch)
formalizes the physical Wilson area-law string tension and linear static quark-antiquark confining
potential across the 4D Pontryagin window (`Cao-Nissim-Sheffield` bridge):

1. `ym403_wilson_area_law_string_tension_floor_and_deconfined_toron_contrast`:
   Defines for piercing probability `p_w` and physical seed-box length `L_0`:
   - `wilsonAreaLawStringTension p_w L_0 = physicalHamiltonianMassGap ((pontryaginMeanFundamentalChar p_w) ^ 4) L_0 / (4 * L_0)`
   - `confiningLinearQuarkPotential p_w L_0 R_dist = wilsonAreaLawStringTension p_w L_0 * R_dist`.
   Proves for `L_0 > 0`, `R_dist > 0`, and `p_w ∈ [5844 / 15625, 52 / 81]`:
   - **Deconfined Toron Valley Vanishing (`p_w = 0`):**
     `wilsonAreaLawStringTension 0 L_0 = 0` and `confiningLinearQuarkPotential 0 L_0 R_dist = 0`
     (no string tension and no linear confinement in the untwisted toron valley!).
   - **Strictly Positive Area-Law String Tension & Linear Confining Potential Floor:**
     `0 < Real.log (4096 / 625) / (4 * (L_0 ^ 2)) <= wilsonAreaLawStringTension p_w L_0` and
     `0 < (Real.log (4096 / 625) / (4 * (L_0 ^ 2))) * R_dist <= confiningLinearQuarkPotential p_w L_0 R_dist`.

2. `ym403_dyadic_dimensional_transmutation_invariance_of_string_tension_and_potential`:
   Proves that under dyadic lattice refinement `a_K = a_0 / 2^K` with `N_K = 2^K * N0` cells per
   seed box (`L_phys_K = physicalSeedBoxLength N0 a_0 K = (N0 : ℝ) * a_0`), both the physical
   Wilson string tension `wilsonAreaLawStringTension p_w L_phys_K` and the linear quark confining
   potential `confiningLinearQuarkPotential p_w L_phys_K R_dist` are **strictly independent of the
   UV cutoff depth `K : ℕ`**!

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates.YM403

open Real Finset
open scoped BigOperators

/-- Physical 4D Wilson area-law string tension
    `\sigma_str(p_w, L_0) = m_gap(p_w, L_0) / (4 * L_0) = -ln(u_0) / (4 * L_0^2)`. -/
noncomputable def wilsonAreaLawStringTension (p_w L_0 : ℝ) : ℝ :=
  physicalHamiltonianMassGap ((pontryaginMeanFundamentalChar p_w) ^ 4) L_0 / (4 * L_0)

/-- Linear static quark-antiquark confining potential `V_conf(R) = \sigma_str(p_w, L_0) * R`. -/
noncomputable def confiningLinearQuarkPotential (p_w L_0 R_dist : ℝ) : ℝ :=
  wilsonAreaLawStringTension p_w L_0 * R_dist

/--
**Theorem 1 (`YM403` Wilson Area-Law String Tension Floor & Deconfined Toron Contrast):**
-/
theorem ym403_wilson_area_law_string_tension_floor_and_deconfined_toron_contrast
    (p_w L_0 R_dist : ℝ)
    (hp_low : (5844 : ℝ) / 15625 ≤ p_w)
    (hp_high : p_w ≤ 52 / 81)
    (hL0_pos : 0 < L_0)
    (hR_pos : 0 < R_dist) :
    let sigma_floor := Real.log (4096 / 625 : ℝ) / (4 * (L_0 ^ 2))
    -- (1) In the untwisted Toron Valley (p_w = 0), string tension and linear confining potential vanish
    (wilsonAreaLawStringTension 0 L_0 = 0 ∧
     confiningLinearQuarkPotential 0 L_0 R_dist = 0) ∧
    -- (2) Across the 4D Pontryagin window, string tension and linear confining potential are strictly positive
    (0 < sigma_floor ∧
     sigma_floor ≤ wilsonAreaLawStringTension p_w L_0 ∧
     0 < sigma_floor * R_dist ∧
     sigma_floor * R_dist ≤ confiningLinearQuarkPotential p_w L_0 R_dist) := by
  intro sigma_floor
  have h_toron_sigma : wilsonAreaLawStringTension 0 L_0 = 0 := by
    dsimp [wilsonAreaLawStringTension, physicalHamiltonianMassGap, pontryaginMeanFundamentalChar]
    simp
  have h_toron_pot : confiningLinearQuarkPotential 0 L_0 R_dist = 0 := by
    dsimp [confiningLinearQuarkPotential]
    rw [h_toron_sigma, zero_mul]
  have h321_2 :=
    ym321_os_transfer_matrix_spectral_contraction_and_real_time_mass_gap_floor
      p_w L_0 hp_low hp_high hL0_pos
  have h4L_pos : 0 < 4 * L_0 := by linarith [hL0_pos]
  have h4L2_pos : 0 < 4 * (L_0 ^ 2) := by positivity
  have h_log_pos : 0 < Real.log (4096 / 625 : ℝ) := Real.log_pos (by norm_num)
  have h_sf_pos : 0 < sigma_floor := div_pos h_log_pos h4L2_pos
  have h_sf_eq : (Real.log (4096 / 625 : ℝ) / L_0) / (4 * L_0) = sigma_floor := by
    dsimp [sigma_floor]
    rw [div_div]
    ring_nf
  have h_sigma_ge : sigma_floor ≤ wilsonAreaLawStringTension p_w L_0 := by
    dsimp [wilsonAreaLawStringTension]
    rw [← h_sf_eq]
    exact div_le_div_of_nonneg_right h321_2.2.2 (le_of_lt h4L_pos)
  have h_pot_pos : 0 < sigma_floor * R_dist := mul_pos h_sf_pos hR_pos
  have h_pot_ge : sigma_floor * R_dist ≤ confiningLinearQuarkPotential p_w L_0 R_dist :=
    mul_le_mul_of_nonneg_right h_sigma_ge (le_of_lt hR_pos)
  exact ⟨⟨h_toron_sigma, h_toron_pot⟩,
    ⟨h_sf_pos, h_sigma_ge, h_pot_pos, h_pot_ge⟩⟩

/--
**Theorem 2 (`YM403` Dyadic Dimensional Transmutation Scale Invariance of String Tension & Potential):**
-/
theorem ym403_dyadic_dimensional_transmutation_invariance_of_string_tension_and_potential
    (N0 K : ℕ) (p_w a_0 R_dist : ℝ)
    (hN0 : 1 ≤ N0)
    (ha0_pos : 0 < a_0)
    (hp_low : (5844 : ℝ) / 15625 ≤ p_w)
    (hp_high : p_w ≤ 52 / 81)
    (hR_pos : 0 < R_dist) :
    let L_phys_K := physicalSeedBoxLength N0 a_0 K
    let L_phys_0 := (N0 : ℝ) * a_0
    let sigma_floor := Real.log (4096 / 625 : ℝ) / (4 * (L_phys_0 ^ 2))
    (wilsonAreaLawStringTension p_w L_phys_K = wilsonAreaLawStringTension p_w L_phys_0 ∧
     confiningLinearQuarkPotential p_w L_phys_K R_dist =
      confiningLinearQuarkPotential p_w L_phys_0 R_dist) ∧
    (0 < sigma_floor ∧
     sigma_floor ≤ wilsonAreaLawStringTension p_w L_phys_K ∧
     sigma_floor * R_dist ≤ confiningLinearQuarkPotential p_w L_phys_K R_dist) := by
  intro L_phys_K L_phys_0 sigma_floor
  have h347_1 :=
    ym347_dyadic_block_length_invariance_and_physical_mass_gap_scale_cancellation
      N0 K a_0 p_w hN0 ha0_pos hp_low hp_high
  have hL_eq : L_phys_K = L_phys_0 := h347_1.1.1
  have hL0_pos : 0 < L_phys_0 := by
    have hK_pos : 0 < L_phys_K := h347_1.1.2
    linarith [hL_eq, hK_pos]
  have h_sig_eq :
      wilsonAreaLawStringTension p_w L_phys_K = wilsonAreaLawStringTension p_w L_phys_0 := by
    rw [hL_eq]
  have h_pot_eq :
      confiningLinearQuarkPotential p_w L_phys_K R_dist =
        confiningLinearQuarkPotential p_w L_phys_0 R_dist := by
    rw [hL_eq]
  have h403_1 :=
    ym403_wilson_area_law_string_tension_floor_and_deconfined_toron_contrast
      p_w L_phys_0 R_dist hp_low hp_high hL0_pos hR_pos
  refine ⟨⟨h_sig_eq, h_pot_eq⟩, ⟨h403_1.2.1, ?_, ?_⟩⟩
  · rw [h_sig_eq]; exact h403_1.2.2.1
  · rw [h_pot_eq]; exact h403_1.2.2.2.2

#print axioms ym403_wilson_area_law_string_tension_floor_and_deconfined_toron_contrast
#print axioms ym403_dyadic_dimensional_transmutation_invariance_of_string_tension_and_potential

end YangMillsBlueprint.Certificates.YM403

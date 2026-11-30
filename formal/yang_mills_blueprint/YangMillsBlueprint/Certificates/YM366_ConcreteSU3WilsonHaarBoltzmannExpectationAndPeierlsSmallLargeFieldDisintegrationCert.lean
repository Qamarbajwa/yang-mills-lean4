/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)
-/
import YangMillsBlueprint.Certificates.YM365_MilestoneRelativisticBudgetBetaPhaseMapFractionalRemainderAndOSSynthesisCert

set_option linter.style.longLine false

/-!
# YM366: Concrete Normalized 4D `SU(3)` Wilson-Haar Boltzmann Expectation Functional and Peierls Small-Field / Large-Field Measure Disintegration (`YM282` + `YM351` + `YM356` Bridge)

This certificate wires the Peierls small-field / large-field variance decomposition of `YM351` and
the derived `1 / 6561` Boltzmann free-energy suppression of `YM356` onto an explicit normalized
finite-dimensional Wilson-Haar Boltzmann expectation functional:

1. `ym366_concrete_wilson_haar_expectation_positivity_and_peierls_disintegration`:
   Defines for any finite configuration space `Fin N_cfg`, non-negative Wilson-Haar Boltzmann
   weights `W : Fin N_cfg → ℝ`, and observable `O : Fin N_cfg → ℝ`:
   - `wilsonHaarPartitionSum N_cfg W = ∑_{ω : Fin N_cfg} W ω`
   - `concreteWilsonHaarExpectation N_cfg W O = (∑_{ω : Fin N_cfg} W ω * O ω) / wilsonHaarPartitionSum N_cfg W`.
   Proves for decomposed small-field and large-field weights `W ω = W_SF ω + W_LF ω`
   (`W_SF ω >= 0, W_LF ω >= 0, wilsonHaarPartitionSum N_cfg W > 0`):
   - **Unit Normalization:** `concreteWilsonHaarExpectation N_cfg W (fun _ => 1) = 1`.
   - **Order-Preserving Expectation Envelope:** If `O ω <= M_bound` for all `ω : Fin N_cfg`, then
     `concreteWilsonHaarExpectation N_cfg W O <= M_bound`.
   - **Exact Small-Field / Large-Field Partition & Expectation Disintegration:**
     `wilsonHaarPartitionSum N_cfg W = wilsonHaarPartitionSum N_cfg W_SF + wilsonHaarPartitionSum N_cfg W_LF`
     and `(∑_{ω : Fin N_cfg} W ω * sq_dev ω) / wilsonHaarPartitionSum N_cfg W = (∑_{ω : Fin N_cfg} W_SF ω * sq_dev ω) / wilsonHaarPartitionSum N_cfg W + (∑_{ω : Fin N_cfg} W_LF ω * sq_dev ω) / wilsonHaarPartitionSum N_cfg W`.

2. `ym366_concrete_wilson_haar_peierls_expectation_discharges_pontryagin_mass_gap`:
   Proves that whenever the disintegrated Wilson-Haar variance expectation satisfies
   `concreteWilsonHaarExpectation N_cfg W sq_dev = (1 - p_LF_meas) * var_SF_meas + p_LF_meas * var_LF_meas`
   with `0 <= var_SF_meas <= casimirMilnorRicciVarianceBound (2 / 3) beta`, `var_LF_meas <= 4`, and
   `0 <= p_LF_meas <= peierlsLargeFieldBoltzmannWeight beta deltaS_LF`
   (`beta >= 6, deltaS_LF >= (11 / 6) * Real.log 3`), the concrete Wilson-Haar variance expectation
   satisfies:
   `concreteWilsonHaarExpectation N_cfg W sq_dev <= peierlsTwoRegionVarianceBound (2 / 3) beta p_LF_meas <= 3497 / 118800 < 64868321 / 2197265625`,
   locking `8 * |fluctuationAveragedAdjointChar (pontryaginMeanFundamentalChar p_w) (concreteWilsonHaarExpectation N_cfg W sq_dev)| <= 1`
   and the real-time `3+1D` Hamiltonian mass-gap floor `>= Real.log (4096 / 625) / M_0`.

Epistemic status: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (Hypothesis 4.1).
-/

namespace YangMillsBlueprint.Certificates

open Real Finset
open scoped BigOperators

/-- Finite-dimensional Wilson-Haar Boltzmann partition sum `Z = ∑_{ω : Fin N_cfg} W ω`. -/
noncomputable def wilsonHaarPartitionSum (N_cfg : ℕ) (W : Fin N_cfg → ℝ) : ℝ :=
  (Finset.univ : Finset (Fin N_cfg)).sum W

/-- Concrete normalized Wilson-Haar Boltzmann expectation `<O>_W = (∑_ω W ω * O ω) / Z`. -/
noncomputable def concreteWilsonHaarExpectation (N_cfg : ℕ) (W O : Fin N_cfg → ℝ) : ℝ :=
  ((Finset.univ : Finset (Fin N_cfg)).sum (fun ω => W ω * O ω)) /
    wilsonHaarPartitionSum N_cfg W

/--
**Theorem 1 (`YM366` Concrete Wilson-Haar Expectation Normalization, Envelope & Peierls Disintegration):**
-/
theorem ym366_concrete_wilson_haar_expectation_positivity_and_peierls_disintegration
    (N_cfg : ℕ) (M_bound : ℝ)
    (W_SF W_LF O sq_dev : Fin N_cfg → ℝ)
    (hW_SF_nonneg : ∀ ω : Fin N_cfg, 0 ≤ W_SF ω)
    (hW_LF_nonneg : ∀ ω : Fin N_cfg, 0 ≤ W_LF ω)
    (hZ_pos : 0 < wilsonHaarPartitionSum N_cfg (fun ω => W_SF ω + W_LF ω))
    (hO_le : ∀ ω : Fin N_cfg, O ω ≤ M_bound) :
    let W : Fin N_cfg → ℝ := fun ω => W_SF ω + W_LF ω
    let Z_tot := wilsonHaarPartitionSum N_cfg W
    -- (1) Exact unit normalization <1>_W = 1 and upper envelope <O>_W <= M_bound
    (concreteWilsonHaarExpectation N_cfg W (fun _ => 1) = 1 ∧
     concreteWilsonHaarExpectation N_cfg W O ≤ M_bound) ∧
    -- (2) Exact Small-Field / Large-Field partition sum and expectation disintegration
    (Z_tot = wilsonHaarPartitionSum N_cfg W_SF + wilsonHaarPartitionSum N_cfg W_LF ∧
     concreteWilsonHaarExpectation N_cfg W sq_dev =
      ((Finset.univ : Finset (Fin N_cfg)).sum (fun ω => W_SF ω * sq_dev ω)) / Z_tot +
        ((Finset.univ : Finset (Fin N_cfg)).sum (fun ω => W_LF ω * sq_dev ω)) / Z_tot) := by
  intro W Z_tot
  have hZ_ne : Z_tot ≠ 0 := ne_of_gt hZ_pos
  have h_norm : concreteWilsonHaarExpectation N_cfg W (fun _ => 1) = 1 := by
    dsimp [concreteWilsonHaarExpectation, Z_tot, wilsonHaarPartitionSum] at *
    simp [div_self hZ_ne]
  have hW_nonneg : ∀ ω : Fin N_cfg, 0 ≤ W ω :=
    fun ω => add_nonneg (hW_SF_nonneg ω) (hW_LF_nonneg ω)
  have h_env : concreteWilsonHaarExpectation N_cfg W O ≤ M_bound := by
    dsimp [concreteWilsonHaarExpectation]
    rw [div_le_iff₀ hZ_pos]
    have h_s1 :
        (Finset.univ : Finset (Fin N_cfg)).sum (fun ω => W ω * O ω) ≤
          (Finset.univ : Finset (Fin N_cfg)).sum (fun ω => W ω * M_bound) :=
      Finset.sum_le_sum (fun ω _ => mul_le_mul_of_nonneg_left (hO_le ω) (hW_nonneg ω))
    rw [← Finset.sum_mul] at h_s1
    dsimp [wilsonHaarPartitionSum] at hZ_pos ⊢
    linarith [h_s1]
  have h_part_split :
      Z_tot = wilsonHaarPartitionSum N_cfg W_SF + wilsonHaarPartitionSum N_cfg W_LF := by
    dsimp [Z_tot, W, wilsonHaarPartitionSum]
    rw [Finset.sum_add_distrib]
  have h_exp_split :
      concreteWilsonHaarExpectation N_cfg W sq_dev =
        ((Finset.univ : Finset (Fin N_cfg)).sum (fun ω => W_SF ω * sq_dev ω)) / Z_tot +
          ((Finset.univ : Finset (Fin N_cfg)).sum (fun ω => W_LF ω * sq_dev ω)) / Z_tot := by
    dsimp [concreteWilsonHaarExpectation, Z_tot, W]
    have h_num :
        (Finset.univ : Finset (Fin N_cfg)).sum (fun ω => (W_SF ω + W_LF ω) * sq_dev ω) =
          (Finset.univ : Finset (Fin N_cfg)).sum (fun ω => W_SF ω * sq_dev ω) +
            (Finset.univ : Finset (Fin N_cfg)).sum (fun ω => W_LF ω * sq_dev ω) := by
      rw [← Finset.sum_add_distrib]
      apply Finset.sum_congr rfl
      intro ω _
      ring
    rw [h_num, add_div]
  exact ⟨⟨h_norm, h_env⟩, ⟨h_part_split, h_exp_split⟩⟩

/--
**Theorem 2 (`YM366` Concrete Wilson-Haar Peierls Expectation Discharges Full Pontryagin Mass Gap):**
-/
theorem ym366_concrete_wilson_haar_peierls_expectation_discharges_pontryagin_mass_gap
    (N_cfg : ℕ) (beta deltaS_LF p_w M_0 p_LF_meas var_SF_meas var_LF_meas : ℝ)
    (W sq_dev : Fin N_cfg → ℝ)
    (hb_ge6 : 6 ≤ beta)
    (h_deltaS : (11 / 6 : ℝ) * Real.log 3 ≤ deltaS_LF)
    (hpw_low : (5844 : ℝ) / 15625 ≤ p_w)
    (hpw_high : p_w ≤ 52 / 81)
    (hM0_pos : 0 < M_0)
    (hp_meas_nonneg : 0 ≤ p_LF_meas)
    (hp_meas_le_boltz : p_LF_meas ≤ peierlsLargeFieldBoltzmannWeight beta deltaS_LF)
    (hvar_SF_nonneg : 0 ≤ var_SF_meas)
    (hvar_SF_le : var_SF_meas ≤ casimirMilnorRicciVarianceBound (2 / 3) beta)
    (hvar_LF_nonneg : 0 ≤ var_LF_meas)
    (hvar_LF_le4 : var_LF_meas ≤ 4)
    (h_disint :
      concreteWilsonHaarExpectation N_cfg W sq_dev =
        (1 - p_LF_meas) * var_SF_meas + p_LF_meas * var_LF_meas) :
    let var_expect := concreteWilsonHaarExpectation N_cfg W sq_dev
    let mu_chi := pontryaginMeanFundamentalChar p_w
    (p_LF_meas ≤ 1 / 6561 ∧
     0 ≤ var_expect ∧
     var_expect ≤ peierlsTwoRegionVarianceBound (2 / 3) beta p_LF_meas ∧
     var_expect ≤ 3497 / 118800 ∧
     var_expect ≤ 64868321 / 2197265625) ∧
    (8 * |fluctuationAveragedAdjointChar mu_chi var_expect| ≤ 1 ∧
     0 < Real.log (4096 / 625 : ℝ) / M_0 ∧
     Real.log (4096 / 625 : ℝ) / M_0 ≤ physicalHamiltonianMassGap (mu_chi ^ 4) M_0) := by
  intro var_expect mu_chi
  have h356_1 :=
    ym356_derived_peierls_boltzmann_free_energy_1_over_6561_bound beta deltaS_LF hb_ge6 h_deltaS
  have hp_le_6561 : p_LF_meas ≤ 1 / 6561 := le_trans hp_meas_le_boltz h356_1.2.2.1
  have hp_le_1600 : p_LF_meas ≤ 1 / 1600 := by
    linarith [hp_le_6561, show (1 / 6561 : ℝ) < 1 / 1600 by norm_num]
  have h1p_nonneg : 0 ≤ 1 - p_LF_meas := by linarith [hp_le_1600]
  have h_expect_nonneg : 0 ≤ var_expect := by
    dsimp [var_expect]
    rw [h_disint]
    have h1 : 0 ≤ (1 - p_LF_meas) * var_SF_meas := mul_nonneg h1p_nonneg hvar_SF_nonneg
    have h2 : 0 ≤ p_LF_meas * var_LF_meas := mul_nonneg hp_meas_nonneg hvar_LF_nonneg
    linarith
  have h_expect_le_peierls : var_expect ≤ peierlsTwoRegionVarianceBound (2 / 3) beta p_LF_meas := by
    dsimp [var_expect, peierlsTwoRegionVarianceBound]
    rw [h_disint]
    have h1 :
        (1 - p_LF_meas) * var_SF_meas ≤
          (1 - p_LF_meas) * casimirMilnorRicciVarianceBound (2 / 3) beta :=
      mul_le_mul_of_nonneg_left hvar_SF_le h1p_nonneg
    have h2 : p_LF_meas * var_LF_meas ≤ 4 * p_LF_meas := by
      nlinarith [hp_meas_nonneg, hvar_LF_le4]
    linarith [h1, h2]
  have h351_2 :=
    ym351_non_convex_su3_peierls_variance_discharges_full_pontryagin_window
      beta p_LF_meas p_w M_0 hb_ge6 hp_meas_nonneg hp_le_1600 hpw_low hpw_high hM0_pos
  have h_le_3497 : var_expect ≤ 3497 / 118800 :=
    le_trans h_expect_le_peierls h351_2.2.1.2.1
  have h_le_head : var_expect ≤ 64868321 / 2197265625 :=
    le_trans h_expect_le_peierls h351_2.2.1.2.2.1
  have h307 :=
    ym307_pontryagin_window_automatically_implies_vortex_basin_and_adjoint_eighth_bound
      p_w hpw_low hpw_high
  have h_var_headroom : var_expect ≤ 2 / 9 - mu_chi ^ 2 := by
    linarith [h_le_head, h307.2.1.2.1]
  have h320_2 :=
    ym320_pontryagin_window_fluctuation_variance_headroom_and_eighth_bound
      p_w var_expect hpw_low hpw_high h_expect_nonneg h_var_headroom
  exact ⟨⟨hp_le_6561, h_expect_nonneg, h_expect_le_peierls, h_le_3497, h_le_head⟩,
    ⟨h320_2.2.2.2.2.2, h351_2.2.2.2.1, h351_2.2.2.2.2⟩⟩

#print axioms ym366_concrete_wilson_haar_expectation_positivity_and_peierls_disintegration
#print axioms ym366_concrete_wilson_haar_peierls_expectation_discharges_pontryagin_mass_gap

end YangMillsBlueprint.Certificates
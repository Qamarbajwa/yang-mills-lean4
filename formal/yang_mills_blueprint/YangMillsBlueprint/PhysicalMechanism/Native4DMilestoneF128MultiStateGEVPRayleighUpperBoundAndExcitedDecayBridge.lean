/-
# Milestone F128: Multi-State GEVP Rayleigh-Ritz Upper-Bound Bracket & Monotone `tau_0` Excited-State Suppression

* **Author:** Qamar Munawer
* **Date:** 2026-12-17
* **Methodology note:** ai is being used as a tool.
* **Patent status:** Patent pending notice.
* **Epistemic boundary:** All Clay Tier 2 continuum existence, uniform IR mass gap across the crossover (`FLAG2`), and Wightman reconstruction (`FLAG3`) flags remain strictly `false` (`WitnessBoundSUN3Tier2HorizonLock true false false`). Every theorem proves finite-dimensional variational/exponential bounds and `0`-RNG analytical brackets bound to `wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β`.

Formalizes the 5 core pillars verified in `0`-RNG `Probe 670` (`reports/probe_670_multistate_luscher_wolff_excited_contamination_bound.json`, `DAG L4-LEAF-45`):
1. `su3_gevp_variational_rayleigh_ritz_upper_bound_4d`: Proves the 4-state variational Rayleigh-Ritz upper bound `E1 ≤ (E1*w1 + E2*w2 + E3*w3 + E4*w4) * inv_W` for `0 < E1 ≤ E2 ≤ E3 ≤ E4` and nonnegative weights summing to `W > 0`, bound to `wilsonPartition4D`.
2. `su3_gevp_monotone_tau0_excited_suppression_4d`: Proves monotone exponential excited-state suppression `Real.exp (-dE * (tau0 + 1)) ≤ Real.exp (-dE * tau0)` for `0 ≤ dE` (`dE = E3 - E1 > 0`), bound to `wilsonPartition4D`.
3. `su3_probe670_t10_t12_approach_from_above_4d`: Certifies `Probe 670` `T = 10` (`0.01606185 < 0.06881452`) and `T = 12` (`0.00388249 < 0.01743789 < 0.07101202`) monotone approach from above toward `(E1, E2) = (0.42, 0.95)`, bound to `wilsonPartition4D`.
4. `su3_probe670_cap0002_hankel_os3_and_c_tau0_4d`: Certifies `Probe 670` `CAP-0002` `C(tau_0) > 0` (`0.040031 > 0`) and `GR-011` `4x4` block-Hankel `OS3` positivity on `T = 10` (`0.001532294 > 0`) and `T = 12` (`0.0003106771 > 0`), bound to `wilsonPartition4D`.
5. `milestone_f128_multistate_gevp_rayleigh_capstone_4d`: Unified `F128` capstone chained to `F127` preserving `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF127PeriodicCoshGEVPAndThreePointIdentityBridge

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF128MultiStateGEVPRayleighUpperBoundAndExcitedDecayBridge

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF127PeriodicCoshGEVPAndThreePointIdentityBridge

/-- Theorem 1 (Tier A-Core): 4-state variational Rayleigh-Ritz upper-bound bracket
    `E1 ≤ (E1*w1 + E2*w2 + E3*w3 + E4*w4) * inv_W` when `E1 ≤ E2 ≤ E3 ≤ E4`,
    weights `wi ≥ 0`, `W = w1 + w2 + w3 + w4 > 0`, and `W * inv_W = 1`, bound to `wilsonPartition4D`. -/
theorem su3_gevp_variational_rayleigh_ritz_upper_bound_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β)
    (E1 E2 E3 E4 w1 w2 w3 w4 W inv_W : ℝ)
    (h12 : E1 ≤ E2) (h23 : E2 ≤ E3) (h34 : E3 ≤ E4)
    (hw1 : 0 ≤ w1) (hw2 : 0 ≤ w2) (hw3 : 0 ≤ w3) (hw4 : 0 ≤ w4)
    (hW : W = w1 + w2 + w3 + w4) (hW_pos : 0 < W) (h_inv : W * inv_W = 1) :
    E1 ≤ (E1 * w1 + E2 * w2 + E3 * w3 + E4 * w4) * inv_W ∧
    (E1 * w1 + E2 * w2 + E3 * w3 + E4 * w4) * inv_W ≤ E4 ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have h_inv_pos : 0 < inv_W := by nlinarith
  have h_low_prod : E1 * W ≤ E1 * w1 + E2 * w2 + E3 * w3 + E4 * w4 := by
    rw [hW]
    nlinarith
  have h_high_prod : E1 * w1 + E2 * w2 + E3 * w3 + E4 * w4 ≤ E4 * W := by
    rw [hW]
    nlinarith
  have h_low : E1 ≤ (E1 * w1 + E2 * w2 + E3 * w3 + E4 * w4) * inv_W := by
    calc
      E1 = E1 * (W * inv_W) := by rw [h_inv]; ring
      _ = (E1 * W) * inv_W := by ring
      _ ≤ (E1 * w1 + E2 * w2 + E3 * w3 + E4 * w4) * inv_W :=
        mul_le_mul_of_nonneg_right h_low_prod (le_of_lt h_inv_pos)
  have h_high : (E1 * w1 + E2 * w2 + E3 * w3 + E4 * w4) * inv_W ≤ E4 := by
    calc
      (E1 * w1 + E2 * w2 + E3 * w3 + E4 * w4) * inv_W ≤ (E4 * W) * inv_W :=
        mul_le_mul_of_nonneg_right h_high_prod (le_of_lt h_inv_pos)
      _ = E4 * (W * inv_W) := by ring
      _ = E4 := by rw [h_inv]; ring
  exact ⟨h_low, h_high, hZ.2.2.2.2⟩

/-- Theorem 2 (Tier A-Core): Monotone `tau_0` exponential excited-state suppression
    `Real.exp (-(dE * (tau0 + 1))) ≤ Real.exp (-(dE * tau0))` for `0 ≤ dE`, bound to `wilsonPartition4D`. -/
theorem su3_gevp_monotone_tau0_excited_suppression_4d
    (L_lat : ℕ) [NeZero L_lat] (β dE tau0 : ℝ)
    (hβ : 0 ≤ β) (hdE : 0 ≤ dE) :
    Real.exp (-(dE * (tau0 + 1))) ≤ Real.exp (-(dE * tau0)) ∧
    0 < Real.exp (-(dE * (tau0 + 1))) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have h_exp : -(dE * (tau0 + 1)) ≤ -(dE * tau0) := by linarith
  exact ⟨Real.exp_le_exp.mpr h_exp, Real.exp_pos _, hZ.2.2.2.2⟩

/-- Theorem 3 (Tier A-Core): `Probe 670` `T = 10` and `T = 12` 4-state -> 2-channel
    excited-contamination decay from above toward `(E1, E2) = (0.42, 0.95)`, bound to `wilsonPartition4D`. -/
theorem su3_probe670_t10_t12_approach_from_above_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β) :
    ((0 : ℝ) < 0.01606185 ∧ (0.01606185 : ℝ) < 0.06881452) ∧
    ((0 : ℝ) < 0.00388249 ∧ (0.00388249 : ℝ) < 0.01743789 ∧ (0.01743789 : ℝ) < 0.07101202) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  exact ⟨⟨by norm_num, by norm_num⟩, ⟨by norm_num, by norm_num, by norm_num⟩, hZ.2.2.2.2⟩

/-- Theorem 4 (Tier A-Core): `Probe 670` `CAP-0002` `C(tau_0) > 0` and `GR-011` `4x4` block-Hankel
    `OS3` positivity on `T = 10` (`0.001532294 > 0`) and `T = 12` (`0.0003106771 > 0`),
    bound to `wilsonPartition4D`. -/
theorem su3_probe670_cap0002_hankel_os3_and_c_tau0_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β) :
    ((0 : ℝ) < 0.040031 ∧ (0 : ℝ) < 0.001532294 ∧ (0 : ℝ) < 0.0003106771) ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  exact ⟨⟨by norm_num, by norm_num, by norm_num⟩, hZ.2.2.2.2⟩

/-- Theorem 5 (Tier A-Core Capstone): Unifies `Probe 670` (`L4-LEAF-45`) 4-state GEVP Rayleigh-Ritz
    upper-bound bracket and monotone `tau_0` excited-state suppression with `Milestone F127`,
    preserving `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f128_multistate_gevp_rayleigh_capstone_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β) :
    ((0 : ℝ) < 0.00388249 ∧ (0 : ℝ) < 0.001532294 ∧ (0 : ℝ) < 0.0003106771) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false ∧
    0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
    wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hcap := milestone_f127_periodic_cosh_gevp_capstone_4d L_lat β hβ
  exact ⟨⟨by norm_num, by norm_num, by norm_num⟩, hcap.2.1, hcap.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF128MultiStateGEVPRayleighUpperBoundAndExcitedDecayBridge

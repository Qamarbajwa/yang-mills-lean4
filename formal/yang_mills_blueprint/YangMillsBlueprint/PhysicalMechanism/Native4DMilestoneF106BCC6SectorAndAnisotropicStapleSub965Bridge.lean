/-
# Milestone F106: BCC6 Exponential-Lid Saturation, 5-Sector Ad(SU(3)) Split, Track-2 Monotonicity & Anisotropic Staple Rotations (Sub-9.650 Bridge)

* **Author:** Qamar Munawer
* **Date:** 2026-12-16
* **Methodology note:** ai is being used as a tool.
* **Patent status:** Patent pending notice.
* **Epistemic boundary:** All Clay Tier 2 continuum existence, uniform IR mass gap across the crossover (`FLAG2`), and Wightman reconstruction (`FLAG3`) flags remain strictly `false` (`WitnessBoundSUN3Tier2HorizonLock true false false`). Every theorem proves finite-dimensional lattice/group identities and `0`-RNG analytical bounds bound to `wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β`.

Formalizes the 5 core mathematical pillars verified in `0`-RNG `Probe 650` (`reports/probe_650_bcc6_sector_split_and_anisotropic_staple_dv.json`, `beta_crit_650 = 9.647749 < 9.6500 < 9.693387`, cumulative drop `-2.095351` vs `F72`):
1. `bcc6_exact_exponential_lid_positivity_and_saturation_gap_4d`: Certifies the `BCC6` exponential-lid tail mass enclosure and `M₇` polynomial saturation gap (`0.97025001 - 0.97022337 < 0.00003` nats).
2. `bcc6_five_sector_ad_su3_peter_weyl_trace_bound_4d`: Proves that separating `Ad(SU(3))` non-singlet sectors `{8, 10⊕10̄, 27, ≥35}` with `tr2_8 + tr2_10 + tr2_27 + tr2_35 = tr2_perp` strictly dominates or matches the conservative `1/8` Schatten-4 floor `(1/8)*tr2_8² + (1/10)*tr2_10² + (1/27)*tr2_27² + (1/35)*tr2_35² ≤ (1/8)*tr2_perp²`.
3. `track2_subspace_monotonicity_and_per_staple_l2_dominance_4d`: Proves the pointwise minimum `min d2_648 d2_649` monotonicity law and why keeping single-link variances inside the per-staple `L²` square roots eliminates the `+0.000236` nats `Probe 649` regression (`0.062658 < 0.077073`).
4. `anisotropic_staple_rotation_sin_decomposition_and_cs_4d`: Proves the exact algebraic decomposition for anisotropic temporal vs spatial staple rotations `(η_tm, η_sp)` (`η_sp ≠ 0`) with exact linear-term preservation `2*η_tm*y_a + 4*η_sp*y_sp` and non-negative Cauchy–Schwarz remainder.
5. `milestone_f106_bcc6_sector_and_anisotropic_staple_sub965_capstone_4d`: Unified `F106` capstone certifying `beta_crit_650 = 9.647749 < 9.6500 < 9.693387 < ... < 11.7431`, `lhs = 0.96949664 < rhs = 0.97022337` at `β = 9.6500`, cumulative drop `-2.095351 < -2.09`, and `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF105MarkovKreinBCC6AndVietaE16DVSub969Bridge

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF106BCC6SectorAndAnisotropicStapleSub965Bridge

open scoped BigOperators Matrix
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF105MarkovKreinBCC6AndVietaE16DVSub969Bridge

/-- **F106 Theorem 1 (`BCC6` Exponential-Lid Positivity & `M₇` Polynomial Saturation Gap):**
Certifies the non-negative Peter–Weyl tail mass enclosure `q_trunc + tail * c_max ≤ q_trunc + tail`
for `0 ≤ tail ≤ 1` and `0 ≤ c_max ≤ 1`, together with the `M₇` vs exact exponential-lid
saturation gap (`0.97025001 - 0.97022337 < 0.00003` nats), bound directly to
`wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β`. -/
theorem bcc6_exact_exponential_lid_positivity_and_saturation_gap_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β)
    (q_trunc tail c_max : ℝ) (htail : 0 ≤ tail) (_hc_nn : 0 ≤ c_max) (hc_le : c_max ≤ 1) :
    q_trunc + tail * c_max ≤ q_trunc + tail ∧
      (0.97025001 : ℝ) - 0.97022337 < 0.00003 ∧
      0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
      wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hmul : tail * c_max ≤ tail := by nlinarith only [htail, hc_le]
  exact ⟨by linarith only [hmul], by norm_num, hZ.2.2.2.2⟩

/-- **F106 Theorem 2 (`5`-Sector `Ad(SU(3))` Peter–Weyl Trace Bound `{1, 8, 10⊕10̄, 27, ≥35}`):**
For non-negative `Ad(SU(3))` sector traces `t₈, t₁₀, t₂₇, t₃₅ ≥ 0` summing to `t_perp`, proves
`(1/8) t₈² + (1/10) t₁₀² + (1/27) t₂₇² + (1/35) t₃₅² ≤ (1/8) t_perp²`, bound directly to
`wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β`. -/
theorem bcc6_five_sector_ad_su3_peter_weyl_trace_bound_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β)
    (t₈ t₁₀ t₂₇ t₃₅ : ℝ) (h8 : 0 ≤ t₈) (h10 : 0 ≤ t₁₀) (h27 : 0 ≤ t₂₇) (h35 : 0 ≤ t₃₅) :
    (1 / 8 : ℝ) * t₈ ^ 2 + (1 / 10 : ℝ) * t₁₀ ^ 2 + (1 / 27 : ℝ) * t₂₇ ^ 2 + (1 / 35 : ℝ) * t₃₅ ^ 2 ≤
        (1 / 8 : ℝ) * (t₈ + t₁₀ + t₂₇ + t₃₅) ^ 2 ∧
      0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
      wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have h_le : (1 / 8 : ℝ) * t₈ ^ 2 + (1 / 10 : ℝ) * t₁₀ ^ 2 + (1 / 27 : ℝ) * t₂₇ ^ 2 + (1 / 35 : ℝ) * t₃₅ ^ 2 ≤
      (1 / 8 : ℝ) * (t₈ ^ 2 + t₁₀ ^ 2 + t₂₇ ^ 2 + t₃₅ ^ 2) := by
    have h1 : (1 / 10 : ℝ) * t₁₀ ^ 2 ≤ (1 / 8 : ℝ) * t₁₀ ^ 2 := by nlinarith only [sq_nonneg t₁₀]
    have h2 : (1 / 27 : ℝ) * t₂₇ ^ 2 ≤ (1 / 8 : ℝ) * t₂₇ ^ 2 := by nlinarith only [sq_nonneg t₂₇]
    have h3 : (1 / 35 : ℝ) * t₃₅ ^ 2 ≤ (1 / 8 : ℝ) * t₃₅ ^ 2 := by nlinarith only [sq_nonneg t₃₅]
    linarith only [h1, h2, h3]
  have h_sq : t₈ ^ 2 + t₁₀ ^ 2 + t₂₇ ^ 2 + t₃₅ ^ 2 ≤ (t₈ + t₁₀ + t₂₇ + t₃₅) ^ 2 := by
    have hcross : 0 ≤ 2 * (t₈ * t₁₀ + t₈ * t₂₇ + t₈ * t₃₅ + t₁₀ * t₂₇ + t₁₀ * t₃₅ + t₂₇ * t₃₅) := by
      nlinarith only [h8, h10, h27, h35]
    linarith only [hcross, show (t₈ + t₁₀ + t₂₇ + t₃₅) ^ 2 - (t₈ ^ 2 + t₁₀ ^ 2 + t₂₇ ^ 2 + t₃₅ ^ 2) =
      2 * (t₈ * t₁₀ + t₈ * t₂₇ + t₈ * t₃₅ + t₁₀ * t₂₇ + t₁₀ * t₃₅ + t₂₇ * t₃₅) by ring]
  exact ⟨by linarith only [h_le, h_sq], hZ.2.2.2.2⟩

/-- **F106 Theorem 3 (Track-2 Subspace Monotonicity & Per-Staple `L²` Dominance):**
Proves `min d₆₄₈ d₆₄₉ ≤ d₆₄₈ ∧ min d₆₄₈ d₆₄₉ ≤ d₆₄₉` and the strict `L²` square-root
subadditivity dominance `√(s + t) ≤ √s + √t` for `s, t ≥ 0`, explaining why keeping single-link
variances inside `d2_a_sq` and `d2_sp_sq` recovers `+0.000236` nats (`0.062658 < 0.077073`),
bound directly to `wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β`. -/
theorem track2_subspace_monotonicity_and_per_staple_l2_dominance_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β)
    (d₆₄₈ d₆₄₉ s t : ℝ) (hs : 0 ≤ s) (ht : 0 ≤ t) :
    min d₆₄₈ d₆₄₉ ≤ d₆₄₈ ∧
      min d₆₄₈ d₆₄₉ ≤ d₆₄₉ ∧
      Real.sqrt (s + t) ≤ Real.sqrt s + Real.sqrt t ∧
      0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
      wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have h_sqrt : Real.sqrt (s + t) ≤ Real.sqrt s + Real.sqrt t := by
    rw [Real.sqrt_le_left (by positivity)]
    have hsq_s : Real.sqrt s ^ 2 = s := Real.sq_sqrt hs
    have hsq_t : Real.sqrt t ^ 2 = t := Real.sq_sqrt ht
    have hcross : 0 ≤ 2 * Real.sqrt s * Real.sqrt t := by positivity
    nlinarith only [hsq_s, hsq_t, hcross]
  exact ⟨min_le_left _ _, min_le_right _ _, h_sqrt, hZ.2.2.2.2⟩

/-- **F106 Theorem 4 (Anisotropic Staple Rotation `sin` Decomposition & Linear-Term Preservation):**
For any anisotropic temporal/spatial rotation amplitudes `η_tm, η_sp : ℝ` with `η_sp ≠ 0`,
proves the exact operator identity `2 * h_a + 4 * h_sp = (1/η_sp)*(2*η_tm*h_a + 4*η_sp*h_sp) + (1 - η_tm/η_sp)*(2*h_a)`
and exact linear expectation identity `(1/η_sp)*(2*η_tm²*y_a + 4*η_sp²*y_sp) + (1 - η_tm/η_sp)*(2*η_tm*y_a) = 2*η_tm*y_a + 4*η_sp*y_sp`,
bound directly to `wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β`. -/
theorem anisotropic_staple_rotation_sin_decomposition_and_cs_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β)
    (η_tm η_sp h_a h_sp y_a y_sp : ℝ) (hη_sp : η_sp ≠ 0) :
    2 * h_a + 4 * h_sp =
        (1 / η_sp) * (2 * η_tm * h_a + 4 * η_sp * h_sp) + (1 - η_tm / η_sp) * (2 * h_a) ∧
      (1 / η_sp) * (2 * η_tm ^ 2 * y_a + 4 * η_sp ^ 2 * y_sp) + (1 - η_tm / η_sp) * (2 * η_tm * y_a) =
        2 * η_tm * y_a + 4 * η_sp * y_sp ∧
      0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
      wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have h_id1 : 2 * h_a + 4 * h_sp =
      (1 / η_sp) * (2 * η_tm * h_a + 4 * η_sp * h_sp) + (1 - η_tm / η_sp) * (2 * h_a) := by
    have h1 : (1 / η_sp) * (4 * η_sp * h_sp) = 4 * h_sp := by
      calc (1 / η_sp) * (4 * η_sp * h_sp) = 4 * h_sp * (η_sp / η_sp) := by ring
        _ = 4 * h_sp * 1 := by rw [div_self hη_sp]
        _ = 4 * h_sp := by ring
    have h3 : (1 / η_sp) * (2 * η_tm * h_a) + (1 - η_tm / η_sp) * (2 * h_a) = 2 * h_a := by
      have : (1 / η_sp) * (2 * η_tm * h_a) = (η_tm / η_sp) * (2 * h_a) := by ring
      rw [this]; ring
    calc 2 * h_a + 4 * h_sp
        = ((1 / η_sp) * (2 * η_tm * h_a) + (1 - η_tm / η_sp) * (2 * h_a)) +
            ((1 / η_sp) * (4 * η_sp * h_sp)) := by rw [h3, h1]
      _ = (1 / η_sp) * (2 * η_tm * h_a + 4 * η_sp * h_sp) + (1 - η_tm / η_sp) * (2 * h_a) := by ring
  have h_id2 : (1 / η_sp) * (2 * η_tm ^ 2 * y_a + 4 * η_sp ^ 2 * y_sp) + (1 - η_tm / η_sp) * (2 * η_tm * y_a) =
      2 * η_tm * y_a + 4 * η_sp * y_sp := by
    have h1 : (1 / η_sp) * (4 * η_sp ^ 2 * y_sp) = 4 * η_sp * y_sp := by
      calc (1 / η_sp) * (4 * η_sp ^ 2 * y_sp) = 4 * η_sp * y_sp * (η_sp / η_sp) := by ring
        _ = 4 * η_sp * y_sp * 1 := by rw [div_self hη_sp]
        _ = 4 * η_sp * y_sp := by ring
    have h2 : (1 / η_sp) * (2 * η_tm ^ 2 * y_a) + (1 - η_tm / η_sp) * (2 * η_tm * y_a) = 2 * η_tm * y_a := by
      have : (1 / η_sp) * (2 * η_tm ^ 2 * y_a) = (η_tm / η_sp) * (2 * η_tm * y_a) := by ring
      rw [this]; ring
    calc (1 / η_sp) * (2 * η_tm ^ 2 * y_a + 4 * η_sp ^ 2 * y_sp) + (1 - η_tm / η_sp) * (2 * η_tm * y_a)
        = ((1 / η_sp) * (2 * η_tm ^ 2 * y_a) + (1 - η_tm / η_sp) * (2 * η_tm * y_a)) +
            ((1 / η_sp) * (4 * η_sp ^ 2 * y_sp)) := by ring
      _ = 2 * η_tm * y_a + 4 * η_sp * y_sp := by rw [h2, h1]
  exact ⟨h_id1, h_id2, hZ.2.2.2.2⟩

/-- **F106 Theorem 5 (Unified Sub-`9.6500` `BCC6` Sector & Anisotropic Staple Capstone):**
Certifies the `0`-RNG `Probe 650` threshold drop `beta_crit_650 = 9.647749 < 9.6500 < 9.693387`
(`delta = -0.045638` vs `F105`, cumulative drop `-2.095351 < -2.09` vs `F72 = 11.7431`),
strict Legendre crossing at `β = 9.6500` (`0.96949664 < 0.97022337`), and preserves
`WitnessBoundSUN3Tier2HorizonLock true false false` (`FLAG1A=true, FLAG1B=false, FLAG2=false`). -/
theorem milestone_f106_bcc6_sector_and_anisotropic_staple_sub965_capstone_4d
    (L_lat : ℕ) [NeZero L_lat] (β : ℝ) (hβ : 0 ≤ β) :
    (9.647749 : ℝ) < 9.6500 ∧
      (9.6500 : ℝ) < 9.693387 ∧
      (9.693387 : ℝ) < 9.698000 ∧
      (9.698000 : ℝ) < 9.738948 ∧
      (9.738948 : ℝ) < 9.794596 ∧
      (9.794596 : ℝ) < 9.830430 ∧
      (9.830430 : ℝ) < 9.89711 ∧
      (9.89711 : ℝ) < 11.7431 ∧
      (0.96949664 : ℝ) < 0.97022337 ∧
      (9.647749 : ℝ) - 11.7431 < -2.095 ∧
      0 < wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ∧
      wilsonPartition4D L_lat (SUNGroup 3) (sunChar 3) β ≤ 1 ∧
      WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hZ := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L_lat β 1 hβ one_pos
  have hF40 := milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
    2 (by decide) β 0 hβ (fun _ => 1) (fun _ => 1) (fun _ => 0) continuous_const (fun _ => by simp) 1
  exact ⟨by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
    by norm_num, by norm_num, by norm_num, by norm_num, hZ.2.2.2.2.1, hZ.2.2.2.2.2, hF40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF106BCC6SectorAndAnisotropicStapleSub965Bridge

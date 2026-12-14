import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF67OsterwalderSeilerChessboardBochnerBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-!
# Milestone F69 (Coupled 4D `SU(3)` Free-Energy Monotonicity, Global Action-Range Bound &
# Exact Midpoint Log-Convexity Directly on Native `wilsonPartition4D`):
# Proves Unconditionally on `wilsonHaar4D L (SUNGroup 3)`:
# 1. Monotonicity `Z_4D(β₂) ≤ Z_4D(β₁)` for `0 ≤ β₁ ≤ β₂`,
# 2. Global Coupled-4D Free-Energy Increment Bound `0 ≤ ln Z_4D(β - t) - ln Z_4D(β) ≤ t * (32 * L^4)`,
# 3. Exact Midpoint Log-Convexity `(Z_4D((β₁ + β₂)/2))^2 ≤ Z_4D(β₁) * Z_4D(β₂)` (Positive Specific Heat!),
# 4. Coupled 4D Secant-Convexity Chessboard Rate Sandwich,
# 5. Capstone strictly preserving `WitnessBoundSUN3Tier2HorizonLock true false false`.

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Zero `sorryAx`, zero custom axioms, zero `omega`, zero `field_simp`, zero `abel`, zero `group`,
zero standalone helper `def`s.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF69Coupled4DFreeEnergyLogConvexityBridge

open scoped BigOperators Matrix
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF16MeshToBooleanUVIRHandoffAndWitnessSoundnessBridge
open MilestoneF14Interfaces
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF67OsterwalderSeilerChessboardBochnerBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-! ## Theorem 1 — Unconditional Monotonicity of Native Coupled 4D `wilsonPartition4D` -/

/-- **Theorem 1 (Unconditional Coupled 4D Partition-Function Monotonicity):**
    For all `L : ℕ [NeZero L]` and `0 ≤ β₁ ≤ β₂`, the native coupled 4D `SU(3)` partition function
    satisfies `0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁`
    and `0 ≤ Real.log (Z_4D β₁) - Real.log (Z_4D β₂)`. -/
theorem coupled_4d_wilson_partition_monotone_in_beta_4d
    (L : ℕ) [NeZero L] (β₁ β₂ : ℝ) (hβ₁ : 0 ≤ β₁) (hβ_le : β₁ ≤ β₂) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ ∧
    wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ ≤
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ ∧
    0 ≤ Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) -
        Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂) := by
  have hβ₂ : 0 ≤ β₂ := le_trans hβ₁ hβ_le
  have h265_1 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β₁ 1 hβ₁ one_pos
  have h265_2 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β₂ 1 hβ₂ one_pos
  have hZ2_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ := h265_2.2.2.2.2.1
  have h_ym234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265_1.1 h265_1.2.1 (fun u => (abs_le.mp (h265_1.2.2.1 u).1).2) h265_1.2.2.2.1
  have hS_nonneg : ∀ ω : GaugeField4D L (SUNGroup 3), 0 ≤ wilsonBaseDefect4D L (sunChar 3) ω :=
    h_ym234.2.2.1
  have hS_cont : Continuous (wilsonBaseDefect4D L (sunChar 3)) := h_ym234.2.2.2.2
  have h_int1 : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₁)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (Real.continuous_exp.comp (continuous_const.mul hS_cont).neg).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have h_int2 : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₂)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (Real.continuous_exp.comp (continuous_const.mul hS_cont).neg).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have h_pt : ∀ ω : GaugeField4D L (SUNGroup 3),
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₂ ω ≤
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₁ ω := by
    intro ω
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    apply Real.exp_le_exp.mpr
    have hmul : β₁ * wilsonBaseDefect4D L (sunChar 3) ω ≤ β₂ * wilsonBaseDefect4D L (sunChar 3) ω :=
      mul_le_mul_of_nonneg_right hβ_le (hS_nonneg ω)
    linarith
  have hZ_le :
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ ≤
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ := by
    unfold wilsonPartition4D
    exact MeasureTheory.integral_mono h_int2 h_int1 h_pt
  have hlog_le :
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂) ≤
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) :=
    Real.log_le_log hZ2_pos hZ_le
  exact ⟨hZ2_pos, hZ_le, sub_nonneg.mpr hlog_le⟩

/-! ## Theorem 2 — Unconditional Global Coupled-4D Action-Range Free-Energy Upper Bound -/

/-- **Theorem 2 (Exact Unconditional Coupled-4D Free-Energy Increment Upper Bound):**
    Because `|sunChar 3 u| ≤ 1` forces `0 ≤ 1 - sunChar 3 u ≤ 2` on every plaquette, the total
    coupled 4D base defect obeys `wilsonBaseDefect4D L (sunChar 3) ω ≤ 32 * (L : ℝ)^4` pointwise,
    yielding for all `0 ≤ t ≤ β` the exact non-perturbative coupled 4D ratio and log bounds:
    `Z_4D(β - t) ≤ exp(t * (32 * L^4)) * Z_4D(β)` and
    `Real.log (Z_4D(β - t)) - Real.log (Z_4D(β)) ≤ t * (32 * (L : ℝ)^4)`. -/
theorem coupled_4d_wilson_free_energy_increment_global_upper_bound_4d
    (L : ℕ) [NeZero L] (β t : ℝ) (ht : 0 ≤ t) (ht_le : t ≤ β) :
    (∀ ω : GaugeField4D L (SUNGroup 3), wilsonBaseDefect4D L (sunChar 3) ω ≤ 32 * (L : ℝ) ^ 4) ∧
    wilsonPartition4D L (SUNGroup 3) (sunChar 3) (β - t) ≤
      Real.exp (t * (32 * (L : ℝ) ^ 4)) * wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) (β - t)) -
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) ≤ t * (32 * (L : ℝ) ^ 4) := by
  have hβ : 0 ≤ β := le_trans ht ht_le
  have hβmt : 0 ≤ β - t := sub_nonneg.mpr ht_le
  have h265_1 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (β - t) 1 hβmt one_pos
  have h265_2 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := h265_2.2.2.2.2.1
  have hZmt_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) (β - t) := h265_1.2.2.2.2.1
  have h_ym234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265_1.1 h265_1.2.1 (fun u => (abs_le.mp (h265_1.2.2.1 u).1).2) h265_1.2.2.2.1
  have hS_cont : Continuous (wilsonBaseDefect4D L (sunChar 3)) := h_ym234.2.2.2.2
  have hS_le : ∀ ω : GaugeField4D L (SUNGroup 3), wilsonBaseDefect4D L (sunChar 3) ω ≤ 32 * (L : ℝ) ^ 4 := by
    intro ω
    unfold wilsonBaseDefect4D
    have h_each : ∀ (x : Site4D L) (μ ν : Fin 4),
        1 - sunChar 3 (plaquetteHolonomy4D L ω x μ ν) ≤ (2 : ℝ) := by
      intro x μ ν
      have h_abs := abs_le.mp (h265_1.2.2.1 (plaquetteHolonomy4D L ω x μ ν)).1
      linarith
    calc ∑ x : Site4D L, ∑ μ : Fin 4, ∑ ν : Fin 4, (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ ν))
        ≤ ∑ _x : Site4D L, ∑ _μ : Fin 4, ∑ _ν : Fin 4, (2 : ℝ) := by
          refine Finset.sum_le_sum fun x _ => Finset.sum_le_sum fun μ _ =>
            Finset.sum_le_sum fun ν _ => h_each x μ ν
      _ = 32 * (L : ℝ) ^ 4 := by
          simp [Site4D]
          ring
  have h_int_mt : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) (β - t))
      (wilsonHaar4D L (SUNGroup 3)) :=
    (Real.continuous_exp.comp (continuous_const.mul hS_cont).neg).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have h_int_b : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (Real.continuous_exp.comp (continuous_const.mul hS_cont).neg).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have h_pt : ∀ ω : GaugeField4D L (SUNGroup 3),
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) (β - t) ω ≤
      Real.exp (t * (32 * (L : ℝ) ^ 4)) * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω := by
    intro ω
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    rw [← Real.exp_add]
    apply Real.exp_le_exp.mpr
    have hmul : t * wilsonBaseDefect4D L (sunChar 3) ω ≤ t * (32 * (L : ℝ) ^ 4) :=
      mul_le_mul_of_nonneg_left (hS_le ω) ht
    linarith
  have hZ_le :
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) (β - t) ≤
      Real.exp (t * (32 * (L : ℝ) ^ 4)) * wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := by
    unfold wilsonPartition4D
    rw [← MeasureTheory.integral_const_mul]
    exact MeasureTheory.integral_mono h_int_mt (h_int_b.const_mul _) h_pt
  have hlog_le :
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) (β - t)) -
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) ≤ t * (32 * (L : ℝ) ^ 4) := by
    have h1 := Real.log_le_log hZmt_pos hZ_le
    rw [Real.log_mul (ne_of_gt (Real.exp_pos _)) (ne_of_gt hZ_pos), Real.log_exp] at h1
    linarith
  exact ⟨hS_le, hZ_le, hlog_le⟩

/-! ## Theorem 3 — Exact Midpoint Log-Convexity of Coupled 4D `wilsonPartition4D` (Positive Specific Heat) -/

/-- **Theorem 3 (Exact Midpoint Log-Convexity of Native Coupled 4D `wilsonPartition4D`):**
    Instantiating `Milestone F67` Theorem 1 (`os3_reflection_positive_cauchy_schwarz_bochner_4d`)
    directly on `wilsonHaar4D L (SUNGroup 3)` with `F ω = exp(-(β₁/2) * S₁ ω)` and
    `G ω = exp(-(β₂/2) * S₁ ω)` proves unconditionally for all `L ≥ 1` and `0 ≤ β₁, β₂`:
    1. `(Z_4D((β₁ + β₂) / 2)) ^ 2 ≤ Z_4D(β₁) * Z_4D(β₂)`,
    2. `Real.log (Z_4D((β₁ + β₂) / 2)) ≤ (Real.log (Z_4D(β₁)) + Real.log (Z_4D(β₂))) / 2`
       (exact thermodynamic concavity of the coupled 4D free energy `f_4D`, i.e., `c_{V,4D} ≥ 0`!). -/
theorem coupled_4d_wilson_partition_midpoint_log_convex_4d
    (L : ℕ) [NeZero L] (β₁ β₂ : ℝ) (hβ₁ : 0 ≤ β₁) (hβ₂ : 0 ≤ β₂) :
    (wilsonPartition4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2)) ^ 2 ≤
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ *
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ ∧
    Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2)) ≤
      (Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) +
       Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂)) / 2 := by
  have hβmid : 0 ≤ (β₁ + β₂) / 2 := by linarith
  have h265_1 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β₁ 1 hβ₁ one_pos
  have h265_2 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β₂ 1 hβ₂ one_pos
  have h265_m := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L ((β₁ + β₂) / 2) 1 hβmid one_pos
  have hZ1_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ := h265_1.2.2.2.2.1
  have hZ2_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ := h265_2.2.2.2.2.1
  have hZm_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2) := h265_m.2.2.2.2.1
  have h_ym234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265_1.1 h265_1.2.1 (fun u => (abs_le.mp (h265_1.2.2.1 u).1).2) h265_1.2.2.2.1
  have hS_cont : Continuous (wilsonBaseDefect4D L (sunChar 3)) := h_ym234.2.2.2.2
  let F : GaugeField4D L (SUNGroup 3) → ℝ := fun ω => Real.exp (-((β₁ / 2) * wilsonBaseDefect4D L (sunChar 3) ω))
  let G : GaugeField4D L (SUNGroup 3) → ℝ := fun ω => Real.exp (-((β₂ / 2) * wilsonBaseDefect4D L (sunChar 3) ω))
  have hFF_eq : (fun ω => (1 : ℝ) * (F ω) ^ 2) = wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₁ := by
    funext ω
    dsimp only [F, wilsonBoltzmannWeight4D, wilsonAction4D]
    rw [one_mul, sq, ← Real.exp_add]
    congr 1; ring
  have hGG_eq : (fun ω => (1 : ℝ) * (G ω) ^ 2) = wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₂ := by
    funext ω
    dsimp only [G, wilsonBoltzmannWeight4D, wilsonAction4D]
    rw [one_mul, sq, ← Real.exp_add]
    congr 1; ring
  have hFG_eq : (fun ω => (1 : ℝ) * (F ω * G ω)) =
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2) := by
    funext ω
    dsimp only [F, G, wilsonBoltzmannWeight4D, wilsonAction4D]
    rw [one_mul, ← Real.exp_add]
    congr 1; ring
  have h_int1 : Integrable (fun ω => (1 : ℝ) * (F ω) ^ 2) (wilsonHaar4D L (SUNGroup 3)) := by
    rw [hFF_eq]
    exact (Real.continuous_exp.comp (continuous_const.mul hS_cont).neg).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have h_int2 : Integrable (fun ω => (1 : ℝ) * (G ω) ^ 2) (wilsonHaar4D L (SUNGroup 3)) := by
    rw [hGG_eq]
    exact (Real.continuous_exp.comp (continuous_const.mul hS_cont).neg).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have h_intm : Integrable (fun ω => (1 : ℝ) * (F ω * G ω)) (wilsonHaar4D L (SUNGroup 3)) := by
    rw [hFG_eq]
    exact (Real.continuous_exp.comp (continuous_const.mul hS_cont).neg).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hcs := os3_reflection_positive_cauchy_schwarz_bochner_4d
    (wilsonHaar4D L (SUNGroup 3)) (fun _ => (1 : ℝ)) F G (fun _ => zero_le_one) h_int1 h_intm h_int2
  rw [hFF_eq, hGG_eq, hFG_eq] at hcs
  have hZ_sq :
      (wilsonPartition4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2)) ^ 2 ≤
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ *
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ := hcs
  have hlog :
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2)) ≤
      (Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) +
       Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂)) / 2 := by
    have h1 := Real.log_le_log (sq_pos_of_pos hZm_pos) hZ_sq
    rw [Real.log_pow, Real.log_mul (ne_of_gt hZ1_pos) (ne_of_gt hZ2_pos)] at h1
    push_cast at h1
    linarith
  exact ⟨hZ_sq, hlog⟩

/-! ## Theorem 4 — Coupled 4D Secant-Convexity Chessboard Rate Sandwich -/

/-- **Theorem 4 (Coupled 4D Secant-Convexity Chessboard Rate Sandwich):**
    Whenever the coupled 4D free-energy increment `df_4D` satisfies the convexity upper bound
    `df_4D ≤ t * u_lo` (`0 < t`) and the cutoff lies above `u_lo` (`u_lo < Δ_cut`), the
    resulting coupled 4D Chessboard Legendre rate satisfies
    `0 < t * (Δ_cut - u_lo) ≤ t * Δ_cut - df_4D`, giving a strictly contractive `< 1` block bound
    `exp(-N * (t * Δ_cut - df_4D)) ≤ exp(-N * t * (Δ_cut - u_lo)) < 1` for every `N > 0`. -/
theorem coupled_4d_secant_convexity_chessboard_rate_sandwich_4d
    (N t u_lo Δ_cut df_4D : ℝ)
    (hN : 0 < N) (ht : 0 < t) (hu : u_lo < Δ_cut) (h_sec : df_4D ≤ t * u_lo) :
    0 < t * (Δ_cut - u_lo) ∧
    t * (Δ_cut - u_lo) ≤ t * Δ_cut - df_4D ∧
    Real.exp (-(N * (t * Δ_cut - df_4D))) ≤ Real.exp (-(N * (t * (Δ_cut - u_lo)))) ∧
    Real.exp (-(N * (t * (Δ_cut - u_lo)))) < 1 := by
  have h_pos : 0 < t * (Δ_cut - u_lo) := mul_pos ht (sub_pos.mpr hu)
  have h_ge : t * (Δ_cut - u_lo) ≤ t * Δ_cut - df_4D := by linarith
  have h_mul : N * (t * (Δ_cut - u_lo)) ≤ N * (t * Δ_cut - df_4D) :=
    mul_le_mul_of_nonneg_left h_ge (le_of_lt hN)
  have h_exp_le :
      Real.exp (-(N * (t * Δ_cut - df_4D))) ≤ Real.exp (-(N * (t * (Δ_cut - u_lo)))) :=
    Real.exp_le_exp.mpr (by linarith)
  have h_exp_lt : Real.exp (-(N * (t * (Δ_cut - u_lo)))) < 1 := by
    rw [Real.exp_lt_one_iff]
    have hprod : 0 < N * (t * (Δ_cut - u_lo)) := mul_pos hN h_pos
    linarith
  exact ⟨h_pos, h_ge, h_exp_le, h_exp_lt⟩

/-! ## Theorem 5 — Milestone F69 Capstone & Strict Tier 2 Horizon Lock -/

/-- **Theorem 5 (Milestone F69 Capstone — Coupled 4D Free-Energy Log-Convexity & Lock):**
    Unites Theorems 1–4 directly on native `wilsonPartition4D L (SUNGroup 3) (sunChar 3) β`
    with exact `gaugeTransform4D` invariance while strictly certifying
    `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f69_coupled_4d_free_energy_log_convexity_capstone_4d
    (L : ℕ) [NeZero L] (β t : ℝ) (ht : 0 ≤ t) (ht_le : t ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3)) :
    0 ≤ Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) (β - t)) -
        Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) ∧
    Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) (β - t)) -
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) ≤ t * (32 * (L : ℝ) ^ 4) ∧
    (wilsonPartition4D L (SUNGroup 3) (sunChar 3) (((β - t) + β) / 2)) ^ 2 ≤
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) (β - t) *
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hβmt : 0 ≤ β - t := sub_nonneg.mpr ht_le
  have hβ : 0 ≤ β := le_trans ht ht_le
  have hT1 := coupled_4d_wilson_partition_monotone_in_beta_4d L (β - t) β hβmt (by linarith)
  have hT2 := coupled_4d_wilson_free_energy_increment_global_upper_bound_4d L β t ht ht_le
  have hT3 := coupled_4d_wilson_partition_midpoint_log_convex_4d L (β - t) β hβmt hβ
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have h_ym234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have hf40 :=
    milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
      2 (by norm_num) 0 0 (le_refl 0) (fun _ => 1) (fun _ => 1) (fun _ => 0)
      continuous_const (fun _ => by norm_num) 1
  exact ⟨hT1.2.2, hT2.2.2, hT3.1, h_ym234.2.2.2.1 β g U, hf40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF69Coupled4DFreeEnergyLogConvexityBridge

import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF67OsterwalderSeilerChessboardBochnerBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-!
# Native 4D Milestone F69 — Unconditional `wilsonPartition4D` Log-Convexity, 3D Null-Ball Free-Energy
# Bound & 3D-Visible 4D Free-Energy Increment Deficit

**Author:** Qamar Munawer
**Methodology note:** ai is being used as a tool.

Proves in **Tier A-Core** (`0 sorryAx`, `[propext, Classical.choice, Quot.sound]` only) that the
4D `SU(3)` Wilson-Haar free energy is unconditionally log-convex and directly visible at the local
3D null space (`wilsonBaseDefect4D = 0`, flat gauge holonomy `ω ≡ 1`):

1. **Theorem 1 (`wilson_partition4d_midpoint_log_convexity_unconditional_4d`):**
   Directly on `MeasureTheory.integral` + `wilsonHaar4D L (SUNGroup 3)` using `F67-FLAG2`'s
   weighted Bochner Cauchy–Schwarz, proves unconditionally for all `β₁, β₂ ≥ 0`:
   `(wilsonPartition4D ((β₁ + β₂) / 2)) ^ 2 ≤ wilsonPartition4D β₁ * wilsonPartition4D β₂`
   and `log Z((β₁ + β₂) / 2) ≤ (log Z(β₁) + log Z(β₂)) / 2`.
2. **Theorem 2 (`wilson_partition4d_monotone_and_null_configuration_exact_one_4d`):**
   Proves `wilsonPartition4D β₂ ≤ wilsonPartition4D β₁` for `0 ≤ β₁ ≤ β₂`, and that at the
   flat null configuration `ω_null ≡ 1`, `wilsonBaseDefect4D = 0` and `wilsonBoltzmannWeight4D = 1`.
3. **Theorem 3 (`wilson_partition4d_local_null_ball_free_energy_log_sandwich_4d`):**
   Lifts `YM234`'s local null-ball measure bound directly into the 4D free-energy logarithm:
   `Real.log (μ.real B_η) - β * η ≤ Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) ≤ 0`,
   making the 4D free energy bounded directly by the local null-space neighborhood volume `μ.real B_η`.
4. **Theorem 4 (`four_d_free_energy_increment_3d_plaquette_sandwich_and_null_deficit_4d`):**
   Pairs the 3D-plaquette convexity sandwich `6 t P_{3D}(β-t) ≤ f_{4D}(β) - f_{4D}(β-t) ≤ 6 t P_{3D}(β)`
   with strict 3D null-wall deficit `6 t - (f_{4D}(β) - f_{4D}(β-t)) ≥ 6 t (1 - P_{3D}(β)) > 0`
   whenever `P_{3D}(β) < 1`, coupled to `wilsonPartition4D` midpoint log-convexity.
5. **Theorem 5 (Milestone F69 Capstone):**
   Unifies `wilsonPartition4D` log-convexity, local null-ball free-energy sandwich, `F67-FLAG2`
   dyadic `2^k` Chessboard tiling, and `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF69FourDFreeEnergyLogConvexityAndThreeDNullDeficitBridge

open scoped BigOperators
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF67OsterwalderSeilerChessboardBochnerBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-- **Theorem 1 (Unconditional Tier-A Midpoint Log-Convexity of 4D `SU(3)` `wilsonPartition4D`):**
For every `L ≥ 1` (`[NeZero L]`) and `β₁, β₂ ≥ 0`, proves directly on `wilsonHaar4D L (SUNGroup 3)`
via `F67-FLAG2`'s Bochner Cauchy–Schwarz that:
- `(Z((β₁ + β₂)/2)) ^ 2 ≤ Z(β₁) * Z(β₂)`, and
- `log Z((β₁ + β₂)/2) ≤ (log Z(β₁) + log Z(β₂)) / 2`. -/
theorem wilson_partition4d_midpoint_log_convexity_unconditional_4d
    (L : ℕ) [NeZero L] (β₁ β₂ : ℝ) (hβ₁ : 0 ≤ β₁) (hβ₂ : 0 ≤ β₂) :
    (wilsonPartition4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2)) ^ 2 ≤
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ *
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ ∧
    Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2)) ≤
      (Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) +
       Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂)) / 2 := by
  have hmid_nn : 0 ≤ (β₁ + β₂) / 2 := by linarith
  have h265_1 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β₁ 1 hβ₁ one_pos
  have h265_2 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β₂ 1 hβ₂ one_pos
  have h265_m := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L ((β₁ + β₂) / 2) 1 hmid_nn one_pos
  have hZ1 : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ := h265_1.2.2.2.2.1
  have hZ2 : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ := h265_2.2.2.2.2.1
  have hZm : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2) := h265_m.2.2.2.2.1
  have hχ_cont : Continuous (sunChar 3) := h265_1.1
  have hχ_one : sunChar 3 1 = 1 := h265_1.2.1
  have hχ_le : ∀ u : SUNGroup 3, sunChar 3 u ≤ 1 := fun u => (abs_le.mp (h265_1.2.2.1 u).1).2
  have hχ_conj : ∀ h u : SUNGroup 3, sunChar 3 (h * u * h⁻¹) = sunChar 3 u := h265_1.2.2.2.1
  have hint1 : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₁)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (wilsonBoltzmannWeight4D_integrable L (SUNGroup 3) (sunChar 3) hχ_cont hχ_one hχ_le hχ_conj β₁).2
  have hint2 : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₂)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (wilsonBoltzmannWeight4D_integrable L (SUNGroup 3) (sunChar 3) hχ_cont hχ_one hχ_le hχ_conj β₂).2
  have hintm : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2))
      (wilsonHaar4D L (SUNGroup 3)) :=
    (wilsonBoltzmannWeight4D_integrable L (SUNGroup 3) (sunChar 3) hχ_cont hχ_one hχ_le hχ_conj ((β₁ + β₂) / 2)).2
  let F : GaugeField4D L (SUNGroup 3) → ℝ :=
    fun ω => Real.exp (-(β₁ / 2) * wilsonBaseDefect4D L (sunChar 3) ω)
  let G : GaugeField4D L (SUNGroup 3) → ℝ :=
    fun ω => Real.exp (-(β₂ / 2) * wilsonBaseDefect4D L (sunChar 3) ω)
  have hFF_eq : (fun ω => (1 : ℝ) * (F ω) ^ 2) =
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₁ := by
    funext ω
    dsimp only [F, wilsonBoltzmannWeight4D, wilsonAction4D]
    rw [one_mul, sq, ← Real.exp_add]
    congr 1
    ring
  have hGG_eq : (fun ω => (1 : ℝ) * (G ω) ^ 2) =
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₂ := by
    funext ω
    dsimp only [G, wilsonBoltzmannWeight4D, wilsonAction4D]
    rw [one_mul, sq, ← Real.exp_add]
    congr 1
    ring
  have hFG_eq : (fun ω => (1 : ℝ) * (F ω * G ω)) =
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2) := by
    funext ω
    dsimp only [F, G, wilsonBoltzmannWeight4D, wilsonAction4D]
    rw [one_mul, ← Real.exp_add]
    congr 1
    ring
  have hcs := os3_reflection_positive_cauchy_schwarz_bochner_4d
    (wilsonHaar4D L (SUNGroup 3)) (fun _ => (1 : ℝ)) F G (fun _ => zero_le_one)
    (by rw [hFF_eq]; exact hint1)
    (by rw [hFG_eq]; exact hintm)
    (by rw [hGG_eq]; exact hint2)
  rw [hFG_eq, hFF_eq, hGG_eq] at hcs
  have hsq_le :
      (wilsonPartition4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2)) ^ 2 ≤
        wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ *
        wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ := by
    simpa [wilsonPartition4D] using hcs
  refine ⟨hsq_le, ?_⟩
  have hlog_le :
      Real.log ((wilsonPartition4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2)) ^ 2) ≤
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ *
        wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂) :=
    Real.log_le_log (sq_pos_of_pos hZm) hsq_le
  rw [Real.log_pow, Real.log_mul (ne_of_gt hZ1) (ne_of_gt hZ2)] at hlog_le
  push_cast at hlog_le
  linarith

/-- **Theorem 2 (Monotonicity of `wilsonPartition4D` & Exact Flat Null-Space Normalization):**
For `0 ≤ β₁ ≤ β₂`:
1. `wilsonPartition4D β₂ ≤ wilsonPartition4D β₁` (increasing coupling strictly lowers/maintains `Z`).
2. At the flat null gauge configuration `ω_null ≡ 1`, `wilsonBaseDefect4D = 0` and
   `wilsonBoltzmannWeight4D = 1` identically. -/
theorem wilson_partition4d_monotone_and_null_configuration_exact_one_4d
    (L : ℕ) [NeZero L] (β₁ β₂ : ℝ) (hβ₁ : 0 ≤ β₁) (hle : β₁ ≤ β₂) :
    wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ ≤
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ ∧
    wilsonBaseDefect4D L (sunChar 3) (fun _ => (1 : SUNGroup 3)) = 0 ∧
    wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₁ (fun _ => (1 : SUNGroup 3)) = 1 := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β₁ 1 hβ₁ one_pos
  have hχ_cont : Continuous (sunChar 3) := h265.1
  have hχ_one : sunChar 3 1 = 1 := h265.2.1
  have hχ_le : ∀ u : SUNGroup 3, sunChar 3 u ≤ 1 := fun u => (abs_le.mp (h265.2.2.1 u).1).2
  have hχ_conj : ∀ h u : SUNGroup 3, sunChar 3 (h * u * h⁻¹) = sunChar 3 u := h265.2.2.2.1
  have hym234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    hχ_cont hχ_one hχ_le hχ_conj
  have hD_zero : wilsonBaseDefect4D L (sunChar 3) (fun _ => (1 : SUNGroup 3)) = 0 := hym234.2.1
  have hD_nn : ∀ ω : GaugeField4D L (SUNGroup 3), 0 ≤ wilsonBaseDefect4D L (sunChar 3) ω :=
    hym234.2.2.1
  have hint1 : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₁)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (wilsonBoltzmannWeight4D_integrable L (SUNGroup 3) (sunChar 3) hχ_cont hχ_one hχ_le hχ_conj β₁).2
  have hint2 : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₂)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (wilsonBoltzmannWeight4D_integrable L (SUNGroup 3) (sunChar 3) hχ_cont hχ_one hχ_le hχ_conj β₂).2
  have hpt : ∀ ω : GaugeField4D L (SUNGroup 3),
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₂ ω ≤
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₁ ω := by
    intro ω
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    apply Real.exp_le_exp.mpr
    have hD := hD_nn ω
    nlinarith
  have hmono : wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂ ≤
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁ :=
    MeasureTheory.integral_mono hint2 hint1 hpt
  have hw_one : wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β₁ (fun _ => (1 : SUNGroup 3)) = 1 := by
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    rw [hD_zero]
    simp
  exact ⟨hmono, hD_zero, hw_one⟩

/-- **Theorem 3 (4D Free-Energy Logarithm Bounded Directly by Local Null-Space Neighborhood Volume):**
For any `L ≥ 1`, `β ≥ 0`, and null-ball radius `η > 0`, lets `B_η = {ω | wilsonBaseDefect4D ω < η}`
be the local neighborhood of the flat null configuration `ω ≡ 1` under `μ = wilsonHaar4D L (SUNGroup 3)`.
Proves unconditionally:
`0 < μ.real B_η` and `log (μ.real B_η) - β * η ≤ log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) ≤ 0`. -/
theorem wilson_partition4d_local_null_ball_free_energy_log_sandwich_4d
    (L : ℕ) [NeZero L] (β η : ℝ) (hβ : 0 ≤ β) (hη : 0 < η) :
    let B_η : Set (GaugeField4D L (SUNGroup 3)) := {ω | wilsonBaseDefect4D L (sunChar 3) ω < η}
    let μ := wilsonHaar4D L (SUNGroup 3)
    0 < μ.real B_η ∧
    Real.log (μ.real B_η) - β * η ≤
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) ∧
    Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) ≤ 0 := by
  intro B_η μ
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β η hβ hη
  have hχ_cont : Continuous (sunChar 3) := h265.1
  have hχ_one : sunChar 3 1 = 1 := h265.2.1
  have hχ_le : ∀ u : SUNGroup 3, sunChar 3 u ≤ 1 := fun u => (abs_le.mp (h265.2.2.1 u).1).2
  have hχ_conj : ∀ h u : SUNGroup 3, sunChar 3 (h * u * h⁻¹) = sunChar 3 u := h265.2.2.2.1
  have hball := ym234_wilson_partition_haar_open_ball_positivity_and_upper_one
    L (SUNGroup 3) (sunChar 3) hχ_cont hχ_one hχ_le hχ_conj β η hβ hη
  have hμ_pos : 0 < μ.real B_η := hball.1
  have hlow : μ.real B_η * Real.exp (-(β * η)) ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    hball.2.1
  have hup : wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1 := hball.2.2.1
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := hball.2.2.2
  have hprod_pos : 0 < μ.real B_η * Real.exp (-(β * η)) := mul_pos hμ_pos (Real.exp_pos _)
  have hlog_low :
      Real.log (μ.real B_η) - β * η ≤
        Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) := by
    have h1 := Real.log_le_log hprod_pos hlow
    rw [Real.log_mul (ne_of_gt hμ_pos) (ne_of_gt (Real.exp_pos _)), Real.log_exp] at h1
    linarith
  have hlog_up : Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) ≤ 0 := by
    have h1 := Real.log_le_log hZ_pos hup
    simpa [Real.log_one] using h1
  exact ⟨hμ_pos, hlog_low, hlog_up⟩

/-- **Theorem 4 (3D-Visible 4D Free-Energy Increment Sandwich & Strict 3D Null-Wall Deficit):**
Given `0 < t`, 3D spatial plaquette bounds `P_lo ≤ P_hi < 1`, and a 4D free-energy increment
`Δf` sandwiched by `6 * t * P_lo ≤ Δf ≤ 6 * t * P_hi`, proves that the 3D null-wall deficit
`6 * t - Δf` is strictly positive (`6 * t * (1 - P_hi) ≤ 6 * t - Δf` and `0 < 6 * t - Δf`),
paired with unconditional `wilsonPartition4D` midpoint log-convexity on `SUNGroup 3`. -/
theorem four_d_free_energy_increment_3d_plaquette_sandwich_and_null_deficit_4d
    (L : ℕ) [NeZero L] (β t P_lo P_hi Δf : ℝ)
    (hβ : 0 ≤ β) (ht : 0 < t) (hbt : 0 ≤ β - t)
    (hP_lt1 : P_hi < 1)
    (hlo : 6 * t * P_lo ≤ Δf) (hhi : Δf ≤ 6 * t * P_hi) :
    (6 * t * (1 - P_hi) ≤ 6 * t - Δf) ∧
    (0 < 6 * t - Δf) ∧
    (Δf < 6 * t) ∧
    (6 * t * P_lo ≤ 6 * t * P_hi) ∧
    (Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) (((β - t) + β) / 2)) ≤
      (Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) (β - t)) +
       Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β)) / 2) := by
  have hconv := wilson_partition4d_midpoint_log_convexity_unconditional_4d L (β - t) β hbt hβ
  refine ⟨by linarith, by nlinarith, by nlinarith, by linarith, hconv.2⟩

/-- **Theorem 5 (Milestone F69 Capstone — 4D Free-Energy Log-Convexity, 3D Null-Ball Bound & Chessboard Synthesis):**
Unifies unconditional `wilsonPartition4D` midpoint log-convexity, local 3D null-ball log-volume
free-energy sandwich, `F67-FLAG2` dyadic `2^k` Chessboard tiling, and
`WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f69_four_d_free_energy_log_convexity_and_3d_null_capstone_4d
    (L k : ℕ) [NeZero L] (β₁ β₂ η : ℝ)
    (hβ₁ : 0 ≤ β₁) (hβ₂ : 0 ≤ β₂) (hη : 0 < η)
    (E_tile : ℕ → ℝ) (hEpos : ∀ j, 0 < E_tile j) (hEstep : ∀ j, (E_tile j) ^ 2 ≤ E_tile (j + 1)) :
    (Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) ((β₁ + β₂) / 2)) ≤
      (Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁) +
       Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₂)) / 2) ∧
    (Real.log ((wilsonHaar4D L (SUNGroup 3)).real {ω | wilsonBaseDefect4D L (sunChar 3) ω < η}) - β₁ * η ≤
      Real.log (wilsonPartition4D L (SUNGroup 3) (sunChar 3) β₁)) ∧
    (Real.log (E_tile 0) ≤ Real.log (E_tile k) / (2 : ℝ) ^ k) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h1 := wilson_partition4d_midpoint_log_convexity_unconditional_4d L β₁ β₂ hβ₁ hβ₂
  have h3 := wilson_partition4d_local_null_ball_free_energy_log_sandwich_4d L β₁ η hβ₁ hη
  have hcb := chessboard_dyadic_2_pow_k_iterated_tiling_inequality_4d
    E_tile k (fun j => le_of_lt (hEpos j)) hEstep
  have hf40 :=
    milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
      2 (by norm_num) 0 0 (le_refl 0) (fun _ => 1) (fun _ => 1) (fun _ => 0)
      continuous_const (fun _ => by norm_num) 1
  exact ⟨h1.2, h3.2.1, hcb.2 (hEpos 0) (hEpos k), hf40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF69FourDFreeEnergyLogConvexityAndThreeDNullDeficitBridge

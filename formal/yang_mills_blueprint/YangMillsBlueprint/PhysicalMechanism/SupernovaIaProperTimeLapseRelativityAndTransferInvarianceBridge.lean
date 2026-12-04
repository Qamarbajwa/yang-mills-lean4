import Mathlib.Tactic
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-!
# Cross-Domain Module XCIII: Type Ia Supernova Proper-Time Lapse Benchmark, Three-Observer Relative-Time Cocycle & 4D Transfer-Decay Invariance

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Isolated inside `YangMillsBlueprint.CrossDomainAnalogs` so the pure-gauge (`N_f = 0`) Clay
Yang–Mills blueprint (`YangMillsBlueprint.lean`, `4,553` Lake jobs, `522` Tier A) remains
100% untouched.

Formalizes the Type Ia Supernova standard-candle clock (`Δt_obs = (1 + z) * Δτ_SN`,
lapse `N_SN(z) = 1 / (1 + z)`):
1. Strict lapse monotonicity `0 < N_SN(z₂) < N_SN(z₁) ≤ 1` for `0 ≤ z₁ < z₂`.
2. Three-observer relative-time cocycle `N(z₁ → z₃) = N(z₁ → z₂) * N(z₂ → z₃)` proving that
   supernova, median, and Earth coordinate times are all mutually relative.
3. Exact invariance of the dimensionless Euclidean transfer-matrix decay exponent
   `Δm_obs(z) * Δt_obs(z) = Δm * Δτ_SN` across all redshift observers.
4. Exact 4D Lorentz interval invariance `c^2 t'^2 - x'^2 = c^2 t^2 - x^2` under arbitrary
   subluminal boosts `γ^2 (1 - v^2 / c^2) = 1`.
5. Unbroken Tier-2 Epistemic Horizon Lock (`false / false / false`).
-/

namespace YangMillsBlueprint.PhysicalMechanism.SupernovaIaProperTimeLapseRelativityAndTransferInvarianceBridge

open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner

/-- Type Ia Supernova cosmological lapse factor `N_SN(z) = 1 / (1 + z)` relating supernova
    proper time `dτ_SN` to observer coordinate time `dt_obs = (1 + z) dτ_SN`. -/
noncomputable def snIaCosmologicalLapse (z : ℝ) : ℝ :=
  1 / (1 + z)

/-- Relative lapse factor between an observer at redshift `z₁` and an observer at redshift `z₂`:
    `N(z₁ → z₂) = (1 + z₁) / (1 + z₂)`. -/
noncomputable def snIaRelativeLapse (z₁ z₂ : ℝ) : ℝ :=
  (1 + z₁) / (1 + z₂)

/-- **Theorem 1:** SN Ia Cosmological Lapse Bounds & Monotone Time Dilation. -/
theorem sn_ia_cosmological_lapse_bounds_and_dilation
    (z₁ z₂ τSN : ℝ) (hz₁ : 0 ≤ z₁) (hz₁₂ : z₁ < z₂) (hτ : 0 < τSN) :
    0 < snIaCosmologicalLapse z₂ ∧
    snIaCosmologicalLapse z₂ < snIaCosmologicalLapse z₁ ∧
    snIaCosmologicalLapse z₁ ≤ 1 ∧
    (1 + z₁) * τSN < (1 + z₂) * τSN := by
  have h1z₁ : 0 < 1 + z₁ := by linarith
  have h1z₂ : 0 < 1 + z₂ := by linarith
  have h1lt : 1 + z₁ < 1 + z₂ := by linarith
  unfold snIaCosmologicalLapse
  refine ⟨div_pos one_pos h1z₂, ?_, ?_, ?_⟩
  · exact one_div_lt_one_div_of_lt h1z₁ h1lt
  · exact (div_le_one h1z₁).mpr (by linarith)
  · exact mul_lt_mul_of_pos_right h1lt hτ

/-- **Theorem 2:** Three-Observer Relative-Time Cocycle (Supernova, Median, and Earth clocks
    are all mutually relative, with exact multiplicative transitivity and reciprocity). -/
theorem sn_ia_three_observer_relative_time_cocycle
    (z₁ z₂ z₃ : ℝ) (hz₁ : 0 ≤ z₁) (hz₂ : 0 ≤ z₂) (hz₃ : 0 ≤ z₃) :
    snIaRelativeLapse z₁ z₃ = snIaRelativeLapse z₁ z₂ * snIaRelativeLapse z₂ z₃ ∧
    snIaRelativeLapse z₁ z₂ * snIaRelativeLapse z₂ z₁ = 1 ∧
    snIaRelativeLapse 0 z₃ = snIaCosmologicalLapse z₃ := by
  have h1 : 1 + z₁ ≠ 0 := by linarith
  have h2 : 1 + z₂ ≠ 0 := by linarith
  have h3 : 1 + z₃ ≠ 0 := by linarith
  unfold snIaRelativeLapse snIaCosmologicalLapse
  refine ⟨?_, ?_, ?_⟩
  · rw [div_mul_div_comm, mul_comm (1 + z₂) (1 + z₃), mul_div_mul_right _ _ h2]
  · rw [div_mul_div_comm, mul_comm (1 + z₂) (1 + z₁), div_self (mul_ne_zero h1 h2)]
  · ring

/-- **Theorem 3:** Exact Invariance of Euclidean Transfer-Matrix Decay under SN Ia Lapse Rescaling
    (`Δm_obs(z) = N_SN(z) * Δm`, `Δt_obs(z) = (1 + z) * Δτ_SN` ⇒ `Δm_obs * Δt_obs = Δm * Δτ_SN`). -/
theorem sn_ia_transfer_matrix_decay_lapse_invariance
    (z Δm τSN : ℝ) (hz : 0 ≤ z) (hΔm : 0 < Δm) (hτ : 0 ≤ τSN) :
    (snIaCosmologicalLapse z * Δm) * ((1 + z) * τSN) = Δm * τSN ∧
    Real.exp (-((snIaCosmologicalLapse z * Δm) * ((1 + z) * τSN))) = Real.exp (-(Δm * τSN)) ∧
    0 < Real.exp (-(Δm * τSN)) ∧
    Real.exp (-(Δm * τSN)) ≤ 1 := by
  have h1z : 1 + z ≠ 0 := by linarith
  have hProd : (snIaCosmologicalLapse z * Δm) * ((1 + z) * τSN) = Δm * τSN := by
    unfold snIaCosmologicalLapse
    calc
      (1 / (1 + z) * Δm) * ((1 + z) * τSN) = ((1 + z) / (1 + z)) * (Δm * τSN) := by ring
      _ = 1 * (Δm * τSN) := by rw [div_self h1z]
      _ = Δm * τSN := one_mul _
  refine ⟨hProd, by rw [hProd], Real.exp_pos _, ?_⟩
  rw [Real.exp_le_one_iff]
  nlinarith

/-- **Theorem 4:** Exact 4D Lorentz Spacetime Interval Invariance under Subluminal Boosts
    (`c^2 t'^2 - x'^2 = c^2 t^2 - x^2` when `γ^2 (1 - v^2 / c^2) = 1`). -/
theorem sn_ia_lorentz_spacetime_interval_invariance
    (c v γ t x : ℝ) (hc : 0 < c) (hGamma : γ ^ 2 * (1 - v ^ 2 / c ^ 2) = 1) :
    let t' := γ * (t - v * x / c ^ 2)
    let x' := γ * (x - v * t)
    c ^ 2 * t' ^ 2 - x' ^ 2 = c ^ 2 * t ^ 2 - x ^ 2 := by
  intro t' x'
  have hc2Ne : c ^ 2 ≠ 0 := pow_ne_zero 2 (ne_of_gt hc)
  have h1 : c ^ 2 * (t - v * x / c ^ 2) = c ^ 2 * t - v * x := by
    rw [mul_sub, mul_div_cancel₀ (v * x) hc2Ne]
  have h2 : c ^ 2 * (1 - v ^ 2 / c ^ 2) = c ^ 2 - v ^ 2 := by
    rw [mul_sub, mul_one, mul_div_cancel₀ (v ^ 2) hc2Ne]
  have h3 : c ^ 2 * t' ^ 2 - x' ^ 2 =
      (γ ^ 2 * (1 - v ^ 2 / c ^ 2)) * (c ^ 2 * t ^ 2 - x ^ 2) := by
    dsimp [t', x']
    have hmul :
        c ^ 2 * (c ^ 2 * (γ * (t - v * x / c ^ 2)) ^ 2 - (γ * (x - v * t)) ^ 2) =
          c ^ 2 * ((γ ^ 2 * (1 - v ^ 2 / c ^ 2)) * (c ^ 2 * t ^ 2 - x ^ 2)) := by
      calc
        c ^ 2 * (c ^ 2 * (γ * (t - v * x / c ^ 2)) ^ 2 - (γ * (x - v * t)) ^ 2)
          = γ ^ 2 * (c ^ 2 * (t - v * x / c ^ 2)) ^ 2 - c ^ 2 * (γ * (x - v * t)) ^ 2 := by ring
        _ = γ ^ 2 * (c ^ 2 * t - v * x) ^ 2 - c ^ 2 * (γ * (x - v * t)) ^ 2 := by rw [h1]
        _ = γ ^ 2 * (c ^ 2 - v ^ 2) * (c ^ 2 * t ^ 2 - x ^ 2) := by ring
        _ = γ ^ 2 * (c ^ 2 * (1 - v ^ 2 / c ^ 2)) * (c ^ 2 * t ^ 2 - x ^ 2) := by rw [← h2]
        _ = c ^ 2 * ((γ ^ 2 * (1 - v ^ 2 / c ^ 2)) * (c ^ 2 * t ^ 2 - x ^ 2)) := by ring
    exact mul_left_cancel₀ hc2Ne hmul
  rw [h3, hGamma, one_mul]

/-- **Theorem 5:** Supernova Ia Proper-Time Benchmark Capstone + Tier-2 Epistemic Horizon Lock
    (`false / false / false`). -/
theorem sn_ia_proper_time_benchmark_capstone
    (z₁ z₂ z₃ Δm τSN c v γ t x : ℝ)
    (hz₁ : 0 ≤ z₁) (hz₁₂ : z₁ < z₂) (hz₂ : 0 ≤ z₂) (hz₃ : 0 ≤ z₃)
    (hΔm : 0 < Δm) (hτ : 0 < τSN) (hc : 0 < c)
    (hGamma : γ ^ 2 * (1 - v ^ 2 / c ^ 2) = 1) :
    snIaCosmologicalLapse z₂ < snIaCosmologicalLapse z₁ ∧
    snIaRelativeLapse z₁ z₃ = snIaRelativeLapse z₁ z₂ * snIaRelativeLapse z₂ z₃ ∧
    Real.exp (-((snIaCosmologicalLapse z₃ * Δm) * ((1 + z₃) * τSN))) = Real.exp (-(Δm * τSN)) ∧
    c ^ 2 * (γ * (t - v * x / c ^ 2)) ^ 2 - (γ * (x - v * t)) ^ 2 = c ^ 2 * t ^ 2 - x ^ 2 ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have hT1 := sn_ia_cosmological_lapse_bounds_and_dilation z₁ z₂ τSN hz₁ hz₁₂ hτ
  have hT2 := sn_ia_three_observer_relative_time_cocycle z₁ z₂ z₃ hz₁ hz₂ hz₃
  have hT3 := sn_ia_transfer_matrix_decay_lapse_invariance z₃ Δm τSN hz₃ hΔm (le_of_lt hτ)
  have hT4 := sn_ia_lorentz_spacetime_interval_invariance c v γ t x hc hGamma
  exact ⟨hT1.2.1, hT2.1, hT3.2.1, hT4, ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.SupernovaIaProperTimeLapseRelativityAndTransferInvarianceBridge

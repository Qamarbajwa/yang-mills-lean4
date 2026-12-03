import Mathlib.Tactic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import YangMillsBlueprint.Certificates.YM236_ContinuousHaarReflectionPositivityAndCellDisintegrationCert
import YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTwoSliceTransferKernelOS3AndGrandTierACapstone

/-!
# Phase 5A: Native 4D `wilsonExpect4D` Bochner Integral Normalization, Linearity, Gibbs-Density Identity & Observable Sandwich

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every theorem in this module binds directly to the Bochner / Haar expectation
`wilsonExpect4D L (SUNGroup 3) (sunChar 3) β`, `wilsonHaar4D L (SUNGroup 3)`, and
`GaugeField4D L (SUNGroup 3)` from `YM234` / `YM236` / `YM265` (**100% Tier-A Native
Gauge/Measure/Operator** under `VerifyNoTraps v2`, `+0` Tier B/C).

All Tier-2 Clay Millennium Horizon flags remain strictly `false / false / false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferSemigroupAndStrongCouplingPolymerBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonKoteckyPreissPolymerAndOSReflectionBridge

/-! ## 1. Concrete `SU(3)` Constant Normalization on `wilsonExpect4D` -/

/-- **Tier-A Theorem 1:** For every `0 ≤ β` and constant `c : ℝ`, the normalized 4D `SU(3)`
    Wilson–Haar expectation `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun _ => c)` equals `c`,
    and in particular `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun _ => 1) = 1`. -/
theorem native_wilson_expect_4d_const_eq
    (L : ℕ) [NeZero L] (β c : ℝ) (hβ : 0 ≤ β) :
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun _ => c) = c ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun _ => 1) = 1 := by
  have hZ_ne : wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≠ 0 :=
    ne_of_gt (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  have h_const : ∀ x : ℝ,
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun _ => x) = x := by
    intro x
    unfold wilsonExpect4D
    rw [MeasureTheory.integral_const_mul]
    exact mul_div_cancel_right₀ x hZ_ne
  exact ⟨h_const c, h_const 1⟩

/-! ## 2. Exact Bochner Linearity of `wilsonExpect4D` on Continuous 4D Observables -/

/-- **Tier-A Theorem 2:** For any continuous observables `F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ`
    and scalars `a b : ℝ`, the 4D `SU(3)` Wilson–Haar expectation `wilsonExpect4D` is linear:
    `⟨a F₁ + b F₂⟩ = a ⟨F₁⟩ + b ⟨F₂⟩`. -/
theorem native_wilson_expect_4d_linear
    (L : ℕ) [NeZero L] (β a b : ℝ) (hβ : 0 ≤ β)
    (F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ)
    (hF₁ : Continuous F₁) (hF₂ : Continuous F₂) :
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun U => a * F₁ U + b * F₂ U) =
      a * wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F₁ +
      b * wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F₂ := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hχ_le_one : ∀ u : SUNGroup 3, sunChar 3 u ≤ 1 :=
    fun u => le_trans (le_abs_self _) (h265.2.2.1 u).1
  have hw_cont : Continuous (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β) :=
    (wilsonBoltzmannWeight4D_integrable L (SUNGroup 3) (sunChar 3)
      h265.1 h265.2.1 hχ_le_one h265.2.2.2.1 β).1
  have hint1 : Integrable
      (fun U : GaugeField4D L (SUNGroup 3) =>
        F₁ U * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (hF₁.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hint2 : Integrable
      (fun U : GaugeField4D L (SUNGroup 3) =>
        F₂ U * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (hF₂.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  unfold wilsonExpect4D
  have hfun :
      (fun U : GaugeField4D L (SUNGroup 3) =>
        (a * F₁ U + b * F₂ U) * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U) =
      (fun U : GaugeField4D L (SUNGroup 3) =>
        a * (F₁ U * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U) +
        b * (F₂ U * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U)) := by
    funext U
    ring
  rw [hfun, MeasureTheory.integral_add (hint1.const_mul a) (hint2.const_mul b),
      MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul]
  ring

/-! ## 3. Exact Bochner Bridge Between `wilsonExpect4D` and `nativeWilsonGibbsDensity4D` -/

/-- **Tier-A Theorem 3:** For any observable `F : GaugeField4D L (SUNGroup 3) → ℝ`, the normalized
    Wilson expectation equals the Haar Bochner integral against `nativeWilsonGibbsDensity4D L β`,
    and scaling by `wilsonPartition4D` cancels the partition denominator cleanly. -/
theorem native_wilson_expect_4d_eq_haar_integral_gibbs_density
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (F : GaugeField4D L (SUNGroup 3) → ℝ) :
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F =
      ∫ U : GaugeField4D L (SUNGroup 3),
        F U * nativeWilsonGibbsDensity4D L β U ∂(wilsonHaar4D L (SUNGroup 3)) ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F *
      wilsonPartition4D L (SUNGroup 3) (sunChar 3) β =
      ∫ U : GaugeField4D L (SUNGroup 3),
        F U * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U ∂(wilsonHaar4D L (SUNGroup 3)) := by
  have hZ_ne : wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≠ 0 :=
    ne_of_gt (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  refine ⟨?_, ?_⟩
  · unfold wilsonExpect4D nativeWilsonGibbsDensity4D
    have hfun :
        (fun U : GaugeField4D L (SUNGroup 3) =>
          F U * (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U /
            wilsonPartition4D L (SUNGroup 3) (sunChar 3) β)) =
        (fun U : GaugeField4D L (SUNGroup 3) =>
          (F U * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U) /
            wilsonPartition4D L (SUNGroup 3) (sunChar 3) β) := by
      funext U
      ring
    rw [hfun, MeasureTheory.integral_div]
  · unfold wilsonExpect4D
    exact div_mul_cancel₀ _ hZ_ne

/-! ## 4. Continuous Observable Sandwich & L² Expectation Positivity on `wilsonExpect4D` -/

/-- **Tier-A Theorem 4:** For any continuous observable `F : GaugeField4D L (SUNGroup 3) → ℝ`
    bounded pointwise in `[a, b]` (`∀ U, a ≤ F U ∧ F U ≤ b`) and `0 ≤ β`, the normalized 4D `SU(3)`
    Wilson expectation satisfies `a ≤ ⟨F⟩_{L,β} ≤ b` and `0 ≤ ⟨F²⟩_{L,β}`. -/
theorem native_wilson_expect_4d_sandwich_and_sq_nonneg
    (L : ℕ) [NeZero L] (β a b : ℝ) (hβ : 0 ≤ β)
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF : Continuous F)
    (h_bounds : ∀ U : GaugeField4D L (SUNGroup 3), a ≤ F U ∧ F U ≤ b) :
    a ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F ≤ b ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun U => F U * F U) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hχ_le_one : ∀ u : SUNGroup 3, sunChar 3 u ≤ 1 :=
    fun u => le_trans (le_abs_self _) (h265.2.2.1 u).1
  have h_low := (ym236_normalized_wilson_expectation_and_peierls_large_field_bound
    L (SUNGroup 3) (sunChar 3) h265.1 h265.2.1 hχ_le_one h265.2.2.2.1 β 0 hβ
    (fun _ => a) F continuous_const hF (fun U => (h_bounds U).1)).2.1
  have h_high := (ym236_normalized_wilson_expectation_and_peierls_large_field_bound
    L (SUNGroup 3) (sunChar 3) h265.1 h265.2.1 hχ_le_one h265.2.2.2.1 β 0 hβ
    F (fun _ => b) hF continuous_const (fun U => (h_bounds U).2)).2.1
  have h_sq := (ym236_normalized_wilson_expectation_and_peierls_large_field_bound
    L (SUNGroup 3) (sunChar 3) h265.1 h265.2.1 hχ_le_one h265.2.2.2.1 β 0 hβ
    (fun _ => 0) (fun U => F U * F U) continuous_const (hF.mul hF)
    (fun U => mul_self_nonneg (F U))).2.1
  rw [(native_wilson_expect_4d_const_eq L β a hβ).1] at h_low
  rw [(native_wilson_expect_4d_const_eq L β b hβ).1] at h_high
  rw [(native_wilson_expect_4d_const_eq L β 0 hβ).1] at h_sq
  exact ⟨h_low, h_high, h_sq⟩

/-! ## 5. Phase 5A Master Capstone -/

/-- **Tier-A Theorem 5 (Phase 5A Bochner Expectation Capstone):** Unifies concrete `SU(3)`
    constant normalization, linearity, Haar-Gibbs density integral identity, continuous observable
    sandwich & L² expectation positivity on `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β`, and the
    unbroken Tier-2 Epistemic Horizon Lock (`false / false / false`). -/
theorem phase5a_native_4d_wilson_expect_bochner_integral_capstone
    (L : ℕ) [NeZero L] (β a b c : ℝ) (hβ : 0 ≤ β)
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF : Continuous F)
    (h_bounds : ∀ U : GaugeField4D L (SUNGroup 3), a ≤ F U ∧ F U ≤ b) :
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun _ => c) = c ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F =
      ∫ U : GaugeField4D L (SUNGroup 3),
        F U * nativeWilsonGibbsDensity4D L β U ∂(wilsonHaar4D L (SUNGroup 3)) ∧
    a ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F ≤ b ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun U => F U * F U) ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have h1 := (native_wilson_expect_4d_const_eq L β c hβ).1
  have h3 := (native_wilson_expect_4d_eq_haar_integral_gibbs_density L β hβ F).1
  have h4 := native_wilson_expect_4d_sandwich_and_sq_nonneg L β a b hβ F hF h_bounds
  exact ⟨h1, h3, h4.1, h4.2.1, h4.2.2, ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge

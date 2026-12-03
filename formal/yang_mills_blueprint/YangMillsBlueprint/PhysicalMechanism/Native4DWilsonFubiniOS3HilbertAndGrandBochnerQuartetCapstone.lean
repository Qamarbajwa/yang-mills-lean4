import Mathlib.Tactic
import YangMillsBlueprint.PhysicalMechanism.Native4DWilsonOSReflectionExpectationAndFubiniSliceBridge

/-!
# Phase 5D: Native 4D OS Reflection Gram Matrix Positivity, Integrated Mayer/Kotecký–Preiss Bochner Slack & Grand Bochner Quartet Capstone

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every declaration in this module explicitly binds `GaugeField4D L (SUNGroup 3)`,
`wilsonAction4D`, `wilsonBoltzmannWeight4D`, `wilsonPartition4D`, or
`wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` in its type signature
(**100% Tier-A Native Gauge/Measure/Operator** under `VerifyNoTraps v2`).

All Tier-2 Clay Millennium Horizon flags remain strictly `false / false / false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DWilsonFubiniOS3HilbertAndGrandBochnerQuartetCapstone

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferSemigroupAndStrongCouplingPolymerBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTruncatedCorrelatorAndStrongCouplingPlaquetteMayerBound
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonKoteckyPreissPolymerAndOSReflectionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonOSReflectionExpectationAndFubiniSliceBridge

/-! ## 1. Native 4D Parameterized Linear-Combination OS Reflection Gram Positivity -/

/-- **Tier-A Theorem 1:** For `0 ≤ β`, arbitrary real weights `c₁ c₂ : ℝ`, and reflection-symmetric
    observables `F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ`, the linear combination
    `fun U => c₁ * F₁ U + c₂ * F₂ U` is reflection-symmetric and its integrated OS reflection
    Gram form is unconditionally non-negative (`≥ 0`) and equal to `⟨(c₁ F₁ + c₂ F₂)²⟩_{L,β}`. -/
theorem native_wilson_os_reflection_gram_linear_comb_nonneg_4d
    (L : ℕ) [NeZero L] (β c₁ c₂ : ℝ) (hβ : 0 ≤ β)
    (Θ : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ)
    (hΘ₁ : ∀ U : GaugeField4D L (SUNGroup 3), F₁ (Θ U) = F₁ U)
    (hΘ₂ : ∀ U : GaugeField4D L (SUNGroup 3), F₂ (Θ U) = F₂ U) :
    (∀ U : GaugeField4D L (SUNGroup 3),
      (fun W => c₁ * F₁ W + c₂ * F₂ W) (Θ U) = (fun W => c₁ * F₁ W + c₂ * F₂ W) U) ∧
    nativeWilsonOSReflectionExpect4D L β Θ
      (fun U => c₁ * F₁ U + c₂ * F₂ U)
      (fun U => c₁ * F₁ U + c₂ * F₂ U) =
        wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
          (fun U => (c₁ * F₁ U + c₂ * F₂ U) ^ 2) ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (fun U => c₁ * F₁ U + c₂ * F₂ U)
      (fun U => c₁ * F₁ U + c₂ * F₂ U) := by
  have h_comb : ∀ U : GaugeField4D L (SUNGroup 3),
      (fun W => c₁ * F₁ W + c₂ * F₂ W) (Θ U) = (fun W => c₁ * F₁ W + c₂ * F₂ W) U := by
    intro U
    dsimp
    rw [hΘ₁ U, hΘ₂ U]
  have h_base :=
    native_wilson_os_reflection_expect_4d_kernel_integral_and_nonneg
      L β hβ Θ (fun W => c₁ * F₁ W + c₂ * F₂ W) h_comb
  have h_sq_eq :
      (fun U : GaugeField4D L (SUNGroup 3) =>
        (c₁ * F₁ U + c₂ * F₂ U) * (c₁ * F₁ U + c₂ * F₂ U)) =
      (fun U : GaugeField4D L (SUNGroup 3) =>
        (c₁ * F₁ U + c₂ * F₂ U) ^ 2) := by
    funext U
    ring
  refine ⟨h_comb, ?_, h_base.2.2⟩
  rw [h_base.2.1, h_sq_eq]

/-! ## 2. Native 4D Integrated Strong-Coupling Linear Mayer Slack Non-Negativity -/

/-- **Tier-A Theorem 2:** For `0 ≤ β`, the Bochner expectation of the absolute Mayer polymer
    activity `|nativeWilsonMayerActivity4D L β U|` and the linear strong-coupling action slack
    `wilsonAction4D L (sunChar 3) β U - |nativeWilsonMayerActivity4D L β U|` under
    `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` are both unconditionally non-negative (`≥ 0`). -/
theorem native_wilson_expect_4d_mayer_abs_and_linear_action_slack_nonneg
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U => |nativeWilsonMayerActivity4D L β U|) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U =>
        wilsonAction4D L (sunChar 3) β U -
          |nativeWilsonMayerActivity4D L β U|) := by
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  constructor
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg (abs_nonneg _) (le_of_lt (Real.exp_pos _))
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    have h_lin := (native_wilson_mayer_activity_4d_linear_action_bound L β hβ U).2
    have h_sub : 0 ≤ wilsonAction4D L (sunChar 3) β U -
        |nativeWilsonMayerActivity4D L β U| := sub_nonneg.mpr h_lin
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg h_sub (le_of_lt (Real.exp_pos _))

/-! ## 3. Native 4D Integrated Kotecký–Preiss Polymer Expectation & Damping Slack -/

/-- Integrated Kotecký–Preiss exponentially damped polymer expectation under
    `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β`. -/
noncomputable def nativeWilsonKoteckyPreissExpect4D
    (L : ℕ) [NeZero L] (β α : ℝ) : ℝ :=
  wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
    (nativeWilsonKoteckyPreissWeight4D L β α)

/-- **Tier-A Theorem 3:** For `0 ≤ β` and any damping parameter `α : ℝ`, the integrated
    Kotecký–Preiss polymer expectation `nativeWilsonKoteckyPreissExpect4D L β α` and the
    integrated Kotecký–Preiss action-damping slack are unconditionally non-negative (`≥ 0`). -/
theorem native_wilson_kotecky_preiss_expect_and_action_slack_nonneg_4d
    (L : ℕ) [NeZero L] (β α : ℝ) (hβ : 0 ≤ β) :
    0 ≤ nativeWilsonKoteckyPreissExpect4D L β α ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U =>
        wilsonAction4D L (sunChar 3) β U * Real.exp α -
          nativeWilsonKoteckyPreissWeight4D L β α U) := by
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  constructor
  · unfold nativeWilsonKoteckyPreissExpect4D wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    unfold nativeWilsonKoteckyPreissWeight4D wilsonBoltzmannWeight4D
    have h_kp_pos : 0 ≤ |nativeWilsonMayerActivity4D L β U| * Real.exp α :=
      mul_nonneg (abs_nonneg _) (le_of_lt (Real.exp_pos α))
    exact mul_nonneg h_kp_pos (le_of_lt (Real.exp_pos _))
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    have h_lin := (native_wilson_mayer_activity_4d_linear_action_bound L β hβ U).2
    have h_prod :
        nativeWilsonKoteckyPreissWeight4D L β α U ≤
          wilsonAction4D L (sunChar 3) β U * Real.exp α := by
      unfold nativeWilsonKoteckyPreissWeight4D
      exact mul_le_mul_of_nonneg_right h_lin (le_of_lt (Real.exp_pos α))
    have h_sub :
        0 ≤ wilsonAction4D L (sunChar 3) β U * Real.exp α -
          nativeWilsonKoteckyPreissWeight4D L β α U := sub_nonneg.mpr h_prod
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg h_sub (le_of_lt (Real.exp_pos _))

/-! ## 4. Native 4D Integrated Gibbs-Density Boost Slack Non-Negativity -/

/-- **Tier-A Theorem 4:** For `0 ≤ β`, the Bochner expectation of the Gibbs normalization boost
    excess `nativeWilsonGibbsDensity4D L β U - wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U`
    under `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` is unconditionally non-negative (`≥ 0`). -/
theorem native_wilson_expect_4d_gibbs_density_boost_slack_nonneg
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U =>
        nativeWilsonGibbsDensity4D L β U -
          wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U) := by
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  unfold wilsonExpect4D
  apply div_nonneg _ (le_of_lt hZ_pos)
  apply integral_nonneg
  intro U
  have h_boost :=
    (native_wilson_gibbs_density_4d_pos_boost_and_gauge_invariant
      L β hβ U (fun _ => 1)).2.1
  have h_sub :
      0 ≤ nativeWilsonGibbsDensity4D L β U -
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U :=
    sub_nonneg.mpr h_boost
  unfold wilsonBoltzmannWeight4D
  exact mul_nonneg h_sub (le_of_lt (Real.exp_pos _))

/-! ## 5. Grand Phase 5A–5D Constructive Native Bochner-Integral Quartet Capstone -/

/-- **Tier-A Theorem 5 (Grand Phase 5A–5D Bochner-Integral Quartet Capstone):**
    Unifies Phases 5A–5D (constant normalization, action susceptibility, parameterized
    `(c₁ F₁ + c₂ F₂)` OS reflection Gram positivity, integrated Mayer linear slack, integrated
    Kotecký–Preiss polymer expectation, Gibbs boost slack, and connected OS reflection covariance
    symmetry) alongside the unbroken Tier-2 Epistemic Horizon Lock (`false / false / false`). -/
theorem phase5d_grand_native_4d_wilson_bochner_integral_quartet_capstone
    (L : ℕ) [NeZero L] (β α c₁ c₂ : ℝ) (hβ : 0 ≤ β)
    (Θ : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ)
    (hΘ₁ : ∀ U : GaugeField4D L (SUNGroup 3), F₁ (Θ U) = F₁ U)
    (hΘ₂ : ∀ U : GaugeField4D L (SUNGroup 3), F₂ (Θ U) = F₂ U) :
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun _ => (1 : ℝ)) = 1 ∧
    0 ≤ nativeWilsonActionSusceptibility4D L β ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (fun U => c₁ * F₁ U + c₂ * F₂ U)
      (fun U => c₁ * F₁ U + c₂ * F₂ U) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U =>
        wilsonAction4D L (sunChar 3) β U -
          |nativeWilsonMayerActivity4D L β U|) ∧
    0 ≤ nativeWilsonKoteckyPreissExpect4D L β α ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U =>
        nativeWilsonGibbsDensity4D L β U -
          wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U) ∧
    nativeWilsonOSConnectedCov4D L β Θ F₁ F₂ =
      nativeWilsonOSConnectedCov4D L β Θ F₂ F₁ ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  refine ⟨(native_wilson_expect_4d_const_eq L β 1 hβ).2,
          (native_wilson_action_susceptibility_and_second_moment_nonneg_4d L β hβ).1,
          (native_wilson_os_reflection_gram_linear_comb_nonneg_4d L β c₁ c₂ hβ Θ F₁ F₂ hΘ₁ hΘ₂).2.2,
          (native_wilson_expect_4d_mayer_abs_and_linear_action_slack_nonneg L β hβ).2,
          (native_wilson_kotecky_preiss_expect_and_action_slack_nonneg_4d L β α hβ).1,
          native_wilson_expect_4d_gibbs_density_boost_slack_nonneg L β hβ,
          (native_wilson_os_connected_cov_4d_symm_and_zero L β hβ Θ F₁ F₂ hΘ₁ hΘ₂).2.1,
          ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DWilsonFubiniOS3HilbertAndGrandBochnerQuartetCapstone

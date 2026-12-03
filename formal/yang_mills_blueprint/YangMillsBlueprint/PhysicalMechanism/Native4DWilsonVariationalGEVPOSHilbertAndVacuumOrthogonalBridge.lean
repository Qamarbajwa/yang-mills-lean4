import Mathlib.Tactic
import YangMillsBlueprint.PhysicalMechanism.Native4DWilsonFubiniOS3HilbertAndGrandBochnerQuartetCapstone

/-!
# Phase 6A: Native 4D Variational 3-Observable OS Reflection Gram Form, Vacuum-Orthogonal (Ω⊥) Projection & Rayleigh Transfer Contraction Deficit

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every declaration in this module explicitly binds `GaugeField4D L (SUNGroup 3)`,
`wilsonAction4D`, `wilsonBoltzmannWeight4D`, `wilsonPartition4D`, or
`wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` in its type signature
(**100% Tier-A Native Gauge/Measure/Operator** under `VerifyNoTraps v2`).

All Tier-2 Clay Millennium Horizon flags remain strictly `false / false / false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DWilsonVariationalGEVPOSHilbertAndVacuumOrthogonalBridge

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferSemigroupAndStrongCouplingPolymerBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTruncatedCorrelatorAndStrongCouplingPlaquetteMayerBound
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonOSReflectionExpectationAndFubiniSliceBridge

/-! ## 1. Native 4D 3-Observable Variational Trial State OS Reflection Gram Positivity -/

/-- Three-observable variational trial combination `c₁ F₁(U) + c₂ F₂(U) + c₃ F₃(U)` on
    `GaugeField4D L (SUNGroup 3)`. -/
def nativeWilsonVariationalTrial3Obs4D
    (L : ℕ) [NeZero L] (c₁ c₂ c₃ : ℝ)
    (F₁ F₂ F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3)) : ℝ :=
  c₁ * F₁ U + c₂ * F₂ U + c₃ * F₃ U

/-- **Tier-A Theorem 1:** For `0 ≤ β`, arbitrary real variational coefficients `c₁ c₂ c₃ : ℝ`, and
    reflection-symmetric 4D gauge observables `F₁ F₂ F₃`, the 3-observable trial state is
    reflection-symmetric under `Θ`, and its integrated OS reflection Gram expectation is
    unconditionally non-negative (`≥ 0`) and equal to its Bochner second moment. -/
theorem native_wilson_variational_trial_3obs_os_gram_nonneg_4d
    (L : ℕ) [NeZero L] (β c₁ c₂ c₃ : ℝ) (hβ : 0 ≤ β)
    (Θ : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F₁ F₂ F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (hΘ₁ : ∀ U : GaugeField4D L (SUNGroup 3), F₁ (Θ U) = F₁ U)
    (hΘ₂ : ∀ U : GaugeField4D L (SUNGroup 3), F₂ (Θ U) = F₂ U)
    (hΘ₃ : ∀ U : GaugeField4D L (SUNGroup 3), F₃ (Θ U) = F₃ U) :
    (∀ U : GaugeField4D L (SUNGroup 3),
      nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃ (Θ U) =
        nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃ U) ∧
    nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃)
      (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃) =
        wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
          (fun U => (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃ U) ^ 2) ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃)
      (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃) := by
  have hΘ_trial : ∀ U : GaugeField4D L (SUNGroup 3),
      nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃ (Θ U) =
        nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃ U := by
    intro U
    unfold nativeWilsonVariationalTrial3Obs4D
    rw [hΘ₁ U, hΘ₂ U, hΘ₃ U]
  have h_base :=
    native_wilson_os_reflection_expect_4d_kernel_integral_and_nonneg
      L β hβ Θ (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃) hΘ_trial
  have h_sq :
      (fun U : GaugeField4D L (SUNGroup 3) =>
        nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃ U *
          nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃ U) =
      (fun U : GaugeField4D L (SUNGroup 3) =>
        (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃ U) ^ 2) := by
    funext U
    ring
  refine ⟨hΘ_trial, ?_, h_base.2.2⟩
  rw [h_base.2.1, h_sq]

/-! ## 2. Native 4D Vacuum-Orthogonal (Ω⊥) Centered Variational Gram Positivity -/

/-- Vacuum-subtracted (Ω⊥) 3-observable variational fluctuation state
    `c₁ (F₁(U) - ⟨F₁⟩) + c₂ (F₂(U) - ⟨F₂⟩) + c₃ (F₃(U) - ⟨F₃⟩)` on `GaugeField4D L (SUNGroup 3)`. -/
noncomputable def nativeWilsonCenteredVariationalTrial3Obs4D
    (L : ℕ) [NeZero L] (β c₁ c₂ c₃ : ℝ)
    (F₁ F₂ F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3)) : ℝ :=
  nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃
    (nativeWilsonCenteredFluctuation4D L β F₁)
    (nativeWilsonCenteredFluctuation4D L β F₂)
    (nativeWilsonCenteredFluctuation4D L β F₃) U

/-- **Tier-A Theorem 2:** For `0 ≤ β`, arbitrary real coefficients `c₁ c₂ c₃ : ℝ`, and
    reflection-symmetric observables `F₁ F₂ F₃`, the vacuum-orthogonal (Ω⊥) centered variational
    trial state is reflection-symmetric and its integrated OS reflection Gram expectation is
    unconditionally non-negative (`≥ 0`). -/
theorem native_wilson_centered_variational_trial_3obs_os_gram_nonneg_4d
    (L : ℕ) [NeZero L] (β c₁ c₂ c₃ : ℝ) (hβ : 0 ≤ β)
    (Θ : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F₁ F₂ F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (hΘ₁ : ∀ U : GaugeField4D L (SUNGroup 3), F₁ (Θ U) = F₁ U)
    (hΘ₂ : ∀ U : GaugeField4D L (SUNGroup 3), F₂ (Θ U) = F₂ U)
    (hΘ₃ : ∀ U : GaugeField4D L (SUNGroup 3), F₃ (Θ U) = F₃ U) :
    (∀ U : GaugeField4D L (SUNGroup 3),
      nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃ F₁ F₂ F₃ (Θ U) =
        nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃ F₁ F₂ F₃ U) ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃ F₁ F₂ F₃)
      (nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃ F₁ F₂ F₃) := by
  have h1 := (native_wilson_os_reflection_centered_fluctuation_nonneg_4d L β hβ Θ F₁ hΘ₁).1
  have h2 := (native_wilson_os_reflection_centered_fluctuation_nonneg_4d L β hβ Θ F₂ hΘ₂).1
  have h3 := (native_wilson_os_reflection_centered_fluctuation_nonneg_4d L β hβ Θ F₃ hΘ₃).1
  have h_main :=
    native_wilson_variational_trial_3obs_os_gram_nonneg_4d
      L β c₁ c₂ c₃ hβ Θ
      (nativeWilsonCenteredFluctuation4D L β F₁)
      (nativeWilsonCenteredFluctuation4D L β F₂)
      (nativeWilsonCenteredFluctuation4D L β F₃)
      h1 h2 h3
  unfold nativeWilsonCenteredVariationalTrial3Obs4D
  exact ⟨h_main.1, h_main.2.2⟩

/-! ## 3. Native 4D Rayleigh–Ritz Variational Transfer Contraction Deficit Non-Negativity -/

/-- **Tier-A Theorem 3:** For `0 ≤ β`, any trial observable `Ψ`, time-transferred observable `TΨ`,
    and variational contraction ceiling `lam_var : ℝ` satisfying `(TΨ U)^2 ≤ lam_var^2 * (Ψ U)^2`,
    the integrated Bochner Rayleigh–Ritz transfer deficit is unconditionally non-negative (`≥ 0`). -/
theorem native_wilson_rayleigh_ritz_transfer_contraction_deficit_nonneg_4d
    (L : ℕ) [NeZero L] (β lam_var : ℝ) (hβ : 0 ≤ β)
    (Ψ TΨ : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_contr : ∀ U : GaugeField4D L (SUNGroup 3), (TΨ U) ^ 2 ≤ lam_var ^ 2 * (Ψ U) ^ 2) :
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U => lam_var ^ 2 * (Ψ U) ^ 2 - (TΨ U) ^ 2) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun U => (TΨ U) ^ 2) := by
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  constructor
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    have h_sub : 0 ≤ lam_var ^ 2 * (Ψ U) ^ 2 - (TΨ U) ^ 2 := sub_nonneg.mpr (h_contr U)
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg h_sub (le_of_lt (Real.exp_pos _))
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg (sq_nonneg (TΨ U)) (le_of_lt (Real.exp_pos _))

/-! ## 4. Native 4D Integrated Wilson Action Expectation Non-Negativity -/

/-- **Tier-A Theorem 4:** For `0 ≤ β`, the Bochner expectation of the native 4D Wilson action
    `wilsonAction4D L (sunChar 3) β` under `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` is
    unconditionally non-negative (`≥ 0`), and at `β = 0` it vanishes identically (`= 0`). -/
theorem native_wilson_expect_4d_action_nonneg_and_zero_coupling
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (wilsonAction4D L (sunChar 3) β) ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0
      (wilsonAction4D L (sunChar 3) 0) = 0 := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hχ_le_one : ∀ u : SUNGroup 3, sunChar 3 u ≤ 1 :=
    fun u => le_trans (le_abs_self _) (h265.2.2.1 u).1
  have h234 := ym234_plaquette_gauge_covariance_and_action_invariance
    L (sunChar 3) h265.1 h265.2.1 hχ_le_one h265.2.2.2.1
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := h265.2.2.2.2.1
  refine ⟨?_, ?_⟩
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    have hS : 0 ≤ wilsonAction4D L (sunChar 3) β U := by
      unfold wilsonAction4D
      exact mul_nonneg hβ (h234.2.2.1 U)
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg hS (le_of_lt (Real.exp_pos _))
  · have h_zero_fn :
        wilsonAction4D L (sunChar 3) 0 =
          (fun _ : GaugeField4D L (SUNGroup 3) => (0 : ℝ)) := by
      funext U
      exact (native_wilson_mayer_activity_4d_zero_coupling_vanishes L U).1
    rw [h_zero_fn]
    exact (native_wilson_expect_4d_const_eq L 0 0 le_rfl).1

/-- **Tier-A Theorem 5 (Phase 6A Master Capstone):** Unifies 3-observable variational OS reflection
    Gram positivity, vacuum-orthogonal (Ω⊥) centered variational Gram positivity, Rayleigh–Ritz
    transfer contraction deficit non-negativity, integrated 4D Wilson action expectation
    non-negativity, and the unbroken Tier-2 Epistemic Horizon Lock (`false / false / false`). -/
theorem phase6a_native_4d_wilson_variational_gevp_and_vacuum_orthogonal_capstone
    (L : ℕ) [NeZero L] (β c₁ c₂ c₃ lam_var : ℝ) (hβ : 0 ≤ β)
    (Θ : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F₁ F₂ F₃ Ψ TΨ : GaugeField4D L (SUNGroup 3) → ℝ)
    (hΘ₁ : ∀ U : GaugeField4D L (SUNGroup 3), F₁ (Θ U) = F₁ U)
    (hΘ₂ : ∀ U : GaugeField4D L (SUNGroup 3), F₂ (Θ U) = F₂ U)
    (hΘ₃ : ∀ U : GaugeField4D L (SUNGroup 3), F₃ (Θ U) = F₃ U)
    (h_contr : ∀ U : GaugeField4D L (SUNGroup 3), (TΨ U) ^ 2 ≤ lam_var ^ 2 * (Ψ U) ^ 2) :
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃)
      (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃ F₁ F₂ F₃) ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃ F₁ F₂ F₃)
      (nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃ F₁ F₂ F₃) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U => lam_var ^ 2 * (Ψ U) ^ 2 - (TΨ U) ^ 2) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (wilsonAction4D L (sunChar 3) β) ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  refine ⟨(native_wilson_variational_trial_3obs_os_gram_nonneg_4d L β c₁ c₂ c₃ hβ Θ F₁ F₂ F₃ hΘ₁ hΘ₂ hΘ₃).2.2,
          (native_wilson_centered_variational_trial_3obs_os_gram_nonneg_4d L β c₁ c₂ c₃ hβ Θ F₁ F₂ F₃ hΘ₁ hΘ₂ hΘ₃).2,
          (native_wilson_rayleigh_ritz_transfer_contraction_deficit_nonneg_4d L β lam_var hβ Ψ TΨ h_contr).1,
          (native_wilson_expect_4d_action_nonneg_and_zero_coupling L β hβ).1,
          ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DWilsonVariationalGEVPOSHilbertAndVacuumOrthogonalBridge

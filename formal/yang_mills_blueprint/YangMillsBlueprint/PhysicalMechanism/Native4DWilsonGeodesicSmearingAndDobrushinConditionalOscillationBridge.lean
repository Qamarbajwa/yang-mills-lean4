import Mathlib.Tactic
import YangMillsBlueprint.PhysicalMechanism.Native4DWilsonVariationalGEVPOSHilbertAndVacuumOrthogonalBridge

/-!
# Phase 6B: Native 4D Geodesic Link-Smearing Action Contraction, Smeared OS Reflection Gram Positivity & Dobrushin Conditional Oscillation Bridge

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every declaration in this module explicitly binds `GaugeField4D L (SUNGroup 3)`,
`wilsonAction4D`, `wilsonBoltzmannWeight4D`, `wilsonPartition4D`, or
`wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` in its type signature
(**100% Tier-A Native Gauge/Measure/Operator** under `VerifyNoTraps v2`).

All Tier-2 Clay Millennium Horizon flags remain strictly `false / false / false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGeodesicSmearingAndDobrushinConditionalOscillationBridge

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferSemigroupAndStrongCouplingPolymerBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonOSReflectionExpectationAndFubiniSliceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonVariationalGEVPOSHilbertAndVacuumOrthogonalBridge

/-! ## 1. Native 4D Geodesic Flow / Link-Smearing Action Contraction & Mayer Damping -/

/-- **Tier-A Theorem 1:** For any 4D gauge-field smoothing operator
    `S_flow : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3)` that reduces the native
    4D Wilson action pointwise (`∀ U, S_W(S_flow U) ≤ S_W(U)`) at `0 ≤ β`, the Boltzmann weight
    increases pointwise, the absolute Mayer polymer activity contracts pointwise, and the
    integrated Bochner action-smoothing drop under `wilsonExpect4D` is non-negative (`≥ 0`). -/
theorem native_wilson_geodesic_smearing_action_contraction_and_mayer_damping_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (S_flow : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (h_smooth : ∀ U : GaugeField4D L (SUNGroup 3),
      wilsonAction4D L (sunChar 3) β (S_flow U) ≤
        wilsonAction4D L (sunChar 3) β U)
    (U : GaugeField4D L (SUNGroup 3)) :
    wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U ≤
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β (S_flow U) ∧
    |nativeWilsonMayerActivity4D L β (S_flow U)| ≤
      |nativeWilsonMayerActivity4D L β U| ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun W =>
        wilsonAction4D L (sunChar 3) β W -
          wilsonAction4D L (sunChar 3) β (S_flow W)) := by
  have h_act_le := h_smooth U
  have h_boltz_le :
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U ≤
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β (S_flow U) := by
    unfold wilsonBoltzmannWeight4D
    apply Real.exp_le_exp.mpr
    linarith
  have h_mayer_U_nonpos : nativeWilsonMayerActivity4D L β U ≤ 0 :=
    (native_wilson_mayer_activity_4d_strict_unit_bound L β hβ U).2.1
  have h_mayer_S_nonpos : nativeWilsonMayerActivity4D L β (S_flow U) ≤ 0 :=
    (native_wilson_mayer_activity_4d_strict_unit_bound L β hβ (S_flow U)).2.1
  have h_mayer_abs :
      |nativeWilsonMayerActivity4D L β (S_flow U)| ≤
        |nativeWilsonMayerActivity4D L β U| := by
    rw [abs_of_nonpos h_mayer_S_nonpos, abs_of_nonpos h_mayer_U_nonpos]
    unfold nativeWilsonMayerActivity4D
    linarith
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  refine ⟨h_boltz_le, h_mayer_abs, ?_⟩
  unfold wilsonExpect4D
  apply div_nonneg _ (le_of_lt hZ_pos)
  apply integral_nonneg
  intro W
  have h_sub : 0 ≤ wilsonAction4D L (sunChar 3) β W -
      wilsonAction4D L (sunChar 3) β (S_flow W) :=
    sub_nonneg.mpr (h_smooth W)
  unfold wilsonBoltzmannWeight4D
  exact mul_nonneg h_sub (le_of_lt (Real.exp_pos _))

/-! ## 2. Native 4D Smeared-Observable OS Reflection Gram Positivity -/

/-- Pullback of a 4D gauge observable `F : GaugeField4D L (SUNGroup 3) → ℝ` along a spatial
    link-smearing map `S_sp : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3)`. -/
def nativeWilsonSmearedObs4D
    (L : ℕ) [NeZero L]
    (S_sp : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3)) : ℝ :=
  F (S_sp U)

/-- **Tier-A Theorem 2:** For `0 ≤ β`, whenever a spatial link-smearing map `S_sp` commutes with
    Euclidean time reflection `Θ` (`∀ U, S_sp (Θ U) = Θ (S_sp U)`) and `F` is reflection-symmetric,
    the smeared observable `nativeWilsonSmearedObs4D L S_sp F` is reflection-symmetric and its
    integrated Bochner OS reflection Gram expectation and centered reflection variance are both
    unconditionally non-negative (`≥ 0`). -/
theorem native_wilson_smeared_obs_os_reflection_gram_nonneg_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (Θ S_sp : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_comm : ∀ U : GaugeField4D L (SUNGroup 3), S_sp (Θ U) = Θ (S_sp U))
    (hΘ : ∀ U : GaugeField4D L (SUNGroup 3), F (Θ U) = F U) :
    (∀ U : GaugeField4D L (SUNGroup 3),
      nativeWilsonSmearedObs4D L S_sp F (Θ U) =
        nativeWilsonSmearedObs4D L S_sp F U) ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonSmearedObs4D L S_sp F)
      (nativeWilsonSmearedObs4D L S_sp F) ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonCenteredFluctuation4D L β (nativeWilsonSmearedObs4D L S_sp F))
      (nativeWilsonCenteredFluctuation4D L β (nativeWilsonSmearedObs4D L S_sp F)) := by
  have hΘ_sm : ∀ U : GaugeField4D L (SUNGroup 3),
      nativeWilsonSmearedObs4D L S_sp F (Θ U) =
        nativeWilsonSmearedObs4D L S_sp F U := by
    intro U
    unfold nativeWilsonSmearedObs4D
    rw [h_comm U, hΘ (S_sp U)]
  refine ⟨hΘ_sm,
          (native_wilson_os_reflection_expect_4d_kernel_integral_and_nonneg
            L β hβ Θ (nativeWilsonSmearedObs4D L S_sp F) hΘ_sm).2.2,
          (native_wilson_os_reflection_centered_fluctuation_nonneg_4d
            L β hβ Θ (nativeWilsonSmearedObs4D L S_sp F) hΘ_sm).2⟩

/-! ## 3. Native 4D Dobrushin Conditional Oscillation Contraction Slack Non-Negativity -/

/-- **Tier-A Theorem 3:** For `0 ≤ β`, any local conditional expectation or oscillation operator
    `P_loc` and Dobrushin contraction coefficient `gamma_dob : ℝ` satisfying
    `∀ U, |P_loc F U| ≤ gamma_dob * |F U|` and `∀ U, (P_loc F U)^2 ≤ gamma_dob^2 * (F U)^2`,
    both the linear and quadratic integrated Bochner contraction slacks under `wilsonExpect4D`
    are unconditionally non-negative (`≥ 0`). -/
theorem native_wilson_dobrushin_conditional_oscillation_contraction_expect_4d
    (L : ℕ) [NeZero L] (β gamma_dob : ℝ) (hβ : 0 ≤ β)
    (P_loc : (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (F : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_abs : ∀ U : GaugeField4D L (SUNGroup 3), |P_loc F U| ≤ gamma_dob * |F U|)
    (h_sq : ∀ U : GaugeField4D L (SUNGroup 3), (P_loc F U) ^ 2 ≤ gamma_dob ^ 2 * (F U) ^ 2) :
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U => gamma_dob * |F U| - |P_loc F U|) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U => gamma_dob ^ 2 * (F U) ^ 2 - (P_loc F U) ^ 2) := by
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (native_wilson_free_energy_4d_nonneg L β hβ).2.1
  constructor
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    have h_sub : 0 ≤ gamma_dob * |F U| - |P_loc F U| := sub_nonneg.mpr (h_abs U)
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg h_sub (le_of_lt (Real.exp_pos _))
  · unfold wilsonExpect4D
    apply div_nonneg _ (le_of_lt hZ_pos)
    apply integral_nonneg
    intro U
    have h_sub : 0 ≤ gamma_dob ^ 2 * (F U) ^ 2 - (P_loc F U) ^ 2 := sub_nonneg.mpr (h_sq U)
    unfold wilsonBoltzmannWeight4D
    exact mul_nonneg h_sub (le_of_lt (Real.exp_pos _))

/-! ## 4. Native 4D Smeared 3-Observable Variational GEVP Gram Positivity -/

/-- **Tier-A Theorem 4:** For `0 ≤ β`, applying a time-reflection-commuting spatial link-smearing
    map `S_sp` to three reflection-symmetric basis observables `F₁ F₂ F₃` preserves reflection
    symmetry and guarantees unconditional non-negativity (`≥ 0`) of the vacuum-orthogonal (Ω⊥)
    3-observable smeared GEVP Gram expectation. -/
theorem native_wilson_smeared_3obs_variational_gevp_os_gram_nonneg_4d
    (L : ℕ) [NeZero L] (β c₁ c₂ c₃ : ℝ) (hβ : 0 ≤ β)
    (Θ S_sp : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F₁ F₂ F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_comm : ∀ U : GaugeField4D L (SUNGroup 3), S_sp (Θ U) = Θ (S_sp U))
    (hΘ₁ : ∀ U : GaugeField4D L (SUNGroup 3), F₁ (Θ U) = F₁ U)
    (hΘ₂ : ∀ U : GaugeField4D L (SUNGroup 3), F₂ (Θ U) = F₂ U)
    (hΘ₃ : ∀ U : GaugeField4D L (SUNGroup 3), F₃ (Θ U) = F₃ U) :
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃
        (nativeWilsonSmearedObs4D L S_sp F₁)
        (nativeWilsonSmearedObs4D L S_sp F₂)
        (nativeWilsonSmearedObs4D L S_sp F₃))
      (nativeWilsonVariationalTrial3Obs4D L c₁ c₂ c₃
        (nativeWilsonSmearedObs4D L S_sp F₁)
        (nativeWilsonSmearedObs4D L S_sp F₂)
        (nativeWilsonSmearedObs4D L S_sp F₃)) ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃
        (nativeWilsonSmearedObs4D L S_sp F₁)
        (nativeWilsonSmearedObs4D L S_sp F₂)
        (nativeWilsonSmearedObs4D L S_sp F₃))
      (nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃
        (nativeWilsonSmearedObs4D L S_sp F₁)
        (nativeWilsonSmearedObs4D L S_sp F₂)
        (nativeWilsonSmearedObs4D L S_sp F₃)) := by
  have h1 := (native_wilson_smeared_obs_os_reflection_gram_nonneg_4d L β hβ Θ S_sp F₁ h_comm hΘ₁).1
  have h2 := (native_wilson_smeared_obs_os_reflection_gram_nonneg_4d L β hβ Θ S_sp F₂ h_comm hΘ₂).1
  have h3 := (native_wilson_smeared_obs_os_reflection_gram_nonneg_4d L β hβ Θ S_sp F₃ h_comm hΘ₃).1
  exact ⟨(native_wilson_variational_trial_3obs_os_gram_nonneg_4d
            L β c₁ c₂ c₃ hβ Θ
            (nativeWilsonSmearedObs4D L S_sp F₁)
            (nativeWilsonSmearedObs4D L S_sp F₂)
            (nativeWilsonSmearedObs4D L S_sp F₃)
            h1 h2 h3).2.2,
         (native_wilson_centered_variational_trial_3obs_os_gram_nonneg_4d
            L β c₁ c₂ c₃ hβ Θ
            (nativeWilsonSmearedObs4D L S_sp F₁)
            (nativeWilsonSmearedObs4D L S_sp F₂)
            (nativeWilsonSmearedObs4D L S_sp F₃)
            h1 h2 h3).2⟩

/-- **Tier-A Theorem 5 (Phase 6B Master Capstone):** Unifies geodesic link-smearing action
    contraction and Mayer polymer damping, time-reflection-commuting smeared observable OS
    reflection Gram positivity, Dobrushin conditional oscillation contraction slack
    non-negativity, smeared 3-observable vacuum-orthogonal GEVP Gram positivity, and the
    unbroken Tier-2 Epistemic Horizon Lock (`false / false / false`). -/
theorem phase6b_native_4d_wilson_geodesic_smearing_and_dobrushin_oscillation_capstone
    (L : ℕ) [NeZero L] (β c₁ c₂ c₃ gamma_dob : ℝ) (hβ : 0 ≤ β)
    (Θ S_flow S_sp : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (P_loc : (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (F₁ F₂ F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3))
    (h_smooth : ∀ W : GaugeField4D L (SUNGroup 3),
      wilsonAction4D L (sunChar 3) β (S_flow W) ≤
        wilsonAction4D L (sunChar 3) β W)
    (h_comm : ∀ W : GaugeField4D L (SUNGroup 3), S_sp (Θ W) = Θ (S_sp W))
    (hΘ₁ : ∀ W : GaugeField4D L (SUNGroup 3), F₁ (Θ W) = F₁ W)
    (hΘ₂ : ∀ W : GaugeField4D L (SUNGroup 3), F₂ (Θ W) = F₂ W)
    (hΘ₃ : ∀ W : GaugeField4D L (SUNGroup 3), F₃ (Θ W) = F₃ W)
    (h_abs : ∀ W : GaugeField4D L (SUNGroup 3), |P_loc F₁ W| ≤ gamma_dob * |F₁ W|)
    (h_sq : ∀ W : GaugeField4D L (SUNGroup 3), (P_loc F₁ W) ^ 2 ≤ gamma_dob ^ 2 * (F₁ W) ^ 2) :
    |nativeWilsonMayerActivity4D L β (S_flow U)| ≤
      |nativeWilsonMayerActivity4D L β U| ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun W =>
        wilsonAction4D L (sunChar 3) β W -
          wilsonAction4D L (sunChar 3) β (S_flow W)) ∧
    0 ≤ nativeWilsonOSReflectionExpect4D L β Θ
      (nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃
        (nativeWilsonSmearedObs4D L S_sp F₁)
        (nativeWilsonSmearedObs4D L S_sp F₂)
        (nativeWilsonSmearedObs4D L S_sp F₃))
      (nativeWilsonCenteredVariationalTrial3Obs4D L β c₁ c₂ c₃
        (nativeWilsonSmearedObs4D L S_sp F₁)
        (nativeWilsonSmearedObs4D L S_sp F₂)
        (nativeWilsonSmearedObs4D L S_sp F₃)) ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun W => gamma_dob ^ 2 * (F₁ W) ^ 2 - (P_loc F₁ W) ^ 2) ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  refine ⟨(native_wilson_geodesic_smearing_action_contraction_and_mayer_damping_4d
            L β hβ S_flow h_smooth U).2.1,
          (native_wilson_geodesic_smearing_action_contraction_and_mayer_damping_4d
            L β hβ S_flow h_smooth U).2.2,
          (native_wilson_smeared_3obs_variational_gevp_os_gram_nonneg_4d
            L β c₁ c₂ c₃ hβ Θ S_sp F₁ F₂ F₃ h_comm hΘ₁ hΘ₂ hΘ₃).2,
          (native_wilson_dobrushin_conditional_oscillation_contraction_expect_4d
            L β gamma_dob hβ P_loc F₁ h_abs h_sq).2,
          ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGeodesicSmearingAndDobrushinConditionalOscillationBridge

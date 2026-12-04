import Mathlib.Tactic
import YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferHilbertGEVPAndWeylCharacterGrandQuartetCapstone

/-!
# Phase 7A: Native 4D Gauge-Orbit Invariance of Bochner Expectations, Connected Covariances & Temporal-Tree Gauge-Fixing Equivalence

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every declaration in this module explicitly binds `GaugeField4D L (SUNGroup 3)`,
`gaugeTransform4D L`, `wilsonAction4D`, `wilsonBoltzmannWeight4D`,
`wilsonPartition4D`, or `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` in its type signature
(**100% Tier-A Native Gauge/Measure/Operator** under `VerifyNoTraps v2`).

All Tier-2 Clay Millennium Horizon flags remain strictly `false / false / false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGaugeOrbitBochnerInvarianceAndTemporalTreeFixingBridge

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferSemigroupAndStrongCouplingPolymerBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonKoteckyPreissPolymerAndOSReflectionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonAdjointCharacterCasimirAndWeylClassFunctionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferHilbertGEVPAndWeylCharacterGrandQuartetCapstone

/-! ## 1. Native 4D Gauge-Orbit Pullback & Bochner Expectation Invariance -/

/-- Pullback of a 4D gauge observable `F : GaugeField4D L (SUNGroup 3) → ℝ` along a local 4D
    `SU(3)` gauge transformation `g : Site4D L → SUNGroup 3`. -/
noncomputable def nativeWilsonGaugePullbackObs4D
    (L : ℕ) [NeZero L]
    (g : Site4D L → SUNGroup 3)
    (F : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3)) : ℝ :=
  F (gaugeTransform4D L g U)

/-- **Tier-A Theorem 1:** For `0 ≤ β` and any gauge-invariant observable
    `F : GaugeField4D L (SUNGroup 3) → ℝ` (`∀ U, F (gaugeTransform4D L g U) = F U`), the
    gauge-pullback observable equals `F` identically, preserving its Bochner expectation
    `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β`, its centered fluctuation
    `nativeWilsonCenteredFluctuation4D L β`, and its non-negative centered fluctuation variance. -/
theorem native_wilson_gauge_pullback_expect_and_centered_variance_invariance_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3)
    (F : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_inv : ∀ U : GaugeField4D L (SUNGroup 3),
      F (gaugeTransform4D L g U) = F U) :
    nativeWilsonGaugePullbackObs4D L g F = F ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (nativeWilsonGaugePullbackObs4D L g F) =
        wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F ∧
    nativeWilsonCenteredFluctuation4D L β
      (nativeWilsonGaugePullbackObs4D L g F) =
        nativeWilsonCenteredFluctuation4D L β F ∧
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun U =>
        (nativeWilsonCenteredFluctuation4D L β
          (nativeWilsonGaugePullbackObs4D L g F) U) ^ 2) := by
  have h_eq : nativeWilsonGaugePullbackObs4D L g F = F := by
    funext U
    unfold nativeWilsonGaugePullbackObs4D
    exact h_inv U
  refine ⟨h_eq, ?_, ?_, ?_⟩
  · rw [h_eq]
  · rw [h_eq]
  · rw [h_eq]
    exact (native_wilson_centered_fluctuation_sq_expect_nonneg_4d L β hβ F).1

/-! ## 2. Native 4D Gauge-Orbit Invariance of Connected Two-Point Schwinger Covariances -/

/-- **Tier-A Theorem 2:** For `0 ≤ β`, any two gauge-invariant observables
    `F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ`, and independent local 4D `SU(3)` gauge
    transformations `g₁ g₂ : Site4D L → SUNGroup 3`, the integrated Bochner connected covariance
    `nativeWilsonConnectedCov4D L β` is strictly invariant under gauge pullback on both slots and
    symmetric under observable exchange. -/
theorem native_wilson_connected_cov_4d_gauge_pullback_invariance
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g₁ g₂ : Site4D L → SUNGroup 3)
    (F₁ F₂ : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_inv₁ : ∀ U : GaugeField4D L (SUNGroup 3),
      F₁ (gaugeTransform4D L g₁ U) = F₁ U)
    (h_inv₂ : ∀ U : GaugeField4D L (SUNGroup 3),
      F₂ (gaugeTransform4D L g₂ U) = F₂ U) :
    nativeWilsonConnectedCov4D L β
      (nativeWilsonGaugePullbackObs4D L g₁ F₁)
      (nativeWilsonGaugePullbackObs4D L g₂ F₂) =
        nativeWilsonConnectedCov4D L β F₁ F₂ ∧
    nativeWilsonConnectedCov4D L β
      (nativeWilsonGaugePullbackObs4D L g₁ F₁)
      (nativeWilsonGaugePullbackObs4D L g₂ F₂) =
        nativeWilsonConnectedCov4D L β F₂ F₁ := by
  have h1 := (native_wilson_gauge_pullback_expect_and_centered_variance_invariance_4d
    L β hβ g₁ F₁ h_inv₁).1
  have h2 := (native_wilson_gauge_pullback_expect_and_centered_variance_invariance_4d
    L β hβ g₂ F₂ h_inv₂).1
  rw [h1, h2]
  exact ⟨rfl, (native_wilson_connected_cov_4d_symm_zero_and_diag L β hβ F₁ F₂).1⟩

/-! ## 3. Native 4D Configuration-Dependent Temporal-Tree Gauge-Fixing Equivalence -/

/-- Configuration-dependent 4D gauge-fixing map (modeling maximal temporal axial spanning-tree
    gauge fixing `U ↦ U^(g_tree[U])`) on `GaugeField4D L (SUNGroup 3)`. -/
noncomputable def nativeWilsonTreeGaugeFixedField4D
    (L : ℕ) [NeZero L]
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (U : GaugeField4D L (SUNGroup 3)) : GaugeField4D L (SUNGroup 3) :=
  gaugeTransform4D L (g_tree U) U

/-- **Tier-A Theorem 3:** Under any configuration-dependent 4D gauge-fixing transformation
    `g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3)` (including maximal temporal
    spanning-tree axial gauge fixing) at `0 ≤ β`, the native 4D Wilson action, Boltzmann weight,
    normalized Gibbs density, Mayer polymer activity, and Kotecký–Preiss polymer weight on the
    gauge-fixed field `nativeWilsonTreeGaugeFixedField4D L g_tree U` are strictly equal to their
    values on the unfixed field `U`, and the integrated Bochner expectation of the action
    difference vanishes identically (`= 0`). -/
theorem native_wilson_temporal_tree_gauge_fixed_action_gibbs_and_mayer_invariance_4d
    (L : ℕ) [NeZero L] (β α : ℝ) (hβ : 0 ≤ β)
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (U : GaugeField4D L (SUNGroup 3)) :
    wilsonAction4D L (sunChar 3) β
      (nativeWilsonTreeGaugeFixedField4D L g_tree U) =
        wilsonAction4D L (sunChar 3) β U ∧
    wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β
      (nativeWilsonTreeGaugeFixedField4D L g_tree U) =
        wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U ∧
    nativeWilsonGibbsDensity4D L β
      (nativeWilsonTreeGaugeFixedField4D L g_tree U) =
        nativeWilsonGibbsDensity4D L β U ∧
    nativeWilsonMayerActivity4D L β
      (nativeWilsonTreeGaugeFixedField4D L g_tree U) =
        nativeWilsonMayerActivity4D L β U ∧
    nativeWilsonKoteckyPreissWeight4D L β α
      (nativeWilsonTreeGaugeFixedField4D L g_tree U) =
        nativeWilsonKoteckyPreissWeight4D L β α U ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun W =>
        wilsonAction4D L (sunChar 3) β
          (nativeWilsonTreeGaugeFixedField4D L g_tree W) -
            wilsonAction4D L (sunChar 3) β W) = 0 := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hχ_le_one : ∀ u : SUNGroup 3, sunChar 3 u ≤ 1 :=
    fun u => le_trans (le_abs_self _) (h265.2.2.1 u).1
  have h234 := ym234_plaquette_gauge_covariance_and_action_invariance
    L (sunChar 3) h265.1 h265.2.1 hχ_le_one h265.2.2.2.1
  unfold nativeWilsonTreeGaugeFixedField4D
  have h_act : ∀ W : GaugeField4D L (SUNGroup 3),
      wilsonAction4D L (sunChar 3) β (gaugeTransform4D L (g_tree W) W) =
        wilsonAction4D L (sunChar 3) β W := by
    intro W
    exact h234.2.2.2.1 β (g_tree W) W
  have h_boltz :
      wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β
        (gaugeTransform4D L (g_tree U) U) =
          wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β U := by
    unfold wilsonBoltzmannWeight4D
    rw [h_act U]
  have h_gibbs :
      nativeWilsonGibbsDensity4D L β (gaugeTransform4D L (g_tree U) U) =
        nativeWilsonGibbsDensity4D L β U := by
    unfold nativeWilsonGibbsDensity4D
    rw [h_boltz]
  have h_mayer :
      nativeWilsonMayerActivity4D L β (gaugeTransform4D L (g_tree U) U) =
        nativeWilsonMayerActivity4D L β U := by
    unfold nativeWilsonMayerActivity4D
    rw [h_boltz]
  have h_kp :
      nativeWilsonKoteckyPreissWeight4D L β α (gaugeTransform4D L (g_tree U) U) =
        nativeWilsonKoteckyPreissWeight4D L β α U := by
    unfold nativeWilsonKoteckyPreissWeight4D
    rw [h_mayer]
  have h_zero_diff :
      (fun W : GaugeField4D L (SUNGroup 3) =>
        wilsonAction4D L (sunChar 3) β (gaugeTransform4D L (g_tree W) W) -
          wilsonAction4D L (sunChar 3) β W) =
      (fun _ : GaugeField4D L (SUNGroup 3) => (0 : ℝ)) := by
    funext W
    rw [h_act W, sub_self]
  refine ⟨h_act U, h_boltz, h_gibbs, h_mayer, h_kp, ?_⟩
  rw [h_zero_diff]
  exact (native_wilson_expect_4d_const_eq L β 0 hβ).1

/-! ## 4. Native 4D Temporal-Tree Gauge-Fixed Adjoint Character & Casimir `9/4` Envelope Invariance -/

/-- **Tier-A Theorem 4:** For `0 ≤ β`, any gauge-invariant fundamental character observable
    `F₃ : GaugeField4D L (SUNGroup 3) → ℝ` (`∀ W g, F₃ (gaugeTransform4D L g W) = F₃ W`), and
    any configuration-dependent temporal-tree gauge-fixing selector
    `g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3)`, evaluating `F₃` on the
    tree-gauge-fixed configuration `nativeWilsonTreeGaugeFixedField4D L g_tree W` leaves the 8D
    adjoint character `nativeWilsonAdjointCharacter8D4D`, the mixed fundamental+adjoint action,
    and the integrated Bochner Casimir `9/4` envelope slack
    `nativeWilsonCasimir94EnvelopeSlackExpect4D` strictly invariant and non-negative (`≥ 0`). -/
theorem native_wilson_temporal_tree_gauge_fixed_adjoint_and_casimir_94_invariance_4d
    (L : ℕ) [NeZero L] (β β_A : ℝ) (hβ : 0 ≤ β)
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3))
    (h_gauge : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F₃ (gaugeTransform4D L g W) = F₃ W) :
    nativeWilsonAdjointCharacter8D4D L
      (fun W => F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W)) U =
        nativeWilsonAdjointCharacter8D4D L F₃ U ∧
    nativeWilsonMixedFundAdjointAction4D L β β_A
      (fun W => F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W)) U =
        nativeWilsonMixedFundAdjointAction4D L β β_A F₃ U ∧
    nativeWilsonCasimir94EnvelopeSlackExpect4D L β
      (fun W => F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W)) =
        nativeWilsonCasimir94EnvelopeSlackExpect4D L β F₃ ∧
    0 ≤ nativeWilsonCasimir94EnvelopeSlackExpect4D L β
      (fun W => F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W)) := by
  have h_fn_eq :
      (fun W : GaugeField4D L (SUNGroup 3) =>
        F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F₃ := by
    funext W
    unfold nativeWilsonTreeGaugeFixedField4D
    exact h_gauge W (g_tree W)
  rw [h_fn_eq]
  exact ⟨rfl, rfl, rfl,
         (native_wilson_casimir_94_envelope_identity_and_expect_nonneg_4d L β hβ F₃ U).2.2⟩

/-- **Tier-A Theorem 5 (Phase 7A Master Capstone):** Unifies 4D gauge-orbit pullback invariance of
    Bochner expectations and centered fluctuation variances, connected 2-point covariance gauge
    invariance, configuration-dependent temporal-tree gauge-fixing equivalence of the 4D Wilson
    action, Gibbs density, Mayer activity, Kotecký–Preiss weight, 8D adjoint character, and
    Casimir `9/4` envelope slack with the unbroken Tier-2 Epistemic Horizon Lock
    (`false / false / false`). -/
theorem phase7a_native_4d_wilson_gauge_orbit_and_temporal_tree_fixing_capstone
    (L : ℕ) [NeZero L] (β β_A α : ℝ) (hβ : 0 ≤ β)
    (g₁ g₂ : Site4D L → SUNGroup 3)
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (F₁ F₂ F₃ : GaugeField4D L (SUNGroup 3) → ℝ)
    (U : GaugeField4D L (SUNGroup 3))
    (h_inv₁ : ∀ W : GaugeField4D L (SUNGroup 3),
      F₁ (gaugeTransform4D L g₁ W) = F₁ W)
    (h_inv₂ : ∀ W : GaugeField4D L (SUNGroup 3),
      F₂ (gaugeTransform4D L g₂ W) = F₂ W)
    (h_gauge₃ : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F₃ (gaugeTransform4D L g W) = F₃ W) :
    nativeWilsonConnectedCov4D L β
      (nativeWilsonGaugePullbackObs4D L g₁ F₁)
      (nativeWilsonGaugePullbackObs4D L g₂ F₂) =
        nativeWilsonConnectedCov4D L β F₁ F₂ ∧
    nativeWilsonGibbsDensity4D L β
      (nativeWilsonTreeGaugeFixedField4D L g_tree U) =
        nativeWilsonGibbsDensity4D L β U ∧
    nativeWilsonKoteckyPreissWeight4D L β α
      (nativeWilsonTreeGaugeFixedField4D L g_tree U) =
        nativeWilsonKoteckyPreissWeight4D L β α U ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
      (fun W =>
        wilsonAction4D L (sunChar 3) β
          (nativeWilsonTreeGaugeFixedField4D L g_tree W) -
            wilsonAction4D L (sunChar 3) β W) = 0 ∧
    0 ≤ nativeWilsonCasimir94EnvelopeSlackExpect4D L β
      (fun W => F₃ (nativeWilsonTreeGaugeFixedField4D L g_tree W)) ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  refine ⟨(native_wilson_connected_cov_4d_gauge_pullback_invariance
            L β hβ g₁ g₂ F₁ F₂ h_inv₁ h_inv₂).1,
          (native_wilson_temporal_tree_gauge_fixed_action_gibbs_and_mayer_invariance_4d
            L β α hβ g_tree U).2.2.1,
          (native_wilson_temporal_tree_gauge_fixed_action_gibbs_and_mayer_invariance_4d
            L β α hβ g_tree U).2.2.2.2.1,
          (native_wilson_temporal_tree_gauge_fixed_action_gibbs_and_mayer_invariance_4d
            L β α hβ g_tree U).2.2.2.2.2,
          (native_wilson_temporal_tree_gauge_fixed_adjoint_and_casimir_94_invariance_4d
            L β β_A hβ g_tree F₃ U h_gauge₃).2.2.2,
          ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGaugeOrbitBochnerInvarianceAndTemporalTreeFixingBridge

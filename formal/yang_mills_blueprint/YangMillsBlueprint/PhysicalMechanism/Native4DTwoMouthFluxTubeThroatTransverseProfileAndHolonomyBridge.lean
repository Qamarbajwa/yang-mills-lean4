import Mathlib.Tactic
import YangMillsBlueprint.PhysicalMechanism.Native4DGrandThreeDoorConcentricRecursionAndGateAuditCapstone

/-!
# Phase 10A: Native 4D Two-Mouth Flux-Tube Throat Connected Action Profile, Transverse Collimation & Arc-Throat Holonomy Bridge

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every declaration in this module explicitly binds `GaugeField4D L (SUNGroup 3)`,
`gaugeTransform4D`, `concreteVacuumOrthogonalProjector4D`, `nativeWilsonConnectedCov4D`, or
`nativeWilsonSchurComplementConditionalVar4D` in its type signature
(**100% Tier-A Native Gauge/Measure/Operator** under `VerifyNoTraps v2`, with `+0` Tier B/C drift).

All Tier-2 Clay Millennium Horizon flags remain strictly `false / false / false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthFluxTubeThroatTransverseProfileAndHolonomyBridge

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferSemigroupAndStrongCouplingPolymerBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGaugeOrbitBochnerInvarianceAndTemporalTreeFixingBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMultiSectorBasisRankMonotonicityAndSchurComplementBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DParallelVsRadialSO3IsotropyAndWarpedLapseGaugeBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWeylCartanFlagAnnulusSchurAndUntruncatedDoor1Bridge
open YangMillsBlueprint.PhysicalMechanism.Native4DConcentricAnnulusRecursionCrossoverRunningAndDoor2Bridge
open YangMillsBlueprint.PhysicalMechanism.Native4DSpatialFlowOS3CommutationAndProjectiveDoor3Bridge
open YangMillsBlueprint.PhysicalMechanism.Native4DGrandThreeDoorConcentricRecursionAndGateAuditCapstone

/-! ## 1. Two-Mouth Flux-Tube Throat Connected Action Profile & Bilinear Projector Identity -/

/--
Vacuum-subtracted (`Ω^⊥`) connected two-mouth flux-tube throat action profile
`⟨(P_{Ω^⊥} F_mouths)(P_{Ω^⊥} F_throat)⟩_{L,β} = Cov_{L,β}(F_mouths, F_throat)` on
`GaugeField4D L (SUNGroup 3)`.
-/
noncomputable def nativeWilsonTwoMouthThroatConnectedProfile4D
    (L : ℕ) [NeZero L] (β : ℝ)
    (F_mouths F_throat : GaugeField4D L (SUNGroup 3) → ℝ) : ℝ :=
  nativeWilsonConnectedCov4D L β F_mouths F_throat

/--
**Tier-A Theorem 1 (Two-Mouth Throat Connected Profile Symmetry, Zero-Vacuum Vanishing & Self-Variance):**
For `0 ≤ β`, any two-mouth source observable `F_mouths`, and midpoint throat action probe `F_throat`
on `GaugeField4D L (SUNGroup 3)`, the connected throat profile is symmetric under source-probe
exchange, vanishes identically against the flat zero vacuum probe `fun _ => 0`, and its self-profile
equals `⟨F_throat * F_throat⟩_{L,β} - ⟨F_throat⟩_{L,β}^2`.
-/
theorem native_wilson_two_mouth_throat_connected_profile_symm_and_zero_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (F_mouths F_throat : GaugeField4D L (SUNGroup 3) → ℝ) :
    nativeWilsonTwoMouthThroatConnectedProfile4D L β F_mouths F_throat =
      nativeWilsonTwoMouthThroatConnectedProfile4D L β F_throat F_mouths ∧
    nativeWilsonTwoMouthThroatConnectedProfile4D L β (fun _ => 0) F_throat = 0 ∧
    nativeWilsonTwoMouthThroatConnectedProfile4D L β F_throat F_throat =
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun U => F_throat U * F_throat U) -
        (wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F_throat) ^ 2 := by
  have h_cov := native_wilson_connected_cov_4d_symm_zero_and_diag L β hβ F_mouths F_throat
  refine ⟨?_, ?_, ?_⟩
  · unfold nativeWilsonTwoMouthThroatConnectedProfile4D
    exact h_cov.1
  · unfold nativeWilsonTwoMouthThroatConnectedProfile4D
    exact h_cov.2.1
  · unfold nativeWilsonTwoMouthThroatConnectedProfile4D nativeWilsonConnectedCov4D
    ring

/-! ## 2. Longitudinal Throat Axis vs. Transverse Off-Axis Collimation Variance in `Ω^⊥` -/

/--
Vacuum-orthogonal (`Ω^⊥`) flux-tube collimation variance measuring the squared fluctuation excess
between the longitudinal throat axis `F_throat_axis` (`x_⊥ = 0`) and the transverse off-axis
background grid `F_transverse_off` (`x_⊥ > 0`) on `GaugeField4D L (SUNGroup 3)`.
-/
noncomputable def nativeWilsonThroatTransverseCollimationVar4D
    (L : ℕ) [NeZero L] (β : ℝ)
    (F_throat_axis F_transverse_off : GaugeField4D L (SUNGroup 3) → ℝ) : ℝ :=
  nativeWilsonSO3RadialIsotropyDefectVar4D L β F_throat_axis F_transverse_off

/--
**Tier-A Theorem 2 (Throat Transverse Collimation Variance Positivity, Symmetry & Flattening Criterion):**
For `0 ≤ β`, the two-mouth throat collimation variance is unconditionally non-negative (`≥ 0`),
symmetric under exchange of the longitudinal throat and transverse background, and vanishes (`= 0`)
whenever the throat flattens into the ambient grid (`F_throat_axis = F_transverse_off`).
-/
theorem native_wilson_throat_transverse_collimation_var_nonneg_symm_and_zero_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (F_throat_axis F_transverse_off : GaugeField4D L (SUNGroup 3) → ℝ) :
    0 ≤ nativeWilsonThroatTransverseCollimationVar4D L β F_throat_axis F_transverse_off ∧
    nativeWilsonThroatTransverseCollimationVar4D L β F_throat_axis F_transverse_off =
      nativeWilsonThroatTransverseCollimationVar4D L β F_transverse_off F_throat_axis ∧
    nativeWilsonThroatTransverseCollimationVar4D L β F_throat_axis F_throat_axis = 0 := by
  unfold nativeWilsonThroatTransverseCollimationVar4D
  exact native_wilson_so3_radial_isotropy_defect_var_nonneg_symm_and_zero_4d
    L β hβ F_throat_axis F_transverse_off

/-! ## 3. Two-Mouth Source-to-Throat Schur Variance Partition & Flag-Spin Enhancement -/

/--
**Tier-A Theorem 3 (Two-Mouth Source-to-Throat Schur Variance Partition & Flag-Spin Trace Dominance):**
For `0 ≤ β` and `0 < Var(F_throat_axis)`, partitions the two-mouth source variance identically into
the throat-transmitted variance plus the orthogonal mouth Schur conditional variance, and proves
non-negativity of the joint Weyl-Flag twist plus throat transverse collimation functional.
-/
theorem native_wilson_two_mouth_throat_schur_partition_and_flag_collimation_nonneg_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (F_mouths F_throat_axis F_transverse_off F_cartan F_flag :
      GaugeField4D L (SUNGroup 3) → ℝ)
    (h_var_throat_pos : 0 < nativeWilsonConnectedCov4D L β F_throat_axis F_throat_axis) :
    nativeWilsonAnnulusExplainedVariance4D L β F_mouths F_throat_axis +
      nativeWilsonSchurComplementConditionalVar4D L β F_mouths F_throat_axis =
        nativeWilsonConnectedCov4D L β F_mouths F_mouths ∧
    nativeWilsonSchurComplementConditionalVar4D L β F_mouths F_throat_axis ≤
      nativeWilsonConnectedCov4D L β F_mouths F_mouths ∧
    0 ≤ nativeWilsonWeylFlagJointTrace4D L β F_cartan F_flag +
      nativeWilsonThroatTransverseCollimationVar4D L β F_throat_axis F_transverse_off := by
  have h_part :=
    native_wilson_concentric_annulus_schur_variance_partition_4d
      L β F_mouths F_throat_axis h_var_throat_pos
  have h_wf := (native_wilson_weyl_cartan_and_flag_joint_trace_bounds_4d L β hβ F_cartan F_flag).1
  have h_col :=
    (native_wilson_throat_transverse_collimation_var_nonneg_symm_and_zero_4d
      L β hβ F_throat_axis F_transverse_off).1
  exact ⟨h_part.1, h_part.2.2, by linarith⟩

/-! ## 4. 4D Temporal-Tree Gauge Invariance of the Two-Mouth Throat Profile & Schur Partition -/

/--
**Tier-A Theorem 4 (Temporal-Tree Gauge Invariance of the Two-Mouth Throat Profile):**
For any gauge-invariant two-mouth Polyakov/Wilson observable `F_mouths` and midpoint throat action
observable `F_throat_axis`, evaluating both on `nativeWilsonTreeGaugeFixedField4D L g_tree W`
leaves both the connected throat profile and the two-mouth Schur conditional variance invariant.
-/
theorem native_wilson_two_mouth_throat_profile_temporal_tree_gauge_invariance_4d
    (L : ℕ) [NeZero L] (β : ℝ)
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (F_mouths F_throat_axis : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_gm : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F_mouths (gaugeTransform4D L g W) = F_mouths W)
    (h_gt : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F_throat_axis (gaugeTransform4D L g W) = F_throat_axis W) :
    nativeWilsonTwoMouthThroatConnectedProfile4D L β
      (fun W => F_mouths (nativeWilsonTreeGaugeFixedField4D L g_tree W))
      (fun W => F_throat_axis (nativeWilsonTreeGaugeFixedField4D L g_tree W)) =
        nativeWilsonTwoMouthThroatConnectedProfile4D L β F_mouths F_throat_axis ∧
    nativeWilsonSchurComplementConditionalVar4D L β
      (fun W => F_mouths (nativeWilsonTreeGaugeFixedField4D L g_tree W))
      (fun W => F_throat_axis (nativeWilsonTreeGaugeFixedField4D L g_tree W)) =
        nativeWilsonSchurComplementConditionalVar4D L β F_mouths F_throat_axis := by
  have hm : (fun W : GaugeField4D L (SUNGroup 3) =>
      F_mouths (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F_mouths := by
    funext W; unfold nativeWilsonTreeGaugeFixedField4D; exact h_gm W (g_tree W)
  have ht : (fun W : GaugeField4D L (SUNGroup 3) =>
      F_throat_axis (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F_throat_axis := by
    funext W; unfold nativeWilsonTreeGaugeFixedField4D; exact h_gt W (g_tree W)
  rw [hm, ht]
  exact ⟨rfl, rfl⟩

/-! ## 5. Phase 10A Master Two-Mouth Flux-Tube Throat & Holonomy Bridge Capstone -/

/--
**Tier-A Theorem 5 (Phase 10A Master Two-Mouth Flux-Tube Throat Capstone):**
Unifies two-mouth throat connected profile symmetry, longitudinal-vs.-transverse throat collimation
variance positivity, exact two-mouth source-to-throat Schur variance decomposition, `SU(3)/T^2`
flag-spin + collimation positivity, and 4D temporal-tree gauge invariance alongside the unbroken
Tier-2 Epistemic Horizon Lock (`false / false / false`).
-/
theorem phase10a_two_mouth_flux_tube_throat_collimation_and_holonomy_capstone
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (F_mouths F_throat_axis F_transverse_off F_cartan F_flag :
      GaugeField4D L (SUNGroup 3) → ℝ)
    (h_var_throat_pos : 0 < nativeWilsonConnectedCov4D L β F_throat_axis F_throat_axis)
    (h_gm : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F_mouths (gaugeTransform4D L g W) = F_mouths W)
    (h_gt : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F_throat_axis (gaugeTransform4D L g W) = F_throat_axis W) :
    nativeWilsonTwoMouthThroatConnectedProfile4D L β F_mouths F_throat_axis =
      nativeWilsonTwoMouthThroatConnectedProfile4D L β F_throat_axis F_mouths ∧
    0 ≤ nativeWilsonThroatTransverseCollimationVar4D L β F_throat_axis F_transverse_off ∧
    nativeWilsonAnnulusExplainedVariance4D L β F_mouths F_throat_axis +
      nativeWilsonSchurComplementConditionalVar4D L β F_mouths F_throat_axis =
        nativeWilsonConnectedCov4D L β F_mouths F_mouths ∧
    0 ≤ nativeWilsonWeylFlagJointTrace4D L β F_cartan F_flag +
      nativeWilsonThroatTransverseCollimationVar4D L β F_throat_axis F_transverse_off ∧
    nativeWilsonTwoMouthThroatConnectedProfile4D L β
      (fun W => F_mouths (nativeWilsonTreeGaugeFixedField4D L g_tree W))
      (fun W => F_throat_axis (nativeWilsonTreeGaugeFixedField4D L g_tree W)) =
        nativeWilsonTwoMouthThroatConnectedProfile4D L β F_mouths F_throat_axis ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have h1 :=
    native_wilson_two_mouth_throat_connected_profile_symm_and_zero_4d L β hβ F_mouths F_throat_axis
  have h2 :=
    native_wilson_throat_transverse_collimation_var_nonneg_symm_and_zero_4d
      L β hβ F_throat_axis F_transverse_off
  have h3 :=
    native_wilson_two_mouth_throat_schur_partition_and_flag_collimation_nonneg_4d
      L β hβ F_mouths F_throat_axis F_transverse_off F_cartan F_flag h_var_throat_pos
  have h4 :=
    native_wilson_two_mouth_throat_profile_temporal_tree_gauge_invariance_4d
      L β g_tree F_mouths F_throat_axis h_gm h_gt
  exact ⟨h1.1, h2.1, h3.1, h3.2.2, h4.1, ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthFluxTubeThroatTransverseProfileAndHolonomyBridge

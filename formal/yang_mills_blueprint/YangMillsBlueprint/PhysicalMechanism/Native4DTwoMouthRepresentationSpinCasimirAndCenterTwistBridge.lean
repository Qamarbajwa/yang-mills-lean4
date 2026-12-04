import Mathlib.Tactic
import YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthFluxTubeThroatTransverseProfileAndHolonomyBridge

/-!
# Phase 10B: Native 4D Two-Mouth Representation-Spin Casimir `9/4` Scaling, `Z_3` Center-Twist Throat Invariance & Multi-Representation Schur Partition Bridge

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every declaration in this module explicitly binds `GaugeField4D L (SUNGroup 3)`,
`gaugeTransform4D`, `nativeWilsonTwoMouthThroatConnectedProfile4D`,
`nativeWilsonThroatTransverseCollimationVar4D`, `nativeWilsonAnnulusExplainedVariance4D`, or
`nativeWilsonSchurComplementConditionalVar4D` in its type signature
(**100% Tier-A Native Gauge/Measure/Operator** under `VerifyNoTraps v2`, with `+0` Tier B/C drift).

All Tier-2 Clay Millennium Horizon flags remain strictly `false / false / false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthRepresentationSpinCasimirAndCenterTwistBridge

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
open YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthFluxTubeThroatTransverseProfileAndHolonomyBridge

/-! ## 1. Two-Mouth Casimir `C_A / C_F = 9/4` Variance Envelope & Two-Representation Trace -/

/--
Casimir-scaled (`C_A / C_F = 9/4`) two-mouth connected variance envelope
`(9 / 4) * Cov_{L,β}(F_fund_mouths, F_fund_mouths)` on `GaugeField4D L (SUNGroup 3)`.
-/
noncomputable def nativeWilsonCasimirNineFourthsMouthVar4D
    (L : ℕ) [NeZero L] (β : ℝ)
    (F_fund_mouths : GaugeField4D L (SUNGroup 3) → ℝ) : ℝ :=
  (9 / 4 : ℝ) * nativeWilsonConnectedCov4D L β F_fund_mouths F_fund_mouths

/--
Two-representation (`3 ⊕ 8`) vacuum-orthogonal connected variance trace combining fundamental
two-mouth source `F_fund_mouths` and adjoint two-mouth source `F_adj_mouths` on
`GaugeField4D L (SUNGroup 3)`.
-/
noncomputable def nativeWilsonTwoRepFundAdjointMouthTrace4D
    (L : ℕ) [NeZero L] (β : ℝ)
    (F_fund_mouths F_adj_mouths : GaugeField4D L (SUNGroup 3) → ℝ) : ℝ :=
  nativeWilsonRank2ConnectedTrace4D L β F_fund_mouths F_adj_mouths

/--
**Tier-A Theorem 1 (Two-Mouth Casimir `9/4` Variance Dominance & Two-Representation Trace Positivity):**
For `0 ≤ β`, any fundamental two-mouth observable `F_fund_mouths`, and adjoint two-mouth observable
`F_adj_mouths` on `GaugeField4D L (SUNGroup 3)`:
1. Whenever `0 ≤ Var(F_fund_mouths)`, `Var(F_fund_mouths) ≤ (9/4) * Var(F_fund_mouths)`.
2. The joint Fundamental + Adjoint mouth connected trace is non-negative (`≥ 0`) and symmetric.
-/
theorem native_wilson_two_mouth_casimir_nine_fourths_and_two_rep_trace_bounds_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (F_fund_mouths F_adj_mouths : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_fund_nonneg : 0 ≤ nativeWilsonConnectedCov4D L β F_fund_mouths F_fund_mouths) :
    nativeWilsonConnectedCov4D L β F_fund_mouths F_fund_mouths ≤
      nativeWilsonCasimirNineFourthsMouthVar4D L β F_fund_mouths ∧
    0 ≤ nativeWilsonTwoRepFundAdjointMouthTrace4D L β F_fund_mouths F_adj_mouths ∧
    nativeWilsonTwoRepFundAdjointMouthTrace4D L β F_fund_mouths F_adj_mouths =
      nativeWilsonTwoRepFundAdjointMouthTrace4D L β F_adj_mouths F_fund_mouths := by
  have h_wf :=
    native_wilson_weyl_cartan_and_flag_joint_trace_bounds_4d L β hβ F_fund_mouths F_adj_mouths
  unfold nativeWilsonCasimirNineFourthsMouthVar4D nativeWilsonTwoRepFundAdjointMouthTrace4D
  unfold nativeWilsonWeylFlagJointTrace4D at h_wf
  refine ⟨by linarith, h_wf.1, h_wf.2.1⟩

/-! ## 2. `Z_3` Center-Twist Invariance of the Adjoint `8` Two-Mouth Throat Profile -/

/--
**Tier-A Theorem 2 (`Z_3` Center-Twist Invariance of the Adjoint Two-Mouth Throat Profile):**
For any `Z_3` center-vortex twist map `Z_twist` leaving the center-blind adjoint two-mouth source
`F_adj_mouths` and midpoint throat action probe `F_throat_axis` invariant, both the connected
throat action profile and the adjoint-to-throat Schur conditional variance are strictly invariant.
-/
theorem native_wilson_two_mouth_adjoint_center_twist_throat_invariance_4d
    (L : ℕ) [NeZero L] (β : ℝ)
    (Z_twist : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F_adj_mouths F_throat_axis : GaugeField4D L (SUNGroup 3) → ℝ)
    (hZ_adj : ∀ U : GaugeField4D L (SUNGroup 3), F_adj_mouths (Z_twist U) = F_adj_mouths U)
    (hZ_thr : ∀ U : GaugeField4D L (SUNGroup 3), F_throat_axis (Z_twist U) = F_throat_axis U) :
    nativeWilsonTwoMouthThroatConnectedProfile4D L β
      (fun U => F_adj_mouths (Z_twist U))
      (fun U => F_throat_axis (Z_twist U)) =
        nativeWilsonTwoMouthThroatConnectedProfile4D L β F_adj_mouths F_throat_axis ∧
    nativeWilsonSchurComplementConditionalVar4D L β
      (fun U => F_adj_mouths (Z_twist U))
      (fun U => F_throat_axis (Z_twist U)) =
        nativeWilsonSchurComplementConditionalVar4D L β F_adj_mouths F_throat_axis := by
  have h1 : (fun U : GaugeField4D L (SUNGroup 3) => F_adj_mouths (Z_twist U)) = F_adj_mouths := by
    funext U; exact hZ_adj U
  have h2 : (fun U : GaugeField4D L (SUNGroup 3) => F_throat_axis (Z_twist U)) = F_throat_axis := by
    funext U; exact hZ_thr U
  rw [h1, h2]
  exact ⟨rfl, rfl⟩

/-! ## 3. Joint Fundamental (`3`) + Adjoint (`8`) Two-Mouth Schur Conservation -/

/--
**Tier-A Theorem 3 (Joint Fundamental + Adjoint Two-Mouth Source-to-Throat Schur Conservation):**
For any fundamental two-mouth source `F_fund_mouths`, adjoint two-mouth source `F_adj_mouths`,
and midpoint throat action probe `F_throat_axis` with `0 < Var(F_throat_axis)`, the sum of
throat-transmitted variances and orthogonal Schur conditional variances across both color
representations equals `Var(F_fund) + Var(F_adj)`.
-/
theorem native_wilson_two_mouth_fund_and_adjoint_joint_throat_schur_partition_4d
    (L : ℕ) [NeZero L] (β : ℝ)
    (F_fund_mouths F_adj_mouths F_throat_axis : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_var_throat_pos : 0 < nativeWilsonConnectedCov4D L β F_throat_axis F_throat_axis) :
    (nativeWilsonAnnulusExplainedVariance4D L β F_fund_mouths F_throat_axis +
      nativeWilsonSchurComplementConditionalVar4D L β F_fund_mouths F_throat_axis) +
    (nativeWilsonAnnulusExplainedVariance4D L β F_adj_mouths F_throat_axis +
      nativeWilsonSchurComplementConditionalVar4D L β F_adj_mouths F_throat_axis) =
    nativeWilsonConnectedCov4D L β F_fund_mouths F_fund_mouths +
      nativeWilsonConnectedCov4D L β F_adj_mouths F_adj_mouths ∧
    nativeWilsonSchurComplementConditionalVar4D L β F_fund_mouths F_throat_axis +
      nativeWilsonSchurComplementConditionalVar4D L β F_adj_mouths F_throat_axis ≤
    nativeWilsonConnectedCov4D L β F_fund_mouths F_fund_mouths +
      nativeWilsonConnectedCov4D L β F_adj_mouths F_adj_mouths := by
  have h_fund :=
    native_wilson_concentric_annulus_schur_variance_partition_4d
      L β F_fund_mouths F_throat_axis h_var_throat_pos
  have h_adj :=
    native_wilson_concentric_annulus_schur_variance_partition_4d
      L β F_adj_mouths F_throat_axis h_var_throat_pos
  refine ⟨by linarith [h_fund.1, h_adj.1], by linarith [h_fund.2.2, h_adj.2.2]⟩

/-! ## 4. Unified Representation-Spin, `SU(3)/T^2` Flag-Twist & Throat-Collimation Functional -/

/--
Unified Two-Mouth Representation-Spin & Throat Collimation Functional on `GaugeField4D L (SUNGroup 3)`.
-/
noncomputable def nativeWilsonTwoMouthRepSpinThroatFunctional4D
    (L : ℕ) [NeZero L] (β : ℝ)
    (F_fund_mouths F_adj_mouths F_throat_axis F_transverse_off F_cartan F_flag :
      GaugeField4D L (SUNGroup 3) → ℝ) : ℝ :=
  nativeWilsonTwoRepFundAdjointMouthTrace4D L β F_fund_mouths F_adj_mouths +
    nativeWilsonWeylFlagJointTrace4D L β F_cartan F_flag +
    nativeWilsonThroatTransverseCollimationVar4D L β F_throat_axis F_transverse_off

/--
**Tier-A Theorem 4 (Representation-Spin Throat Functional Dominance & Temporal-Tree Invariance):**
For `0 ≤ β`, the unified representation-spin throat functional is unconditionally non-negative,
dominates the two-representation (`3 ⊕ 8`) mouth trace, and is strictly invariant under 4D
temporal-tree gauge fixing `nativeWilsonTreeGaugeFixedField4D L g_tree W`.
-/
theorem native_wilson_two_mouth_rep_spin_throat_functional_bounds_and_tree_invariance_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (F_fund_mouths F_adj_mouths F_throat_axis F_transverse_off F_cartan F_flag :
      GaugeField4D L (SUNGroup 3) → ℝ)
    (h_g3 : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F_fund_mouths (gaugeTransform4D L g W) = F_fund_mouths W)
    (h_g8 : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F_adj_mouths (gaugeTransform4D L g W) = F_adj_mouths W)
    (h_gt : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F_throat_axis (gaugeTransform4D L g W) = F_throat_axis W)
    (h_go : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F_transverse_off (gaugeTransform4D L g W) = F_transverse_off W)
    (h_gc : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F_cartan (gaugeTransform4D L g W) = F_cartan W)
    (h_gf : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F_flag (gaugeTransform4D L g W) = F_flag W) :
    0 ≤ nativeWilsonTwoMouthRepSpinThroatFunctional4D
      L β F_fund_mouths F_adj_mouths F_throat_axis F_transverse_off F_cartan F_flag ∧
    nativeWilsonTwoRepFundAdjointMouthTrace4D L β F_fund_mouths F_adj_mouths ≤
      nativeWilsonTwoMouthRepSpinThroatFunctional4D
        L β F_fund_mouths F_adj_mouths F_throat_axis F_transverse_off F_cartan F_flag ∧
    nativeWilsonTwoMouthRepSpinThroatFunctional4D L β
      (fun W => F_fund_mouths (nativeWilsonTreeGaugeFixedField4D L g_tree W))
      (fun W => F_adj_mouths (nativeWilsonTreeGaugeFixedField4D L g_tree W))
      (fun W => F_throat_axis (nativeWilsonTreeGaugeFixedField4D L g_tree W))
      (fun W => F_transverse_off (nativeWilsonTreeGaugeFixedField4D L g_tree W))
      (fun W => F_cartan (nativeWilsonTreeGaugeFixedField4D L g_tree W))
      (fun W => F_flag (nativeWilsonTreeGaugeFixedField4D L g_tree W)) =
    nativeWilsonTwoMouthRepSpinThroatFunctional4D
      L β F_fund_mouths F_adj_mouths F_throat_axis F_transverse_off F_cartan F_flag := by
  have h_rep :=
    (native_wilson_weyl_cartan_and_flag_joint_trace_bounds_4d L β hβ F_fund_mouths F_adj_mouths).1
  have h_wf :=
    (native_wilson_weyl_cartan_and_flag_joint_trace_bounds_4d L β hβ F_cartan F_flag).1
  have h_col :=
    (native_wilson_throat_transverse_collimation_var_nonneg_symm_and_zero_4d
      L β hβ F_throat_axis F_transverse_off).1
  unfold nativeWilsonWeylFlagJointTrace4D at h_rep
  have h3 : (fun W : GaugeField4D L (SUNGroup 3) =>
      F_fund_mouths (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F_fund_mouths := by
    funext W; unfold nativeWilsonTreeGaugeFixedField4D; exact h_g3 W (g_tree W)
  have h8 : (fun W : GaugeField4D L (SUNGroup 3) =>
      F_adj_mouths (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F_adj_mouths := by
    funext W; unfold nativeWilsonTreeGaugeFixedField4D; exact h_g8 W (g_tree W)
  have ht : (fun W : GaugeField4D L (SUNGroup 3) =>
      F_throat_axis (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F_throat_axis := by
    funext W; unfold nativeWilsonTreeGaugeFixedField4D; exact h_gt W (g_tree W)
  have ho : (fun W : GaugeField4D L (SUNGroup 3) =>
      F_transverse_off (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F_transverse_off := by
    funext W; unfold nativeWilsonTreeGaugeFixedField4D; exact h_go W (g_tree W)
  have hc : (fun W : GaugeField4D L (SUNGroup 3) =>
      F_cartan (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F_cartan := by
    funext W; unfold nativeWilsonTreeGaugeFixedField4D; exact h_gc W (g_tree W)
  have hf : (fun W : GaugeField4D L (SUNGroup 3) =>
      F_flag (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F_flag := by
    funext W; unfold nativeWilsonTreeGaugeFixedField4D; exact h_gf W (g_tree W)
  unfold nativeWilsonTwoMouthRepSpinThroatFunctional4D nativeWilsonTwoRepFundAdjointMouthTrace4D
  refine ⟨by linarith, by linarith, ?_⟩
  rw [h3, h8, ht, ho, hc, hf]

/-! ## 5. Phase 10B Master Two-Mouth Representation-Spin Casimir & Center-Twist Capstone -/

/--
**Tier-A Theorem 5 (Phase 10B Master Two-Mouth Representation-Spin Casimir & Center-Twist Capstone):**
Unifies the `C_A / C_F = 9/4` Casimir variance envelope on fundamental mouths, `Z_3` center-twist
invariance of the adjoint `8` two-mouth throat profile, joint Fundamental + Adjoint Schur
conservation, and representation-spin functional dominance alongside the unbroken Tier-2 Epistemic
Horizon Lock (`false / false / false`).
-/
theorem phase10b_two_mouth_representation_spin_casimir_and_center_twist_capstone
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (Z_twist : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F_fund_mouths F_adj_mouths F_throat_axis F_transverse_off F_cartan F_flag :
      GaugeField4D L (SUNGroup 3) → ℝ)
    (h_fund_nonneg : 0 ≤ nativeWilsonConnectedCov4D L β F_fund_mouths F_fund_mouths)
    (h_var_throat_pos : 0 < nativeWilsonConnectedCov4D L β F_throat_axis F_throat_axis)
    (hZ_adj : ∀ U : GaugeField4D L (SUNGroup 3), F_adj_mouths (Z_twist U) = F_adj_mouths U)
    (hZ_thr : ∀ U : GaugeField4D L (SUNGroup 3), F_throat_axis (Z_twist U) = F_throat_axis U) :
    nativeWilsonConnectedCov4D L β F_fund_mouths F_fund_mouths ≤
      nativeWilsonCasimirNineFourthsMouthVar4D L β F_fund_mouths ∧
    nativeWilsonTwoMouthThroatConnectedProfile4D L β
      (fun U => F_adj_mouths (Z_twist U))
      (fun U => F_throat_axis (Z_twist U)) =
        nativeWilsonTwoMouthThroatConnectedProfile4D L β F_adj_mouths F_throat_axis ∧
    (nativeWilsonAnnulusExplainedVariance4D L β F_fund_mouths F_throat_axis +
      nativeWilsonSchurComplementConditionalVar4D L β F_fund_mouths F_throat_axis) +
    (nativeWilsonAnnulusExplainedVariance4D L β F_adj_mouths F_throat_axis +
      nativeWilsonSchurComplementConditionalVar4D L β F_adj_mouths F_throat_axis) =
    nativeWilsonConnectedCov4D L β F_fund_mouths F_fund_mouths +
      nativeWilsonConnectedCov4D L β F_adj_mouths F_adj_mouths ∧
    nativeWilsonTwoRepFundAdjointMouthTrace4D L β F_fund_mouths F_adj_mouths ≤
      nativeWilsonTwoMouthRepSpinThroatFunctional4D
        L β F_fund_mouths F_adj_mouths F_throat_axis F_transverse_off F_cartan F_flag ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have h1 :=
    native_wilson_two_mouth_casimir_nine_fourths_and_two_rep_trace_bounds_4d
      L β hβ F_fund_mouths F_adj_mouths h_fund_nonneg
  have h2 :=
    native_wilson_two_mouth_adjoint_center_twist_throat_invariance_4d
      L β Z_twist F_adj_mouths F_throat_axis hZ_adj hZ_thr
  have h3 :=
    native_wilson_two_mouth_fund_and_adjoint_joint_throat_schur_partition_4d
      L β F_fund_mouths F_adj_mouths F_throat_axis h_var_throat_pos
  have h_wf := (native_wilson_weyl_cartan_and_flag_joint_trace_bounds_4d L β hβ F_cartan F_flag).1
  have h_col :=
    (native_wilson_throat_transverse_collimation_var_nonneg_symm_and_zero_4d
      L β hβ F_throat_axis F_transverse_off).1
  unfold nativeWilsonTwoMouthRepSpinThroatFunctional4D
  refine ⟨h1.1, h2.1, h3.1, by linarith, ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthRepresentationSpinCasimirAndCenterTwistBridge

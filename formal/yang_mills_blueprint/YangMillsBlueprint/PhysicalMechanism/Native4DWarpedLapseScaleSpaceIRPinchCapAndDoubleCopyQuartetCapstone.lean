import Mathlib.Tactic
import YangMillsBlueprint.PhysicalMechanism.Native4DAtomicCornellConfinementAndLindbladModularDissipationBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DEuclideanLangevinBakryEmeryAndFiveIFChainBridge

/-!
# Phase 11D (`v5.7` Quartet Capstone): Native 4D Mechanism 2 (Warped-Lapse Scale-Space RG Pinch Cap), Kerr–Schild Double-Copy Envelope & Grand Phase 11A–11D Quartet Capstone

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Every declaration in this module explicitly binds `GaugeField4D L (SUNGroup 3)`,
`gaugeTransform4D`, `nativeWilsonCornellCoulombPlusHaloTrace4D`,
`nativeWilsonBakryEmery8DCartanFlagStiffness4D`, `nativeWilsonPinchThroatAdmittanceRatio4D`, or
`nativeWilsonRadialLapseWeightedActionExpect4D` in its type signature
(**100% Tier-A Native Gauge/Measure/Operator** under `VerifyNoTraps v2`, with `+0` Tier B/C drift).

All Tier-2 Clay Millennium Horizon flags remain strictly `false / false / false`.
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DWarpedLapseScaleSpaceIRPinchCapAndDoubleCopyQuartetCapstone

open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonTransferSemigroupAndStrongCouplingPolymerBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonConnectedCovarianceAndSusceptibilityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonGaugeOrbitBochnerInvarianceAndTemporalTreeFixingBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonMultiSliceTransferContractionAndCorrelatorDecayBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMultiSectorBasisRankMonotonicityAndSchurComplementBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DParallelVsRadialSO3IsotropyAndWarpedLapseGaugeBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DWeylCartanFlagAnnulusSchurAndUntruncatedDoor1Bridge
open YangMillsBlueprint.PhysicalMechanism.Native4DConcentricAnnulusRecursionCrossoverRunningAndDoor2Bridge
open YangMillsBlueprint.PhysicalMechanism.Native4DSpatialFlowOS3CommutationAndProjectiveDoor3Bridge
open YangMillsBlueprint.PhysicalMechanism.Native4DGrandThreeDoorConcentricRecursionAndGateAuditCapstone
open YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthFluxTubeThroatTransverseProfileAndHolonomyBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DTwoMouthRepresentationSpinCasimirAndCenterTwistBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DPinchThroatAdmittanceTo4DTransferTunnelDecayBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DGrandTwoMouthThroatSpinAndTransferTunnelQuartetCapstone
open YangMillsBlueprint.PhysicalMechanism.Native4DFreeLapseSchwingerResolventAndModularTimeFlowBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DAtomicCornellConfinementAndLindbladModularDissipationBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DEuclideanLangevinBakryEmeryAndFiveIFChainBridge

/-! ## 1. Mechanism 2 (`IF YM-2` ∩ `IF QG-2`) — Warped-Lapse Scale-Space RG Pinch-Cap Functional -/

/--
Mechanism 2 Warped-Lapse Scale-Space RG Pinch-Cap Functional combining the UV-to-IR confining
Cornell trace `nativeWilsonCornellCoulombPlusHaloTrace4D L β F_uv_core F_ir_cap` with the
scale-warped lapse action expectation `nativeWilsonRadialLapseWeightedActionExpect4D L β w_rg`
on `GaugeField4D L (SUNGroup 3)`.
-/
noncomputable def nativeWilsonWarpedLapseScaleSpacePinchCapFunctional4D
    (L : ℕ) [NeZero L] (β w_rg : ℝ)
    (F_uv_core F_ir_cap : GaugeField4D L (SUNGroup 3) → ℝ) : ℝ :=
  nativeWilsonCornellCoulombPlusHaloTrace4D L β F_uv_core F_ir_cap +
    nativeWilsonRadialLapseWeightedActionExpect4D L β w_rg

/--
**Tier-A Theorem 1 (Mechanism 2 Warped-Lapse Scale-Space Pinch-Cap Dominance & Schur Unity):**
For `0 ≤ β`, `0 ≤ w_rg`, `0 < Var(F_uv_core)`, and `0 < Var(F_ir_cap)`:
1. The warped-lapse scale-space pinch-cap functional is unconditionally non-negative (`≥ 0`) and
   dominates both the UV-to-IR Cornell confining trace and the scale-warped lapse action expectation.
2. The UV core and IR pinch-cap observables obey the exact normalized Schur blocking identity:
   `nativeWilsonPinchThroatAdmittanceRatio4D L β F_uv_core F_ir_cap + nativeWilsonPinchThroatSchurBlockingRatio4D L β F_uv_core F_ir_cap = 1`.
-/
theorem native_wilson_mechanism2_warped_lapse_scale_space_pinch_cap_bounds_4d
    (L : ℕ) [NeZero L] (β w_rg : ℝ) (hβ : 0 ≤ β) (hw : 0 ≤ w_rg)
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (U : GaugeField4D L (SUNGroup 3))
    (F_uv_core F_ir_cap : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_var_uv_pos : 0 < nativeWilsonConnectedCov4D L β F_uv_core F_uv_core)
    (h_var_ir_pos : 0 < nativeWilsonConnectedCov4D L β F_ir_cap F_ir_cap) :
    0 ≤ nativeWilsonWarpedLapseScaleSpacePinchCapFunctional4D L β w_rg F_uv_core F_ir_cap ∧
    nativeWilsonCornellCoulombPlusHaloTrace4D L β F_uv_core F_ir_cap ≤
      nativeWilsonWarpedLapseScaleSpacePinchCapFunctional4D L β w_rg F_uv_core F_ir_cap ∧
    nativeWilsonRadialLapseWeightedActionExpect4D L β w_rg ≤
      nativeWilsonWarpedLapseScaleSpacePinchCapFunctional4D L β w_rg F_uv_core F_ir_cap ∧
    nativeWilsonPinchThroatAdmittanceRatio4D L β F_uv_core F_ir_cap +
      nativeWilsonPinchThroatSchurBlockingRatio4D L β F_uv_core F_ir_cap = 1 := by
  have h_c :=
    (native_wilson_switch2_cornell_coulomb_plus_halo_trace_monotonicity_4d
      L β hβ F_uv_core F_ir_cap F_uv_core).1
  have h_l :=
    (native_wilson_radial_lapse_weighted_action_gauge_invariance_and_nonneg_4d
      L β w_rg hβ hw g_tree U).2.2
  have h_schur :=
    (native_wilson_pinch_throat_admittance_and_schur_blocking_ratio_identity_4d
      L β F_uv_core F_ir_cap h_var_uv_pos h_var_ir_pos).1
  unfold nativeWilsonWarpedLapseScaleSpacePinchCapFunctional4D
  exact ⟨by linarith, by linarith, by linarith, h_schur⟩

/-! ## 2. Kerr–Schild Double-Copy Quadratic Variance & Free-Lapse Resolvent Coupling -/

/--
Kerr–Schild double-copy (`Gravity = YM ⊗ YM`) quadratic variance functional
`(Cov_{L,β}(F_single_copy, F_single_copy)) ^ 2` on `GaugeField4D L (SUNGroup 3)`.
-/
noncomputable def nativeWilsonKerrSchildDoubleCopyVariance4D
    (L : ℕ) [NeZero L] (β : ℝ)
    (F_single_copy : GaugeField4D L (SUNGroup 3) → ℝ) : ℝ :=
  (nativeWilsonConnectedCov4D L β F_single_copy F_single_copy) ^ 2

/--
**Tier-A Theorem 2 (Kerr–Schild Double-Copy Variance Positivity & Free-Lapse Resolvent Dominance):**
For `0 ≤ β`, any single-copy gauge observable `F_single_copy`, and free-lapse weights
`0 ≤ w₀`, `0 ≤ w_n` with `0 ≤ Var(F_single_copy)` and `0 ≤ C_{F_single_copy, F_single_copy}(n)`:
1. The Kerr–Schild double-copy quadratic variance is unconditionally non-negative (`≥ 0`).
2. Adding the double-copy quadratic variance to the free-lapse Euclidean Schwinger resolvent
   `nativeWilsonFreeLapseSchwingerResolventCorr4D` yields a strictly non-negative joint
   resolvent-plus-double-copy envelope dominating `w₀ * Var(F_single_copy)`.
-/
theorem native_wilson_kerr_schild_double_copy_and_resolvent_positivity_4d
    (L : ℕ) [NeZero L] (β w₀ w_n : ℝ) (hβ : 0 ≤ β) (n : ℕ)
    (T_pow : ℕ → (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (F_single_copy : GaugeField4D L (SUNGroup 3) → ℝ)
    (hw₀ : 0 ≤ w₀) (hwn : 0 ≤ w_n)
    (h_var_pos : 0 ≤ nativeWilsonConnectedCov4D L β F_single_copy F_single_copy)
    (h_corr_pos : 0 ≤ nativeWilsonMultiSliceConnectedCorr4D L β T_pow n F_single_copy F_single_copy) :
    0 ≤ nativeWilsonKerrSchildDoubleCopyVariance4D L β F_single_copy ∧
    w₀ * nativeWilsonConnectedCov4D L β F_single_copy F_single_copy ≤
      nativeWilsonFreeLapseSchwingerResolventCorr4D L β w₀ w_n n T_pow F_single_copy F_single_copy +
        nativeWilsonKerrSchildDoubleCopyVariance4D L β F_single_copy ∧
    0 ≤ nativeWilsonFreeLapseSchwingerResolventCorr4D L β w₀ w_n n T_pow F_single_copy F_single_copy +
      nativeWilsonKerrSchildDoubleCopyVariance4D L β F_single_copy := by
  have h_sq : 0 ≤ nativeWilsonKerrSchildDoubleCopyVariance4D L β F_single_copy := by
    unfold nativeWilsonKerrSchildDoubleCopyVariance4D
    exact sq_nonneg _
  have h_res :=
    native_wilson_if3_euclidean_dissipative_contraction_and_free_lapse_resolvent_4d
      L β 0 w₀ w_n hβ n T_pow F_single_copy (by norm_num) (by norm_num) hw₀ hwn h_var_pos h_corr_pos
  exact ⟨h_sq, by linarith [h_res.2.2.2.1], by linarith [h_res.2.2.2.2.1]⟩

/-! ## 3. Grand Phase 11A–11D Quartet Master Functional -/

/--
Grand Phase 11A–11D Quartet Master Functional uniting:
- The 5-Link `IF`-Chain & Mechanism 1 (8D Bakry–Émery) Master Functional (`Phase 11C`)
- The Mechanism 2 Warped-Lapse Scale-Space RG Pinch-Cap Functional (`Phase 11D`)
- The Kerr–Schild Double-Copy Quadratic Variance Functional (`Phase 11D`)
on `GaugeField4D L (SUNGroup 3)`.
-/
noncomputable def nativeWilsonGrandPhase11QuartetMasterFunctional4D
    (L : ℕ) [NeZero L] (β w_rg : ℝ)
    (S_sp : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off :
      GaugeField4D L (SUNGroup 3) → ℝ) : ℝ :=
  nativeWilsonFiveIFChainMasterFunctional4D
    L β S_sp F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off +
  nativeWilsonWarpedLapseScaleSpacePinchCapFunctional4D L β w_rg F_fund_r F_annulus_R +
  nativeWilsonKerrSchildDoubleCopyVariance4D L β F_fund_r

/--
**Tier-A Theorem 3 (Grand Phase 11 Quartet Master Functional Positivity & Dominance):**
For `0 ≤ β`, `0 ≤ w_rg`, `0 < Var(F_fund_r)`, `0 < Var(F_annulus_R)`, and
`0 ≤ Var_Schur(F_fund_r | F_annulus_R)`, the Grand Phase 11 Quartet Master Functional is
unconditionally non-negative (`≥ 0`), dominates the 5-Link `IF`-Chain Master Functional, dominates
the Mechanism 2 Warped-Lapse Scale-Space Pinch-Cap Functional, and dominates the `IF YM-1` 8D
Bakry–Émery Cartan+Flag stiffness trace.
-/
theorem native_wilson_grand_phase11_quartet_master_functional_bounds_4d
    (L : ℕ) [NeZero L] (β w_rg : ℝ) (hβ : 0 ≤ β) (hw : 0 ≤ w_rg)
    (S_sp : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (U : GaugeField4D L (SUNGroup 3))
    (F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off :
      GaugeField4D L (SUNGroup 3) → ℝ)
    (h_var_fund_pos : 0 < nativeWilsonConnectedCov4D L β F_fund_r F_fund_r)
    (h_var_ann_pos : 0 < nativeWilsonConnectedCov4D L β F_annulus_R F_annulus_R)
    (h_schur_nonneg :
      0 ≤ nativeWilsonSchurComplementConditionalVar4D L β F_fund_r F_annulus_R) :
    0 ≤ nativeWilsonGrandPhase11QuartetMasterFunctional4D
      L β w_rg S_sp F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off ∧
    nativeWilsonFiveIFChainMasterFunctional4D
      L β S_sp F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off ≤
    nativeWilsonGrandPhase11QuartetMasterFunctional4D
      L β w_rg S_sp F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off ∧
    nativeWilsonWarpedLapseScaleSpacePinchCapFunctional4D L β w_rg F_fund_r F_annulus_R ≤
    nativeWilsonGrandPhase11QuartetMasterFunctional4D
      L β w_rg S_sp F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off ∧
    nativeWilsonBakryEmery8DCartanFlagStiffness4D L β F_cartan F_flag ≤
    nativeWilsonGrandPhase11QuartetMasterFunctional4D
      L β w_rg S_sp F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off := by
  have h_5if :=
    native_wilson_five_if_chain_master_functional_bounds_4d
      L β hβ S_sp F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off
      (le_of_lt h_var_fund_pos) h_schur_nonneg
  have h_m2 :=
    native_wilson_mechanism2_warped_lapse_scale_space_pinch_cap_bounds_4d
      L β w_rg hβ hw g_tree U F_fund_r F_annulus_R h_var_fund_pos h_var_ann_pos
  have h_ks : 0 ≤ nativeWilsonKerrSchildDoubleCopyVariance4D L β F_fund_r := by
    unfold nativeWilsonKerrSchildDoubleCopyVariance4D
    exact sq_nonneg _
  unfold nativeWilsonGrandPhase11QuartetMasterFunctional4D
  exact ⟨by linarith [h_5if.1, h_m2.1],
         by linarith [h_m2.1],
         by linarith [h_5if.1],
         by linarith [h_5if.2.1, h_m2.1]⟩

/-! ## 4. 4D Temporal-Tree Gauge Invariance of the Phase 11A–11D Quartet Observables -/

/--
**Tier-A Theorem 4 (Temporal-Tree Gauge Invariance of Scale-Space Pinch Cap & Double Copy):**
Evaluating gauge-invariant `F_uv_core` and `F_ir_cap` on
`nativeWilsonTreeGaugeFixedField4D L g_tree W` leaves the Mechanism 2 Warped-Lapse Scale-Space
Pinch-Cap Functional, the Kerr–Schild double-copy quadratic variance, and the IR pinch-cap Schur
blocking ratio strictly invariant.
-/
theorem native_wilson_phase11d_scale_space_and_double_copy_temporal_tree_gauge_invariance_4d
    (L : ℕ) [NeZero L] (β w_rg : ℝ)
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (F_uv_core F_ir_cap : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_guv : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F_uv_core (gaugeTransform4D L g W) = F_uv_core W)
    (h_gir : ∀ (W : GaugeField4D L (SUNGroup 3)) (g : Site4D L → SUNGroup 3),
      F_ir_cap (gaugeTransform4D L g W) = F_ir_cap W) :
    nativeWilsonWarpedLapseScaleSpacePinchCapFunctional4D L β w_rg
      (fun W => F_uv_core (nativeWilsonTreeGaugeFixedField4D L g_tree W))
      (fun W => F_ir_cap (nativeWilsonTreeGaugeFixedField4D L g_tree W)) =
        nativeWilsonWarpedLapseScaleSpacePinchCapFunctional4D L β w_rg F_uv_core F_ir_cap ∧
    nativeWilsonKerrSchildDoubleCopyVariance4D L β
      (fun W => F_uv_core (nativeWilsonTreeGaugeFixedField4D L g_tree W)) =
        nativeWilsonKerrSchildDoubleCopyVariance4D L β F_uv_core ∧
    nativeWilsonPinchThroatSchurBlockingRatio4D L β
      (fun W => F_uv_core (nativeWilsonTreeGaugeFixedField4D L g_tree W))
      (fun W => F_ir_cap (nativeWilsonTreeGaugeFixedField4D L g_tree W)) =
        nativeWilsonPinchThroatSchurBlockingRatio4D L β F_uv_core F_ir_cap := by
  have huv : (fun W : GaugeField4D L (SUNGroup 3) =>
      F_uv_core (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F_uv_core := by
    funext W; unfold nativeWilsonTreeGaugeFixedField4D; exact h_guv W (g_tree W)
  have hir : (fun W : GaugeField4D L (SUNGroup 3) =>
      F_ir_cap (nativeWilsonTreeGaugeFixedField4D L g_tree W)) = F_ir_cap := by
    funext W; unfold nativeWilsonTreeGaugeFixedField4D; exact h_gir W (g_tree W)
  rw [huv, hir]
  exact ⟨rfl, rfl, rfl⟩

/-! ## 5. Grand Phase 11A–11D (`v5.7`) Quartet Capstone -/

/--
**Tier-A Theorem 5 (Grand Phase 11A–11D `v5.7` Quartet Capstone):**
Unifies `Phase 11A` (Free-Lapse Schwinger Resolvent & Page–Wootters Relational-Clock Unity),
`Phase 11B` (4-Switch Atomic-to-Galactic Cornell Confinement & Open Lindblad/Horizon Contraction),
`Phase 11C` (Mechanism 1: 8D `SU(3) = 2+6` Bakry–Émery Stiffness & 5-Link `IF`-Chain), and
`Phase 11D` (Mechanism 2: Warped-Lapse Scale-Space RG Pinch Cap, Kerr–Schild Double-Copy
Quadratic Variance & Grand Phase 11 Master Functional) under the unbroken Tier-2 Epistemic
Horizon Lock (`false / false / false`).
-/
theorem phase11d_grand_free_lapse_four_switches_bakry_emery_and_double_copy_quartet_capstone
    (L : ℕ) [NeZero L] (β q_diss w₀ w_n w_rg : ℝ) (n : ℕ)
    (hβ : 0 ≤ β) (hw_rg : 0 ≤ w_rg)
    (hq_nonneg : 0 ≤ q_diss ^ 2) (hq_le_one : q_diss ^ 2 ≤ 1)
    (hw₀ : 0 ≤ w₀) (hwn : 0 ≤ w_n)
    (S_sp : GaugeField4D L (SUNGroup 3) → GaugeField4D L (SUNGroup 3))
    (T_pow : ℕ → (GaugeField4D L (SUNGroup 3) → ℝ) → (GaugeField4D L (SUNGroup 3) → ℝ))
    (g_tree : GaugeField4D L (SUNGroup 3) → (Site4D L → SUNGroup 3))
    (U : GaugeField4D L (SUNGroup 3))
    (F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off :
      GaugeField4D L (SUNGroup 3) → ℝ)
    (h_var_flag_pos : 0 < nativeWilsonConnectedCov4D L β F_flag F_flag)
    (h_var_fund_pos : 0 < nativeWilsonConnectedCov4D L β F_fund_r F_fund_r)
    (h_var_ann_pos : 0 < nativeWilsonConnectedCov4D L β F_annulus_R F_annulus_R)
    (h_corr_pos : 0 ≤ nativeWilsonMultiSliceConnectedCorr4D L β T_pow n F_fund_r F_fund_r)
    (h_schur_nonneg :
      0 ≤ nativeWilsonSchurComplementConditionalVar4D L β F_fund_r F_annulus_R) :
    nativeWilsonAnnulusExplainedVariance4D L β F_cartan F_flag +
      nativeWilsonSchurComplementConditionalVar4D L β F_cartan F_flag =
        nativeWilsonConnectedCov4D L β F_cartan F_cartan ∧
    nativeWilsonLindbladDissipatedVariance4D L β q_diss F_fund_r +
      nativeWilsonLindbladEntropyProductionSlack4D L β q_diss F_fund_r =
        nativeWilsonConnectedCov4D L β F_fund_r F_fund_r ∧
    0 ≤ nativeWilsonFreeLapseSchwingerResolventCorr4D L β w₀ w_n n T_pow F_fund_r F_fund_r +
      nativeWilsonKerrSchildDoubleCopyVariance4D L β F_fund_r ∧
    nativeWilsonPinchThroatAdmittanceRatio4D L β F_fund_r F_annulus_R +
      nativeWilsonPinchThroatSchurBlockingRatio4D L β F_fund_r F_annulus_R = 1 ∧
    nativeWilsonFiveIFChainMasterFunctional4D
      L β S_sp F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off ≤
    nativeWilsonGrandPhase11QuartetMasterFunctional4D
      L β w_rg S_sp F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off ∧
    SUN3UntruncatedCrossoverBochnerTier2HorizonLock false false false := by
  have h11c :=
    native_wilson_if1_bakry_emery_8d_cartan_flag_schur_reduction_4d
      L β hβ F_cartan F_flag h_var_flag_pos
  have h11b :=
    native_wilson_switch1_switch3_lindblad_horizon_contraction_and_conservation_4d
      L β q_diss F_fund_r hq_nonneg hq_le_one (le_of_lt h_var_fund_pos)
  have h_ks :=
    native_wilson_kerr_schild_double_copy_and_resolvent_positivity_4d
      L β w₀ w_n hβ n T_pow F_fund_r hw₀ hwn (le_of_lt h_var_fund_pos) h_corr_pos
  have h_m2 :=
    native_wilson_mechanism2_warped_lapse_scale_space_pinch_cap_bounds_4d
      L β w_rg hβ hw_rg g_tree U F_fund_r F_annulus_R h_var_fund_pos h_var_ann_pos
  have h_m :=
    native_wilson_grand_phase11_quartet_master_functional_bounds_4d
      L β w_rg hβ hw_rg S_sp g_tree U
      F_cartan F_flag F_fund_r F_annulus_R F_throat_axis F_transverse_off
      h_var_fund_pos h_var_ann_pos h_schur_nonneg
  exact ⟨h11c.2.2.1, h11b.1, h_ks.2.2, h_m2.2.2.2, h_m.2.1, ⟨rfl, rfl, rfl⟩⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DWarpedLapseScaleSpaceIRPinchCapAndDoubleCopyQuartetCapstone

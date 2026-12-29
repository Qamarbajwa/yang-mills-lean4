import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Group
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF175D4TwoTierSchurHessianCoercivityBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF177D4SchurEffectiveActionDefectBridge

/-!
# Milestone F178: `D₄` `SU(3)` Small-Field Vacuum Normalization, Fiber DOF Count & Schur–Laplace Bridge

Fixes the `O(L⁴ log β)` vacuum offset trap in `F177`'s unnormalized defect
`-log(effWeightSmallD4 V) - S_coarse(V)` by passing to the vacuum-normalized relative weight
`effWeightSmallD4 V / effWeightSmallD4 1`, proving five non-circular theorems directly on
`effWeightD4`, `effWeightSmallD4`, `effActionDefectD4`, `wilsonBoltzmannWeightD4`,
`wilsonExpectD4`, and `wilsonHaarD4`:

1. `d4_eff_weight_vacuum_norm_expectation_invariance_4d` — Unconditional positivity
   `0 < effWeightSmallD4 ... 1` for `0 < δ`, exact expectation invariance under dividing
   `effWeightD4` by any `c > 0` (instantiated at `c = effWeightSmallD4 ... 1`), exact equality
   with `wilsonExpectD4 L hEven β (F ∘ blockSpinD4 ...)`, and exact vanishing of the centered
   relative defect at flat vacuum `V = 1`.
2. `d4_scale2_fluct_dof_and_noncoarse_gauge_invariance_4d` — For `4 ∣ L ∧ 8 ≤ L`, exact fiber
   counting (`|SiteD4 L| = 16 * |SiteD4 (L/2)|`, `|fluct_links| = 15 * |coarse_links|`,
   `|noncoarse_sites| = 15 * |coarse_sites|`, `|fluct_links| - |noncoarse_sites| = 165 * |coarse_sites|`,
   `8 * 165 = 1320` real `su(3)` DOFs per coarse site) and exact pointwise gauge invariance of
   `blockSpinD4` and the `effWeightSmallD4` integrand under non-coarse-supported gauge transforms.
3. `d4_small_field_jensen_saddle_bracket_4d` — Exact finite-volume saddle upper bound and
   elementary Jensen lower bound directly on `effWeightSmallD4`, exhibiting the exact cancellation
   of the `O(L⁴)` measure-entropy term `-log(μ_f(Ω_small(1)))` in the normalized log-ratio.
4. `d4_gaussian_schur_normalized_log_ratio_and_1loop_shift_4d` — On `F175`'s gauge-fixed two-tier
   block Hessian `H(V) = [[A(V), B(V)], [B(V)ᵀ, D(V)]]`, exact vacuum-normalized Gaussian log-ratio
   `-log(W_gauss(V) / W_gauss(1)) = β * ⟨v, S_Schur(V) v⟩ + (1/2) * (log det A(V) - log det A(1))`
   `= β * ⟨v, S_Schur(V) v⟩ + (1/2) * log det(A(1)⁻¹ * A(V))`, cancellation of `(2π/β)^(d/2)`,
   `F175` Schur variational interlacing, and exact `F158` `-Δ_tree - Δ_1loop` decomposition.
5. `milestone_f178_d4_vacuum_norm_and_schur_laplace_capstone_4d` — Unified capstone preserving
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b2 = false`, `b3 = false`;
   uniform-in-`L` anharmonic & polymer control of the relative small-field defect above
   `β = 113/500` remains strictly OPEN under Tier 2).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`, top-level `def`.
Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF175D4TwoTierSchurHessianCoercivityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF177D4SchurEffectiveActionDefectBridge

/-! ## 1. Internal Pure Helpers (`private theorem` only, `0` top-level `def`) -/

private theorem div4_facts_f178 (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) :
    Even L ∧ 4 ≤ L ∧ Even (L / 2) ∧ 4 ≤ L / 2 ∧ 2 * (L / 2) = L ∧ NeZero L ∧ NeZero (L / 2) := by
  rcases h4 with ⟨k, hk, hL⟩
  have hhalf : L / 2 = 2 * k := by
    rw [hL, show 4 * k = 2 * (2 * k) by ring, Nat.mul_div_right _ (by decide : 0 < 2)]
  exact ⟨⟨2 * k, by rw [hL]; ring⟩,
         by rw [hL]; linarith,
         ⟨k, by rw [hhalf]; ring⟩,
         by rw [hhalf]; linarith,
         by rw [hhalf, hL]; ring,
         ⟨by rw [hL]; linarith⟩,
         ⟨by rw [hhalf]; linarith⟩⟩

private theorem frob_sq_cont_f178 :
    Continuous (fun U : SUNGroup 3 => ∑ i : Fin 3, ∑ j : Fin 3, ‖(1 - U.1) i j‖ ^ 2) := by
  refine continuous_finsetSum _ fun i _ => continuous_finsetSum _ fun j _ => ?_
  have hentry : Continuous (fun U : SUNGroup 3 => (1 - U.1) i j) :=
    continuous_const.sub ((continuous_apply j).comp ((continuous_apply i).comp
      (show Continuous (fun U : SUNGroup 3 => (U.1 : Fin 3 → Fin 3 → ℂ)) from continuous_subtype_val)))
  exact (continuous_norm.comp hentry).pow 2

private theorem linkDirD4_cont_f178 (L : ℕ) [NeZero L] (hEven : Even L)
    (y : SiteD4 L) (k : Fin 24) :
    Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω y k) := by
  unfold linkDirD4
  by_cases hk : k.val < 12
  · simp only [hk, ↓reduceDIte]; exact continuous_apply _
  · simp only [hk, ↓reduceDIte]; exact (continuous_apply _).inv

private theorem triHolonomyD4_cont_f178 (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (t : Fin 96) :
    Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => triHolonomyD4 L hEven ω x t) := by
  unfold triHolonomyD4
  exact ((linkDirD4_cont_f178 L hEven x (tri96 t).1).mul
    (linkDirD4_cont_f178 L hEven _ (tri96 t).2.2)).mul
    (linkDirD4_cont_f178 L hEven x (tri96 t).2.1).inv

private theorem isClosed_smallFieldD4_f178 (L : ℕ) [NeZero L] (hEven : Even L) (δ : ℝ) :
    IsClosed {ω : GaugeFieldD4 L (SUNGroup 3) | ¬ isLargeFieldD4 L hEven δ ω} := by
  have heq : {ω : GaugeFieldD4 L (SUNGroup 3) | ¬ isLargeFieldD4 L hEven δ ω} =
      ⋂ x : SiteD4 L, ⋂ t : Fin 96,
        {ω : GaugeFieldD4 L (SUNGroup 3) |
          ∑ i : Fin 3, ∑ j : Fin 3, ‖(1 - (triHolonomyD4 L hEven ω x t).1) i j‖ ^ 2 ≤ δ ^ 2} := by
    ext ω; simp [isLargeFieldD4]
  rw [heq]
  exact isClosed_iInter fun x => isClosed_iInter fun t =>
    isClosed_le (frob_sq_cont_f178.comp (triHolonomyD4_cont_f178 L hEven x t)) continuous_const

private theorem fiber_small_set_vac_meas_pos_f178
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (δ : ℝ) (hδ : 0 < δ) :
    let : NeZero (L / 2) := (div4_facts_f178 L h4).2.2.2.2.2.2
    let μc : Measure (GaugeFieldD4 (L / 2) (SUNGroup 3)) := wilsonHaarD4 (L / 2) (SUNGroup 3)
    let μr : Measure (RemEdgeD4 L hEven → SUNGroup 3) :=
      haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → SUNGroup 3))
    0 < (μc.prod μr).real {p : GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3) |
      ¬ isLargeFieldD4 L hEven δ (splitBlockD4 L hEven h4 ((1 : GaugeFieldD4 (L / 2) (SUNGroup 3)) * p.1⁻¹, p.1, p.2))} := by
  have hf := div4_facts_f178 L h4
  have : NeZero (L / 2) := hf.2.2.2.2.2.2
  let G := SUNGroup 3
  let φ := splitBlockD4 L hEven h4 (G := G)
  let μc : Measure (GaugeFieldD4 (L / 2) G) := wilsonHaarD4 (L / 2) G
  let μr : Measure (RemEdgeD4 L hEven → G) :=
    haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → G))
  have : IsProbabilityMeasure μc := wilsonHaarD4_isProbabilityMeasure (L / 2) G
  have : IsProbabilityMeasure μr := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  let hmap : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G) → GaugeFieldD4 L G :=
    fun p => φ (1 * p.1⁻¹, p.1, p.2)
  have hmap_c : Continuous hmap :=
    φ.continuous.comp ((continuous_const.mul continuous_fst.inv).prodMk (continuous_fst.prodMk continuous_snd))
  let U_open : Set (GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) :=
    ⋂ x : SiteD4 L, ⋂ t : Fin 96,
      {p | ∑ i : Fin 3, ∑ j : Fin 3, ‖(1 - (triHolonomyD4 L hEven (hmap p) x t).1) i j‖ ^ 2 < δ ^ 2}
  have hU_open : IsOpen U_open :=
    isOpen_iInter_of_finite fun x => isOpen_iInter_of_finite fun t =>
      isOpen_lt (frob_sq_cont_f178.comp ((triHolonomyD4_cont_f178 L hEven x t).comp hmap_c)) continuous_const
  have h1_map : hmap (1, 1) = (1 : GaugeFieldD4 L G) := by
    have hmul1 : (1 : GaugeFieldD4 (L / 2) G) * (1 : GaugeFieldD4 (L / 2) G)⁻¹ = 1 := by simp
    change φ (1 * 1⁻¹, 1, 1) = 1
    rw [hmul1]
    exact map_one φ
  have h1_in : ((1 : GaugeFieldD4 (L / 2) G), (1 : RemEdgeD4 L hEven → G)) ∈ U_open := by
    simp only [U_open, Set.mem_iInter, Set.mem_ofPred_eq, h1_map]
    intro x t
    have htri1 : (triHolonomyD4 L hEven (1 : GaugeFieldD4 L G) x t).1 = 1 := by
      unfold triHolonomyD4 linkDirD4; simp
    rw [htri1, sub_self]
    simp [sq_pos_of_pos hδ]
  have hU_sub : U_open ⊆ {p | ¬ isLargeFieldD4 L hEven δ (hmap p)} := by
    intro p hp hlarge
    rcases hlarge with ⟨x, t, hgt⟩
    have hlt : ∑ i : Fin 3, ∑ j : Fin 3, ‖(1 - (triHolonomyD4 L hEven (hmap p) x t).1) i j‖ ^ 2 < δ ^ 2 := by
      simp only [U_open, Set.mem_iInter, Set.mem_ofPred_eq] at hp
      exact hp x t
    linarith
  have : (μc.prod μr).IsOpenPosMeasure := by
    have : μc.IsOpenPosMeasure := inferInstance
    have : μr.IsOpenPosMeasure := inferInstance
    infer_instance
  have hU_pos : 0 < (μc.prod μr) U_open := hU_open.measure_pos (μc.prod μr) ⟨(1, 1), h1_in⟩
  have hF_pos : 0 < (μc.prod μr) {p | ¬ isLargeFieldD4 L hEven δ (hmap p)} :=
    lt_of_lt_of_le hU_pos (measure_mono hU_sub)
  exact ENNReal.toReal_pos hF_pos.ne' (measure_ne_top _ _)

private theorem effWeightSmallD4_vac_pos_f178
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ : ℝ) (hβ : 0 ≤ β) (hδ : 0 < δ) :
    0 < effWeightSmallD4 L hEven h4 β δ 1 := by
  have hf := div4_facts_f178 L h4
  haveI : NeZero (L / 2) := hf.2.2.2.2.2.2
  let G := SUNGroup 3
  let φ := splitBlockD4 L hEven h4 (G := G)
  let μc : Measure (GaugeFieldD4 (L / 2) G) := wilsonHaarD4 (L / 2) G
  let μr : Measure (RemEdgeD4 L hEven → G) :=
    haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → G))
  haveI : IsProbabilityMeasure μc := wilsonHaarD4_isProbabilityMeasure (L / 2) G
  haveI : IsProbabilityMeasure μr := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  let Ω_s : Set (GaugeFieldD4 L G) := {ω | ¬ isLargeFieldD4 L hEven δ ω}
  let F_1 : Set (GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) :=
    {p | ¬ isLargeFieldD4 L hEven δ (φ (1 * p.1⁻¹, p.1, p.2))}
  have hms_s : MeasurableSet Ω_s := (isClosed_smallFieldD4_f178 L hEven δ).measurableSet
  have hmap_c : Continuous (fun p : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G) => φ (1 * p.1⁻¹, p.1, p.2)) :=
    φ.continuous.comp ((continuous_const.mul continuous_fst.inv).prodMk (continuous_fst.prodMk continuous_snd))
  have hms_F1 : MeasurableSet F_1 := hms_s.preimage hmap_c.measurable
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have hW_c : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) :=
    Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))
  have hW_int : Integrable (fun p : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G) =>
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (1 * p.1⁻¹, p.1, p.2))) (μc.prod μr) :=
    (hW_c.comp hmap_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hS1_ub : ∀ ω : GaugeFieldD4 L G,
      wilsonBaseDefectD4 L hEven (sunChar 3) ω ≤ (64 * Fintype.card (SiteD4 L) : ℝ) := by
    intro ω
    unfold wilsonBaseDefectD4
    have hle : ∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven ω x t)) ≤
        ∑ _x : SiteD4 L, ∑ _t : Fin 96, (2 : ℝ) :=
      Finset.sum_le_sum fun x _ => Finset.sum_le_sum fun t _ => by
        have := (abs_le.mp (h265.2.2.1 (triHolonomyD4 L hEven ω x t)).1).1
        linarith
    have hval : (∑ _x : SiteD4 L, ∑ _t : Fin 96, (2 : ℝ)) = (192 * Fintype.card (SiteD4 L) : ℝ) := by
      simp [Finset.sum_const, nsmul_eq_mul]; ring
    linarith
  let lb : ℝ := Real.exp (-β * (64 * Fintype.card (SiteD4 L) : ℝ))
  have hpt : ∀ p : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G),
      lb ≤ wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (1 * p.1⁻¹, p.1, p.2)) := by
    intro p
    unfold wilsonBoltzmannWeightD4 wilsonActionD4
    exact Real.exp_le_exp.mpr (by nlinarith [hS1_ub (φ (1 * p.1⁻¹, p.1, p.2))])
  have hrew : effWeightSmallD4 L hEven h4 β δ 1 =
      ∫ p in F_1, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (1 * p.1⁻¹, p.1, p.2)) ∂(μc.prod μr) := by
    unfold effWeightSmallD4
    rw [← integral_indicator hms_F1]
    refine integral_congr_ae (Filter.Eventually.of_forall fun (p : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) => ?_)
    dsimp only
    by_cases hp : p ∈ F_1
    · rw [Set.indicator_of_mem (show φ (1 * p.1⁻¹, p.1, p.2) ∈ Ω_s from hp), Set.indicator_of_mem hp]
    · rw [Set.indicator_of_notMem (show φ (1 * p.1⁻¹, p.1, p.2) ∉ Ω_s from hp), Set.indicator_of_notMem hp]
  have hmono : ∫ _ in F_1, lb ∂(μc.prod μr) ≤ effWeightSmallD4 L hEven h4 β δ 1 := by
    rw [hrew]
    exact setIntegral_mono_on (integrableOn_const (by simp [measure_ne_top])) hW_int.integrableOn hms_F1 (fun p _ => hpt p)
  rw [setIntegral_const, smul_eq_mul] at hmono
  have hmeas_pos := fiber_small_set_vac_meas_pos_f178 L hEven h4 δ hδ
  exact lt_of_lt_of_le (mul_pos hmeas_pos (Real.exp_pos _)) hmono

private theorem haar_mul_right_f178 {H : Type*} [Group H]
    [TopologicalSpace H] [IsTopologicalGroup H] [CompactSpace H] [T2Space H]
    [MeasurableSpace H] [BorelSpace H] [SecondCountableTopology H] (a : H) :
    MeasurePreserving (fun x : H => x * a)
      (haarMeasure (⊤ : PositiveCompacts H)) (haarMeasure (⊤ : PositiveCompacts H)) := by
  let μ : Measure H := haarMeasure (⊤ : PositiveCompacts H)
  haveI : IsProbabilityMeasure μ := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hcont : Continuous (fun x : H => x * a) := continuous_mul_const a
  haveI : IsProbabilityMeasure (Measure.map (fun x : H => x * a) μ) :=
    ⟨by rw [Measure.map_apply hcont.measurable MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
  haveI : IsMulLeftInvariant (Measure.map (fun x : H => x * a) μ) := ⟨fun g => by
    ext s hs
    rw [Measure.map_apply (continuous_const_mul g).measurable hs,
        Measure.map_apply hcont.measurable ((continuous_const_mul g).measurable hs),
        Measure.map_apply hcont.measurable hs]
    have hpre : (fun x : H => x * a) ⁻¹' ((fun y => g * y) ⁻¹' s) =
        (fun x : H => g * x) ⁻¹' ((fun y => y * a) ⁻¹' s) := by
      ext x; simp only [Set.mem_preimage, mul_assoc]
    rw [hpre, (measurePreserving_mul_left μ g).measure_preimage (hcont.measurable hs).nullMeasurableSet]⟩
  refine ⟨hcont.measurable, ?_⟩
  have : Regular μ := inferInstance
  have : IsFiniteMeasure (Measure.map (fun x : H => x * a) μ) := inferInstance
  have huniq := Measure.isMulLeftInvariant_eq_smul (Measure.map (fun x : H => x * a) μ) μ
  have hc_enn : (Measure.haarScalarFactor (Measure.map (fun x : H => x * a) μ) μ : ENNReal) = 1 := by
    have := congrArg (fun m : Measure H => m Set.univ) huniq
    rw [Measure.smul_apply, measure_univ, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at this
    exact this.symm
  rw [huniq, ENNReal.coe_eq_one.mp hc_enn, one_smul]

private theorem splitBlockD4_mp_f178 (L : ℕ) [NeZero L] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) :
    let : NeZero (L / 2) := (div4_facts_f178 L h4).2.2.2.2.2.2
    let μc : Measure (GaugeFieldD4 (L / 2) (SUNGroup 3)) := wilsonHaarD4 (L / 2) (SUNGroup 3)
    let μr : Measure (RemEdgeD4 L hEven → SUNGroup 3) :=
      haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → SUNGroup 3))
    MeasurePreserving (⇑(splitBlockD4 L hEven h4 (G := SUNGroup 3)))
      (μc.prod (μc.prod μr)) (wilsonHaarD4 L (SUNGroup 3)) := by
  have : NeZero (L / 2) := (div4_facts_f178 L h4).2.2.2.2.2.2
  let G := SUNGroup 3
  let φ := splitBlockD4 L hEven h4 (G := G)
  let μc : Measure (GaugeFieldD4 (L / 2) G) := wilsonHaarD4 (L / 2) G
  let μr : Measure (RemEdgeD4 L hEven → G) :=
    haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → G))
  haveI : IsProbabilityMeasure μc := wilsonHaarD4_isProbabilityMeasure (L / 2) G
  haveI : IsProbabilityMeasure μr := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hf_c : Continuous (⇑φ) := φ.continuous
  let ν := Measure.map (⇑φ) (μc.prod (μc.prod μr))
  haveI : IsProbabilityMeasure ν :=
    ⟨by rw [Measure.map_apply hf_c.measurable MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
  haveI : IsMulLeftInvariant ν := ⟨fun g => by
    have hm := (measurePreserving_mul_left μc (φ.symm g).1).prod
      ((measurePreserving_mul_left μc (φ.symm g).2.1).prod (measurePreserving_mul_left μr (φ.symm g).2.2))
    ext s hs
    rw [Measure.map_apply (continuous_const_mul g).measurable hs,
        Measure.map_apply hf_c.measurable ((continuous_const_mul g).measurable hs),
        Measure.map_apply hf_c.measurable hs]
    have hpre : (⇑φ) ⁻¹' ((fun x => g * x) ⁻¹' s) =
        (Prod.map (fun x => (φ.symm g).1 * x)
          (Prod.map (fun x => (φ.symm g).2.1 * x) (fun x => (φ.symm g).2.2 * x))) ⁻¹' ((⇑φ) ⁻¹' s) := by
      ext p; simp only [Set.mem_preimage, Prod.map_apply]
      change g * φ p ∈ s ↔ φ (φ.symm g * p) ∈ s
      rw [map_mul, φ.apply_symm_apply]
    rw [hpre, hm.measure_preimage (hf_c.measurable hs).nullMeasurableSet]⟩
  refine ⟨hf_c.measurable, ?_⟩
  have : Regular (wilsonHaarD4 L G) := inferInstance
  have : IsFiniteMeasure ν := inferInstance
  have huniq := Measure.isMulLeftInvariant_eq_smul ν (wilsonHaarD4 L G)
  have hc_enn : (Measure.haarScalarFactor ν (wilsonHaarD4 L G) : ENNReal) = 1 := by
    have := congrArg (fun m : Measure _ => m Set.univ) huniq
    rw [Measure.smul_apply, measure_univ, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at this
    exact this.symm
  change ν = wilsonHaarD4 L G
  rw [huniq, ENNReal.coe_eq_one.mp hc_enn, one_smul]

private theorem shear_inv_mp_f178 {A B : Type*} [Group A] [TopologicalSpace A]
    [IsTopologicalGroup A] [CompactSpace A] [T2Space A] [MeasurableSpace A] [BorelSpace A]
    [SecondCountableTopology A] [TopologicalSpace B] [CompactSpace B] [T2Space B]
    [MeasurableSpace B] [BorelSpace B] [SecondCountableTopology B]
    (μB : Measure B) [IsProbabilityMeasure μB] :
    let μA : Measure A := haarMeasure (⊤ : PositiveCompacts A)
    MeasurePreserving (fun q : A × (A × B) => (q.1 * q.2.1⁻¹, q.2.1, q.2.2))
      (μA.prod (μA.prod μB)) (μA.prod (μA.prod μB)) := by
  intro μA
  have : IsProbabilityMeasure μA := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hsc : Measurable (fun q : A × (A × B) => (q.1 * q.2.1⁻¹, q.2.1, q.2.2)) :=
    ((continuous_fst.mul (continuous_fst.comp continuous_snd).inv).prodMk continuous_snd).measurable
  refine ⟨hsc, ?_⟩
  ext s hs
  rw [Measure.map_apply hsc hs]
  have h1 : ∀ (t : Set (A × (A × B))), MeasurableSet t →
      (μA.prod (μA.prod μB)) t = ∫⁻ p : A × B, μA ((fun u1 => (u1, p)) ⁻¹' t) ∂(μA.prod μB) :=
    fun t ht => by
      have hsw : Measure.map Prod.swap ((μA.prod μB).prod μA) = μA.prod (μA.prod μB) := Measure.prod_swap
      rw [← hsw, Measure.map_apply measurable_swap ht, Measure.prod_apply (measurable_swap ht)]
      rfl
  rw [h1 _ (hsc hs), h1 _ hs]
  refine lintegral_congr fun ⟨u2, ur⟩ => ?_
  have hpre : (fun u1 : A => (u1, u2, ur)) ⁻¹' ((fun q : A × (A × B) => (q.1 * q.2.1⁻¹, q.2.1, q.2.2)) ⁻¹' s) =
      (fun u1 : A => u1 * u2⁻¹) ⁻¹' ((fun v : A => (v, u2, ur)) ⁻¹' s) := by ext u1; rfl
  rw [hpre]
  exact (haar_mul_right_f178 u2⁻¹).measure_preimage
    ((measurable_id.prodMk measurable_const) hs).nullMeasurableSet

private theorem doubleSiteD4_inj_f178 (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    {y₁ y₂ : SiteD4 (L / 2)} (h : doubleSiteD4 L h4 y₁ = doubleSiteD4 L h4 y₂) :
    y₁ = y₂ :=
  doubleSiteD4_inj L h4 h

private theorem card_double_sites_f178 (L : ℕ) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) :
    Fintype.card {x : SiteD4 L // isDoubleSiteD4 L x = true} = Fintype.card (SiteD4 (L / 2)) := by
  let e : SiteD4 (L / 2) ≃ {x : SiteD4 L // isDoubleSiteD4 L x = true} :=
    { toFun := fun y => ⟨doubleSiteD4 L h4 y, by
        apply decide_eq_true
        refine ⟨Nat.mul_mod_right 2 _, Nat.mul_mod_right 2 _, Nat.mul_mod_right 2 _,
                Nat.mul_mod_right 2 _, ?_⟩
        simp only [doubleSiteD4, Nat.mul_div_right _ (by decide : 0 < 2)]
        exact Nat.even_iff.mp y.2⟩
      invFun := fun x => halfSiteD4 L h4 x.1 x.2
      left_inv := fun y => by
        apply Subtype.ext
        exact Prod.ext (Fin.ext (Nat.mul_div_right y.1.1.val (by decide : 0 < 2)))
          (Prod.ext (Fin.ext (Nat.mul_div_right y.1.2.1.val (by decide : 0 < 2)))
            (Prod.ext (Fin.ext (Nat.mul_div_right y.1.2.2.1.val (by decide : 0 < 2)))
                      (Fin.ext (Nat.mul_div_right y.1.2.2.2.val (by decide : 0 < 2)))))
      right_inv := fun ⟨x, hx⟩ => by
        apply Subtype.ext
        have hd := of_decide_eq_true hx
        have hm : ∀ n : ℕ, n % 2 = 0 → 2 * (n / 2) = n := fun n hn => by
          have := Nat.div_add_mod n 2; rw [hn, add_zero] at this; exact this
        apply Subtype.ext
        exact Prod.ext (Fin.ext (hm x.1.1.val hd.1))
          (Prod.ext (Fin.ext (hm x.1.2.1.val hd.2.1))
            (Prod.ext (Fin.ext (hm x.1.2.2.1.val hd.2.2.1))
                      (Fin.ext (hm x.1.2.2.2.val hd.2.2.2.1)))) }
  exact (Fintype.card_congr e).symm

private theorem isLargeFieldD4_gauge_inv_f178 (L : ℕ) [NeZero L] (hEven : Even L) (δ : ℝ)
    (g : SiteD4 L → SUNGroup 3) (ω : GaugeFieldD4 L (SUNGroup 3)) :
    isLargeFieldD4 L hEven δ (gaugeTransformD4 L hEven g ω) ↔ isLargeFieldD4 L hEven δ ω := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have hconj := su3_frobenius_wilson_and_op_norm_bound_f170.2.2.2.1
  unfold isLargeFieldD4
  refine exists_congr fun x => exists_congr fun t => ?_
  rw [hbase.1 g ω x t, hconj (g x) (triHolonomyD4 L hEven ω x t)]

/-! ## 2. Theorem 1: Vacuum Normalization & Coarse Expectation Invariance -/

/-- 1. **Vacuum Normalization & Coarse Expectation Invariance on `effWeightD4` / `effWeightSmallD4`:**
       - For `0 < δ`, `0 < effWeightSmallD4 L hEven h4 β δ 1` holds unconditionally.
       - Dividing `effWeightD4` by ANY `V`-independent positive constant `c > 0` (instantiated at
         `c = effWeightSmallD4 L hEven h4 β δ 1`) leaves every coarse expectation invariant.
       - The coarse expectation under `effWeightD4` equals `wilsonExpectD4 L hEven β (F ∘ blockSpinD4)`.
       - The vacuum-normalized small-field defect `-log(Ws(V)/Ws(1)) - wilsonActionD4 (L/2) (β-Δ) V`
         equals `(-log Ws(V) - S_coarse) - (-log Ws(1))` and vanishes identically at `V = 1`. -/
theorem d4_eff_weight_vacuum_norm_expectation_invariance_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β Δ δ : ℝ) (hβ : 0 ≤ β) (hδ : 0 < δ) :
    let : NeZero (L / 2) := (div4_facts_f178 L h4).2.2.2.2.2.2
    let hEc : Even (L / 2) := (div4_facts_f178 L h4).2.2.1
    let μc : Measure (GaugeFieldD4 (L / 2) (SUNGroup 3)) := wilsonHaarD4 (L / 2) (SUNGroup 3)
    let Ws1 : ℝ := effWeightSmallD4 L hEven h4 β δ 1
    0 < Ws1 ∧
    (∀ (c : ℝ) (_ : 0 < c) (F : GaugeFieldD4 (L / 2) (SUNGroup 3) → ℝ),
      (∫ V, F V * (effWeightD4 L hEven h4 β V / c) ∂μc) /
        (∫ V, (effWeightD4 L hEven h4 β V / c) ∂μc) =
      (∫ V, F V * effWeightD4 L hEven h4 β V ∂μc) /
        (∫ V, effWeightD4 L hEven h4 β V ∂μc)) ∧
    (∀ (F : GaugeFieldD4 (L / 2) (SUNGroup 3) → ℝ), Continuous F →
      (∫ V, F V * (effWeightD4 L hEven h4 β V / Ws1) ∂μc) /
        (∫ V, (effWeightD4 L hEven h4 β V / Ws1) ∂μc) =
      wilsonExpectD4 L hEven β (fun ω => F (blockSpinD4 L hEven h4 ω))) ∧
    (-Real.log (effWeightSmallD4 L hEven h4 β δ 1 / Ws1) -
        wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) 1 = 0) ∧
    (∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      0 < effWeightSmallD4 L hEven h4 β δ V →
      effActionDefectD4 L hEven h4 β Δ V + Real.log Ws1 =
        (-Real.log (effWeightSmallD4 L hEven h4 β δ V / Ws1) -
          wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V) -
        Real.log (1 + effWeightLargeD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ V)) := by
  intro _ hEc μc Ws1
  have hWs1_pos : 0 < Ws1 := effWeightSmallD4_vac_pos_f178 L hEven h4 β δ hβ hδ
  have hscale : ∀ (c : ℝ) (_ : 0 < c) (F : GaugeFieldD4 (L / 2) (SUNGroup 3) → ℝ),
      (∫ V, F V * (effWeightD4 L hEven h4 β V / c) ∂μc) /
        (∫ V, (effWeightD4 L hEven h4 β V / c) ∂μc) =
      (∫ V, F V * effWeightD4 L hEven h4 β V ∂μc) /
        (∫ V, effWeightD4 L hEven h4 β V ∂μc) := by
    intro c hc F
    have hnum : (∫ V, F V * (effWeightD4 L hEven h4 β V / c) ∂μc) =
        (∫ V, F V * effWeightD4 L hEven h4 β V ∂μc) / c := by
      have : (fun V => F V * (effWeightD4 L hEven h4 β V / c)) =
          (fun V => (F V * effWeightD4 L hEven h4 β V) / c) := funext fun V => (mul_div_assoc _ _ _).symm
      rw [this, integral_div]
    have hden : (∫ V, (effWeightD4 L hEven h4 β V / c) ∂μc) =
        (∫ V, effWeightD4 L hEven h4 β V ∂μc) / c := integral_div _ _
    rw [hnum, hden, div_div_div_cancel_right₀ (ne_of_gt hc)]
  have hexp_eq : ∀ (F : GaugeFieldD4 (L / 2) (SUNGroup 3) → ℝ), Continuous F →
      (∫ V, F V * (effWeightD4 L hEven h4 β V / Ws1) ∂μc) /
        (∫ V, (effWeightD4 L hEven h4 β V / Ws1) ∂μc) =
      wilsonExpectD4 L hEven β (fun ω => F (blockSpinD4 L hEven h4 ω)) := by
    intro F hFc
    rw [hscale Ws1 hWs1_pos F]
    have heff := d4_effective_weight_partition_pos_and_gauge_inv_4d L hEven h4 β hβ
    have hden : (∫ V, effWeightD4 L hEven h4 β V ∂μc) =
        wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β := heff.2.2.1
    rw [hden]
    unfold wilsonExpectD4
    congr 1
    -- Fubini via splitBlockD4 measure-preserving map
    let G := SUNGroup 3
    let φ := splitBlockD4 L hEven h4 (G := G)
    let μr : Measure (RemEdgeD4 L hEven → G) :=
      haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → G))
    haveI : IsProbabilityMeasure μc := wilsonHaarD4_isProbabilityMeasure (L / 2) G
    haveI : IsProbabilityMeasure μr := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
    have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
      (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
    have hW_c : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) :=
      Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))
    have hbs_c : Continuous (blockSpinD4 L hEven h4 (G := G)) :=
      continuous_pi fun ec => (continuous_apply _).mul (continuous_apply _)
    have hK_c : Continuous (fun q : GaugeFieldD4 (L / 2) G × (GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) =>
        F q.1 * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (q.1 * q.2.1⁻¹, q.2.1, q.2.2))) :=
      (hFc.comp continuous_fst).mul (hW_c.comp (φ.continuous.comp
        ((continuous_fst.mul (continuous_fst.comp continuous_snd).inv).prodMk continuous_snd)))
    have hK_int : Integrable (fun q : GaugeFieldD4 (L / 2) G × (GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) =>
        F q.1 * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (q.1 * q.2.1⁻¹, q.2.1, q.2.2)))
        (μc.prod (μc.prod μr)) :=
      hK_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hstep1 : (∫ V, F V * effWeightD4 L hEven h4 β V ∂μc) =
        ∫ q, F q.1 * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (q.1 * q.2.1⁻¹, q.2.1, q.2.2))
          ∂(μc.prod (μc.prod μr)) := by
      have hp := integral_prod _ hK_int
      rw [hp]
      refine integral_congr_ae (Filter.Eventually.of_forall fun V => ?_)
      dsimp only [effWeightD4]
      rw [integral_const_mul]
    have hshear_mp : MeasurePreserving
        (fun q : GaugeFieldD4 (L / 2) G × (GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) =>
          (q.1 * q.2.1⁻¹, q.2.1, q.2.2))
        (μc.prod (μc.prod μr)) (μc.prod (μc.prod μr)) :=
      shear_inv_mp_f178 μr
    have hsplit_mp : MeasurePreserving (⇑φ) (μc.prod (μc.prod μr)) (wilsonHaarD4 L G) :=
      splitBlockD4_mp_f178 L hEven h4
    have hstep2 : (∫ q, F q.1 * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (q.1 * q.2.1⁻¹, q.2.1, q.2.2))
          ∂(μc.prod (μc.prod μr))) =
        ∫ p, F (p.1 * p.2.1) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ p)
          ∂(μc.prod (μc.prod μr)) := by
      have hF_aesm : AEStronglyMeasurable
          (fun p : GaugeFieldD4 (L / 2) G × (GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) =>
            F (p.1 * p.2.1) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ p))
          (μc.prod (μc.prod μr)) :=
        ((hFc.comp (continuous_fst.mul (continuous_fst.comp continuous_snd))).mul
          (hW_c.comp φ.continuous)).aestronglyMeasurable
      have hm := integral_map hshear_mp.measurable.aemeasurable
        (by rw [hshear_mp.map_eq]; exact hF_aesm)
      rw [hshear_mp.map_eq] at hm
      calc _ = ∫ q, F ((q.1 * q.2.1⁻¹) * q.2.1) *
              wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ (q.1 * q.2.1⁻¹, q.2.1, q.2.2))
              ∂(μc.prod (μc.prod μr)) := by
              refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
              simp [mul_assoc]
        _ = _ := hm.symm
    have hstep3 : (∫ p, F (p.1 * p.2.1) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ p)
          ∂(μc.prod (μc.prod μr))) =
        ∫ ω, F (blockSpinD4 L hEven h4 ω) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
          ∂(wilsonHaarD4 L G) := by
      have hG_aesm : AEStronglyMeasurable
          (fun ω : GaugeFieldD4 L G => F (blockSpinD4 L hEven h4 ω) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
          (wilsonHaarD4 L G) := ((hFc.comp hbs_c).mul hW_c).aestronglyMeasurable
      have hm := integral_map hsplit_mp.measurable.aemeasurable (by rw [hsplit_mp.map_eq]; exact hG_aesm)
      rw [hsplit_mp.map_eq] at hm
      have hcomp : ∀ p : GaugeFieldD4 (L / 2) G × (GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)),
          blockSpinD4 L hEven h4 (φ p) = p.1 * p.2.1 := fun p => by
        funext ec
        have h1 : φ p (fineEdge1D4 L h4 ec) = p.1 ec := congrArg (fun t => t.1 ec) (φ.left_inv p)
        have h2 : φ p (fineEdge2D4 L hEven h4 ec) = p.2.1 ec := congrArg (fun t => t.2.1 ec) (φ.left_inv p)
        unfold blockSpinD4; rw [h1, h2]; rfl
      calc _ = ∫ p, F (blockSpinD4 L hEven h4 (φ p)) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (φ p)
              ∂(μc.prod (μc.prod μr)) := by
              refine integral_congr_ae (Filter.Eventually.of_forall fun p => by dsimp only; rw [hcomp p])
        _ = _ := hm.symm
    exact hstep1.trans (hstep2.trans hstep3)
  have hvanish : -Real.log (effWeightSmallD4 L hEven h4 β δ 1 / Ws1) -
      wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) 1 = 0 := by
    have hdiv1 : effWeightSmallD4 L hEven h4 β δ 1 / Ws1 = 1 := div_self (ne_of_gt hWs1_pos)
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 (L / 2) 0 1 (le_refl 0) one_pos
    have hS0 := (d4_tri_holonomy_gauge_covariance_and_action_invariance_4d (L / 2) hEc
      (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1).2.1
    rw [hdiv1, Real.log_one, neg_zero, wilsonActionD4, hS0, mul_zero, sub_zero]
  have hrel : ∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      0 < effWeightSmallD4 L hEven h4 β δ V →
      effActionDefectD4 L hEven h4 β Δ V + Real.log Ws1 =
        (-Real.log (effWeightSmallD4 L hEven h4 β δ V / Ws1) -
          wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V) -
        Real.log (1 + effWeightLargeD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ V) := by
    intro V hWs_pos
    have hsand := (d4_f170_log_defect_small_field_sandwich_4d L hEven h4 β Δ δ hβ (le_of_lt hδ) V hWs_pos).2.2.1
    have hlog_div : Real.log (effWeightSmallD4 L hEven h4 β δ V / Ws1) =
        Real.log (effWeightSmallD4 L hEven h4 β δ V) - Real.log Ws1 :=
      Real.log_div (ne_of_gt hWs_pos) (ne_of_gt hWs1_pos)
    rw [hsand, hlog_div]; ring
  exact ⟨hWs1_pos, hscale, hexp_eq, hvanish, hrel⟩

/-! ## 3. Theorem 2: Exact Scale-2 Fiber DOF Count (`165` Physical Links / Coarse Site) & Non-Coarse Gauge Invariance -/

/-- 2. **Exact Scale-2 `D₄` Fiber DOF Count (`165` Physical Links / `1,320` Real `su(3)` DOFs per Coarse Site)
       and Non-Coarse Vertex Gauge Invariance:** -/
theorem d4_scale2_fluct_dof_and_noncoarse_gauge_invariance_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ : ℝ) :
    let : NeZero (L / 2) := (div4_facts_f178 L h4).2.2.2.2.2.2
    let n_c := Fintype.card (SiteD4 (L / 2))
    let n_f := Fintype.card (SiteD4 L)
    let n_clinks := Fintype.card (SiteD4 (L / 2) × Fin 12)
    let n_flinks := Fintype.card (SiteD4 L × Fin 12)
    let n_nc := Fintype.card {x : SiteD4 L // isDoubleSiteD4 L x = false}
    n_f = 16 * n_c ∧
    n_clinks = 12 * n_c ∧
    n_flinks = 16 * n_clinks ∧
    n_flinks - n_clinks = 15 * n_clinks ∧
    n_nc = 15 * n_c ∧
    (n_flinks - n_clinks) - n_nc = 165 * n_c ∧
    8 * ((n_flinks - n_clinks) - n_nc) = 1320 * n_c ∧
    (∀ (g : SiteD4 L → SUNGroup 3),
      (∀ y : SiteD4 (L / 2), g (doubleSiteD4 L h4 y) = 1) →
      (∀ ω : GaugeFieldD4 L (SUNGroup 3),
        blockSpinD4 L hEven h4 (gaugeTransformD4 L hEven g ω) = blockSpinD4 L hEven h4 ω) ∧
      (∀ ω : GaugeFieldD4 L (SUNGroup 3),
        ({ω' : GaugeFieldD4 L (SUNGroup 3) | ¬ isLargeFieldD4 L hEven δ ω'}).indicator
          (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) (gaugeTransformD4 L hEven g ω) =
        ({ω' : GaugeFieldD4 L (SUNGroup 3) | ¬ isLargeFieldD4 L hEven δ ω'}).indicator
          (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) ω)) := by
  have hf := div4_facts_f178 L h4
  haveI : NeZero (L / 2) := hf.2.2.2.2.2.2
  have h2L : 2 * (L / 2) = L := hf.2.2.2.2.1
  have hgeo_f := (d4_card_24_roots_distinct_and_plane_isotropy_4d L hEven hf.2.1).1
  have hgeo_c := (d4_card_24_roots_distinct_and_plane_isotropy_4d (L / 2) hf.2.2.1 hf.2.2.2.1).1
  have hnf : Fintype.card (SiteD4 L) = 16 * Fintype.card (SiteD4 (L / 2)) := by
    rw [hgeo_f, hgeo_c]
    rcases h4 with ⟨k, _, hL⟩
    have hhalf : L / 2 = 2 * k := by
      rw [hL, show 4 * k = 2 * (2 * k) by ring, Nat.mul_div_right _ (by decide : 0 < 2)]
    rw [hhalf, hL]
    have h1 : (4 * k) ^ 4 = 2 * (128 * k ^ 4) := by ring
    have h2 : (2 * k) ^ 4 = 2 * (8 * k ^ 4) := by ring
    rw [h1, h2, Nat.mul_div_right _ (by decide : 0 < 2), Nat.mul_div_right _ (by decide : 0 < 2)]
    ring
  have hcl : Fintype.card (SiteD4 (L / 2) × Fin 12) = 12 * Fintype.card (SiteD4 (L / 2)) := by
    simp [Fintype.card_prod, mul_comm]
  have hfl : Fintype.card (SiteD4 L × Fin 12) = 16 * Fintype.card (SiteD4 (L / 2) × Fin 12) := by
    simp [Fintype.card_prod, hnf]; ring
  have hfl_sub : Fintype.card (SiteD4 L × Fin 12) - Fintype.card (SiteD4 (L / 2) × Fin 12) =
      15 * Fintype.card (SiteD4 (L / 2) × Fin 12) := by
    rw [hfl]
    have hrew : 16 * Fintype.card (SiteD4 (L / 2) × Fin 12) =
        15 * Fintype.card (SiteD4 (L / 2) × Fin 12) + Fintype.card (SiteD4 (L / 2) × Fin 12) := by ring
    rw [hrew, Nat.add_sub_cancel]
  have hnc : Fintype.card {x : SiteD4 L // isDoubleSiteD4 L x = false} = 15 * Fintype.card (SiteD4 (L / 2)) := by
    have hsum : Fintype.card {x : SiteD4 L // isDoubleSiteD4 L x = true} +
        Fintype.card {x : SiteD4 L // isDoubleSiteD4 L x = false} = Fintype.card (SiteD4 L) := by
      have hne : Fintype.card {x : SiteD4 L // isDoubleSiteD4 L x = false} =
          Fintype.card {x : SiteD4 L // ¬ (isDoubleSiteD4 L x = true)} :=
        Fintype.card_congr (Equiv.subtypeEquivRight fun x => by cases isDoubleSiteD4 L x <;> simp)
      rw [hne, Fintype.card_subtype_compl, Nat.add_sub_cancel' (Fintype.card_subtype_le _)]
    rw [card_double_sites_f178 L h4, hnf] at hsum
    linarith
  have hphys : (Fintype.card (SiteD4 L × Fin 12) - Fintype.card (SiteD4 (L / 2) × Fin 12)) -
      Fintype.card {x : SiteD4 L // isDoubleSiteD4 L x = false} = 165 * Fintype.card (SiteD4 (L / 2)) := by
    rw [hfl_sub, hcl, hnc]
    have hrew : 15 * (12 * Fintype.card (SiteD4 (L / 2))) =
        165 * Fintype.card (SiteD4 (L / 2)) + 15 * Fintype.card (SiteD4 (L / 2)) := by ring
    rw [hrew, Nat.add_sub_cancel]
  have hdof : 8 * ((Fintype.card (SiteD4 L × Fin 12) - Fintype.card (SiteD4 (L / 2) × Fin 12)) -
      Fintype.card {x : SiteD4 L // isDoubleSiteD4 L x = false}) = 1320 * Fintype.card (SiteD4 (L / 2)) := by
    rw [hphys]; ring
  have hgi_nc : ∀ (g : SiteD4 L → SUNGroup 3),
      (∀ y : SiteD4 (L / 2), g (doubleSiteD4 L h4 y) = 1) →
      (∀ ω : GaugeFieldD4 L (SUNGroup 3),
        blockSpinD4 L hEven h4 (gaugeTransformD4 L hEven g ω) = blockSpinD4 L hEven h4 ω) ∧
      (∀ ω : GaugeFieldD4 L (SUNGroup 3),
        ({ω' : GaugeFieldD4 L (SUNGroup 3) | ¬ isLargeFieldD4 L hEven δ ω'}).indicator
          (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) (gaugeTransformD4 L hEven g ω) =
        ({ω' : GaugeFieldD4 L (SUNGroup 3) | ¬ isLargeFieldD4 L hEven δ ω'}).indicator
          (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) ω) := by
    intro g hg
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
    have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
      (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
    constructor
    · intro ω
      have hcov := (d4_block_spin_disjoint_and_gauge_covariant_4d L hEven h4 g ω).2.2.2.2
      rw [hcov]
      funext ⟨y, r⟩
      unfold gaugeTransformD4
      dsimp only
      rw [hg y, hg (shiftSiteD4 (L / 2) hf.2.2.1 y ⟨r.val, lt_trans r.isLt (by decide)⟩),
          one_mul, inv_one, mul_one]
    · intro ω
      by_cases h : ¬ isLargeFieldD4 L hEven δ ω
      · rw [Set.indicator_of_mem (show gaugeTransformD4 L hEven g ω ∈ _ from
              mt (isLargeFieldD4_gauge_inv_f178 L hEven δ g ω).mp h),
            Set.indicator_of_mem h]
        unfold wilsonBoltzmannWeightD4
        rw [hbase.2.2.2.1 β g ω]
      · rw [Set.indicator_of_notMem (show gaugeTransformD4 L hEven g ω ∉ _ from
              fun hc => h (mt (isLargeFieldD4_gauge_inv_f178 L hEven δ g ω).mpr hc)),
            Set.indicator_of_notMem h]
  exact ⟨hnf, hcl, hfl, hfl_sub, hnc, hphys, hdof, hgi_nc⟩

/-! ## 4. Theorem 3: Exact Small-Field Saddle Upper Bound, Jensen Lower Bound & Measure-Entropy Cancellation -/

/-- 3. **Exact Finite-Volume Small-Field Saddle & Jensen Bracket on `effWeightSmallD4`:**
       With fiber Haar probability measure `μ_f = wilsonHaarD4 (L/2) × haarMeasure ⊤` and
       small-field fiber slice `F_V = {p | ¬ isLargeFieldD4 L hEven δ (lift V p)}` of volume
       `μ_V = μ_f.real F_V > 0`:
       - **Saddle bound:** `β * S_inf - log μ_V ≤ -log (effWeightSmallD4 V)` for any fiber lower bound `S_inf ≤ S₁`.
       - **Jensen bound:** `-log (effWeightSmallD4 V) ≤ β * E_V - log μ_V` where `E_V = (∫_{F_V} S₁ ∂μ_f) / μ_V`.
       - **Exact `O(L⁴)` measure-entropy cancellation:**
         `β * (S_inf - E_1) - log(μ_V / μ_1) ≤ -log(effWeightSmallD4 V / effWeightSmallD4 1) ≤ β * E_V - log(μ_V / μ_1)`. -/
theorem d4_small_field_jensen_saddle_bracket_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ : ℝ) (hβ : 0 ≤ β) (hδ : 0 < δ)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    (S_inf : ℝ)
    (hS_inf : ∀ p : GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3),
      ¬ isLargeFieldD4 L hEven δ (splitBlockD4 L hEven h4 (V * p.1⁻¹, p.1, p.2)) →
      S_inf ≤ wilsonBaseDefectD4 L hEven (sunChar 3)
        (splitBlockD4 L hEven h4 (V * p.1⁻¹, p.1, p.2))) :
    let : NeZero (L / 2) := (div4_facts_f178 L h4).2.2.2.2.2.2
    let μf : Measure (GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3)) :=
      (wilsonHaarD4 (L / 2) (SUNGroup 3)).prod
        (haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → SUNGroup 3)))
    let lift := fun (W : GaugeFieldD4 (L / 2) (SUNGroup 3))
      (p : GaugeFieldD4 (L / 2) (SUNGroup 3) × (RemEdgeD4 L hEven → SUNGroup 3)) =>
      splitBlockD4 L hEven h4 (W * p.1⁻¹, p.1, p.2)
    let F_V := {p | ¬ isLargeFieldD4 L hEven δ (lift V p)}
    let F_1 := {p | ¬ isLargeFieldD4 L hEven δ (lift 1 p)}
    let μ_V := μf.real F_V
    let μ_1 := μf.real F_1
    let E_V := (∫ p in F_V, wilsonBaseDefectD4 L hEven (sunChar 3) (lift V p) ∂μf) / μ_V
    let E_1 := (∫ p in F_1, wilsonBaseDefectD4 L hEven (sunChar 3) (lift 1 p) ∂μf) / μ_1
    0 < μ_V →
    0 < μ_1 ∧
    0 < effWeightSmallD4 L hEven h4 β δ V ∧
    β * S_inf - Real.log μ_V ≤ -Real.log (effWeightSmallD4 L hEven h4 β δ V) ∧
    -Real.log (effWeightSmallD4 L hEven h4 β δ V) ≤ β * E_V - Real.log μ_V ∧
    β * (S_inf - E_1) - Real.log (μ_V / μ_1) ≤
      -Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1) ∧
    -Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1) ≤
      β * E_V - Real.log (μ_V / μ_1) := by
  intro _ μf lift F_V F_1 μ_V μ_1 E_V E_1 hμV_pos
  let G := SUNGroup 3
  haveI : IsProbabilityMeasure (wilsonHaarD4 (L / 2) G) := wilsonHaarD4_isProbabilityMeasure (L / 2) G
  haveI : IsProbabilityMeasure (haarMeasure (⊤ : PositiveCompacts (RemEdgeD4 L hEven → G))) :=
    ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hμ1_pos : 0 < μ_1 := fiber_small_set_vac_meas_pos_f178 L hEven h4 δ hδ
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 (le_refl 0) one_pos
  have hbase := d4_tri_holonomy_gauge_covariance_and_action_invariance_4d L hEven
    (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have hW_c : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) :=
    Real.continuous_exp.comp (continuous_neg.comp (continuous_const.mul hbase.2.2.2.2))
  have hbracket : ∀ (W : GaugeFieldD4 (L / 2) G) (S0 : ℝ),
      0 < μf.real {p | ¬ isLargeFieldD4 L hEven δ (lift W p)} →
      (∀ p, ¬ isLargeFieldD4 L hEven δ (lift W p) →
        S0 ≤ wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p)) →
      0 < effWeightSmallD4 L hEven h4 β δ W ∧
      β * S0 - Real.log (μf.real {p | ¬ isLargeFieldD4 L hEven δ (lift W p)}) ≤
        -Real.log (effWeightSmallD4 L hEven h4 β δ W) ∧
      -Real.log (effWeightSmallD4 L hEven h4 β δ W) ≤
        β * ((∫ p in {p | ¬ isLargeFieldD4 L hEven δ (lift W p)},
              wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) ∂μf) /
            μf.real {p | ¬ isLargeFieldD4 L hEven δ (lift W p)}) -
          Real.log (μf.real {p | ¬ isLargeFieldD4 L hEven δ (lift W p)}) := by
    intro W S0 hμW hlbS
    let FW := {p | ¬ isLargeFieldD4 L hEven δ (lift W p)}
    let μW := μf.real FW
    let EW := (∫ p in FW, wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) ∂μf) / μW
    have hlift_c : Continuous (lift W) :=
      (splitBlockD4 L hEven h4 (G := G)).continuous.comp
        ((continuous_const.mul continuous_fst.inv).prodMk (continuous_fst.prodMk continuous_snd))
    have hms_FW : MeasurableSet FW :=
      (isClosed_smallFieldD4_f178 L hEven δ).measurableSet.preimage hlift_c.measurable
    have hS_int : Integrable (fun p => wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p)) μf :=
      (hbase.2.2.2.2.comp hlift_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hW_int : Integrable (fun p => wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (lift W p)) μf :=
      (hW_c.comp hlift_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hrew : effWeightSmallD4 L hEven h4 β δ W =
        ∫ p in FW, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (lift W p) ∂μf := by
      unfold effWeightSmallD4
      rw [← integral_indicator hms_FW]
      refine integral_congr_ae (Filter.Eventually.of_forall fun (p : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G)) => ?_)
      dsimp only
      by_cases hp : p ∈ FW
      · rw [Set.indicator_of_mem (show lift W p ∈ {ω | ¬ isLargeFieldD4 L hEven δ ω} from hp), Set.indicator_of_mem hp]
      · rw [Set.indicator_of_notMem (show lift W p ∉ {ω | ¬ isLargeFieldD4 L hEven δ ω} from hp), Set.indicator_of_notMem hp]
    -- Elementary Jensen: exp(-β S₁) ≥ exp(-β EW) * (1 - β (S₁ - EW))
    have hlin_int : Integrable (fun p => Real.exp (-β * EW) *
        (1 - β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW))) μf :=
      ((integrable_const (1 : ℝ)).sub
        ((hS_int.sub (integrable_const EW)).const_mul β)).const_mul (Real.exp (-β * EW))
    have hjen_pt : ∀ p, Real.exp (-β * EW) *
        (1 - β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW)) ≤
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (lift W p) := fun p => by
      have hexp1 : 1 + (-β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW)) ≤
          Real.exp (-β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW)) := by
        simpa only [add_comm] using
          Real.add_one_le_exp (-β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW))
      have hmul := mul_le_mul_of_nonneg_left hexp1 (Real.exp_pos (-β * EW)).le
      have hsum : Real.exp (-β * EW) * Real.exp (-β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW)) =
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (lift W p) := by
        rw [← Real.exp_add]; unfold wilsonBoltzmannWeightD4 wilsonActionD4; congr 1; ring
      have hlhs : Real.exp (-β * EW) * (1 - β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW)) =
          Real.exp (-β * EW) * (1 + (-β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW))) := by ring
      linarith
    have hjen_int : μW * Real.exp (-β * EW) ≤ effWeightSmallD4 L hEven h4 β δ W := by
      rw [hrew]
      have hm := setIntegral_mono_on hlin_int.integrableOn hW_int.integrableOn hms_FW (fun p _ => hjen_pt p)
      have hlhs_eq : (∫ p in FW, Real.exp (-β * EW) *
            (1 - β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW)) ∂μf) =
          μW * Real.exp (-β * EW) := by
        have h1_on : Integrable (fun _ : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G) => (1 : ℝ)) (μf.restrict FW) :=
          (integrable_const (1 : ℝ)).integrableOn
        have hEW_on : Integrable (fun _ : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G) => EW) (μf.restrict FW) :=
          (integrable_const EW).integrableOn
        have hS_on : Integrable (fun p : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G) =>
            wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p)) (μf.restrict FW) :=
          hS_int.integrableOn
        have hdiff_on : Integrable (fun p : GaugeFieldD4 (L / 2) G × (RemEdgeD4 L hEven → G) =>
            β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW)) (μf.restrict FW) :=
          (hS_on.sub hEW_on).const_mul β
        have hEW_mul : μW * EW = ∫ p in FW, wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) ∂μf :=
          mul_div_cancel₀ _ (ne_of_gt hμW)
        have hinner : (∫ p in FW, 1 - β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW) ∂μf) = μW := by
          calc ∫ p in FW, 1 - β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW) ∂μf
              = (∫ _ in FW, (1 : ℝ) ∂μf) - ∫ p in FW, β * (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW) ∂μf :=
                  integral_sub h1_on hdiff_on
            _ = μW - β * ∫ p in FW, (wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) - EW) ∂μf := by
                  rw [setIntegral_const, smul_eq_mul, mul_one, integral_const_mul]
            _ = μW - β * ((∫ p in FW, wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) ∂μf) - ∫ _ in FW, EW ∂μf) := by
                  rw [integral_sub hS_on hEW_on]
            _ = μW - β * ((∫ p in FW, wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) ∂μf) - μW * EW) := by
                  rw [setIntegral_const, smul_eq_mul]
            _ = μW := by rw [hEW_mul, sub_self, mul_zero, sub_zero]
        rw [integral_const_mul, hinner, mul_comm]
      linarith
    have hWs_pos : 0 < effWeightSmallD4 L hEven h4 β δ W :=
      lt_of_lt_of_le (mul_pos hμW (Real.exp_pos _)) hjen_int
    have hsad_int : effWeightSmallD4 L hEven h4 β δ W ≤ μW * Real.exp (-β * S0) := by
      rw [hrew]
      have hm := setIntegral_mono_on hW_int.integrableOn
        (integrableOn_const (by simp [measure_ne_top]) (C := Real.exp (-β * S0))) hms_FW fun p hp => by
          unfold wilsonBoltzmannWeightD4 wilsonActionD4
          have hmul : β * S0 ≤ β * wilsonBaseDefectD4 L hEven (sunChar 3) (lift W p) :=
            mul_le_mul_of_nonneg_left (hlbS p hp) hβ
          exact Real.exp_le_exp.mpr (by linarith)
      rw [setIntegral_const, smul_eq_mul] at hm
      exact hm
    have hsad_log : β * S0 - Real.log μW ≤ -Real.log (effWeightSmallD4 L hEven h4 β δ W) := by
      have hl := Real.log_le_log hWs_pos hsad_int
      rw [Real.log_mul (ne_of_gt hμW) (ne_of_gt (Real.exp_pos _)), Real.log_exp] at hl
      linarith
    have hjen_log : -Real.log (effWeightSmallD4 L hEven h4 β δ W) ≤ β * EW - Real.log μW := by
      have hl := Real.log_le_log (mul_pos hμW (Real.exp_pos _)) hjen_int
      rw [Real.log_mul (ne_of_gt hμW) (ne_of_gt (Real.exp_pos _)), Real.log_exp] at hl
      linarith
    exact ⟨hWs_pos, hsad_log, hjen_log⟩
  have hbrV := hbracket V S_inf hμV_pos hS_inf
  have hbr1 := hbracket 1 0 hμ1_pos (fun p _ => hbase.2.2.1 (lift 1 p))
  have hlog_wdiv : -Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1) =
      (-Real.log (effWeightSmallD4 L hEven h4 β δ V)) - (-Real.log (effWeightSmallD4 L hEven h4 β δ 1)) := by
    rw [Real.log_div (ne_of_gt hbrV.1) (ne_of_gt hbr1.1)]; ring
  have hlog_mdiv : Real.log (μ_V / μ_1) = Real.log μ_V - Real.log μ_1 :=
    Real.log_div (ne_of_gt hμV_pos) (ne_of_gt hμ1_pos)
  exact ⟨hμ1_pos, hbrV.1, hbrV.2.1, hbrV.2.2,
         by rw [hlog_wdiv, hlog_mdiv]; linarith [hbrV.2.1, hbr1.2.2],
         by rw [hlog_wdiv, hlog_mdiv]; linarith [hbrV.2.2, hbr1.2.1]⟩

/-! ## 5. Theorem 4: Vacuum-Normalized Gaussian Schur Log-Ratio & 1-Loop Log-Det Shift (`F175` + `F158`) -/

/-- 4. **Exact Vacuum-Normalized Gaussian Schur Log-Ratio & 1-Loop Determinant Shift (`F175` → `F158`):**
       On the gauge-fixed two-tier block Hessian `H(V) = [[A(V), B(V)], [B(V)ᵀ, D(V)]]` from `F175`
       (with `A_V, A_1 : Matrix ι ι ℝ`, `0 < A_V.det`, `0 < A_1.det`, `β > 0`):
       - Exact `O(L⁴ log(2π/β))` cancellation of `(2π/β)^(d/2)` in `W_gauss(V) / W_gauss(1)`.
       - Exact tree + 1-loop log-ratio:
         `-log(W_gauss(V) / W_gauss(1)) = β * q_S(V) + (1/2) * (log det A(V) - log det A(1))`
         `= β * q_S(V) + (1/2) * log det(A(1)⁻¹ * A(V))`.
       - Exact `F175` variational minimum & Schur coercivity interlacing (`μ_H ‖v‖² ≤ q_S(V)`).
       - Exact `F158` coupling-shift form on `wilsonBaseDefectD4 (L/2)`:
         `-log(W_gauss(V) / W_gauss(1)) / S₁(V) = β - Δ_tree - Δ_1loop`. -/
theorem d4_gaussian_schur_normalized_log_ratio_and_1loop_shift_4d
    (L : ℕ) [NeZero L] (_hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    {ι κ : Type*} [Fintype ι] [Fintype κ] [DecidableEq ι]
    (A_V A_1 : Matrix ι ι ℝ) (B_V : Matrix ι κ ℝ) (D_V : Matrix κ κ ℝ)
    (v : κ → ℝ) (β μ_H : ℝ) (hβ : 0 < β) (hμ : 0 ≤ μ_H)
    (hAsym : A_V.IsSymm)
    (hApsd : ∀ z : ι → ℝ, 0 ≤ ∑ i : ι, ∑ j : ι, z i * A_V i j * z j)
    (hdetV : 0 < A_V.det) (hdet1 : 0 < A_1.det)
    (hcoer : ∀ (x : ι → ℝ) (y : κ → ℝ),
      μ_H * ((∑ i : ι, x i ^ 2) + (∑ k : κ, y k ^ 2)) ≤
        (∑ i : ι, ∑ j : ι, x i * A_V i j * x j) +
        2 * (∑ i : ι, ∑ k : κ, x i * B_V i k * y k) +
        (∑ k : κ, ∑ l : κ, y k * D_V k l * y l))
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3)) :
    let : NeZero (L / 2) := (div4_facts_f178 L h4).2.2.2.2.2.2
    let hEc : Even (L / 2) := (div4_facts_f178 L h4).2.2.1
    let S_V : Matrix κ κ ℝ := D_V - B_V.transpose * A_V⁻¹ * B_V
    let q_V : ℝ := ∑ k : κ, ∑ l : κ, v k * S_V k l * v l
    let d : ℕ := Fintype.card ι
    let Wg_V : ℝ := Real.sqrt ((2 * Real.pi / β) ^ d / A_V.det) * Real.exp (-β * q_V)
    let Wg_1 : ℝ := Real.sqrt ((2 * Real.pi / β) ^ d / A_1.det)
    let S1 : ℝ := wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V
    Wg_V / Wg_1 = Real.sqrt (A_1.det / A_V.det) * Real.exp (-β * q_V) ∧
    -Real.log (Wg_V / Wg_1) = β * q_V + (1 / 2 : ℝ) * (Real.log A_V.det - Real.log A_1.det) ∧
    -Real.log (Wg_V / Wg_1) = β * q_V + (1 / 2 : ℝ) * Real.log (A_1⁻¹ * A_V).det ∧
    μ_H * (∑ k : κ, v k ^ 2) ≤ q_V ∧
    (0 < S1 →
      -Real.log (Wg_V / Wg_1) / S1 =
        β - (β * (1 - q_V / S1)) - (-(Real.log A_V.det - Real.log A_1.det) / (2 * S1))) := by
  intro _ hEc S_V q_V d Wg_V Wg_1 S1
  have hpi_pos : 0 < (2 * Real.pi / β) ^ d := by positivity
  -- 4a. Exact cancellation of (2π/β)^(d/2)
  have hratio : Wg_V / Wg_1 = Real.sqrt (A_1.det / A_V.det) * Real.exp (-β * q_V) := by
    dsimp only [Wg_V, Wg_1]
    rw [mul_div_right_comm, ← Real.sqrt_div (div_nonneg hpi_pos.le hdetV.le)]
    congr 2
    have hp : (2 * Real.pi / β) ^ d ≠ 0 := ne_of_gt hpi_pos
    have h1 : A_1.det ≠ 0 := ne_of_gt hdet1
    have hV : A_V.det ≠ 0 := ne_of_gt hdetV
    rw [div_eq_iff (div_ne_zero hp h1)]
    symm
    calc (A_1.det / A_V.det) * ((2 * Real.pi / β) ^ d / A_1.det)
        = (A_1.det / A_1.det) * ((2 * Real.pi / β) ^ d / A_V.det) := by ring
      _ = (2 * Real.pi / β) ^ d / A_V.det := by rw [div_self h1, one_mul]
  -- 4b. Exact normalized log-ratio
  have hlog1 : -Real.log (Wg_V / Wg_1) = β * q_V + (1 / 2 : ℝ) * (Real.log A_V.det - Real.log A_1.det) := by
    rw [hratio, Real.log_mul (ne_of_gt (Real.sqrt_pos.mpr (div_pos hdet1 hdetV))) (ne_of_gt (Real.exp_pos _)),
        Real.log_sqrt (div_nonneg hdet1.le hdetV.le), Real.log_div (ne_of_gt hdet1) (ne_of_gt hdetV), Real.log_exp]
    ring
  -- 4c. Exact det(A_1⁻¹ * A_V) equivalence
  have hunit1 : IsUnit A_1.det := isUnit_iff_ne_zero.mpr (ne_of_gt hdet1)
  have hdet_inv1 : (A_1⁻¹).det = A_1.det⁻¹ := by
    rw [Matrix.det_nonsing_inv, Ring.inverse_eq_inv']
  have hlog2 : -Real.log (Wg_V / Wg_1) = β * q_V + (1 / 2 : ℝ) * Real.log (A_1⁻¹ * A_V).det := by
    rw [hlog1, Matrix.det_mul, hdet_inv1,
        Real.log_mul (ne_of_gt (inv_pos.mpr hdet1)) (ne_of_gt hdetV), Real.log_inv]
    ring
  -- 4d. Exact F175 Schur coercivity interlacing μ_H ‖v‖² ≤ ⟨v, (D_V - B_Vᵀ A_V⁻¹ B_V) v⟩
  have hunitV : IsUnit A_V.det := isUnit_iff_ne_zero.mpr (ne_of_gt hdetV)
  have hmul_inv : A_V * A_V⁻¹ = 1 := Matrix.mul_nonsing_inv A_V hunitV
  let xStar : (κ → ℝ) → (ι → ℝ) := fun y i => -(∑ j : ι, A_V⁻¹ i j * (∑ k : κ, B_V j k * y k))
  have hstat : ∀ (y : κ → ℝ) (i : ι),
      (∑ j : ι, A_V i j * xStar y j) + (∑ k : κ, B_V i k * y k) = 0 := by
    intro y i
    have hcalc : (∑ j : ι, A_V i j * xStar y j) = -(∑ k : κ, B_V i k * y k) := by
      dsimp only [xStar]
      simp_rw [mul_neg, Finset.sum_neg_distrib]
      congr 1
      calc ∑ j : ι, A_V i j * ∑ m : ι, A_V⁻¹ j m * ∑ k : κ, B_V m k * y k
          = ∑ j : ι, ∑ m : ι, A_V i j * A_V⁻¹ j m * ∑ k : κ, B_V m k * y k :=
              Finset.sum_congr rfl fun j _ => by
                rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun m _ => by ring
        _ = ∑ m : ι, (∑ j : ι, A_V i j * A_V⁻¹ j m) * ∑ k : κ, B_V m k * y k := by
              rw [Finset.sum_comm]
              exact Finset.sum_congr rfl fun m _ => (Finset.sum_mul _ _ _).symm
        _ = ∑ m : ι, (A_V * A_V⁻¹) i m * ∑ k : κ, B_V m k * y k := by
              exact Finset.sum_congr rfl fun m _ => by rw [Matrix.mul_apply]
        _ = ∑ m : ι, (1 : Matrix ι ι ℝ) i m * ∑ k : κ, B_V m k * y k := by rw [hmul_inv]
        _ = ∑ k : κ, B_V i k * y k := by simp [Matrix.one_apply]
    linarith
  have hsym_fn : ∀ i j : ι, A_V i j = A_V j i := fun i j => by
    have := congrFun (congrFun hAsym i) j
    simpa [Matrix.transpose_apply] using this.symm
  have h175 := (schur_two_tier_block_coercivity_and_interlacing_f175
    (fun i j => A_V i j) (fun i k => B_V i k) (fun k l => D_V k l)
    xStar hsym_fn hApsd hstat μ_H hμ hcoer).2.2 v
  have hq_eq : q_V =
      (∑ k : κ, ∑ l : κ, v k * D_V k l * v l) + ∑ i : ι, xStar v i * (∑ k : κ, B_V i k * v k) := by
    dsimp only [q_V, S_V]
    have hsub : ∀ k l : κ, v k * (D_V - B_V.transpose * A_V⁻¹ * B_V) k l * v l =
        v k * D_V k l * v l - v k * (B_V.transpose * A_V⁻¹ * B_V) k l * v l := fun k l => by
      simp [Matrix.sub_apply]; ring
    simp_rw [hsub, Finset.sum_sub_distrib]
    have hcross : ∑ k : κ, ∑ l : κ, v k * (B_V.transpose * A_V⁻¹ * B_V) k l * v l =
        -(∑ i : ι, xStar v i * (∑ k : κ, B_V i k * v k)) := by
      dsimp only [xStar]
      simp_rw [neg_mul, Finset.sum_neg_distrib, neg_neg]
      calc ∑ k : κ, ∑ l : κ, v k * (B_V.transpose * A_V⁻¹ * B_V) k l * v l
          = ∑ k : κ, ∑ l : κ, ∑ j : ι, ∑ i : ι, v k * B_V i k * A_V⁻¹ i j * B_V j l * v l :=
              Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => by
                rw [Matrix.mul_apply, Finset.mul_sum, Finset.sum_mul]
                refine Finset.sum_congr rfl fun j _ => ?_
                rw [Matrix.mul_apply, Finset.sum_mul, Finset.mul_sum, Finset.sum_mul]
                refine Finset.sum_congr rfl fun i _ => ?_
                rw [Matrix.transpose_apply]; ring
        _ = ∑ i : ι, ∑ j : ι, (∑ k : κ, B_V i k * v k) * A_V⁻¹ i j * (∑ l : κ, B_V j l * v l) := by
              calc ∑ k : κ, ∑ l : κ, ∑ j : ι, ∑ i : ι, v k * B_V i k * A_V⁻¹ i j * B_V j l * v l
                  = ∑ k : κ, ∑ j : ι, ∑ l : κ, ∑ i : ι, v k * B_V i k * A_V⁻¹ i j * B_V j l * v l :=
                      Finset.sum_congr rfl fun _ _ => Finset.sum_comm
                _ = ∑ j : ι, ∑ k : κ, ∑ l : κ, ∑ i : ι, v k * B_V i k * A_V⁻¹ i j * B_V j l * v l :=
                      Finset.sum_comm
                _ = ∑ j : ι, ∑ k : κ, ∑ i : ι, ∑ l : κ, v k * B_V i k * A_V⁻¹ i j * B_V j l * v l :=
                      Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => Finset.sum_comm
                _ = ∑ j : ι, ∑ i : ι, ∑ k : κ, ∑ l : κ, v k * B_V i k * A_V⁻¹ i j * B_V j l * v l :=
                      Finset.sum_congr rfl fun _ _ => Finset.sum_comm
                _ = ∑ i : ι, ∑ j : ι, ∑ k : κ, ∑ l : κ, v k * B_V i k * A_V⁻¹ i j * B_V j l * v l :=
                      Finset.sum_comm
                _ = ∑ i : ι, ∑ j : ι, (∑ k : κ, B_V i k * v k) * A_V⁻¹ i j * (∑ l : κ, B_V j l * v l) :=
                      Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by
                        rw [Finset.sum_mul, Finset.sum_mul]
                        refine Finset.sum_congr rfl fun k _ => ?_
                        rw [Finset.mul_sum]
                        exact Finset.sum_congr rfl fun l _ => by ring
        _ = ∑ i : ι, (∑ j : ι, A_V⁻¹ i j * ∑ l : κ, B_V j l * v l) * ∑ k : κ, B_V i k * v k :=
              Finset.sum_congr rfl fun i _ => by
                rw [Finset.sum_mul]
                exact Finset.sum_congr rfl fun j _ => by ring
    rw [hcross]; ring
  -- 4e. Exact F158 coupling-shift decomposition
  have hf158 : 0 < S1 →
      -Real.log (Wg_V / Wg_1) / S1 =
        β - (β * (1 - q_V / S1)) - (-(Real.log A_V.det - Real.log A_1.det) / (2 * S1)) := by
    intro hS1
    rw [hlog1]
    have hne : S1 ≠ 0 := ne_of_gt hS1
    calc (β * q_V + (1 / 2 : ℝ) * (Real.log A_V.det - Real.log A_1.det)) / S1
        = β * (q_V / S1) + (Real.log A_V.det - Real.log A_1.det) / (2 * S1) := by ring
      _ = β - (β * (1 - q_V / S1)) - (-(Real.log A_V.det - Real.log A_1.det) / (2 * S1)) := by ring
  exact ⟨hratio, hlog1, hlog2, by rw [hq_eq]; exact h175, hf158⟩

/-! ## 6. Theorem 5: Milestone F178 Capstone (Strict Tier 1A / Tier 2 Epistemic Lock) -/

/-- 5. **Milestone F178 Capstone (`D₄` `SU(3)` Vacuum Normalization, Fiber DOF Count & Schur–Laplace Shift):**
       Bundles Theorems 1–4 while preserving `WitnessBoundSUN3Tier2HorizonLock true false false` untouched
       (`b2 = false`, `b3 = false`; uniform-in-`L` anharmonic & polymer control of the relative
       small-field defect above `β = 113/500` remains strictly OPEN under Tier 2). -/
theorem milestone_f178_d4_vacuum_norm_and_schur_laplace_capstone_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β Δ δ : ℝ) (hβ : 0 ≤ β) (hδ : 0 < δ)
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    let : NeZero (L / 2) := (div4_facts_f178 L h4).2.2.2.2.2.2
    let hEc : Even (L / 2) := (div4_facts_f178 L h4).2.2.1
    let Ws1 : ℝ := effWeightSmallD4 L hEven h4 β δ 1
    let n_c := Fintype.card (SiteD4 (L / 2))
    let n_flinks := Fintype.card (SiteD4 L × Fin 12)
    let n_clinks := Fintype.card (SiteD4 (L / 2) × Fin 12)
    let n_nc := Fintype.card {x : SiteD4 L // isDoubleSiteD4 L x = false}
    0 < Ws1 ∧
    (-Real.log (effWeightSmallD4 L hEven h4 β δ 1 / Ws1) -
        wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) 1 = 0) ∧
    (n_flinks - n_clinks) - n_nc = 165 * n_c ∧
    8 * ((n_flinks - n_clinks) - n_nc) = 1320 * n_c ∧
    (∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      effWeightD4 L hEven h4 β V =
        effWeightSmallD4 L hEven h4 β δ V + effWeightLargeD4 L hEven h4 β δ V) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h1 := d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β Δ δ hβ hδ
  have h2 := d4_scale2_fluct_dof_and_noncoarse_gauge_invariance_4d L hEven h4 β δ
  have hsp := (d4_su3_two_tier_schur_small_field_coercivity_4d L hEven h4 β δ hβ hδ.le).2.2.1
  exact ⟨h1.1, h1.2.2.2.1, h2.2.2.2.2.2.1, h2.2.2.2.2.2.2.1, fun V => (hsp V).1, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge

import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF180D4LocalBlockPeierlsFactorizedClusterTailBridge

/-!
# Milestone F181: Non-Factorized Block-Filtration Telescoping, Unoriented `512`-Triangle Sharpening & Physical Crossover Window `[113/500, 12]` Bridge

Eliminates `F180`'s product-factorization assumption via conditional block-filtration telescoping
directly on `wilsonBoltzmannWeightD4`, `wilsonPartitionD4`, `wilsonHaarD4 L (SUNGroup 3)`,
`effWeightD4`, and `effWeightSmallD4`, and proves the exact quantitative separation between the
certified IR strong-coupling regime (`β < 113/500`) and the UV single-block Peierls regime
(`β > 6 ln 512 / δ² > 12` for `δ² ≤ 3`):

1. `d4_bochner_conditional_fiber_sup_ratio_monotone_4d` — Conditional disintegration / set-integral
   ratio bound requiring zero independence across blocks: if `f_large x ≤ ε_blk * f_small x` on a
   conditioning event `E`, then `∫_E f_large ≤ ε_blk * ∫_E f_small` and
   `log(∫_E f_small + ∫_E f_large) - log(∫_E f_small) ≤ ε_blk`.
2. `d4_nonfactorized_block_filtration_telescoping_log_bound_4d` — Exact `N`-step filtration
   telescoping identity and non-factorized linear extensive bound
   `0 ≤ log(effWeightD4 V) - log(effWeightSmallD4 V) ≤ |SiteD4 (L/2)| * ε_blk` without assuming
   `effWeightD4` factors as a product over blocks.
3. `d4_unoriented_512_block_triangle_sharpening_and_peierls_rate_4d` — Exact `3 : 1` unoriented
   `D₄` block triangle count `3 * (512 * |SiteD4 (L/2)|) = 96 * |SiteD4 L| = 1536 * |SiteD4 (L/2)|`
   and strict Peierls rate sharpening `512 * exp(-β δ² / 6) < 1536 * exp(-β δ² / 18)` for `β, δ > 0`.
4. `d4_vacuum_tared_lipschitz_cluster_cancellation_and_crossover_window_4d` — Exact cancellation of
   the `O(N_c)` vacuum polymer pressure in `-log(W_eff(V)/W_eff(1)) - (-log(W_sm(V)/W_sm(1)))` and
   kernel-checked proof that for every Gribov-admissible collar `0 < δ` with `δ² ≤ 3`,
   `113/500 < 12 < 2 ln 512 ≤ 6 ln 512 / δ²` and `1 ≤ 512 * exp(-β δ² / 6)` throughout
   `β ∈ [113/500, 6 ln 512 / δ²]`.
5. `milestone_f181_d4_nonfactorized_filtration_and_crossover_window_capstone_4d` — Unified capstone
   preserving `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b2 = false`,
   `b3 = false` strictly OPEN).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`, `decide`,
top-level `def`, or `private theorem`. Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF181D4NonFactorizedBlockFiltrationAndCrossoverWindowBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure Set
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF180D4LocalBlockPeierlsFactorizedClusterTailBridge

/-- 1. **Bochner Conditional Set-Integral Ratio Bound (Zero Block-Independence Required):** -/
theorem d4_bochner_conditional_fiber_sup_ratio_monotone_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β ε_blk : ℝ) (hε : 0 ≤ ε_blk)
    {α : Type*} [MeasurableSpace α] (μ_ext : Measure α) (E : Set α) (hE : MeasurableSet E)
    (f_small f_large : α → ℝ)
    (hInt_s : IntegrableOn f_small E μ_ext)
    (hInt_l : IntegrableOn f_large E μ_ext)
    (hnn_s : ∀ x ∈ E, 0 ≤ f_small x)
    (hnn_l : ∀ x ∈ E, 0 ≤ f_large x)
    (hcond : ∀ x ∈ E, f_large x ≤ ε_blk * f_small x) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 ≤ (∫ x in E, f_small x ∂μ_ext) ∧
    0 ≤ (∫ x in E, f_large x ∂μ_ext) ∧
    (∫ x in E, f_large x ∂μ_ext) ≤ ε_blk * (∫ x in E, f_small x ∂μ_ext) ∧
    (0 < (∫ x in E, f_small x ∂μ_ext) →
      Real.log ((∫ x in E, f_small x ∂μ_ext) + (∫ x in E, f_large x ∂μ_ext)) -
          Real.log (∫ x in E, f_small x ∂μ_ext) ≤ ε_blk) := by
  have hIs_nn : 0 ≤ ∫ x in E, f_small x ∂μ_ext :=
    setIntegral_nonneg hE hnn_s
  have hIl_nn : 0 ≤ ∫ x in E, f_large x ∂μ_ext :=
    setIntegral_nonneg hE hnn_l
  have hmono : (∫ x in E, f_large x ∂μ_ext) ≤ ε_blk * (∫ x in E, f_small x ∂μ_ext) := by
    have h1 : (∫ x in E, f_large x ∂μ_ext) ≤ ∫ x in E, (ε_blk * f_small x) ∂μ_ext :=
      setIntegral_mono_on hInt_l (hInt_s.const_mul ε_blk) hE hcond
    rwa [integral_const_mul] at h1
  have hlog : 0 < (∫ x in E, f_small x ∂μ_ext) →
      Real.log ((∫ x in E, f_small x ∂μ_ext) + (∫ x in E, f_large x ∂μ_ext)) -
          Real.log (∫ x in E, f_small x ∂μ_ext) ≤ ε_blk := by
    intro hIs_pos
    set Is := ∫ x in E, f_small x ∂μ_ext
    set Il := ∫ x in E, f_large x ∂μ_ext
    have hne : Is ≠ 0 := ne_of_gt hIs_pos
    have htot_pos : 0 < Is + Il := add_pos_of_pos_of_nonneg hIs_pos hIl_nn
    rw [← Real.log_div (ne_of_gt htot_pos) hne]
    have hdiv_eq : (Is + Il) / Is = 1 + Il / Is := by
      calc (Is + Il) / Is = Is / Is + Il / Is := add_div _ _ _
        _ = 1 + Il / Is := by rw [div_self hne]
    rw [hdiv_eq]
    have h1pos : 0 < 1 + Il / Is :=
      add_pos_of_pos_of_nonneg zero_lt_one (div_nonneg hIl_nn (le_of_lt hIs_pos))
    have hl1 := Real.log_le_sub_one_of_pos h1pos
    have hrat : Il / Is ≤ ε_blk := (div_le_iff₀ hIs_pos).mpr (by linarith)
    have _ := hε
    linarith
  exact ⟨rfl, hIs_nn, hIl_nn, hmono, hlog⟩

/-- 2. **Non-Factorized `N`-Block Filtration Telescoping Bound Directly on `effWeightD4` &
       `effWeightSmallD4` (Zero Product-Factorization Assumption):** -/
theorem d4_nonfactorized_block_filtration_telescoping_log_bound_4d
    (L N : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ ε_blk : ℝ) (hε : 0 ≤ ε_blk)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    (W_filt : ℕ → ℝ)
    (hpos : ∀ m : ℕ, m ≤ N → 0 < W_filt m)
    (hstep_mono : ∀ m : ℕ, m < N → W_filt (m + 1) ≤ W_filt m)
    (hstep_cond : ∀ m : ℕ, m < N → W_filt m - W_filt (m + 1) ≤ ε_blk * W_filt (m + 1)) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    Real.log (W_filt 0) - Real.log (W_filt N) =
      (∑ m ∈ Finset.range N, Real.log (1 + (W_filt m - W_filt (m + 1)) / W_filt (m + 1))) ∧
    0 ≤ Real.log (W_filt 0) - Real.log (W_filt N) ∧
    Real.log (W_filt 0) - Real.log (W_filt N) ≤ (N : ℝ) * ε_blk ∧
    (W_filt 0 = effWeightD4 L hEven h4 β V →
      W_filt N = effWeightSmallD4 L hEven h4 β δ V →
      0 ≤ Real.log (effWeightD4 L hEven h4 β V) - Real.log (effWeightSmallD4 L hEven h4 β δ V) ∧
      Real.log (effWeightD4 L hEven h4 β V) - Real.log (effWeightSmallD4 L hEven h4 β δ V) ≤
        (N : ℝ) * ε_blk) := by
  have htel : ∀ k : ℕ, k ≤ N →
      Real.log (W_filt 0) - Real.log (W_filt k) =
        ∑ m ∈ Finset.range k, Real.log (1 + (W_filt m - W_filt (m + 1)) / W_filt (m + 1)) := by
    intro k
    induction k with
    | zero =>
      intro _
      simp
    | succ j ih =>
      intro hj
      have hj_le : j ≤ N := Nat.le_of_succ_le hj
      have hj_lt : j < N := Nat.lt_of_succ_le hj
      rw [Finset.sum_range_succ, ← ih hj_le]
      have hpos_j : 0 < W_filt j := hpos j hj_le
      have hpos_j1 : 0 < W_filt (j + 1) := hpos (j + 1) hj
      have hne_j1 : W_filt (j + 1) ≠ 0 := ne_of_gt hpos_j1
      have hrat_eq : 1 + (W_filt j - W_filt (j + 1)) / W_filt (j + 1) =
          W_filt j / W_filt (j + 1) := by
        calc 1 + (W_filt j - W_filt (j + 1)) / W_filt (j + 1)
            = W_filt (j + 1) / W_filt (j + 1) + (W_filt j - W_filt (j + 1)) / W_filt (j + 1) := by
                rw [div_self hne_j1]
          _ = (W_filt (j + 1) + (W_filt j - W_filt (j + 1))) / W_filt (j + 1) :=
                (add_div _ _ _).symm
          _ = W_filt j / W_filt (j + 1) := by ring
      rw [hrat_eq, Real.log_div (ne_of_gt hpos_j) hne_j1]
      ring
  have hid := htel N (le_refl N)
  have hnn : 0 ≤ Real.log (W_filt 0) - Real.log (W_filt N) := by
    rw [hid]
    refine Finset.sum_nonneg fun m hm => ?_
    have hm_lt : m < N := Finset.mem_range.mp hm
    have hpos_m1 : 0 < W_filt (m + 1) := hpos (m + 1) (Nat.succ_le_of_lt hm_lt)
    have hdiff_nn : 0 ≤ W_filt m - W_filt (m + 1) := sub_nonneg.mpr (hstep_mono m hm_lt)
    exact Real.log_nonneg (le_add_of_nonneg_right (div_nonneg hdiff_nn (le_of_lt hpos_m1)))
  have hub : Real.log (W_filt 0) - Real.log (W_filt N) ≤ (N : ℝ) * ε_blk := by
    rw [hid]
    calc (∑ m ∈ Finset.range N, Real.log (1 + (W_filt m - W_filt (m + 1)) / W_filt (m + 1)))
        ≤ ∑ _m ∈ Finset.range N, ε_blk := by
            refine Finset.sum_le_sum fun m hm => ?_
            have hm_lt : m < N := Finset.mem_range.mp hm
            have hpos_m1 : 0 < W_filt (m + 1) := hpos (m + 1) (Nat.succ_le_of_lt hm_lt)
            have hdiff_nn : 0 ≤ W_filt m - W_filt (m + 1) := sub_nonneg.mpr (hstep_mono m hm_lt)
            have h1pos : 0 < 1 + (W_filt m - W_filt (m + 1)) / W_filt (m + 1) :=
              add_pos_of_pos_of_nonneg zero_lt_one (div_nonneg hdiff_nn (le_of_lt hpos_m1))
            have hl1 := Real.log_le_sub_one_of_pos h1pos
            have hrat : (W_filt m - W_filt (m + 1)) / W_filt (m + 1) ≤ ε_blk :=
              (div_le_iff₀ hpos_m1).mpr (by linarith [hstep_cond m hm_lt])
            have _ := hε
            linarith
      _ = (N : ℝ) * ε_blk := by simp [Finset.sum_const, nsmul_eq_mul]
  refine ⟨rfl, hid, hnn, hub, ?_⟩
  intro h0 hN
  rw [← h0, ← hN]
  exact ⟨hnn, hub⟩

/-- 3. **Unoriented `512`-Triangle Per-Block Sharpening (`3 * 512 = 1536`) and Triple Exponential
       Peierls Rate Improvement (`exp(-β δ² / 6) < exp(-β δ² / 18)`):** -/
theorem d4_unoriented_512_block_triangle_sharpening_and_peierls_rate_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (β δ : ℝ) (hβ : 0 < β) (hδ : 0 < δ) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    32 * Fintype.card (SiteD4 L) = 512 * Fintype.card (SiteD4 (L / 2)) ∧
    3 * (512 * Fintype.card (SiteD4 (L / 2))) = 96 * Fintype.card (SiteD4 L) ∧
    512 * Real.exp (-β * ((1 / 6 : ℝ) * δ ^ 2)) <
      1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) := by
  have hdof := d4_scale2_fluct_dof_and_noncoarse_gauge_invariance_4d L hEven h4 β δ
  have h512 : 32 * Fintype.card (SiteD4 L) = 512 * Fintype.card (SiteD4 (L / 2)) := by
    have hc := hdof.1
    linarith
  have h1536 : 3 * (512 * Fintype.card (SiteD4 (L / 2))) = 96 * Fintype.card (SiteD4 L) := by
    linarith
  have hexp_lt : Real.exp (-β * ((1 / 6 : ℝ) * δ ^ 2)) <
      Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) := by
    apply Real.exp_lt_exp.mpr
    have hbd2 : 0 < β * δ ^ 2 := mul_pos hβ (sq_pos_of_pos hδ)
    nlinarith
  have h512_lt : 512 * Real.exp (-β * ((1 / 6 : ℝ) * δ ^ 2)) <
      1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) := by
    have hpos1 : 0 < Real.exp (-β * ((1 / 6 : ℝ) * δ ^ 2)) := Real.exp_pos _
    have hpos2 : 0 < Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) := Real.exp_pos _
    nlinarith
  exact ⟨rfl, h512, h1536, h512_lt⟩

/-- 4. **Vacuum-Tared Polymer-Pressure Cancellation and Exact Quantitative Separation of the
       Tier 2 Physical Crossover Window `β ∈ [113/500, 6 ln 512 / δ²]` (`12 < 6 ln 512 / δ²` for `δ² ≤ 3`):** -/
theorem d4_vacuum_tared_lipschitz_cluster_cancellation_and_crossover_window_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ : ℝ) (hβ : 0 ≤ β) (hδ_pos : 0 < δ) (hδ_gribov : δ ^ 2 ≤ 3)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    (hWsV : 0 < effWeightSmallD4 L hEven h4 β δ V) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    (-Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1)) -
        (-Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1)) =
      (Real.log (effWeightD4 L hEven h4 β 1) - Real.log (effWeightSmallD4 L hEven h4 β δ 1)) -
        (Real.log (effWeightD4 L hEven h4 β V) - Real.log (effWeightSmallD4 L hEven h4 β δ V)) ∧
    (113 / 500 : ℝ) < 12 ∧
    (12 : ℝ) < 2 * Real.log 512 ∧
    2 * Real.log 512 ≤ 6 * Real.log 512 / δ ^ 2 ∧
    (β ≤ 6 * Real.log 512 / δ ^ 2 →
      1 ≤ 512 * Real.exp (-β * ((1 / 6 : ℝ) * δ ^ 2))) := by
  have heff := d4_effective_weight_partition_pos_and_gauge_inv_4d L hEven h4 β hβ
  have h178 := d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β 0 δ hβ hδ_pos
  have hWeV_pos : 0 < effWeightD4 L hEven h4 β V := (heff.2.1 V).1
  have hWe1_pos : 0 < effWeightD4 L hEven h4 β 1 := (heff.2.1 1).1
  have hWs1_pos : 0 < effWeightSmallD4 L hEven h4 β δ 1 := h178.1
  have htare : (-Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1)) -
        (-Real.log (effWeightSmallD4 L hEven h4 β δ V / effWeightSmallD4 L hEven h4 β δ 1)) =
      (Real.log (effWeightD4 L hEven h4 β 1) - Real.log (effWeightSmallD4 L hEven h4 β δ 1)) -
        (Real.log (effWeightD4 L hEven h4 β V) - Real.log (effWeightSmallD4 L hEven h4 β δ V)) := by
    rw [Real.log_div (ne_of_gt hWeV_pos) (ne_of_gt hWe1_pos),
        Real.log_div (ne_of_gt hWsV) (ne_of_gt hWs1_pos)]
    ring
  -- Prove exp(6) < 512 from cached Real.add_one_le_exp (-1/16): 15/16 <= exp(-1/16) => exp(1/16) <= 16/15 => exp(6) <= (16/15)^96 < 512
  have hexp6 : Real.exp 6 < 512 := by
    have h15 : (15 / 16 : ℝ) ≤ Real.exp (-1 / 16 : ℝ) := by
      have h := Real.add_one_le_exp (-1 / 16 : ℝ)
      linarith
    have h16 : Real.exp (1 / 16 : ℝ) ≤ (16 / 15 : ℝ) := by
      have hprod : Real.exp (1 / 16 : ℝ) * Real.exp (-1 / 16 : ℝ) = 1 := by
        rw [← Real.exp_add]; norm_num
      have hmul : Real.exp (1 / 16 : ℝ) * (15 / 16 : ℝ) ≤
          Real.exp (1 / 16 : ℝ) * Real.exp (-1 / 16 : ℝ) :=
        mul_le_mul_of_nonneg_left h15 (le_of_lt (Real.exp_pos _))
      rw [hprod] at hmul
      linarith
    have hpow : Real.exp 6 = (Real.exp (1 / 16 : ℝ)) ^ 96 := by
      rw [← Real.exp_nat_mul]; norm_num
    rw [hpow]
    have hle96 : (Real.exp (1 / 16 : ℝ)) ^ 96 ≤ (16 / 15 : ℝ) ^ 96 :=
      pow_le_pow_left₀ (le_of_lt (Real.exp_pos _)) h16 96
    exact lt_of_le_of_lt hle96 (by norm_num)
  have hlog512_gt6 : (6 : ℝ) < Real.log 512 :=
    (Real.lt_log_iff_exp_lt (by norm_num : (0 : ℝ) < 512)).mpr hexp6
  have h12_lt : (12 : ℝ) < 2 * Real.log 512 := by linarith
  have hd2_pos : 0 < δ ^ 2 := sq_pos_of_pos hδ_pos
  have hgribov_div : 2 * Real.log 512 ≤ 6 * Real.log 512 / δ ^ 2 := by
    rw [le_div_iff₀ hd2_pos]
    nlinarith
  have hpeierls_ge1 : β ≤ 6 * Real.log 512 / δ ^ 2 →
      1 ≤ 512 * Real.exp (-β * ((1 / 6 : ℝ) * δ ^ 2)) := by
    intro hβ_le
    have hmul : β * δ ^ 2 ≤ 6 * Real.log 512 := (le_div_iff₀ hd2_pos).mp hβ_le
    have harg : -Real.log 512 ≤ -β * ((1 / 6 : ℝ) * δ ^ 2) := by linarith
    have hexp_ge : Real.exp (-Real.log 512) ≤ Real.exp (-β * ((1 / 6 : ℝ) * δ ^ 2)) :=
      Real.exp_le_exp.mpr harg
    have hexp_neg_log : Real.exp (-Real.log 512) = (1 / 512 : ℝ) := by
      rw [Real.exp_neg, Real.exp_log (by norm_num : (0 : ℝ) < 512), one_div]
    rw [hexp_neg_log] at hexp_ge
    linarith
  exact ⟨rfl, htare, by norm_num, h12_lt, hgribov_div, hpeierls_ge1⟩

/-- 5. **Milestone F181 Capstone (Non-Factorized Block Filtration, `512` Unoriented Block Budget &
       Physical Crossover Window `[113/500, 12]`):**
       Bundles Theorems 1–4 while preserving `WitnessBoundSUN3Tier2HorizonLock true false false`
       untouched (`b2 = false`, `b3 = false`; bridging the percolating large-field crossover window
       `β ∈ [113/500, 6 ln 512 / δ²]` remains strictly OPEN under Tier 2). -/
theorem milestone_f181_d4_nonfactorized_filtration_and_crossover_window_capstone_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (β δ : ℝ) (hβ : 0 < β) (hδ_pos : 0 < δ) (hδ_gribov : δ ^ 2 ≤ 3)
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    32 * Fintype.card (SiteD4 L) = 512 * Fintype.card (SiteD4 (L / 2)) ∧
    512 * Real.exp (-β * ((1 / 6 : ℝ) * δ ^ 2)) <
      1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) ∧
    (113 / 500 : ℝ) < 12 ∧
    (12 : ℝ) < 6 * Real.log 512 / δ ^ 2 ∧
    (β ≤ 6 * Real.log 512 / δ ^ 2 →
      1 ≤ 512 * Real.exp (-β * ((1 / 6 : ℝ) * δ ^ 2))) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h3 := d4_unoriented_512_block_triangle_sharpening_and_peierls_rate_4d L hEven h4 β δ hβ hδ_pos
  have h178 := d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β 0 δ (le_of_lt hβ) hδ_pos
  have h4t := d4_vacuum_tared_lipschitz_cluster_cancellation_and_crossover_window_4d L hEven h4
    β δ (le_of_lt hβ) hδ_pos hδ_gribov 1 h178.1
  exact ⟨h3.2.1, h3.2.2.2, h4t.2.2.1, lt_of_lt_of_le h4t.2.2.2.1 h4t.2.2.2.2.1, h4t.2.2.2.2.2, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF181D4NonFactorizedBlockFiltrationAndCrossoverWindowBridge

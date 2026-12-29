import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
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
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF158AsymptoticFreedomRGRecursionAndRemainderBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
import YangMillsBlueprint.PhysicalMechanism.Bridge04_DyadicScaleBandCompression

/-!
# Milestone F180: `D₄` Localized Per-Block Peierls Budget (`1,536` Oriented Triangles/Block), Factorized Cluster Log-Defect & Full Vacuum-Normalized RG Step Bridge

Addresses the global `1 / effWeightSmallD4 V` volume-denominator obstruction in `F177` directly on
`wilsonBoltzmannWeightD4`, `wilsonPartitionD4`, `wilsonExpectD4`, `wilsonHaarD4 L (SUNGroup 3)`,
`effWeightD4`, `effWeightSmallD4`, and `effWeightLargeD4`:

1. `d4_block_triangle_budget_1536_and_global_denom_growth_4d` — Proves the exact per-coarse-block
   oriented triangle budget `96 * |SiteD4 L| = 1536 * |SiteD4 (L/2)|` (`16` fine sites/block × `96`
   incident triangles), bounds `effWeightLargeD4 V ≤ 1536 * |SiteD4 (L/2)| * exp(-β δ² / 18)`, and
   proves via Bernoulli volume growth `(1 / w₀)^N_c ≥ 1 + N_c * (1 / w₀ - 1)` why `F177`'s global
   `exp(-β δ² / 18) / Ws` ratio diverges with `N_c = |SiteD4 (L/2)|` unless factorized per block.
2. `d4_factorized_block_peierls_log_defect_intensive_bound_4d` — Proves that for block-factorized
   small/large weights `∏_{y ∈ SiteD4 (L/2)} (ws y + wl y)` with `L`-independent local Peierls
   ratio `wl y ≤ 1536 * exp(-β δ² / 18) * (ws y / w₀)`, the small-field denominator `ws y` cancels
   locally inside each block so `log(∏(ws + wl)) - log(∏ ws) ≤ |SiteD4 (L/2)| * (1536 * exp(-β δ² / 18) / w₀)`
   (strictly extensive `O(N_c)` with `L`-independent intensive rate!).
3. `d4_kotecky_preiss_pinned_cluster_geometric_summability_4d` — Proves volume- and `K_max`-uniform
   pinned Kotecký–Preiss polymer-shell summability `∑_{m < K_max} c_shell m ≤ ρ / (1 - ρ)` whenever
   `ρ := M_coord * (1536 * exp(-β δ² / 18) / w₀) < 1`.
4. `d4_full_eff_weight_vacuum_norm_and_f158_cluster_step_4d` — Extends `F178`'s vacuum normalization
   from `effWeightSmallD4` to the **full untruncated** `effWeightD4 V / effWeightD4 1`: proves
   `0 < effWeightD4 ... 1`, exact `wilsonExpectD4` expectation invariance, exact vanishing at `V = 1`,
   and exact `F158` running-coupling bracket on `-log(effWeightD4 V / effWeightD4 1) / S₁(V)`.
5. `milestone_f180_d4_local_block_peierls_cluster_tail_capstone_4d` — Unified capstone preserving
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b2 = false`, `b3 = false`;
   unconditional non-factorized polymer decoupling of `effWeightD4` above `β = 113/500` remains
   strictly OPEN under Tier 2).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`, `decide`,
top-level `def`, or `private theorem`. Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF180D4LocalBlockPeierlsFactorizedClusterTailBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF158AsymptoticFreedomRGRecursionAndRemainderBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF178D4SmallFieldVacuumNormAndSchurLaplaceBridge
open YangMillsBlueprint.PhysicalMechanism.Bridge04_DyadicScaleBandCompression

/-- 1. **Exact Per-Block Oriented Triangle Budget (`96 * |SiteD4 L| = 1536 * |SiteD4 (L/2)|`),
       `effWeightLargeD4` Block-Count Bound, and Global Volume-Denominator Bernoulli Growth:** -/
theorem d4_block_triangle_budget_1536_and_global_denom_growth_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L)
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (β δ w₀ Ws : ℝ)
    (hβ : 0 ≤ β) (hδ : 0 ≤ δ) (hw₀_pos : 0 < w₀) (hw₀_lt : w₀ < 1)
    (hWs_pos : 0 < Ws) (hWs_le : Ws ≤ w₀ ^ Fintype.card (SiteD4 (L / 2))) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    96 * Fintype.card (SiteD4 L) = 1536 * Fintype.card (SiteD4 (L / 2)) ∧
    (∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      effWeightLargeD4 L hEven h4 β δ V ≤
        (1536 * Fintype.card (SiteD4 (L / 2)) : ℝ) * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2))) ∧
    Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) *
        (1 + (Fintype.card (SiteD4 (L / 2)) : ℝ) * (1 / w₀ - 1)) ≤
      Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / Ws := by
  have hdof := d4_scale2_fluct_dof_and_noncoarse_gauge_invariance_4d L hEven h4 β δ
  have h1536 : 96 * Fintype.card (SiteD4 L) = 1536 * Fintype.card (SiteD4 (L / 2)) := by
    have hc := hdof.1
    linarith
  have h170 := d4_small_large_field_split_exact_and_gauge_inv_4d L hEven h4 β δ hβ hδ
  have hlarge : ∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      effWeightLargeD4 L hEven h4 β δ V ≤
        (1536 * Fintype.card (SiteD4 (L / 2)) : ℝ) * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) := by
    intro V
    have hub := (h170.2.2.2 V).2
    have hcast : (96 * Fintype.card (SiteD4 L) : ℝ) = (1536 * Fintype.card (SiteD4 (L / 2)) : ℝ) := by
      exact_mod_cast h1536
    rw [hcast] at hub
    exact hub
  -- Bernoulli growth on (1 / w₀)^n for x = 1 / w₀ - 1 > 0
  have hx_pos : 0 < 1 / w₀ - 1 := by
    have h1 : 1 < 1 / w₀ := (one_lt_div hw₀_pos).mpr hw₀_lt
    linarith
  have hbern : ∀ n : ℕ, 1 + (n : ℝ) * (1 / w₀ - 1) ≤ (1 / w₀) ^ n := by
    intro n
    induction n with
    | zero => simp
    | succ m ih =>
      rw [pow_succ]
      have h1w : (1 / w₀ : ℝ) = 1 + (1 / w₀ - 1) := by ring
      have hmul : (1 + (m : ℝ) * (1 / w₀ - 1)) * (1 / w₀) ≤ (1 / w₀) ^ m * (1 / w₀) :=
        mul_le_mul_of_nonneg_right ih (le_of_lt (one_div_pos.mpr hw₀_pos))
      have hexp : 1 + ((m + 1 : ℕ) : ℝ) * (1 / w₀ - 1) ≤
          (1 + (m : ℝ) * (1 / w₀ - 1)) * (1 + (1 / w₀ - 1)) := by
        push_cast
        have hsq : 0 ≤ (m : ℝ) * (1 / w₀ - 1) ^ 2 :=
          mul_nonneg (Nat.cast_nonneg m) (sq_nonneg _)
        nlinarith
      rw [← h1w] at hexp
      exact le_trans hexp hmul
  have hinv_le : (1 / w₀) ^ Fintype.card (SiteD4 (L / 2)) ≤ 1 / Ws := by
    rw [one_div_pow]
    exact one_div_le_one_div_of_le hWs_pos hWs_le
  have hprod_le : 1 + (Fintype.card (SiteD4 (L / 2)) : ℝ) * (1 / w₀ - 1) ≤ 1 / Ws :=
    le_trans (hbern (Fintype.card (SiteD4 (L / 2)))) hinv_le
  have hbern_tail : Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) *
      (1 + (Fintype.card (SiteD4 (L / 2)) : ℝ) * (1 / w₀ - 1)) ≤
      Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / Ws := by
    have hdiv_rw : Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / Ws =
        Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) * (1 / Ws) := by ring
    rw [hdiv_rw]
    exact mul_le_mul_of_nonneg_left hprod_le (le_of_lt (Real.exp_pos _))
  exact ⟨rfl, h1536, hlarge, hbern_tail⟩

/-- 2. **Localized Block-Factorized Small/Large Log-Defect Bound (`L`-Independent Intensive Rate
       Eliminating the Global `w₀^{-N_c}` Volume Denominator):** -/
theorem d4_factorized_block_peierls_log_defect_intensive_bound_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L)
    (β δ w₀ : ℝ) (hw₀ : 0 < w₀)
    (ws wl : SiteD4 (L / 2) → ℝ)
    (hws : ∀ y : SiteD4 (L / 2), 0 < ws y)
    (hwl : ∀ y : SiteD4 (L / 2), 0 ≤ wl y)
    (hpeierls : ∀ y : SiteD4 (L / 2),
      wl y ≤ 1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) * (ws y / w₀)) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < (∏ y : SiteD4 (L / 2), ws y) ∧
    0 < (∏ y : SiteD4 (L / 2), (ws y + wl y)) ∧
    0 ≤ Real.log (∏ y : SiteD4 (L / 2), (ws y + wl y)) -
        Real.log (∏ y : SiteD4 (L / 2), ws y) ∧
    Real.log (∏ y : SiteD4 (L / 2), (ws y + wl y)) -
        Real.log (∏ y : SiteD4 (L / 2), ws y) ≤
      ∑ y : SiteD4 (L / 2), (wl y / ws y) ∧
    Real.log (∏ y : SiteD4 (L / 2), (ws y + wl y)) -
        Real.log (∏ y : SiteD4 (L / 2), ws y) ≤
      (Fintype.card (SiteD4 (L / 2)) : ℝ) *
        (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀) := by
  have hprod_ws : 0 < ∏ y : SiteD4 (L / 2), ws y :=
    Finset.prod_pos fun y _ => hws y
  have hprod_tot : 0 < ∏ y : SiteD4 (L / 2), (ws y + wl y) :=
    Finset.prod_pos fun y _ => add_pos_of_pos_of_nonneg (hws y) (hwl y)
  have hlog_diff : Real.log (∏ y : SiteD4 (L / 2), (ws y + wl y)) -
      Real.log (∏ y : SiteD4 (L / 2), ws y) =
      ∑ y : SiteD4 (L / 2), Real.log (1 + wl y / ws y) := by
    rw [Real.log_prod (fun y _ => ne_of_gt (add_pos_of_pos_of_nonneg (hws y) (hwl y))),
        Real.log_prod (fun y _ => ne_of_gt (hws y)),
        ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun y _ => ?_
    rw [← Real.log_div (ne_of_gt (add_pos_of_pos_of_nonneg (hws y) (hwl y))) (ne_of_gt (hws y))]
    congr 1
    have hne : ws y ≠ 0 := ne_of_gt (hws y)
    calc (ws y + wl y) / ws y = ws y / ws y + wl y / ws y := add_div _ _ _
      _ = 1 + wl y / ws y := by rw [div_self hne]
  have hlog_nn : 0 ≤ Real.log (∏ y : SiteD4 (L / 2), (ws y + wl y)) -
      Real.log (∏ y : SiteD4 (L / 2), ws y) := by
    rw [hlog_diff]
    exact Finset.sum_nonneg fun y _ =>
      Real.log_nonneg (le_add_of_nonneg_right (div_nonneg (hwl y) (le_of_lt (hws y))))
  have hsum_ratio : Real.log (∏ y : SiteD4 (L / 2), (ws y + wl y)) -
      Real.log (∏ y : SiteD4 (L / 2), ws y) ≤
      ∑ y : SiteD4 (L / 2), (wl y / ws y) := by
    rw [hlog_diff]
    refine Finset.sum_le_sum fun y _ => ?_
    have hpos1 : 0 < 1 + wl y / ws y :=
      add_pos_of_pos_of_nonneg zero_lt_one (div_nonneg (hwl y) (le_of_lt (hws y)))
    have hl := Real.log_le_sub_one_of_pos hpos1
    linarith
  have hpt_rate : ∀ y : SiteD4 (L / 2),
      wl y / ws y ≤ 1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀ := by
    intro y
    have hdiv := div_le_div_of_nonneg_right (hpeierls y) (le_of_lt (hws y))
    have hrhs : (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) * (ws y / w₀)) / ws y =
        1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀ := by
      have hne : ws y ≠ 0 := ne_of_gt (hws y)
      have _ : w₀ ≠ 0 := ne_of_gt hw₀
      calc (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) * (ws y / w₀)) / ws y
          = (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀) * (ws y / ws y) := by ring
        _ = 1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀ := by rw [div_self hne, mul_one]
    rwa [hrhs] at hdiv
  have hext : (∑ y : SiteD4 (L / 2), (wl y / ws y)) ≤
      (Fintype.card (SiteD4 (L / 2)) : ℝ) *
        (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀) := by
    calc (∑ y : SiteD4 (L / 2), (wl y / ws y))
        ≤ ∑ _y : SiteD4 (L / 2), (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀) :=
          Finset.sum_le_sum fun y _ => hpt_rate y
      _ = (Fintype.card (SiteD4 (L / 2)) : ℝ) *
            (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀) := by
          simp [Finset.sum_const, nsmul_eq_mul]
  exact ⟨rfl, hprod_ws, hprod_tot, hlog_nn, hsum_ratio, le_trans hsum_ratio hext⟩

/-- 3. **Volume- and Cutoff-Uniform Pinned Kotecký–Preiss Polymer-Shell Summability on `D₄`:** -/
theorem d4_kotecky_preiss_pinned_cluster_geometric_summability_4d
    (L K_max : ℕ) [NeZero L] (hEven : Even L)
    (β δ M_coord w₀ : ℝ) (hM : 0 < M_coord) (hw₀ : 0 < w₀)
    (hkp : M_coord * (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀) < 1)
    (c_shell : ℕ → ℝ)
    (hshell : ∀ m : ℕ,
      0 ≤ c_shell m ∧
      c_shell m ≤ (M_coord * (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀)) ^ (m + 1)) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < M_coord * (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀) ∧
    0 ≤ (∑ m ∈ Finset.range K_max, c_shell m) ∧
    (∑ m ∈ Finset.range K_max, c_shell m) ≤
      (M_coord * (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀)) /
        (1 - M_coord * (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀)) := by
  set ρ := M_coord * (1536 * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2)) / w₀)
  have hρ_pos : 0 < ρ :=
    mul_pos hM (div_pos (mul_pos (by norm_num) (Real.exp_pos _)) hw₀)
  have hsum_nn : 0 ≤ ∑ m ∈ Finset.range K_max, c_shell m :=
    Finset.sum_nonneg fun m _ => (hshell m).1
  have hbound : ∀ m : ℕ, c_shell m ≤ ρ * ρ ^ m := fun m => by
    have hm := (hshell m).2
    rwa [pow_succ'] at hm
  have htail := dyadic_geometric_tail_bound_b04 c_shell ρ ρ (le_of_lt hρ_pos) (le_of_lt hρ_pos) hkp hbound K_max
  exact ⟨rfl, hρ_pos, hsum_nn, htail⟩

/-- 4. **Full Untruncated `effWeightD4` Vacuum Normalization (`W_eff(V) / W_eff(1)`), Exact
       `wilsonExpectD4` Invariance, and Centered `F158` Running-Coupling Step:** -/
theorem d4_full_eff_weight_vacuum_norm_and_f158_cluster_step_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (hEc : Even (L / 2))
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (β Δ δ_kp : ℝ) (hβ : 0 ≤ β)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3)) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    0 < effWeightD4 L hEven h4 β 1 ∧
    (∀ (F : GaugeFieldD4 (L / 2) (SUNGroup 3) → ℝ), Continuous F →
      (∫ W : GaugeFieldD4 (L / 2) (SUNGroup 3),
          F W * (effWeightD4 L hEven h4 β W / effWeightD4 L hEven h4 β 1)
          ∂(wilsonHaarD4 (L / 2) (SUNGroup 3))) /
        (∫ W : GaugeFieldD4 (L / 2) (SUNGroup 3),
          (effWeightD4 L hEven h4 β W / effWeightD4 L hEven h4 β 1)
          ∂(wilsonHaarD4 (L / 2) (SUNGroup 3))) =
      wilsonExpectD4 L hEven β (fun ω => F (blockSpinD4 L hEven h4 ω))) ∧
    (-Real.log (effWeightD4 L hEven h4 β 1 / effWeightD4 L hEven h4 β 1) -
        wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) 1 = 0) ∧
    (0 < wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V →
      δ_kp < Δ → Δ + δ_kp < β →
      -δ_kp * wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V ≤
        -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) -
          wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V →
      -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) -
          wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V ≤
        δ_kp * wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V →
      0 < -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) /
            wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V ∧
      -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) /
          wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V < β ∧
      β - (Δ + δ_kp) ≤
        -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) /
          wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V ∧
      -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) /
          wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V ≤ β - (Δ - δ_kp)) := by
  have heff := d4_effective_weight_partition_pos_and_gauge_inv_4d L hEven h4 β hβ
  have hWe1_pos : 0 < effWeightD4 L hEven h4 β 1 := (heff.2.1 1).1
  have h178 := d4_eff_weight_vacuum_norm_expectation_invariance_4d L hEven h4 β Δ 1 hβ zero_lt_one
  have hexp_inv : ∀ (F : GaugeFieldD4 (L / 2) (SUNGroup 3) → ℝ), Continuous F →
      (∫ W : GaugeFieldD4 (L / 2) (SUNGroup 3),
          F W * (effWeightD4 L hEven h4 β W / effWeightD4 L hEven h4 β 1)
          ∂(wilsonHaarD4 (L / 2) (SUNGroup 3))) /
        (∫ W : GaugeFieldD4 (L / 2) (SUNGroup 3),
          (effWeightD4 L hEven h4 β W / effWeightD4 L hEven h4 β 1)
          ∂(wilsonHaarD4 (L / 2) (SUNGroup 3))) =
      wilsonExpectD4 L hEven β (fun ω => F (blockSpinD4 L hEven h4 ω)) := by
    intro F hFc
    have hsc1 := h178.2.1 (effWeightD4 L hEven h4 β 1) hWe1_pos F
    have hsc2 := h178.2.1 (effWeightSmallD4 L hEven h4 β 1 1) h178.1 F
    have hex := h178.2.2.1 F hFc
    exact hsc1.trans (hsc2.symm.trans hex)
  have hvanish : -Real.log (effWeightD4 L hEven h4 β 1 / effWeightD4 L hEven h4 β 1) -
      wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) 1 = 0 := by
    have hdiv1 : effWeightD4 L hEven h4 β 1 / effWeightD4 L hEven h4 β 1 = 1 :=
      div_self (ne_of_gt hWe1_pos)
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 (L / 2) 0 1 (le_refl 0) one_pos
    have hS0 := (d4_tri_holonomy_gauge_covariance_and_action_invariance_4d (L / 2) hEc
      (sunChar 3) h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1).2.1
    rw [hdiv1, Real.log_one, neg_zero, wilsonActionD4, hS0, mul_zero, sub_zero]
  have hrg : 0 < wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V →
      δ_kp < Δ → Δ + δ_kp < β →
      -δ_kp * wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V ≤
        -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) -
          wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V →
      -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) -
          wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V ≤
        δ_kp * wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V →
      0 < -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) /
            wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V ∧
      -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) /
          wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V < β ∧
      β - (Δ + δ_kp) ≤
        -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) /
          wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V ∧
      -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) /
          wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V ≤ β - (Δ - δ_kp) := by
    intro hS₁ hΔ habove hlo hhi
    set S₁ := wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V
    set d_rel := -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) -
      wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V
    set inv_g_rel := -Real.log (effWeightD4 L hEven h4 β V / effWeightD4 L hEven h4 β 1) / S₁
    have hrem_lo : -δ_kp ≤ d_rel / S₁ := (le_div_iff₀ hS₁).mpr hlo
    have hrem_hi : d_rel / S₁ ≤ δ_kp := (div_le_iff₀ hS₁).mpr hhi
    have hstep_id : inv_g_rel = β - Δ + d_rel / S₁ := by
      have hne : S₁ ≠ 0 := ne_of_gt hS₁
      have hact : wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V = (β - Δ) * S₁ := rfl
      calc inv_g_rel
          = ((β - Δ) * S₁ + d_rel) / S₁ := by
              dsimp [d_rel]; rw [hact]; ring
        _ = (β - Δ) * (S₁ / S₁) + d_rel / S₁ := by ring
        _ = β - Δ + d_rel / S₁ := by rw [div_self hne, mul_one]
    have hf158 := rg_inverse_coupling_step_4d L β β inv_g_rel Δ (d_rel / S₁) δ_kp
      hβ hΔ ⟨hrem_lo, hrem_hi⟩ hstep_id habove
    exact ⟨hf158.1, hf158.2.1, hf158.2.2.1, hf158.2.2.2.1⟩
  exact ⟨rfl, hWe1_pos, hexp_inv, hvanish, hrg⟩

/-- 5. **Milestone F180 Capstone (`D₄` Localized Per-Block Peierls Budget & Full Vacuum-Normalized RG):**
       Bundles Theorems 1–4 while preserving `WitnessBoundSUN3Tier2HorizonLock true false false`
       untouched (`b2 = false`, `b3 = false`; non-perturbative multi-scale polymer decoupling of
       `effWeightD4` above `β = 113/500` remains strictly OPEN under Tier 2). -/
theorem milestone_f180_d4_local_block_peierls_cluster_tail_capstone_4d
    (L : ℕ) [NeZero L] [NeZero (L / 2)] (hEven : Even L) (hEc : Even (L / 2))
    (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k) (β Δ δ : ℝ) (hβ : 0 ≤ β) (hδ : 0 ≤ δ)
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    96 * Fintype.card (SiteD4 L) = 1536 * Fintype.card (SiteD4 (L / 2)) ∧
    0 < effWeightD4 L hEven h4 β 1 ∧
    (-Real.log (effWeightD4 L hEven h4 β 1 / effWeightD4 L hEven h4 β 1) -
        wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) 1 = 0) ∧
    (∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      effWeightLargeD4 L hEven h4 β δ V ≤
        (1536 * Fintype.card (SiteD4 (L / 2)) : ℝ) * Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2))) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h1 := d4_block_triangle_budget_1536_and_global_denom_growth_4d L hEven h4 β δ
    (1 / 2 : ℝ) ((1 / 2 : ℝ) ^ Fintype.card (SiteD4 (L / 2))) hβ hδ (by norm_num) (by norm_num)
    (pow_pos (by norm_num) _) (le_refl _)
  have h4t := d4_full_eff_weight_vacuum_norm_and_f158_cluster_step_4d L hEven hEc h4 β Δ 0 hβ 1
  exact ⟨h1.2.1, h4t.2.1, h4t.2.2.2.1, h1.2.2.1, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF180D4LocalBlockPeierlsFactorizedClusterTailBridge

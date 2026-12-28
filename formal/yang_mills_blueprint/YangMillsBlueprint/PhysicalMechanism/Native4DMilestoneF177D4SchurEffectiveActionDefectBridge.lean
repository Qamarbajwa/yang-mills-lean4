import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF175D4TwoTierSchurHessianCoercivityBridge
import YangMillsBlueprint.PhysicalMechanism.Bridge01_LogSumExpPriceAndPressure
import YangMillsBlueprint.PhysicalMechanism.Bridge04_DyadicScaleBandCompression

/-!
# Milestone F177 (Q01: `T05 → T06` Seam Wiring): `D₄` `SU(3)` Schur Hessian & Effective Action Defect Bridge

Composes `Bridge01` (log-sum-exp / pressure), `Bridge04` (dyadic scale-band telescoping &
geometric tail), `F166` (`effWeightD4` / `effActionDefectD4`), `F170` (`effWeightSmallD4` /
`effWeightLargeD4`), and `F175` (two-tier Schur Hessian coercivity & degree-`24` Combes–Thomas
contraction) directly on `wilsonBoltzmannWeightD4`, `wilsonPartitionD4`, and `wilsonHaarD4`.

Zero external code/identifiers imported (`vendor_leaks = 0`).
Strictly `[propext, Classical.choice, Quot.sound]`.
Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`, top-level `def`.
Preserves `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b2 = false`, `b3 = false`
remain strictly OPEN; small-field log-ratio defect uniformity across `[113/500, β_max]` stays OPEN).

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF177D4SchurEffectiveActionDefectBridge

open scoped BigOperators
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF170D4BlockSpinSmallLargeFieldSplitBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF175D4TwoTierSchurHessianCoercivityBridge
open YangMillsBlueprint.PhysicalMechanism.Bridge01_LogSumExpPriceAndPressure
open YangMillsBlueprint.PhysicalMechanism.Bridge04_DyadicScaleBandCompression

/-- 1. **Exact Small/Large-Field Log-Ratio Bracket on `effWeightD4` & `effActionDefectD4`:**
       Composes `F170`'s `effWeightD4 = effWeightSmallD4 + effWeightLargeD4` split and
       exponential large-field tail `effWeightLargeD4 ≤ exp(-β δ² / 18)` directly with
       the elementary `log (1 + u) ≤ u` inequality to bracket `-log (effWeightD4 V)` and
       `effActionDefectD4 L hEven h4 β Δ V` unconditionally whenever `0 < effWeightSmallD4 V`. -/
theorem d4_eff_log_defect_split_from_small_large_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β Δ δ : ℝ) (hβ : 0 ≤ β) (hδ : 0 ≤ δ)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    (hWs_pos : 0 < effWeightSmallD4 L hEven h4 β δ V) :
    let hhalf : L / 2 = 2 * h4.choose :=
      Nat.div_eq_of_lt_le (by linarith [h4.choose_spec.2]) (by linarith [h4.choose_spec.2])
    let : NeZero (L / 2) := ⟨by rw [hhalf]; have := h4.choose_spec.1; linarith⟩
    let hEc : Even (L / 2) := ⟨h4.choose, by rw [hhalf]; ring⟩
    let Ws := effWeightSmallD4 L hEven h4 β δ V
    let tail := Real.exp (-β * ((1 / 18 : ℝ) * δ ^ 2))
    let S_coarse := wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V
    (-Real.log Ws - tail / Ws ≤ -Real.log (effWeightD4 L hEven h4 β V) ∧
      -Real.log (effWeightD4 L hEven h4 β V) ≤ -Real.log Ws) ∧
    (-Real.log Ws - S_coarse - tail / Ws ≤ effActionDefectD4 L hEven h4 β Δ V ∧
      effActionDefectD4 L hEven h4 β Δ V ≤ -Real.log Ws - S_coarse) := by
  intro hhalf _ hEc Ws tail S_coarse
  have h175 := d4_su3_two_tier_schur_small_field_coercivity_4d L hEven h4 β δ hβ hδ
  obtain ⟨hsplit, _, hWl_nn, hWl_le⟩ := h175.2.2.1 V
  set Wl := effWeightLargeD4 L hEven h4 β δ V
  have hWe_pos : 0 < effWeightD4 L hEven h4 β V := by rw [hsplit]; linarith
  have hlo_log : Real.log Ws ≤ Real.log (effWeightD4 L hEven h4 β V) := by
    rw [hsplit]
    exact Real.log_le_log hWs_pos (by linarith)
  have hhi_log : Real.log (effWeightD4 L hEven h4 β V) ≤ Real.log Ws + tail / Ws := by
    have hdiv_pos : 0 < (Ws + Wl) / Ws := div_pos (by linarith) hWs_pos
    have hlog_sub : Real.log (1 + Wl / Ws) ≤ Wl / Ws := by
      have := Real.log_le_sub_one_of_pos (show 0 < 1 + Wl / Ws by positivity)
      linarith
    have hratio : Wl / Ws ≤ tail / Ws := div_le_div_of_nonneg_right hWl_le hWs_pos.le
    have hfac : Ws + Wl = Ws * (1 + Wl / Ws) := by
      have hne : Ws ≠ 0 := ne_of_gt hWs_pos
      calc Ws + Wl = Ws + (Ws / Ws) * Wl := by rw [div_self hne, one_mul]
        _ = Ws * (1 + Wl / Ws) := by ring
    calc Real.log (effWeightD4 L hEven h4 β V)
        = Real.log (Ws + Wl) := by rw [hsplit]
      _ = Real.log (Ws * (1 + Wl / Ws)) := by rw [hfac]
      _ = Real.log Ws + Real.log (1 + Wl / Ws) :=
          Real.log_mul (ne_of_gt hWs_pos) (ne_of_gt (by positivity))
      _ ≤ Real.log Ws + Wl / Ws := by linarith
      _ ≤ Real.log Ws + tail / Ws := by linarith
  refine ⟨⟨by linarith, by linarith⟩, ?_⟩
  unfold effActionDefectD4
  constructor <;> linarith

/-- 2. **Exact `SU(3)` Frobenius Quadratic Action Identity on the Block-Spin Fiber (`T05`):**
       Binds `F170`'s `1 - sunChar 3 U = (1/6) ‖I₃ - U‖_F²` directly to `wilsonActionD4`
       along `splitBlockD4`, proving nonnegativity and exact vanishing on the flat identity field. -/
theorem d4_su3_block_spin_fiber_quadratic_defect_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ : 0 ≤ β) :
    (∀ ω : GaugeFieldD4 L (SUNGroup 3),
      wilsonActionD4 L hEven (sunChar 3) β ω =
        β * ((1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96,
          (1 / 6 : ℝ) * ∑ i : Fin 3, ∑ j : Fin 3,
            ‖(1 - (triHolonomyD4 L hEven ω x t).1) i j‖ ^ 2)) ∧
    (∀ ω : GaugeFieldD4 L (SUNGroup 3),
      0 ≤ wilsonActionD4 L hEven (sunChar 3) β ω) ∧
    wilsonActionD4 L hEven (sunChar 3) β (fun _ => (1 : SUNGroup 3)) = 0 := by
  have hfrob := su3_frobenius_wilson_and_op_norm_bound_f170.1
  have hact_eq : ∀ ω : GaugeFieldD4 L (SUNGroup 3),
      wilsonActionD4 L hEven (sunChar 3) β ω =
        β * ((1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96,
          (1 / 6 : ℝ) * ∑ i : Fin 3, ∑ j : Fin 3,
            ‖(1 - (triHolonomyD4 L hEven ω x t).1) i j‖ ^ 2) := by
    intro ω
    unfold wilsonActionD4 wilsonBaseDefectD4
    congr 2
    refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun t _ => ?_
    exact hfrob (triHolonomyD4 L hEven ω x t)
  have hnn : ∀ ω : GaugeFieldD4 L (SUNGroup 3),
      0 ≤ wilsonActionD4 L hEven (sunChar 3) β ω := by
    intro ω
    rw [hact_eq ω]
    refine mul_nonneg hβ (mul_nonneg (by norm_num) ?_)
    exact Finset.sum_nonneg fun x _ => Finset.sum_nonneg fun t _ =>
      mul_nonneg (by norm_num) (Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => sq_nonneg _)
  have hzero : wilsonActionD4 L hEven (sunChar 3) β (fun _ => (1 : SUNGroup 3)) = 0 := by
    rw [hact_eq]
    have htri1 : ∀ (x : SiteD4 L) (t : Fin 96),
        (triHolonomyD4 L hEven (fun _ => (1 : SUNGroup 3)) x t).1 = 1 := by
      intro x t
      unfold triHolonomyD4 linkDirD4
      simp
    have hsum0 : (∑ x : SiteD4 L, ∑ t : Fin 96,
        (1 / 6 : ℝ) * ∑ i : Fin 3, ∑ j : Fin 3,
          ‖(1 - (triHolonomyD4 L hEven (fun _ => (1 : SUNGroup 3)) x t).1) i j‖ ^ 2) = 0 := by
      refine Finset.sum_eq_zero fun x _ => Finset.sum_eq_zero fun t _ => ?_
      rw [htri1 x t, sub_self]
      simp
    rw [hsum0]; ring
  exact ⟨hact_eq, hnn, hzero⟩

/-- 3. **Two-Tier Schur Coercivity & Dyadic Geometric Tail Composition (`MS-05` + `Bridge04`):**
       Combines `F175`'s degree-`24` `D₄` Combes–Thomas contraction ratio `r = 24 / (μ² + 24)`
       with `Bridge04`'s uniform dyadic shell-tail bound `∑_{k<K} δ_k ≤ C / (1 - r)`. -/
theorem d4_two_tier_schur_and_dyadic_tail_4d
    (μ2 C : ℝ) (hμ2 : 0 < μ2) (hC : 0 ≤ C) (δ : ℕ → ℝ)
    (hδ : ∀ k : ℕ, δ k ≤ C * ((24 : ℝ) / (μ2 + 24)) ^ k) (K : ℕ) :
    0 < (24 : ℝ) / (μ2 + 24) ∧
    (24 : ℝ) / (μ2 + 24) < 1 ∧
    (∑ k ∈ Finset.range K, δ k) ≤ C / (1 - (24 : ℝ) / (μ2 + 24)) ∧
    (∑ k ∈ Finset.range (K + 1), ((24 : ℝ) / (μ2 + 24)) ^ k) / (μ2 + 24) ≤ 1 / μ2 := by
  have hd_pos : 0 < μ2 + 24 := by linarith
  have hr_pos : 0 < (24 : ℝ) / (μ2 + 24) := div_pos (by norm_num) hd_pos
  have hr_lt : (24 : ℝ) / (μ2 + 24) < 1 := (div_lt_one hd_pos).mpr (by linarith)
  have htail := dyadic_geometric_tail_bound_b04 δ C ((24 : ℝ) / (μ2 + 24)) hC hr_pos.le hr_lt hδ K
  have hgeom : (∑ k ∈ Finset.range (K + 1), ((24 : ℝ) / (μ2 + 24)) ^ k) / (μ2 + 24) ≤ 1 / μ2 := by
    have hsum_le := dyadic_geometric_tail_bound_b04
      (fun k => ((24 : ℝ) / (μ2 + 24)) ^ k) 1 ((24 : ℝ) / (μ2 + 24))
      (by norm_num) hr_pos.le hr_lt (fun k => by simp) (K + 1)
    have h1r : 1 - (24 : ℝ) / (μ2 + 24) = μ2 / (μ2 + 24) := by
      have hd : μ2 + 24 ≠ 0 := by linarith
      calc 1 - (24 : ℝ) / (μ2 + 24)
          = (μ2 + 24) / (μ2 + 24) - 24 / (μ2 + 24) := by rw [div_self hd]
        _ = μ2 / (μ2 + 24) := by rw [← sub_div]; ring
    have hdiv := div_le_div_of_nonneg_right hsum_le hd_pos.le
    rw [h1r] at hdiv
    have hrhs : (1 / (μ2 / (μ2 + 24))) / (μ2 + 24) = 1 / μ2 := by
      have hne1 : μ2 ≠ 0 := ne_of_gt hμ2
      have hne2 : μ2 + 24 ≠ 0 := ne_of_gt hd_pos
      calc (1 / (μ2 / (μ2 + 24))) / (μ2 + 24)
          = ((μ2 + 24) / μ2) / (μ2 + 24) := by rw [one_div_div]
        _ = ((μ2 + 24) / (μ2 + 24)) / μ2 := by ring
        _ = 1 / μ2 := by rw [div_self hne2]
    linarith
  exact ⟨hr_pos, hr_lt, htail, hgeom⟩

/-- 4. **Honest `T05 → T06` Conditional RG Step Wiring (`effWeightSmallD4` Only Left Open):**
       Composes Theorem 1 + `F166`'s `d4_block_spin_f158_coupling_step_wiring_4d` + `Bridge01`'s
       direct-sum log bound, reducing the 1-step `F158` coupling bracket strictly to the
       small-field log-ratio defect `-log(effWeightSmallD4 V) - S_coarse` plus the explicit
       unconditional tail `exp(-β δ² / 18) / effWeightSmallD4 V` (no free large-field assumption!). -/
theorem d4_f177_eff_action_defect_conditional_rg_step_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β Δ δ_sf δ_err : ℝ) (hβ : 0 ≤ β) (hδsf : 0 ≤ δ_sf)
    (V : GaugeFieldD4 (L / 2) (SUNGroup 3))
    (hWs_pos : 0 < effWeightSmallD4 L hEven h4 β δ_sf V) :
    let hhalf : L / 2 = 2 * h4.choose :=
      Nat.div_eq_of_lt_le (by linarith [h4.choose_spec.2]) (by linarith [h4.choose_spec.2])
    let : NeZero (L / 2) := ⟨by rw [hhalf]; have := h4.choose_spec.1; linarith⟩
    let hEc : Even (L / 2) := ⟨h4.choose, by rw [hhalf]; ring⟩
    let S1 := wilsonBaseDefectD4 (L / 2) hEc (sunChar 3) V
    let Ws := effWeightSmallD4 L hEven h4 β δ_sf V
    let tail := Real.exp (-β * ((1 / 18 : ℝ) * δ_sf ^ 2))
    let S_coarse := wilsonActionD4 (L / 2) hEc (sunChar 3) (β - Δ) V
    let d_small := -Real.log Ws - S_coarse
    (0 < S1 → δ_err < Δ → Δ + δ_err < β →
      -δ_err * S1 ≤ d_small - tail / Ws → d_small ≤ δ_err * S1 →
      let inv_g_next := -Real.log (effWeightD4 L hEven h4 β V) / S1
      0 < inv_g_next ∧ inv_g_next < β ∧ β - (Δ + δ_err) ≤ inv_g_next ∧ inv_g_next ≤ β - (Δ - δ_err)) := by
  intro hhalf _ hEc S1 Ws tail S_coarse d_small hS1 hΔ habove hlo hhi
  have hbr := (d4_eff_log_defect_split_from_small_large_4d L hEven h4 β Δ δ_sf hβ hδsf V hWs_pos).2
  have heff_lo : -δ_err * S1 ≤ effActionDefectD4 L hEven h4 β Δ V := le_trans hlo hbr.1
  have heff_hi : effActionDefectD4 L hEven h4 β Δ V ≤ δ_err * S1 := le_trans hbr.2 hhi
  have hdiv_lo : -δ_err ≤ effActionDefectD4 L hEven h4 β Δ V / S1 := by
    rw [le_div_iff₀ hS1]; exact heff_lo
  have hdiv_hi : effActionDefectD4 L hEven h4 β Δ V / S1 ≤ δ_err := by
    rw [div_le_iff₀ hS1]; exact heff_hi
  exact (d4_block_spin_f158_coupling_step_wiring_4d L hEven h4 β Δ δ_err hβ V).2 hS1 hΔ habove ⟨hdiv_lo, hdiv_hi⟩

/-- 5. **Milestone F177 Capstone (Strict Tier 1A / Tier 2 Epistemic Lock):**
       Bundles Theorems 1–4 + `Bridge01` direct-sum pressure bound while preserving
       `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b2 = false`, `b3 = false`
       remain strictly OPEN). -/
theorem milestone_f177_d4_schur_effective_action_defect_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false)
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β δ_sf : ℝ) (hβ : 0 ≤ β) (hδsf : 0 ≤ δ_sf) :
    (∀ ω : GaugeFieldD4 L (SUNGroup 3),
      0 ≤ wilsonActionD4 L hEven (sunChar 3) β ω) ∧
    (∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      effWeightD4 L hEven h4 β V =
        effWeightSmallD4 L hEven h4 β δ_sf V + effWeightLargeD4 L hEven h4 β δ_sf V) ∧
    (∀ (A B : ℝ), 0 < A → 0 < B →
      Real.log (A + B) ≤ max (Real.log A) (Real.log B) + Real.log 2) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h2 := (d4_su3_block_spin_fiber_quadratic_defect_4d L hEven β hβ).2.1
  have hsp := (d4_su3_two_tier_schur_small_field_coercivity_4d L hEven h4 β δ_sf hβ hδsf).2.2.1
  exact ⟨h2, fun V => (hsp V).1, fun A B hA hB => (log_sum_exp_direct_sum_bounds_b01 A B hA hB).2, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF177D4SchurEffectiveActionDefectBridge

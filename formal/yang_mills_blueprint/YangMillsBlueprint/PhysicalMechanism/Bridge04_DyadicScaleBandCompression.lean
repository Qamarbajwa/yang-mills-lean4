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

/-!
# Clean-Room Bridge 04: Dyadic Scale-Band Telescoping, Marginal Compression & `D₄` RG Shells

Clean-room Lean 4 formalization of:
  1. Exact dyadic scale-band telescoping (`g(K) - g(0) = ∑_{k<K} (g(k+1) - g(k))`).
  2. Uniform geometric tail bound across dyadic shells (`∑_{k<K} r^k ≤ 1 / (1 - r)` for `0 ≤ r < 1`).
  3. Dyadic marginal compression inequality for nonnegative shell sums (linking `P04` enstrophy
     shells and `P03` logarithmic prime bands).
  4. Direct binding to `F166`'s `effWeightD4` and `effActionDefectD4` (`L → L/2`, `4 ∣ L ∧ 8 ≤ L`)
     while keeping `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`P02`).

Zero external code/identifiers imported (`vendor_leaks = 0`).
Strictly `[propext, Classical.choice, Quot.sound]`.
Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`, top-level `def`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Bridge04_DyadicScaleBandCompression

open scoped BigOperators
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF166D4BlockSpinRGAndEffectiveActionBridge

/-- 1. **Exact Dyadic Scale-Band Telescoping Identity:**
       Across `K` renormalization / dyadic shells, the total cumulative drift equals the exact
       sum of single-shell increments. -/
theorem dyadic_scale_band_telescoping_b04 (g : ℕ → ℝ) (K : ℕ) :
    (∑ k ∈ Finset.range K, (g (k + 1) - g k)) = g K - g 0 := by
  induction K with
  | zero => simp
  | succ m ih =>
    rw [Finset.sum_range_succ, ih]
    ring

/-- 2. **Uniform Geometric Shell-Tail Upper Bound (`0 ≤ r < 1`):**
       If single-shell marginal defects decay geometrically (`0 ≤ δ_k ≤ C · r^k`), the cumulative
       drift across **arbitrarily many** shells `K` stays uniformly bounded by `C / (1 - r)`. -/
theorem dyadic_geometric_tail_bound_b04 (δ : ℕ → ℝ) (C r : ℝ)
    (hC : 0 ≤ C) (hr0 : 0 ≤ r) (hr1 : r < 1)
    (hδ : ∀ k : ℕ, δ k ≤ C * r ^ k) (K : ℕ) :
    (∑ k ∈ Finset.range K, δ k) ≤ C / (1 - r) := by
  have h1r : 0 < 1 - r := by linarith
  have hgeom : (1 - r) * (∑ k ∈ Finset.range K, r ^ k) = 1 - r ^ K := by
    induction K with
    | zero => simp
    | succ m ih =>
      rw [Finset.sum_range_succ, mul_add, ih]
      ring
  have hsum_r : (∑ k ∈ Finset.range K, r ^ k) ≤ 1 / (1 - r) := by
    have hrK : 0 ≤ r ^ K := pow_nonneg hr0 K
    have hmul : (1 - r) * (∑ k ∈ Finset.range K, r ^ k) ≤ 1 := by linarith
    have := mul_le_mul_of_nonneg_left hmul (show 0 ≤ 1 / (1 - r) by positivity)
    have hsimp : (1 / (1 - r)) * ((1 - r) * ∑ k ∈ Finset.range K, r ^ k) =
        ∑ k ∈ Finset.range K, r ^ k := by
      have hne : 1 - r ≠ 0 := ne_of_gt h1r
      calc (1 / (1 - r)) * ((1 - r) * ∑ k ∈ Finset.range K, r ^ k)
          = ((1 / (1 - r)) * (1 - r)) * ∑ k ∈ Finset.range K, r ^ k := by ring
        _ = 1 * ∑ k ∈ Finset.range K, r ^ k := by rw [one_div_mul_cancel hne]
        _ = ∑ k ∈ Finset.range K, r ^ k := one_mul _
    linarith
  calc (∑ k ∈ Finset.range K, δ k)
      ≤ ∑ k ∈ Finset.range K, C * r ^ k := Finset.sum_le_sum fun k _ => hδ k
    _ = C * ∑ k ∈ Finset.range K, r ^ k := by rw [← Finset.mul_sum]
    _ ≤ C * (1 / (1 - r)) := mul_le_mul_of_nonneg_left hsum_r hC
    _ = C / (1 - r) := by ring

/-- 3. **Marginal Compression Inequality (Dyadic Shell Aggregation):**
       If shell `k` contributes weight `w_k ≥ 0` and energy density `e_k` bounded by `M`,
       the aggregated marginal loss stays bounded by `M · ∑_k w_k`. -/
theorem dyadic_marginal_compression_b04 (w e : ℕ → ℝ) (M : ℝ) (K : ℕ)
    (hw : ∀ k : ℕ, 0 ≤ w k) (he : ∀ k : ℕ, e k ≤ M) :
    (∑ k ∈ Finset.range K, w k * e k) ≤ M * (∑ k ∈ Finset.range K, w k) := by
  calc (∑ k ∈ Finset.range K, w k * e k)
      ≤ ∑ k ∈ Finset.range K, w k * M := Finset.sum_le_sum fun k _ => mul_le_mul_of_nonneg_left (he k) (hw k)
    _ = M * (∑ k ∈ Finset.range K, w k) := by rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun k _ => by ring

/-- 4. **Direct `P02` `D₄` Block-Spin Shell Positivity & Defect Link (`F166` `L → L/2`, `Check 1A`):**
       Binds the exact 1-step effective weight `effWeightD4` and defect `effActionDefectD4`
       to the dyadic `L → L/2` RG step (`4 ∣ L ∧ 8 ≤ L`) on `SUNGroup 3`. -/
theorem d4_block_spin_dyadic_step_pos_and_factor_b04
    (L : ℕ) [NeZero L] (hEven : Even L) (h4 : ∃ k, 2 ≤ k ∧ L = 4 * k)
    (β Δ : ℝ) (hβ : 0 ≤ β) :
    let hhalf : L / 2 = 2 * h4.choose :=
      Nat.div_eq_of_lt_le (by linarith [h4.choose_spec.2]) (by linarith [h4.choose_spec.2])
    let : NeZero (L / 2) := ⟨by rw [hhalf]; have := h4.choose_spec.1; linarith⟩
    let hEc : Even (L / 2) := ⟨h4.choose, by rw [hhalf]; ring⟩
    (∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      0 < effWeightD4 L hEven h4 β V ∧ effWeightD4 L hEven h4 β V ≤ 1) ∧
    (∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      effWeightD4 L hEven h4 β V =
        wilsonBoltzmannWeightD4 (L / 2) hEc (sunChar 3) (β - Δ) V *
          Real.exp (-effActionDefectD4 L hEven h4 β Δ V)) := by
  intro hhalf _ hEc
  have h3 := (d4_effective_weight_partition_pos_and_gauge_inv_4d L hEven h4 β hβ).2.1
  have h4w : ∀ V : GaugeFieldD4 (L / 2) (SUNGroup 3),
      effWeightD4 L hEven h4 β V =
        wilsonBoltzmannWeightD4 (L / 2) hEc (sunChar 3) (β - Δ) V *
          Real.exp (-effActionDefectD4 L hEven h4 β Δ V) := fun V =>
    (d4_block_spin_f158_coupling_step_wiring_4d L hEven h4 β Δ 0 hβ V).1
  exact ⟨h3, h4w⟩

/-- 5. **Bridge 04 Capstone (Preserving `WitnessBoundSUN3Tier2HorizonLock true false false`):** -/
theorem bridge04_dyadic_scale_band_compression_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    (∀ (g : ℕ → ℝ) (K : ℕ), (∑ k ∈ Finset.range K, (g (k + 1) - g k)) = g K - g 0) ∧
    (∀ (δ : ℕ → ℝ) (C r : ℝ), 0 ≤ C → 0 ≤ r → r < 1 →
      (∀ k : ℕ, δ k ≤ C * r ^ k) → ∀ K : ℕ, (∑ k ∈ Finset.range K, δ k) ≤ C / (1 - r)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false :=
  ⟨dyadic_scale_band_telescoping_b04,
   dyadic_geometric_tail_bound_b04,
   hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Bridge04_DyadicScaleBandCompression

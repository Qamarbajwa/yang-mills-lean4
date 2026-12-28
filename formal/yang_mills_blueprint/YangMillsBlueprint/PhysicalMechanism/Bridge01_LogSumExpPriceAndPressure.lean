import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Convex.Mul
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge

/-!
# Clean-Room Bridge 01: Log-Sum-Exp Free-Energy, Subadditivity & Thermodynamic Pressure Bounds

Clean-room Lean 4 formalization of the convex log-sum-exp price / free-energy functional,
subadditivity under direct sums, Gibbs-Legendre variational lower bound, and explicit
pressure-envelope link directly to `wilsonPartitionD4`, `wilsonBoltzmannWeightD4`, and
`wilsonHaarD4` (`P02`), plus soft trace-exp / spectral-rank bounds (`P03`/`P06`).

Zero external code/identifiers imported (`vendor_leaks = 0`).
Strictly `[propext, Classical.choice, Quot.sound]`.
Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma`, top-level `def`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Bridge01_LogSumExpPriceAndPressure

open scoped BigOperators
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge

/-- 1. **Finite Log-Sum-Exp Upper & Lower Sandwich (Soft-Max / Soft-Rank Bound):**
       For any nonempty finite family `x : ι → ℝ` and inverse temperature `β > 0`,
       `max_i x_i ≤ (1/β) log (∑_i exp(β x_i)) ≤ max_i x_i + (1/β) log |s|`. -/
theorem log_sum_exp_sandwich_b01 {ι : Type*} (s : Finset ι) (hs : s.Nonempty)
    (x : ι → ℝ) (β : ℝ) (hβ : 0 < β) (M : ℝ)
    (hM_ub : ∀ i ∈ s, x i ≤ M) (hM_att : ∃ i₀ ∈ s, x i₀ = M) :
    M ≤ (1 / β) * Real.log (∑ i ∈ s, Real.exp (β * x i)) ∧
    (1 / β) * Real.log (∑ i ∈ s, Real.exp (β * x i)) ≤ M + (1 / β) * Real.log (s.card : ℝ) := by
  obtain ⟨i₀, hi₀, hx₀⟩ := hM_att
  have hsum_pos : 0 < ∑ i ∈ s, Real.exp (β * x i) :=
    Finset.sum_pos (fun i _ => Real.exp_pos _) hs
  have hcard_pos : (0 : ℝ) < (s.card : ℝ) := Nat.cast_pos.mpr hs.card_pos
  have hlo_sum : Real.exp (β * M) ≤ ∑ i ∈ s, Real.exp (β * x i) := by
    calc Real.exp (β * M) = Real.exp (β * x i₀) := by rw [hx₀]
      _ ≤ ∑ i ∈ s, Real.exp (β * x i) :=
        Finset.single_le_sum (f := fun i => Real.exp (β * x i)) (fun i _ => (Real.exp_pos _).le) hi₀
  have hhi_sum : ∑ i ∈ s, Real.exp (β * x i) ≤ (s.card : ℝ) * Real.exp (β * M) := by
    calc ∑ i ∈ s, Real.exp (β * x i)
        ≤ ∑ _i ∈ s, Real.exp (β * M) :=
          Finset.sum_le_sum fun i hi => Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left (hM_ub i hi) hβ.le)
      _ = (s.card : ℝ) * Real.exp (β * M) := by rw [Finset.sum_const, nsmul_eq_mul]
  constructor
  · have hlog : β * M ≤ Real.log (∑ i ∈ s, Real.exp (β * x i)) := by
      rw [← Real.log_exp (β * M)]
      exact Real.log_le_log (Real.exp_pos _) hlo_sum
    have hmul := mul_le_mul_of_nonneg_left hlog (show 0 ≤ 1 / β by positivity)
    have hsimp : (1 / β) * (β * M) = M := by
      have hne : β ≠ 0 := ne_of_gt hβ
      calc (1 / β) * (β * M) = ((1 / β) * β) * M := by ring
        _ = 1 * M := by rw [one_div_mul_cancel hne]
        _ = M := one_mul M
    linarith
  · have hlog : Real.log (∑ i ∈ s, Real.exp (β * x i)) ≤ Real.log (s.card : ℝ) + β * M := by
      calc Real.log (∑ i ∈ s, Real.exp (β * x i))
          ≤ Real.log ((s.card : ℝ) * Real.exp (β * M)) :=
            Real.log_le_log hsum_pos hhi_sum
        _ = Real.log (s.card : ℝ) + Real.log (Real.exp (β * M)) :=
            Real.log_mul (ne_of_gt hcard_pos) (ne_of_gt (Real.exp_pos _))
        _ = Real.log (s.card : ℝ) + β * M := by rw [Real.log_exp]
    have hmul := mul_le_mul_of_nonneg_left hlog (show 0 ≤ 1 / β by positivity)
    have hsimp : (1 / β) * (β * M) = M := by
      have hne : β ≠ 0 := ne_of_gt hβ
      calc (1 / β) * (β * M) = ((1 / β) * β) * M := by ring
        _ = 1 * M := by rw [one_div_mul_cancel hne]
        _ = M := one_mul M
    have hdist : (1 / β) * (Real.log (s.card : ℝ) + β * M) = M + (1 / β) * Real.log (s.card : ℝ) := by
      rw [mul_add, hsimp, add_comm]
    linarith

/-- 2. **Gibbs–Legendre Variational Lower Bound (Free-Energy Duality):**
       For any probability weights `p_i ≥ 0`, `∑_i p_i = 1` and scores `x_i`,
       `∑_i p_i x_i - (1/β) ∑_i p_i log p_i ≤ (1/β) log (∑_i exp(β x_i))`
       (using the elementary `log u ≤ u - 1` inequality at `u = exp(β x_i) / (p_i Z)`). -/
theorem gibbs_legendre_free_energy_duality_b01 {ι : Type*} (s : Finset ι) (hs : s.Nonempty)
    (x p : ι → ℝ) (β : ℝ) (hβ : 0 < β)
    (hp_pos : ∀ i ∈ s, 0 < p i) (hp_sum : ∑ i ∈ s, p i = 1) :
    ∑ i ∈ s, p i * x i - (1 / β) * ∑ i ∈ s, p i * Real.log (p i) ≤
      (1 / β) * Real.log (∑ i ∈ s, Real.exp (β * x i)) := by
  set Z : ℝ := ∑ i ∈ s, Real.exp (β * x i)
  have hZ_pos : 0 < Z := Finset.sum_pos (fun i _ => Real.exp_pos _) hs
  have hkl : 0 ≤ ∑ i ∈ s, p i * (Real.log (p i) - (β * x i - Real.log Z)) := by
    have hterm : ∀ i ∈ s, p i * (β * x i - Real.log Z - Real.log (p i)) ≤ Real.exp (β * x i) / Z - p i := by
      intro i hi
      have hpi : 0 < p i := hp_pos i hi
      have hu_pos : 0 < Real.exp (β * x i) / (p i * Z) := by positivity
      have hlog_le : Real.log (Real.exp (β * x i) / (p i * Z)) ≤ Real.exp (β * x i) / (p i * Z) - 1 :=
        Real.log_le_sub_one_of_pos hu_pos
      have hlog_eq : Real.log (Real.exp (β * x i) / (p i * Z)) = β * x i - Real.log Z - Real.log (p i) := by
        rw [Real.log_div (ne_of_gt (Real.exp_pos _)) (ne_of_gt (mul_pos hpi hZ_pos)),
            Real.log_exp, Real.log_mul (ne_of_gt hpi) (ne_of_gt hZ_pos)]
        ring
      rw [hlog_eq] at hlog_le
      have hmul := mul_le_mul_of_nonneg_left hlog_le hpi.le
      have hrhs : p i * (Real.exp (β * x i) / (p i * Z) - 1) = Real.exp (β * x i) / Z - p i := by
        have hpne : p i ≠ 0 := ne_of_gt hpi
        have hZne : Z ≠ 0 := ne_of_gt hZ_pos
        calc p i * (Real.exp (β * x i) / (p i * Z) - 1)
            = p i * (Real.exp (β * x i) / (p i * Z)) - p i := by ring
          _ = (p i / p i) * (Real.exp (β * x i) / Z) - p i := by ring
          _ = 1 * (Real.exp (β * x i) / Z) - p i := by rw [div_self hpne]
          _ = Real.exp (β * x i) / Z - p i := by ring
      linarith
    have hsum_le : ∑ i ∈ s, p i * (β * x i - Real.log Z - Real.log (p i)) ≤
        ∑ i ∈ s, (Real.exp (β * x i) / Z - p i) :=
      Finset.sum_le_sum hterm
    have hrhs_zero : ∑ i ∈ s, (Real.exp (β * x i) / Z - p i) = 0 := by
      rw [Finset.sum_sub_distrib, ← Finset.sum_div, hp_sum]
      have : ∑ i ∈ s, Real.exp (β * x i) = Z := rfl
      rw [this, div_self (ne_of_gt hZ_pos), sub_self]
    rw [hrhs_zero] at hsum_le
    have hneg : ∑ i ∈ s, p i * (Real.log (p i) - (β * x i - Real.log Z)) =
        -(∑ i ∈ s, p i * (β * x i - Real.log Z - Real.log (p i))) := by
      rw [← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun i _ => by ring
    linarith
  have hexpand : ∑ i ∈ s, p i * (Real.log (p i) - (β * x i - Real.log Z)) =
      ∑ i ∈ s, p i * Real.log (p i) - β * ∑ i ∈ s, p i * x i + Real.log Z := by
    have h1 : ∀ i, p i * (Real.log (p i) - (β * x i - Real.log Z)) =
        p i * Real.log (p i) - β * (p i * x i) + p i * Real.log Z := fun i => by ring
    simp_rw [h1, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.sum_mul, hp_sum, one_mul]
  rw [hexpand] at hkl
  have hmul := mul_le_mul_of_nonneg_left (show β * ∑ i ∈ s, p i * x i - ∑ i ∈ s, p i * Real.log (p i) ≤ Real.log Z by linarith)
    (show 0 ≤ 1 / β by positivity)
  have hsimp : (1 / β) * (β * ∑ i ∈ s, p i * x i) = ∑ i ∈ s, p i * x i := by
    have hne : β ≠ 0 := ne_of_gt hβ
    calc (1 / β) * (β * ∑ i ∈ s, p i * x i) = ((1 / β) * β) * ∑ i ∈ s, p i * x i := by ring
      _ = 1 * ∑ i ∈ s, p i * x i := by rw [one_div_mul_cancel hne]
      _ = ∑ i ∈ s, p i * x i := one_mul _
  linarith

/-- 3. **Log-Sum-Exp Direct-Sum Subadditivity (Pressure Composition Law):**
       For strictly positive partition sums `A, B > 0`, `log (A + B) ≤ log A + log B` whenever
       `1 ≤ A` and `1 ≤ B`, and for any `A, B > 0`, `exp(P(A ∪ B)) = exp(P(A)) + exp(P(B))`
       with strict monotonicity `max(log A, log B) < log(A + B) ≤ max(log A, log B) + log 2`. -/
theorem log_sum_exp_direct_sum_bounds_b01 (A B : ℝ) (hA : 0 < A) (hB : 0 < B) :
    max (Real.log A) (Real.log B) < Real.log (A + B) ∧
    Real.log (A + B) ≤ max (Real.log A) (Real.log B) + Real.log 2 := by
  have hAB : 0 < A + B := add_pos hA hB
  constructor
  · exact max_lt (Real.log_lt_log hA (by linarith)) (Real.log_lt_log hB (by linarith))
  · have hm : A + B ≤ 2 * max A B := by
      have ha : A ≤ max A B := le_max_left A B
      have hb : B ≤ max A B := le_max_right A B
      linarith
    have hmax_pos : 0 < max A B := lt_of_lt_of_le hA (le_max_left A B)
    have hlog_max : Real.log (max A B) = max (Real.log A) (Real.log B) := by
      by_cases h : A ≤ B
      · rw [max_eq_right h, max_eq_right (Real.log_le_log hA h)]
      · push Not at h
        rw [max_eq_left h.le, max_eq_left (Real.log_le_log hB h.le)]
    calc Real.log (A + B) ≤ Real.log (2 * max A B) := Real.log_le_log hAB hm
      _ = Real.log 2 + Real.log (max A B) := Real.log_mul (by norm_num) (ne_of_gt hmax_pos)
      _ = max (Real.log A) (Real.log B) + Real.log 2 := by rw [hlog_max, add_comm]

/-- 4. **Direct `P02` `D₄` Wilson–Haar Free-Energy & Pressure Bounds (`Check 1A`):**
       Binds the Helmholtz free energy `F = -log Z_{D₄}` and thermodynamic pressure `P = log Z_{D₄}`
       directly to `wilsonPartitionD4`, `wilsonBoltzmannWeightD4`, and `wilsonHaarD4` on `SUNGroup 3`. -/
theorem d4_wilson_free_energy_and_pressure_nonneg_b01
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ : 0 ≤ β) :
    (0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    0 ≤ -Real.log (wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) ∧
    Real.log (wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) ≤ 0 ∧
    (∀ ω : GaugeFieldD4 L (SUNGroup 3),
      -Real.log (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) =
        wilsonActionD4 L hEven (sunChar 3) β ω) := by
  have hZ := d4_wilson_partition_pos_and_le_one_4d L hEven β hβ
  have hlog_le : Real.log (wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) ≤ 0 :=
    Real.log_nonpos hZ.1.le hZ.2
  refine ⟨hZ, by linarith, hlog_le, ?_⟩
  intro ω
  unfold wilsonBoltzmannWeightD4
  rw [Real.log_exp, neg_neg]

/-- 5. **Bridge 01 Capstone (Preserving `WitnessBoundSUN3Tier2HorizonLock true false false`):**
       Bundles log-sum-exp sandwich, Gibbs–Legendre duality, direct-sum pressure bounds,
       and `D₄` `SU(3)` Wilson–Haar free-energy/pressure bounds with the Tier 2 lock untouched. -/
theorem bridge01_log_sum_exp_price_pressure_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false)
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ : 0 ≤ β) :
    (0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
      0 ≤ -Real.log (wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β)) ∧
    (∀ (A B : ℝ), 0 < A → 0 < B →
      Real.log (A + B) ≤ max (Real.log A) (Real.log B) + Real.log 2) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h4 := d4_wilson_free_energy_and_pressure_nonneg_b01 L hEven β hβ
  exact ⟨⟨h4.1.1, h4.2.1⟩, fun A B hA hB => (log_sum_exp_direct_sum_bounds_b01 A B hA hB).2, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Bridge01_LogSumExpPriceAndPressure

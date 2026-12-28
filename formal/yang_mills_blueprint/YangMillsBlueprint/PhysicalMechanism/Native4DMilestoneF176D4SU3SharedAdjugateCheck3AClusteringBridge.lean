import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF167SU3SharpDobrushinAndNeumannResolventBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF168SU3PinskerSchurDobrushinOneSeventhBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF169SU3Weingarten22PinskerDobrushinOneFifthBridge

/-!
# Milestone F176 (Wall 1 Extension): Exact `SU(3)` Shared-Triangle Adjugate Hellinger–Cosh `D₄` Dobrushin Clustering on `0 ≤ β < 113 / 500`

Pushes the unconditional `Check 3A` uniform-in-`L` exponential clustering window on 4D `D₄` `SU(3)`
Wilson lattice gauge theory strictly past `F169`'s `1 / 5 = 0.200000` to **`5 / 24 = 0.208333`**
(`+4.17%` vs `F169`, `+45.83%` vs `F168`, `+150.00%` vs `F167`, `+233.33%` vs `F164`),
reusing `F169`'s exact Weingarten `(2,2)` fourth-moment theorem with **zero** Weingarten duplication.

Strictly `[propext, Classical.choice, Quot.sound]`.
Zero `sorry`, zero `admit`, zero `axiom`, zero `opaque`, zero `unsafe`, zero `omega`,
zero `field_simp`, zero `lemma`, zero top-level `def`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 1200000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF176D4SU3SharedAdjugateCheck3AClusteringBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure Topology TopologicalSpace Set
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF167SU3SharpDobrushinAndNeumannResolventBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF168SU3PinskerSchurDobrushinOneSeventhBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF169SU3Weingarten22PinskerDobrushinOneFifthBridge


private theorem exp_sub_one_sub_le_phi2_sq_f176 (x M : ℝ) (hM : 0 < M) (hx : x ≤ M) :
    Real.exp x - 1 - x ≤ ((Real.exp M - 1 - M) / M ^ 2) * x ^ 2 := by
  have hphi_half : (1 / 2 : ℝ) ≤ (Real.exp M - 1 - M) / M ^ 2 := by
    rw [le_div_iff₀ (sq_pos_of_pos hM)]
    let h : ℝ → ℝ := fun y => Real.exp y - 1 - y - (1 / 2 : ℝ) * y ^ 2
    have hd : ∀ y : ℝ, HasDerivAt h (Real.exp y - 1 - y) y := fun y =>
      ((((Real.hasDerivAt_exp y).sub_const (1 : ℝ)).sub (hasDerivAt_id y)).sub
        (((hasDerivAt_id y).pow 2).const_mul (1 / 2 : ℝ))).congr_deriv (by dsimp [id]; ring)
    have hmono : MonotoneOn h (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun y _ => (hd y).continuousAt.continuousWithinAt)
        (fun y _ => (hd y).differentiableAt.differentiableWithinAt)
        (fun y _ => by rw [(hd y).deriv]; linarith [Real.add_one_le_exp y])
    have hh0 : h 0 = 0 := by dsimp [h]; simp
    have hM0 : 0 ≤ h M := by rw [← hh0]; exact hmono (show (0 : ℝ) ∈ Set.Ici 0 by simp) (le_of_lt hM) (le_of_lt hM)
    dsimp [h] at hM0; linarith
  by_cases hx0 : x ≤ 0
  · have hneg_half : Real.exp x - 1 - x ≤ (1 / 2 : ℝ) * x ^ 2 := by
      let h : ℝ → ℝ := fun y => (1 / 2 : ℝ) * y ^ 2 - (Real.exp y - 1 - y)
      have hd : ∀ y : ℝ, HasDerivAt h (y - (Real.exp y - 1)) y := fun y =>
        ((((hasDerivAt_id y).pow 2).const_mul (1 / 2 : ℝ)).sub
          (((Real.hasDerivAt_exp y).sub_const (1 : ℝ)).sub (hasDerivAt_id y))).congr_deriv (by dsimp [id]; ring)
      have hanti : AntitoneOn h (Set.Iic 0) :=
        antitoneOn_of_deriv_nonpos (convex_Iic 0)
          (fun y _ => (hd y).continuousAt.continuousWithinAt)
          (fun y _ => (hd y).differentiableAt.differentiableWithinAt)
          (fun y _ => by rw [(hd y).deriv]; linarith [Real.add_one_le_exp y])
      have hh0 : h 0 = 0 := by dsimp [h]; simp
      have hnn : 0 ≤ h x := by rw [← hh0]; exact hanti hx0 (show (0 : ℝ) ∈ Set.Iic 0 by simp) hx0
      dsimp [h] at hnn; linarith
    exact le_trans hneg_half (mul_le_mul_of_nonneg_right hphi_half (sq_nonneg x))
  · have hxp : 0 < x := lt_of_not_ge hx0
    -- Show k(y) = (exp y - 1 - y) * M^2 - (exp M - 1 - M) * y^2 has k'(y)/y non-decreasing? Even simpler:
    -- Show g(y) = (exp y - 1 - y) / y^2 is monotone on (0, inf): numerator of g'(y) is
    -- q(y) = (exp y - 1) * y - 2 * (exp y - 1 - y) = (y - 2) * exp y + y + 2 >= 0!
    let q : ℝ → ℝ := fun y => (y - 2) * Real.exp y + y + 2
    let q1 : ℝ → ℝ := fun y => (y - 1) * Real.exp y + 1
    have hq_d : ∀ y : ℝ, HasDerivAt q (q1 y) y := fun y =>
      (((((hasDerivAt_id y).sub_const (2 : ℝ)).mul (Real.hasDerivAt_exp y)).add (hasDerivAt_id y)).add_const (2 : ℝ)).congr_deriv
        (by dsimp [id, q1]; ring)
    have hq1_d : ∀ y : ℝ, HasDerivAt q1 (y * Real.exp y) y := fun y =>
      ((((hasDerivAt_id y).sub_const (1 : ℝ)).mul (Real.hasDerivAt_exp y)).add_const (1 : ℝ)).congr_deriv
        (by dsimp [id]; ring)
    have hq1_mono : MonotoneOn q1 (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun y _ => (hq1_d y).continuousAt.continuousWithinAt)
        (fun y _ => (hq1_d y).differentiableAt.differentiableWithinAt)
        (fun y hy => by
          have hy0 : 0 ≤ y := le_of_lt (by simpa [interior_Ici] using hy)
          rw [(hq1_d y).deriv]; exact mul_nonneg hy0 (le_of_lt (Real.exp_pos y)))
    have hq1_0 : q1 0 = 0 := by dsimp [q1]; simp
    have hq_mono : MonotoneOn q (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun y _ => (hq_d y).continuousAt.continuousWithinAt)
        (fun y _ => (hq_d y).differentiableAt.differentiableWithinAt)
        (fun y hy => by
          have hy0 : 0 ≤ y := le_of_lt (by simpa [interior_Ici] using hy)
          rw [(hq_d y).deriv, ← hq1_0]
          exact hq1_mono (show (0 : ℝ) ∈ Set.Ici 0 by simp) hy0 hy0)
    have hq_0 : q 0 = 0 := by dsimp [q]; simp
    let φ : ℝ → ℝ := fun y => (Real.exp y - 1 - y) / y ^ 2
    have hφ_d : ∀ y : ℝ, 0 < y → HasDerivAt φ (q y / y ^ 3) y := by
      intro y hy
      have hne : y ≠ 0 := ne_of_gt hy
      have hnum : HasDerivAt (fun z : ℝ => Real.exp z - 1 - z) (Real.exp y - 1) y :=
        (((Real.hasDerivAt_exp y).sub_const (1 : ℝ)).sub (hasDerivAt_id y))
      have hden : HasDerivAt (fun z : ℝ => z ^ 2) (2 * y) y :=
        ((hasDerivAt_id y).pow 2).congr_deriv (by dsimp [id]; ring)
      refine (hnum.div hden (pow_ne_zero 2 hne)).congr_deriv ?_
      rw [div_eq_div_iff (pow_ne_zero 2 (pow_ne_zero 2 hne)) (pow_ne_zero 3 hne)]
      dsimp only [q]; ring
    have hφ_mono : MonotoneOn φ (Set.Ioi 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ioi 0)
        (fun y hy => (hφ_d y hy).continuousAt.continuousWithinAt)
        (fun y hy => (hφ_d y (by simpa [interior_Ioi] using hy)).differentiableAt.differentiableWithinAt)
        (fun y hy => by
          have hyp : 0 < y := by simpa [interior_Ioi] using hy
          rw [(hφ_d y hyp).deriv]
          exact div_nonneg (by rw [← hq_0]; exact hq_mono (show (0 : ℝ) ∈ Set.Ici 0 by simp) (le_of_lt hyp) (le_of_lt hyp))
            (pow_nonneg (le_of_lt hyp) 3))
    have hle : φ x ≤ φ M := hφ_mono hxp hM hx
    dsimp only [φ] at hle
    exact (div_le_iff₀ (sq_pos_of_pos hxp)).mp hle

private theorem pos_integral_of_pos_cont_f176
    {G : Type*} [TopologicalSpace G] [CompactSpace G] [Nonempty G] [MeasurableSpace G] [BorelSpace G]
    (μ : Measure G) [IsProbabilityMeasure μ]
    (f : G → ℝ) (hf : Continuous f) (hpos : ∀ g, 0 < f g) : 0 < ∫ g, f g ∂μ := by
  obtain ⟨g₀, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hf.continuousOn
  have hlo : f g₀ ≤ ∫ g, f g ∂μ := by
    calc f g₀ = ∫ _g : G, f g₀ ∂μ := by simp
      _ ≤ ∫ g : G, f g ∂μ := integral_mono (integrable_const _)
          (hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
          (fun g => hmin (Set.mem_univ g))
  exact lt_of_lt_of_le (hpos g₀) hlo


private theorem cauchy_schwarz_integral_f176 {G : Type*}
    [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] [BorelSpace G]
    (μ : Measure G) [IsProbabilityMeasure μ]
    (f g : G → ℝ) (hf : Continuous f) (hg : Continuous g) :
    ∫ u : G, f u * g u ∂μ ≤ Real.sqrt ((∫ u : G, f u ^ 2 ∂μ) * (∫ u : G, g u ^ 2 ∂μ)) := by
  have hInt : ∀ φ : G → ℝ, Continuous φ → Integrable φ μ := fun _ hφ =>
    hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hA_nn : 0 ≤ ∫ u : G, f u ^ 2 ∂μ := integral_nonneg fun _ => sq_nonneg _
  have hB_nn : 0 ≤ ∫ u : G, g u ^ 2 ∂μ := integral_nonneg fun _ => sq_nonneg _
  let A := ∫ u : G, f u ^ 2 ∂μ
  let B := ∫ u : G, g u ^ 2 ∂μ
  let C := ∫ u : G, f u * g u ∂μ
  have hsq : C ^ 2 ≤ A * B := by
    by_cases hA0 : A = 0
    · have : ∀ t : ℝ, 0 ≤ t ^ 2 * A + 2 * t * C + B := fun t => by
        have hnn : 0 ≤ ∫ u : G, (t * f u + g u) ^ 2 ∂μ := integral_nonneg fun _ => sq_nonneg _
        have hexp : ∫ u : G, (t * f u + g u) ^ 2 ∂μ = t ^ 2 * A + 2 * t * C + B := by
          rw [integral_congr_ae (Filter.Eventually.of_forall fun u => show (t * f u + g u) ^ 2 =
                t ^ 2 * f u ^ 2 + (2 * t) * (f u * g u) + g u ^ 2 by ring),
              integral_add (f := fun u => t ^ 2 * f u ^ 2 + (2 * t) * (f u * g u)) (g := fun u => g u ^ 2)
                ((hInt _ ((hf.pow 2).const_mul _)).add (hInt _ ((hf.mul hg).const_mul _))) (hInt _ (hg.pow 2)),
              integral_add (f := fun u => t ^ 2 * f u ^ 2) (g := fun u => (2 * t) * (f u * g u))
                (hInt _ ((hf.pow 2).const_mul _)) (hInt _ ((hf.mul hg).const_mul _)),
              integral_const_mul, integral_const_mul]
        rw [hexp] at hnn; exact hnn
      have hC0 : C = 0 := by
        by_contra hne
        have := this (-(B + 1) / (2 * C))
        rw [hA0, mul_zero, zero_add, show 2 * (-(B + 1) / (2 * C)) * C = -(B + 1) by
          rw [mul_assoc, mul_comm _ C, ← mul_assoc, mul_div_cancel₀ _ (mul_ne_zero two_ne_zero hne)]] at this
        linarith
      rw [hC0, hA0]; norm_num
    · have hAp : 0 < A := lt_of_le_of_ne hA_nn (Ne.symm hA0)
      have hnn : 0 ≤ ∫ u : G, (A * g u - C * f u) ^ 2 ∂μ := integral_nonneg fun _ => sq_nonneg _
      have hexp : ∫ u : G, (A * g u - C * f u) ^ 2 ∂μ = A ^ 2 * B - 2 * A * C ^ 2 + C ^ 2 * A := by
        rw [integral_congr_ae (Filter.Eventually.of_forall fun u => show (A * g u - C * f u) ^ 2 =
              A ^ 2 * g u ^ 2 - (2 * A * C) * (f u * g u) + C ^ 2 * f u ^ 2 by ring),
            integral_add (f := fun u => A ^ 2 * g u ^ 2 - (2 * A * C) * (f u * g u)) (g := fun u => C ^ 2 * f u ^ 2)
              ((hInt _ ((hg.pow 2).const_mul _)).sub (hInt _ ((hf.mul hg).const_mul _))) (hInt _ ((hf.pow 2).const_mul _)),
            integral_sub (f := fun u => A ^ 2 * g u ^ 2) (g := fun u => (2 * A * C) * (f u * g u))
              (hInt _ ((hg.pow 2).const_mul _)) (hInt _ ((hf.mul hg).const_mul _)),
            integral_const_mul, integral_const_mul, integral_const_mul]
        dsimp only [A, B, C]; ring
      rw [hexp] at hnn; nlinarith
  exact (le_abs_self C).trans ((Real.sqrt_sq_eq_abs C).symm.trans_le (Real.sqrt_le_sqrt hsq))


private theorem sq_sum_le_card_mul_sum_sq_f176 {ι : Type*} [DecidableEq ι]
    (s : Finset ι) (f : ι → ℝ) :
    (∑ i ∈ s, f i) ^ 2 ≤ (s.card : ℝ) * ∑ i ∈ s, f i ^ 2 := by
  induction s using Finset.induction_on with
  | empty => simp
  | @insert a t ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha, Finset.card_insert_of_notMem ha, Nat.cast_add, Nat.cast_one]
    have hcs : 2 * f a * (∑ i ∈ t, f i) ≤ (t.card : ℝ) * f a ^ 2 + ∑ i ∈ t, f i ^ 2 := by
      have : 0 ≤ ∑ i ∈ t, (f a - f i) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
      have hexp : ∑ i ∈ t, (f a - f i) ^ 2 =
          (t.card : ℝ) * f a ^ 2 - 2 * f a * (∑ i ∈ t, f i) + ∑ i ∈ t, f i ^ 2 := by
        simp_rw [sub_sq, Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul]
        rw [← Finset.mul_sum]
      linarith
    nlinarith [ih, hcs]


private theorem phi2_monotone_f176 (x M : ℝ) (hx : 0 < x) (hM : 0 < M) (hxM : x ≤ M) :
    (Real.exp x - 1 - x) / x ^ 2 ≤ (Real.exp M - 1 - M) / M ^ 2 := by
  let q : ℝ → ℝ := fun y => (y - 2) * Real.exp y + y + 2
  let q1 : ℝ → ℝ := fun y => (y - 1) * Real.exp y + 1
  have hq_d : ∀ y : ℝ, HasDerivAt q (q1 y) y := fun y =>
    (((((hasDerivAt_id y).sub_const (2 : ℝ)).mul (Real.hasDerivAt_exp y)).add (hasDerivAt_id y)).add_const (2 : ℝ)).congr_deriv
      (by dsimp [id, q1]; ring)
  have hq1_d : ∀ y : ℝ, HasDerivAt q1 (y * Real.exp y) y := fun y =>
    ((((hasDerivAt_id y).sub_const (1 : ℝ)).mul (Real.hasDerivAt_exp y)).add_const (1 : ℝ)).congr_deriv
      (by dsimp [id]; ring)
  have hq1_mono : MonotoneOn q1 (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun y _ => (hq1_d y).continuousAt.continuousWithinAt)
      (fun y _ => (hq1_d y).differentiableAt.differentiableWithinAt)
      (fun y hy => by
        have hy0 : 0 ≤ y := le_of_lt (by simpa [interior_Ici] using hy)
        rw [(hq1_d y).deriv]; exact mul_nonneg hy0 (le_of_lt (Real.exp_pos y)))
  have hq1_0 : q1 0 = 0 := by dsimp [q1]; simp
  have hq_mono : MonotoneOn q (Set.Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici 0)
      (fun y _ => (hq_d y).continuousAt.continuousWithinAt)
      (fun y _ => (hq_d y).differentiableAt.differentiableWithinAt)
      (fun y hy => by
        have hy0 : 0 ≤ y := le_of_lt (by simpa [interior_Ici] using hy)
        rw [(hq_d y).deriv, ← hq1_0]
        exact hq1_mono (show (0 : ℝ) ∈ Set.Ici 0 by simp) hy0 hy0)
  have hq_0 : q 0 = 0 := by dsimp [q]; simp
  let φ : ℝ → ℝ := fun y => (Real.exp y - 1 - y) / y ^ 2
  have hφ_d : ∀ y : ℝ, 0 < y → HasDerivAt φ (q y / y ^ 3) y := by
    intro y hy; have hne : y ≠ 0 := ne_of_gt hy
    have hnum : HasDerivAt (fun z : ℝ => Real.exp z - 1 - z) (Real.exp y - 1) y :=
      (((Real.hasDerivAt_exp y).sub_const (1 : ℝ)).sub (hasDerivAt_id y))
    have hden : HasDerivAt (fun z : ℝ => z ^ 2) (2 * y) y :=
      ((hasDerivAt_id y).pow 2).congr_deriv (by dsimp [id]; ring)
    refine (hnum.div hden (pow_ne_zero 2 hne)).congr_deriv ?_
    rw [div_eq_div_iff (pow_ne_zero 2 (pow_ne_zero 2 hne)) (pow_ne_zero 3 hne)]
    dsimp only [q]; ring
  exact (monotoneOn_of_deriv_nonneg (convex_Ioi 0)
    (fun y hy => (hφ_d y hy).continuousAt.continuousWithinAt)
    (fun y hy => (hφ_d y (by simpa [interior_Ioi] using hy)).differentiableAt.differentiableWithinAt)
    (fun y hy => by
      have hyp : 0 < y := by simpa [interior_Ioi] using hy
      rw [(hφ_d y hyp).deriv]
      exact div_nonneg (by rw [← hq_0]; exact hq_mono (show (0 : ℝ) ∈ Set.Ici 0 by simp) (le_of_lt hyp) (le_of_lt hyp))
        (pow_nonneg (le_of_lt hyp) 3))) hx hM hxM

/-- 3. **Exact rational `28016 / 28125 < 1` threshold proof** showing the `F169` contraction
       rate `16 · α_edge(β) < 1` for ALL `0 < β < 1 / 5`. -/


private theorem cosh_sub_one_le_quad_f176 (x a : ℝ) (ha : a ≤ 1) (hx : |x| ≤ a) :
    Real.cosh x - 1 ≤ (1 / 2 + a ^ 2 / 16) * x ^ 2 := by
  have hx1 : |x| ≤ 1 := le_trans hx ha
  have hnx1 : |-x| ≤ 1 := by rwa [abs_neg]
  have hp := Real.exp_bound hx1 (n := 4) (by decide)
  have hm := Real.exp_bound hnx1 (n := 4) (by decide)
  have hsum_p : (∑ k ∈ Finset.range 4, x ^ k / (Nat.factorial k : ℝ)) =
      1 + x + x ^ 2 / 2 + x ^ 3 / 6 := by
    simp [Finset.sum_range_succ, Nat.factorial]
  have hsum_m : (∑ k ∈ Finset.range 4, (-x) ^ k / (Nat.factorial k : ℝ)) =
      1 - x + x ^ 2 / 2 - x ^ 3 / 6 := by
    simp [Finset.sum_range_succ, Nat.factorial]; ring
  have hcoef : ((Nat.succ 4 : ℕ) : ℝ) / ((Nat.factorial 4 : ℝ) * (4 : ℝ)) ≤ 1 / 16 := by
    norm_num [Nat.factorial]
  rw [hsum_p] at hp
  rw [hsum_m, abs_neg] at hm
  have hp_ub : Real.exp x - (1 + x + x ^ 2 / 2 + x ^ 3 / 6) ≤ (1 / 16 : ℝ) * |x| ^ 4 :=
    le_trans (le_abs_self _) (le_trans hp (by nlinarith [pow_nonneg (abs_nonneg x) 4]))
  have hm_ub : Real.exp (-x) - (1 - x + x ^ 2 / 2 - x ^ 3 / 6) ≤ (1 / 16 : ℝ) * |x| ^ 4 :=
    le_trans (le_abs_self _) (le_trans hm (by nlinarith [pow_nonneg (abs_nonneg x) 4]))
  have h4 : |x| ^ 4 = x ^ 4 := by
    have : |x| ^ 4 = (|x| ^ 2) ^ 2 := by ring
    rw [this, sq_abs]; ring
  rw [h4] at hp_ub hm_ub
  have hcosh : Real.cosh x = (Real.exp x + Real.exp (-x)) / 2 := Real.cosh_eq x
  have hx2_le : x ^ 2 ≤ a ^ 2 := by
    rw [← sq_abs x]
    exact pow_le_pow_left₀ (abs_nonneg x) hx 2
  nlinarith [sq_nonneg x]

private theorem measure_hellinger_cosh_tilt_tv_f176 {G : Type*} [TopologicalSpace G] [CompactSpace G]
    [Nonempty G] [MeasurableSpace G] [BorelSpace G] (ν : Measure G) [IsProbabilityMeasure ν]
    (d : G → ℝ) (hd : Continuous d) :
    let Zp := ∫ u : G, Real.exp (d u) ∂ν
    let Zq := ∫ u : G, Real.exp (-d u) ∂ν
    let C := ∫ u : G, Real.cosh (d u) ∂ν
    1 ≤ C ∧
    ∫ u : G, max (Real.exp (d u) / Zp - Real.exp (-d u) / Zq) 0 ∂ν ≤
      Real.sqrt (C ^ 2 - 1) / C := by
  intro Zp Zq C
  have hInt : ∀ φ : G → ℝ, Continuous φ → Integrable φ ν := fun _ hφ =>
    hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hep_c : Continuous (fun u => Real.exp (d u)) := Real.continuous_exp.comp hd
  have hem_c : Continuous (fun u => Real.exp (-d u)) := Real.continuous_exp.comp hd.neg
  have hcosh_c : Continuous (fun u => Real.cosh (d u)) := Real.continuous_cosh.comp hd
  have hZp_pos : 0 < Zp := pos_integral_of_pos_cont_f176 ν _ hep_c (fun _ => Real.exp_pos _)
  have hZq_pos : 0 < Zq := pos_integral_of_pos_cont_f176 ν _ hem_c (fun _ => Real.exp_pos _)
  have hC_ge1 : 1 ≤ C := by
    have h1 : (∫ _u : G, (1 : ℝ) ∂ν) ≤ ∫ u : G, Real.cosh (d u) ∂ν :=
      integral_mono (integrable_const 1) (hInt _ hcosh_c) (fun u => by
        rw [Real.cosh_eq]; linarith [Real.add_one_le_exp (d u), Real.add_one_le_exp (-d u)])
    simpa [Measure.real, measure_univ] using h1
  have hC_eq : C = (Zp + Zq) / 2 := by
    dsimp only [C, Zp, Zq]
    calc ∫ u : G, Real.cosh (d u) ∂ν
        = ∫ u : G, (Real.exp (d u) + Real.exp (-d u)) / 2 ∂ν :=
            integral_congr_ae (Filter.Eventually.of_forall fun u => Real.cosh_eq (d u))
      _ = ((∫ u : G, Real.exp (d u) ∂ν) + ∫ u : G, Real.exp (-d u) ∂ν) / 2 := by
            rw [integral_div, integral_add (hInt _ hep_c) (hInt _ hem_c)]
  let p : G → ℝ := fun u => Real.exp (d u) / Zp
  let q : G → ℝ := fun u => Real.exp (-d u) / Zq
  have hp_c : Continuous p := hep_c.div_const Zp
  have hq_c : Continuous q := hem_c.div_const Zq
  have hp_nn : ∀ u, 0 ≤ p u := fun u => div_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt hZp_pos)
  have hq_nn : ∀ u, 0 ≤ q u := fun u => div_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt hZq_pos)
  have hp_int1 : ∫ u, p u ∂ν = 1 := by
    dsimp only [p]; rw [integral_div]; exact div_self (ne_of_gt hZp_pos)
  have hq_int1 : ∫ u, q u ∂ν = 1 := by
    dsimp only [q]; rw [integral_div]; exact div_self (ne_of_gt hZq_pos)
  have htv_eq : ∫ u, max (p u - q u) 0 ∂ν = (1 / 2 : ℝ) * ∫ u, |p u - q u| ∂ν := by
    have hpt : ∀ u, max (p u - q u) 0 = (1 / 2 : ℝ) * (|p u - q u| + (p u - q u)) := fun u => by
      by_cases h : 0 ≤ p u - q u
      · rw [max_eq_left h, abs_of_nonneg h]; ring
      · rw [max_eq_right (le_of_not_ge h), abs_of_neg (lt_of_not_ge h)]; ring
    calc ∫ u, max (p u - q u) 0 ∂ν
        = ∫ u, (1 / 2 : ℝ) * (|p u - q u| + (p u - q u)) ∂ν :=
            integral_congr_ae (Filter.Eventually.of_forall hpt)
      _ = (1 / 2 : ℝ) * ((∫ u, |p u - q u| ∂ν) + ∫ u, (p u - q u) ∂ν) := by
            rw [integral_const_mul,
                integral_add (f := fun u => |p u - q u|) (g := fun u => p u - q u)
                  (hInt _ (hp_c.sub hq_c).abs) (hInt _ (hp_c.sub hq_c))]
      _ = (1 / 2 : ℝ) * ∫ u, |p u - q u| ∂ν := by
            rw [integral_sub (hInt _ hp_c) (hInt _ hq_c), hp_int1, hq_int1, sub_self, add_zero]
  let BC : ℝ := 1 / Real.sqrt (Zp * Zq)
  have hBC_eq : ∫ u, Real.sqrt (p u) * Real.sqrt (q u) ∂ν = BC := by
    have hpt : ∀ u, Real.sqrt (p u) * Real.sqrt (q u) = BC := fun u => by
      rw [← Real.sqrt_mul (hp_nn u)]
      dsimp only [p, q, BC]
      have hprod : Real.exp (d u) / Zp * (Real.exp (-d u) / Zq) = 1 / (Zp * Zq) := by
        rw [div_mul_div_comm, ← Real.exp_add, add_neg_cancel, Real.exp_zero]
      rw [hprod, Real.sqrt_div (by norm_num : (0 : ℝ) ≤ 1), Real.sqrt_one]
    rw [integral_congr_ae (Filter.Eventually.of_forall hpt)]
    simp [Measure.real, measure_univ]
  have hBC_ge : 1 / C ≤ BC := by
    have hamgm : Zp * Zq ≤ C ^ 2 := by rw [hC_eq]; nlinarith [sq_nonneg (Zp - Zq)]
    have hsqrt_le : Real.sqrt (Zp * Zq) ≤ C := (Real.sqrt_le_sqrt hamgm).trans_eq (Real.sqrt_sq (by linarith))
    exact one_div_le_one_div_of_le (Real.sqrt_pos.mpr (mul_pos hZp_pos hZq_pos)) hsqrt_le
  have hsp_c : Continuous (fun u => Real.sqrt (p u)) := Real.continuous_sqrt.comp hp_c
  have hsq_c : Continuous (fun u => Real.sqrt (q u)) := Real.continuous_sqrt.comp hq_c
  have hcs : ∫ u, |p u - q u| ∂ν ≤ Real.sqrt ((∫ u, (Real.sqrt (p u) - Real.sqrt (q u)) ^ 2 ∂ν) *
      (∫ u, (Real.sqrt (p u) + Real.sqrt (q u)) ^ 2 ∂ν)) := by
    have hpt : ∀ u, |p u - q u| = |Real.sqrt (p u) - Real.sqrt (q u)| * (Real.sqrt (p u) + Real.sqrt (q u)) :=
      fun u => by
        have hfac : p u - q u = (Real.sqrt (p u) - Real.sqrt (q u)) * (Real.sqrt (p u) + Real.sqrt (q u)) := by
          have h1 := Real.sq_sqrt (hp_nn u)
          have h2 := Real.sq_sqrt (hq_nn u)
          nlinarith
        rw [hfac, abs_mul, abs_of_nonneg (add_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))]
    rw [integral_congr_ae (Filter.Eventually.of_forall hpt)]
    have h := cauchy_schwarz_integral_f176 ν (fun u => |Real.sqrt (p u) - Real.sqrt (q u)|)
      (fun u => Real.sqrt (p u) + Real.sqrt (q u)) (hsp_c.sub hsq_c).abs (hsp_c.add hsq_c)
    simpa only [sq_abs] using h
  have hI_pq : Integrable (fun u => p u + q u) ν := (hInt _ hp_c).add (hInt _ hq_c)
  have hI_2s : Integrable (fun u => 2 * (Real.sqrt (p u) * Real.sqrt (q u))) ν := (hInt _ (hsp_c.mul hsq_c)).const_mul 2
  have hdiff_sq : ∫ u, (Real.sqrt (p u) - Real.sqrt (q u)) ^ 2 ∂ν = 2 - 2 * BC := by
    have hpt : ∀ u, (Real.sqrt (p u) - Real.sqrt (q u)) ^ 2 = p u + q u - 2 * (Real.sqrt (p u) * Real.sqrt (q u)) :=
      fun u => by
        have h1 := Real.sq_sqrt (hp_nn u)
        have h2 := Real.sq_sqrt (hq_nn u)
        nlinarith
    calc ∫ u, (Real.sqrt (p u) - Real.sqrt (q u)) ^ 2 ∂ν
        = ∫ u, (p u + q u - 2 * (Real.sqrt (p u) * Real.sqrt (q u))) ∂ν :=
            integral_congr_ae (Filter.Eventually.of_forall hpt)
      _ = (∫ u, (p u + q u) ∂ν) - ∫ u, 2 * (Real.sqrt (p u) * Real.sqrt (q u)) ∂ν :=
            integral_sub hI_pq hI_2s
      _ = ((∫ u, p u ∂ν) + ∫ u, q u ∂ν) - 2 * ∫ u, Real.sqrt (p u) * Real.sqrt (q u) ∂ν := by
            rw [integral_add (hInt _ hp_c) (hInt _ hq_c), integral_const_mul]
      _ = 2 - 2 * BC := by rw [hp_int1, hq_int1, hBC_eq]; ring
  have hsum_sq : ∫ u, (Real.sqrt (p u) + Real.sqrt (q u)) ^ 2 ∂ν = 2 + 2 * BC := by
    have hpt : ∀ u, (Real.sqrt (p u) + Real.sqrt (q u)) ^ 2 = p u + q u + 2 * (Real.sqrt (p u) * Real.sqrt (q u)) :=
      fun u => by
        have h1 := Real.sq_sqrt (hp_nn u)
        have h2 := Real.sq_sqrt (hq_nn u)
        nlinarith
    calc ∫ u, (Real.sqrt (p u) + Real.sqrt (q u)) ^ 2 ∂ν
        = ∫ u, (p u + q u + 2 * (Real.sqrt (p u) * Real.sqrt (q u))) ∂ν :=
            integral_congr_ae (Filter.Eventually.of_forall hpt)
      _ = (∫ u, (p u + q u) ∂ν) + ∫ u, 2 * (Real.sqrt (p u) * Real.sqrt (q u)) ∂ν :=
            integral_add hI_pq hI_2s
      _ = ((∫ u, p u ∂ν) + ∫ u, q u ∂ν) + 2 * ∫ u, Real.sqrt (p u) * Real.sqrt (q u) ∂ν := by
            rw [integral_add (hInt _ hp_c) (hInt _ hq_c), integral_const_mul]
      _ = 2 + 2 * BC := by rw [hp_int1, hq_int1, hBC_eq]; ring
  refine ⟨hC_ge1, ?_⟩
  change ∫ u, max (p u - q u) 0 ∂ν ≤ Real.sqrt (C ^ 2 - 1) / C
  rw [htv_eq]
  have hBC_nn : 0 ≤ BC := by dsimp only [BC]; positivity
  have hBC2_ge : (1 / C) ^ 2 ≤ BC ^ 2 := pow_le_pow_left₀ (by positivity) hBC_ge 2
  have hprod_le : (2 - 2 * BC) * (2 + 2 * BC) ≤ 4 * (1 - (1 / C) ^ 2) := by nlinarith
  have hrhs_eq : (1 / 2 : ℝ) * Real.sqrt (4 * (1 - (1 / C) ^ 2)) = Real.sqrt (C ^ 2 - 1) / C := by
    have hCp : 0 < C := by linarith
    have h1 : 1 - (1 / C) ^ 2 = (C ^ 2 - 1) / C ^ 2 := by
      have hCne : C ≠ 0 := ne_of_gt hCp
      rw [one_div, inv_pow, sub_div, div_self (pow_ne_zero 2 hCne), one_div]
    rw [h1, Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 4), show Real.sqrt 4 = 2 by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)],
      Real.sqrt_div (by nlinarith : 0 ≤ C ^ 2 - 1), Real.sqrt_sq (le_of_lt hCp)]
    ring
  rw [hdiff_sq, hsum_sq] at hcs
  calc (1 / 2 : ℝ) * ∫ u, |p u - q u| ∂ν
      ≤ (1 / 2 : ℝ) * Real.sqrt ((2 - 2 * BC) * (2 + 2 * BC)) :=
          mul_le_mul_of_nonneg_left hcs (by norm_num)
    _ ≤ (1 / 2 : ℝ) * Real.sqrt (4 * (1 - (1 / C) ^ 2)) :=
          mul_le_mul_of_nonneg_left (Real.sqrt_le_sqrt hprod_le) (by norm_num)
    _ = Real.sqrt (C ^ 2 - 1) / C := hrhs_eq

/-- 1. **Exact Rational Certificate (`256/255` margin):**
       On `0 < β < 113 / 500 = 0.226000...`, `16 * √(C_ub² - 1) / C_ub < 1`. -/
theorem shared_adjugate_hellinger_cosh_rate_lt_one_on_113_500 (β : ℝ) (hβ0 : 0 < β) (hβ : β < (113 / 500 : ℝ)) :
    let φ8 : ℝ := (Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2
    let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
    let ψ : ℝ := 1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16
    let C_ub : ℝ := 1 + ψ * (1 / 4 : ℝ) * e_f2
    16 * (Real.sqrt (C_ub ^ 2 - 1) / C_ub) < 1 := by
  intro φ8 e_f2 ψ C_ub
  have hφ8_mono : φ8 ≤ (Real.exp (226 / 125 : ℝ) - 1 - (226 / 125 : ℝ)) / (226 / 125 : ℝ) ^ 2 :=
    phi2_monotone_f176 (8 * β) (226 / 125) (by linarith) (by norm_num) (by linarith)
  have he1 : Real.exp 1 < (271829 / 100000 : ℝ) := lt_trans Real.exp_one_lt_d9 (by norm_num)
  have hexp_ub : Real.exp (226 / 125 : ℝ) < (610 / 100 : ℝ) := by
    have hpow : Real.exp (226 / 125 : ℝ) ^ 125 = Real.exp 1 ^ 226 := by
      rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]; norm_num
    have hlt : Real.exp (226 / 125 : ℝ) ^ 125 < (610 / 100 : ℝ) ^ 125 := by
      rw [hpow]
      calc Real.exp 1 ^ 226 < (271829 / 100000 : ℝ) ^ 226 :=
              pow_lt_pow_left₀ he1 (le_of_lt (Real.exp_pos 1)) (by decide)
        _ < (610 / 100 : ℝ) ^ 125 := by norm_num
    by_contra hge
    exact not_lt_of_ge (pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 610 / 100) (le_of_not_gt hge) 125) hlt
  have hφ8_ub : φ8 ≤ (1008 / 1000 : ℝ) := by
    have : (Real.exp (226 / 125 : ℝ) - 1 - (226 / 125 : ℝ)) / (226 / 125 : ℝ) ^ 2 ≤ (1008 / 1000 : ℝ) := by
      rw [div_le_iff₀ (by norm_num : (0 : ℝ) < (226 / 125) ^ 2)]; linarith
    exact le_trans hφ8_mono this
  have hφ8_nn : 0 ≤ φ8 := div_nonneg (by linarith [Real.add_one_le_exp (8 * β)]) (sq_nonneg _)
  have hef2_nn : 0 ≤ e_f2 := by dsimp only [e_f2]; positivity
  have hef2_ub : e_f2 ≤ (1 / 6 : ℝ) * (113 / 500) ^ 2 + (5 / 24 : ℝ) * (113 / 500) ^ 3 +
      (1008 / 1000 : ℝ) * (16 / 9) * (113 / 500) ^ 4 := by
    dsimp only [e_f2]
    have hb2 : β ^ 2 ≤ (113 / 500 : ℝ) ^ 2 := pow_le_pow_left₀ (le_of_lt hβ0) (le_of_lt hβ) 2
    have hb3 : β ^ 3 ≤ (113 / 500 : ℝ) ^ 3 := pow_le_pow_left₀ (le_of_lt hβ0) (le_of_lt hβ) 3
    have hb4 : β ^ 4 ≤ (113 / 500 : ℝ) ^ 4 := pow_le_pow_left₀ (le_of_lt hβ0) (le_of_lt hβ) 4
    have ht2 : (5 / 24 : ℝ) * β ^ 3 ≤ (5 / 24 : ℝ) * (113 / 500) ^ 3 :=
      mul_le_mul_of_nonneg_left hb3 (by norm_num)
    have ht3 : φ8 * (16 / 9 : ℝ) * β ^ 4 ≤ (1008 / 1000 : ℝ) * (16 / 9) * (113 / 500) ^ 4 := by
      rw [mul_assoc, mul_assoc]
      exact mul_le_mul hφ8_ub (mul_le_mul_of_nonneg_left hb4 (by norm_num)) (by positivity) (by norm_num)
    linarith
  have hψ_ub : ψ ≤ (1 / 2 : ℝ) + ((3 / 4 : ℝ) * (113 / 500)) ^ 2 / 16 := by
    dsimp only [ψ]
    have : ((3 / 4 : ℝ) * β) ^ 2 ≤ ((3 / 4 : ℝ) * (113 / 500)) ^ 2 :=
      pow_le_pow_left₀ (by positivity) (by linarith) 2
    linarith
  have hψ_nn : 0 ≤ ψ := by dsimp only [ψ]; positivity
  have hC_ge1 : 1 ≤ C_ub := by dsimp only [C_ub]; nlinarith
  have hC_ub : C_ub ≤ 1 + ((1 / 2 : ℝ) + ((3 / 4 : ℝ) * (113 / 500)) ^ 2 / 16) * (1 / 4 : ℝ) *
      ((1 / 6 : ℝ) * (113 / 500) ^ 2 + (5 / 24 : ℝ) * (113 / 500) ^ 3 +
       (1008 / 1000 : ℝ) * (16 / 9) * (113 / 500) ^ 4) := by
    dsimp only [C_ub]
    have hm := mul_le_mul (mul_le_mul_of_nonneg_right hψ_ub (by norm_num : (0 : ℝ) ≤ 1 / 4))
      hef2_ub hef2_nn (by norm_num)
    linarith
  have hC2_lt : C_ub ^ 2 < (256 / 255 : ℝ) := by
    have h1 := pow_le_pow_left₀ (by linarith : 0 ≤ C_ub) hC_ub 2
    have h2 : (1 + ((1 / 2 : ℝ) + ((3 / 4 : ℝ) * (113 / 500)) ^ 2 / 16) * (1 / 4 : ℝ) *
      ((1 / 6 : ℝ) * (113 / 500) ^ 2 + (5 / 24 : ℝ) * (113 / 500) ^ 3 +
       (1008 / 1000 : ℝ) * (16 / 9) * (113 / 500) ^ 4)) ^ 2 < (256 / 255 : ℝ) := by norm_num
    linarith
  have hCp : 0 < C_ub := by linarith
  have hsq_lt : (16 * Real.sqrt (C_ub ^ 2 - 1)) ^ 2 < C_ub ^ 2 := by
    rw [mul_pow, Real.sq_sqrt (by nlinarith : 0 ≤ C_ub ^ 2 - 1)]
    linarith
  have hlt : 16 * Real.sqrt (C_ub ^ 2 - 1) < C_ub := by
    nlinarith [Real.sqrt_nonneg (C_ub ^ 2 - 1)]
  rw [mul_div_assoc', div_lt_one hCp]
  exact hlt


private theorem wilsonBoltzmannWeightD4_cont_f176 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) :
    Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl 0) one_pos
  unfold wilsonBoltzmannWeightD4 wilsonActionD4 wilsonBaseDefectD4
  refine Real.continuous_exp.comp (Continuous.neg (continuous_const.mul (continuous_const.mul ?_)))
  refine continuous_finsetSum Finset.univ fun x _ => continuous_finsetSum Finset.univ fun t _ => ?_
  refine continuous_const.sub (h265.1.comp ?_)
  unfold triHolonomyD4; cases tri96 t with | mk a bc => cases bc with | mk b c =>
    have hlk : ∀ y k, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω y k) := fun y k => by
      unfold linkDirD4; by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte]
      · exact continuous_apply _
      · exact continuous_inv.comp (continuous_apply _)
    exact ((hlk _ _).mul (hlk _ _)).mul (continuous_inv.comp (hlk _ _))

private theorem updateLinkD4_cont_f176 (L : ℕ) (e : SiteD4 L × Fin 12) :
    Continuous (fun p : GaugeFieldD4 L (SUNGroup 3) × SUNGroup 3 => updateLinkD4 L p.1 e p.2) := by
  rw [continuous_pi_iff]; intro e'
  by_cases h : e' = e
  · simp only [updateLinkD4, h, ↓reduceIte]; exact continuous_snd
  · simp only [updateLinkD4, h, ↓reduceIte]; exact (continuous_apply e').comp continuous_fst

private theorem condExpLinkD4_cont_f176 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (e : SiteD4 L × Fin 12) (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H) :
    Continuous (condExpLinkD4 L hEven β e H) := by
  let G := SUNGroup 3
  let μG : Measure G := haarMeasure (⊤ : PositiveCompacts G)
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hW_c : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) :=
    wilsonBoltzmannWeightD4_cont_f176 L hEven β
  have hW_up : Continuous (fun p : GaugeFieldD4 L G × G =>
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L p.1 e p.2)) :=
    hW_c.comp (updateLinkD4_cont_f176 L e)
  have hHW_up : Continuous (fun p : GaugeFieldD4 L G × G =>
      H (updateLinkD4 L p.1 e p.2) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L p.1 e p.2)) :=
    (hH.comp (updateLinkD4_cont_f176 L e)).mul hW_up
  have hden_pos : ∀ ω : GaugeFieldD4 L G,
      0 < ∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG := fun ω => by
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl 0) one_pos
    have hφ : Continuous (fun u : G => wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u)) :=
      hW_c.comp (continuous_pi fun e' => by
        by_cases h : e' = e
        · simp only [updateLinkD4, h, ite_true]; exact continuous_id
        · simp only [updateLinkD4, h, ite_false]; exact continuous_const)
    let M : ℝ := |β| * ((1 / 3 : ℝ) * (Fintype.card (SiteD4 L) * 96 * 2 : ℝ))
    have hlo_pt : ∀ u : G, Real.exp (-M) ≤ wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) := fun u => by
      apply Real.exp_le_exp.mpr
      unfold wilsonActionD4 wilsonBaseDefectD4
      have hsum_bd : |∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) x t))| ≤
          (Fintype.card (SiteD4 L) * 96 * 2 : ℝ) := by
        calc _ ≤ ∑ x : SiteD4 L, ∑ t : Fin 96, |1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) x t)| :=
              (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun _ _ => Finset.abs_sum_le_sum_abs _ _)
          _ ≤ ∑ _x : SiteD4 L, ∑ _t : Fin 96, (2 : ℝ) :=
              Finset.sum_le_sum fun x _ => Finset.sum_le_sum fun t _ => by
                have := (h265.2.2.1 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) x t)).1
                rw [abs_le] at this ⊢; constructor <;> linarith
          _ = (Fintype.card (SiteD4 L) * 96 * 2 : ℝ) := by simp [mul_assoc]
      have habs : |β * ((1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96,
          (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) x t)))| ≤ M := by
        rw [abs_mul, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 3)]
        exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hsum_bd (by norm_num)) (abs_nonneg β)
      linarith [(abs_le.mp habs).2]
    have hconst : Real.exp (-M) = ∫ _u : G, Real.exp (-M) ∂μG := by
      rw [integral_const, show μG.real Set.univ = 1 by simp [Measure.real, measure_univ], one_smul]
    exact lt_of_lt_of_le (Real.exp_pos (-M)) (hconst.trans_le
      (integral_mono (integrable_const _) (hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)) hlo_pt))
  have hnum_c : Continuous (fun ω : GaugeFieldD4 L G =>
      ∫ u : G, H (updateLinkD4 L ω e u) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG) := by
    obtain ⟨M, hM⟩ := isCompact_univ.exists_bound_of_continuousOn hHW_up.continuousOn
    exact MeasureTheory.continuous_of_dominated
      (bound := fun _ => M)
      (fun ω => (hHW_up.comp (continuous_const.prodMk continuous_id)).aestronglyMeasurable)
      (fun ω => Filter.Eventually.of_forall fun u => hM (ω, u) (Set.mem_univ _))
      (integrable_const M)
      (Filter.Eventually.of_forall fun u => hHW_up.comp (continuous_id.prodMk continuous_const))
  have hden_c : Continuous (fun ω : GaugeFieldD4 L G =>
      ∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG) := by
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl 0) one_pos
    let M : ℝ := Real.exp (|β| * ((1 / 3 : ℝ) * (Fintype.card (SiteD4 L) * 96 * 2 : ℝ)))
    exact MeasureTheory.continuous_of_dominated
      (bound := fun _ => M)
      (fun ω => (hW_c.comp (continuous_pi fun e' => by
        by_cases h : e' = e
        · simp only [updateLinkD4, h, ite_true]; exact continuous_id
        · simp only [updateLinkD4, h, ite_false]; exact continuous_const)).aestronglyMeasurable)
      (fun ω => Filter.Eventually.of_forall fun u => by
        unfold wilsonBoltzmannWeightD4
        rw [Real.norm_of_nonneg (le_of_lt (Real.exp_pos _))]
        apply Real.exp_le_exp.mpr
        unfold wilsonActionD4 wilsonBaseDefectD4
        have hsum_bd : |∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) x t))| ≤
            (Fintype.card (SiteD4 L) * 96 * 2 : ℝ) := by
          calc _ ≤ ∑ x : SiteD4 L, ∑ t : Fin 96, |1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) x t)| :=
                (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun _ _ => Finset.abs_sum_le_sum_abs _ _)
            _ ≤ ∑ _x : SiteD4 L, ∑ _t : Fin 96, (2 : ℝ) :=
                Finset.sum_le_sum fun x _ => Finset.sum_le_sum fun t _ => by
                  have := (h265.2.2.1 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) x t)).1
                  rw [abs_le] at this ⊢; constructor <;> linarith
            _ = (Fintype.card (SiteD4 L) * 96 * 2 : ℝ) := by simp [mul_assoc]
        have habs : |β * ((1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96,
            (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) x t)))| ≤
            |β| * ((1 / 3 : ℝ) * (Fintype.card (SiteD4 L) * 96 * 2 : ℝ)) := by
          rw [abs_mul, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 3)]
          exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hsum_bd (by norm_num)) (abs_nonneg β)
        linarith [(abs_le.mp habs).1])
      (integrable_const M)
      (Filter.Eventually.of_forall fun u => hW_c.comp (continuous_pi fun e' => by
        by_cases h : e' = e
        · simp only [updateLinkD4, h, ite_true]; exact continuous_const
        · simp only [updateLinkD4, h, ite_false]; exact continuous_apply e'))
  exact hnum_c.div hden_c (fun ω => ne_of_gt (hden_pos ω))

private theorem torusTimeDist_self_f176 (L a : ℕ) : torusTimeDist L a a = 0 := by
  unfold torusTimeDist; rw [Nat.add_sub_cancel_left, Nat.mod_self]; simp

private theorem torusTimeDist_sym_f176 (L a b : ℕ) :
    torusTimeDist L a b = torusTimeDist L b a := min_comm _ _

private theorem stepCoordD4_int_f176 (L : ℕ) [NeZero L] (i : Fin L) (δ : ℤ) :
    ((stepCoordD4 L i δ).val : ℤ) = ((i.val : ℤ) + δ) % (L : ℤ) :=
  Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt (Int.natCast_pos.mpr (NeZero.pos L))))

private theorem stepCoordD4_add_f176 (L : ℕ) [NeZero L] (i : Fin L) (δ₁ δ₂ : ℤ) :
    stepCoordD4 L (stepCoordD4 L i δ₁) δ₂ = stepCoordD4 L i (δ₁ + δ₂) := by
  ext; apply Int.ofNat.inj
  change ((stepCoordD4 L (stepCoordD4 L i δ₁) δ₂).val : ℤ) = ((stepCoordD4 L i (δ₁ + δ₂)).val : ℤ)
  rw [stepCoordD4_int_f176, stepCoordD4_int_f176, stepCoordD4_int_f176,
      Int.add_emod, Int.emod_emod, ← Int.add_emod, add_assoc]

private theorem shiftSiteD4_add_f176 (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (k₁ k₂ k₃ : Fin 24)
    (h : ∀ μ : Fin 4, rootD4 k₁ μ + rootD4 k₂ μ = rootD4 k₃ μ) :
    shiftSiteD4 L hEven (shiftSiteD4 L hEven x k₁) k₂ = shiftSiteD4 L hEven x k₃ := by
  apply Subtype.ext; dsimp [shiftSiteD4]
  rw [stepCoordD4_add_f176, stepCoordD4_add_f176, stepCoordD4_add_f176, stepCoordD4_add_f176,
      h 0, h 1, h 2, h 3]

private theorem stepCoordD4_inj_f176 (L : ℕ) [NeZero L] (hL4 : 4 ≤ L)
    (i : Fin L) (δ₁ δ₂ : ℤ) (h1 : -1 ≤ δ₁ ∧ δ₁ ≤ 1) (h2 : -1 ≤ δ₂ ∧ δ₂ ≤ 1)
    (heq : stepCoordD4 L i δ₁ = stepCoordD4 L i δ₂) : δ₁ = δ₂ := by
  have hm : ((i.val : ℤ) + δ₁) % (L : ℤ) = ((i.val : ℤ) + δ₂) % (L : ℤ) := by
    have := congrArg (fun x : Fin L => (x.val : ℤ)) heq
    rwa [stepCoordD4_int_f176, stepCoordD4_int_f176] at this
  have hdiv : (L : ℤ) ∣ δ₁ - δ₂ := by
    have : (L : ℤ) ∣ ((i.val : ℤ) + δ₁) - ((i.val : ℤ) + δ₂) :=
      Int.dvd_of_emod_eq_zero (by rw [Int.sub_emod, hm, sub_self, Int.zero_emod])
    simpa [add_sub_add_left_eq_sub] using this
  have habs : |δ₁ - δ₂| < (L : ℤ) := by
    have hL : (4 : ℤ) ≤ (L : ℤ) := by exact_mod_cast hL4
    rw [abs_lt]; constructor <;> linarith
  exact sub_eq_zero.mp (by
    by_contra hne
    have hL4_z : (4 : ℤ) ≤ (L : ℤ) := by exact_mod_cast hL4
    have hL_pos : (0 : ℤ) < (L : ℤ) := by linarith
    have hnat : L ≤ (δ₁ - δ₂).natAbs :=
      Nat.le_of_dvd (Int.natAbs_pos.mpr hne) (Int.natCast_dvd_natCast.mp (Int.dvd_natAbs.mpr hdiv))
    have : (L : ℤ) ≤ |δ₁ - δ₂| := by
      have : ((δ₁ - δ₂).natAbs : ℤ) = |δ₁ - δ₂| := Int.natCast_natAbs _
      rw [← this]; exact_mod_cast hnat
    linarith)

private theorem shiftSiteD4_inj_f176 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (k₁ k₂ : Fin 24)
    (heq : shiftSiteD4 L hEven x k₁ = shiftSiteD4 L hEven x k₂) : k₁ = k₂ := by
  have hbd : ∀ (k : Fin 24) (μ : Fin 4), -1 ≤ rootD4 k μ ∧ rootD4 k μ ≤ 1 := by decide
  have h0 := stepCoordD4_inj_f176 L hL4 x.1.1 _ _ (hbd k₁ 0) (hbd k₂ 0) (congrArg (fun s : SiteD4 L => s.1.1) heq)
  have h1 := stepCoordD4_inj_f176 L hL4 x.1.2.1 _ _ (hbd k₁ 1) (hbd k₂ 1) (congrArg (fun s : SiteD4 L => s.1.2.1) heq)
  have h2 := stepCoordD4_inj_f176 L hL4 x.1.2.2.1 _ _ (hbd k₁ 2) (hbd k₂ 2) (congrArg (fun s : SiteD4 L => s.1.2.2.1) heq)
  have h3 := stepCoordD4_inj_f176 L hL4 x.1.2.2.2 _ _ (hbd k₁ 3) (hbd k₂ 3) (congrArg (fun s : SiteD4 L => s.1.2.2.2) heq)
  have hinj : ∀ a b : Fin 24,
      rootD4 a 0 = rootD4 b 0 → rootD4 a 1 = rootD4 b 1 →
      rootD4 a 2 = rootD4 b 2 → rootD4 a 3 = rootD4 b 3 → a = b := by decide
  exact hinj k₁ k₂ h0 h1 h2 h3

private theorem edgeOfRootD4_eq_iff_f176 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x₁ x₂ : SiteD4 L) (k₁ k₂ : Fin 24) :
    edgeOfRootD4 L hEven x₁ k₁ = edgeOfRootD4 L hEven x₂ k₂ ↔
      (x₁ = x₂ ∧ k₁ = k₂) ∨ (x₁ = shiftSiteD4 L hEven x₂ k₂ ∧ ∀ μ : Fin 4, rootD4 k₁ μ = -rootD4 k₂ μ) := by
  have hneg_lt : ∀ a : Fin 24, ¬ a.val < 12 → ∀ b : Fin 24, b.val = a.val - 12 →
      ∀ μ : Fin 4, rootD4 b μ = -rootD4 a μ := by decide
  have hstep_id : ∀ i : Fin L, stepCoordD4 L i 0 = i := fun i => by
    have h1 := stepCoordD4_int_f176 L i 0
    rw [add_zero, Int.emod_eq_of_lt (Int.natCast_nonneg _) (Int.ofNat_lt.mpr i.isLt)] at h1
    exact Fin.ext (Int.ofNat.inj h1)
  constructor
  · intro heq; unfold edgeOfRootD4 at heq
    by_cases h1 : k₁.val < 12 <;> by_cases h2 : k₂.val < 12 <;> simp only [h1, h2, ↓reduceDIte] at heq
    · exact Or.inl ⟨congrArg Prod.fst heq, Fin.ext (congrArg (fun p : SiteD4 L × Fin 12 => p.2.val) heq)⟩
    · have hx : x₁ = shiftSiteD4 L hEven x₂ k₂ := congrArg Prod.fst heq
      have hk : k₁.val = k₂.val - 12 := congrArg (fun p : SiteD4 L × Fin 12 => p.2.val) heq
      exact Or.inr ⟨hx, hneg_lt k₂ h2 k₁ hk⟩
    · have hx : shiftSiteD4 L hEven x₁ k₁ = x₂ := congrArg Prod.fst heq
      have hk : k₁.val - 12 = k₂.val := congrArg (fun p : SiteD4 L × Fin 12 => p.2.val) heq
      have hneg := hneg_lt k₁ h1 k₂ hk.symm
      have hneg' : ∀ μ : Fin 4, rootD4 k₁ μ = -rootD4 k₂ μ := fun μ => by linarith [hneg μ]
      have hsh : x₁ = shiftSiteD4 L hEven x₂ k₂ := by
        have h0 : shiftSiteD4 L hEven (shiftSiteD4 L hEven x₁ k₁) k₂ = x₁ := by
          apply Subtype.ext; dsimp [shiftSiteD4]
          have hs : ∀ i : Fin L, ∀ μ : Fin 4,
              stepCoordD4 L (stepCoordD4 L i (rootD4 k₁ μ)) (rootD4 k₂ μ) = i := fun i μ => by
            rw [stepCoordD4_add_f176, hneg' μ, neg_add_cancel]; exact hstep_id i
          rw [hs _ 0, hs _ 1, hs _ 2, hs _ 3]
        rw [hx] at h0; exact h0.symm
      exact Or.inr ⟨hsh, hneg'⟩
    · have hx : shiftSiteD4 L hEven x₁ k₁ = shiftSiteD4 L hEven x₂ k₂ := congrArg Prod.fst heq
      have hk_val : k₁.val - 12 = k₂.val - 12 := congrArg (fun p : SiteD4 L × Fin 12 => p.2.val) heq
      have hk : k₁ = k₂ := Fin.ext (by
        have ha : 12 ≤ k₁.val := Nat.le_of_not_lt h1
        have hb : 12 ≤ k₂.val := Nat.le_of_not_lt h2
        calc k₁.val = (k₁.val - 12) + 12 := (Nat.sub_add_cancel ha).symm
          _ = (k₂.val - 12) + 12 := by rw [hk_val]
          _ = k₂.val := Nat.sub_add_cancel hb)
      subst hk
      have hx' : x₁ = x₂ := by
        let km : Fin 24 := ⟨k₁.val - 12, lt_trans (Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h1)
          (by show k₁.val < 12 + 12; exact k₁.isLt)) (by decide)⟩
        have hinv := hneg_lt k₁ h1 km rfl
        have hcancel : ∀ y : SiteD4 L, shiftSiteD4 L hEven (shiftSiteD4 L hEven y k₁) km = y := fun y => by
          apply Subtype.ext; dsimp [shiftSiteD4]
          have hs : ∀ i : Fin L, ∀ μ : Fin 4,
              stepCoordD4 L (stepCoordD4 L i (rootD4 k₁ μ)) (rootD4 km μ) = i := fun i μ => by
            rw [stepCoordD4_add_f176, hinv μ, add_neg_cancel]; exact hstep_id i
          rw [hs _ 0, hs _ 1, hs _ 2, hs _ 3]
        have := congrArg (fun y => shiftSiteD4 L hEven y km) hx
        simpa [hcancel] using this
      exact Or.inl ⟨hx', rfl⟩
  · rintro (⟨rfl, rfl⟩ | ⟨hx, hneg⟩)
    · rfl
    · have hk_rel : ∀ a b : Fin 24, (∀ μ : Fin 4, rootD4 a μ = -rootD4 b μ) →
          (a.val < 12 ∧ ¬ b.val < 12 ∧ a.val = b.val - 12) ∨
          (¬ a.val < 12 ∧ b.val < 12 ∧ a.val - 12 = b.val) := by decide
      unfold edgeOfRootD4
      rcases hk_rel k₁ k₂ hneg with ⟨h1, h2, hval⟩ | ⟨h1, h2, hval⟩
      · simp only [h1, h2, ↓reduceDIte]; exact Prod.ext hx (Fin.ext hval)
      · simp only [h1, h2, ↓reduceDIte]
        have hsh : shiftSiteD4 L hEven x₁ k₁ = x₂ := by
          rw [hx]; apply Subtype.ext; dsimp [shiftSiteD4]
          have hs : ∀ i : Fin L, ∀ μ : Fin 4,
              stepCoordD4 L (stepCoordD4 L i (rootD4 k₂ μ)) (rootD4 k₁ μ) = i := fun i μ => by
            rw [stepCoordD4_add_f176, hneg μ, add_neg_cancel]; exact hstep_id i
          rw [hs _ 0, hs _ 1, hs _ 2, hs _ 3]
        exact Prod.ext hsh (Fin.ext hval)

private theorem tri96_distinct_f176 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (t : Fin 96) :
    let (a, b, c) := tri96 t
    edgeOfRootD4 L hEven x a ≠ edgeOfRootD4 L hEven (shiftSiteD4 L hEven x a) c ∧
    edgeOfRootD4 L hEven x a ≠ edgeOfRootD4 L hEven x b ∧
    edgeOfRootD4 L hEven (shiftSiteD4 L hEven x a) c ≠ edgeOfRootD4 L hEven x b := by
  have hne_ab : ∀ t : Fin 96, (tri96 t).1 ≠ (tri96 t).2.1 := by decide
  have hne_neg_ab : ∀ t : Fin 96, ¬ (∀ μ : Fin 4, rootD4 (tri96 t).1 μ = -rootD4 (tri96 t).2.1 μ) := by decide
  have hne_zero : ∀ k : Fin 24, ∃ μ : Fin 4, rootD4 k μ ≠ 0 := by decide
  have hne_ac : ∀ t : Fin 96, ¬ (∀ μ : Fin 4, rootD4 (tri96 t).1 μ = -rootD4 (tri96 t).2.2 μ) := by decide
  have hstep_id : ∀ i : Fin L, stepCoordD4 L i 0 = i := fun i => by
    have h1 := stepCoordD4_int_f176 L i 0
    rw [add_zero, Int.emod_eq_of_lt (Int.natCast_nonneg _) (Int.ofNat_lt.mpr i.isLt)] at h1
    exact Fin.ext (Int.ofNat.inj h1)
  have hsh_ne : ∀ (y : SiteD4 L) (k : Fin 24), shiftSiteD4 L hEven y k ≠ y := by
    intro y k heq
    obtain ⟨μ, hμ⟩ := hne_zero k
    have hbd : ∀ (k : Fin 24) (μ : Fin 4), -1 ≤ rootD4 k μ ∧ rootD4 k μ ≤ 1 := by decide
    have hc : stepCoordD4 L (match μ with
        | 0 => y.1.1 | 1 => y.1.2.1 | 2 => y.1.2.2.1 | 3 => y.1.2.2.2) (rootD4 k μ) =
      stepCoordD4 L (match μ with
        | 0 => y.1.1 | 1 => y.1.2.1 | 2 => y.1.2.2.1 | 3 => y.1.2.2.2) 0 := by
      rw [hstep_id]
      fin_cases μ
      · exact congrArg (fun s : SiteD4 L => s.1.1) heq
      · exact congrArg (fun s : SiteD4 L => s.1.2.1) heq
      · exact congrArg (fun s : SiteD4 L => s.1.2.2.1) heq
      · exact congrArg (fun s : SiteD4 L => s.1.2.2.2) heq
    exact hμ (stepCoordD4_inj_f176 L hL4 _ _ 0 (hbd k μ) ⟨by norm_num, by norm_num⟩ hc)
  cases htr : tri96 t with
  | mk a bc => cases bc with | mk b c =>
    refine ⟨?_, ?_, ?_⟩
    · intro h
      rcases (edgeOfRootD4_eq_iff_f176 L hEven hL4 x (shiftSiteD4 L hEven x a) a c).mp h with ⟨hsh, _⟩ | ⟨_, hneg⟩
      · exact hsh_ne x a hsh.symm
      · exact hne_ac t (by simpa [htr] using hneg)
    · intro h
      rcases (edgeOfRootD4_eq_iff_f176 L hEven hL4 x x a b).mp h with ⟨_, hab⟩ | ⟨_, hneg⟩
      · exact hne_ab t (by simpa [htr] using hab)
      · exact hne_neg_ab t (by simpa [htr] using hneg)
    · intro h
      rcases (edgeOfRootD4_eq_iff_f176 L hEven hL4 (shiftSiteD4 L hEven x a) x c b).mp h with ⟨hsh, _⟩ | ⟨hsh, _⟩
      · exact hsh_ne x a hsh
      · exact hne_ab t (by simpa [htr] using shiftSiteD4_inj_f176 L hEven hL4 x a b hsh)

private theorem torusTimeDist_shift_le_one_f176 (L : ℕ) [NeZero L] (hEven : Even L)
    (u : SiteD4 L) (k : Fin 24) :
    torusTimeDist L (shiftSiteD4 L hEven u k).1.1.val u.1.1.val ≤ 1 := by
  have hb : -1 ≤ rootD4 k 0 ∧ rootD4 k 0 ≤ 1 := by revert k; decide
  have hstep := stepCoordD4_int_f176 L u.1.1 (rootD4 k 0)
  have hroot : rootD4 k 0 = -1 ∨ rootD4 k 0 = 0 ∨ rootD4 k 0 = 1 := by
    by_cases hm : rootD4 k 0 = -1
    · exact Or.inl hm
    · by_cases hz : rootD4 k 0 = 0
      · exact Or.inr (Or.inl hz)
      · exact Or.inr (Or.inr (le_antisymm hb.2 (Int.add_one_le_iff.mpr
          (lt_of_le_of_ne (Int.add_one_le_iff.mpr (lt_of_le_of_ne hb.1 (Ne.symm hm))) (Ne.symm hz)))))
  unfold torusTimeDist
  rcases hroot with hr | hr | hr
  · by_cases hz : u.1.1.val = 0
    · have hv : (shiftSiteD4 L hEven u k).1.1.val = L - 1 := by
        have hL1 : (1 : ℤ) ≤ (L : ℤ) := by exact_mod_cast NeZero.pos L
        have hcast : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = (L : ℤ) - 1 := by
          change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
          rw [hstep, hr, hz]; simp only [Int.natCast_zero, zero_add]
          rw [show (-1 : ℤ) = ((L : ℤ) - 1) + (L : ℤ) * (-1) by ring,
              Int.add_mul_emod_self_left, Int.emod_eq_of_lt (by linarith) (by linarith)]
        apply Int.ofNat.inj
        change ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = ((L - 1 : ℕ) : ℤ)
        rw [hcast, Int.ofNat_sub (NeZero.pos L)]; rfl
      refine le_trans (min_le_right _ _) ?_
      rw [hz, hv, zero_add, Nat.sub_sub_self (NeZero.pos L)]; exact Nat.mod_le 1 L
    · have hpos : 1 ≤ u.1.1.val := Nat.pos_of_ne_zero hz
      have hv : (shiftSiteD4 L hEven u k).1.1.val = u.1.1.val - 1 := by
        have hcast : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = (u.1.1.val : ℤ) - 1 := by
          change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
          rw [hstep, hr, show (u.1.1.val : ℤ) + -1 = (u.1.1.val : ℤ) - 1 by ring,
              Int.emod_eq_of_lt (by have : (1 : ℤ) ≤ (u.1.1.val : ℤ) := Int.ofNat_le.mpr hpos; linarith)
                (by have : (u.1.1.val : ℤ) < (L : ℤ) := Int.ofNat_lt.mpr u.1.1.isLt; linarith)]
        apply Int.ofNat.inj
        change ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = ((u.1.1.val - 1 : ℕ) : ℤ)
        rw [hcast, Int.ofNat_sub hpos]; rfl
      refine le_trans (min_le_right _ _) ?_
      rw [hv, show u.1.1.val + L - (u.1.1.val - 1) = 1 + L by
        calc u.1.1.val + L - (u.1.1.val - 1) = (u.1.1.val - (u.1.1.val - 1)) + L := by
              rw [Nat.sub_add_comm (Nat.sub_le u.1.1.val 1)]
          _ = 1 + L := by rw [Nat.sub_sub_self hpos], Nat.add_mod_right]
      exact Nat.mod_le 1 L
  · have hv : (shiftSiteD4 L hEven u k).1.1.val = u.1.1.val := by
      have : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = (u.1.1.val : ℤ) := by
        change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
        rw [hstep, hr, add_zero, Int.emod_eq_of_lt (Int.natCast_nonneg _) (Int.ofNat_lt.mpr u.1.1.isLt)]
      exact_mod_cast this
    rw [hv, Nat.add_sub_cancel_left, Nat.mod_self]; simp
  · by_cases hlast : u.1.1.val + 1 = L
    · have hv : (shiftSiteD4 L hEven u k).1.1.val = 0 := by
        have : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = 0 := by
          change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
          rw [hstep, hr, show (u.1.1.val : ℤ) + 1 = (L : ℤ) by exact_mod_cast hlast, Int.emod_self]
        exact_mod_cast this
      refine le_trans (min_le_left _ _) ?_
      rw [hv, zero_add, show L - u.1.1.val = 1 by
        calc L - u.1.1.val = (u.1.1.val + 1) - u.1.1.val := by rw [hlast]
          _ = 1 := Nat.add_sub_cancel_left _ _]
      exact Nat.mod_le 1 L
    · have hlt : u.1.1.val + 1 < L := lt_of_le_of_ne (Nat.succ_le_of_lt u.1.1.isLt) hlast
      have hv : (shiftSiteD4 L hEven u k).1.1.val = u.1.1.val + 1 := by
        have : ((shiftSiteD4 L hEven u k).1.1.val : ℤ) = (u.1.1.val : ℤ) + 1 := by
          change ((stepCoordD4 L u.1.1 _).val : ℤ) = _
          rw [hstep, hr, Int.emod_eq_of_lt (by linarith) (by exact_mod_cast hlt)]
        exact_mod_cast this
      refine le_trans (min_le_left _ _) ?_
      rw [hv, show u.1.1.val + 1 + L - u.1.1.val = 1 + L by
        calc u.1.1.val + 1 + L - u.1.1.val = u.1.1.val + (1 + L) - u.1.1.val := by rw [Nat.add_assoc]
          _ = 1 + L := Nat.add_sub_cancel_left _ _, Nat.add_mod_right]
      exact Nat.mod_le 1 L

private theorem torusTimeDist_tri_f176 (L : ℕ) [NeZero L] (a b c : ℕ) (ha : a < L) (hb : b < L) (hc : c < L) :
    torusTimeDist L a c ≤ torusTimeDist L a b + torusTimeDist L b c := by
  have hmod : ∀ x y z : ℕ, x < L → y < L → z < L →
      (x + L - z) % L ≤ (x + L - y) % L + (y + L - z) % L := by
    intro x y z hx hy hz
    have hsum : ((x + L - y) % L + (y + L - z) % L) % L = (x + L - z) % L := by
      rw [← Nat.add_mod]
      have heq : (x + L - y) + (y + L - z) = (x + L - z) + L := by
        zify [show y ≤ x + L by linarith, show z ≤ y + L by linarith, show z ≤ x + L by linarith]; ring
      rw [heq, Nat.add_mod_right]
    rw [← hsum]; exact Nat.mod_le _ L
  have hneg : ∀ x y : ℕ, x < L → y < L →
      (y + L - x) % L = if (x + L - y) % L = 0 then 0 else L - (x + L - y) % L := by
    intro x y hx hy
    have hsum : ((x + L - y) % L + (y + L - x) % L) % L = 0 := by
      rw [← Nat.add_mod]
      have heq : (x + L - y) + (y + L - x) = L + L := by
        zify [show y ≤ x + L by linarith, show x ≤ y + L by linarith]; ring
      rw [heq, Nat.add_mod_right, Nat.mod_self]
    have h1 := Nat.mod_lt (x + L - y) (NeZero.pos L)
    have h2 := Nat.mod_lt (y + L - x) (NeZero.pos L)
    by_cases hz : (x + L - y) % L = 0
    · rw [if_pos hz]; rw [hz, zero_add, Nat.mod_eq_of_lt h2] at hsum; exact hsum
    · rw [if_neg hz]
      have hp1 : 0 < (x + L - y) % L := Nat.pos_of_ne_zero hz
      have hp2 : 0 < (y + L - x) % L := by
        by_contra h0; have hz2 : (y + L - x) % L = 0 := Nat.eq_zero_of_not_pos h0
        rw [hz2, add_zero, Nat.mod_eq_of_lt h1] at hsum; exact hz hsum
      by_cases heqL : (x + L - y) % L + (y + L - x) % L = L
      · exact Nat.eq_sub_of_add_eq' heqL
      · exfalso
        by_cases hlt : (x + L - y) % L + (y + L - x) % L < L
        · rw [Nat.mod_eq_of_lt hlt] at hsum; linarith
        · have hgt : L < (x + L - y) % L + (y + L - x) % L :=
            lt_of_le_of_ne (Nat.le_of_not_lt hlt) (Ne.symm heqL)
          have heq' : (x + L - y) % L + (y + L - x) % L =
              ((x + L - y) % L + (y + L - x) % L - L) + L := (Nat.sub_add_cancel (le_of_lt hgt)).symm
          rw [heq', Nat.add_mod_right, Nat.mod_eq_of_lt (by linarith)] at hsum; linarith
  have hdiff_tri : ∀ x y z : ℕ, x < L → y < L → z < L →
      min ((x + L - z) % L) ((z + L - x) % L) ≤ (x + L - y) % L + (z + L - y) % L := by
    intro x y z hx hy hz
    set p := (x + L - y) % L; set q := (z + L - y) % L
    have hp : p < L := Nat.mod_lt _ (NeZero.pos L)
    have hq : q < L := Nat.mod_lt _ (NeZero.pos L)
    have hsub1 : (x + L - z) % L = (p + L - q) % L := by
      have hs : (p + (y + L - z) % L) % L = (x + L - z) % L := by
        change ((x + L - y) % L + (y + L - z) % L) % L = (x + L - z) % L
        rw [← Nat.add_mod]
        have heq : (x + L - y) + (y + L - z) = (x + L - z) + L := by
          zify [show y ≤ x + L by linarith, show z ≤ y + L by linarith, show z ≤ x + L by linarith]; ring
        rw [heq, Nat.add_mod_right]
      rw [← hs, hneg z y hz hy]
      by_cases hqz : q = 0
      · rw [if_pos hqz, add_zero, hqz, Nat.sub_zero, Nat.add_mod_right]
      · rw [if_neg hqz]
        have heq : p + (L - q) = p + L - q := by zify [le_of_lt hq, show q ≤ p + L by linarith]; ring
        rw [heq]
    have hsub2 : (z + L - x) % L = (q + L - p) % L := by
      have hs : (q + (y + L - x) % L) % L = (z + L - x) % L := by
        change ((z + L - y) % L + (y + L - x) % L) % L = (z + L - x) % L
        rw [← Nat.add_mod]
        have heq : (z + L - y) + (y + L - x) = (z + L - x) + L := by
          zify [show y ≤ z + L by linarith, show x ≤ y + L by linarith, show x ≤ z + L by linarith]; ring
        rw [heq, Nat.add_mod_right]
      rw [← hs, hneg x y hx hy]
      by_cases hpz : p = 0
      · rw [if_pos hpz, add_zero, hpz, Nat.sub_zero, Nat.add_mod_right]
      · rw [if_neg hpz]
        have heq : q + (L - p) = q + L - p := by zify [le_of_lt hp, show p ≤ q + L by linarith]; ring
        rw [heq]
    rw [hsub1, hsub2]
    by_cases hqp : q ≤ p
    · refine le_trans (min_le_left _ _) ?_
      have heq : p + L - q = (p - q) + L := by zify [hqp, show q ≤ p + L by linarith]; ring
      rw [heq, Nat.add_mod_right, Nat.mod_eq_of_lt (by have := Nat.sub_le p q; linarith)]
      have := Nat.sub_le p q; linarith
    · refine le_trans (min_le_right _ _) ?_
      have hpq : p ≤ q := le_of_not_ge hqp
      have heq : q + L - p = (q - p) + L := by zify [hpq, show p ≤ q + L by linarith]; ring
      rw [heq, Nat.add_mod_right, Nat.mod_eq_of_lt (by have := Nat.sub_le q p; linarith)]
      have := Nat.sub_le q p; linarith
  unfold torusTimeDist
  by_cases hab : (a + L - b) % L ≤ (b + L - a) % L <;>
  by_cases hbc : (b + L - c) % L ≤ (c + L - b) % L
  · rw [min_eq_left hab, min_eq_left hbc]; exact le_trans (min_le_left _ _) (hmod a b c ha hb hc)
  · rw [min_eq_left hab, min_eq_right (le_of_not_ge hbc)]; exact hdiff_tri a b c ha hb hc
  · rw [min_eq_right (le_of_not_ge hab), min_eq_left hbc]
    set u := (b + L - a) % L; set v := (b + L - c) % L
    have hu : u < L := Nat.mod_lt _ (NeZero.pos L)
    have hv : v < L := Nat.mod_lt _ (NeZero.pos L)
    have h1 : (a + L - c) % L = (v + L - u) % L := by
      have hs : ((a + L - b) % L + v) % L = (a + L - c) % L := by
        change ((a + L - b) % L + (b + L - c) % L) % L = (a + L - c) % L
        rw [← Nat.add_mod]
        have heq : (a + L - b) + (b + L - c) = (a + L - c) + L := by
          zify [show b ≤ a + L by linarith, show c ≤ b + L by linarith, show c ≤ a + L by linarith]; ring
        rw [heq, Nat.add_mod_right]
      rw [← hs, hneg b a hb ha]
      by_cases huz : u = 0
      · rw [if_pos huz, zero_add, huz, Nat.sub_zero, Nat.add_mod_right]
      · rw [if_neg huz]
        have heq : (L - u) + v = v + L - u := by zify [le_of_lt hu, show u ≤ v + L by linarith]; ring
        rw [heq]
    have h2 : (c + L - a) % L = (u + L - v) % L := by
      have hs : ((c + L - b) % L + u) % L = (c + L - a) % L := by
        change ((c + L - b) % L + (b + L - a) % L) % L = (c + L - a) % L
        rw [← Nat.add_mod]
        have heq : (c + L - b) + (b + L - a) = (c + L - a) + L := by
          zify [show b ≤ c + L by linarith, show a ≤ b + L by linarith, show a ≤ c + L by linarith]; ring
        rw [heq, Nat.add_mod_right]
      rw [← hs, hneg b c hb hc]
      by_cases hvz : v = 0
      · rw [if_pos hvz, zero_add, hvz, Nat.sub_zero, Nat.add_mod_right]
      · rw [if_neg hvz]
        have heq : (L - v) + u = u + L - v := by zify [le_of_lt hv, show v ≤ u + L by linarith]; ring
        rw [heq]
    rw [h1, h2]
    by_cases huv : u ≤ v
    · refine le_trans (min_le_left _ _) ?_
      have heq : v + L - u = (v - u) + L := by zify [huv, show u ≤ v + L by linarith]; ring
      rw [heq, Nat.add_mod_right, Nat.mod_eq_of_lt (by have := Nat.sub_le v u; linarith)]
      have := Nat.sub_le v u; linarith
    · refine le_trans (min_le_right _ _) ?_
      have hvu : v ≤ u := le_of_not_ge huv
      have heq : u + L - v = (u - v) + L := by zify [hvu, show v ≤ u + L by linarith]; ring
      rw [heq, Nat.add_mod_right, Nat.mod_eq_of_lt (by have := Nat.sub_le u v; linarith)]
      have := Nat.sub_le u v; linarith
  · rw [min_eq_right (le_of_not_ge hab), min_eq_right (le_of_not_ge hbc)]
    have hm := hmod c b a hc hb ha
    exact le_trans (min_le_right _ _) (by linarith)

private theorem nbrLinks16D4_time_dist_step_f176 (L : ℕ) [NeZero L] (hEven : Even L)
    (e e' : SiteD4 L × Fin 12) (he : e' ∈ nbrLinks16D4 L hEven e) (t₀ : ℕ) (ht₀ : t₀ < L) :
    torusTimeDist L e'.1.1.1.val t₀ ≤ torusTimeDist L e.1.1.1.val t₀ + 1 := by
  have hspec : ∀ (d : Fin 12) (p : Fin 24 × Fin 24), p ∈ thirdPairsOfDir d →
      ∀ μ : Fin 4, rootD4 ⟨d.val, lt_trans d.isLt (by decide)⟩ μ + rootD4 p.2 μ = rootD4 p.1 μ := by
    decide
  unfold nbrLinks16D4 at he; rw [List.mem_flatMap] at he
  obtain ⟨p, hp, hmem⟩ := he
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hmem
  rcases hmem with rfl | rfl
  · have hstep : torusTimeDist L (edgeOfRootD4 L hEven e.1 p.1).1.1.1.val e.1.1.1.val ≤ 1 := by
      unfold edgeOfRootD4; by_cases h : p.1.val < 12
      · rw [dif_pos h, torusTimeDist_self_f176]; exact Nat.zero_le 1
      · rw [dif_neg h]; exact torusTimeDist_shift_le_one_f176 L hEven e.1 p.1
    exact le_trans (torusTimeDist_tri_f176 L _ e.1.1.1.val t₀
      (edgeOfRootD4 L hEven e.1 p.1).1.1.1.isLt e.1.1.1.isLt ht₀) (by linarith)
  · have hstep : torusTimeDist L
        (edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩) p.2).1.1.1.val
        e.1.1.1.val ≤ 1 := by
      unfold edgeOfRootD4; by_cases h : p.2.val < 12
      · rw [dif_pos h]; exact torusTimeDist_shift_le_one_f176 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩
      · rw [dif_neg h, shiftSiteD4_add_f176 L hEven e.1 _ p.2 p.1 (hspec e.2 p hp)]
        exact torusTimeDist_shift_le_one_f176 L hEven e.1 p.1
    exact le_trans (torusTimeDist_tri_f176 L _ e.1.1.1.val t₀
      (edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩) p.2).1.1.1.isLt
      e.1.1.1.isLt ht₀) (by linarith)

private theorem diff_le_sum_osc_f176 {α : Type*} [Fintype α] [DecidableEq α] {G : Type*}
    (H : (α → G) → ℝ) (b : α → ℝ) (hb_nn : ∀ v, 0 ≤ b v)
    (hb : ∀ v (ω : α → G) (u₁ u₂ : G), |H (Function.update ω v u₁) - H (Function.update ω v u₂)| ≤ b v)
    (ω₁ ω₂ : α → G) : |H ω₁ - H ω₂| ≤ ∑ v : α, b v := by
  have haux : ∀ s : Finset α, ∀ σ₁ σ₂ : α → G,
      (∀ v, v ∉ s → σ₁ v = σ₂ v) → |H σ₁ - H σ₂| ≤ ∑ v ∈ s, b v := by
    intro s; induction s using Finset.induction_on with
    | empty =>
      intro σ₁ σ₂ h; have : σ₁ = σ₂ := funext fun v => h v (Finset.notMem_empty v); subst this; simp
    | @insert a s ha ih =>
      intro σ₁ σ₂ h
      let σm := Function.update σ₁ a (σ₂ a)
      have h1 : |H σ₁ - H σm| ≤ b a := by
        have := hb a σ₁ (σ₁ a) (σ₂ a)
        rwa [Function.update_eq_self] at this
      have h2 : |H σm - H σ₂| ≤ ∑ v ∈ s, b v := ih σm σ₂ fun v hv => by
        by_cases hva : v = a
        · subst hva; simp [σm]
        · simp [σm, hva]; exact h v fun hmem => (Finset.mem_insert.mp hmem).elim hva (fun _ => by contradiction)
      rw [Finset.sum_insert ha]
      calc |H σ₁ - H σ₂| = |(H σ₁ - H σm) + (H σm - H σ₂)| := by ring_nf
        _ ≤ |H σ₁ - H σm| + |H σm - H σ₂| := abs_add_le _ _
        _ ≤ b a + ∑ v ∈ s, b v := add_le_add h1 h2
  exact haux Finset.univ ω₁ ω₂ fun v hv => absurd (Finset.mem_univ v) hv

private theorem triHolonomyD4_indep_of_not_mem_f176 (L : ℕ) [NeZero L] (hEven : Even L)
    (e : SiteD4 L × Fin 12) (x : SiteD4 L) (t : Fin 96)
    (hnot : edgeInTriD4 L hEven e x t = false)
    (ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3))
    (hagree : ∀ z : SiteD4 L × Fin 12, z ≠ e → ω₁ z = ω₂ z) :
    triHolonomyD4 L hEven ω₁ x t = triHolonomyD4 L hEven ω₂ x t := by
  have hlink : ∀ (y : SiteD4 L) (k : Fin 24), edgeOfRootD4 L hEven y k ≠ e →
      linkDirD4 L hEven ω₁ y k = linkDirD4 L hEven ω₂ y k := by
    intro y k hne; unfold linkDirD4; unfold edgeOfRootD4 at hne
    by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte] at hne ⊢
    · exact hagree _ hne
    · exact congrArg Inv.inv (hagree _ hne)
  have hnot' : e ∉ triEdgesD4 L hEven x t := of_decide_eq_false hnot
  unfold triEdgesD4 at hnot'; unfold triHolonomyD4
  cases htr : tri96 t with
  | mk a bc => cases bc with | mk b c =>
    simp only [htr, Finset.mem_insert, Finset.mem_singleton, not_or] at hnot' ⊢
    rw [hlink x a (Ne.symm hnot'.1),
        hlink (shiftSiteD4 L hEven x a) c (Ne.symm hnot'.2.1),
        hlink x b (Ne.symm hnot'.2.2)]

private theorem sunChar3_eq_trace_re_f176 (U : SUNGroup 3) :
    sunChar 3 U = (1 / 3 : ℝ) * (Matrix.trace U.1).re := by
  unfold sunChar Matrix.trace Matrix.diag
  rw [Complex.re_sum]; norm_num

private theorem sunChar3_inv_f176 (U : SUNGroup 3) : sunChar 3 U⁻¹ = sunChar 3 U := by
  have h1 : (U⁻¹).1 = star U.1 := rfl
  rw [sunChar3_eq_trace_re_f176, sunChar3_eq_trace_re_f176, h1]
  have hst : (Matrix.trace (star U.1)).re = (Matrix.trace U.1).re := by
    rw [Matrix.star_eq_conjTranspose, Matrix.trace_conjTranspose, Complex.star_def, Complex.conj_re]
  rw [hst]

private theorem sunChar3_mul_comm_f176 (A B : SUNGroup 3) : sunChar 3 (A * B) = sunChar 3 (B * A) := by
  rw [sunChar3_eq_trace_re_f176, sunChar3_eq_trace_re_f176]
  change (1 / 3 : ℝ) * (Matrix.trace (A.1 * B.1)).re = (1 / 3 : ℝ) * (Matrix.trace (B.1 * A.1)).re
  rw [Matrix.trace_mul_comm]

private theorem triHolonomyD4_as_staple_f176 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (e : SiteD4 L × Fin 12) (x : SiteD4 L) (t : Fin 96)
    (he : edgeInTriD4 L hEven e x t = true) (ω : GaugeFieldD4 L (SUNGroup 3)) :
    ∃ W : SUNGroup 3, ∀ u : SUNGroup 3,
      sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) x t) = sunChar 3 (u * W) := by
  have hmem : e ∈ triEdgesD4 L hEven x t := of_decide_eq_true (by simpa [edgeInTriD4] using he)
  have hlk_ne : ∀ (y : SiteD4 L) (k : Fin 24) (u : SUNGroup 3), edgeOfRootD4 L hEven y k ≠ e →
      linkDirD4 L hEven (updateLinkD4 L ω e u) y k = linkDirD4 L hEven ω y k := by
    intro y k u hne; unfold linkDirD4; unfold edgeOfRootD4 at hne
    by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte] at hne ⊢
    · unfold updateLinkD4; rw [if_neg hne]
    · unfold updateLinkD4; rw [if_neg hne]
  have hlk_eq : ∀ (y : SiteD4 L) (k : Fin 24) (u : SUNGroup 3), edgeOfRootD4 L hEven y k = e →
      (k.val < 12 ∧ linkDirD4 L hEven (updateLinkD4 L ω e u) y k = u) ∨
      (¬ k.val < 12 ∧ linkDirD4 L hEven (updateLinkD4 L ω e u) y k = u⁻¹) := by
    intro y k u heq; unfold linkDirD4; unfold edgeOfRootD4 at heq
    by_cases h : k.val < 12
    · left; refine ⟨h, ?_⟩; simp only [h, ↓reduceDIte] at heq ⊢; rw [← heq]; unfold updateLinkD4; rw [if_pos rfl]
    · right; refine ⟨h, ?_⟩; simp only [h, ↓reduceDIte] at heq ⊢; rw [← heq]; unfold updateLinkD4; rw [if_pos rfl]
  have htri_nd := tri96_distinct_f176 L hEven hL4 x t
  unfold triHolonomyD4; unfold triEdgesD4 at hmem
  cases htr : tri96 t with
  | mk a bc => cases bc with | mk b c =>
    simp only [htr] at htri_nd ⊢
    simp only [htr, Finset.mem_insert, Finset.mem_singleton] at hmem
    rcases hmem with ha | hc | hb
    · let lb := linkDirD4 L hEven ω x b
      let lc := linkDirD4 L hEven ω (shiftSiteD4 L hEven x a) c
      have h2 := fun u => hlk_ne _ c u (ha ▸ htri_nd.1.symm)
      have h3 := fun u => hlk_ne _ b u (ha ▸ htri_nd.2.1.symm)
      rcases hlk_eq x a 1 ha.symm with ⟨hlt, _⟩ | ⟨hnlt, _⟩
      · refine ⟨lc * lb⁻¹, fun u => ?_⟩
        have h1 : linkDirD4 L hEven (updateLinkD4 L ω e u) x a = u :=
          ((hlk_eq x a u ha.symm).resolve_right (fun h => h.1 hlt)).2
        rw [h1, h2 u, h3 u, mul_assoc]
      · refine ⟨lb * lc⁻¹, fun u => ?_⟩
        have h1 : linkDirD4 L hEven (updateLinkD4 L ω e u) x a = u⁻¹ :=
          ((hlk_eq x a u ha.symm).resolve_left (fun h => hnlt h.1)).2
        rw [h1, h2 u, h3 u, ← sunChar3_inv_f176]; simp only [mul_inv_rev, inv_inv]
        change sunChar 3 (lb * (lc⁻¹ * u)) = sunChar 3 (u * (lb * lc⁻¹))
        rw [← mul_assoc, sunChar3_mul_comm_f176]
    · let la := linkDirD4 L hEven ω x a
      let lb := linkDirD4 L hEven ω x b
      have h1 := fun u => hlk_ne _ a u (hc ▸ htri_nd.1)
      have h3 := fun u => hlk_ne _ b u (hc ▸ htri_nd.2.2.symm)
      rcases hlk_eq (shiftSiteD4 L hEven x a) c 1 hc.symm with ⟨hlt, _⟩ | ⟨hnlt, _⟩
      · refine ⟨lb⁻¹ * la, fun u => ?_⟩
        have h2 : linkDirD4 L hEven (updateLinkD4 L ω e u) (shiftSiteD4 L hEven x a) c = u :=
          ((hlk_eq _ c u hc.symm).resolve_right (fun h => h.1 hlt)).2
        rw [h1 u, h2, h3 u, sunChar3_mul_comm_f176, ← mul_assoc, sunChar3_mul_comm_f176]
      · refine ⟨la⁻¹ * lb, fun u => ?_⟩
        have h2 : linkDirD4 L hEven (updateLinkD4 L ω e u) (shiftSiteD4 L hEven x a) c = u⁻¹ :=
          ((hlk_eq _ c u hc.symm).resolve_left (fun h => hnlt h.1)).2
        rw [h1 u, h2, h3 u, ← sunChar3_inv_f176]; simp only [mul_inv_rev, inv_inv]
        rw [sunChar3_mul_comm_f176, ← mul_assoc, sunChar3_mul_comm_f176]
    · let la := linkDirD4 L hEven ω x a
      let lc := linkDirD4 L hEven ω (shiftSiteD4 L hEven x a) c
      have h1 := fun u => hlk_ne _ a u (hb ▸ htri_nd.2.1)
      have h2 := fun u => hlk_ne _ c u (hb ▸ htri_nd.2.2)
      rcases hlk_eq x b 1 hb.symm with ⟨hlt, _⟩ | ⟨hnlt, _⟩
      · refine ⟨lc⁻¹ * la⁻¹, fun u => ?_⟩
        have h3 : linkDirD4 L hEven (updateLinkD4 L ω e u) x b = u :=
          ((hlk_eq x b u hb.symm).resolve_right (fun h => h.1 hlt)).2
        rw [h1 u, h2 u, h3, ← sunChar3_inv_f176]; simp only [mul_inv_rev, inv_inv]
        change sunChar 3 (u * (lc⁻¹ * la⁻¹)) = sunChar 3 (u * (lc⁻¹ * la⁻¹)); rfl
      · refine ⟨la * lc, fun u => ?_⟩
        have h3 : linkDirD4 L hEven (updateLinkD4 L ω e u) x b = u⁻¹ :=
          ((hlk_eq x b u hb.symm).resolve_left (fun h => hnlt h.1)).2
        rw [h1 u, h2 u, h3, inv_inv, sunChar3_mul_comm_f176]

private theorem tri_edge_card_le_24_f176 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (e : SiteD4 L × Fin 12) :
    ((Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
      edgeInTriD4 L hEven e p.1 p.2 = true)).card ≤ 24 := by
  have hinc := d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e
  let S_e := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e p.1 p.2 = true)
  let N_e := (nbrLinks16D4 L hEven e).toFinset
  have hN_card : N_e.card = 16 := by rw [List.toFinset_card_of_nodup hinc.2.2.1, hinc.2.1]
  have hdouble : 2 * S_e.card ≤ ∑ e' ∈ N_e, (S_e.filter (fun p => edgeInTriD4 L hEven e' p.1 p.2 = true)).card := by
    calc 2 * S_e.card = ∑ _p ∈ S_e, 2 := by rw [Finset.sum_const, smul_eq_mul, mul_comm]
      _ ≤ ∑ p ∈ S_e, (N_e.filter (fun e' => edgeInTriD4 L hEven e' p.1 p.2 = true)).card := by
          refine Finset.sum_le_sum fun p hp => ?_
          have hpe : edgeInTriD4 L hEven e p.1 p.2 = true := (Finset.mem_filter.mp hp).2
          have hmem : e ∈ triEdgesD4 L hEven p.1 p.2 := of_decide_eq_true (by simpa [edgeInTriD4] using hpe)
          have hcard3 : (triEdgesD4 L hEven p.1 p.2).card = 3 := by
            have hnd := tri96_distinct_f176 L hEven hL4 p.1 p.2
            unfold triEdgesD4
            cases htr : tri96 p.2 with
            | mk a bc => cases bc with | mk b c =>
              simp only [htr] at hnd ⊢
              simp [Finset.card_insert_of_notMem, hnd.1, hnd.2.1, hnd.2.2]
          have hsub : (triEdgesD4 L hEven p.1 p.2).erase e ⊆
              N_e.filter (fun e' => edgeInTriD4 L hEven e' p.1 p.2 = true) := by
            intro e' he'
            have hne := (Finset.mem_erase.mp he').1
            have hpe' : edgeInTriD4 L hEven e' p.1 p.2 = true := decide_eq_true (Finset.mem_erase.mp he').2
            exact Finset.mem_filter.mpr ⟨List.mem_toFinset.mpr (hinc.2.2.2.2.2.1 p.1 p.2 e' hpe hpe' hne), hpe'⟩
          rw [← (show ((triEdgesD4 L hEven p.1 p.2).erase e).card = 2 by rw [Finset.card_erase_of_mem hmem, hcard3])]
          exact Finset.card_le_card hsub
      _ = ∑ e' ∈ N_e, (S_e.filter (fun p => edgeInTriD4 L hEven e' p.1 p.2 = true)).card := by
          simp_rw [Finset.card_filter]; exact Finset.sum_comm
  have hupper : ∑ e' ∈ N_e, (S_e.filter (fun p => edgeInTriD4 L hEven e' p.1 p.2 = true)).card ≤ 48 := by
    calc _ ≤ ∑ _e' ∈ N_e, 3 := Finset.sum_le_sum fun e' he' => by
          have hne : e' ≠ e := fun h => by subst h; exact hinc.2.2.2.1 (List.mem_toFinset.mp he')
          have heq_f : S_e.filter (fun p => edgeInTriD4 L hEven e' p.1 p.2 = true) =
              (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
                edgeInTriD4 L hEven e p.1 p.2 = true ∧ edgeInTriD4 L hEven e' p.1 p.2 = true) := by
            ext p; simp [S_e, and_assoc]
          rw [heq_f]; exact hinc.2.2.2.2.2.2 e' hne
      _ = N_e.card * 3 := by rw [Finset.sum_const, smul_eq_mul]
      _ = 48 := by rw [hN_card]
  exact Nat.le_of_mul_le_mul_left (le_trans hdouble hupper) (by decide : 0 < 2)

private theorem pow4_sum_le_card_cube_mul_sum_pow4_f176 {ι : Type*} [DecidableEq ι]
    (s : Finset ι) (f : ι → ℝ) :
    (∑ i ∈ s, f i) ^ 4 ≤ (s.card : ℝ) ^ 3 * ∑ i ∈ s, f i ^ 4 := by
  have h1 := sq_sum_le_card_mul_sum_sq_f176 s f
  have h2 := sq_sum_le_card_mul_sum_sq_f176 s (fun i => f i ^ 2)
  have h1_sq : ((∑ i ∈ s, f i) ^ 2) ^ 2 ≤ ((s.card : ℝ) * ∑ i ∈ s, f i ^ 2) ^ 2 :=
    pow_le_pow_left₀ (sq_nonneg _) h1 2
  calc (∑ i ∈ s, f i) ^ 4 = ((∑ i ∈ s, f i) ^ 2) ^ 2 := by ring
    _ ≤ (s.card : ℝ) ^ 2 * (∑ i ∈ s, f i ^ 2) ^ 2 := by linarith
    _ ≤ (s.card : ℝ) ^ 2 * ((s.card : ℝ) * ∑ i ∈ s, (f i ^ 2) ^ 2) :=
        mul_le_mul_of_nonneg_left h2 (sq_nonneg _)
    _ = (s.card : ℝ) ^ 3 * ∑ i ∈ s, f i ^ 4 := by
        rw [← mul_assoc, show (s.card : ℝ) ^ 2 * (s.card : ℝ) = (s.card : ℝ) ^ 3 by ring]
        congr 1; exact Finset.sum_congr rfl fun _ _ => by ring

/-! ## Block 4: `F169` Single-Link `φ₂`-Taylor Weingarten `(2,2)` Dobrushin Tilt -/


private theorem su3_center_omega_f176 :
    ∃ (Z : SUNGroup 3),
      let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
      Z.1 = ω • (1 : Matrix (Fin 3) (Fin 3) ℂ) ∧ ω ≠ 1 ∧ ω ^ 2 ≠ 1 := by
  let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
  have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
  have hω_ns : ω * star ω = 1 := by
    apply Complex.ext
    · simp only [ω, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]; nlinarith [hsq3]
    · simp only [ω, Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]; ring
  have hω2 : ω * ω = ⟨-(1 / 2 : ℝ), -(Real.sqrt 3 / 2)⟩ := by
    apply Complex.ext
    · simp only [ω, Complex.mul_re]; nlinarith [hsq3]
    · simp only [ω, Complex.mul_im]; ring
  have hω3 : ω * (ω * ω) = 1 := by
    rw [hω2]; apply Complex.ext
    · simp only [ω, Complex.mul_re, Complex.one_re]; nlinarith [hsq3]
    · simp only [ω, Complex.mul_im, Complex.one_im]; ring
  have hunit : (ω • (1 : Matrix (Fin 3) (Fin 3) ℂ)) ∈ Matrix.unitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_unitaryGroup_iff, star_smul, star_one, Matrix.smul_mul, Matrix.mul_smul, mul_one, smul_smul,
        show ω * star ω = 1 from hω_ns, one_smul]
  have hdet : Matrix.det (ω • (1 : Matrix (Fin 3) (Fin 3) ℂ)) = 1 := by
    rw [Matrix.det_smul, Matrix.det_one, mul_one, Fintype.card_fin]
    calc ω ^ 3 = ω * (ω * ω) := by ring
      _ = 1 := hω3
  refine ⟨⟨ω • 1, Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hunit, hdet⟩⟩, rfl, ?_, ?_⟩
  · intro h; have := congrArg Complex.re h; dsimp [ω] at this; norm_num at this
  · intro h; rw [sq, hω2] at h; have := congrArg Complex.re h; norm_num at this

private theorem su3_haar_right_inv_f176 :
    (haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))).IsMulRightInvariant := ⟨fun g => by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  let cg := Measure.haarScalarFactor (Measure.map (· * g) μG) μG
  have hMap : Measure.map (· * g) μG = cg • μG :=
    Measure.isMulLeftInvariant_eq_smul (Measure.map (· * g) μG) μG
  have hUniv : (Measure.map (· * g) μG) Set.univ = (cg • μG) Set.univ :=
    congrArg (fun ν => ν Set.univ) hMap
  rw [Measure.map_apply (continuous_mul_const g).measurable MeasurableSet.univ,
      Set.preimage_univ, Measure.smul_apply, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hUniv
  have hcg : cg = 1 := ENNReal.coe_eq_one.mp hUniv.symm
  rw [hMap, hcg, one_smul]⟩

/-! ### Exact `SU(3)` `(3,0)` Weingarten Adjugate Identity & `1/36` Cross-Term Bound -/

private theorem su3_diag_f176 (d0 d1 d2 : ℂ)
    (h0 : d0 * star d0 = 1) (h1 : d1 * star d1 = 1) (h2 : d2 * star d2 = 1)
    (hdet : d0 * d1 * d2 = 1) :
    ∃ D : SUNGroup 3, D.1 = Matrix.diagonal ![d0, d1, d2] := by
  let d : Fin 3 → ℂ := ![d0, d1, d2]
  have hunit : Matrix.diagonal d ∈ Matrix.unitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose,
        Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
    have hfun : (fun i => d i * star (d i)) = 1 := by
      funext i; fin_cases i
      · exact h0
      · exact h1
      · exact h2
    exact (congrArg Matrix.diagonal hfun).trans (Matrix.diagonal_one (α := ℂ) (n := Fin 3))
  have hd : Matrix.det (Matrix.diagonal d) = 1 := by
    rw [Matrix.det_diagonal, Fin.prod_univ_three]; exact hdet
  exact ⟨⟨Matrix.diagonal d, Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hunit, hd⟩⟩, rfl⟩

private theorem su3_signed_swap01_f176 :
    ∃ P : SUNGroup 3, P.1 = ![![0, 1, 0], ![-1, 0, 0], ![0, 0, 1]] := by
  let P : Matrix (Fin 3) (Fin 3) ℂ := ![![0, 1, 0], ![-1, 0, 0], ![0, 0, 1]]
  have hunit : P ∈ Matrix.unitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose]
    ext i j
    rw [Matrix.mul_apply, Fin.sum_univ_three]
    simp only [Matrix.conjTranspose_apply]
    fin_cases i <;> fin_cases j <;>
      simp [P, Matrix.one_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons]
  have hdet : Matrix.det P = 1 := by
    rw [Matrix.det_fin_three]; simp [P]
  exact ⟨⟨P, Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hunit, hdet⟩⟩, rfl⟩

private theorem su3_signed_swap12_f176 :
    ∃ P : SUNGroup 3, P.1 = ![![1, 0, 0], ![0, 0, 1], ![0, -1, 0]] := by
  let P : Matrix (Fin 3) (Fin 3) ℂ := ![![1, 0, 0], ![0, 0, 1], ![0, -1, 0]]
  have hunit : P ∈ Matrix.unitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose]
    ext i j
    rw [Matrix.mul_apply, Fin.sum_univ_three]
    simp only [Matrix.conjTranspose_apply]
    fin_cases i <;> fin_cases j <;>
      simp [P, Matrix.one_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons]
  have hdet : Matrix.det P = 1 := by
    rw [Matrix.det_fin_three]; simp [P]
  exact ⟨⟨P, Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hunit, hdet⟩⟩, rfl⟩

private theorem su3_haar_weingarten_30_f176 (i0 i1 i2 j0 j1 j2 : Fin 3) :
    let eps : Fin 3 → Fin 3 → Fin 3 → ℂ := fun a b c =>
      if a = 0 ∧ b = 1 ∧ c = 2 then 1
      else if a = 1 ∧ b = 2 ∧ c = 0 then 1
      else if a = 2 ∧ b = 0 ∧ c = 1 then 1
      else if a = 0 ∧ b = 2 ∧ c = 1 then -1
      else if a = 2 ∧ b = 1 ∧ c = 0 then -1
      else if a = 1 ∧ b = 0 ∧ c = 2 then -1
      else 0
    let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    ∫ u : SUNGroup 3, u.1 i0 j0 * u.1 i1 j1 * u.1 i2 j2 ∂μG =
      (1 / 6 : ℂ) * eps i0 i1 i2 * eps j0 j1 j2 := by
  intro eps μG
  haveI : μG.IsMulRightInvariant := su3_haar_right_inv_f176
  have hT_rdiag : ∀ (d0 d1 d2 : ℂ),
      d0 * star d0 = 1 → d1 * star d1 = 1 → d2 * star d2 = 1 → d0 * d1 * d2 = 1 →
      ∀ a0 a1 a2 b0 b1 b2 : Fin 3,
      ∫ u : SUNGroup 3, u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2 ∂μG =
      (![d0, d1, d2] b0 * ![d0, d1, d2] b1 * ![d0, d1, d2] b2) *
      ∫ u : SUNGroup 3, u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2 ∂μG := by
    intro d0 d1 d2 h0 h1 h2 hd a0 a1 a2 b0 b1 b2
    obtain ⟨D, hD⟩ := su3_diag_f176 d0 d1 d2 h0 h1 h2 hd
    have hinv := integral_mul_right_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2) D
    rw [← integral_const_mul]
    rw [← hinv]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have he : ∀ a b : Fin 3, (u * D).1 a b = ![d0, d1, d2] b * u.1 a b := fun a b => by
      change (u.1 * D.1) a b = _; rw [hD, Matrix.mul_diagonal]; ring
    change (u * D).1 a0 b0 * (u * D).1 a1 b1 * (u * D).1 a2 b2 =
      (![d0, d1, d2] b0 * ![d0, d1, d2] b1 * ![d0, d1, d2] b2) * (u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2)
    rw [he a0 b0, he a1 b1, he a2 b2]; ring
  have hT_ldiag : ∀ (d0 d1 d2 : ℂ),
      d0 * star d0 = 1 → d1 * star d1 = 1 → d2 * star d2 = 1 → d0 * d1 * d2 = 1 →
      ∀ a0 a1 a2 b0 b1 b2 : Fin 3,
      ∫ u : SUNGroup 3, u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2 ∂μG =
      (![d0, d1, d2] a0 * ![d0, d1, d2] a1 * ![d0, d1, d2] a2) *
      ∫ u : SUNGroup 3, u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2 ∂μG := by
    intro d0 d1 d2 h0 h1 h2 hd a0 a1 a2 b0 b1 b2
    obtain ⟨D, hD⟩ := su3_diag_f176 d0 d1 d2 h0 h1 h2 hd
    have hinv := integral_mul_left_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2) D
    rw [← integral_const_mul]
    rw [← hinv]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have he : ∀ a b : Fin 3, (D * u).1 a b = ![d0, d1, d2] a * u.1 a b := fun a b => by
      change (D.1 * u.1) a b = _; rw [hD, Matrix.diagonal_mul]
    change (D * u).1 a0 b0 * (D * u).1 a1 b1 * (D * u).1 a2 b2 =
      (![d0, d1, d2] a0 * ![d0, d1, d2] a1 * ![d0, d1, d2] a2) * (u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2)
    rw [he a0 b0, he a1 b1, he a2 b2]; ring
  have hneg_van : ∀ (x : ℂ), x = (-1 : ℂ) * x → x = 0 := fun x h => by
    have : (2 : ℂ) * x = 0 := by linear_combination h
    exact (mul_eq_zero.mp this).resolve_left (by norm_num)
  have hneg_ok : ∀ (a b c : Fin 3), (a = b ∨ a = c ∨ b = c) →
      (![(-1 : ℂ), -1, 1] a * ![(-1 : ℂ), -1, 1] b * ![(-1 : ℂ), -1, 1] c = -1) ∨
      (![(-1 : ℂ), 1, -1] a * ![(-1 : ℂ), 1, -1] b * ![(-1 : ℂ), 1, -1] c = -1) ∨
      (![(1 : ℂ), -1, -1] a * ![(1 : ℂ), -1, -1] b * ![(1 : ℂ), -1, -1] c = -1) := by
    intro a b c hdup
    have h0 : ∀ x : Fin 3, ![(-1 : ℂ), -1, 1] x = if x = 2 then 1 else -1 := fun x => by fin_cases x <;> simp
    have h1 : ∀ x : Fin 3, ![(-1 : ℂ), 1, -1] x = if x = 1 then 1 else -1 := fun x => by fin_cases x <;> simp
    have h2 : ∀ x : Fin 3, ![(1 : ℂ), -1, -1] x = if x = 0 then 1 else -1 := fun x => by fin_cases x <;> simp
    simp only [h0, h1, h2]
    rcases hdup with rfl | rfl | rfl
    · fin_cases a <;> fin_cases c <;> simp <;> norm_num
    · fin_cases a <;> fin_cases b <;> simp <;> norm_num
    · fin_cases a <;> fin_cases b <;> simp <;> norm_num
  have hr_van : ∀ a0 a1 a2 b0 b1 b2 : Fin 3, (b0 = b1 ∨ b0 = b2 ∨ b1 = b2) →
      ∫ u : SUNGroup 3, u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2 ∂μG = 0 := by
    intro a0 a1 a2 b0 b1 b2 hdup
    rcases hneg_ok b0 b1 b2 hdup with h | h | h
    · have hh := hT_rdiag (-1) (-1) 1 (by norm_num) (by norm_num) (by norm_num) (by norm_num) a0 a1 a2 b0 b1 b2
      rw [h] at hh; exact hneg_van _ hh
    · have hh := hT_rdiag (-1) 1 (-1) (by norm_num) (by norm_num) (by norm_num) (by norm_num) a0 a1 a2 b0 b1 b2
      rw [h] at hh; exact hneg_van _ hh
    · have hh := hT_rdiag 1 (-1) (-1) (by norm_num) (by norm_num) (by norm_num) (by norm_num) a0 a1 a2 b0 b1 b2
      rw [h] at hh; exact hneg_van _ hh
  have hl_van : ∀ a0 a1 a2 b0 b1 b2 : Fin 3, (a0 = a1 ∨ a0 = a2 ∨ a1 = a2) →
      ∫ u : SUNGroup 3, u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2 ∂μG = 0 := by
    intro a0 a1 a2 b0 b1 b2 hdup
    rcases hneg_ok a0 a1 a2 hdup with h | h | h
    · have hh := hT_ldiag (-1) (-1) 1 (by norm_num) (by norm_num) (by norm_num) (by norm_num) a0 a1 a2 b0 b1 b2
      rw [h] at hh; exact hneg_van _ hh
    · have hh := hT_ldiag (-1) 1 (-1) (by norm_num) (by norm_num) (by norm_num) (by norm_num) a0 a1 a2 b0 b1 b2
      rw [h] at hh; exact hneg_van _ hh
    · have hh := hT_ldiag 1 (-1) (-1) (by norm_num) (by norm_num) (by norm_num) (by norm_num) a0 a1 a2 b0 b1 b2
      rw [h] at hh; exact hneg_van _ hh
  let T : Fin 3 → Fin 3 → Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℂ :=
    fun a0 a1 a2 b0 b1 b2 => ∫ u : SUNGroup 3, u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2 ∂μG
  have hswapR01 : ∀ a0 a1 a2 b0 b1 b2 : Fin 3,
      let f : Fin 3 → Fin 3 := ![1, 0, 2]
      let s : Fin 3 → ℂ := ![-1, 1, 1]
      T a0 a1 a2 b0 b1 b2 = (s b0 * s b1 * s b2) * T a0 a1 a2 (f b0) (f b1) (f b2) := by
    intro a0 a1 a2 b0 b1 b2 f s
    obtain ⟨P, hP⟩ := su3_signed_swap01_f176
    dsimp only [T]
    rw [← integral_mul_right_eq_self (μ := μG) (fun u : SUNGroup 3 => u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2) P,
        ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have he : ∀ a b : Fin 3, (u * P).1 a b = s b * u.1 a (f b) := fun a b => by
      change (u.1 * P.1) a b = _
      rw [Matrix.mul_apply, Fin.sum_univ_three, hP]
      fin_cases b <;>
        simp [Fin.isValue, f, s, Matrix.cons_val_zero, Matrix.cons_val_one,
          Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons]
    change (u * P).1 a0 b0 * (u * P).1 a1 b1 * (u * P).1 a2 b2 =
      (s b0 * s b1 * s b2) * (u.1 a0 (f b0) * u.1 a1 (f b1) * u.1 a2 (f b2))
    rw [he a0 b0, he a1 b1, he a2 b2]; ring
  have hswapR12 : ∀ a0 a1 a2 b0 b1 b2 : Fin 3,
      let f : Fin 3 → Fin 3 := ![0, 2, 1]
      let s : Fin 3 → ℂ := ![1, -1, 1]
      T a0 a1 a2 b0 b1 b2 = (s b0 * s b1 * s b2) * T a0 a1 a2 (f b0) (f b1) (f b2) := by
    intro a0 a1 a2 b0 b1 b2 f s
    obtain ⟨P, hP⟩ := su3_signed_swap12_f176
    dsimp only [T]
    rw [← integral_mul_right_eq_self (μ := μG) (fun u : SUNGroup 3 => u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2) P,
        ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have he : ∀ a b : Fin 3, (u * P).1 a b = s b * u.1 a (f b) := fun a b => by
      change (u.1 * P.1) a b = _
      rw [Matrix.mul_apply, Fin.sum_univ_three, hP]
      fin_cases b <;>
        simp [Fin.isValue, f, s, Matrix.cons_val_zero, Matrix.cons_val_one,
          Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons]
    change (u * P).1 a0 b0 * (u * P).1 a1 b1 * (u * P).1 a2 b2 =
      (s b0 * s b1 * s b2) * (u.1 a0 (f b0) * u.1 a1 (f b1) * u.1 a2 (f b2))
    rw [he a0 b0, he a1 b1, he a2 b2]; ring
  have hswapL01 : ∀ a0 a1 a2 b0 b1 b2 : Fin 3,
      let f : Fin 3 → Fin 3 := ![1, 0, 2]
      let s : Fin 3 → ℂ := ![1, -1, 1]
      T a0 a1 a2 b0 b1 b2 = (s a0 * s a1 * s a2) * T (f a0) (f a1) (f a2) b0 b1 b2 := by
    intro a0 a1 a2 b0 b1 b2 f s
    obtain ⟨P, hP⟩ := su3_signed_swap01_f176
    dsimp only [T]
    rw [← integral_mul_left_eq_self (μ := μG) (fun u : SUNGroup 3 => u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2) P,
        ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have he : ∀ a b : Fin 3, (P * u).1 a b = s a * u.1 (f a) b := fun a b => by
      change (P.1 * u.1) a b = _
      rw [Matrix.mul_apply, Fin.sum_univ_three, hP]
      fin_cases a <;>
        simp [Fin.isValue, f, s, Matrix.cons_val_zero, Matrix.cons_val_one,
          Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons]
    change (P * u).1 a0 b0 * (P * u).1 a1 b1 * (P * u).1 a2 b2 =
      (s a0 * s a1 * s a2) * (u.1 (f a0) b0 * u.1 (f a1) b1 * u.1 (f a2) b2)
    rw [he a0 b0, he a1 b1, he a2 b2]; ring
  have hswapL12 : ∀ a0 a1 a2 b0 b1 b2 : Fin 3,
      let f : Fin 3 → Fin 3 := ![0, 2, 1]
      let s : Fin 3 → ℂ := ![1, 1, -1]
      T a0 a1 a2 b0 b1 b2 = (s a0 * s a1 * s a2) * T (f a0) (f a1) (f a2) b0 b1 b2 := by
    intro a0 a1 a2 b0 b1 b2 f s
    obtain ⟨P, hP⟩ := su3_signed_swap12_f176
    dsimp only [T]
    rw [← integral_mul_left_eq_self (μ := μG) (fun u : SUNGroup 3 => u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2) P,
        ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have he : ∀ a b : Fin 3, (P * u).1 a b = s a * u.1 (f a) b := fun a b => by
      change (P.1 * u.1) a b = _
      rw [Matrix.mul_apply, Fin.sum_univ_three, hP]
      fin_cases a <;>
        simp [Fin.isValue, f, s, Matrix.cons_val_zero, Matrix.cons_val_one,
          Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons]
    change (P * u).1 a0 b0 * (P * u).1 a1 b1 * (P * u).1 a2 b2 =
      (s a0 * s a1 * s a2) * (u.1 (f a0) b0 * u.1 (f a1) b1 * u.1 (f a2) b2)
    rw [he a0 b0, he a1 b1, he a2 b2]; ring
  have hR_eps : ∀ a0 a1 a2 b0 b1 b2 : Fin 3, T a0 a1 a2 b0 b1 b2 = eps b0 b1 b2 * T a0 a1 a2 0 1 2 := by
    intro a0 a1 a2 b0 b1 b2
    fin_cases b0 <;> fin_cases b1 <;> fin_cases b2
    · exact (hr_van a0 a1 a2 0 0 0 (Or.inl rfl)).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 0 0 1 (Or.inl rfl)).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 0 0 2 (Or.inl rfl)).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 0 1 0 (Or.inr (Or.inl rfl))).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 0 1 1 (Or.inr (Or.inr rfl))).trans (by simp [eps])
    · simp [eps]
    · exact (hr_van a0 a1 a2 0 2 0 (Or.inr (Or.inl rfl))).trans (by simp [eps])
    · have := hswapR12 a0 a1 a2 0 2 1; simpa [eps] using this
    · exact (hr_van a0 a1 a2 0 2 2 (Or.inr (Or.inr rfl))).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 1 0 0 (Or.inr (Or.inr rfl))).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 1 0 1 (Or.inr (Or.inl rfl))).trans (by simp [eps])
    · have := hswapR01 a0 a1 a2 1 0 2; simpa [eps] using this
    · exact (hr_van a0 a1 a2 1 1 0 (Or.inl rfl)).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 1 1 1 (Or.inl rfl)).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 1 1 2 (Or.inl rfl)).trans (by simp [eps])
    · have h1 := hswapR01 a0 a1 a2 1 2 0
      have h2 := hswapR12 a0 a1 a2 0 2 1
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons] at h1 h2
      have : T a0 a1 a2 1 2 0 = T a0 a1 a2 0 1 2 := by linear_combination h1 - h2
      simpa [eps] using this
    · exact (hr_van a0 a1 a2 1 2 1 (Or.inr (Or.inl rfl))).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 1 2 2 (Or.inr (Or.inr rfl))).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 2 0 0 (Or.inr (Or.inr rfl))).trans (by simp [eps])
    · have h1 := hswapR12 a0 a1 a2 2 0 1
      have h2 := hswapR01 a0 a1 a2 1 0 2
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons] at h1 h2
      have : T a0 a1 a2 2 0 1 = T a0 a1 a2 0 1 2 := by linear_combination h1 - h2
      simpa [eps] using this
    · exact (hr_van a0 a1 a2 2 0 2 (Or.inr (Or.inl rfl))).trans (by simp [eps])
    · have h1 := hswapR01 a0 a1 a2 2 1 0
      have h2 := hswapR12 a0 a1 a2 2 0 1
      have h3 := hswapR01 a0 a1 a2 1 0 2
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons] at h1 h2 h3
      have : T a0 a1 a2 2 1 0 = -T a0 a1 a2 0 1 2 := by linear_combination h1 - h2 + h3
      simpa [eps] using this
    · exact (hr_van a0 a1 a2 2 1 1 (Or.inr (Or.inr rfl))).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 2 1 2 (Or.inr (Or.inl rfl))).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 2 2 0 (Or.inl rfl)).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 2 2 1 (Or.inl rfl)).trans (by simp [eps])
    · exact (hr_van a0 a1 a2 2 2 2 (Or.inl rfl)).trans (by simp [eps])
  have hL_eps : ∀ a0 a1 a2 : Fin 3, T a0 a1 a2 0 1 2 = eps a0 a1 a2 * T 0 1 2 0 1 2 := by
    intro a0 a1 a2
    fin_cases a0 <;> fin_cases a1 <;> fin_cases a2
    · exact (hl_van 0 0 0 0 1 2 (Or.inl rfl)).trans (by simp [eps])
    · exact (hl_van 0 0 1 0 1 2 (Or.inl rfl)).trans (by simp [eps])
    · exact (hl_van 0 0 2 0 1 2 (Or.inl rfl)).trans (by simp [eps])
    · exact (hl_van 0 1 0 0 1 2 (Or.inr (Or.inl rfl))).trans (by simp [eps])
    · exact (hl_van 0 1 1 0 1 2 (Or.inr (Or.inr rfl))).trans (by simp [eps])
    · simp [eps]
    · exact (hl_van 0 2 0 0 1 2 (Or.inr (Or.inl rfl))).trans (by simp [eps])
    · have := hswapL12 0 2 1 0 1 2; simpa [eps] using this
    · exact (hl_van 0 2 2 0 1 2 (Or.inr (Or.inr rfl))).trans (by simp [eps])
    · exact (hl_van 1 0 0 0 1 2 (Or.inr (Or.inr rfl))).trans (by simp [eps])
    · exact (hl_van 1 0 1 0 1 2 (Or.inr (Or.inl rfl))).trans (by simp [eps])
    · have := hswapL01 1 0 2 0 1 2; simpa [eps] using this
    · exact (hl_van 1 1 0 0 1 2 (Or.inl rfl)).trans (by simp [eps])
    · exact (hl_van 1 1 1 0 1 2 (Or.inl rfl)).trans (by simp [eps])
    · exact (hl_van 1 1 2 0 1 2 (Or.inl rfl)).trans (by simp [eps])
    · have h1 := hswapL01 1 2 0 0 1 2
      have h2 := hswapL12 0 2 1 0 1 2
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons] at h1 h2
      have : T 1 2 0 0 1 2 = T 0 1 2 0 1 2 := by linear_combination h1 - h2
      simpa [eps] using this
    · exact (hl_van 1 2 1 0 1 2 (Or.inr (Or.inl rfl))).trans (by simp [eps])
    · exact (hl_van 1 2 2 0 1 2 (Or.inr (Or.inr rfl))).trans (by simp [eps])
    · exact (hl_van 2 0 0 0 1 2 (Or.inr (Or.inr rfl))).trans (by simp [eps])
    · have h1 := hswapL12 2 0 1 0 1 2
      have h2 := hswapL01 1 0 2 0 1 2
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons] at h1 h2
      have : T 2 0 1 0 1 2 = T 0 1 2 0 1 2 := by linear_combination h1 - h2
      simpa [eps] using this
    · exact (hl_van 2 0 2 0 1 2 (Or.inr (Or.inl rfl))).trans (by simp [eps])
    · have h1 := hswapL01 2 1 0 0 1 2
      have h2 := hswapL12 2 0 1 0 1 2
      have h3 := hswapL01 1 0 2 0 1 2
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons] at h1 h2 h3
      have : T 2 1 0 0 1 2 = -T 0 1 2 0 1 2 := by linear_combination h1 - h2 + h3
      simpa [eps] using this
    · exact (hl_van 2 1 1 0 1 2 (Or.inr (Or.inr rfl))).trans (by simp [eps])
    · exact (hl_van 2 1 2 0 1 2 (Or.inr (Or.inl rfl))).trans (by simp [eps])
    · exact (hl_van 2 2 0 0 1 2 (Or.inl rfl)).trans (by simp [eps])
    · exact (hl_van 2 2 1 0 1 2 (Or.inl rfl)).trans (by simp [eps])
    · exact (hl_van 2 2 2 0 1 2 (Or.inl rfl)).trans (by simp [eps])
  have hdet_int : (1 : ℂ) = 6 * T 0 1 2 0 1 2 := by
    have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
    have hcont_e : ∀ a b : Fin 3, Continuous (fun u : SUNGroup 3 => u.1 a b) := fun a b =>
      (continuous_apply b).comp ((continuous_apply a).comp continuous_subtype_val)
    have hIntC : ∀ f : SUNGroup 3 → ℂ, Continuous f → Integrable f μG := fun _ hf =>
      hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hdet_eq : ∀ u : SUNGroup 3,
        ((((u.1 0 0 * u.1 1 1 * u.1 2 2 + u.1 0 1 * u.1 1 2 * u.1 2 0) + u.1 0 2 * u.1 1 0 * u.1 2 1) -
          u.1 0 0 * u.1 1 2 * u.1 2 1) - u.1 0 1 * u.1 1 0 * u.1 2 2) - u.1 0 2 * u.1 1 1 * u.1 2 0 = 1 := fun u => by
      have hd := (Matrix.mem_specialUnitaryGroup_iff.mp u.2).2
      rw [Matrix.det_fin_three] at hd; linear_combination hd
    have h1 : ∫ _u : SUNGroup 3, (1 : ℂ) ∂μG = 1 := by simp [Measure.real, measure_univ]
    have hc : ∀ b0 b1 b2 : Fin 3, Continuous (fun u : SUNGroup 3 => u.1 0 b0 * u.1 1 b1 * u.1 2 b2) :=
      fun b0 b1 b2 => ((hcont_e 0 b0).mul (hcont_e 1 b1)).mul (hcont_e 2 b2)
    have hiA := hIntC _ (hc 0 1 2)
    have hiB := hIntC _ (hc 1 2 0)
    have hiC := hIntC _ (hc 2 0 1)
    have hiD := hIntC _ (hc 0 2 1)
    have hiE := hIntC _ (hc 1 0 2)
    have hiF := hIntC _ (hc 2 1 0)
    have hiAB := hIntC _ ((hc 0 1 2).add (hc 1 2 0))
    have hiABC := hIntC _ (((hc 0 1 2).add (hc 1 2 0)).add (hc 2 0 1))
    have hiABCD := hIntC _ ((((hc 0 1 2).add (hc 1 2 0)).add (hc 2 0 1)).sub (hc 0 2 1))
    have hiABCDE := hIntC _ (((((hc 0 1 2).add (hc 1 2 0)).add (hc 2 0 1)).sub (hc 0 2 1)).sub (hc 1 0 2))
    have hsum : (1 : ℂ) = T 0 1 2 0 1 2 + T 0 1 2 1 2 0 + T 0 1 2 2 0 1 -
        T 0 1 2 0 2 1 - T 0 1 2 1 0 2 - T 0 1 2 2 1 0 := by
      rw [← h1, ← integral_congr_ae (Filter.Eventually.of_forall hdet_eq)]
      dsimp only [T]
      have hs3 := integral_sub hiABCDE hiF
      have hs2 := integral_sub hiABCD hiE
      have hs1 := integral_sub hiABC hiD
      have ha2 := integral_add hiAB hiC
      have ha1 := integral_add hiA hiB
      change ∫ u : SUNGroup 3, (((((u.1 0 0 * u.1 1 1 * u.1 2 2 + u.1 0 1 * u.1 1 2 * u.1 2 0) +
        u.1 0 2 * u.1 1 0 * u.1 2 1) - u.1 0 0 * u.1 1 2 * u.1 2 1) - u.1 0 1 * u.1 1 0 * u.1 2 2) -
        u.1 0 2 * u.1 1 1 * u.1 2 0) ∂μG = _
      linear_combination hs3 + hs2 + hs1 + ha2 + ha1
    have r120 : T 0 1 2 1 2 0 = T 0 1 2 0 1 2 := by simpa [eps] using hR_eps 0 1 2 1 2 0
    have r201 : T 0 1 2 2 0 1 = T 0 1 2 0 1 2 := by simpa [eps] using hR_eps 0 1 2 2 0 1
    have r021 : T 0 1 2 0 2 1 = -T 0 1 2 0 1 2 := by simpa [eps] using hR_eps 0 1 2 0 2 1
    have r102 : T 0 1 2 1 0 2 = -T 0 1 2 0 1 2 := by simpa [eps] using hR_eps 0 1 2 1 0 2
    have r210 : T 0 1 2 2 1 0 = -T 0 1 2 0 1 2 := by simpa [eps] using hR_eps 0 1 2 2 1 0
    linear_combination hsum + r120 + r201 - r021 - r102 - r210
  have hc : T 0 1 2 0 1 2 = (1 / 6 : ℂ) := by linear_combination -hdet_int / 6
  change T i0 i1 i2 j0 j1 j2 = _
  rw [hR_eps i0 i1 i2 j0 j1 j2, hL_eps i0 i1 i2, hc]; ring

private theorem su3_haar_tr2_tr_vanish_mixed_f176 (A V : Matrix (Fin 3) (Fin 3) ℂ) :
    let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    (∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * V)) ∂μG) = 0 := by
  intro μG
  obtain ⟨Z, hZ_eq, _, _⟩ := su3_center_omega_f176
  let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
  have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
  have hω_conj : star ω = ω * ω := by
    apply Complex.ext
    · simp only [ω, Complex.star_def, Complex.conj_re, Complex.mul_re]; nlinarith [hsq3]
    · simp only [ω, Complex.star_def, Complex.conj_im, Complex.mul_im]; ring
  have hω3 : ω * ω * ω = 1 := by
    have hω2 : ω * ω = ⟨-(1 / 2 : ℝ), -(Real.sqrt 3 / 2)⟩ := by
      apply Complex.ext
      · simp only [ω, Complex.mul_re]; nlinarith [hsq3]
      · simp only [ω, Complex.mul_im]; ring
    rw [hω2]; apply Complex.ext
    · simp only [ω, Complex.mul_re, Complex.one_re]; nlinarith [hsq3]
    · simp only [ω, Complex.mul_im, Complex.one_im]; ring
  have hsh : ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * V)) ∂μG =
      ω * ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * V)) ∂μG := by
    have hinv := integral_mul_left_eq_self (μ := μG)
      (fun u : SUNGroup 3 => Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * V))) Z
    rw [← integral_const_mul, ← hinv]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have htr : ∀ M : Matrix (Fin 3) (Fin 3) ℂ, Matrix.trace ((Z * u).1 * M) = ω * Matrix.trace (u.1 * M) := fun M => by
      change Matrix.trace (Z.1 * u.1 * M) = _
      rw [hZ_eq, Matrix.smul_mul, Matrix.smul_mul, one_mul, Matrix.trace_smul, smul_eq_mul]
    have hω4 : ω ^ 4 = ω := by
      calc ω ^ 4 = ω * (ω * ω * ω) := by ring
        _ = ω := by rw [hω3, mul_one]
    change Matrix.trace ((Z * u).1 * A) ^ 2 * star (Matrix.trace ((Z * u).1 * V)) =
      ω * (Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * V)))
    rw [htr A, htr V, star_mul', hω_conj]
    calc (ω * Matrix.trace (u.1 * A)) ^ 2 * (ω * ω * star (Matrix.trace (u.1 * V)))
        = ω ^ 4 * (Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * V))) := by ring
      _ = ω * (Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * V))) := by rw [hω4]
  have hne : (1 - ω : ℂ) ≠ 0 := by
    intro h; have := congrArg Complex.re h; simp [ω] at this; norm_num at this
  exact (mul_eq_zero.mp (by linear_combination hsh : (1 - ω) * _ = 0)).resolve_left hne

private theorem su3_eps_adj_alg_f176 (A V : Matrix (Fin 3) (Fin 3) ℂ) (r1 r2 : Fin 3) :
    let eps : Fin 3 → Fin 3 → Fin 3 → ℂ := fun a b c =>
      if a = 0 ∧ b = 1 ∧ c = 2 then 1
      else if a = 1 ∧ b = 2 ∧ c = 0 then 1
      else if a = 2 ∧ b = 0 ∧ c = 1 then 1
      else if a = 0 ∧ b = 2 ∧ c = 1 then -1
      else if a = 2 ∧ b = 1 ∧ c = 0 then -1
      else if a = 1 ∧ b = 0 ∧ c = 2 then -1
      else 0
    let adj : Matrix (Fin 3) (Fin 3) ℂ := ![![
      A 1 1 * A 2 2 - A 1 2 * A 2 1,
      -(A 0 1 * A 2 2 - A 0 2 * A 2 1),
      A 0 1 * A 1 2 - A 0 2 * A 1 1], ![
      -(A 1 0 * A 2 2 - A 1 2 * A 2 0),
      A 0 0 * A 2 2 - A 0 2 * A 2 0,
      -(A 0 0 * A 1 2 - A 0 2 * A 1 0)], ![
      A 1 0 * A 2 1 - A 1 1 * A 2 0,
      -(A 0 0 * A 2 1 - A 0 1 * A 2 0),
      A 0 0 * A 1 1 - A 0 1 * A 1 0]]
    (∑ i1 : Fin 3, ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3,
      ((1 / 6 : ℂ) * eps i1 i2 r1 * eps j1 j2 r2) * (A j1 i1 * A j2 i2 * V r2 r1)) =
    (1 / 3 : ℂ) * (adj r1 r2 * V r2 r1) := by
  intro eps adj
  fin_cases r1 <;> fin_cases r2 <;>
    simp [Fin.sum_univ_three, eps, adj, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons] <;> ring

private theorem su3_haar_tr2_tr_eq_adj_f176 (A V : Matrix (Fin 3) (Fin 3) ℂ) :
    let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    let adj : Matrix (Fin 3) (Fin 3) ℂ := ![![
      A 1 1 * A 2 2 - A 1 2 * A 2 1,
      -(A 0 1 * A 2 2 - A 0 2 * A 2 1),
      A 0 1 * A 1 2 - A 0 2 * A 1 1], ![
      -(A 1 0 * A 2 2 - A 1 2 * A 2 0),
      A 0 0 * A 2 2 - A 0 2 * A 2 0,
      -(A 0 0 * A 1 2 - A 0 2 * A 1 0)], ![
      A 1 0 * A 2 1 - A 1 1 * A 2 0,
      -(A 0 0 * A 2 1 - A 0 1 * A 2 0),
      A 0 0 * A 1 1 - A 0 1 * A 1 0]]
    ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 2 * Matrix.trace (u.1 * V) ∂μG =
      (1 / 3 : ℂ) * Matrix.trace (adj * V) := by
  intro μG adj
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  let eps : Fin 3 → Fin 3 → Fin 3 → ℂ := fun a b c =>
    if a = 0 ∧ b = 1 ∧ c = 2 then 1
    else if a = 1 ∧ b = 2 ∧ c = 0 then 1
    else if a = 2 ∧ b = 0 ∧ c = 1 then 1
    else if a = 0 ∧ b = 2 ∧ c = 1 then -1
    else if a = 2 ∧ b = 1 ∧ c = 0 then -1
    else if a = 1 ∧ b = 0 ∧ c = 2 then -1
    else 0
  have hce : ∀ a b : Fin 3, Continuous (fun u : SUNGroup 3 => u.1 a b) := fun a b =>
    (continuous_apply b).comp ((continuous_apply a).comp continuous_subtype_val)
  have hInt : ∀ i0 j0 i1 j1 i2 j2 : Fin 3,
      Integrable (fun u : SUNGroup 3 => (u.1 i0 j0 * u.1 i1 j1 * u.1 i2 j2) *
        (A j0 i0 * A j1 i1 * V j2 i2)) μG := fun i0 j0 i1 j1 i2 j2 =>
    ((((hce i0 j0).mul (hce i1 j1)).mul (hce i2 j2)).mul continuous_const).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hsum3 : ∀ (f : Fin 3 → SUNGroup 3 → ℂ),
      (∀ i : Fin 3, Integrable (f i) μG) →
      ∫ u : SUNGroup 3, ∑ i : Fin 3, f i u ∂μG = ∑ i : Fin 3, ∫ u : SUNGroup 3, f i u ∂μG := by
    intro f hf
    have ha1 := integral_add (hf 0) (hf 1)
    have hf01 : Integrable (fun u : SUNGroup 3 => f 0 u + f 1 u) μG := (hf 0).add (hf 1)
    have ha2 := integral_add hf01 (hf 2)
    have hL : ∫ u : SUNGroup 3, ∑ i : Fin 3, f i u ∂μG =
        ∫ u : SUNGroup 3, ((f 0 u + f 1 u) + f 2 u) ∂μG :=
      integral_congr_ae (Filter.Eventually.of_forall fun u => Fin.sum_univ_three (fun i => f i u))
    rw [hL, ha2, ha1, Fin.sum_univ_three]
  have hpair_int : ∀ (r1 r2 : Fin 3),
      ∫ u : SUNGroup 3, (∑ i1 : Fin 3, ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3,
        (u.1 i1 j1 * u.1 i2 j2 * u.1 r1 r2) * (A j1 i1 * A j2 i2 * V r2 r1)) ∂μG =
      (1 / 3 : ℂ) * (adj r1 r2 * V r2 r1) := by
    intro r1 r2
    have hI_j2 : ∀ i1 j1 i2 : Fin 3, Integrable (fun u : SUNGroup 3 =>
        ∑ j2 : Fin 3, (u.1 i1 j1 * u.1 i2 j2 * u.1 r1 r2) * (A j1 i1 * A j2 i2 * V r2 r1)) μG :=
      fun i1 j1 i2 => integrable_finsetSum _ fun j2 _ => hInt i1 j1 i2 j2 r1 r2
    have hI_i2 : ∀ i1 j1 : Fin 3, Integrable (fun u : SUNGroup 3 =>
        ∑ i2 : Fin 3, ∑ j2 : Fin 3, (u.1 i1 j1 * u.1 i2 j2 * u.1 r1 r2) * (A j1 i1 * A j2 i2 * V r2 r1)) μG :=
      fun i1 j1 => integrable_finsetSum _ fun i2 _ => hI_j2 i1 j1 i2
    have hI_j1 : ∀ i1 : Fin 3, Integrable (fun u : SUNGroup 3 =>
        ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3, (u.1 i1 j1 * u.1 i2 j2 * u.1 r1 r2) * (A j1 i1 * A j2 i2 * V r2 r1)) μG :=
      fun i1 => integrable_finsetSum _ fun j1 _ => hI_i2 i1 j1
    rw [hsum3 _ hI_j1]
    have hstep : (∑ i1 : Fin 3, ∫ u : SUNGroup 3, ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3,
          (u.1 i1 j1 * u.1 i2 j2 * u.1 r1 r2) * (A j1 i1 * A j2 i2 * V r2 r1) ∂μG) =
        ∑ i1 : Fin 3, ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3,
          ((1 / 6 : ℂ) * eps i1 i2 r1 * eps j1 j2 r2) * (A j1 i1 * A j2 i2 * V r2 r1) := by
      refine Finset.sum_congr rfl fun i1 _ => ?_
      rw [hsum3 _ (hI_i2 i1)]
      refine Finset.sum_congr rfl fun j1 _ => ?_
      rw [hsum3 _ (hI_j2 i1 j1)]
      refine Finset.sum_congr rfl fun i2 _ => ?_
      rw [hsum3 _ (fun j2 => hInt i1 j1 i2 j2 r1 r2)]
      refine Finset.sum_congr rfl fun j2 _ => ?_
      rw [integral_mul_const]
      exact congrArg (· * (A j1 i1 * A j2 i2 * V r2 r1)) (su3_haar_weingarten_30_f176 i1 i2 r1 j1 j2 r2)
    rw [hstep]
    exact su3_eps_adj_alg_f176 A V r1 r2
  have hexp : ∀ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 2 * Matrix.trace (u.1 * V) =
      ∑ r1 : Fin 3, ∑ r2 : Fin 3, ∑ i1 : Fin 3, ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3,
        (u.1 i1 j1 * u.1 i2 j2 * u.1 r1 r2) * (A j1 i1 * A j2 i2 * V r2 r1) := fun u => by
    have htrM : ∀ M : Matrix (Fin 3) (Fin 3) ℂ, Matrix.trace (u.1 * M) =
        ∑ i : Fin 3, ∑ j : Fin 3, u.1 i j * M j i := fun M => by
      simp [Matrix.trace, Matrix.mul_apply]
    rw [htrM A, htrM V, sq]
    rw [Finset.sum_mul]
    calc _ = ∑ r1 : Fin 3, ∑ r2 : Fin 3, (u.1 r1 r2 * V r2 r1) *
            ((∑ i1 : Fin 3, ∑ j1 : Fin 3, u.1 i1 j1 * A j1 i1) *
             (∑ i2 : Fin 3, ∑ j2 : Fin 3, u.1 i2 j2 * A j2 i2)) := by
          rw [← Finset.sum_mul]
          calc _ = ((∑ i1 : Fin 3, ∑ j1 : Fin 3, u.1 i1 j1 * A j1 i1) *
                  (∑ i2 : Fin 3, ∑ j2 : Fin 3, u.1 i2 j2 * A j2 i2)) *
                  (∑ r1 : Fin 3, ∑ r2 : Fin 3, u.1 r1 r2 * V r2 r1) := by ring
            _ = _ := by
                rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun r1 _ => ?_
                rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun r2 _ => by ring
      _ = _ := by
          refine Finset.sum_congr rfl fun r1 _ => Finset.sum_congr rfl fun r2 _ => ?_
          rw [Finset.sum_mul, Finset.mul_sum]
          refine Finset.sum_congr rfl fun i1 _ => ?_
          rw [Finset.sum_mul, Finset.mul_sum]
          refine Finset.sum_congr rfl fun j1 _ => ?_
          rw [Finset.mul_sum, Finset.mul_sum]
          refine Finset.sum_congr rfl fun i2 _ => ?_
          rw [Finset.mul_sum, Finset.mul_sum]
          exact Finset.sum_congr rfl fun j2 _ => by ring
  rw [integral_congr_ae (Filter.Eventually.of_forall hexp)]
  have hI_outer : ∀ r1 r2 : Fin 3, Integrable (fun u : SUNGroup 3 =>
      ∑ i1 : Fin 3, ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3,
        (u.1 i1 j1 * u.1 i2 j2 * u.1 r1 r2) * (A j1 i1 * A j2 i2 * V r2 r1)) μG :=
    fun r1 r2 => integrable_finsetSum _ fun i1 _ => integrable_finsetSum _ fun j1 _ =>
      integrable_finsetSum _ fun i2 _ => integrable_finsetSum _ fun j2 _ => hInt i1 j1 i2 j2 r1 r2
  rw [hsum3 _ fun r1 => integrable_finsetSum _ fun r2 _ => hI_outer r1 r2]
  have hfin : (∑ r1 : Fin 3, ∫ u : SUNGroup 3, ∑ r2 : Fin 3, ∑ i1 : Fin 3, ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3,
        (u.1 i1 j1 * u.1 i2 j2 * u.1 r1 r2) * (A j1 i1 * A j2 i2 * V r2 r1) ∂μG) =
      ∑ r1 : Fin 3, ∑ r2 : Fin 3, (1 / 3 : ℂ) * (adj r1 r2 * V r2 r1) := by
    refine Finset.sum_congr rfl fun r1 _ => ?_
    rw [hsum3 _ (hI_outer r1)]
    exact Finset.sum_congr rfl fun r2 _ => hpair_int r1 r2
  rw [hfin]
  simp [Matrix.trace, Matrix.mul_apply, Fin.sum_univ_three]; ring

private theorem su3_adj3_trace_norm_le_nine_f176 (W V : SUNGroup 3) :
    let A : Matrix (Fin 3) (Fin 3) ℂ := 1 - W.1
    let adj : Matrix (Fin 3) (Fin 3) ℂ := ![![
      A 1 1 * A 2 2 - A 1 2 * A 2 1,
      -(A 0 1 * A 2 2 - A 0 2 * A 2 1),
      A 0 1 * A 1 2 - A 0 2 * A 1 1], ![
      -(A 1 0 * A 2 2 - A 1 2 * A 2 0),
      A 0 0 * A 2 2 - A 0 2 * A 2 0,
      -(A 0 0 * A 1 2 - A 0 2 * A 1 0)], ![
      A 1 0 * A 2 1 - A 1 1 * A 2 0,
      -(A 0 0 * A 2 1 - A 0 1 * A 2 0),
      A 0 0 * A 1 1 - A 0 1 * A 1 0]]
    ‖Matrix.trace (adj * V.1)‖ ≤ 9 := by
  intro A adj
  have hlagrange : ∀ a0 a1 a2 b0 b1 b2 : ℂ,
      ‖a1 * b2 - a2 * b1‖ ^ 2 + ‖-(a0 * b2 - a2 * b0)‖ ^ 2 + ‖a0 * b1 - a1 * b0‖ ^ 2 ≤
      (‖a0‖ ^ 2 + ‖a1‖ ^ 2 + ‖a2‖ ^ 2) * (‖b0‖ ^ 2 + ‖b1‖ ^ 2 + ‖b2‖ ^ 2) := fun a0 a1 a2 b0 b1 b2 => by
    simp only [norm_neg, Complex.sq_norm, Complex.normSq_apply,
      Complex.sub_re, Complex.sub_im, Complex.mul_re, Complex.mul_im]
    nlinarith [sq_nonneg (a0.re * b0.re + a0.im * b0.im + a1.re * b1.re + a1.im * b1.im + a2.re * b2.re + a2.im * b2.im),
      sq_nonneg (a0.re * b0.im - a0.im * b0.re + a1.re * b1.im - a1.im * b1.re + a2.re * b2.im - a2.im * b2.re)]
  have hcs3 : ∀ x0 x1 x2 y0 y1 y2 : ℂ,
      ‖x0 * y0 + x1 * y1 + x2 * y2‖ ≤
      Real.sqrt (‖x0‖ ^ 2 + ‖x1‖ ^ 2 + ‖x2‖ ^ 2) * Real.sqrt (‖y0‖ ^ 2 + ‖y1‖ ^ 2 + ‖y2‖ ^ 2) := fun x0 x1 x2 y0 y1 y2 => by
    have htri : ‖x0 * y0 + x1 * y1 + x2 * y2‖ ≤ ‖x0‖ * ‖y0‖ + ‖x1‖ * ‖y1‖ + ‖x2‖ * ‖y2‖ := by
      calc _ ≤ ‖x0 * y0 + x1 * y1‖ + ‖x2 * y2‖ := norm_add_le _ _
        _ ≤ (‖x0 * y0‖ + ‖x1 * y1‖) + ‖x2 * y2‖ := add_le_add (norm_add_le _ _) le_rfl
        _ = _ := by simp only [norm_mul]
    have hsq : (‖x0‖ * ‖y0‖ + ‖x1‖ * ‖y1‖ + ‖x2‖ * ‖y2‖) ^ 2 ≤
        (‖x0‖ ^ 2 + ‖x1‖ ^ 2 + ‖x2‖ ^ 2) * (‖y0‖ ^ 2 + ‖y1‖ ^ 2 + ‖y2‖ ^ 2) := by
      nlinarith [sq_nonneg (‖x0‖ * ‖y1‖ - ‖x1‖ * ‖y0‖),
        sq_nonneg (‖x0‖ * ‖y2‖ - ‖x2‖ * ‖y0‖), sq_nonneg (‖x1‖ * ‖y2‖ - ‖x2‖ * ‖y1‖)]
    refine le_trans htri ?_
    rw [← Real.sqrt_mul (by positivity)]
    have := Real.sqrt_le_sqrt hsq
    rwa [Real.sqrt_sq (by positivity)] at this
  have hrowV : ∀ k : Fin 3, ‖V.1 k 0‖ ^ 2 + ‖V.1 k 1‖ ^ 2 + ‖V.1 k 2‖ ^ 2 = 1 := fun k => by
    have hu := (Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp V.2).1)
    have hkk := congrArg Complex.re (congrFun (congrFun hu k) k)
    simp only [Matrix.mul_apply, Fin.sum_univ_three, Matrix.star_eq_conjTranspose,
      Matrix.conjTranspose_apply, Matrix.one_apply_eq, Complex.add_re, Complex.one_re,
      Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im] at hkk
    simp only [Complex.sq_norm, Complex.normSq_apply]; linarith
  let rn0 : ℝ := ‖A 0 0‖ ^ 2 + ‖A 0 1‖ ^ 2 + ‖A 0 2‖ ^ 2
  let rn1 : ℝ := ‖A 1 0‖ ^ 2 + ‖A 1 1‖ ^ 2 + ‖A 1 2‖ ^ 2
  let rn2 : ℝ := ‖A 2 0‖ ^ 2 + ‖A 2 1‖ ^ 2 + ‖A 2 2‖ ^ 2
  have htr_split : Matrix.trace (adj * V.1) =
      (adj 0 0 * V.1 0 0 + adj 1 0 * V.1 0 1 + adj 2 0 * V.1 0 2) +
      (adj 0 1 * V.1 1 0 + adj 1 1 * V.1 1 1 + adj 2 1 * V.1 1 2) +
      (adj 0 2 * V.1 2 0 + adj 1 2 * V.1 2 1 + adj 2 2 * V.1 2 2) := by
    simp [Matrix.trace, Matrix.mul_apply, Fin.sum_univ_three]; ring
  have hb0 : ‖adj 0 0 * V.1 0 0 + adj 1 0 * V.1 0 1 + adj 2 0 * V.1 0 2‖ ≤ Real.sqrt (rn1 * rn2) := by
    have h1 := hcs3 (adj 0 0) (adj 1 0) (adj 2 0) (V.1 0 0) (V.1 0 1) (V.1 0 2)
    rw [hrowV 0, Real.sqrt_one, mul_one] at h1
    have h2 : ‖adj 0 0‖ ^ 2 + ‖adj 1 0‖ ^ 2 + ‖adj 2 0‖ ^ 2 ≤ rn1 * rn2 := by
      have hl := hlagrange (A 1 0) (A 1 1) (A 1 2) (A 2 0) (A 2 1) (A 2 2)
      simp only [adj, rn1, rn2, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons,
        Matrix.cons_val_two, Matrix.tail_cons, norm_neg] at hl ⊢
      linarith
    exact le_trans h1 (Real.sqrt_le_sqrt h2)
  have hb1 : ‖adj 0 1 * V.1 1 0 + adj 1 1 * V.1 1 1 + adj 2 1 * V.1 1 2‖ ≤ Real.sqrt (rn0 * rn2) := by
    have h1 := hcs3 (adj 0 1) (adj 1 1) (adj 2 1) (V.1 1 0) (V.1 1 1) (V.1 1 2)
    rw [hrowV 1, Real.sqrt_one, mul_one] at h1
    have h2 : ‖adj 0 1‖ ^ 2 + ‖adj 1 1‖ ^ 2 + ‖adj 2 1‖ ^ 2 ≤ rn0 * rn2 := by
      have hl := hlagrange (A 0 0) (A 0 1) (A 0 2) (A 2 0) (A 2 1) (A 2 2)
      simp only [adj, rn0, rn2, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons,
        Matrix.cons_val_two, Matrix.tail_cons, norm_neg] at hl ⊢
      linarith
    exact le_trans h1 (Real.sqrt_le_sqrt h2)
  have hb2 : ‖adj 0 2 * V.1 2 0 + adj 1 2 * V.1 2 1 + adj 2 2 * V.1 2 2‖ ≤ Real.sqrt (rn0 * rn1) := by
    have h1 := hcs3 (adj 0 2) (adj 1 2) (adj 2 2) (V.1 2 0) (V.1 2 1) (V.1 2 2)
    rw [hrowV 2, Real.sqrt_one, mul_one] at h1
    have h2 : ‖adj 0 2‖ ^ 2 + ‖adj 1 2‖ ^ 2 + ‖adj 2 2‖ ^ 2 ≤ rn0 * rn1 := by
      have hl := hlagrange (A 0 0) (A 0 1) (A 0 2) (A 1 0) (A 1 1) (A 1 2)
      simp only [adj, rn0, rn1, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons,
        Matrix.cons_val_two, Matrix.tail_cons, norm_neg] at hl ⊢
      linarith
    exact le_trans h1 (Real.sqrt_le_sqrt h2)
  have ham : ∀ x y : ℝ, 0 ≤ x → 0 ≤ y → Real.sqrt (x * y) ≤ (x + y) / 2 := fun x y hx hy => by
    rw [Real.sqrt_le_iff]; constructor <;> [linarith; nlinarith [sq_nonneg (x - y)]]
  have hfrob : rn0 + rn1 + rn2 = 6 * (1 - sunChar 3 W) := by
    have hu := Matrix.mem_unitaryGroup_iff'.mp (Matrix.mem_specialUnitaryGroup_iff.mp W.2).1
    have h00 := congrArg Complex.re (congrFun (congrFun hu 0) 0)
    have h11 := congrArg Complex.re (congrFun (congrFun hu 1) 1)
    have h22 := congrArg Complex.re (congrFun (congrFun hu 2) 2)
    simp only [Matrix.mul_apply, Fin.sum_univ_three, Matrix.star_eq_conjTranspose,
      Matrix.conjTranspose_apply, Matrix.one_apply_eq, Complex.add_re, Complex.one_re,
      Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im] at h00 h11 h22
    have hch := sunChar3_eq_trace_re_f176 W
    simp only [Matrix.trace, Fin.sum_univ_three, Complex.add_re] at hch
    dsimp only [rn0, rn1, rn2, A]
    have h10 : (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 0 = 0 := Matrix.one_apply_ne (by decide)
    have h20 : (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 0 = 0 := Matrix.one_apply_ne (by decide)
    have h01 : (1 : Matrix (Fin 3) (Fin 3) ℂ) 0 1 = 0 := Matrix.one_apply_ne (by decide)
    have h21 : (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 1 = 0 := Matrix.one_apply_ne (by decide)
    have h02 : (1 : Matrix (Fin 3) (Fin 3) ℂ) 0 2 = 0 := Matrix.one_apply_ne (by decide)
    have h12 : (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 2 = 0 := Matrix.one_apply_ne (by decide)
    simp only [Complex.sq_norm, Complex.normSq_apply, Matrix.sub_apply,
      Matrix.one_apply_eq, h10, h20, h01, h21, h02, h12,
      Complex.sub_re, Complex.sub_im, Complex.one_re, Complex.one_im,
      Complex.zero_re, Complex.zero_im]
    have hsumW : (W.1 0 0).re ^ 2 + (W.1 0 0).im ^ 2 + (W.1 1 0).re ^ 2 + (W.1 1 0).im ^ 2 +
        (W.1 2 0).re ^ 2 + (W.1 2 0).im ^ 2 + (W.1 0 1).re ^ 2 + (W.1 0 1).im ^ 2 +
        (W.1 1 1).re ^ 2 + (W.1 1 1).im ^ 2 + (W.1 2 1).re ^ 2 + (W.1 2 1).im ^ 2 +
        (W.1 0 2).re ^ 2 + (W.1 0 2).im ^ 2 + (W.1 1 2).re ^ 2 + (W.1 1 2).im ^ 2 +
        (W.1 2 2).re ^ 2 + (W.1 2 2).im ^ 2 = 3 := by
      linarith [show (W.1 0 0).re ^ 2 + (W.1 0 0).im ^ 2 + (W.1 1 0).re ^ 2 + (W.1 1 0).im ^ 2 +
          (W.1 2 0).re ^ 2 + (W.1 2 0).im ^ 2 = 1 by linear_combination h00,
        show (W.1 0 1).re ^ 2 + (W.1 0 1).im ^ 2 + (W.1 1 1).re ^ 2 + (W.1 1 1).im ^ 2 +
          (W.1 2 1).re ^ 2 + (W.1 2 1).im ^ 2 = 1 by linear_combination h11,
        show (W.1 0 2).re ^ 2 + (W.1 0 2).im ^ 2 + (W.1 1 2).re ^ 2 + (W.1 1 2).im ^ 2 +
          (W.1 2 2).re ^ 2 + (W.1 2 2).im ^ 2 = 1 by linear_combination h22]
    simp only [Matrix.diag_apply] at hch
    linear_combination hsumW + 6 * hch
  have hchi_lb : -(1 / 2 : ℝ) ≤ sunChar 3 W := (su3_char_lower_bound_neg_half_and_sharp_diam.1 W).1
  calc ‖Matrix.trace (adj * V.1)‖
      ≤ Real.sqrt (rn1 * rn2) + Real.sqrt (rn0 * rn2) + Real.sqrt (rn0 * rn1) := by
        rw [htr_split]
        exact le_trans (norm_add_le _ _) (add_le_add (le_trans (norm_add_le _ _) (add_le_add hb0 hb1)) hb2)
    _ ≤ (rn1 + rn2) / 2 + (rn0 + rn2) / 2 + (rn0 + rn1) / 2 :=
        add_le_add (add_le_add (ham _ _ (by positivity) (by positivity))
          (ham _ _ (by positivity) (by positivity))) (ham _ _ (by positivity) (by positivity))
    _ = rn0 + rn1 + rn2 := by ring
    _ = 6 * (1 - sunChar 3 W) := hfrob
    _ ≤ 9 := by linarith

private theorem su3_haar_char_diff_sq_mul_char_le_f176 (W₁ W₂ W₃ : SUNGroup 3) :
    let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    |∫ u : SUNGroup 3, (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 2 * sunChar 3 (u * W₃) ∂μG| ≤ (1 / 36 : ℝ) := by
  intro μG
  haveI : μG.IsMulRightInvariant := su3_haar_right_inv_f176
  let W' : SUNGroup 3 := W₁⁻¹ * W₂
  let V' : SUNGroup 3 := W₁⁻¹ * W₃
  have hshift' : ∫ u : SUNGroup 3, (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 2 * sunChar 3 (u * W₃) ∂μG =
      ∫ u : SUNGroup 3, (sunChar 3 u - sunChar 3 (u * W')) ^ 2 * sunChar 3 (u * V') ∂μG := by
    rw [← integral_mul_right_eq_self (μ := μG)
      (fun u : SUNGroup 3 => (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 2 * sunChar 3 (u * W₃)) W₁⁻¹]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have e1 : u * W₁⁻¹ * W₁ = u := by group
    have e2 : u * W₁⁻¹ * W₂ = u * W' := by dsimp [W']; group
    have e3 : u * W₁⁻¹ * W₃ = u * V' := by dsimp [V']; group
    dsimp only; rw [e1, e2, e3]
  rw [hshift']
  let A : Matrix (Fin 3) (Fin 3) ℂ := 1 - W'.1
  have hmid0 : ∫ u : SUNGroup 3,
      Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V'.1) ∂μG = 0 := by
    obtain ⟨Z, hZ_eq, _, _⟩ := su3_center_omega_f176
    let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
    have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
    have hω_norm : ω * star ω = 1 := by
      apply Complex.ext
      · simp only [ω, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]; nlinarith [hsq3]
      · simp only [ω, Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]; ring
    have hsh : ∫ u : SUNGroup 3,
        Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V'.1) ∂μG =
        ω * ∫ u : SUNGroup 3,
        Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V'.1) ∂μG := by
      have hinv := integral_mul_left_eq_self (μ := μG)
        (fun u : SUNGroup 3 => Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V'.1)) Z
      rw [← integral_const_mul, ← hinv]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      have htr : ∀ M : Matrix (Fin 3) (Fin 3) ℂ, Matrix.trace ((Z * u).1 * M) = ω * Matrix.trace (u.1 * M) := fun M => by
        change Matrix.trace (Z.1 * u.1 * M) = _
        rw [hZ_eq, Matrix.smul_mul, Matrix.smul_mul, one_mul, Matrix.trace_smul, smul_eq_mul]
      change Matrix.trace ((Z * u).1 * A) * star (Matrix.trace ((Z * u).1 * A)) * Matrix.trace ((Z * u).1 * V'.1) =
        ω * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V'.1))
      rw [htr A, htr V'.1, star_mul']
      have hωs : ω * star ω * ω = ω := by rw [hω_norm, one_mul]
      calc (ω * Matrix.trace (u.1 * A)) * (star ω * star (Matrix.trace (u.1 * A))) * (ω * Matrix.trace (u.1 * V'.1))
          = (ω * star ω * ω) * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V'.1)) := by ring
        _ = ω * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V'.1)) := by rw [hωs]
    have hne : (1 - ω : ℂ) ≠ 0 := by
      intro h; have := congrArg Complex.re h; simp [ω] at this; norm_num at this
    exact (mul_eq_zero.mp (by linear_combination hsh : (1 - ω) * _ = 0)).resolve_left hne
  have hre_pt : ∀ u : SUNGroup 3,
      (sunChar 3 u - sunChar 3 (u * W')) ^ 2 * sunChar 3 (u * V') =
      (1 / 108 : ℝ) * ((Matrix.trace (u.1 * A) ^ 2 * Matrix.trace (u.1 * V'.1)).re +
        (Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * V'.1))).re +
        2 * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V'.1)).re) := fun u => by
    have htrA : Matrix.trace (u.1 * A) = Matrix.trace u.1 - Matrix.trace (u.1 * W'.1) := by
      dsimp [A]; rw [Matrix.mul_sub, Matrix.mul_one, Matrix.trace_sub]
    have hre_d : sunChar 3 u - sunChar 3 (u * W') = (1 / 3 : ℝ) * (Matrix.trace (u.1 * A)).re := by
      rw [sunChar3_eq_trace_re_f176 u, sunChar3_eq_trace_re_f176 (u * W'), htrA, Complex.sub_re]
      change (1 / 3 : ℝ) * (Matrix.trace u.1).re - (1 / 3 : ℝ) * (Matrix.trace (u.1 * W'.1)).re = _
      ring
    have hre_v : sunChar 3 (u * V') = (1 / 3 : ℝ) * (Matrix.trace (u.1 * V'.1)).re :=
      sunChar3_eq_trace_re_f176 (u * V')
    rw [hre_d, hre_v]
    simp only [Complex.star_def, Complex.mul_re, Complex.mul_im, Complex.conj_re, Complex.conj_im, sq]
    generalize Matrix.trace (u.1 * A) = z; generalize Matrix.trace (u.1 * V'.1) = w
    ring
  have hce : ∀ a b : Fin 3, Continuous (fun u : SUNGroup 3 => u.1 a b) := fun a b =>
    (continuous_apply b).comp ((continuous_apply a).comp continuous_subtype_val)
  have hct : ∀ M : Matrix (Fin 3) (Fin 3) ℂ, Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * M)) := fun M => by
    have hc : Continuous (fun u : SUNGroup 3 => ∑ i : Fin 3, ∑ j : Fin 3, u.1 i j * M j i) :=
      continuous_finsetSum Finset.univ (f := fun (i : Fin 3) (u : SUNGroup 3) => ∑ j : Fin 3, u.1 i j * M j i) fun i _ =>
        continuous_finsetSum Finset.univ (f := fun (j : Fin 3) (u : SUNGroup 3) => u.1 i j * M j i) fun j _ =>
          (hce i j).mul continuous_const
    exact hc.congr fun u => by simp [Matrix.trace, Matrix.mul_apply]
  have hIntC : ∀ f : SUNGroup 3 → ℂ, Continuous f → Integrable f μG := fun _ hf =>
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hf1_c : Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * A) ^ 2 * Matrix.trace (u.1 * V'.1)) :=
    ((hct A).pow 2).mul (hct V'.1)
  have hf2_c : Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * V'.1))) :=
    ((hct A).pow 2).mul (continuous_star.comp (hct V'.1))
  have hf3_c : Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V'.1)) :=
    ((hct A).mul (continuous_star.comp (hct A))).mul (hct V'.1)
  have hre1_i : Integrable (fun u : SUNGroup 3 => (Matrix.trace (u.1 * A) ^ 2 * Matrix.trace (u.1 * V'.1)).re) μG :=
    (Complex.continuous_re.comp hf1_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hre2_i : Integrable (fun u : SUNGroup 3 => (Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * V'.1))).re) μG :=
    (Complex.continuous_re.comp hf2_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hre3_i : Integrable (fun u : SUNGroup 3 => (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V'.1)).re) μG :=
    (Complex.continuous_re.comp hf3_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hre12_i : Integrable (fun u : SUNGroup 3 => (Matrix.trace (u.1 * A) ^ 2 * Matrix.trace (u.1 * V'.1)).re +
      (Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * V'.1))).re) μG :=
    ((Complex.continuous_re.comp hf1_c).add (Complex.continuous_re.comp hf2_c)).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hre3s_i : Integrable (fun u : SUNGroup 3 => 2 * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V'.1)).re) μG :=
    (continuous_const.mul (Complex.continuous_re.comp hf3_c)).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hre_int : ∀ f : SUNGroup 3 → ℂ, Integrable f μG → ∫ u : SUNGroup 3, (f u).re ∂μG = (∫ u : SUNGroup 3, f u ∂μG).re :=
    fun f hf => Complex.reCLM.integral_comp_comm hf
  rw [integral_congr_ae (Filter.Eventually.of_forall hre_pt), integral_const_mul,
      integral_add hre12_i hre3s_i, integral_add hre1_i hre2_i, integral_const_mul,
      hre_int _ (hIntC _ hf1_c), hre_int _ (hIntC _ hf2_c), hre_int _ (hIntC _ hf3_c),
      su3_haar_tr2_tr_vanish_mixed_f176 A V'.1, hmid0,
      Complex.zero_re, mul_zero, add_zero, add_zero,
      su3_haar_tr2_tr_eq_adj_f176 A V'.1]
  have hnorm_bd := su3_adj3_trace_norm_le_nine_f176 W' V'
  rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 108)]
  have h1 : ∀ z : ℂ, ‖z‖ ≤ 9 → (1 / 108 : ℝ) * |((1 / 3 : ℂ) * z).re| ≤ 1 / 36 := fun z hz => by
    have ha : |((1 / 3 : ℂ) * z).re| ≤ ‖(1 / 3 : ℂ) * z‖ := Complex.abs_re_le_norm _
    have hb : ‖(1 / 3 : ℂ) * z‖ ≤ (1 / 3 : ℝ) * 9 := by
      rw [norm_mul, show ‖(1 / 3 : ℂ)‖ = (1 / 3 : ℝ) by norm_num]
      exact mul_le_mul_of_nonneg_left hz (by norm_num)
    linarith
  exact h1 _ hnorm_bd

private theorem su3_adj3_shared_trace_re_le_nine_f176 (W : SUNGroup 3) :
    |(Matrix.trace (Matrix.adjugate (1 - W.1) * (1 + W.1))).re| ≤ 9 := by
  have hdet : W.1.det = 1 := W.2.2
  have hadj_w : Matrix.adjugate W.1 = star W.1 := by
    have h1 : W.1 * Matrix.adjugate W.1 = 1 := by rw [Matrix.mul_adjugate, hdet, one_smul]
    have hsw : star W.1 * W.1 = 1 :=
      (Matrix.mem_unitaryGroup_iff'.mp W.2.1)
    calc Matrix.adjugate W.1 = (star W.1 * W.1) * Matrix.adjugate W.1 := by rw [hsw, one_mul]
      _ = star W.1 * (W.1 * Matrix.adjugate W.1) := by rw [Matrix.mul_assoc]
      _ = star W.1 := by rw [h1, mul_one]
  have hsum_eq : Matrix.trace (Matrix.adjugate (1 - W.1) * (1 + W.1)) =
      2 * Matrix.trace (Matrix.adjugate (1 - W.1)) - 3 * (1 - W.1).det := by
    have hsp : (1 + W.1 : Matrix (Fin 3) (Fin 3) ℂ) = (2 : ℂ) • 1 - (1 - W.1) := by
      ext i j; simp; ring
    rw [hsp, mul_sub, Matrix.mul_smul, mul_one, Matrix.adjugate_mul,
        Matrix.trace_sub, Matrix.trace_smul, Matrix.trace_smul, Matrix.trace_one,
        Fintype.card_fin]
    simp [smul_eq_mul]; ring
  have htr_eq : (Matrix.trace (Matrix.adjugate (1 - W.1) * (1 + W.1))).re =
      6 * (1 - sunChar 3 W) := by
    rw [hsum_eq]
    have htr_adj : Matrix.trace (Matrix.adjugate (1 - W.1)) =
        3 - 2 * Matrix.trace W.1 + Matrix.trace (Matrix.adjugate W.1) := by
      simp only [Matrix.trace, Matrix.diag, Fin.sum_univ_three, Matrix.adjugate_fin_three,
                 Matrix.sub_apply, Matrix.one_apply]
      norm_num [Fin.ext_iff]; ring
    have hdet_iw : (1 - W.1).det =
        1 - Matrix.trace W.1 + Matrix.trace (Matrix.adjugate W.1) - W.1.det := by
      simp only [Matrix.det_fin_three, Matrix.trace, Matrix.diag, Fin.sum_univ_three,
                 Matrix.adjugate_fin_three, Matrix.sub_apply, Matrix.one_apply]
      norm_num [Fin.ext_iff]; ring
    rw [htr_adj, hdet_iw, hdet, hadj_w]
    have htr_star : (Matrix.trace (star W.1)).re = (Matrix.trace W.1).re := by
      simp only [Matrix.trace, Matrix.diag, Matrix.star_apply, Fin.sum_univ_three,
                 Complex.add_re, Complex.star_def, Complex.conj_re]
    rw [sunChar3_eq_trace_re_f176 W]
    simp only [Complex.sub_re, Complex.mul_re, Complex.re_ofNat, Complex.im_ofNat,
               Complex.add_re, Complex.one_re, zero_mul, sub_zero, htr_star]
    ring
  rw [htr_eq]
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 4 (0 : ℝ) 1 (le_refl 0) one_pos
  have hle1 : sunChar 3 W ≤ 1 := (abs_le.mp (h265.2.2.1 W).1).2
  have hge : -(1 / 2 : ℝ) ≤ sunChar 3 W := (su3_char_lower_bound_neg_half_and_sharp_diam.1 W).1
  rw [abs_le]; constructor <;> linarith

private theorem su3_haar_char_diff_sq_mul_avg_le_f176 (W₁ W₂ : SUNGroup 3) :
    let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    |∫ u : SUNGroup 3, (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 2 *
      ((sunChar 3 (u * W₁) + sunChar 3 (u * W₂)) / 2) ∂μG| ≤ (1 / 72 : ℝ) := by
  intro μG
  haveI : μG.IsMulRightInvariant := su3_haar_right_inv_f176
  let W' : SUNGroup 3 := W₁⁻¹ * W₂
  have hshift' : ∫ u : SUNGroup 3, (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 2 *
        ((sunChar 3 (u * W₁) + sunChar 3 (u * W₂)) / 2) ∂μG =
      ∫ u : SUNGroup 3, (sunChar 3 u - sunChar 3 (u * W')) ^ 2 *
        ((sunChar 3 u + sunChar 3 (u * W')) / 2) ∂μG := by
    rw [← integral_mul_right_eq_self (μ := μG)
      (fun u : SUNGroup 3 => (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 2 *
        ((sunChar 3 (u * W₁) + sunChar 3 (u * W₂)) / 2)) W₁⁻¹]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have e1 : u * W₁⁻¹ * W₁ = u := by group
    have e2 : u * W₁⁻¹ * W₂ = u * W' := by dsimp [W']; group
    dsimp only; rw [e1, e2]
  rw [hshift']
  let A : Matrix (Fin 3) (Fin 3) ℂ := 1 - W'.1
  let B : Matrix (Fin 3) (Fin 3) ℂ := 1 + W'.1
  have hmid0 : ∫ u : SUNGroup 3,
      Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * B) ∂μG = 0 := by
    obtain ⟨Z, hZ_eq, _, _⟩ := su3_center_omega_f176
    let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
    have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
    have hω_norm : ω * star ω = 1 := by
      apply Complex.ext
      · simp only [ω, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]; nlinarith [hsq3]
      · simp only [ω, Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]; ring
    have hsh : ∫ u : SUNGroup 3,
        Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * B) ∂μG =
        ω * ∫ u : SUNGroup 3,
        Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * B) ∂μG := by
      have hinv := integral_mul_left_eq_self (μ := μG)
        (fun u : SUNGroup 3 => Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * B)) Z
      rw [← integral_const_mul, ← hinv]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      have htr : ∀ M : Matrix (Fin 3) (Fin 3) ℂ, Matrix.trace ((Z * u).1 * M) = ω * Matrix.trace (u.1 * M) := fun M => by
        change Matrix.trace (Z.1 * u.1 * M) = _
        rw [hZ_eq, Matrix.smul_mul, Matrix.smul_mul, one_mul, Matrix.trace_smul, smul_eq_mul]
      change Matrix.trace ((Z * u).1 * A) * star (Matrix.trace ((Z * u).1 * A)) * Matrix.trace ((Z * u).1 * B) =
        ω * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * B))
      rw [htr A, htr B, star_mul']
      have hωs : ω * star ω * ω = ω := by rw [hω_norm, one_mul]
      calc (ω * Matrix.trace (u.1 * A)) * (star ω * star (Matrix.trace (u.1 * A))) * (ω * Matrix.trace (u.1 * B))
          = (ω * star ω * ω) * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * B)) := by ring
        _ = ω * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * B)) := by rw [hωs]
    have hne : (1 - ω : ℂ) ≠ 0 := by
      intro h; have := congrArg Complex.re h; simp [ω] at this; norm_num at this
    exact (mul_eq_zero.mp (by linear_combination hsh : (1 - ω) * _ = 0)).resolve_left hne
  have hre_pt : ∀ u : SUNGroup 3,
      (sunChar 3 u - sunChar 3 (u * W')) ^ 2 * ((sunChar 3 u + sunChar 3 (u * W')) / 2) =
      (1 / 216 : ℝ) * ((Matrix.trace (u.1 * A) ^ 2 * Matrix.trace (u.1 * B)).re +
        (Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * B))).re +
        2 * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * B)).re) := fun u => by
    have htrA : Matrix.trace (u.1 * A) = Matrix.trace u.1 - Matrix.trace (u.1 * W'.1) := by
      dsimp [A]; rw [Matrix.mul_sub, Matrix.mul_one, Matrix.trace_sub]
    have htrB : Matrix.trace (u.1 * B) = Matrix.trace u.1 + Matrix.trace (u.1 * W'.1) := by
      dsimp [B]; rw [Matrix.mul_add, Matrix.mul_one, Matrix.trace_add]
    have hre_d : sunChar 3 u - sunChar 3 (u * W') = (1 / 3 : ℝ) * (Matrix.trace (u.1 * A)).re := by
      rw [sunChar3_eq_trace_re_f176 u, sunChar3_eq_trace_re_f176 (u * W'), htrA, Complex.sub_re]
      change (1 / 3 : ℝ) * (Matrix.trace u.1).re - (1 / 3 : ℝ) * (Matrix.trace (u.1 * W'.1)).re = _
      ring
    have hre_b : sunChar 3 u + sunChar 3 (u * W') = (1 / 3 : ℝ) * (Matrix.trace (u.1 * B)).re := by
      rw [sunChar3_eq_trace_re_f176 u, sunChar3_eq_trace_re_f176 (u * W'), htrB, Complex.add_re]
      change (1 / 3 : ℝ) * (Matrix.trace u.1).re + (1 / 3 : ℝ) * (Matrix.trace (u.1 * W'.1)).re = _
      ring
    rw [hre_d, hre_b]
    simp only [Complex.star_def, Complex.mul_re, Complex.mul_im, Complex.conj_re, Complex.conj_im, sq]
    generalize Matrix.trace (u.1 * A) = z; generalize Matrix.trace (u.1 * B) = w
    ring
  have hce : ∀ a b : Fin 3, Continuous (fun u : SUNGroup 3 => u.1 a b) := fun a b =>
    (continuous_apply b).comp ((continuous_apply a).comp continuous_subtype_val)
  have hct : ∀ M : Matrix (Fin 3) (Fin 3) ℂ, Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * M)) := fun M => by
    have hc : Continuous (fun u : SUNGroup 3 => ∑ i : Fin 3, ∑ j : Fin 3, u.1 i j * M j i) :=
      continuous_finsetSum Finset.univ (f := fun (i : Fin 3) (u : SUNGroup 3) => ∑ j : Fin 3, u.1 i j * M j i) fun i _ =>
        continuous_finsetSum Finset.univ (f := fun (j : Fin 3) (u : SUNGroup 3) => u.1 i j * M j i) fun j _ =>
          (hce i j).mul continuous_const
    exact hc.congr fun u => by simp [Matrix.trace, Matrix.mul_apply]
  have hIntC : ∀ f : SUNGroup 3 → ℂ, Continuous f → Integrable f μG := fun _ hf =>
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hf1_c : Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * A) ^ 2 * Matrix.trace (u.1 * B)) :=
    ((hct A).pow 2).mul (hct B)
  have hf2_c : Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * B))) :=
    ((hct A).pow 2).mul (continuous_star.comp (hct B))
  have hf3_c : Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * B)) :=
    ((hct A).mul (continuous_star.comp (hct A))).mul (hct B)
  have hre1_i : Integrable (fun u : SUNGroup 3 => (Matrix.trace (u.1 * A) ^ 2 * Matrix.trace (u.1 * B)).re) μG :=
    (Complex.continuous_re.comp hf1_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hre2_i : Integrable (fun u : SUNGroup 3 => (Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * B))).re) μG :=
    (Complex.continuous_re.comp hf2_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hre3_i : Integrable (fun u : SUNGroup 3 => (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * B)).re) μG :=
    (Complex.continuous_re.comp hf3_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hre12_i : Integrable (fun u : SUNGroup 3 => (Matrix.trace (u.1 * A) ^ 2 * Matrix.trace (u.1 * B)).re +
      (Matrix.trace (u.1 * A) ^ 2 * star (Matrix.trace (u.1 * B))).re) μG :=
    ((Complex.continuous_re.comp hf1_c).add (Complex.continuous_re.comp hf2_c)).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hre3s_i : Integrable (fun u : SUNGroup 3 => 2 * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * B)).re) μG :=
    (continuous_const.mul (Complex.continuous_re.comp hf3_c)).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hre_int : ∀ f : SUNGroup 3 → ℂ, Integrable f μG → ∫ u : SUNGroup 3, (f u).re ∂μG = (∫ u : SUNGroup 3, f u ∂μG).re :=
    fun f hf => Complex.reCLM.integral_comp_comm hf
  rw [integral_congr_ae (Filter.Eventually.of_forall hre_pt), integral_const_mul,
      integral_add hre12_i hre3s_i, integral_add hre1_i hre2_i, integral_const_mul,
      hre_int _ (hIntC _ hf1_c), hre_int _ (hIntC _ hf2_c), hre_int _ (hIntC _ hf3_c),
      su3_haar_tr2_tr_vanish_mixed_f176 A B, hmid0,
      Complex.zero_re, mul_zero, add_zero, add_zero,
      su3_haar_tr2_tr_eq_adj_f176 A B]
  have hbd := su3_adj3_shared_trace_re_le_nine_f176 W'
  rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 216)]
  have hmul_re : ∀ z : ℂ, ((1 / 3 : ℂ) * z).re = (1 / 3 : ℝ) * z.re := fun z => by
    have h13 : (1 / 3 : ℂ).re = (1 / 3 : ℝ) ∧ (1 / 3 : ℂ).im = 0 := by
      constructor <;> norm_num
    rw [Complex.mul_re, h13.1, h13.2, zero_mul, sub_zero]
  rw [hmul_re, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 3)]
  have hadj_eq : (![![
      A 1 1 * A 2 2 - A 1 2 * A 2 1,
      -(A 0 1 * A 2 2 - A 0 2 * A 2 1),
      A 0 1 * A 1 2 - A 0 2 * A 1 1], ![
      -(A 1 0 * A 2 2 - A 1 2 * A 2 0),
      A 0 0 * A 2 2 - A 0 2 * A 2 0,
      -(A 0 0 * A 1 2 - A 0 2 * A 1 0)], ![
      A 1 0 * A 2 1 - A 1 1 * A 2 0,
      -(A 0 0 * A 2 1 - A 0 1 * A 2 0),
      A 0 0 * A 1 1 - A 0 1 * A 1 0]] : Matrix (Fin 3) (Fin 3) ℂ) = Matrix.adjugate A := by
    ext i j
    fin_cases i <;> fin_cases j <;> simp [Matrix.adjugate_fin_three] <;> ring
  rw [hadj_eq]
  have hre9 : |(Matrix.trace (Matrix.adjugate A * B)).re| ≤ 9 := hbd
  calc (1 / 216 : ℝ) * ((1 / 3 : ℝ) * |(Matrix.trace (Matrix.adjugate A * B)).re|)
      ≤ (1 / 216 : ℝ) * ((1 / 3 : ℝ) * 9) := by gcongr
    _ = 1 / 72 := by norm_num

private theorem linkDirD4_neg_f176 (L : ℕ) [NeZero L] (hEven : Even L)
    (ω : GaugeFieldD4 L (SUNGroup 3)) (u : SiteD4 L) (r : Fin 24) :
    linkDirD4 L hEven ω (shiftSiteD4 L hEven u r) (negRootD4 r) =
      (linkDirD4 L hEven ω u r)⁻¹ := by
  have hback : shiftSiteD4 L hEven (shiftSiteD4 L hEven u r) (negRootD4 r) = u :=
    shiftSiteD4_neg_cancel L hEven u r
  unfold linkDirD4
  by_cases h : r.val < 12
  · have hn : ¬ (negRootD4 r).val < 12 := by
      unfold negRootD4; dsimp only
      rw [Nat.mod_eq_of_lt (Nat.add_lt_add_right h 12)]; intro hc; linarith
    simp only [h, hn, ↓reduceDIte]
    have hfin : (⟨(negRootD4 r).val - 12,
        Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt hn) (by simp [show (negRootD4 r).val < 12 + 12 from (negRootD4 r).isLt])⟩ : Fin 12) =
        ⟨r.val, h⟩ := by
      apply Fin.ext; unfold negRootD4; dsimp only
      rw [Nat.mod_eq_of_lt (Nat.add_lt_add_right h 12)]; exact Nat.add_sub_cancel r.val 12
    congr 1; congr 1; exact Prod.ext hback hfin
  · have hn : (negRootD4 r).val < 12 := by
      unfold negRootD4; dsimp only
      have hr24 := r.isLt
      have hge : 12 ≤ r.val := Nat.le_of_not_lt h
      have hsub : r.val - 12 + 12 = r.val := Nat.sub_add_cancel hge
      have hadd : r.val + 12 = (r.val - 12) + 24 := by linarith
      have hlt24 : r.val - 12 < 24 := by linarith
      have heq : (r.val + 12) % 24 = r.val - 12 := by
        rw [hadd, Nat.add_mod_right, Nat.mod_eq_of_lt hlt24]
      rw [heq]; linarith
    simp only [h, hn, ↓reduceDIte, inv_inv]
    have hfin : (⟨(negRootD4 r).val, hn⟩ : Fin 12) =
        ⟨r.val - 12, Nat.sub_lt_left_of_lt_add (Nat.le_of_not_lt h) (by simp [show r.val < 12 + 12 from r.isLt])⟩ := by
      apply Fin.ext; unfold negRootD4; dsimp only
      have hr24 := r.isLt; have hge := Nat.le_of_not_lt h
      have hsub : r.val - 12 + 12 = r.val := Nat.sub_add_cancel hge
      have hadd : r.val + 12 = (r.val - 12) + 24 := by linarith
      have hlt24 : r.val - 12 < 24 := by linarith
      rw [hadd, Nat.add_mod_right, Nat.mod_eq_of_lt hlt24]
    congr 1; exact Prod.ext rfl hfin

private theorem perm6_tri_char_f176 {α : Type*} [DecidableEq α]
    (lk : α → α → SUNGroup 3)
    (hcyc : ∀ a b c : α, sunChar 3 (lk a b * lk b c * lk c a) = sunChar 3 (lk b c * lk c a * lk a b))
    (hrev : ∀ a b c : α, sunChar 3 (lk a c * lk c b * lk b a) = sunChar 3 (lk a b * lk b c * lk c a))
    (a b c a' b' c' : α)
    (ha : a' ∈ ({a, b, c} : Finset α))
    (hb : b' ∈ ({a, b, c} : Finset α))
    (hc : c' ∈ ({a, b, c} : Finset α))
    (hab : a' ≠ b') (hac : a' ≠ c') (hbc : b' ≠ c') :
    sunChar 3 (lk a b * lk b c * lk c a) = sunChar 3 (lk a' b' * lk b' c' * lk c' a') := by
  simp only [Finset.mem_insert, Finset.mem_singleton] at ha hb hc
  rcases ha with rfl | rfl | rfl
  · rcases hb with hb | hb | hb
    · exact absurd hb.symm hab
    · rcases hc with hc | hc | hc
      · exact absurd hc.symm hac
      · exact absurd (hb.trans hc.symm) hbc
      · rw [hb, hc]
    · rcases hc with hc | hc | hc
      · exact absurd hc.symm hac
      · rw [hb, hc]; exact (hrev _ _ _).symm
      · exact absurd (hb.trans hc.symm) hbc
  · rcases hb with hb | hb | hb
    · rcases hc with hc | hc | hc
      · exact absurd (hb.trans hc.symm) hbc
      · exact absurd hc.symm hac
      · rw [hb, hc]; exact ((hcyc _ _ _).trans (hrev _ _ _)).symm
    · exact absurd hb.symm hab
    · rcases hc with hc | hc | hc
      · rw [hb, hc]; exact hcyc _ _ _
      · exact absurd hc.symm hac
      · exact absurd (hb.trans hc.symm) hbc
  · rcases hb with hb | hb | hb
    · rcases hc with hc | hc | hc
      · exact absurd (hb.trans hc.symm) hbc
      · rw [hb, hc]; exact (hcyc _ _ _).trans (hcyc _ _ _)
      · exact absurd hc.symm hac
    · rcases hc with hc | hc | hc
      · rw [hb, hc]; exact (((hcyc _ _ _).trans (hcyc _ _ _)).trans (hrev _ _ _)).symm
      · exact absurd (hb.trans hc.symm) hbc
      · exact absurd hc.symm hac
    · exact absurd hb.symm hab

private theorem triHolonomyD4_char_eq_of_shared_edges_f176
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (e e' : SiteD4 L × Fin 12) (hne : e ≠ e')
    (p₁ p₂ : SiteD4 L × Fin 96)
    (h1e : edgeInTriD4 L hEven e p₁.1 p₁.2 = true) (h1e' : edgeInTriD4 L hEven e' p₁.1 p₁.2 = true)
    (h2e : edgeInTriD4 L hEven e p₂.1 p₂.2 = true) (h2e' : edgeInTriD4 L hEven e' p₂.1 p₂.2 = true)
    (ω : GaugeFieldD4 L (SUNGroup 3)) :
    sunChar 3 (triHolonomyD4 L hEven ω p₁.1 p₁.2) =
      sunChar 3 (triHolonomyD4 L hEven ω p₂.1 p₂.2) := by
  let lk : SiteD4 L → SiteD4 L → SUNGroup 3 := fun u v =>
    if h : ∃ r : Fin 24, shiftSiteD4 L hEven u r = v then
      linkDirD4 L hEven ω u h.choose
    else 1
  have hlk_shift : ∀ (u : SiteD4 L) (r : Fin 24), lk u (shiftSiteD4 L hEven u r) = linkDirD4 L hEven ω u r := by
    intro u r
    have hex : ∃ r' : Fin 24, shiftSiteD4 L hEven u r' = shiftSiteD4 L hEven u r := ⟨r, rfl⟩
    dsimp only [lk]; rw [dif_pos hex]
    rw [shiftSiteD4_inj_f176 L hEven hL4 u hex.choose r hex.choose_spec]
  have hlk_sym : ∀ (u v : SiteD4 L), lk v u = (lk u v)⁻¹ := by
    intro u v
    by_cases h : ∃ r : Fin 24, shiftSiteD4 L hEven u r = v
    · obtain ⟨r, hr⟩ := h
      have hback : shiftSiteD4 L hEven v (negRootD4 r) = u := hr ▸ shiftSiteD4_neg_cancel L hEven u r
      calc lk v u = lk (shiftSiteD4 L hEven u r) (shiftSiteD4 L hEven (shiftSiteD4 L hEven u r) (negRootD4 r)) := by
              rw [hr, hback]
        _ = linkDirD4 L hEven ω (shiftSiteD4 L hEven u r) (negRootD4 r) := hlk_shift _ _
        _ = (linkDirD4 L hEven ω u r)⁻¹ := linkDirD4_neg_f176 L hEven ω u r
        _ = (lk u v)⁻¹ := by rw [← hr, hlk_shift]
    · have h' : ¬ ∃ r : Fin 24, shiftSiteD4 L hEven v r = u := fun ⟨r, hr⟩ =>
        h ⟨negRootD4 r, hr ▸ shiftSiteD4_neg_cancel L hEven v r⟩
      dsimp only [lk]; rw [dif_neg h, dif_neg h', inv_one]
  have hcyc : ∀ a b c : SiteD4 L,
      sunChar 3 (lk a b * lk b c * lk c a) = sunChar 3 (lk b c * lk c a * lk a b) := fun a b c => by
    rw [mul_assoc, sunChar3_mul_comm_f176, mul_assoc]
  have hrev : ∀ a b c : SiteD4 L,
      sunChar 3 (lk a c * lk c b * lk b a) = sunChar 3 (lk a b * lk b c * lk c a) := fun a b c => by
    have hinv : (lk a b * lk b c * lk c a)⁻¹ = lk a c * lk c b * lk b a := by
      rw [mul_inv_rev, mul_inv_rev, ← hlk_sym c a, ← hlk_sym b c, ← hlk_sym a b, ← mul_assoc]
    rw [← hinv, sunChar3_inv_f176]
  have htri_eq : ∀ (x : SiteD4 L) (t : Fin 96),
      triHolonomyD4 L hEven ω x t =
      lk x (shiftSiteD4 L hEven x (tri96 t).1) *
      lk (shiftSiteD4 L hEven x (tri96 t).1) (shiftSiteD4 L hEven x (tri96 t).2.1) *
      lk (shiftSiteD4 L hEven x (tri96 t).2.1) x := by
    intro x t; unfold triHolonomyD4
    cases htr : tri96 t with | mk a bc => cases bc with | mk b c =>
      have hcl : shiftSiteD4 L hEven (shiftSiteD4 L hEven x a) c = shiftSiteD4 L hEven x b := by
        simpa only [htr] using shiftSiteD4_tri_closes L hEven x t
      change linkDirD4 L hEven ω x a * linkDirD4 L hEven ω (shiftSiteD4 L hEven x a) c *
          (linkDirD4 L hEven ω x b)⁻¹ =
        lk x (shiftSiteD4 L hEven x a) *
          lk (shiftSiteD4 L hEven x a) (shiftSiteD4 L hEven x b) *
          lk (shiftSiteD4 L hEven x b) x
      rw [hlk_shift x a, ← hcl, hlk_shift (shiftSiteD4 L hEven x a) c, hcl,
          hlk_sym x (shiftSiteD4 L hEven x b), hlk_shift x b]
  have hsh_ne : ∀ (y : SiteD4 L) (k : Fin 24), shiftSiteD4 L hEven y k ≠ y := by
    intro y k heq
    have hne_zero : ∀ k0 : Fin 24, ∃ μ : Fin 4, rootD4 k0 μ ≠ 0 := by decide
    have hbd : ∀ (k0 : Fin 24) (μ : Fin 4), -1 ≤ rootD4 k0 μ ∧ rootD4 k0 μ ≤ 1 := by decide
    obtain ⟨μ, hμ⟩ := hne_zero k
    have hstep_ne : ∀ (i : Fin L) (δ : ℤ), -1 ≤ δ → δ ≤ 1 → δ ≠ 0 → stepCoordD4 L i δ ≠ i := by
      intro i δ hlo hhi hnz hst
      have h1 := stepCoordD4_int_f176 L i δ
      rw [hst] at h1
      have h2 : ((i.val : ℤ) + δ) % (L : ℤ) = (i.val : ℤ) := h1.symm
      have hdvd : (L : ℤ) ∣ δ := by
        have h := (Int.emod_eq_iff (ne_of_gt (by exact_mod_cast NeZero.pos L : (0 : ℤ) < L))).mp h2
        have hneg : (L : ℤ) ∣ -δ := by
          have : (i.val : ℤ) - ((i.val : ℤ) + δ) = -δ := by ring
          rw [← this]; exact h.2.2
        exact Int.dvd_neg.mp hneg
      obtain ⟨q, hq⟩ := hdvd
      have hL4' : (4 : ℤ) ≤ (L : ℤ) := by exact_mod_cast hL4
      have hq0 : q = 0 := by nlinarith
      rw [hq0, mul_zero] at hq; exact hnz hq
    fin_cases μ
    · exact hstep_ne y.1.1 (rootD4 k 0) (hbd k 0).1 (hbd k 0).2 hμ (congrArg (fun z : SiteD4 L => z.1.1) heq)
    · exact hstep_ne y.1.2.1 (rootD4 k 1) (hbd k 1).1 (hbd k 1).2 hμ (congrArg (fun z : SiteD4 L => z.1.2.1) heq)
    · exact hstep_ne y.1.2.2.1 (rootD4 k 2) (hbd k 2).1 (hbd k 2).2 hμ (congrArg (fun z : SiteD4 L => z.1.2.2.1) heq)
    · exact hstep_ne y.1.2.2.2 (rootD4 k 3) (hbd k 3).1 (hbd k 3).2 hμ (congrArg (fun z : SiteD4 L => z.1.2.2.2) heq)
  have htri_vdist : ∀ (x : SiteD4 L) (t : Fin 96),
      x ≠ shiftSiteD4 L hEven x (tri96 t).1 ∧
      x ≠ shiftSiteD4 L hEven x (tri96 t).2.1 ∧
      shiftSiteD4 L hEven x (tri96 t).1 ≠ shiftSiteD4 L hEven x (tri96 t).2.1 := by
    intro x t
    have hne_ab : ∀ t0 : Fin 96, (tri96 t0).1 ≠ (tri96 t0).2.1 := by decide
    refine ⟨(hsh_ne x _).symm, (hsh_ne x _).symm, fun h => hne_ab t (shiftSiteD4_inj_f176 L hEven hL4 x _ _ h)⟩
  have hpair_mem : ∀ (x : SiteD4 L) (t : Fin 96) (f : SiteD4 L × Fin 12),
      edgeInTriD4 L hEven f x t = true →
      let v0 := x; let v1 := shiftSiteD4 L hEven x (tri96 t).1; let v2 := shiftSiteD4 L hEven x (tri96 t).2.1
      f.1 ∈ ({v0, v1, v2} : Finset (SiteD4 L)) ∧
      shiftSiteD4 L hEven f.1 ⟨f.2.val, Nat.lt_trans f.2.isLt (by decide)⟩ ∈ ({v0, v1, v2} : Finset (SiteD4 L)) := by
    intro x t f hf
    have hmem : f ∈ triEdgesD4 L hEven x t := by unfold edgeInTriD4 at hf; exact decide_eq_true_iff.mp hf
    unfold triEdgesD4 at hmem
    cases htr : tri96 t with | mk a bc => cases bc with | mk b c =>
      have hcl : shiftSiteD4 L hEven (shiftSiteD4 L hEven x a) c = shiftSiteD4 L hEven x b := by
        simpa only [htr] using shiftSiteD4_tri_closes L hEven x t
      have hedge_ep : ∀ (u : SiteD4 L) (r : Fin 24),
          ((edgeOfRootD4 L hEven u r).1 = u ∧
           shiftSiteD4 L hEven (edgeOfRootD4 L hEven u r).1 ⟨(edgeOfRootD4 L hEven u r).2.val, Nat.lt_trans (edgeOfRootD4 L hEven u r).2.isLt (by decide)⟩ =
             shiftSiteD4 L hEven u r) ∨
          ((edgeOfRootD4 L hEven u r).1 = shiftSiteD4 L hEven u r ∧
           shiftSiteD4 L hEven (edgeOfRootD4 L hEven u r).1 ⟨(edgeOfRootD4 L hEven u r).2.val, Nat.lt_trans (edgeOfRootD4 L hEven u r).2.isLt (by decide)⟩ = u) := by
        intro u r; unfold edgeOfRootD4
        by_cases h : r.val < 12
        · left; simp [h]
        · right; simp only [h, ↓reduceDIte]; refine ⟨trivial, ?_⟩
          have hr24 : r.val < 24 := r.isLt
          have hge : 12 ≤ r.val := Nat.le_of_not_lt h
          have hsub : r.val - 12 + 12 = r.val := Nat.sub_add_cancel hge
          have hlt24 : r.val - 12 < 24 := by linarith
          have hr_eq : (⟨r.val - 12, hlt24⟩ : Fin 24) = negRootD4 r := by
            apply Fin.ext; unfold negRootD4; dsimp only
            have hadd : r.val + 12 = (r.val - 12) + 24 := by linarith
            rw [hadd, Nat.add_mod_right, Nat.mod_eq_of_lt hlt24]
          change shiftSiteD4 L hEven (shiftSiteD4 L hEven u r) ⟨r.val - 12, hlt24⟩ = u
          rw [hr_eq]; exact shiftSiteD4_neg_cancel L hEven u r
      simp only [htr, Finset.mem_insert, Finset.mem_singleton] at hmem ⊢
      rcases hmem with rfl | rfl | rfl
      · rcases hedge_ep x a with ⟨h1, h2⟩ | ⟨h1, h2⟩
        · exact ⟨Or.inl h1, Or.inr (Or.inl h2)⟩
        · exact ⟨Or.inr (Or.inl h1), Or.inl h2⟩
      · rcases hedge_ep (shiftSiteD4 L hEven x a) c with ⟨h1, h2⟩ | ⟨h1, h2⟩
        · exact ⟨Or.inr (Or.inl h1), Or.inr (Or.inr (h2.trans hcl))⟩
        · exact ⟨Or.inr (Or.inr (h1.trans hcl)), Or.inr (Or.inl h2)⟩
      · rcases hedge_ep x b with ⟨h1, h2⟩ | ⟨h1, h2⟩
        · exact ⟨Or.inl h1, Or.inr (Or.inr h2)⟩
        · exact ⟨Or.inr (Or.inr h1), Or.inl h2⟩
  have hsub_eq : ∀ (S₁ S₂ U : Finset (SiteD4 L)),
      U ⊆ S₁ → U ⊆ S₂ → S₁.card = 3 → S₂.card = 3 → U.card = 3 → S₁ = S₂ := by
    intro S₁ S₂ U h1 h2 hc1 hc2 hcU
    exact (Finset.eq_of_subset_of_card_le h1 (by linarith)).symm.trans
      (Finset.eq_of_subset_of_card_le h2 (by linarith))
  have hvset_card3 : ∀ (x : SiteD4 L) (t : Fin 96),
      ({x, shiftSiteD4 L hEven x (tri96 t).1, shiftSiteD4 L hEven x (tri96 t).2.1} : Finset (SiteD4 L)).card = 3 := by
    intro x t
    have hnd := htri_vdist x t
    rw [Finset.card_insert_of_notMem, Finset.card_insert_of_notMem, Finset.card_singleton]
    · simp only [Finset.mem_singleton]; exact hnd.2.2
    · simp only [Finset.mem_insert, Finset.mem_singleton, not_or]; exact ⟨hnd.1, hnd.2.1⟩
  let u0 := e.1; let u1 := shiftSiteD4 L hEven e.1 ⟨e.2.val, Nat.lt_trans e.2.isLt (by decide)⟩
  let v0 := e'.1; let v1 := shiftSiteD4 L hEven e'.1 ⟨e'.2.val, Nat.lt_trans e'.2.isLt (by decide)⟩
  have hu_ne : u0 ≠ u1 := (hsh_ne e.1 _).symm
  have hv_ne : v0 ≠ v1 := (hsh_ne e'.1 _).symm
  have hnot_both : ¬ (v0 ∈ ({u0, u1} : Finset (SiteD4 L)) ∧ v1 ∈ ({u0, u1} : Finset (SiteD4 L))) := by
    rintro ⟨h0, h1⟩
    simp only [Finset.mem_insert, Finset.mem_singleton] at h0 h1
    rcases h0 with h0 | h0 <;> rcases h1 with h1 | h1
    · exact hv_ne (h0.trans h1.symm)
    · have hreq : (⟨e'.2.val, Nat.lt_trans e'.2.isLt (by decide)⟩ : Fin 24) = ⟨e.2.val, Nat.lt_trans e.2.isLt (by decide)⟩ :=
        shiftSiteD4_inj_f176 L hEven hL4 e.1 _ _ (by
          dsimp only [u0, u1, v0, v1] at h0 h1
          rw [h0] at h1; exact h1)
      exact hne (Prod.ext h0.symm (Fin.ext (congrArg Fin.val hreq).symm))
    · have hneg_eq : (⟨e'.2.val, Nat.lt_trans e'.2.isLt (by decide)⟩ : Fin 24) = negRootD4 ⟨e.2.val, Nat.lt_trans e.2.isLt (by decide)⟩ :=
        shiftSiteD4_inj_f176 L hEven hL4 e'.1 _ _ (by
          change v1 = shiftSiteD4 L hEven v0 (negRootD4 _)
          rw [h0, h1]; exact (shiftSiteD4_neg_cancel L hEven e.1 _).symm)
      have hpos_neg_bot : ∀ (a b : Fin 12),
          (⟨a.val, Nat.lt_trans a.isLt (by decide)⟩ : Fin 24) ≠ negRootD4 ⟨b.val, Nat.lt_trans b.isLt (by decide)⟩ := by decide
      exact hpos_neg_bot e'.2 e.2 hneg_eq
    · exact hv_ne (h0.trans h1.symm)
  have hU_card3 : ({u0, u1, v0, v1} : Finset (SiteD4 L)).card ≥ 3 := by
    by_cases h0 : v0 ∈ ({u0, u1} : Finset (SiteD4 L))
    · have h1 : v1 ∉ ({u0, u1} : Finset (SiteD4 L)) := fun hc => hnot_both ⟨h0, hc⟩
      have hsub : ({v1, u0, u1} : Finset (SiteD4 L)) ⊆ {u0, u1, v0, v1} := by
        intro z hz; simp only [Finset.mem_insert, Finset.mem_singleton] at hz ⊢; tauto
      have hc : ({v1, u0, u1} : Finset (SiteD4 L)).card = 3 := by
        rw [Finset.card_insert_of_notMem h1, Finset.card_insert_of_notMem (by simp [hu_ne]), Finset.card_singleton]
      exact hc ▸ Finset.card_le_card hsub
    · have hsub : ({v0, u0, u1} : Finset (SiteD4 L)) ⊆ {u0, u1, v0, v1} := by
        intro z hz; simp only [Finset.mem_insert, Finset.mem_singleton] at hz ⊢; tauto
      have hc : ({v0, u0, u1} : Finset (SiteD4 L)).card = 3 := by
        rw [Finset.card_insert_of_notMem h0, Finset.card_insert_of_notMem (by simp [hu_ne]), Finset.card_singleton]
      exact hc ▸ Finset.card_le_card hsub
  let S₁ : Finset (SiteD4 L) := {p₁.1, shiftSiteD4 L hEven p₁.1 (tri96 p₁.2).1, shiftSiteD4 L hEven p₁.1 (tri96 p₁.2).2.1}
  let S₂ : Finset (SiteD4 L) := {p₂.1, shiftSiteD4 L hEven p₂.1 (tri96 p₂.2).1, shiftSiteD4 L hEven p₂.1 (tri96 p₂.2).2.1}
  let U : Finset (SiteD4 L) := {u0, u1, v0, v1}
  have hUS1 : U ⊆ S₁ := by
    intro z hz; simp only [U, u0, u1, v0, v1, Finset.mem_insert, Finset.mem_singleton] at hz
    rcases hz with rfl | rfl | rfl | rfl
    · exact (hpair_mem p₁.1 p₁.2 e h1e).1
    · exact (hpair_mem p₁.1 p₁.2 e h1e).2
    · exact (hpair_mem p₁.1 p₁.2 e' h1e').1
    · exact (hpair_mem p₁.1 p₁.2 e' h1e').2
  have hUS2 : U ⊆ S₂ := by
    intro z hz; simp only [U, u0, u1, v0, v1, Finset.mem_insert, Finset.mem_singleton] at hz
    rcases hz with rfl | rfl | rfl | rfl
    · exact (hpair_mem p₂.1 p₂.2 e h2e).1
    · exact (hpair_mem p₂.1 p₂.2 e h2e).2
    · exact (hpair_mem p₂.1 p₂.2 e' h2e').1
    · exact (hpair_mem p₂.1 p₂.2 e' h2e').2
  have hS1_c := hvset_card3 p₁.1 p₁.2
  have hS2_c := hvset_card3 p₂.1 p₂.2
  have hU_c3 : U.card = 3 := le_antisymm (hS1_c ▸ Finset.card_le_card hUS1) hU_card3
  have hSeq : S₁ = S₂ := hsub_eq S₁ S₂ U hUS1 hUS2 hS1_c hS2_c hU_c3
  rw [htri_eq p₁.1 p₁.2, htri_eq p₂.1 p₂.2]
  have hnd2 := htri_vdist p₂.1 p₂.2
  have ha2 : p₂.1 ∈ ({p₁.1, shiftSiteD4 L hEven p₁.1 (tri96 p₁.2).1, shiftSiteD4 L hEven p₁.1 (tri96 p₁.2).2.1} : Finset (SiteD4 L)) := by
    change p₂.1 ∈ S₁; rw [hSeq]; simp [S₂]
  have hb2 : shiftSiteD4 L hEven p₂.1 (tri96 p₂.2).1 ∈ ({p₁.1, shiftSiteD4 L hEven p₁.1 (tri96 p₁.2).1, shiftSiteD4 L hEven p₁.1 (tri96 p₁.2).2.1} : Finset (SiteD4 L)) := by
    change shiftSiteD4 L hEven p₂.1 (tri96 p₂.2).1 ∈ S₁; rw [hSeq]; simp [S₂]
  have hc2 : shiftSiteD4 L hEven p₂.1 (tri96 p₂.2).2.1 ∈ ({p₁.1, shiftSiteD4 L hEven p₁.1 (tri96 p₁.2).1, shiftSiteD4 L hEven p₁.1 (tri96 p₁.2).2.1} : Finset (SiteD4 L)) := by
    change shiftSiteD4 L hEven p₂.1 (tri96 p₂.2).2.1 ∈ S₁; rw [hSeq]; simp [S₂]
  exact perm6_tri_char_f176 lk hcyc hrev
    p₁.1 (shiftSiteD4 L hEven p₁.1 (tri96 p₁.2).1) (shiftSiteD4 L hEven p₁.1 (tri96 p₁.2).2.1)
    p₂.1 (shiftSiteD4 L hEven p₂.1 (tri96 p₂.2).1) (shiftSiteD4 L hEven p₂.1 (tri96 p₂.2).2.1)
    ha2 hb2 hc2
    hnd2.1 hnd2.2.1 hnd2.2.2

/-- 2. **Sharp `F174` `D₄` single-link Dobrushin contraction** via symmetric midpoint tilt
       `s_mid = (s₁ + s₂)/2`, `d = (s₁ - s₂)/2`, exact `SU(3)` Weingarten `(2,2)` fourth moments,
       and Le Cam Hellinger–Cosh. -/
theorem d4_su3_shared_adjugate_hellinger_cosh_single_link_tilt_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (β : ℝ) (hβ : 0 < β) (hβ1 : β ≤ 1)
    (e : SiteD4 L × Fin 12)
    (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H)
    (b : (SiteD4 L × Fin 12) → ℝ) (hb_nn : ∀ v, 0 ≤ b v)
    (hb : ∀ (v : SiteD4 L × Fin 12) (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
      |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b v) :
    let φ8 : ℝ := (Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2
    let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
    let ψ : ℝ := 1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16
    let C_ub : ℝ := 1 + ψ * (1 / 4 : ℝ) * e_f2
    let α_edge : ℝ := Real.sqrt (C_ub ^ 2 - 1) / C_ub
    ∀ (e' : SiteD4 L × Fin 12) (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
      |condExpLinkD4 L hEven β e H (updateLinkD4 L ω e' u₁) -
       condExpLinkD4 L hEven β e H (updateLinkD4 L ω e' u₂)| ≤
        stepOscD4 L hEven α_edge e b e' := by
  intro φ8 e_f2 ψ C_ub α_edge e' ω u₁ u₂
  let G := SUNGroup 3
  let μG : Measure G := haarMeasure (⊤ : PositiveCompacts G)
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl 0) one_pos
  have hchi_bd : ∀ U : G, |sunChar 3 U| ≤ 1 := fun U => (h265.2.2.1 U).1
  have hschur2 := su3_haar_mean_char_zero_and_second_moment_le_one_sixth
  have hwg4 := su3_haar_fourth_moment_char_and_diff_bounds
  have hφ8_nn : 0 ≤ φ8 := div_nonneg (by linarith [Real.add_one_le_exp (8 * β)]) (sq_nonneg _)
  have hψ_nn : 0 ≤ ψ := by dsimp only [ψ]; positivity
  have hC_ge1 : 1 ≤ C_ub := by
    have hβ0' : 0 ≤ β := le_of_lt hβ
    have hef2_nn : 0 ≤ e_f2 := by
      dsimp only [e_f2]
      have h1 : 0 ≤ (1 / 6 : ℝ) * β ^ 2 := mul_nonneg (by norm_num) (sq_nonneg β)
      have h2 : 0 ≤ (5 / 24 : ℝ) * β ^ 3 := mul_nonneg (by norm_num) (pow_nonneg hβ0' 3)
      have h3 : 0 ≤ φ8 * (16 / 9 : ℝ) * β ^ 4 :=
        mul_nonneg (mul_nonneg hφ8_nn (by norm_num)) (pow_nonneg hβ0' 4)
      linarith
    dsimp only [C_ub]; nlinarith
  have hαe_nn : 0 ≤ α_edge := div_nonneg (Real.sqrt_nonneg _) (by linarith)
  have hβ0 : 0 ≤ β := le_of_lt hβ
  unfold stepOscD4
  by_cases heq : e' = e
  · simp only [heq, ite_true]
    have := (d4_single_link_dobrushin_tilt_4d L hEven hL4 β hβ0 e H hH b hb_nn hb).1 ω u₁ u₂
    linarith
  · simp only [heq, ite_false]
    by_cases hnbr : e' ∈ nbrLinks16D4 L hEven e
    · rw [if_pos hnbr]
      set ω₁ := updateLinkD4 L ω e' u₁
      set ω₂ := updateLinkD4 L ω e' u₂
      have hcomm : ∀ u : G, updateLinkD4 L ω₁ e u = updateLinkD4 L (updateLinkD4 L ω e u) e' u₁ := fun u => by
        funext z; by_cases hze : z = e
        · subst z; simp only [ω₁, updateLinkD4, ite_true, if_neg (Ne.symm heq)]
        · by_cases hze' : z = e'
          · subst z; simp only [ω₁, updateLinkD4, ite_true, if_neg hze]
          · simp only [ω₁, updateLinkD4, if_neg hze, if_neg hze']
      have hcomm2 : ∀ u : G, updateLinkD4 L ω₂ e u = updateLinkD4 L (updateLinkD4 L ω e u) e' u₂ := fun u => by
        funext z; by_cases hze : z = e
        · subst z; simp only [ω₂, updateLinkD4, ite_true, if_neg (Ne.symm heq)]
        · by_cases hze' : z = e'
          · subst z; simp only [ω₂, updateLinkD4, ite_true, if_neg hze]
          · simp only [ω₂, updateLinkD4, if_neg hze, if_neg hze']
      let S_e := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e p.1 p.2 = true)
      let S_both := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter
        (fun p => edgeInTriD4 L hEven e p.1 p.2 = true ∧ edgeInTriD4 L hEven e' p.1 p.2 = true)
      have hSe_card : S_e.card ≤ 24 := tri_edge_card_le_24_f176 L hEven hL4 e
      have hSb_card : S_both.card ≤ 3 :=
        (d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e).2.2.2.2.2.2 e' heq
      let s_act : G → ℝ := fun u =>
        (β / 3 : ℝ) * ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)
      let f : G → ℝ := fun u =>
        (β / 3 : ℝ) * ∑ p ∈ S_both,
          (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
           sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))
      have hIntR : ∀ φ : G → ℝ, Continuous φ → Integrable φ μG := fun _ hφ =>
        hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
      have hchi_tri_c : ∀ (ω₀ : GaugeFieldD4 L G) (p : SiteD4 L × Fin 96),
          edgeInTriD4 L hEven e p.1 p.2 = true →
          Continuous (fun u : G => sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₀ e u) p.1 p.2)) := by
        intro ω₀ p hp
        obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 hp ω₀
        exact (h265.1.comp (continuous_id.mul continuous_const)).congr (fun u => (hW u).symm)
      have hs_c : Continuous s_act :=
        continuous_const.mul (continuous_finsetSum S_e fun p hp => hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2)
      have hf_c : Continuous f :=
        continuous_const.mul (continuous_finsetSum S_both fun p hp =>
          (hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2.1).sub (hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2.1))
      let w₂_core : G → ℝ := fun u => Real.exp (s_act u)
      have hw₂c_c : Continuous w₂_core := Real.continuous_exp.comp hs_c
      let Z₂ : ℝ := ∫ u : G, w₂_core u ∂μG
      have hZ₂_pos : 0 < Z₂ := pos_integral_of_pos_cont_f176 μG w₂_core hw₂c_c (fun _ => Real.exp_pos _)
      have hs_mean0 : ∫ u : G, s_act u ∂μG = 0 := by
        dsimp only [s_act]; rw [integral_const_mul]
        have hsum0 : ∫ u : G, ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ∂μG = 0 := by
          rw [integral_finsetSum (μ := μG) (s := S_e) fun p hp => hIntR _ (hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2)]
          refine Finset.sum_eq_zero fun p hp => ?_
          obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₂
          rw [integral_congr_ae (Filter.Eventually.of_forall hW)]; exact hschur2.1 W
        rw [hsum0, mul_zero]
      have hZ₂_ge1 : 1 ≤ Z₂ := by
        calc (1 : ℝ) = ∫ u : G, (1 + s_act u) ∂μG := by
              rw [integral_add (integrable_const 1) (hIntR _ hs_c), hs_mean0]; simp
          _ ≤ ∫ u : G, w₂_core u ∂μG := integral_mono ((integrable_const 1).add (hIntR _ hs_c))
              (hIntR _ hw₂c_c) (fun u => by dsimp only [w₂_core]; linarith [Real.add_one_le_exp (s_act u)])
      have hs_le : ∀ u : G, s_act u ≤ 8 * β := fun u => by
        dsimp only [s_act]
        have hsum : ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ≤ 24 := by
          calc _ ≤ ∑ _p ∈ S_e, (1 : ℝ) := Finset.sum_le_sum fun p _ => (le_abs_self _).trans (hchi_bd _)
            _ = (S_e.card : ℝ) := by simp
            _ ≤ 24 := by exact_mod_cast hSe_card
        nlinarith
      have hf_M : ∀ u : G, |f u| ≤ (3 / 2 : ℝ) * β := fun u => by
        dsimp only [f]; rw [abs_mul, abs_of_nonneg (by linarith)]
        have hsum : |∑ p ∈ S_both,
            (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
             sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))| ≤ (3 : ℝ) * (3 / 2) := by
          calc _ ≤ ∑ p ∈ S_both, |sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                  sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)| := Finset.abs_sum_le_sum_abs _ _
            _ ≤ ∑ _p ∈ S_both, (3 / 2 : ℝ) := Finset.sum_le_sum fun p _ =>
                su3_char_lower_bound_neg_half_and_sharp_diam.2.1 _ _
            _ = (S_both.card : ℝ) * (3 / 2 : ℝ) := by simp
            _ ≤ 3 * (3 / 2 : ℝ) := mul_le_mul_of_nonneg_right (by exact_mod_cast hSb_card) (by norm_num)
        nlinarith
      -- Second & fourth moments of f and s_act under Haar μG
      have hchi_sq_eq : ∀ W : G, ∫ u : G, sunChar 3 (u * W) ^ 2 ∂μG = 1 / 18 := fun W => by
        have hlow : ∀ u : G, sunChar 3 (u * W) = (1 / 3 : ℝ) * (Matrix.trace (u.1 * W.1)).re :=
          fun u => sunChar3_eq_trace_re_f176 (u * W)
        have hd := (hschur2.2.2.2 W W).1
        -- Use exact SU(3) (2,2) / (1,1): for A = W, (tr(W * star W)).re = 3 => (1/9)*(1/6)*3 = 1/18
        -- Derive cleanly from hwg4? Even simpler: hschur2 gives E[(sunChar(u*W) - sunChar(u*Z*W))^2] = 1/6,
        -- and E[sunChar(u*W)^2] <= 1/18 via Cauchy-Schwarz? Better: from Weingarten (1,1) directly!
        -- Wait: sunChar(u W) = (1/3) Re tr(u W); we have hschur2.2.2 for (W₁, W₂) = (W, -W)?? -I ∉ SU(3).
        -- Instead use W₁ = W, W₂ = Z*W, Z²*W: |χ(uW)-χ(uZW)|² + |χ(uZW)-χ(uZ²W)|² + |χ(uZ²W)-χ(uW)|² = 3*(|χ(uW)|²+|χ(uZW)|²+|χ(uZ²W)|²)!!
        obtain ⟨Z, hZ_eq, _, _⟩ := su3_center_omega_f176
        have hZ_inv : Z⁻¹ = Z * Z := by
          have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
          let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
          have hω3 : ω * (ω * ω) = 1 := by
            have hω2 : ω * ω = ⟨-(1 / 2 : ℝ), -(Real.sqrt 3 / 2)⟩ := by
              apply Complex.ext
              · simp only [ω, Complex.mul_re]; nlinarith [hsq3]
              · simp only [ω, Complex.mul_im]; ring
            rw [hω2]; apply Complex.ext
            · simp only [ω, Complex.mul_re, Complex.one_re]; nlinarith [hsq3]
            · simp only [ω, Complex.mul_im, Complex.one_im]; ring
          have hmul : (Z * (Z * Z)).1 = 1 := by
            change Z.1 * (Z.1 * Z.1) = 1
            rw [hZ_eq, Matrix.smul_mul, one_mul, Matrix.mul_smul, Matrix.smul_mul, one_mul, smul_smul, smul_smul,
                show ω * ω * ω = 1 from (show ω * ω * ω = ω * (ω * ω) by ring).trans hω3, one_smul]
          exact inv_eq_of_mul_eq_one_right (Subtype.ext hmul)
        have hsum_z : ∀ u : G, sunChar 3 (u * W) + sunChar 3 (u * (Z * W)) + sunChar 3 (u * (Z * Z * W)) = 0 := by
          intro u; rw [sunChar3_eq_trace_re_f176, sunChar3_eq_trace_re_f176, sunChar3_eq_trace_re_f176]
          let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
          have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
          have hω2 : ω * ω = ⟨-(1 / 2 : ℝ), -(Real.sqrt 3 / 2)⟩ := by
            apply Complex.ext
            · simp only [ω, Complex.mul_re]; nlinarith [hsq3]
            · simp only [ω, Complex.mul_im]; ring
          have h1ω : 1 + ω + ω * ω = 0 := by
            rw [hω2]; apply Complex.ext
            · simp only [ω, Complex.add_re, Complex.one_re, Complex.zero_re]; norm_num
            · simp only [ω, Complex.add_im, Complex.one_im, Complex.zero_im]; ring
          have htr1 : Matrix.trace ((u * (Z * W)).1) = ω * Matrix.trace ((u * W).1) := by
            change Matrix.trace (u.1 * (Z.1 * W.1)) = ω * Matrix.trace (u.1 * W.1)
            rw [hZ_eq, Matrix.smul_mul, one_mul, Matrix.mul_smul, Matrix.trace_smul, smul_eq_mul]
          have htr2 : Matrix.trace ((u * (Z * Z * W)).1) = (ω * ω) * Matrix.trace ((u * W).1) := by
            change Matrix.trace (u.1 * ((Z.1 * Z.1) * W.1)) = (ω * ω) * Matrix.trace (u.1 * W.1)
            rw [hZ_eq, Matrix.smul_mul, one_mul, Matrix.smul_mul, Matrix.smul_mul, one_mul,
                Matrix.mul_smul, Matrix.mul_smul, Matrix.trace_smul, Matrix.trace_smul,
                smul_eq_mul, smul_eq_mul, ← mul_assoc]
          have ht_zero : Matrix.trace ((u * W).1) + Matrix.trace ((u * (Z * W)).1) + Matrix.trace ((u * (Z * Z * W)).1) = 0 := by
            rw [htr1, htr2]
            calc _ = (1 + ω + ω * ω) * Matrix.trace ((u * W).1) := by ring
              _ = 0 := by rw [h1ω, zero_mul]
          have := congrArg Complex.re ht_zero
          simp only [Complex.add_re, Complex.zero_re] at this; linarith
        have htri_id : ∀ a b c : ℝ, a + b + c = 0 →
            (a - b) ^ 2 + (b - c) ^ 2 + (c - a) ^ 2 = 3 * (a ^ 2 + b ^ 2 + c ^ 2) := fun a b c h => by
          nlinarith
        have hsh_eq : ∀ V : G, ∫ u : G, sunChar 3 (u * (V * W)) ^ 2 ∂μG = ∫ u : G, sunChar 3 (u * W) ^ 2 ∂μG := fun V => by
          have : μG.IsMulRightInvariant := su3_haar_right_inv_f176
          rw [← integral_mul_right_eq_self (μ := μG) (fun u : G => sunChar 3 (u * W) ^ 2) V]
          exact integral_congr_ae (Filter.Eventually.of_forall fun u => by simp only [mul_assoc])
        have hd_eq : ∀ A B : G, ∫ u : G, (sunChar 3 (u * A) - sunChar 3 (u * B)) ^ 2 ∂μG =
            (1 / 9 : ℝ) * (1 - sunChar 3 (A * B⁻¹)) := fun A B => (hschur2.2.2.2 A B).1
        have hZ_chi : sunChar 3 Z = -(1 / 2 : ℝ) := by
          rw [sunChar3_eq_trace_re_f176, hZ_eq, Matrix.trace_smul, smul_eq_mul,
              show Matrix.trace (1 : Matrix (Fin 3) (Fin 3) ℂ) = 3 by simp [Matrix.trace]]
          simp [Complex.mul_re]; norm_num
        have hZ_chi_inv : sunChar 3 Z⁻¹ = -(1 / 2 : ℝ) := by rw [sunChar3_inv_f176, hZ_chi]
        have hZ_comm : ∀ g : G, g * Z = Z * g := fun g =>
          Subtype.ext (by change g.1 * Z.1 = Z.1 * g.1; rw [hZ_eq, Matrix.mul_smul, Matrix.smul_mul, mul_one, one_mul])
        have hZ_inv_comm : ∀ g : G, g * Z⁻¹ = Z⁻¹ * g := fun g => by
          calc g * Z⁻¹ = Z⁻¹ * (Z * g) * Z⁻¹ := by group
            _ = Z⁻¹ * (g * Z) * Z⁻¹ := by rw [← hZ_comm g]
            _ = Z⁻¹ * g := by group
        have hWZW1 : sunChar 3 (W * (Z * W)⁻¹) = -(1 / 2 : ℝ) := by
          rw [mul_inv_rev, ← mul_assoc, mul_inv_cancel, one_mul, hZ_chi_inv]
        have hWZW2 : sunChar 3 ((Z * W) * (Z * Z * W)⁻¹) = -(1 / 2 : ℝ) := by
          have h2 : (Z * W) * (Z * Z * W)⁻¹ = Z⁻¹ := by
            calc (Z * W) * (Z * Z * W)⁻¹
                = (Z * W) * (W⁻¹ * (Z⁻¹ * Z⁻¹)) := by rw [mul_inv_rev, mul_inv_rev]
              _ = Z * (W * W⁻¹) * (Z⁻¹ * Z⁻¹) := by simp only [mul_assoc]
              _ = Z * (Z⁻¹ * Z⁻¹) := by rw [mul_inv_cancel, mul_one]
              _ = Z⁻¹ := by rw [← mul_assoc, mul_inv_cancel, one_mul]
          rw [h2, hZ_chi_inv]
        have hWZW3 : sunChar 3 ((Z * Z * W) * W⁻¹) = -(1 / 2 : ℝ) := by
          rw [mul_assoc, mul_inv_cancel, mul_one, ← hZ_inv, hZ_chi_inv]
        have hI_sq : ∀ V : G, Integrable (fun u : G => sunChar 3 (u * V) ^ 2) μG := fun V =>
          hIntR _ ((h265.1.comp (continuous_id.mul continuous_const)).pow 2)
        have hI_d : ∀ A B : G, Integrable (fun u : G => (sunChar 3 (u * A) - sunChar 3 (u * B)) ^ 2) μG := fun A B =>
          hIntR _ (((h265.1.comp (continuous_id.mul continuous_const)).sub (h265.1.comp (continuous_id.mul continuous_const))).pow 2)
        have hlhs : 3 * (3 * ∫ u : G, sunChar 3 (u * W) ^ 2 ∂μG) = 1 / 2 := by
          calc 3 * (3 * ∫ u : G, sunChar 3 (u * W) ^ 2 ∂μG)
              = 3 * (∫ u : G, sunChar 3 (u * W) ^ 2 ∂μG + ∫ u : G, sunChar 3 (u * (Z * W)) ^ 2 ∂μG +
                     ∫ u : G, sunChar 3 (u * (Z * Z * W)) ^ 2 ∂μG) := by
                  rw [hsh_eq Z, hsh_eq (Z * Z)]; ring
            _ = ∫ u : G, 3 * (sunChar 3 (u * W) ^ 2 + sunChar 3 (u * (Z * W)) ^ 2 +
                     sunChar 3 (u * (Z * Z * W)) ^ 2) ∂μG := by
                  have h12 : Integrable (fun u : G => sunChar 3 (u * W) ^ 2 + sunChar 3 (u * (Z * W)) ^ 2) μG :=
                    hIntR _ (((h265.1.comp (continuous_id.mul continuous_const)).pow 2).add
                      ((h265.1.comp (continuous_id.mul continuous_const)).pow 2))
                  rw [integral_const_mul,
                      integral_add (f := fun u : G => sunChar 3 (u * W) ^ 2 + sunChar 3 (u * (Z * W)) ^ 2)
                        (g := fun u : G => sunChar 3 (u * (Z * Z * W)) ^ 2) h12 (hI_sq (Z * Z * W)),
                      integral_add (hI_sq W) (hI_sq (Z * W))]
            _ = ∫ u : G, ((sunChar 3 (u * W) - sunChar 3 (u * (Z * W))) ^ 2 +
                     (sunChar 3 (u * (Z * W)) - sunChar 3 (u * (Z * Z * W))) ^ 2 +
                     (sunChar 3 (u * (Z * Z * W)) - sunChar 3 (u * W)) ^ 2) ∂μG :=
                  integral_congr_ae (Filter.Eventually.of_forall fun u => (htri_id _ _ _ (hsum_z u)).symm)
            _ = (1 / 9 : ℝ) * (1 - sunChar 3 (W * (Z * W)⁻¹)) +
                (1 / 9 : ℝ) * (1 - sunChar 3 ((Z * W) * (Z * Z * W)⁻¹)) +
                (1 / 9 : ℝ) * (1 - sunChar 3 ((Z * Z * W) * W⁻¹)) := by
                  have h12d : Integrable (fun u : G => (sunChar 3 (u * W) - sunChar 3 (u * (Z * W))) ^ 2 +
                      (sunChar 3 (u * (Z * W)) - sunChar 3 (u * (Z * Z * W))) ^ 2) μG :=
                    hIntR _ ((((h265.1.comp (continuous_id.mul continuous_const)).sub
                        (h265.1.comp (continuous_id.mul continuous_const))).pow 2).add
                      (((h265.1.comp (continuous_id.mul continuous_const)).sub
                        (h265.1.comp (continuous_id.mul continuous_const))).pow 2))
                  rw [integral_add (f := fun u : G => (sunChar 3 (u * W) - sunChar 3 (u * (Z * W))) ^ 2 +
                          (sunChar 3 (u * (Z * W)) - sunChar 3 (u * (Z * Z * W))) ^ 2)
                        (g := fun u : G => (sunChar 3 (u * (Z * Z * W)) - sunChar 3 (u * W)) ^ 2)
                        h12d (hI_d (Z * Z * W) W),
                      integral_add (hI_d W (Z * W)) (hI_d (Z * W) (Z * Z * W)),
                      hd_eq, hd_eq, hd_eq]
            _ = 1 / 2 := by rw [hWZW1, hWZW2, hWZW3]; norm_num
        linarith
      have hf2_haar : ∫ u : G, f u ^ 2 ∂μG ≤ (1 / 6 : ℝ) * β ^ 2 := by
        have hpt : ∀ u : G, f u ^ 2 ≤ (β ^ 2 / 3) * ∑ p ∈ S_both,
            (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
             sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 2 := fun u => by
          dsimp only [f]; rw [mul_pow]
          have hsq3 := le_trans (sq_sum_le_card_mul_sum_sq_f176 S_both (fun p =>
              sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
              sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)))
              (mul_le_mul_of_nonneg_right (show (S_both.card : ℝ) ≤ 3 by exact_mod_cast hSb_card)
                (Finset.sum_nonneg fun _ _ => sq_nonneg _))
          calc (β / 3) ^ 2 * _ ≤ (β / 3) ^ 2 * (3 * ∑ p ∈ S_both,
                (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                 sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 2) :=
                mul_le_mul_of_nonneg_left hsq3 (sq_nonneg _)
            _ = _ := by ring
        calc ∫ u : G, f u ^ 2 ∂μG
            ≤ ∫ u : G, (β ^ 2 / 3) * ∑ p ∈ S_both,
                (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                 sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 2 ∂μG :=
              integral_mono (hIntR _ (hf_c.pow 2))
                (hIntR _ (continuous_const.mul (continuous_finsetSum S_both fun p hp =>
                  ((hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2.1).sub
                   (hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2.1)).pow 2))) hpt
          _ = (β ^ 2 / 3) * ∑ p ∈ S_both, ∫ u : G,
                (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                 sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 2 ∂μG := by
              rw [integral_const_mul, integral_finsetSum (μ := μG) (s := S_both)
                (f := fun p u => (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                  sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 2)
                (fun p hp => hIntR _ (((hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2.1).sub
                  (hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2.1)).pow 2))]
          _ ≤ (β ^ 2 / 3) * ∑ _p ∈ S_both, (1 / 6 : ℝ) := by
              refine mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun p hp => ?_) (by positivity)
              have hm := (Finset.mem_filter.mp hp).2.1
              obtain ⟨W1, hW1⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 hm ω₁
              obtain ⟨W2, hW2⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 hm ω₂
              rw [integral_congr_ae (Filter.Eventually.of_forall fun u => by rw [hW1 u, hW2 u])]
              exact (hschur2.2.2.2 W1 W2).2
          _ = (β ^ 2 / 3) * ((S_both.card : ℝ) * (1 / 6)) := by simp
          _ ≤ (β ^ 2 / 3) * (3 * (1 / 6)) :=
              mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (by exact_mod_cast hSb_card) (by norm_num)) (by positivity)
          _ = (1 / 6 : ℝ) * β ^ 2 := by ring
      have hf4_haar : ∫ u : G, f u ^ 4 ∂μG ≤ (1 / 12 : ℝ) * β ^ 4 := by
        have hpt : ∀ u : G, f u ^ 4 ≤ (β ^ 4 / 3) * ∑ p ∈ S_both,
            (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
             sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 4 := fun u => by
          dsimp only [f]; rw [mul_pow]
          have h4 := le_trans (pow4_sum_le_card_cube_mul_sum_pow4_f176 S_both (fun p =>
              sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
              sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)))
              (mul_le_mul_of_nonneg_right
                (pow_le_pow_left₀ (Nat.cast_nonneg _) (show (S_both.card : ℝ) ≤ 3 by exact_mod_cast hSb_card) 3)
                (Finset.sum_nonneg fun _ _ => by positivity))
          calc (β / 3) ^ 4 * _ ≤ (β / 3) ^ 4 * (3 ^ 3 * ∑ p ∈ S_both,
                (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                 sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 4) :=
                mul_le_mul_of_nonneg_left h4 (by positivity)
            _ = _ := by ring
        calc ∫ u : G, f u ^ 4 ∂μG
            ≤ ∫ u : G, (β ^ 4 / 3) * ∑ p ∈ S_both,
                (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                 sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 4 ∂μG :=
              integral_mono (hIntR _ (hf_c.pow 4))
                (hIntR _ (continuous_const.mul (continuous_finsetSum S_both fun p hp =>
                  ((hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2.1).sub
                   (hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2.1)).pow 4))) hpt
          _ = (β ^ 4 / 3) * ∑ p ∈ S_both, ∫ u : G,
                (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                 sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 4 ∂μG := by
              rw [integral_const_mul, integral_finsetSum (μ := μG) (s := S_both)
                (f := fun p u => (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                  sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 4)
                (fun p hp => hIntR _ (((hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2.1).sub
                  (hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2.1)).pow 4))]
          _ ≤ (β ^ 4 / 3) * ∑ _p ∈ S_both, (1 / 12 : ℝ) := by
              refine mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun p hp => ?_) (by positivity)
              have hm := (Finset.mem_filter.mp hp).2.1
              obtain ⟨W1, hW1⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 hm ω₁
              obtain ⟨W2, hW2⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 hm ω₂
              rw [integral_congr_ae (Filter.Eventually.of_forall fun u => by rw [hW1 u, hW2 u])]
              exact hwg4.2 W1 W2
          _ = (β ^ 4 / 3) * ((S_both.card : ℝ) * (1 / 12)) := by simp
          _ ≤ (β ^ 4 / 3) * (3 * (1 / 12)) :=
              mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (by exact_mod_cast hSb_card) (by norm_num)) (by positivity)
          _ = (1 / 12 : ℝ) * β ^ 4 := by ring
      have hs2_haar : ∫ u : G, s_act u ^ 2 ∂μG ≤ (32 / 9 : ℝ) * β ^ 2 := by
        have hpt : ∀ u : G, s_act u ^ 2 ≤ (β ^ 2 / 9) * (24 * ∑ p ∈ S_e,
            sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ^ 2) := fun u => by
          dsimp only [s_act]; rw [mul_pow]
          have h2 := le_trans (sq_sum_le_card_mul_sum_sq_f176 S_e (fun p =>
              sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)))
              (mul_le_mul_of_nonneg_right (show (S_e.card : ℝ) ≤ 24 by exact_mod_cast hSe_card)
                (Finset.sum_nonneg fun _ _ => sq_nonneg _))
          calc (β / 3) ^ 2 * _ ≤ (β / 3) ^ 2 * (24 * ∑ p ∈ S_e,
                sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ^ 2) :=
                mul_le_mul_of_nonneg_left h2 (sq_nonneg _)
            _ = _ := by ring
        calc ∫ u : G, s_act u ^ 2 ∂μG
            ≤ (β ^ 2 * 24 / 9) * ∑ p ∈ S_e, ∫ u : G, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ^ 2 ∂μG := by
              rw [← integral_finsetSum (μ := μG) (s := S_e)
                (f := fun p u => sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ^ 2)
                (fun p hp => hIntR _ ((hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2).pow 2)),
                  ← integral_const_mul]
              exact integral_mono (hIntR _ (hs_c.pow 2))
                (hIntR _ (continuous_const.mul (continuous_finsetSum S_e fun p hp =>
                  (hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2).pow 2))) (fun u => by linarith [hpt u])
          _ = (β ^ 2 * 24 / 9) * ∑ _p ∈ S_e, (1 / 18 : ℝ) := by
              congr 1; refine Finset.sum_congr rfl fun p hp => ?_
              obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₂
              rw [integral_congr_ae (Filter.Eventually.of_forall fun u => by rw [hW u])]; exact hchi_sq_eq W
          _ = (β ^ 2 * 24 / 9) * ((S_e.card : ℝ) * (1 / 18)) := by simp
          _ ≤ (β ^ 2 * 24 / 9) * (24 * (1 / 18)) :=
              mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (by exact_mod_cast hSe_card) (by norm_num)) (by positivity)
          _ = (32 / 9 : ℝ) * β ^ 2 := by ring
      have hs4_haar : ∫ u : G, s_act u ^ 4 ∂μG ≤ (1024 / 27 : ℝ) * β ^ 4 := by
        have hpt : ∀ u : G, s_act u ^ 4 ≤ (β ^ 4 * 24 ^ 3 / 81) * ∑ p ∈ S_e,
            sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ^ 4 := fun u => by
          dsimp only [s_act]; rw [mul_pow]
          have h4 := le_trans (pow4_sum_le_card_cube_mul_sum_pow4_f176 S_e (fun p =>
              sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)))
              (mul_le_mul_of_nonneg_right
                (pow_le_pow_left₀ (Nat.cast_nonneg _) (show (S_e.card : ℝ) ≤ 24 by exact_mod_cast hSe_card) 3)
                (Finset.sum_nonneg fun _ _ => by positivity))
          calc (β / 3) ^ 4 * _ ≤ (β / 3) ^ 4 * (24 ^ 3 * ∑ p ∈ S_e,
                sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ^ 4) :=
                mul_le_mul_of_nonneg_left h4 (by positivity)
            _ = _ := by ring
        calc ∫ u : G, s_act u ^ 4 ∂μG
            ≤ (β ^ 4 * 24 ^ 3 / 81) * ∑ p ∈ S_e, ∫ u : G, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ^ 4 ∂μG := by
              rw [← integral_finsetSum (μ := μG) (s := S_e)
                (f := fun p u => sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ^ 4)
                (fun p hp => hIntR _ ((hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2).pow 4)),
                  ← integral_const_mul]
              exact integral_mono (hIntR _ (hs_c.pow 4))
                (hIntR _ (continuous_const.mul (continuous_finsetSum S_e fun p hp =>
                  (hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2).pow 4))) hpt
          _ = (β ^ 4 * 24 ^ 3 / 81) * ∑ _p ∈ S_e, (1 / 108 : ℝ) := by
              congr 1; refine Finset.sum_congr rfl fun p hp => ?_
              obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₂
              rw [integral_congr_ae (Filter.Eventually.of_forall fun u => by rw [hW u])]; exact hwg4.1 W
          _ = (β ^ 4 * 24 ^ 3 / 81) * ((S_e.card : ℝ) * (1 / 108)) := by simp
          _ ≤ (β ^ 4 * 24 ^ 3 / 81) * (24 * (1 / 108)) :=
              mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (by exact_mod_cast hSe_card) (by norm_num)) (by positivity)
          _ = (1024 / 27 : ℝ) * β ^ 4 := by ring
      -- Define symmetric midpoint action s_mid = (s₁ + s₂)/2 = s_act + f/2 and half-tilt d = f/2
      let s_act1 : G → ℝ := fun u =>
        (β / 3 : ℝ) * ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2)
      let s_mid : G → ℝ := fun u => (s_act1 u + s_act u) / 2
      let d_tilt : G → ℝ := fun u => f u / 2
      have hsmid_c : Continuous s_mid :=
        ((continuous_const.mul (continuous_finsetSum S_e fun p hp => hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2)).add hs_c).div_const 2
      have hd_c : Continuous d_tilt := hf_c.div_const 2
      have hs1_mean0 : ∫ u : G, s_act1 u ∂μG = 0 := by
        dsimp only [s_act1]; rw [integral_const_mul]
        have hsum0 : ∫ u : G, ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) ∂μG = 0 := by
          rw [integral_finsetSum (μ := μG) (s := S_e) fun p hp => hIntR _ (hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2)]
          refine Finset.sum_eq_zero fun p hp => ?_
          obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₁
          rw [integral_congr_ae (Filter.Eventually.of_forall hW)]; exact hschur2.1 W
        rw [hsum0, mul_zero]
      have hs1_le : ∀ u : G, s_act1 u ≤ 8 * β := fun u => by
        dsimp only [s_act1]
        have hsum : ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) ≤ 24 := by
          calc _ ≤ ∑ _p ∈ S_e, (1 : ℝ) := Finset.sum_le_sum fun p _ => (le_abs_self _).trans (hchi_bd _)
            _ = (S_e.card : ℝ) := by simp
            _ ≤ 24 := by exact_mod_cast hSe_card
        nlinarith
      have hs1_2_haar : ∫ u : G, s_act1 u ^ 2 ∂μG ≤ (32 / 9 : ℝ) * β ^ 2 := by
        have hpt : ∀ u : G, s_act1 u ^ 2 ≤ (β ^ 2 * 24 / 9) * ∑ p ∈ S_e,
            sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) ^ 2 := fun u => by
          dsimp only [s_act1]; rw [mul_pow]
          have hsq := le_trans (sq_sum_le_card_mul_sum_sq_f176 S_e (fun p =>
              sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2)))
            (mul_le_mul_of_nonneg_right (by exact_mod_cast hSe_card : (S_e.card : ℝ) ≤ 24)
              (Finset.sum_nonneg fun _ _ => sq_nonneg _))
          nlinarith [sq_nonneg β]
        calc ∫ u : G, s_act1 u ^ 2 ∂μG
            ≤ ∫ u : G, (β ^ 2 * 24 / 9) * ∑ p ∈ S_e,
                sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) ^ 2 ∂μG :=
                integral_mono (hIntR _ ((continuous_const.mul (continuous_finsetSum S_e fun p hp =>
                  hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2)).pow 2))
                  (hIntR _ (continuous_const.mul (continuous_finsetSum S_e fun p hp =>
                    (hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2).pow 2))) hpt
          _ = (β ^ 2 * 24 / 9) * ∑ p ∈ S_e, ∫ u : G,
                sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) ^ 2 ∂μG := by
                rw [integral_const_mul]
                congr 1
                exact integral_finsetSum (μ := μG) (s := S_e)
                  (f := fun p u => sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) ^ 2)
                  fun p hp => hIntR _ ((hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2).pow 2)
          _ ≤ (β ^ 2 * 24 / 9) * ∑ _p ∈ S_e, (1 / 18 : ℝ) := by
                refine mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun p hp => ?_) (by positivity)
                obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₁
                rw [integral_congr_ae (Filter.Eventually.of_forall fun u => by rw [hW u])]
                exact le_of_eq (hchi_sq_eq W)
          _ = (β ^ 2 * 24 / 9) * ((S_e.card : ℝ) * (1 / 18)) := by simp
          _ ≤ (β ^ 2 * 24 / 9) * (24 * (1 / 18)) :=
                mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (by exact_mod_cast hSe_card) (by norm_num)) (by positivity)
          _ = (32 / 9 : ℝ) * β ^ 2 := by ring
      have hs1_4_haar : ∫ u : G, s_act1 u ^ 4 ∂μG ≤ (1024 / 27 : ℝ) * β ^ 4 := by
        have hpt : ∀ u : G, s_act1 u ^ 4 ≤ (β ^ 4 * 24 ^ 3 / 81) * ∑ p ∈ S_e,
            sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) ^ 4 := fun u => by
          dsimp only [s_act1]; rw [mul_pow]
          have h4 := le_trans (pow4_sum_le_card_cube_mul_sum_pow4_f176 S_e (fun p =>
              sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2)))
            (mul_le_mul_of_nonneg_right
              (pow_le_pow_left₀ (Nat.cast_nonneg _) (by exact_mod_cast hSe_card : (S_e.card : ℝ) ≤ 24) 3)
              (Finset.sum_nonneg fun _ _ => by positivity))
          have hbd_c : (β / 3 : ℝ) ^ 4 = β ^ 4 / 81 := by ring
          rw [hbd_c]
          calc (β ^ 4 / 81) * (∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2)) ^ 4
              ≤ (β ^ 4 / 81) * (24 ^ 3 * ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) ^ 4) :=
                mul_le_mul_of_nonneg_left h4 (by positivity)
            _ = _ := by ring
        calc ∫ u : G, s_act1 u ^ 4 ∂μG
            ≤ ∫ u : G, (β ^ 4 * 24 ^ 3 / 81) * ∑ p ∈ S_e,
                sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) ^ 4 ∂μG :=
                integral_mono (hIntR _ ((continuous_const.mul (continuous_finsetSum S_e fun p hp =>
                  hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2)).pow 4))
                  (hIntR _ (continuous_const.mul (continuous_finsetSum S_e fun p hp =>
                    (hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2).pow 4))) hpt
          _ = (β ^ 4 * 24 ^ 3 / 81) * ∑ p ∈ S_e, ∫ u : G,
                sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) ^ 4 ∂μG := by
                rw [integral_const_mul]
                congr 1
                exact integral_finsetSum (μ := μG) (s := S_e)
                  (f := fun p u => sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) ^ 4)
                  fun p hp => hIntR _ ((hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2).pow 4)
          _ = (β ^ 4 * 24 ^ 3 / 81) * ∑ _p ∈ S_e, (1 / 108 : ℝ) := by
                congr 1; refine Finset.sum_congr rfl fun p hp => ?_
                obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₁
                rw [integral_congr_ae (Filter.Eventually.of_forall fun u => by rw [hW u])]; exact hwg4.1 W
          _ = (β ^ 4 * 24 ^ 3 / 81) * ((S_e.card : ℝ) * (1 / 108)) := by simp
          _ ≤ (β ^ 4 * 24 ^ 3 / 81) * (24 * (1 / 108)) :=
                mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (by exact_mod_cast hSe_card) (by norm_num)) (by positivity)
          _ = (1024 / 27 : ℝ) * β ^ 4 := by ring
      have hsmid_mean0 : ∫ u : G, s_mid u ∂μG = 0 := by
        have hs1c : Continuous s_act1 :=
          continuous_const.mul (continuous_finsetSum S_e fun p hp => hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2)
        dsimp only [s_mid]; rw [integral_div, integral_add (hIntR s_act1 hs1c) (hIntR s_act hs_c), hs1_mean0, hs_mean0]; norm_num
      have hsmid_le : ∀ u : G, s_mid u ≤ 8 * β := fun u => by
        dsimp only [s_mid]; linarith [hs1_le u, hs_le u]
      have hsmid_2_haar : ∫ u : G, s_mid u ^ 2 ∂μG ≤ (32 / 9 : ℝ) * β ^ 2 := by
        have hpt : ∀ u : G, s_mid u ^ 2 ≤ (s_act1 u ^ 2 + s_act u ^ 2) / 2 := fun u => by
          dsimp only [s_mid]; nlinarith [sq_nonneg (s_act1 u - s_act u)]
        have hs1c : Continuous s_act1 :=
          continuous_const.mul (continuous_finsetSum S_e fun p hp => hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2)
        calc ∫ u : G, s_mid u ^ 2 ∂μG
            ≤ ∫ u : G, (s_act1 u ^ 2 + s_act u ^ 2) / 2 ∂μG :=
                integral_mono (hIntR _ (hsmid_c.pow 2)) (hIntR _ (((hs1c.pow 2).add (hs_c.pow 2)).div_const 2)) hpt
          _ = ((∫ u : G, s_act1 u ^ 2 ∂μG) + ∫ u : G, s_act u ^ 2 ∂μG) / 2 := by
                rw [integral_div, integral_add (hIntR (fun u => s_act1 u ^ 2) (hs1c.pow 2)) (hIntR (fun u => s_act u ^ 2) (hs_c.pow 2))]
          _ ≤ (32 / 9 : ℝ) * β ^ 2 := by linarith [hs1_2_haar, hs2_haar]
      have hsmid_4_haar : ∫ u : G, s_mid u ^ 4 ∂μG ≤ (1024 / 27 : ℝ) * β ^ 4 := by
        have hpt : ∀ u : G, s_mid u ^ 4 ≤ (s_act1 u ^ 4 + s_act u ^ 4) / 2 := fun u => by
          dsimp only [s_mid]
          have h1 : ((s_act1 u + s_act u) / 2) ^ 2 ≤ (s_act1 u ^ 2 + s_act u ^ 2) / 2 := by
            nlinarith [sq_nonneg (s_act1 u - s_act u)]
          have h2 : ((s_act1 u + s_act u) / 2) ^ 4 = (((s_act1 u + s_act u) / 2) ^ 2) ^ 2 := by ring
          rw [h2]
          have h3 := pow_le_pow_left₀ (sq_nonneg _) h1 2
          nlinarith [sq_nonneg (s_act1 u ^ 2 - s_act u ^ 2)]
        have hs1c : Continuous s_act1 :=
          continuous_const.mul (continuous_finsetSum S_e fun p hp => hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2)
        calc ∫ u : G, s_mid u ^ 4 ∂μG
            ≤ ∫ u : G, (s_act1 u ^ 4 + s_act u ^ 4) / 2 ∂μG :=
                integral_mono (hIntR _ (hsmid_c.pow 4)) (hIntR _ (((hs1c.pow 4).add (hs_c.pow 4)).div_const 2)) hpt
          _ = ((∫ u : G, s_act1 u ^ 4 ∂μG) + ∫ u : G, s_act u ^ 4 ∂μG) / 2 := by
                rw [integral_div, integral_add (hIntR (fun u => s_act1 u ^ 4) (hs1c.pow 4)) (hIntR (fun u => s_act u ^ 4) (hs_c.pow 4))]
          _ ≤ (1024 / 27 : ℝ) * β ^ 4 := by linarith [hs1_4_haar, hs4_haar]
      let w_mid : G → ℝ := fun u => Real.exp (s_mid u)
      have hwm_c : Continuous w_mid := Real.continuous_exp.comp hsmid_c
      let Z_mid : ℝ := ∫ u : G, w_mid u ∂μG
      have hZm_pos : 0 < Z_mid := pos_integral_of_pos_cont_f176 μG w_mid hwm_c (fun _ => Real.exp_pos _)
      have hZm_ge1 : 1 ≤ Z_mid := by
        calc (1 : ℝ) = ∫ u : G, (1 + s_mid u) ∂μG := by
              rw [integral_add (integrable_const 1) (hIntR _ hsmid_c), hsmid_mean0]; simp
          _ ≤ ∫ u : G, w_mid u ∂μG := integral_mono ((integrable_const 1).add (hIntR _ hsmid_c))
              (hIntR _ hwm_c) (fun u => by dsimp only [w_mid]; linarith [Real.add_one_le_exp (s_mid u)])
      let νm : Measure G := (ENNReal.ofReal Z_mid⁻¹) • μG.withDensity (fun u => ENNReal.ofReal (w_mid u))
      haveI : IsProbabilityMeasure νm := ⟨by
        rw [Measure.smul_apply, smul_eq_mul, withDensity_apply _ MeasurableSet.univ,
            Measure.restrict_univ, ← ofReal_integral_eq_lintegral_ofReal (hIntR _ hwm_c)
              (Filter.Eventually.of_forall fun _ => le_of_lt (Real.exp_pos _)),
            ← ENNReal.ofReal_mul (le_of_lt (inv_pos.mpr hZm_pos)), inv_mul_cancel₀ (ne_of_gt hZm_pos),
            ENNReal.ofReal_one]⟩
      have hνm_int : ∀ φ : G → ℝ, Continuous φ → ∫ u : G, φ u ∂νm = (∫ u : G, φ u * w_mid u ∂μG) / Z_mid := by
        intro φ hφ
        rw [integral_smul_measure, ENNReal.toReal_ofReal (le_of_lt (inv_pos.mpr hZm_pos)), smul_eq_mul,
            integral_withDensity_eq_integral_toReal_smul hwm_c.measurable.ennreal_ofReal
              (Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
        rw [show (∫ u : G, (ENNReal.ofReal (w_mid u)).toReal • φ u ∂μG) = ∫ u : G, φ u * w_mid u ∂μG from
          integral_congr_ae (Filter.Eventually.of_forall fun u => by
            dsimp only [w_mid]; rw [ENNReal.toReal_ofReal (le_of_lt (Real.exp_pos _)), smul_eq_mul, mul_comm]),
            div_eq_inv_mul]
      have hf2_νm : ∫ u : G, f u ^ 2 ∂νm ≤ e_f2 := by
        rw [hνm_int (fun u => f u ^ 2) (hf_c.pow 2)]
        have hnum_nn : 0 ≤ ∫ u : G, f u ^ 2 * w_mid u ∂μG :=
          integral_nonneg fun _ => mul_nonneg (sq_nonneg _) (le_of_lt (Real.exp_pos _))
        have hdiv : (∫ u : G, f u ^ 2 * w_mid u ∂μG) / Z_mid ≤ ∫ u : G, f u ^ 2 * w_mid u ∂μG :=
          div_le_self hnum_nn hZm_ge1
        have hexp_pt : ∀ u : G, f u ^ 2 * w_mid u ≤
            f u ^ 2 + f u ^ 2 * s_mid u + φ8 * (f u ^ 2 * s_mid u ^ 2) := fun u => by
          have ht := exp_sub_one_sub_le_phi2_sq_f176 (s_mid u) (8 * β) (by linarith) (hsmid_le u)
          dsimp only [w_mid, φ8]
          have h1 : Real.exp (s_mid u) ≤ 1 + s_mid u + φ8 * s_mid u ^ 2 := by dsimp only [φ8]; linarith
          calc f u ^ 2 * Real.exp (s_mid u) ≤ f u ^ 2 * (1 + s_mid u + φ8 * s_mid u ^ 2) :=
                mul_le_mul_of_nonneg_left h1 (sq_nonneg _)
            _ = _ := by ring
        have hcs1 : ∫ u : G, f u ^ 2 * s_mid u ∂μG ≤ (5 / 24 : ℝ) * β ^ 3 := by
          by_cases hSb_ne : S_both.Nonempty
          · obtain ⟨p0, hp0⟩ := hSb_ne
            have hp0_e := (Finset.mem_filter.mp hp0).2.1
            have hp0_e' := (Finset.mem_filter.mp hp0).2.2
            obtain ⟨W1, hW1⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p0.1 p0.2 hp0_e ω₁
            obtain ⟨W2, hW2⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p0.1 p0.2 hp0_e ω₂
            have hf_eq_single : ∀ u : G, f u =
                ((S_both.card : ℝ) / 3) * β * (sunChar 3 (u * W1) - sunChar 3 (u * W2)) := fun u => by
              dsimp only [f]
              have hcongr : ∑ p ∈ S_both,
                  (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                   sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) =
                  ∑ _p ∈ S_both, (sunChar 3 (u * W1) - sunChar 3 (u * W2)) := by
                refine Finset.sum_congr rfl fun p hp => ?_
                have hpe := (Finset.mem_filter.mp hp).2.1
                have hpe' := (Finset.mem_filter.mp hp).2.2
                rw [triHolonomyD4_char_eq_of_shared_edges_f176 L hEven hL4 e e' (Ne.symm heq) p p0 hpe hpe' hp0_e hp0_e' (updateLinkD4 L ω₁ e u),
                    triHolonomyD4_char_eq_of_shared_edges_f176 L hEven hL4 e e' (Ne.symm heq) p p0 hpe hpe' hp0_e hp0_e' (updateLinkD4 L ω₂ e u),
                    hW1 u, hW2 u]
              rw [hcongr, Finset.sum_const, nsmul_eq_mul]; ring
            have hcoef_le : ((S_both.card : ℝ) / 3) ^ 2 ≤ 1 := by
              have hnn : 0 ≤ (S_both.card : ℝ) / 3 := by positivity
              have h1 : (S_both.card : ℝ) / 3 ≤ 1 := by
                have : (S_both.card : ℝ) ≤ 3 := by exact_mod_cast hSb_card
                linarith
              nlinarith
            have hpt_mid : ∀ u : G, f u ^ 2 * s_mid u =
                (((S_both.card : ℝ) / 3) ^ 2 * (β ^ 3 / 3)) *
                ∑ p ∈ S_e, (sunChar 3 (u * W1) - sunChar 3 (u * W2)) ^ 2 *
                  ((sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) +
                    sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) / 2) := fun u => by
              dsimp only [s_mid, s_act1, s_act]
              rw [hf_eq_single u, ← mul_add, ← Finset.sum_add_distrib]
              have hrhs : ∑ p ∈ S_e, (sunChar 3 (u * W1) - sunChar 3 (u * W2)) ^ 2 *
                    ((sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) +
                      sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) / 2) =
                  ∑ p ∈ S_e, ((sunChar 3 (u * W1) - sunChar 3 (u * W2)) ^ 2 *
                    (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) +
                     sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))) / 2 :=
                Finset.sum_congr rfl fun p _ => by ring
              rw [hrhs, ← Finset.sum_div, ← Finset.mul_sum]
              ring
            rw [integral_congr_ae (Filter.Eventually.of_forall hpt_mid), integral_const_mul]
            rw [integral_finsetSum (μ := μG) (s := S_e)
              (f := fun p u => (sunChar 3 (u * W1) - sunChar 3 (u * W2)) ^ 2 *
                ((sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) +
                  sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) / 2))
              (fun p hp => hIntR _ ((((h265.1.comp (continuous_id.mul continuous_const)).sub
                (h265.1.comp (continuous_id.mul continuous_const))).pow 2).mul
                (((hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2).add
                  (hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2)).div_const 2)))]
            have hSub : S_both ⊆ S_e := fun p hp =>
              Finset.mem_filter.mpr ⟨Finset.mem_univ _, (Finset.mem_filter.mp hp).2.1⟩
            have hterm_le : ∀ p ∈ S_e,
                ∫ u : G, (sunChar 3 (u * W1) - sunChar 3 (u * W2)) ^ 2 *
                  ((sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) +
                    sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) / 2) ∂μG ≤
                if p ∈ S_both then (1 / 72 : ℝ) else (1 / 36 : ℝ) := by
              intro p hp
              by_cases hpb : p ∈ S_both
              · rw [if_pos hpb]
                have hpe : edgeInTriD4 L hEven e p.1 p.2 = true := (Finset.mem_filter.mp hp).2
                have hpe' : edgeInTriD4 L hEven e' p.1 p.2 = true := (Finset.mem_filter.mp hpb).2.2
                have hceq1 : ∀ u : G, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) = sunChar 3 (u * W1) := fun u => by
                  rw [triHolonomyD4_char_eq_of_shared_edges_f176 L hEven hL4 e e' (Ne.symm heq) p p0 hpe hpe' hp0_e hp0_e' (updateLinkD4 L ω₁ e u), hW1 u]
                have hceq2 : ∀ u : G, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) = sunChar 3 (u * W2) := fun u => by
                  rw [triHolonomyD4_char_eq_of_shared_edges_f176 L hEven hL4 e e' (Ne.symm heq) p p0 hpe hpe' hp0_e hp0_e' (updateLinkD4 L ω₂ e u), hW2 u]
                rw [integral_congr_ae (Filter.Eventually.of_forall fun u => by rw [hceq1 u, hceq2 u])]
                exact (abs_le.mp (su3_haar_char_diff_sq_mul_avg_le_f176 W1 W2)).2
              · rw [if_neg hpb]
                obtain ⟨W3a, hW3a⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₁
                obtain ⟨W3b, hW3b⟩ := triHolonomyD4_as_staple_f176 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₂
                have hpt_avg : ∀ u : G, (sunChar 3 (u * W1) - sunChar 3 (u * W2)) ^ 2 *
                      ((sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) +
                        sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) / 2) =
                    ((sunChar 3 (u * W1) - sunChar 3 (u * W2)) ^ 2 * sunChar 3 (u * W3a) +
                     (sunChar 3 (u * W1) - sunChar 3 (u * W2)) ^ 2 * sunChar 3 (u * W3b)) / 2 := fun u => by
                  rw [hW3a u, hW3b u]; ring
                have hi3a : Integrable (fun u : G => (sunChar 3 (u * W1) - sunChar 3 (u * W2)) ^ 2 * sunChar 3 (u * W3a)) μG :=
                  hIntR _ ((((h265.1.comp (continuous_id.mul continuous_const)).sub
                    (h265.1.comp (continuous_id.mul continuous_const))).pow 2).mul
                    (h265.1.comp (continuous_id.mul continuous_const)))
                have hi3b : Integrable (fun u : G => (sunChar 3 (u * W1) - sunChar 3 (u * W2)) ^ 2 * sunChar 3 (u * W3b)) μG :=
                  hIntR _ ((((h265.1.comp (continuous_id.mul continuous_const)).sub
                    (h265.1.comp (continuous_id.mul continuous_const))).pow 2).mul
                    (h265.1.comp (continuous_id.mul continuous_const)))
                rw [integral_congr_ae (Filter.Eventually.of_forall hpt_avg), integral_div, integral_add hi3a hi3b]
                have ha := (abs_le.mp (su3_haar_char_diff_sq_mul_char_le_f176 W1 W2 W3a)).2
                have hb := (abs_le.mp (su3_haar_char_diff_sq_mul_char_le_f176 W1 W2 W3b)).2
                linarith
            have hsum_bd : ∑ p ∈ S_e, ∫ u : G, (sunChar 3 (u * W1) - sunChar 3 (u * W2)) ^ 2 *
                  ((sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) +
                    sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) / 2) ∂μG ≤
                (24 : ℝ) / 36 - (S_both.card : ℝ) / 72 := by
              calc _ ≤ ∑ p ∈ S_e, (if p ∈ S_both then (1 / 72 : ℝ) else (1 / 36 : ℝ)) :=
                      Finset.sum_le_sum hterm_le
                _ = (S_both.card : ℝ) * (1 / 72) + ((S_e.card : ℝ) - (S_both.card : ℝ)) * (1 / 36) := by
                      rw [← Finset.sum_sdiff hSub]
                      have hs1 : ∑ p ∈ S_both, (if p ∈ S_both then (1 / 72 : ℝ) else (1 / 36 : ℝ)) =
                          (S_both.card : ℝ) * (1 / 72) := by
                        rw [Finset.sum_congr rfl fun p hp => if_pos hp]; simp
                      have hs2 : ∑ p ∈ S_e \ S_both, (if p ∈ S_both then (1 / 72 : ℝ) else (1 / 36 : ℝ)) =
                          ((S_e \ S_both).card : ℝ) * (1 / 36) := by
                        rw [Finset.sum_congr rfl fun p hp => if_neg (Finset.mem_sdiff.mp hp).2]; simp
                      rw [hs1, hs2, Finset.card_sdiff_of_subset hSub, Nat.cast_sub (Finset.card_le_card hSub)]; ring
                _ ≤ (24 : ℝ) / 36 - (S_both.card : ℝ) / 72 := by
                      have h1 : (S_e.card : ℝ) ≤ 24 := by exact_mod_cast hSe_card
                      linarith
            have hc_nn : 0 ≤ ((S_both.card : ℝ) / 3) ^ 2 * (β ^ 3 / 3) := by positivity
            have hpoly_le : ((S_both.card : ℝ) / 3) ^ 2 * ((1 / 3 : ℝ) * ((24 : ℝ) / 36 - (S_both.card : ℝ) / 72)) ≤ (5 / 24 : ℝ) := by
              have hsc_nn : (0 : ℝ) ≤ (S_both.card : ℝ) := Nat.cast_nonneg _
              have hsc_le : (S_both.card : ℝ) ≤ 3 := by exact_mod_cast hSb_card
              have hfac : ((S_both.card : ℝ) / 3) ^ 2 * ((1 / 3 : ℝ) * ((24 : ℝ) / 36 - (S_both.card : ℝ) / 72)) - (5 / 24 : ℝ) =
                  ((S_both.card : ℝ) - 3) * (-(S_both.card : ℝ) ^ 2 + 45 * (S_both.card : ℝ) + 135) / 1944 := by ring
              have hq : 0 ≤ -(S_both.card : ℝ) ^ 2 + 45 * (S_both.card : ℝ) + 135 := by nlinarith
              nlinarith
            calc (((S_both.card : ℝ) / 3) ^ 2 * (β ^ 3 / 3)) * _
                ≤ (((S_both.card : ℝ) / 3) ^ 2 * (β ^ 3 / 3)) * ((24 : ℝ) / 36 - (S_both.card : ℝ) / 72) :=
                  mul_le_mul_of_nonneg_left hsum_bd hc_nn
              _ = (((S_both.card : ℝ) / 3) ^ 2 * ((1 / 3 : ℝ) * ((24 : ℝ) / 36 - (S_both.card : ℝ) / 72))) * β ^ 3 := by ring
              _ ≤ (5 / 24 : ℝ) * β ^ 3 := mul_le_mul_of_nonneg_right hpoly_le (by positivity)
          · have hSbe : S_both = ∅ := Finset.not_nonempty_iff_eq_empty.mp hSb_ne
            have hf0 : ∀ u : G, f u = 0 := fun u => by dsimp only [f]; rw [hSbe]; simp
            have hz : ∫ u : G, f u ^ 2 * s_mid u ∂μG = 0 := by
              have h0 : ∀ u : G, f u ^ 2 * s_mid u = 0 := fun u => by rw [hf0 u]; ring
              simp [h0]
            rw [hz]; positivity
        have hcs2 : ∫ u : G, f u ^ 2 * s_mid u ^ 2 ∂μG ≤ (16 / 9 : ℝ) * β ^ 4 := by
          have hc := cauchy_schwarz_integral_f176 μG (fun u => f u ^ 2) (fun u => s_mid u ^ 2) (hf_c.pow 2) (hsmid_c.pow 2)
          have hf4' : ∫ u : G, (f u ^ 2) ^ 2 ∂μG ≤ (1 / 12 : ℝ) * β ^ 4 := by
            simpa only [show ∀ u : G, (f u ^ 2) ^ 2 = f u ^ 4 by intro _; ring] using hf4_haar
          have hs4' : ∫ u : G, (s_mid u ^ 2) ^ 2 ∂μG ≤ (1024 / 27 : ℝ) * β ^ 4 := by
            simpa only [show ∀ u : G, (s_mid u ^ 2) ^ 2 = s_mid u ^ 4 by intro _; ring] using hsmid_4_haar
          have hmul : (∫ u : G, (f u ^ 2) ^ 2 ∂μG) * (∫ u : G, (s_mid u ^ 2) ^ 2 ∂μG) ≤ ((16 / 9 : ℝ) * β ^ 4) ^ 2 := by
            calc _ ≤ ((1 / 12 : ℝ) * β ^ 4) * ((1024 / 27 : ℝ) * β ^ 4) :=
                  mul_le_mul hf4' hs4' (integral_nonneg fun _ => sq_nonneg _) (by positivity)
              _ = ((16 / 9 : ℝ) * β ^ 4) ^ 2 := by ring
          exact le_trans hc ((Real.sqrt_le_sqrt hmul).trans_eq (Real.sqrt_sq (by positivity)))
        have hI_f2 : Integrable (fun u : G => f u ^ 2) μG := hIntR _ (hf_c.pow 2)
        have hI_f2s : Integrable (fun u : G => f u ^ 2 * s_mid u) μG := hIntR _ ((hf_c.pow 2).mul hsmid_c)
        have hI_f2s2 : Integrable (fun u : G => φ8 * (f u ^ 2 * s_mid u ^ 2)) μG :=
          hIntR _ (((hf_c.pow 2).mul (hsmid_c.pow 2)).const_mul φ8)
        have hI_lhs : Integrable (fun u : G => f u ^ 2 * w_mid u) μG := hIntR _ ((hf_c.pow 2).mul hwm_c)
        have hI_12 : Integrable (fun u : G => f u ^ 2 + f u ^ 2 * s_mid u) μG :=
          hIntR _ ((hf_c.pow 2).add ((hf_c.pow 2).mul hsmid_c))
        have hI_rhs : Integrable (fun u : G => f u ^ 2 + f u ^ 2 * s_mid u + φ8 * (f u ^ 2 * s_mid u ^ 2)) μG :=
          hIntR _ (((hf_c.pow 2).add ((hf_c.pow 2).mul hsmid_c)).add (continuous_const.mul ((hf_c.pow 2).mul (hsmid_c.pow 2))))
        calc (∫ u : G, f u ^ 2 * w_mid u ∂μG) / Z_mid
            ≤ ∫ u : G, f u ^ 2 * w_mid u ∂μG := hdiv
          _ ≤ ∫ u : G, (f u ^ 2 + f u ^ 2 * s_mid u + φ8 * (f u ^ 2 * s_mid u ^ 2)) ∂μG :=
              integral_mono hI_lhs hI_rhs hexp_pt
          _ = (∫ u : G, f u ^ 2 + f u ^ 2 * s_mid u ∂μG) + ∫ u : G, φ8 * (f u ^ 2 * s_mid u ^ 2) ∂μG :=
              integral_add hI_12 hI_f2s2
          _ = (∫ u : G, f u ^ 2 ∂μG) + (∫ u : G, f u ^ 2 * s_mid u ∂μG) +
              φ8 * (∫ u : G, f u ^ 2 * s_mid u ^ 2 ∂μG) := by
              rw [integral_add hI_f2 hI_f2s, integral_const_mul]
          _ ≤ e_f2 := by dsimp only [e_f2]; linarith [hf2_haar, hcs1, mul_le_mul_of_nonneg_left hcs2 hφ8_nn]
      -- Apply exact Le Cam Hellinger-Cosh bound on νm with d_tilt = f / 2!
      let Zp : ℝ := ∫ u : G, Real.exp (d_tilt u) ∂νm
      let Zq : ℝ := ∫ u : G, Real.exp (-d_tilt u) ∂νm
      let C_m : ℝ := ∫ u : G, Real.cosh (d_tilt u) ∂νm
      have hC_le : C_m ≤ C_ub := by
        have hpt : ∀ u : G, Real.cosh (d_tilt u) ≤ 1 + (ψ * (1 / 4 : ℝ)) * f u ^ 2 := fun u => by
          have hd_abs : |d_tilt u| ≤ (3 / 4 : ℝ) * β := by
            dsimp only [d_tilt]; rw [abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
            linarith [hf_M u]
          have hc := cosh_sub_one_le_quad_f176 (d_tilt u) ((3 / 4 : ℝ) * β) (by linarith) hd_abs
          have hd2 : d_tilt u ^ 2 = (1 / 4 : ℝ) * f u ^ 2 := by dsimp only [d_tilt]; ring
          rw [hd2] at hc
          dsimp only [ψ] at hc ⊢
          linarith
        have hI_c : Integrable (fun u : G => Real.cosh (d_tilt u)) νm :=
          (Real.continuous_cosh.comp hd_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
        have hI_1 : Integrable (fun _u : G => (1 : ℝ)) νm :=
          continuous_const.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
        have hI_lin : Integrable (fun u : G => (ψ * (1 / 4 : ℝ)) * f u ^ 2) νm :=
          (continuous_const.mul (hf_c.pow 2)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
        have hI_rhs : Integrable (fun u : G => 1 + (ψ * (1 / 4 : ℝ)) * f u ^ 2) νm :=
          (continuous_const.add (continuous_const.mul (hf_c.pow 2))).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
        have hle1 : ∫ u : G, Real.cosh (d_tilt u) ∂νm ≤ ∫ u : G, (1 + (ψ * (1 / 4 : ℝ)) * f u ^ 2) ∂νm :=
          integral_mono hI_c hI_rhs hpt
        have heq1 : ∫ u : G, (1 + (ψ * (1 / 4 : ℝ)) * f u ^ 2) ∂νm = 1 + ψ * (1 / 4 : ℝ) * ∫ u : G, f u ^ 2 ∂νm := by
          rw [integral_add hI_1 hI_lin, integral_const_mul]
          have h1 : (∫ _u : G, (1 : ℝ) ∂νm) = 1 := by simp [Measure.real, measure_univ]
          rw [h1]
        have hle2 : 1 + ψ * (1 / 4 : ℝ) * ∫ u : G, f u ^ 2 ∂νm ≤ C_ub := by
          dsimp only [C_ub]
          have hm := mul_le_mul_of_nonneg_left hf2_νm (mul_nonneg hψ_nn (by norm_num : (0 : ℝ) ≤ 1 / 4))
          linarith
        exact le_trans (le_trans hle1 (le_of_eq heq1)) hle2
      have hhc := measure_hellinger_cosh_tilt_tv_f176 νm d_tilt hd_c
      have htv_bd : ∫ u : G, max (Real.exp (d_tilt u) / Zp - Real.exp (-d_tilt u) / Zq) 0 ∂νm ≤ α_edge := by
        have hCm1 : 1 ≤ C_m := hhc.1
        have hCm_pos : 0 < C_m := by linarith
        have hCub_pos : 0 < C_ub := by linarith
        have h1_sub : 0 ≤ C_m ^ 2 - 1 := by nlinarith
        have h2_sub : 0 ≤ C_ub ^ 2 - 1 := by nlinarith
        have hpow : C_m ^ 2 ≤ C_ub ^ 2 := pow_le_pow_left₀ (le_of_lt hCm_pos) hC_le 2
        have hmono : Real.sqrt (C_m ^ 2 - 1) / C_m ≤ Real.sqrt (C_ub ^ 2 - 1) / C_ub := by
          have ha_nn : 0 ≤ Real.sqrt (C_m ^ 2 - 1) / C_m := div_nonneg (Real.sqrt_nonneg _) (le_of_lt hCm_pos)
          have hb_nn : 0 ≤ Real.sqrt (C_ub ^ 2 - 1) / C_ub := div_nonneg (Real.sqrt_nonneg _) (le_of_lt hCub_pos)
          have hsq : (Real.sqrt (C_m ^ 2 - 1) / C_m) ^ 2 ≤ (Real.sqrt (C_ub ^ 2 - 1) / C_ub) ^ 2 := by
            rw [div_pow, div_pow, Real.sq_sqrt h1_sub, Real.sq_sqrt h2_sub]
            rw [sub_div, div_self (pow_ne_zero 2 (ne_of_gt hCm_pos)),
                sub_div, div_self (pow_ne_zero 2 (ne_of_gt hCub_pos))]
            have hinv : 1 / C_ub ^ 2 ≤ 1 / C_m ^ 2 := one_div_le_one_div_of_le (sq_pos_of_pos hCm_pos) hpow
            linarith
          have hsqrt_le := Real.sqrt_le_sqrt hsq
          rwa [Real.sqrt_sq ha_nn, Real.sqrt_sq hb_nn] at hsqrt_le
        exact le_trans hhc.2 hmono
      -- Exact symmetric Boltzmann factorization via s_mid ± d_tilt
      let h₁ : G → ℝ := fun u => H (updateLinkD4 L ω₁ e u)
      let h₂ : G → ℝ := fun u => H (updateLinkD4 L ω₂ e u)
      have hh₁_c : Continuous h₁ := hH.comp ((updateLinkD4_cont_f176 L e).comp (continuous_const.prodMk continuous_id))
      have hh₂_c : Continuous h₂ := hH.comp ((updateLinkD4_cont_f176 L e).comp (continuous_const.prodMk continuous_id))
      let S_not := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e p.1 p.2 = false)
      let c_const2 : ℝ := -(β * ((1 / 3 : ℝ) * ∑ p ∈ S_not,
        (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e 1) p.1 p.2)))) - β * ((1 / 3 : ℝ) * (S_e.card : ℝ))
      let c_diff : ℝ := β * ((1 / 3 : ℝ) * ∑ p ∈ S_not,
        (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e 1) p.1 p.2) -
         sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e 1) p.1 p.2)))
      have hdiff_s : ∀ u : G, s_act1 u - s_act u = f u := fun u => by
        dsimp only [s_act1, s_act, f]; rw [← mul_sub, ← Finset.sum_sub_distrib]
        congr 1; dsimp only [S_e, S_both]; rw [Finset.sum_filter, Finset.sum_filter]
        refine Finset.sum_congr rfl fun ⟨x, t⟩ _ => ?_
        by_cases he_in : edgeInTriD4 L hEven e x t = true
        · rw [if_pos he_in]
          by_cases he'_in : edgeInTriD4 L hEven e' x t = true
          · rw [if_pos ⟨he_in, he'_in⟩]
          · rw [if_neg (fun h => he'_in h.2)]
            rw [triHolonomyD4_indep_of_not_mem_f176 L hEven e' x t (Bool.eq_false_iff.mpr he'_in)
              (updateLinkD4 L ω₁ e u) (updateLinkD4 L ω₂ e u) (fun z hz => by
                rw [hcomm u, hcomm2 u]; unfold updateLinkD4; simp [hz]), sub_self]
        · rw [if_neg he_in, if_neg (fun h => he_in h.1)]
      have hw₂_fac : ∀ u : G,
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) =
            Real.exp c_const2 * Real.exp (-d_tilt u) * w_mid u := by
        intro u
        have hexp_eq : -d_tilt u + s_mid u = s_act u := by
          dsimp only [d_tilt, s_mid]; linarith [hdiff_s u]
        dsimp only [w_mid]
        rw [mul_assoc, ← Real.exp_add, hexp_eq, ← Real.exp_add]
        unfold wilsonBoltzmannWeightD4 wilsonActionD4 wilsonBaseDefectD4; congr 1
        have hspl : (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t))) =
            (∑ p ∈ S_not, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e 1) p.1 p.2))) +
            (S_e.card : ℝ) - ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) := by
          rw [← Fintype.sum_prod_type']
          rw [show (∑ p : SiteD4 L × Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))) =
              (∑ p ∈ S_not, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))) +
              (∑ p ∈ S_e, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))) by
            dsimp only [S_not, S_e]; rw [Finset.sum_filter, Finset.sum_filter, ← Finset.sum_add_distrib]
            exact Finset.sum_congr rfl fun p _ => by cases edgeInTriD4 L hEven e p.1 p.2 <;> simp]
          have h1s : ∑ p ∈ S_e, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) =
              (S_e.card : ℝ) - ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) := by
            rw [Finset.sum_sub_distrib]; simp
          have hfs : ∑ p ∈ S_not, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) =
              ∑ p ∈ S_not, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e 1) p.1 p.2)) :=
            Finset.sum_congr rfl fun p hp => by
              congr 2; exact triHolonomyD4_indep_of_not_mem_f176 L hEven e p.1 p.2 (Finset.mem_filter.mp hp).2
                (updateLinkD4 L ω₂ e u) (updateLinkD4 L ω₂ e 1) (fun z hz => by unfold updateLinkD4; simp [hz])
          rw [h1s, hfs]; ring
        dsimp only [c_const2, s_act]; rw [hspl]; ring
      have hw₁_fac : ∀ u : G,
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) =
            Real.exp (c_diff + c_const2) * Real.exp (d_tilt u) * w_mid u := by
        intro u
        have hstep : wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) =
            Real.exp c_diff * Real.exp (f u) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) := by
          rw [← Real.exp_add]; unfold wilsonBoltzmannWeightD4 wilsonActionD4 wilsonBaseDefectD4; rw [← Real.exp_add]; congr 1
          have hsub_eq : -(β * ((1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t)))) -
              -(β * ((1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t)))) =
              β * ((1 / 3 : ℝ) * ((∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t))) -
                (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t))))) := by ring
          have hcombine : c_diff + f u = β * ((1 / 3 : ℝ) *
              ((∑ p ∈ S_not, (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e 1) p.1 p.2) -
                  sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e 1) p.1 p.2))) +
               (∑ p ∈ S_both, (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                  sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))))) := by
            dsimp only [c_diff, f]; ring
          have hlhs : (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t))) -
              (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t))) =
              ∑ p : SiteD4 L × Fin 96,
                (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                 sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) := by
            rw [← Finset.sum_sub_distrib, Fintype.sum_prod_type]
            refine Finset.sum_congr rfl fun x _ => ?_; rw [← Finset.sum_sub_distrib]
            exact Finset.sum_congr rfl fun t _ => by ring
          have hspl : (∑ p : SiteD4 L × Fin 96,
                (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                 sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))) =
              (∑ p ∈ S_not, (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e 1) p.1 p.2) -
                  sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e 1) p.1 p.2))) +
               (∑ p ∈ S_both, (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                  sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))) := by
            dsimp only [S_not, S_both]; rw [Finset.sum_filter, Finset.sum_filter, ← Finset.sum_add_distrib]
            refine Finset.sum_congr rfl fun ⟨x, t⟩ _ => ?_
            by_cases he_in : edgeInTriD4 L hEven e x t = true
            · have he_nf : ¬ edgeInTriD4 L hEven e x t = false := by simp [he_in]
              rw [if_neg he_nf, zero_add]
              by_cases he'_in : edgeInTriD4 L hEven e' x t = true
              · rw [if_pos ⟨he_in, he'_in⟩]
              · rw [if_neg (fun h => he'_in h.2)]
                rw [triHolonomyD4_indep_of_not_mem_f176 L hEven e' x t (Bool.eq_false_iff.mpr he'_in)
                  (updateLinkD4 L ω₁ e u) (updateLinkD4 L ω₂ e u) (fun z hz => by
                    rw [hcomm u, hcomm2 u]; unfold updateLinkD4; simp [hz]), sub_self]
            · have he_f := Bool.eq_false_iff.mpr he_in
              rw [if_pos he_f, if_neg (fun h => he_in h.1), add_zero,
                  triHolonomyD4_indep_of_not_mem_f176 L hEven e x t he_f
                    (updateLinkD4 L ω₁ e u) (updateLinkD4 L ω₁ e 1) (fun z hz => by unfold updateLinkD4; simp [hz]),
                  triHolonomyD4_indep_of_not_mem_f176 L hEven e x t he_f
                    (updateLinkD4 L ω₂ e u) (updateLinkD4 L ω₂ e 1) (fun z hz => by unfold updateLinkD4; simp [hz])]
          rw [hcombine, ← hspl, ← hlhs]; ring
        rw [hstep, hw₂_fac u, Real.exp_add]
        have hf_eq : Real.exp (f u) * Real.exp (-d_tilt u) = Real.exp (d_tilt u) := by
          rw [← Real.exp_add]; congr 1; dsimp only [d_tilt]; ring
        rw [show Real.exp c_diff * Real.exp (f u) * (Real.exp c_const2 * Real.exp (-d_tilt u) * w_mid u) =
            Real.exp c_diff * Real.exp c_const2 * (Real.exp (f u) * Real.exp (-d_tilt u)) * w_mid u by ring, hf_eq]
      have hZp_pos : 0 < Zp := by
        obtain ⟨u0, _, hu0⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty (Real.continuous_exp.comp hd_c).continuousOn
        have hlb : (∫ _u : G, Real.exp (d_tilt u0) ∂νm) ≤ ∫ u : G, Real.exp (d_tilt u) ∂νm :=
          integral_mono
            (continuous_const.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            ((Real.continuous_exp.comp hd_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            (fun u => hu0 (Set.mem_univ u))
        have h1 : (∫ _u : G, Real.exp (d_tilt u0) ∂νm) = Real.exp (d_tilt u0) := by simp [Measure.real, measure_univ]
        exact lt_of_lt_of_le (Real.exp_pos (d_tilt u0)) (h1 ▸ hlb)
      have hZq_pos : 0 < Zq := by
        obtain ⟨u0, _, hu0⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty (Real.continuous_exp.comp hd_c.neg).continuousOn
        have hlb : (∫ _u : G, Real.exp (-d_tilt u0) ∂νm) ≤ ∫ u : G, Real.exp (-d_tilt u) ∂νm :=
          integral_mono
            (continuous_const.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            ((Real.continuous_exp.comp hd_c.neg).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            (fun u => hu0 (Set.mem_univ u))
        have h1 : (∫ _u : G, Real.exp (-d_tilt u0) ∂νm) = Real.exp (-d_tilt u0) := by simp [Measure.real, measure_univ]
        exact lt_of_lt_of_le (Real.exp_pos (-d_tilt u0)) (h1 ▸ hlb)
      have hlhs1 : condExpLinkD4 L hEven β e H ω₁ = (∫ u : G, h₁ u * Real.exp (d_tilt u) ∂νm) / Zp := by
        change (∫ u : G, h₁ u * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) /
               (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) = _
        have h1 : (∫ u : G, h₁ u * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) =
            Real.exp (c_diff + c_const2) * ∫ u : G, (h₁ u * Real.exp (d_tilt u)) * w_mid u ∂μG := by
          rw [← integral_const_mul]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hw₁_fac u]; ring)
        have h2 : (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) =
            Real.exp (c_diff + c_const2) * ∫ u : G, Real.exp (d_tilt u) * w_mid u ∂μG := by
          rw [← integral_const_mul]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hw₁_fac u]; ring)
        rw [h1, h2, mul_div_mul_left _ _ (ne_of_gt (Real.exp_pos _)),
            hνm_int (fun u => h₁ u * Real.exp (d_tilt u)) (hh₁_c.mul (Real.continuous_exp.comp hd_c))]
        dsimp only [Zp]
        rw [hνm_int (fun u => Real.exp (d_tilt u)) (Real.continuous_exp.comp hd_c),
            div_div_div_cancel_right₀ (ne_of_gt hZm_pos)]
      have hlhs2 : condExpLinkD4 L hEven β e H ω₂ = (∫ u : G, h₂ u * Real.exp (-d_tilt u) ∂νm) / Zq := by
        change (∫ u : G, h₂ u * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) ∂μG) /
               (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) ∂μG) = _
        have h1 : (∫ u : G, h₂ u * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) ∂μG) =
            Real.exp c_const2 * ∫ u : G, (h₂ u * Real.exp (-d_tilt u)) * w_mid u ∂μG := by
          rw [← integral_const_mul]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hw₂_fac u]; ring)
        have h2 : (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) ∂μG) =
            Real.exp c_const2 * ∫ u : G, Real.exp (-d_tilt u) * w_mid u ∂μG := by
          rw [← integral_const_mul]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hw₂_fac u]; ring)
        rw [h1, h2, mul_div_mul_left _ _ (ne_of_gt (Real.exp_pos _)),
            hνm_int (fun u => h₂ u * Real.exp (-d_tilt u)) (hh₂_c.mul (Real.continuous_exp.comp hd_c.neg))]
        dsimp only [Zq]
        rw [hνm_int (fun u => Real.exp (-d_tilt u)) (Real.continuous_exp.comp hd_c.neg),
            div_div_div_cancel_right₀ (ne_of_gt hZm_pos)]
      have hterm1 : |condExpLinkD4 L hEven β e H ω₁ - (∫ u : G, h₂ u * Real.exp (d_tilt u) ∂νm) / Zp| ≤ b e' := by
        rw [hlhs1, ← sub_div, abs_div, abs_of_pos hZp_pos, div_le_iff₀ hZp_pos]
        calc |∫ u : G, h₁ u * Real.exp (d_tilt u) ∂νm - ∫ u : G, h₂ u * Real.exp (d_tilt u) ∂νm|
            = |∫ u : G, (h₁ u - h₂ u) * Real.exp (d_tilt u) ∂νm| := by
              have h1i : Integrable (fun u : G => h₁ u * Real.exp (d_tilt u)) νm :=
                (hh₁_c.mul (Real.continuous_exp.comp hd_c)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
              have h2i : Integrable (fun u : G => h₂ u * Real.exp (d_tilt u)) νm :=
                (hh₂_c.mul (Real.continuous_exp.comp hd_c)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
              rw [← integral_sub h1i h2i]
              congr 1; exact integral_congr_ae (Filter.Eventually.of_forall fun _ => by ring)
          _ ≤ ∫ u : G, |(h₁ u - h₂ u) * Real.exp (d_tilt u)| ∂νm := by
              simpa only [Real.norm_eq_abs] using norm_integral_le_integral_norm (μ := νm) (fun u => (h₁ u - h₂ u) * Real.exp (d_tilt u))
          _ ≤ ∫ u : G, b e' * Real.exp (d_tilt u) ∂νm :=
              integral_mono
                ((((hh₁_c.sub hh₂_c).mul (Real.continuous_exp.comp hd_c)).abs).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                ((continuous_const.mul (Real.continuous_exp.comp hd_c)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                (fun u => by
                  rw [abs_mul, abs_of_pos (Real.exp_pos _)]
                  refine mul_le_mul_of_nonneg_right ?_ (le_of_lt (Real.exp_pos _))
                  dsimp [h₁, h₂]; rw [hcomm u, hcomm2 u]; exact hb e' (updateLinkD4 L ω e u) u₁ u₂)
          _ = b e' * Zp := integral_const_mul _ _
      have hterm2 : |(∫ u : G, h₂ u * Real.exp (d_tilt u) ∂νm) / Zp - condExpLinkD4 L hEven β e H ω₂| ≤ b e * α_edge := by
        rw [hlhs2]
        let p_d : G → ℝ := fun u => Real.exp (d_tilt u) / Zp
        let q_d : G → ℝ := fun u => Real.exp (-d_tilt u) / Zq
        have hp_c : Continuous p_d := (Real.continuous_exp.comp hd_c).div_const Zp
        have hq_c : Continuous q_d := (Real.continuous_exp.comp hd_c.neg).div_const Zq
        have hzero : ∫ u : G, (p_d u - q_d u) ∂νm = 0 := by
          rw [integral_sub (hp_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                (hq_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
          dsimp only [p_d, q_d]
          rw [integral_div, integral_div, div_self (ne_of_gt hZp_pos), div_self (ne_of_gt hZq_pos), sub_self]
        have habs_eq : ∫ u : G, |p_d u - q_d u| ∂νm = 2 * ∫ u : G, max (p_d u - q_d u) 0 ∂νm := by
          have hpt : ∀ u : G, max (p_d u - q_d u) 0 = (1 / 2 : ℝ) * (|p_d u - q_d u| + (p_d u - q_d u)) := fun u => by
            by_cases h : 0 ≤ p_d u - q_d u
            · rw [max_eq_left h, abs_of_nonneg h]; ring
            · have hlt := lt_of_not_ge h; rw [max_eq_right (le_of_lt hlt), abs_of_neg hlt]; ring
          have hm : ∫ u : G, max (p_d u - q_d u) 0 ∂νm = (1 / 2 : ℝ) * ∫ u : G, |p_d u - q_d u| ∂νm := by
            have habs_i : Integrable (fun u : G => |p_d u - q_d u|) νm :=
              ((hp_c.sub hq_c).abs).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
            have hsub_i : Integrable (fun u : G => p_d u - q_d u) νm :=
              (hp_c.sub hq_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
            rw [integral_congr_ae (Filter.Eventually.of_forall hpt), integral_const_mul,
                integral_add habs_i hsub_i, hzero, add_zero]
          linarith
        obtain ⟨umax, _, hmax⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hh₂_c.continuousOn
        obtain ⟨umin, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hh₂_c.continuousOn
        let mid : ℝ := (h₂ umax + h₂ umin) / 2
        have hmid : ∀ u : G, |h₂ u - mid| ≤ b e / 2 := fun u => by
          have h1 : h₂ u ≤ h₂ umax := hmax (Set.mem_univ u)
          have h2 : h₂ umin ≤ h₂ u := hmin (Set.mem_univ u)
          have h3 : h₂ umax - h₂ umin ≤ b e := le_trans (le_abs_self _) (hb e ω₂ umax umin)
          dsimp only [mid]; rw [abs_le]; constructor <;> linarith
        have hrew_mid : (∫ u : G, h₂ u * Real.exp (d_tilt u) ∂νm) / Zp -
            (∫ u : G, h₂ u * Real.exp (-d_tilt u) ∂νm) / Zq =
            ∫ u : G, (h₂ u - mid) * (p_d u - q_d u) ∂νm := by
          have hi1 : Integrable (fun u : G => h₂ u * Real.exp (d_tilt u) / Zp) νm :=
            ((hh₂_c.mul (Real.continuous_exp.comp hd_c)).div_const Zp).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
          have hi2 : Integrable (fun u : G => h₂ u * Real.exp (-d_tilt u) / Zq) νm :=
            ((hh₂_c.mul (Real.continuous_exp.comp hd_c.neg)).div_const Zq).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
          have hia : Integrable (fun u : G => (h₂ u - mid) * (p_d u - q_d u)) νm :=
            ((hh₂_c.sub continuous_const).mul (hp_c.sub hq_c)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
          have hib : Integrable (fun u : G => mid * (p_d u - q_d u)) νm :=
            (continuous_const.mul (hp_c.sub hq_c)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
          rw [← integral_div, ← integral_div, ← integral_sub hi1 hi2]
          rw [integral_congr_ae (Filter.Eventually.of_forall fun u => by
                change h₂ u * Real.exp (d_tilt u) / Zp - h₂ u * Real.exp (-d_tilt u) / Zq =
                  (h₂ u - mid) * (p_d u - q_d u) + mid * (p_d u - q_d u)
                dsimp only [p_d, q_d]; ring),
              integral_add hia hib, integral_const_mul, hzero, mul_zero, add_zero]
        rw [hrew_mid]
        calc |∫ u : G, (h₂ u - mid) * (p_d u - q_d u) ∂νm|
            ≤ ∫ u : G, |(h₂ u - mid) * (p_d u - q_d u)| ∂νm := by
              simpa only [Real.norm_eq_abs] using norm_integral_le_integral_norm (μ := νm) (fun u => (h₂ u - mid) * (p_d u - q_d u))
          _ ≤ ∫ u : G, (b e / 2) * |p_d u - q_d u| ∂νm :=
              integral_mono
                ((((hh₂_c.sub continuous_const).mul (hp_c.sub hq_c)).abs).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                ((continuous_const.mul (hp_c.sub hq_c).abs).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                (fun u => by rw [abs_mul]; exact mul_le_mul_of_nonneg_right (hmid u) (abs_nonneg _))
          _ = (b e / 2) * ∫ u : G, |p_d u - q_d u| ∂νm := integral_const_mul _ _
          _ = b e * ∫ u : G, max (p_d u - q_d u) 0 ∂νm := by rw [habs_eq]; ring
          _ ≤ b e * α_edge := mul_le_mul_of_nonneg_left htv_bd (hb_nn e)
      exact le_trans
        (by
          have htri := abs_add_le
            (condExpLinkD4 L hEven β e H ω₁ - (∫ u : G, h₂ u * Real.exp (d_tilt u) ∂νm) / Zp)
            ((∫ u : G, h₂ u * Real.exp (d_tilt u) ∂νm) / Zp - condExpLinkD4 L hEven β e H ω₂)
          simpa only [sub_add_sub_cancel] using htri)
        (by linarith [hterm1, hterm2])
    · rw [if_neg hnbr]
      have := (d4_single_link_dobrushin_tilt_4d L hEven hL4 β hβ0 e H hH b hb_nn hb).2.1 e' ω u₁ u₂
      unfold stepOscD4 at this; simpa [heq, hnbr] using this

private theorem abs_cov_le_quarter_osc_of_pos_exp_f176 {α : Type*}
    (P : (α → ℝ) → Prop) (E : (α → ℝ) → ℝ)
    (hP_const : ∀ c, P (fun _ => c))
    (hP_add : ∀ {f g}, P f → P g → P (fun x => f x + g x))
    (hP_sub : ∀ {f g}, P f → P g → P (fun x => f x - g x))
    (hP_mul : ∀ {f g}, P f → P g → P (fun x => f x * g x))
    (hP_smul : ∀ c {f}, P f → P (fun x => c * f x))
    (hE_one : E (fun _ => 1) = 1)
    (hE_add : ∀ {f g}, P f → P g → E (fun x => f x + g x) = E f + E g)
    (hE_smul : ∀ c {f}, P f → E (fun x => c * f x) = c * E f)
    (hE_nonneg : ∀ {f}, P f → (∀ x, 0 ≤ f x) → 0 ≤ E f)
    (F H : α → ℝ) (hF : P F) (hH : P H)
    (cF cH BF BH : ℝ) (hBF : 0 ≤ BF) (hBH : 0 ≤ BH)
    (hcF : ∀ x, |F x - cF| ≤ BF / 2) (hcH : ∀ x, |H x - cH| ≤ BH / 2) :
    |E (fun x => F x * H x) - E F * E H| ≤ (1 / 4 : ℝ) * BF * BH := by
  have hE_const : ∀ c, E (fun _ => c) = c := fun c => by
    have := hE_smul c (hP_const 1); simpa only [mul_one, hE_one] using this
  have hE_sub : ∀ {f g}, P f → P g → E (fun x => f x - g x) = E f - E g := fun {f g} hf hg => by
    have := hE_add hf (hP_smul (-1) hg); rw [hE_smul (-1) hg] at this
    simpa only [sub_eq_add_neg, neg_one_mul] using this
  have hE_abs : ∀ {f}, P f → (∀ x, |f x| ≤ 1) → |E f| ≤ 1 := fun {f} hf hb => by
    have h1 : 0 ≤ E (fun x => 1 - f x) := hE_nonneg (hP_sub (hP_const 1) hf) fun x => by linarith [(abs_le.mp (hb x)).2]
    have h2 : 0 ≤ E (fun x => 1 + f x) := hE_nonneg (hP_add (hP_const 1) hf) fun x => by linarith [(abs_le.mp (hb x)).1]
    rw [hE_sub (hP_const 1) hf, hE_one] at h1
    rw [hE_add (hP_const 1) hf, hE_one] at h2
    rw [abs_le]; constructor <;> linarith
  have hE_mono : ∀ {f g}, P f → P g → (∀ x, f x ≤ g x) → E f ≤ E g := fun {f g} hf hg hle => by
    have := hE_nonneg (hP_sub hg hf) fun x => by linarith [hle x]
    rw [hE_sub hg hf] at this; linarith
  let f := fun x => F x - cF
  let h := fun x => H x - cH
  have hf : P f := hP_sub hF (hP_const cF)
  have hh : P h := hP_sub hH (hP_const cH)
  have hcov_shift : E (fun x => F x * H x) - E F * E H = E (fun x => f x * h x) - E f * E h := by
    have h1 : (fun x => F x * H x) = fun x => f x * h x + cF * H x + cH * f x := by funext x; dsimp [f, h]; ring
    rw [h1, hE_add (hP_add (hP_mul hf hh) (hP_smul cF hH)) (hP_smul cH hf),
        hE_add (hP_mul hf hh) (hP_smul cF hH), hE_smul cF hH, hE_smul cH hf]
    have hEf : E f = E F - cF := by dsimp [f]; rw [hE_sub hF (hP_const cF), hE_const]
    have hEh : E h = E H - cH := by dsimp [h]; rw [hE_sub hH (hP_const cH), hE_const]
    rw [hEf, hEh]; ring
  rw [hcov_shift]
  let f0 := fun x => f x - E f
  let h0 := fun x => h x - E h
  have hf0 : P f0 := hP_sub hf (hP_const (E f))
  have hh0 : P h0 := hP_sub hh (hP_const (E h))
  have hcov_c : E (fun x => f x * h x) - E f * E h = E (fun x => f0 x * h0 x) := by
    have : (fun x => f0 x * h0 x) = fun x => f x * h x - E h * f x - E f * h x + E f * E h := by funext x; dsimp [f0, h0]; ring
    rw [this, hE_add (hP_sub (hP_sub (hP_mul hf hh) (hP_smul (E h) hf)) (hP_smul (E f) hh)) (hP_const _),
        hE_sub (hP_sub (hP_mul hf hh) (hP_smul (E h) hf)) (hP_smul (E f) hh),
        hE_sub (hP_mul hf hh) (hP_smul (E h) hf), hE_smul (E h) hf, hE_smul (E f) hh, hE_const]; ring
  have hvar : ∀ (g : α → ℝ) (B : ℝ), P g → 0 ≤ B → (∀ x, |g x| ≤ B / 2) →
      E (fun x => (g x - E g) ^ 2) ≤ (B / 2) ^ 2 := fun g B hg hB hbd => by
    have h1 : E (fun x => (g x - E g) ^ 2) = E (fun x => g x ^ 2) - (E g) ^ 2 := by
      have hp1 : P (fun x => g x ^ 2) := by simpa only [sq] using hP_mul hg hg
      rw [show (fun x => (g x - E g) ^ 2) = fun x => g x ^ 2 - (2 * E g) * g x + (E g) ^ 2 by funext x; ring,
          hE_add (hP_sub hp1 (hP_smul (2 * E g) hg)) (hP_const _),
          hE_sub hp1 (hP_smul (2 * E g) hg), hE_smul (2 * E g) hg, hE_const]; ring
    rw [h1]
    have h2 : E (fun x => g x ^ 2) ≤ (B / 2) ^ 2 := by
      rw [← hE_const ((B / 2) ^ 2)]
      refine hE_mono (by simpa only [sq] using hP_mul hg hg) (hP_const _) fun x => ?_
      have hx := abs_le.mp (hbd x); nlinarith
    linarith [sq_nonneg (E g)]
  rw [hcov_c]
  by_cases hBz : BF = 0 ∨ BH = 0
  · rcases hBz with rfl | rfl
    · have : ∀ x, f x = 0 := fun x => abs_nonpos_iff.mp (by simpa using hcF x)
      have hf0z : ∀ x, f0 x = 0 := fun x => by dsimp [f0]; rw [show f = fun _ => 0 from funext this, hE_const]; simp
      rw [show (fun x => f0 x * h0 x) = fun _ => 0 by funext x; rw [hf0z x, zero_mul], hE_const]; simp
    · have : ∀ x, h x = 0 := fun x => abs_nonpos_iff.mp (by simpa using hcH x)
      have hh0z : ∀ x, h0 x = 0 := fun x => by dsimp [h0]; rw [show h = fun _ => 0 from funext this, hE_const]; simp
      rw [show (fun x => f0 x * h0 x) = fun _ => 0 by funext x; rw [hh0z x, mul_zero], hE_const]; simp
  · push_neg at hBz
    have hBFp : 0 < BF := lt_of_le_of_ne hBF (Ne.symm hBz.1)
    have hBHp : 0 < BH := lt_of_le_of_ne hBH (Ne.symm hBz.2)
    have hvf := hvar f BF hf hBF hcF
    have hvh := hvar h BH hh hBH hcH
    have ham_p : ∀ x, f0 x * h0 x ≤ (1 / 2 : ℝ) * ((BH / BF) * f0 x ^ 2 + (BF / BH) * h0 x ^ 2) := fun x => by
      have : 0 ≤ (BH / BF) * f0 x ^ 2 - 2 * (f0 x * h0 x) + (BF / BH) * h0 x ^ 2 := by
        have hsq : 0 ≤ (Real.sqrt (BH / BF) * f0 x - Real.sqrt (BF / BH) * h0 x) ^ 2 := sq_nonneg _
        have h1 : Real.sqrt (BH / BF) ^ 2 = BH / BF := Real.sq_sqrt (div_nonneg hBH hBF)
        have h2 : Real.sqrt (BF / BH) ^ 2 = BF / BH := Real.sq_sqrt (div_nonneg hBF hBH)
        have h3 : Real.sqrt (BH / BF) * Real.sqrt (BF / BH) = 1 := by
          rw [← Real.sqrt_mul (div_nonneg hBH hBF),
              show (BH / BF) * (BF / BH) = 1 by rw [div_mul_div_comm, div_eq_one_iff_eq (mul_ne_zero hBz.1 hBz.2)]; ring,
              Real.sqrt_one]
        calc 0 ≤ (Real.sqrt (BH / BF) * f0 x - Real.sqrt (BF / BH) * h0 x) ^ 2 := hsq
          _ = (Real.sqrt (BH / BF) ^ 2) * f0 x ^ 2 -
              2 * (Real.sqrt (BH / BF) * Real.sqrt (BF / BH)) * (f0 x * h0 x) +
              (Real.sqrt (BF / BH) ^ 2) * h0 x ^ 2 := by ring
          _ = (BH / BF) * f0 x ^ 2 - 2 * (f0 x * h0 x) + (BF / BH) * h0 x ^ 2 := by
              rw [h1, h2, h3]; ring
      linarith
    have ham_n : ∀ x, -(f0 x * h0 x) ≤ (1 / 2 : ℝ) * ((BH / BF) * f0 x ^ 2 + (BF / BH) * h0 x ^ 2) := fun x => by
      have : 0 ≤ (BH / BF) * f0 x ^ 2 + 2 * (f0 x * h0 x) + (BF / BH) * h0 x ^ 2 := by
        have hsq : 0 ≤ (Real.sqrt (BH / BF) * f0 x + Real.sqrt (BF / BH) * h0 x) ^ 2 := sq_nonneg _
        have h1 : Real.sqrt (BH / BF) ^ 2 = BH / BF := Real.sq_sqrt (div_nonneg hBH hBF)
        have h2 : Real.sqrt (BF / BH) ^ 2 = BF / BH := Real.sq_sqrt (div_nonneg hBF hBH)
        have h3 : Real.sqrt (BH / BF) * Real.sqrt (BF / BH) = 1 := by
          rw [← Real.sqrt_mul (div_nonneg hBH hBF),
              show (BH / BF) * (BF / BH) = 1 by rw [div_mul_div_comm, div_eq_one_iff_eq (mul_ne_zero hBz.1 hBz.2)]; ring,
              Real.sqrt_one]
        calc 0 ≤ (Real.sqrt (BH / BF) * f0 x + Real.sqrt (BF / BH) * h0 x) ^ 2 := hsq
          _ = (Real.sqrt (BH / BF) ^ 2) * f0 x ^ 2 +
              2 * (Real.sqrt (BH / BF) * Real.sqrt (BF / BH)) * (f0 x * h0 x) +
              (Real.sqrt (BF / BH) ^ 2) * h0 x ^ 2 := by ring
          _ = (BH / BF) * f0 x ^ 2 + 2 * (f0 x * h0 x) + (BF / BH) * h0 x ^ 2 := by
              rw [h1, h2, h3]; ring
      linarith
    have hf02 : P (fun x => f0 x ^ 2) := by simpa only [sq] using hP_mul hf0 hf0
    have hh02 : P (fun x => h0 x ^ 2) := by simpa only [sq] using hP_mul hh0 hh0
    have hbd_rhs : (1 / 2 : ℝ) * E (fun x => (BH / BF) * f0 x ^ 2 + (BF / BH) * h0 x ^ 2) ≤ (1 / 4 : ℝ) * BF * BH := by
      rw [hE_add (hP_smul _ hf02) (hP_smul _ hh02), hE_smul _ hf02, hE_smul _ hh02]
      have h1 : (BH / BF) * E (fun x => f0 x ^ 2) ≤ (BH / BF) * (BF / 2) ^ 2 :=
        mul_le_mul_of_nonneg_left hvf (div_nonneg hBH hBF)
      have h2 : (BF / BH) * E (fun x => h0 x ^ 2) ≤ (BF / BH) * (BH / 2) ^ 2 :=
        mul_le_mul_of_nonneg_left hvh (div_nonneg hBF hBH)
      have h3 : (BH / BF) * (BF / 2) ^ 2 = (1 / 4 : ℝ) * BF * BH := by
        rw [show (BF / 2) ^ 2 = BF * (BF / 4) by ring, ← mul_assoc, div_mul_cancel₀ _ hBz.1]; ring
      have h4 : (BF / BH) * (BH / 2) ^ 2 = (1 / 4 : ℝ) * BF * BH := by
        rw [show (BH / 2) ^ 2 = BH * (BH / 4) by ring, ← mul_assoc, div_mul_cancel₀ _ hBz.2]; ring
      linarith
    have hP_rhs : P (fun x => (1 / 2 : ℝ) * ((BH / BF) * f0 x ^ 2 + (BF / BH) * h0 x ^ 2)) :=
      hP_smul _ (hP_add (hP_smul _ hf02) (hP_smul _ hh02))
    have hpos := hE_mono (hP_mul hf0 hh0) hP_rhs ham_p
    have hneg := hE_mono (hP_smul (-1) (hP_mul hf0 hh0)) hP_rhs (fun x => by simpa only [neg_one_mul] using ham_n x)
    rw [hE_smul (1 / 2 : ℝ) (hP_add (hP_smul _ hf02) (hP_smul _ hh02))] at hpos hneg
    rw [hE_smul (-1 : ℝ) (hP_mul hf0 hh0)] at hneg
    rw [abs_le]; constructor <;> linarith

private theorem wilsonCovD4_le_quarter_osc_f176 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (F H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) (hH : Continuous H)
    (BF BH : ℝ) (hBF : 0 ≤ BF) (hBH : 0 ≤ BH)
    (hF_osc : ∀ ω₁ ω₂, |F ω₁ - F ω₂| ≤ BF) (hH_osc : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ BH) :
    |wilsonCovD4 L hEven β F H| ≤ (1 / 4 : ℝ) * BF * BH := by
  let W := wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
  have hW_c : Continuous W := wilsonBoltzmannWeightD4_cont_f176 L hEven β
  have hZ_pos : 0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β :=
    pos_integral_of_pos_cont_f176 (wilsonHaarD4 L (SUNGroup 3)) W hW_c (fun _ => Real.exp_pos _)
  have hmid : ∀ (φ : GaugeFieldD4 L (SUNGroup 3) → ℝ) (B : ℝ), Continuous φ →
      (∀ ω₁ ω₂, |φ ω₁ - φ ω₂| ≤ B) → ∃ c : ℝ, ∀ ω, |φ ω - c| ≤ B / 2 := fun φ B hφ hosc => by
    obtain ⟨wmax, _, hmax⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hφ.continuousOn
    obtain ⟨wmin, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hφ.continuousOn
    refine ⟨(φ wmax + φ wmin) / 2, fun ω => ?_⟩
    have h1 : φ ω ≤ φ wmax := hmax (Set.mem_univ ω)
    have h2 : φ wmin ≤ φ ω := hmin (Set.mem_univ ω)
    have h3 : φ wmax - φ wmin ≤ B := le_trans (le_abs_self _) (hosc wmax wmin)
    rw [abs_le]; constructor <;> linarith
  obtain ⟨cF, hcF⟩ := hmid F BF hF hF_osc
  obtain ⟨cH, hcH⟩ := hmid H BH hH hH_osc
  have hE_one : wilsonExpectD4 L hEven β (fun _ => 1) = 1 := by
    unfold wilsonExpectD4; simp only [one_mul]; exact div_self (ne_of_gt hZ_pos)
  have hE_add : ∀ {f g : GaugeFieldD4 L (SUNGroup 3) → ℝ}, Continuous f → Continuous g →
      wilsonExpectD4 L hEven β (fun ω => f ω + g ω) = wilsonExpectD4 L hEven β f + wilsonExpectD4 L hEven β g :=
    fun {f g} hf hg => by
      unfold wilsonExpectD4
      rw [show (fun ω => (f ω + g ω) * W ω) = (fun ω => f ω * W ω + g ω * W ω) by funext ω; ring,
          integral_add (f := fun ω => f ω * W ω) (g := fun ω => g ω * W ω)
            ((hf.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            ((hg.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)),
          add_div]
  have hE_smul : ∀ (c : ℝ) {f : GaugeFieldD4 L (SUNGroup 3) → ℝ}, Continuous f →
      wilsonExpectD4 L hEven β (fun ω => c * f ω) = c * wilsonExpectD4 L hEven β f :=
    fun c {f} _ => by
      unfold wilsonExpectD4
      rw [show (fun ω => c * f ω * W ω) = (fun ω => c * (f ω * W ω)) by funext ω; ring,
          integral_const_mul, mul_div_assoc]
  have hE_nonneg : ∀ {f : GaugeFieldD4 L (SUNGroup 3) → ℝ}, Continuous f → (∀ ω, 0 ≤ f ω) →
      0 ≤ wilsonExpectD4 L hEven β f := fun {f} _ hnn => by
    unfold wilsonExpectD4
    exact div_nonneg (integral_nonneg fun ω => mul_nonneg (hnn ω) (le_of_lt (Real.exp_pos _))) (le_of_lt hZ_pos)
  have hcov_eq : wilsonCovD4 L hEven β F H =
      wilsonExpectD4 L hEven β (fun ω => F ω * H ω) -
        wilsonExpectD4 L hEven β F * wilsonExpectD4 L hEven β H := by
    unfold wilsonCovD4
    let mF := wilsonExpectD4 L hEven β F
    let mH := wilsonExpectD4 L hEven β H
    have hE_const : ∀ c : ℝ, wilsonExpectD4 L hEven β (fun _ => c) = c := fun c => by
      simpa only [mul_one, hE_one] using hE_smul c (f := fun _ => 1) continuous_const
    have hE_sub : ∀ {f g : GaugeFieldD4 L (SUNGroup 3) → ℝ}, Continuous f → Continuous g →
        wilsonExpectD4 L hEven β (fun ω => f ω - g ω) = wilsonExpectD4 L hEven β f - wilsonExpectD4 L hEven β g :=
      fun {f g} hf hg => by
        have h := hE_add (f := f) (g := fun ω => (-1) * g ω) hf ((continuous_const (y := (-1 : ℝ))).mul hg)
        rw [hE_smul (-1) (f := g) hg] at h
        simpa only [sub_eq_add_neg, neg_one_mul] using h
    rw [show (fun ω => (F ω - mF) * (H ω - mH)) =
        (fun ω => F ω * H ω - mH * F ω - mF * H ω + mF * mH) by funext ω; ring,
        hE_add (f := fun ω => F ω * H ω - mH * F ω - mF * H ω) (g := fun _ => mF * mH)
          (((hF.mul hH).sub (continuous_const.mul hF)).sub (continuous_const.mul hH)) continuous_const,
        hE_sub (f := fun ω => F ω * H ω - mH * F ω) (g := fun ω => mF * H ω)
          ((hF.mul hH).sub (continuous_const.mul hF)) (continuous_const.mul hH),
        hE_sub (f := fun ω => F ω * H ω) (g := fun ω => mH * F ω)
          (hF.mul hH) (continuous_const.mul hF),
        hE_smul mH (f := F) hF, hE_smul mF (f := H) hH, hE_const (mF * mH)]
    ring
  rw [hcov_eq]
  exact abs_cov_le_quarter_osc_of_pos_exp_f176 Continuous (wilsonExpectD4 L hEven β)
    (fun _ => continuous_const) (fun hf hg => hf.add hg) (fun hf hg => hf.sub hg)
    (fun hf hg => hf.mul hg) (fun _ {f} hf => continuous_const.mul hf)
    hE_one hE_add hE_smul hE_nonneg
    F H hF hH cF cH BF BH hBF hBH hcF hcH

/-- 4. **General `F169` `D₄` Weingarten `(2,2)` Pinsker weighted-sweep clustering** for any `β > 0`
       with `16 · α_edge(β) < 1`. -/
theorem d4_su3_shared_adjugate_hellinger_cosh_dobrushin_clustering_gen_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (β : ℝ) (hβ : 0 < β) (hβ1 : β ≤ 1)
    (hα_lt :
      let φ8 : ℝ := (Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2
      let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
      let ψ : ℝ := 1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16
      let C_ub : ℝ := 1 + ψ * (1 / 4 : ℝ) * e_f2
      16 * (Real.sqrt (C_ub ^ 2 - 1) / C_ub) < 1)
    (S_F S_G : Finset (SiteD4 L × Fin 12))
    (F H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) (hH : Continuous H)
    (hF_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ S_F, ω₁ e = ω₂ e) → F ω₁ = F ω₂)
    (oscF : ℝ) (hoscF_nn : 0 ≤ oscF) (hoscF : ∀ ω₁ ω₂, |F ω₁ - F ω₂| ≤ oscF)
    (b0 : (SiteD4 L × Fin 12) → ℝ) (hb0_nn : ∀ v, 0 ≤ b0 v)
    (hb0_supp : ∀ v, v ∉ S_G → b0 v = 0)
    (hb0 : ∀ v ω u₁ u₂, |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b0 v)
    (t₀ : ℕ) (ht₀ : t₀ < L) (d_F d_G : ℕ)
    (hdF : ∀ u ∈ S_F, d_F ≤ torusTimeDist L u.1.1.1.val t₀)
    (hdG : ∀ v ∈ S_G, torusTimeDist L v.1.1.1.val t₀ ≤ d_G) :
    let φ8 : ℝ := (Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2
    let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
    let ψ : ℝ := 1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16
    let C_ub : ℝ := 1 + ψ * (1 / 4 : ℝ) * e_f2
    let α : ℝ := 16 * (Real.sqrt (C_ub ^ 2 - 1) / C_ub)
    |wilsonCovD4 L hEven β F H| ≤
      (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) := by
  intro φ8 e_f2 ψ C_ub α
  let α_edge : ℝ := Real.sqrt (C_ub ^ 2 - 1) / C_ub
  have hα_eq : 16 * α_edge = α := rfl
  have hφ8_nn : 0 ≤ φ8 := div_nonneg (by linarith [Real.add_one_le_exp (8 * β)]) (sq_nonneg _)
  have hef2_p : 0 < e_f2 := by dsimp only [e_f2]; positivity
  have hψ_p : 0 < ψ := by dsimp only [ψ]; positivity
  have hC_gt1 : 1 < C_ub := by dsimp only [C_ub]; nlinarith
  have hαe_nn : 0 ≤ α_edge := div_nonneg (Real.sqrt_nonneg _) (by linarith)
  have hα_nn : 0 ≤ α := by positivity
  have hinc := fun e => d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e
  have hstep_nn : ∀ e b, (∀ v, 0 ≤ b v) → ∀ v, 0 ≤ stepOscD4 L hEven α_edge e b v := by
    intro e b hb v; unfold stepOscD4; split_ifs
    · exact le_refl 0
    · exact add_nonneg (hb v) (mul_nonneg hαe_nn (hb e))
    · exact hb v
  have hΦ_mono : ∀ (ρ : ℝ), 1 ≤ ρ → ρ * α ≤ 1 →
      ∀ (e : SiteD4 L × Fin 12) (b : (SiteD4 L × Fin 12) → ℝ), (∀ v, 0 ≤ b v) →
      (∑ v : SiteD4 L × Fin 12, ρ ^ torusTimeDist L v.1.1.1.val t₀ * stepOscD4 L hEven α_edge e b v) ≤
      (∑ v : SiteD4 L × Fin 12, ρ ^ torusTimeDist L v.1.1.1.val t₀ * b v) := by
    intro ρ hρ1 hρα e b hb
    set w : (SiteD4 L × Fin 12) → ℝ := fun v => ρ ^ torusTimeDist L v.1.1.1.val t₀
    have hw_nn : ∀ v, 0 ≤ w v := fun v => pow_nonneg (by linarith) _
    have hdiff_sum : (∑ v, w v * stepOscD4 L hEven α_edge e b v) - (∑ v, w v * b v) =
        ∑ v, w v * (stepOscD4 L hEven α_edge e b v - b v) := by
      rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
    have hnbr_sum : ∑ v ∈ (nbrLinks16D4 L hEven e).toFinset, w v * (α_edge * b e) ≤ w e * b e := by
      have hcard : (nbrLinks16D4 L hEven e).toFinset.card = 16 := by
        rw [List.toFinset_card_of_nodup (hinc e).2.2.1, (hinc e).2.1]
      calc ∑ v ∈ (nbrLinks16D4 L hEven e).toFinset, w v * (α_edge * b e)
          ≤ ∑ _v ∈ (nbrLinks16D4 L hEven e).toFinset, (ρ * w e) * (α_edge * b e) :=
            Finset.sum_le_sum fun v hv => by
              have hd := nbrLinks16D4_time_dist_step_f176 L hEven e v (List.mem_toFinset.mp hv) t₀ ht₀
              have hwv : w v ≤ ρ * w e := by
                calc w v = ρ ^ torusTimeDist L v.1.1.1.val t₀ := rfl
                  _ ≤ ρ ^ (torusTimeDist L e.1.1.1.val t₀ + 1) := pow_le_pow_right₀ hρ1 hd
                  _ = ρ * w e := by rw [pow_succ]; ring
              exact mul_le_mul_of_nonneg_right hwv (mul_nonneg hαe_nn (hb e))
        _ = (16 : ℝ) * (ρ * w e * (α_edge * b e)) := by simp [hcard]
        _ = (ρ * α) * (w e * b e) := by rw [← hα_eq]; ring
        _ ≤ 1 * (w e * b e) := mul_le_mul_of_nonneg_right hρα (mul_nonneg (hw_nn e) (hb e))
        _ = w e * b e := one_mul _
    have hrew : ∑ v, w v * (stepOscD4 L hEven α_edge e b v - b v) =
        -(w e * b e) + ∑ v ∈ (nbrLinks16D4 L hEven e).toFinset, w v * (α_edge * b e) := by
      have hterm : ∀ v, w v * (stepOscD4 L hEven α_edge e b v - b v) =
          (if v = e then -(w e * b e) else 0) +
          (if v ∈ (nbrLinks16D4 L hEven e).toFinset then w v * (α_edge * b e) else 0) := by
        intro v; unfold stepOscD4
        by_cases hve : v = e
        · subst hve; simp [(hinc v).2.2.2.1]
        · by_cases hvn : v ∈ nbrLinks16D4 L hEven e <;> simp [hve, hvn]
      simp_rw [hterm]
      rw [Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.sum_ite_mem, Finset.univ_inter,
          if_pos (Finset.mem_univ e)]
    linarith
  set compF : Finset (SiteD4 L × Fin 12) := Finset.univ \ S_F
  set es : List (SiteD4 L × Fin 12) := compF.toList
  have hes_nodup : es.Nodup := Finset.nodup_toList compF
  have hmem_es : ∀ v, v ∈ es ↔ v ∉ S_F := fun v => by simp [es, compF]
  have hsweep_contract : ∀ (b : (SiteD4 L × Fin 12) → ℝ), (∀ v, 0 ≤ b v) →
      (∑ v ∈ compF, sweepOscD4 L hEven α_edge es b v) ≤ α * (∑ v ∈ compF, b v) := by
    intro b hb
    have hind : ∀ (l : List (SiteD4 L × Fin 12)), l.Nodup → (∀ e ∈ l, e ∈ compF) →
        ∃ A : ℝ, 0 ≤ A ∧
          (1 - α) * A ≤ (∑ v ∈ compF, b v) - (∑ v ∈ compF, sweepOscD4 L hEven α_edge l b v) ∧
          (∑ v ∈ l.toFinset, sweepOscD4 L hEven α_edge l b v) ≤ α * A := by
      intro l hlnd hlsub; induction l using List.reverseRecOn with
      | nil => exact ⟨0, le_refl 0, by simp [sweepOscD4], by simp [sweepOscD4]⟩
      | append_singleton init e ih =>
        rw [List.nodup_append] at hlnd
        have he_not : e ∉ init := fun hm => hlnd.2.2 e hm e (by simp) rfl
        have he_in : e ∈ compF := hlsub e (by simp)
        obtain ⟨A, hA_nn, hA_tel, hA_rem⟩ := ih hlnd.1 (fun x hx => hlsub x (by simp [hx]))
        set b_mid := sweepOscD4 L hEven α_edge init b
        have hb_mid_nn : ∀ v, 0 ≤ b_mid v := by
          have : ∀ (ls : List (SiteD4 L × Fin 12)), ∀ v, 0 ≤ sweepOscD4 L hEven α_edge ls b v := by
            intro ls; induction ls using List.reverseRecOn with
            | nil => exact hb
            | append_singleton pre x ihp =>
              intro v; unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
              exact hstep_nn x _ ihp v
          exact this init
        set a := b_mid e
        have ha_nn : 0 ≤ a := hb_mid_nn e
        have hstep_eq : sweepOscD4 L hEven α_edge (init ++ [e]) b = stepOscD4 L hEven α_edge e b_mid := by
          dsimp only [b_mid]; unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
        have hsum_drop : (∑ v ∈ compF, stepOscD4 L hEven α_edge e b_mid v) - (∑ v ∈ compF, b_mid v) ≤
            -(1 - α) * a := by
          rw [← Finset.sum_sub_distrib]
          have hterm : ∀ v ∈ compF, stepOscD4 L hEven α_edge e b_mid v - b_mid v =
              (if v = e then -a else 0) +
              (if v ∈ (nbrLinks16D4 L hEven e).toFinset then α_edge * a else 0) := by
            intro v _; unfold stepOscD4
            by_cases hve : v = e
            · subst hve; simp [a, (hinc v).2.2.2.1]
            · by_cases hvn : v ∈ nbrLinks16D4 L hEven e <;> simp [hve, hvn, a]
          rw [Finset.sum_congr rfl hterm, Finset.sum_add_distrib, Finset.sum_ite_eq', if_pos he_in,
              Finset.sum_ite_mem]
          have hnbr_card : (compF ∩ (nbrLinks16D4 L hEven e).toFinset).card ≤ 16 :=
            le_trans (Finset.card_le_card Finset.inter_subset_right)
              (by rw [List.toFinset_card_of_nodup (hinc e).2.2.1, (hinc e).2.1])
          have : ∑ _v ∈ compF ∩ (nbrLinks16D4 L hEven e).toFinset, α_edge * a ≤ α * a := by
            rw [Finset.sum_const, nsmul_eq_mul]
            calc ((compF ∩ (nbrLinks16D4 L hEven e).toFinset).card : ℝ) * (α_edge * a)
                ≤ (16 : ℝ) * (α_edge * a) := mul_le_mul_of_nonneg_right (by exact_mod_cast hnbr_card) (mul_nonneg hαe_nn ha_nn)
              _ = α * a := by rw [← mul_assoc, ← hα_eq]
          linarith
        have hrem_next : ∑ v ∈ (init ++ [e]).toFinset, stepOscD4 L hEven α_edge e b_mid v ≤ α * (A + a) := by
          have hset_eq : (init ++ [e]).toFinset = insert e init.toFinset := by ext x; simp
          have he_nf : e ∉ init.toFinset := by simpa using he_not
          rw [hset_eq, Finset.sum_insert he_nf, show stepOscD4 L hEven α_edge e b_mid e = 0 by simp [stepOscD4], zero_add]
          have hsplit : ∑ v ∈ init.toFinset, stepOscD4 L hEven α_edge e b_mid v =
              (∑ v ∈ init.toFinset, b_mid v) +
              ∑ v ∈ init.toFinset ∩ (nbrLinks16D4 L hEven e).toFinset, α_edge * a := by
            rw [← Finset.sum_ite_mem init.toFinset (nbrLinks16D4 L hEven e).toFinset (fun _ => α_edge * a),
                ← Finset.sum_add_distrib]
            refine Finset.sum_congr rfl fun v hv => by
              have hne : v ≠ e := fun h => he_nf (h ▸ hv)
              unfold stepOscD4; rw [if_neg hne]
              by_cases hvn : v ∈ nbrLinks16D4 L hEven e <;> simp [hvn, a]
          rw [hsplit]
          have hcard2 : (init.toFinset ∩ (nbrLinks16D4 L hEven e).toFinset).card ≤ 16 :=
            le_trans (Finset.card_le_card Finset.inter_subset_right)
              (by rw [List.toFinset_card_of_nodup (hinc e).2.2.1, (hinc e).2.1])
          have hadd_le : ∑ _v ∈ init.toFinset ∩ (nbrLinks16D4 L hEven e).toFinset, α_edge * a ≤ α * a := by
            rw [Finset.sum_const, nsmul_eq_mul]
            calc ((init.toFinset ∩ (nbrLinks16D4 L hEven e).toFinset).card : ℝ) * (α_edge * a)
                ≤ (16 : ℝ) * (α_edge * a) := mul_le_mul_of_nonneg_right (by exact_mod_cast hcard2) (mul_nonneg hαe_nn ha_nn)
              _ = α * a := by rw [← mul_assoc, ← hα_eq]
          linarith
        exact ⟨A + a, add_nonneg hA_nn ha_nn, by rw [hstep_eq]; linarith, by rw [hstep_eq]; exact hrem_next⟩
    obtain ⟨A, hA_nn, htel, hrem⟩ := hind es hes_nodup (fun e he => by simpa [es] using he)
    have htofin : es.toFinset = compF := by simp [es]
    rw [htofin] at hrem
    have h1mα : 0 < 1 - α := by linarith
    have hcomb : (1 - α) * (∑ v ∈ compF, sweepOscD4 L hEven α_edge es b v) ≤
        α * ((∑ v ∈ compF, b v) - (∑ v ∈ compF, sweepOscD4 L hEven α_edge es b v)) := by nlinarith
    linarith
  have hiter_props : ∀ n : ℕ,
      let Hn := (sweepLinksD4 L hEven β es)^[n] H
      let bn := (sweepOscD4 L hEven α_edge es)^[n] b0
      Continuous Hn ∧
      (∀ v, 0 ≤ bn v) ∧
      (∀ v ω u₁ u₂, |Hn (updateLinkD4 L ω v u₁) - Hn (updateLinkD4 L ω v u₂)| ≤ bn v) ∧
      wilsonCovD4 L hEven β F Hn = wilsonCovD4 L hEven β F H := by
    have hsingle_list : ∀ (ls : List (SiteD4 L × Fin 12)), (∀ e ∈ ls, e ∉ S_F) →
        ∀ (H0 : GaugeFieldD4 L (SUNGroup 3) → ℝ) (b : (SiteD4 L × Fin 12) → ℝ),
          Continuous H0 → (∀ v, 0 ≤ b v) →
          (∀ v ω u₁ u₂, |H0 (updateLinkD4 L ω v u₁) - H0 (updateLinkD4 L ω v u₂)| ≤ b v) →
          Continuous (sweepLinksD4 L hEven β ls H0) ∧
          (∀ v, 0 ≤ sweepOscD4 L hEven α_edge ls b v) ∧
          (∀ v ω u₁ u₂, |sweepLinksD4 L hEven β ls H0 (updateLinkD4 L ω v u₁) -
              sweepLinksD4 L hEven β ls H0 (updateLinkD4 L ω v u₂)| ≤ sweepOscD4 L hEven α_edge ls b v) ∧
          wilsonCovD4 L hEven β F (sweepLinksD4 L hEven β ls H0) = wilsonCovD4 L hEven β F H0 := by
      intro ls; induction ls using List.reverseRecOn with
      | nil => intro _ H0 b hHc hbn hbb; exact ⟨hHc, hbn, hbb, rfl⟩
      | append_singleton init e ih =>
        intro hsub H0 b hHc hbn hbb
        obtain ⟨hi_c, hi_nn, hi_b, hi_cov⟩ := ih (fun x hx => hsub x (by simp [hx])) H0 b hHc hbn hbb
        have he_not : e ∉ S_F := hsub e (by simp)
        have hF_indep : ∀ ω u₁ u₂, F (updateLinkD4 L ω e u₁) = F (updateLinkD4 L ω e u₂) :=
          fun ω u₁ u₂ => hF_supp _ _ fun z hz => by
            have hne : z ≠ e := fun h => he_not (h ▸ hz)
            simp [updateLinkD4, hne]
        have hsw_eq : sweepLinksD4 L hEven β (init ++ [e]) H0 =
            condExpLinkD4 L hEven β e (sweepLinksD4 L hEven β init H0) := by
          unfold sweepLinksD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
        have hbo_eq : sweepOscD4 L hEven α_edge (init ++ [e]) b =
            stepOscD4 L hEven α_edge e (sweepOscD4 L hEven α_edge init b) := by
          unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
        rw [hsw_eq, hbo_eq]
        exact ⟨condExpLinkD4_cont_f176 L hEven β e _ hi_c,
               hstep_nn e _ hi_nn,
               d4_su3_shared_adjugate_hellinger_cosh_single_link_tilt_4d L hEven hL4 β hβ hβ1 e _ hi_c _ hi_nn hi_b,
               ((d4_single_link_dobrushin_tilt_4d L hEven hL4 β (le_of_lt hβ) e _ hi_c _ hi_nn hi_b).2.2 F hF hF_indep).trans hi_cov⟩
    intro n; induction n with
    | zero => exact ⟨hH, hb0_nn, hb0, rfl⟩
    | succ k ih =>
      obtain ⟨hc, hnn, hbd, hcov⟩ := ih
      have hstep := hsingle_list es (fun e he => (hmem_es e).mp he) _ _ hc hnn hbd
      rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
      exact ⟨hstep.1, hstep.2.1, hstep.2.2.1, hstep.2.2.2.trans hcov⟩
  have hS_bound : ∀ n : ℕ,
      let bn := (sweepOscD4 L hEven α_edge es)^[n] b0
      (∑ v ∈ S_F, bn v) ≤ (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) ∧
      (∑ v ∈ compF, bn v) ≤ (∑ v ∈ S_G, b0 v) * α ^ n := by
    let ρ : ℝ := α⁻¹
    have hα_pos : 0 < α :=
      mul_pos (by norm_num) (div_pos (Real.sqrt_pos.mpr (by nlinarith)) (by linarith))
    have hρ1 : 1 ≤ ρ := by dsimp only [ρ]; exact one_le_inv₀ hα_pos |>.mpr (le_of_lt hα_lt)
    have hρα : ρ * α ≤ 1 := by dsimp only [ρ]; rw [inv_mul_cancel₀ (ne_of_gt hα_pos)]
    have hΦ_sweep : ∀ (ls : List (SiteD4 L × Fin 12)) (b : (SiteD4 L × Fin 12) → ℝ),
        (∀ v, 0 ≤ b v) →
        (∑ v, ρ ^ torusTimeDist L v.1.1.1.val t₀ * sweepOscD4 L hEven α_edge ls b v) ≤
        (∑ v, ρ ^ torusTimeDist L v.1.1.1.val t₀ * b v) := by
      intro ls; induction ls using List.reverseRecOn with
      | nil => intro b _; exact le_refl _
      | append_singleton init e ih =>
        intro b hb
        have hmid_nn : ∀ v, 0 ≤ sweepOscD4 L hEven α_edge init b v := by
          have : ∀ (l : List (SiteD4 L × Fin 12)), ∀ v, 0 ≤ sweepOscD4 L hEven α_edge l b v := by
            intro l; induction l using List.reverseRecOn with
            | nil => exact hb
            | append_singleton pre x ihp =>
              intro v; unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
              exact hstep_nn x _ ihp v
          exact this init
        unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
        exact le_trans (hΦ_mono ρ hρ1 hρα e _ hmid_nn) (ih b hb)
    intro n
    have hΦ_n : ∑ v, ρ ^ torusTimeDist L v.1.1.1.val t₀ * (sweepOscD4 L hEven α_edge es)^[n] b0 v ≤
        ∑ v, ρ ^ torusTimeDist L v.1.1.1.val t₀ * b0 v := by
      induction n with
      | zero => exact le_refl _
      | succ k ih =>
        rw [Function.iterate_succ_apply']
        exact le_trans (hΦ_sweep es _ (hiter_props k).2.1) ih
    have hΦ_0 : ∑ v, ρ ^ torusTimeDist L v.1.1.1.val t₀ * b0 v ≤ ρ ^ d_G * ∑ v ∈ S_G, b0 v := by
      have hrew : ∑ v, ρ ^ torusTimeDist L v.1.1.1.val t₀ * b0 v =
          ∑ v ∈ S_G, ρ ^ torusTimeDist L v.1.1.1.val t₀ * b0 v := by
        symm; refine Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => ?_
        rw [hb0_supp v hv, mul_zero]
      rw [hrew, Finset.mul_sum]
      exact Finset.sum_le_sum fun v hv =>
        mul_le_mul_of_nonneg_right (pow_le_pow_right₀ hρ1 (hdG v hv)) (hb0_nn v)
    have hSF_le : (∑ v ∈ S_F, (sweepOscD4 L hEven α_edge es)^[n] b0 v) ≤ (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) := by
      by_cases hdg : d_F ≤ d_G
      · rw [Nat.sub_eq_zero_of_le hdg, pow_zero, mul_one]
        have htot : ∀ k : ℕ, (∑ v, (sweepOscD4 L hEven α_edge es)^[k] b0 v) ≤ ∑ v, b0 v := by
          intro k; induction k with
          | zero => exact le_refl _
          | succ m ihm =>
            rw [Function.iterate_succ_apply']
            have hsw_tot : ∀ (ls : List (SiteD4 L × Fin 12)) (b : (SiteD4 L × Fin 12) → ℝ), (∀ v, 0 ≤ b v) →
                (∑ v, sweepOscD4 L hEven α_edge ls b v) ≤ ∑ v, b v := by
              intro ls; induction ls using List.reverseRecOn with
              | nil => intro b _; exact le_refl _
              | append_singleton pre e ihp =>
                intro b hb
                have hmn : ∀ v, 0 ≤ sweepOscD4 L hEven α_edge pre b v := by
                  have : ∀ (l : List (SiteD4 L × Fin 12)), ∀ v, 0 ≤ sweepOscD4 L hEven α_edge l b v := by
                    intro l; induction l using List.reverseRecOn with
                    | nil => exact hb
                    | append_singleton pr x ip =>
                      intro v; unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
                      exact hstep_nn x _ ip v
                  exact this pre
                unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
                have h1 := hΦ_mono 1 (le_refl 1) (by linarith) e _ hmn
                simp only [one_pow, one_mul] at h1
                exact le_trans h1 (ihp b hb)
            exact le_trans (hsw_tot es _ (hiter_props m).2.1) ihm
        calc ∑ v ∈ S_F, (sweepOscD4 L hEven α_edge es)^[n] b0 v
            ≤ ∑ v, (sweepOscD4 L hEven α_edge es)^[n] b0 v :=
              Finset.sum_le_univ_sum_of_nonneg (hiter_props n).2.1
          _ ≤ ∑ v, b0 v := htot n
          _ = ∑ v ∈ S_G, b0 v := by
              symm; exact Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => hb0_supp v hv
      · have hle : d_G ≤ d_F := le_of_not_ge hdg
        have hlo : ρ ^ d_F * ∑ v ∈ S_F, (sweepOscD4 L hEven α_edge es)^[n] b0 v ≤
            ∑ v, ρ ^ torusTimeDist L v.1.1.1.val t₀ * (sweepOscD4 L hEven α_edge es)^[n] b0 v := by
          rw [Finset.mul_sum]
          calc _ ≤ ∑ v ∈ S_F, ρ ^ torusTimeDist L v.1.1.1.val t₀ * (sweepOscD4 L hEven α_edge es)^[n] b0 v :=
                Finset.sum_le_sum fun v hv =>
                  mul_le_mul_of_nonneg_right (pow_le_pow_right₀ hρ1 (hdF v hv)) ((hiter_props n).2.1 v)
            _ ≤ _ := Finset.sum_le_univ_sum_of_nonneg fun v =>
                mul_nonneg (pow_nonneg (by linarith) _) ((hiter_props n).2.1 v)
        have hcomb : ρ ^ d_F * ∑ v ∈ S_F, (sweepOscD4 L hEven α_edge es)^[n] b0 v ≤
            ρ ^ d_G * ∑ v ∈ S_G, b0 v := le_trans hlo (le_trans hΦ_n hΦ_0)
        have hcancel : ρ ^ d_F = ρ ^ d_G * ρ ^ (d_F - d_G) := by
          rw [← pow_add, Nat.add_sub_cancel' hle]
        rw [hcancel, mul_assoc] at hcomb
        have hdiv := le_of_mul_le_mul_left hcomb (pow_pos (by linarith : 0 < ρ) d_G)
        have hρ_inv : (ρ ^ (d_F - d_G))⁻¹ = α ^ (d_F - d_G) := by
          dsimp only [ρ]; rw [inv_pow, inv_inv]
        calc ∑ v ∈ S_F, (sweepOscD4 L hEven α_edge es)^[n] b0 v
            = (ρ ^ (d_F - d_G))⁻¹ * (ρ ^ (d_F - d_G) * ∑ v ∈ S_F, (sweepOscD4 L hEven α_edge es)^[n] b0 v) := by
                rw [← mul_assoc, inv_mul_cancel₀ (ne_of_gt (pow_pos (by linarith : 0 < ρ) _)), one_mul]
          _ ≤ (ρ ^ (d_F - d_G))⁻¹ * (∑ v ∈ S_G, b0 v) :=
              mul_le_mul_of_nonneg_left hdiv (le_of_lt (inv_pos.mpr (pow_pos (by linarith : 0 < ρ) _)))
          _ = (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) := by rw [hρ_inv, mul_comm]
    have hcomp_le : ∀ m : ℕ, (∑ v ∈ compF, (sweepOscD4 L hEven α_edge es)^[m] b0 v) ≤ (∑ v ∈ S_G, b0 v) * α ^ m := by
      intro m; induction m with
      | zero =>
        rw [pow_zero, mul_one]
        calc ∑ v ∈ compF, b0 v ≤ ∑ v, b0 v := Finset.sum_le_univ_sum_of_nonneg hb0_nn
          _ = ∑ v ∈ S_G, b0 v := by
              symm; exact Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => hb0_supp v hv
      | succ k ih =>
        rw [Function.iterate_succ_apply', pow_succ]
        calc ∑ v ∈ compF, sweepOscD4 L hEven α_edge es ((sweepOscD4 L hEven α_edge es)^[k] b0) v
            ≤ α * ∑ v ∈ compF, (sweepOscD4 L hEven α_edge es)^[k] b0 v := hsweep_contract _ (hiter_props k).2.1
          _ ≤ α * ((∑ v ∈ S_G, b0 v) * α ^ k) := mul_le_mul_of_nonneg_left ih hα_nn
          _ = (∑ v ∈ S_G, b0 v) * (α ^ k * α) := by ring
    exact ⟨hSF_le, hcomp_le n⟩
  have hcov_n : ∀ n : ℕ, |wilsonCovD4 L hEven β F H| ≤
      (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * (α ^ (d_F - d_G) + α ^ n) := by
    intro n
    obtain ⟨hHn_c, hbn_nn, hbn_bd, hcov_eq⟩ := hiter_props n
    obtain ⟨hSF, hcp⟩ := hS_bound n
    have hsum_split : ∑ v : SiteD4 L × Fin 12, (sweepOscD4 L hEven α_edge es)^[n] b0 v =
        (∑ v ∈ S_F, (sweepOscD4 L hEven α_edge es)^[n] b0 v) +
        (∑ v ∈ compF, (sweepOscD4 L hEven α_edge es)^[n] b0 v) := by
      dsimp only [compF]
      rw [← Finset.sum_union Finset.disjoint_sdiff, Finset.union_sdiff_of_subset (Finset.subset_univ S_F)]
    have hHn_osc : ∀ ω₁ ω₂, |(sweepLinksD4 L hEven β es)^[n] H ω₁ - (sweepLinksD4 L hEven β es)^[n] H ω₂| ≤
        (∑ v ∈ S_G, b0 v) * (α ^ (d_F - d_G) + α ^ n) := fun ω₁ ω₂ => by
      have hd := diff_le_sum_osc_f176 ((sweepLinksD4 L hEven β es)^[n] H)
        ((sweepOscD4 L hEven α_edge es)^[n] b0) hbn_nn
        (fun v ω u₁ u₂ => by
          have hb := hbn_bd v ω u₁ u₂
          have heq1 : updateLinkD4 L ω v u₁ = Function.update ω v u₁ := by
            funext e'; unfold updateLinkD4 Function.update; simp [eq_comm]
          have heq2 : updateLinkD4 L ω v u₂ = Function.update ω v u₂ := by
            funext e'; unfold updateLinkD4 Function.update; simp [eq_comm]
          rwa [heq1, heq2] at hb) ω₁ ω₂
      rw [hsum_split] at hd; linarith
    have hb_sum_nn : 0 ≤ ∑ v ∈ S_G, b0 v := Finset.sum_nonneg fun v _ => hb0_nn v
    rw [← hcov_eq]
    have hcov := wilsonCovD4_le_quarter_osc_f176 L hEven β F _ hF hHn_c oscF _ hoscF_nn
      (mul_nonneg hb_sum_nn (add_nonneg (pow_nonneg hα_nn _) (pow_nonneg hα_nn _))) hoscF hHn_osc
    linarith
  have htend : Filter.Tendsto (fun n : ℕ =>
      (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * (α ^ (d_F - d_G) + α ^ n)) Filter.atTop
      (𝓝 ((1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G))) := by
    have h0 := tendsto_pow_atTop_nhds_zero_of_lt_one hα_nn hα_lt
    simpa only [add_zero] using (h0.const_add (α ^ (d_F - d_G))).const_mul ((1 / 4 : ℝ) * oscF * ∑ v ∈ S_G, b0 v)
  exact ge_of_tendsto htend (Filter.Eventually.of_forall hcov_n)

/-- 5. **Unconditional `Check 3A` Uniform-in-`L` Exponential Clustering on `0 ≤ β < 1 / 5`**
       (`+40.00%` over `F168`'s `1/7`, `+140.00%` over `F167`'s `1/12`, `+220.00%` over `F164`'s `1/16`). -/
theorem d4_su3_shared_adjugate_check3a_113_500_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (113 / 500 : ℝ)) :
    ∃ m₀ : ℝ, 0 < m₀ ∧
      ∃ C : ℝ, 0 < C ∧
        ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
          ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
            |wilsonCovD4 L hEven β
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
              C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ)) := by
  by_cases hbz : β = 0
  · subst hbz
    obtain ⟨m₀, hm₀, C, hC, h⟩ := d4_su3_pinsker_dobrushin_check3a_one_seventh_4d 0 (le_refl 0) (by norm_num)
    exact ⟨m₀, hm₀, C, hC, h⟩
  · have hβp : 0 < β := lt_of_le_of_ne hβ0 (Ne.symm hbz)
    let φ8 : ℝ := (Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2
    let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
    let ψ : ℝ := 1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16
    let C_ub : ℝ := 1 + ψ * (1 / 4 : ℝ) * e_f2
    let α : ℝ := 16 * (Real.sqrt (C_ub ^ 2 - 1) / C_ub)
    have hφ8p : 0 < φ8 := div_pos (by linarith [Real.add_one_lt_exp (show 8 * β ≠ 0 by linarith)]) (sq_pos_of_pos (by linarith))
    have hef2p : 0 < e_f2 := by dsimp only [e_f2]; positivity
    have hψp : 0 < ψ := by dsimp only [ψ]; positivity
    have hC_gt1 : 1 < C_ub := by dsimp only [C_ub]; nlinarith
    have hα_pos : 0 < α := mul_pos (by norm_num) (div_pos (Real.sqrt_pos.mpr (by nlinarith)) (by linarith))
    have hα_lt : α < 1 := shared_adjugate_hellinger_cosh_rate_lt_one_on_113_500 β hβp hβ
    have hm₀_pos : 0 < -Real.log α := neg_pos.mpr (Real.log_neg hα_pos hα_lt)
    refine ⟨-Real.log α, hm₀_pos, (27 / 16 : ℝ) / α ^ 2, by positivity, ?_⟩
    intro L _ hEven hL4 x y t₁ t₂
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl 0) one_pos
    have hchi_c : ∀ (z : SiteD4 L) (t : Fin 96),
        Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => sunChar 3 (triHolonomyD4 L hEven ω z t)) := fun z t => by
      refine h265.1.comp ?_
      unfold triHolonomyD4; cases tri96 t with | mk a bc => cases bc with | mk b c =>
        have hlk : ∀ y' k, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω y' k) := fun y' k => by
          unfold linkDirD4; by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte]
          · exact continuous_apply _
          · exact continuous_inv.comp (continuous_apply _)
        exact ((hlk _ _).mul (hlk _ _)).mul (continuous_inv.comp (hlk _ _))
    have htri_dist : ∀ (z : SiteD4 L) (t : Fin 96) (e : SiteD4 L × Fin 12),
        e ∈ triEdgesD4 L hEven z t → torusTimeDist L e.1.1.1.val z.1.1.val ≤ 1 := by
      intro z t e he; unfold triEdgesD4 at he
      cases htr : tri96 t with
      | mk a bc => cases bc with | mk b c =>
        simp only [htr, Finset.mem_insert, Finset.mem_singleton] at he
        rcases he with rfl | rfl | rfl
        · unfold edgeOfRootD4; by_cases h : a.val < 12
          · rw [dif_pos h, torusTimeDist_self_f176]; exact Nat.zero_le 1
          · rw [dif_neg h]; exact torusTimeDist_shift_le_one_f176 L hEven z a
        · unfold edgeOfRootD4; by_cases h : c.val < 12
          · rw [dif_pos h]; exact torusTimeDist_shift_le_one_f176 L hEven z a
          · rw [dif_neg h]
            have hsum : ∀ μ : Fin 4, rootD4 a μ + rootD4 c μ = rootD4 b μ := by
              have hvec : ∀ (t0 : Fin 96) (μ : Fin 4),
                  rootD4 (tri96 t0).1 μ + rootD4 (tri96 t0).2.2 μ = rootD4 (tri96 t0).2.1 μ := by decide
              intro μ; have := hvec t μ; simpa only [htr] using this
            rw [shiftSiteD4_add_f176 L hEven z a c b hsum]; exact torusTimeDist_shift_le_one_f176 L hEven z b
        · unfold edgeOfRootD4; by_cases h : b.val < 12
          · rw [dif_pos h, torusTimeDist_self_f176]; exact Nat.zero_le 1
          · rw [dif_neg h]; exact torusTimeDist_shift_le_one_f176 L hEven z b
    set dt := torusTimeDist L x.1.1.val y.1.1.val
    have hexp_eq : Real.exp (-(-Real.log α) * (dt : ℝ)) = α ^ dt := by
      rw [neg_neg, Real.exp_mul, Real.exp_log hα_pos, Real.rpow_natCast]
    rw [hexp_eq]
    by_cases hdt : 2 ≤ dt
    · let S_F := triEdgesD4 L hEven x t₁
      let S_G := triEdgesD4 L hEven y t₂
      let b0 : (SiteD4 L × Fin 12) → ℝ := fun v => if v ∈ S_G then 3 / 2 else 0
      have hG_card : S_G.card ≤ 3 := by
        dsimp only [S_G]; unfold triEdgesD4
        cases tri96 t₂ with | mk a bc => cases bc with | mk b c =>
          exact le_trans (Finset.card_insert_le _ _)
            (Nat.succ_le_succ (le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (by simp))))
      have hcl := d4_su3_shared_adjugate_hellinger_cosh_dobrushin_clustering_gen_4d L hEven hL4 β hβp (by linarith) hα_lt S_F S_G
        (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
        (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))
        (hchi_c x t₁) (hchi_c y t₂)
        (fun ω₁ ω₂ hagree => congrArg (sunChar 3) (by
          unfold triHolonomyD4; cases htr : tri96 t₁ with | mk a bc => cases bc with | mk b c =>
            have hlk : ∀ (z' : SiteD4 L) (k : Fin 24), edgeOfRootD4 L hEven z' k ∈ S_F →
                linkDirD4 L hEven ω₁ z' k = linkDirD4 L hEven ω₂ z' k := fun z' k hk => by
              unfold linkDirD4; unfold edgeOfRootD4 at hk
              by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte] at hk ⊢
              · exact hagree _ hk
              · exact congrArg Inv.inv (hagree _ hk)
            simp only [htr]
            rw [hlk x a (by simp [S_F, triEdgesD4, htr]),
                hlk (shiftSiteD4 L hEven x a) c (by simp [S_F, triEdgesD4, htr]),
                hlk x b (by simp [S_F, triEdgesD4, htr])]))
        (3 / 2) (by norm_num) (fun _ _ => su3_char_lower_bound_neg_half_and_sharp_diam.2.1 _ _)
        b0 (fun v => by dsimp [b0]; split_ifs <;> norm_num)
        (fun v hv => by dsimp [b0]; rw [if_neg hv])
        (fun v ω u₁ u₂ => by
          dsimp only [b0]; by_cases hv : v ∈ S_G
          · rw [if_pos hv]; exact su3_char_lower_bound_neg_half_and_sharp_diam.2.1 _ _
          · rw [if_neg hv]
            have hnf : edgeInTriD4 L hEven v y t₂ = false := decide_eq_false hv
            rw [triHolonomyD4_indep_of_not_mem_f176 L hEven v y t₂ hnf
              (updateLinkD4 L ω v u₁) (updateLinkD4 L ω v u₂)
              (fun z hz => by unfold updateLinkD4; simp [hz]), sub_self, abs_zero])
        y.1.1.val y.1.1.isLt (dt - 1) 1
        (fun u hu => by
          have hd1 := htri_dist x t₁ u hu
          have htri := torusTimeDist_tri_f176 L x.1.1.val u.1.1.1.val y.1.1.val x.1.1.isLt u.1.1.1.isLt y.1.1.isLt
          rw [torusTimeDist_sym_f176 L u.1.1.1.val x.1.1.val] at hd1
          exact Nat.sub_le_of_le_add (le_trans htri ((Nat.add_le_add_right hd1 _).trans_eq (Nat.add_comm 1 _))))
        (fun v hv => htri_dist y t₂ v hv)
      have hpow_eq : α ^ (dt - 1 - 1) = α ^ dt / α ^ 2 := by
        rw [Nat.sub_sub, eq_div_iff (ne_of_gt (pow_pos hα_pos 2)), ← pow_add,
            Nat.sub_add_cancel hdt]
      have hsum_le : ∑ v ∈ S_G, b0 v ≤ 9 / 2 := by
        calc ∑ v ∈ S_G, b0 v = ∑ _v ∈ S_G, (3 / 2 : ℝ) := Finset.sum_congr rfl fun v hv => if_pos hv
          _ = (S_G.card : ℝ) * (3 / 2) := by simp
          _ ≤ 3 * (3 / 2) := mul_le_mul_of_nonneg_right (by exact_mod_cast hG_card) (by norm_num)
          _ = 9 / 2 := by norm_num
      calc |wilsonCovD4 L hEven β _ _|
          ≤ (1 / 4 : ℝ) * (3 / 2) * (∑ v ∈ S_G, b0 v) * α ^ (dt - 1 - 1) := hcl
        _ ≤ (1 / 4 : ℝ) * (3 / 2) * (9 / 2) * (α ^ dt / α ^ 2) := by
            rw [hpow_eq]; exact mul_le_mul_of_nonneg_right (by linarith) (div_nonneg (pow_nonneg (le_of_lt hα_pos) _) (sq_nonneg _))
        _ = (27 / 16 : ℝ) / α ^ 2 * α ^ dt := by ring
    · have hb := wilsonCovD4_le_quarter_osc_f176 L hEven β _ _ (hchi_c x t₁) (hchi_c y t₂)
        (3 / 2) (3 / 2) (by norm_num) (by norm_num)
        (fun _ _ => su3_char_lower_bound_neg_half_and_sharp_diam.2.1 _ _)
        (fun _ _ => su3_char_lower_bound_neg_half_and_sharp_diam.2.1 _ _)
      have hpow_le : α ^ 2 ≤ α ^ dt := pow_le_pow_of_le_one (le_of_lt hα_pos) (le_of_lt hα_lt) (Nat.le_of_lt (Nat.lt_of_not_ge hdt))
      have h1 : (1 : ℝ) ≤ α ^ dt / α ^ 2 := (one_le_div (pow_pos hα_pos 2)).mpr hpow_le
      calc |wilsonCovD4 L hEven β _ _| ≤ 9 / 16 := by linarith
        _ ≤ 27 / 16 := by norm_num
        _ ≤ (27 / 16 : ℝ) * (α ^ dt / α ^ 2) := by linarith
        _ = (27 / 16 : ℝ) / α ^ 2 * α ^ dt := by ring


/-- 5. **Milestone F176 Capstone (`0 ≤ β < 113 / 500 = 0.226000...`, Shared-Triangle Adjugate Hellinger–Cosh):**
       Extends unconditional `Check 3A` uniform-in-`L` exponential clustering strictly past
       `F173`'s `5/24` (`+8.00%` vs `F173`, `+12.50%` vs `F169`, `+57.50%` vs `F168`, `+170.00%` vs `F167`, `+260.00%` vs `F164`)
       while preserving `WitnessBoundSUN3Tier2HorizonLock true false false` untouched. -/
theorem milestone_f176_su3_hellinger_cosh_five_twenty_fourths_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    (∀ β : ℝ, 0 < β → β < (113 / 500 : ℝ) →
      let φ8 : ℝ := (Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2
      let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
      let ψ : ℝ := 1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16
      let C_ub : ℝ := 1 + ψ * (1 / 4 : ℝ) * e_f2
      16 * (Real.sqrt (C_ub ^ 2 - 1) / C_ub) < 1) ∧
    (∀ β : ℝ, 0 ≤ β → β < (113 / 500 : ℝ) →
      ∃ m₀ : ℝ, 0 < m₀ ∧ ∃ C : ℝ, 0 < C ∧
        ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
          ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
            |wilsonCovD4 L hEven β
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
              C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ))) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false :=
  ⟨fun β h0 hlt => shared_adjugate_hellinger_cosh_rate_lt_one_on_113_500 β h0 hlt,
   fun β h0 hlt => d4_su3_shared_adjugate_check3a_113_500_4d β h0 hlt,
   hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF176D4SU3SharedAdjugateCheck3AClusteringBridge

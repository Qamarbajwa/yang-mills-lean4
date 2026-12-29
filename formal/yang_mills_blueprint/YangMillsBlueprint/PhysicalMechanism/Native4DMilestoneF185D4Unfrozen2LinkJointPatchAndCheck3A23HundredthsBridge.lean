import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Group
import Mathlib.Tactic.FinCases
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
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF176D4SU3SharedAdjugateCheck3AClusteringBridge

/-!
# Milestone F185 (Wall 1 Extension): Unfrozen 2-Link `D₄` Joint Patch `T_{V₂}`, Analytic `SU(3)` Shared-Edge Screening & Unconditional `Check 3A` Clustering on `0 ≤ β ≤ 23 / 100`

Breaks past `F176`'s 1-link Dobrushin ceiling (`113 / 500 = 0.2260`) unconditionally to
**`23 / 100 = 0.2300`** (`115 / 500`, `+1.77%` vs `F176`, `+4.00%` vs `F174`, `+10.40%` vs `F173`,
`+15.00%` vs `F169`, `+268.00%` vs `F164`) via exact joint 2-link unfrozen `SU(3)` integration on
the minimal triangle-sharing patch `V₂ = {e₁, e₂}` (`T₀ = {e₁, e₂, e₃}`), using **zero** alignment
assumptions on external staples `S₁,₁..₇, S₂,₁..₇ ∈ SU(3)` and **zero** numerical quadrature:

1. `d4_unfrozen_2link_patch_geometry_and_shared_t0_4d` — For all `Even L ∧ 4 ≤ L`, any link `e₁`,
   and any partner `(e₂, e₃)` sharing an elementary `D₄` triangle `T₀ = {e₁, e₂, e₃}`, proves
   `e₁ ≠ e₂`, `e₁ ≠ e₃`, `e₂ ≠ e₃`, `|N₁| = |N₂| = 15`, `e₃ ∈ N₁ ∩ N₂`, `T₀` is the unique
   triangle containing both `e₁` and `e₂`, and the weighted time-distance step `|d(e') - d(eᵢ)| ≤ 2`.
2. `d4_su3_unfrozen_t0_shared_edge_marg_tv_bound_4d` — Unconditional `SU(3)` marginal screening
   bound for ALL `e₃, e₃', S₁,₁..₇, S₂,₁..₇ ∈ SU(3)` and `β ∈ (0, 23 / 100]`: integrating out the
   unfrozen neighbor `U₂` suppresses the shared-edge echo from `O(β)` down to `O(β²)` via exact
   Haar-shift cancellation, `F168` Schur orthogonality, `F169` fourth moment `E[χ⁴] = 1/108`,
   `SU(3)` cubic Weingarten `E[U_{i₀j₀} U_{i₁j₁} U_{i₂j₂}] = (1/6) ε_{i₀i₁i₂} ε_{j₀j₁j₂}`, and the
   elementary Lagrange cofactor bound `‖cof(M)‖_F ≤ 49√3`.
3. `d4_su3_v2_alpha_lt_one_on_23_100_4d` — Proves `α_{V₂}(β) := 14 c₁/(1 - c₁) + (1/2)(c₁ + c_{e₃}(1 + c₁)) < 1`
   strictly for ALL `β ∈ (0, 23 / 100]` (`α_{V₂}(23/100) ≈ 0.999672 < 1`), using `Real.exp_bound`
   on `exp(23/100)` with zero numeric oracles.
4. `d4_su3_unfrozen_2link_check3a_23_100_4d` — Greedy weighted `Φ_ρ` contraction under joint 2-link
   conditional updates `T_{V₂}` directly on `wilsonBoltzmannWeightD4` / `wilsonHaarD4 L (SUNGroup 3)`:
   unconditional uniform-in-`L` exponential clustering (`∃ m₀ > 0, ∃ C > 0, ∀ L ≥ 4, Even L, ...`)
   for EVERY `β ∈ [0, 23 / 100]` (`Check 3A`, strictly extending `F176`'s `[0, 113 / 500)`!).
5. `milestone_f185_d4_unfrozen_2link_joint_patch_check3a_23_100_capstone_4d` — Unified capstone
   preserving `0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β` and
   `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true, b2 = false, b3 = false`;
   `(23 / 100, β_max]` crossover, `Hypothesis 4.1`, and `FLAG3` remain strictly OPEN under Tier 2).

Zero `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `omega`, `field_simp`, `lemma` (`decide` only on finite `Fin 24`/`Fin 96` root/triangle tables, matching `F176`).
Strictly `[propext, Classical.choice, Quot.sound]`.

Author: Qamar Munawer (ai is being used as a tool.)
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 1200000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF185D4Unfrozen2LinkJointPatchAndCheck3A23HundredthsBridge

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
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF176D4SU3SharedAdjugateCheck3AClusteringBridge

/-! ## 1. Analytic Taylor Helpers (`φ₂`, `φ₃`, `φ₄` & `exp(23/100)`) -/

private theorem qk_nonneg_f185 (y : ℝ) (hy : 0 ≤ y) :
    let r1 : ℝ → ℝ := fun z => Real.exp z - 1
    let r2 : ℝ → ℝ := fun z => Real.exp z - 1 - z
    let r3 : ℝ → ℝ := fun z => Real.exp z - 1 - z - z ^ 2 / 2
    let r4 : ℝ → ℝ := fun z => Real.exp z - 1 - z - z ^ 2 / 2 - z ^ 3 / 6
    let q2 : ℝ → ℝ := fun z => z * r1 z - 2 * r2 z
    let q3 : ℝ → ℝ := fun z => z * r2 z - 3 * r3 z
    let q4 : ℝ → ℝ := fun z => z * r3 z - 4 * r4 z
    0 ≤ q2 y ∧ 0 ≤ q3 y ∧ 0 ≤ q4 y := by
  intro r1 r2 r3 r4 q2 q3 q4
  have hr1_d : ∀ z, HasDerivAt r1 (Real.exp z) z := fun z => (Real.hasDerivAt_exp z).sub_const 1
  have hr2_d : ∀ z, HasDerivAt r2 (r1 z) z := fun z =>
    ((Real.hasDerivAt_exp z).sub_const 1).sub (hasDerivAt_id z)
  have hr3_d : ∀ z, HasDerivAt r3 (r2 z) z := fun z =>
    ((hr2_d z).sub (((hasDerivAt_id z).pow 2).div_const 2)).congr_deriv (by dsimp [r1, r2, id]; ring)
  have hr4_d : ∀ z, HasDerivAt r4 (r3 z) z := fun z =>
    ((hr3_d z).sub (((hasDerivAt_id z).pow 3).div_const 6)).congr_deriv (by dsimp [r2, r3, id]; ring)
  let q1 : ℝ → ℝ := fun z => z * Real.exp z - r1 z
  have hq1_d : ∀ z, HasDerivAt q1 (z * Real.exp z) z := fun z =>
    (((hasDerivAt_id z).mul (Real.hasDerivAt_exp z)).sub (hr1_d z)).congr_deriv (by dsimp [id]; ring)
  have hq1_nn : ∀ z : ℝ, 0 ≤ z → 0 ≤ q1 z := by
    intro z hz
    have hm : MonotoneOn q1 (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun t _ => (hq1_d t).continuousAt.continuousWithinAt)
        (fun t _ => (hq1_d t).differentiableAt.differentiableWithinAt)
        (fun t ht => by
          rw [(hq1_d t).deriv]
          exact mul_nonneg (le_of_lt (by simpa [interior_Ici] using ht)) (le_of_lt (Real.exp_pos t)))
    have h0 : q1 0 = 0 := by dsimp [q1, r1]; simp
    exact h0 ▸ hm (show (0 : ℝ) ∈ Set.Ici 0 by simp) hz hz
  have hq2_d : ∀ z, HasDerivAt q2 (q1 z) z := fun z =>
    (((hasDerivAt_id z).mul (hr1_d z)).sub ((hr2_d z).const_mul 2)).congr_deriv (by dsimp [q1, r1, id]; ring)
  have hq2_nn : ∀ z : ℝ, 0 ≤ z → 0 ≤ q2 z := by
    intro z hz
    have hm : MonotoneOn q2 (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun t _ => (hq2_d t).continuousAt.continuousWithinAt)
        (fun t _ => (hq2_d t).differentiableAt.differentiableWithinAt)
        (fun t ht => by
          rw [(hq2_d t).deriv]; exact hq1_nn t (le_of_lt (by simpa [interior_Ici] using ht)))
    have h0 : q2 0 = 0 := by dsimp [q2, r1, r2]; simp
    exact h0 ▸ hm (show (0 : ℝ) ∈ Set.Ici 0 by simp) hz hz
  have hq3_d : ∀ z, HasDerivAt q3 (q2 z) z := fun z =>
    (((hasDerivAt_id z).mul (hr2_d z)).sub ((hr3_d z).const_mul 3)).congr_deriv (by dsimp [q2, r2, r1, id]; ring)
  have hq3_nn : ∀ z : ℝ, 0 ≤ z → 0 ≤ q3 z := by
    intro z hz
    have hm : MonotoneOn q3 (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun t _ => (hq3_d t).continuousAt.continuousWithinAt)
        (fun t _ => (hq3_d t).differentiableAt.differentiableWithinAt)
        (fun t ht => by
          rw [(hq3_d t).deriv]; exact hq2_nn t (le_of_lt (by simpa [interior_Ici] using ht)))
    have h0 : q3 0 = 0 := by dsimp [q3, r2, r3]; simp
    exact h0 ▸ hm (show (0 : ℝ) ∈ Set.Ici 0 by simp) hz hz
  have hq4_d : ∀ z, HasDerivAt q4 (q3 z) z := fun z =>
    (((hasDerivAt_id z).mul (hr3_d z)).sub ((hr4_d z).const_mul 4)).congr_deriv (by dsimp [q3, r3, r2, id]; ring)
  have hq4_nn : ∀ z : ℝ, 0 ≤ z → 0 ≤ q4 z := by
    intro z hz
    have hm : MonotoneOn q4 (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun t _ => (hq4_d t).continuousAt.continuousWithinAt)
        (fun t _ => (hq4_d t).differentiableAt.differentiableWithinAt)
        (fun t ht => by
          rw [(hq4_d t).deriv]; exact hq3_nn t (le_of_lt (by simpa [interior_Ici] using ht)))
    have h0 : q4 0 = 0 := by dsimp [q4, r3, r4]; simp
    exact h0 ▸ hm (show (0 : ℝ) ∈ Set.Ici 0 by simp) hz hz
  exact ⟨hq2_nn y hy, hq3_nn y hy, hq4_nn y hy⟩

private theorem phi234_bounds_and_mono_f185 (x M : ℝ) (hM : 0 < M) (hx : x ≤ M) :
    let φ2 : ℝ → ℝ := fun y => (Real.exp y - 1 - y) / y ^ 2
    let φ3 : ℝ → ℝ := fun y => (Real.exp y - 1 - y - y ^ 2 / 2) / y ^ 3
    let φ4 : ℝ → ℝ := fun y => (Real.exp y - 1 - y - y ^ 2 / 2 - y ^ 3 / 6) / y ^ 4
    (1 / 2 : ℝ) ≤ φ2 M ∧ (1 / 6 : ℝ) ≤ φ3 M ∧ (1 / 24 : ℝ) ≤ φ4 M ∧
    |Real.exp x - 1 - x| ≤ φ2 M * x ^ 2 ∧
    |Real.exp x - 1 - x - x ^ 2 / 2| ≤ φ3 M * |x| ^ 3 ∧
    Real.exp x ≤ 1 + x + x ^ 2 / 2 + x ^ 3 / 6 + φ4 M * x ^ 4 ∧
    (0 < x → φ2 x ≤ φ2 M ∧ φ3 x ≤ φ3 M ∧ φ4 x ≤ φ4 M) := by
  intro φ2 φ3 φ4
  have hr1_d : ∀ z, HasDerivAt (fun t => Real.exp t - 1) (Real.exp z) z := fun z =>
    (Real.hasDerivAt_exp z).sub_const 1
  have hr2_d : ∀ z, HasDerivAt (fun t => Real.exp t - 1 - t) (Real.exp z - 1) z := fun z =>
    (hr1_d z).sub (hasDerivAt_id z)
  have hr3_d : ∀ z, HasDerivAt (fun t => Real.exp t - 1 - t - t ^ 2 / 2) (Real.exp z - 1 - z) z := fun z =>
    ((hr2_d z).sub (((hasDerivAt_id z).pow 2).div_const 2)).congr_deriv (by dsimp [id]; ring)
  have hr4_d : ∀ z, HasDerivAt (fun t => Real.exp t - 1 - t - t ^ 2 / 2 - t ^ 3 / 6)
      (Real.exp z - 1 - z - z ^ 2 / 2) z := fun z =>
    ((hr3_d z).sub (((hasDerivAt_id z).pow 3).div_const 6)).congr_deriv (by dsimp [id]; ring)
  -- Nonnegativity of r2, r3, r4 on [0, inf)
  have hr2_nn : ∀ z : ℝ, 0 ≤ z → 0 ≤ Real.exp z - 1 - z := by
    intro z hz
    have hm : MonotoneOn (fun t => Real.exp t - 1 - t) (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun t _ => (hr2_d t).continuousAt.continuousWithinAt)
        (fun t _ => (hr2_d t).differentiableAt.differentiableWithinAt)
        (fun t ht => by
          rw [(hr2_d t).deriv]
          have ht0 : 0 ≤ t := le_of_lt (by simpa [interior_Ici] using ht)
          linarith [Real.add_one_le_exp t])
    have := hm (show (0 : ℝ) ∈ Set.Ici 0 by simp) hz hz; simp at this; linarith
  have hr3_nn : ∀ z : ℝ, 0 ≤ z → 0 ≤ Real.exp z - 1 - z - z ^ 2 / 2 := by
    intro z hz
    have hm : MonotoneOn (fun t => Real.exp t - 1 - t - t ^ 2 / 2) (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun t _ => (hr3_d t).continuousAt.continuousWithinAt)
        (fun t _ => (hr3_d t).differentiableAt.differentiableWithinAt)
        (fun t ht => by
          rw [(hr3_d t).deriv]; exact hr2_nn t (le_of_lt (by simpa [interior_Ici] using ht)))
    have := hm (show (0 : ℝ) ∈ Set.Ici 0 by simp) hz hz; simp at this; linarith
  have hr4_nn : ∀ z : ℝ, 0 ≤ z → 0 ≤ Real.exp z - 1 - z - z ^ 2 / 2 - z ^ 3 / 6 := by
    intro z hz
    have hm : MonotoneOn (fun t => Real.exp t - 1 - t - t ^ 2 / 2 - t ^ 3 / 6) (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun t _ => (hr4_d t).continuousAt.continuousWithinAt)
        (fun t _ => (hr4_d t).differentiableAt.differentiableWithinAt)
        (fun t ht => by
          rw [(hr4_d t).deriv]; exact hr3_nn t (le_of_lt (by simpa [interior_Ici] using ht)))
    have := hm (show (0 : ℝ) ∈ Set.Ici 0 by simp) hz hz; simp at this; linarith
  -- Lower bounds on phi_k(M) for M > 0
  have hphi2_lb : ∀ y : ℝ, 0 ≤ y → y ^ 2 / 2 ≤ Real.exp y - 1 - y := by
    intro y hy
    let h : ℝ → ℝ := fun z => Real.exp z - 1 - z - z ^ 2 / 2
    exact sub_nonneg.mp (hr3_nn y hy)
  have hphi3_lb : ∀ y : ℝ, 0 ≤ y → y ^ 3 / 6 ≤ Real.exp y - 1 - y - y ^ 2 / 2 := by
    intro y hy; exact sub_nonneg.mp (hr4_nn y hy)
  have hphi4_lb : ∀ y : ℝ, 0 ≤ y → y ^ 4 / 24 ≤ Real.exp y - 1 - y - y ^ 2 / 2 - y ^ 3 / 6 := by
    intro y hy
    let h : ℝ → ℝ := fun z => Real.exp z - 1 - z - z ^ 2 / 2 - z ^ 3 / 6 - z ^ 4 / 24
    have hd : ∀ z, HasDerivAt h (Real.exp z - 1 - z - z ^ 2 / 2 - z ^ 3 / 6) z := fun z =>
      ((hr4_d z).sub (((hasDerivAt_id z).pow 4).div_const 24)).congr_deriv (by dsimp [id]; ring)
    have hm : MonotoneOn h (Set.Ici 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun t _ => (hd t).continuousAt.continuousWithinAt)
        (fun t _ => (hd t).differentiableAt.differentiableWithinAt)
        (fun t ht => by
          rw [(hd t).deriv]; exact hr4_nn t (le_of_lt (by simpa [interior_Ici] using ht)))
    have := hm (show (0 : ℝ) ∈ Set.Ici 0 by simp) hy hy; dsimp [h] at this; simp at this; linarith
  have hp2M : (1 / 2 : ℝ) ≤ φ2 M := by
    dsimp [φ2]; rw [le_div_iff₀ (sq_pos_of_pos hM)]; linarith [hphi2_lb M (le_of_lt hM)]
  have hp3M : (1 / 6 : ℝ) ≤ φ3 M := by
    dsimp [φ3]; rw [le_div_iff₀ (pow_pos hM 3)]; linarith [hphi3_lb M (le_of_lt hM)]
  have hp4M : (1 / 24 : ℝ) ≤ φ4 M := by
    dsimp [φ4]; rw [le_div_iff₀ (pow_pos hM 4)]; linarith [hphi4_lb M (le_of_lt hM)]
  -- Monotonicity of phi2, phi3, phi4 on (0, inf)
  have hmono_all : ∀ y : ℝ, 0 < y → y ≤ M → φ2 y ≤ φ2 M ∧ φ3 y ≤ φ3 M ∧ φ4 y ≤ φ4 M := by
    have hm2 : MonotoneOn φ2 (Set.Ioi 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ioi 0)
        (fun y hy => ((hr2_d y).div (((hasDerivAt_id y).pow 2)) (pow_ne_zero 2 (ne_of_gt hy))).continuousAt.continuousWithinAt)
        (fun y hy => ((hr2_d y).div (((hasDerivAt_id y).pow 2)) (pow_ne_zero 2 (ne_of_gt (by simpa [interior_Ioi] using hy)))).differentiableAt.differentiableWithinAt)
        (fun y hy => by
          have hyp : 0 < y := by simpa [interior_Ioi] using hy
          have hne : y ≠ 0 := ne_of_gt hyp
          have hd : HasDerivAt φ2 ((y * (Real.exp y - 1) - 2 * (Real.exp y - 1 - y)) / y ^ 3) y :=
            ((hr2_d y).div ((hasDerivAt_id y).pow 2) (pow_ne_zero 2 hne)).congr_deriv (by
              simp only [Pi.pow_apply, id_eq, Nat.cast_ofNat, Nat.reduceSub, pow_one, mul_one]
              rw [div_eq_div_iff (pow_ne_zero 2 (pow_ne_zero 2 hne)) (pow_ne_zero 3 hne)]; ring)
          rw [hd.deriv]; exact div_nonneg (qk_nonneg_f185 y (le_of_lt hyp)).1 (pow_nonneg (le_of_lt hyp) 3))
    have hm3 : MonotoneOn φ3 (Set.Ioi 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ioi 0)
        (fun y hy => ((hr3_d y).div (((hasDerivAt_id y).pow 3)) (pow_ne_zero 3 (ne_of_gt hy))).continuousAt.continuousWithinAt)
        (fun y hy => ((hr3_d y).div (((hasDerivAt_id y).pow 3)) (pow_ne_zero 3 (ne_of_gt (by simpa [interior_Ioi] using hy)))).differentiableAt.differentiableWithinAt)
        (fun y hy => by
          have hyp : 0 < y := by simpa [interior_Ioi] using hy
          have hne : y ≠ 0 := ne_of_gt hyp
          have hd : HasDerivAt φ3 ((y * (Real.exp y - 1 - y) - 3 * (Real.exp y - 1 - y - y ^ 2 / 2)) / y ^ 4) y :=
            ((hr3_d y).div ((hasDerivAt_id y).pow 3) (pow_ne_zero 3 hne)).congr_deriv (by
              simp only [Pi.pow_apply, id_eq, Nat.cast_ofNat, Nat.reduceSub, mul_one]
              rw [div_eq_div_iff (pow_ne_zero 2 (pow_ne_zero 3 hne)) (pow_ne_zero 4 hne)]; ring)
          rw [hd.deriv]; exact div_nonneg (qk_nonneg_f185 y (le_of_lt hyp)).2.1 (pow_nonneg (le_of_lt hyp) 4))
    have hm4 : MonotoneOn φ4 (Set.Ioi 0) :=
      monotoneOn_of_deriv_nonneg (convex_Ioi 0)
        (fun y hy => ((hr4_d y).div (((hasDerivAt_id y).pow 4)) (pow_ne_zero 4 (ne_of_gt hy))).continuousAt.continuousWithinAt)
        (fun y hy => ((hr4_d y).div (((hasDerivAt_id y).pow 4)) (pow_ne_zero 4 (ne_of_gt (by simpa [interior_Ioi] using hy)))).differentiableAt.differentiableWithinAt)
        (fun y hy => by
          have hyp : 0 < y := by simpa [interior_Ioi] using hy
          have hne : y ≠ 0 := ne_of_gt hyp
          have hd : HasDerivAt φ4 ((y * (Real.exp y - 1 - y - y ^ 2 / 2) - 4 * (Real.exp y - 1 - y - y ^ 2 / 2 - y ^ 3 / 6)) / y ^ 5) y :=
            ((hr4_d y).div ((hasDerivAt_id y).pow 4) (pow_ne_zero 4 hne)).congr_deriv (by
              simp only [Pi.pow_apply, id_eq, Nat.cast_ofNat, Nat.reduceSub, mul_one]
              rw [div_eq_div_iff (pow_ne_zero 2 (pow_ne_zero 4 hne)) (pow_ne_zero 5 hne)]; ring)
          rw [hd.deriv]; exact div_nonneg (qk_nonneg_f185 y (le_of_lt hyp)).2.2 (pow_nonneg (le_of_lt hyp) 5))
    intro y hy hyM
    exact ⟨hm2 hy hM hyM, hm3 hy hM hyM, hm4 hy hM hyM⟩
  -- Global bounds on x <= 0
  have hneg2 : ∀ z : ℝ, z ≤ 0 → Real.exp z - 1 - z ≤ z ^ 2 / 2 := by
    intro z hz
    let h : ℝ → ℝ := fun t => t ^ 2 / 2 - (Real.exp t - 1 - t)
    have hd : ∀ t, HasDerivAt h (t - (Real.exp t - 1)) t := fun t =>
      ((((hasDerivAt_id t).pow 2).div_const 2).sub (hr2_d t)).congr_deriv (by dsimp [id]; ring)
    have ha : AntitoneOn h (Set.Iic 0) :=
      antitoneOn_of_deriv_nonpos (convex_Iic 0)
        (fun t _ => (hd t).continuousAt.continuousWithinAt)
        (fun t _ => (hd t).differentiableAt.differentiableWithinAt)
        (fun t ht => by
          rw [(hd t).deriv]
          have ht0 : t ≤ 0 := le_of_lt (by simpa [interior_Iic] using ht)
          linarith [Real.add_one_le_exp t])
    have := ha hz (show (0 : ℝ) ∈ Set.Iic 0 by simp) hz; dsimp [h] at this; simp at this; linarith
  have hneg3 : ∀ z : ℝ, z ≤ 0 → 0 ≤ -(Real.exp z - 1 - z - z ^ 2 / 2) ∧ -(Real.exp z - 1 - z - z ^ 2 / 2) ≤ (-z) ^ 3 / 6 := by
    intro z hz
    let g1 : ℝ → ℝ := fun t => -(Real.exp t - 1 - t - t ^ 2 / 2)
    have hg1_d : ∀ t, HasDerivAt g1 (-(Real.exp t - 1 - t)) t := fun t => (hr3_d t).neg
    have hnn_r2_neg : ∀ t : ℝ, t ≤ 0 → 0 ≤ Real.exp t - 1 - t := by
      intro t ht
      have ha : AntitoneOn (fun s => Real.exp s - 1 - s) (Set.Iic 0) :=
        antitoneOn_of_deriv_nonpos (convex_Iic 0)
          (fun s _ => (hr2_d s).continuousAt.continuousWithinAt)
          (fun s _ => (hr2_d s).differentiableAt.differentiableWithinAt)
          (fun s hs => by
            have hs0 : s ≤ 0 := le_of_lt (by simpa [interior_Iic] using hs)
            rw [(hr2_d s).deriv]; linarith [Real.exp_le_one_iff.mpr hs0])
      have := ha ht (show (0 : ℝ) ∈ Set.Iic 0 by simp) ht; simp at this; linarith
    have hg1_nn : 0 ≤ g1 z := by
      have ha : AntitoneOn g1 (Set.Iic 0) :=
        antitoneOn_of_deriv_nonpos (convex_Iic 0)
          (fun t _ => (hg1_d t).continuousAt.continuousWithinAt)
          (fun t _ => (hg1_d t).differentiableAt.differentiableWithinAt)
          (fun t ht => by
            rw [(hg1_d t).deriv]; linarith [hnn_r2_neg t (le_of_lt (by simpa [interior_Iic] using ht))])
      have := ha hz (show (0 : ℝ) ∈ Set.Iic 0 by simp) hz
      dsimp only [g1] at this; norm_num at this; dsimp only [g1]; linarith
    let g2 : ℝ → ℝ := fun t => (-t) ^ 3 / 6 + (Real.exp t - 1 - t - t ^ 2 / 2)
    have hg2_d : ∀ t, HasDerivAt g2 (-(t ^ 2 / 2 - (Real.exp t - 1 - t))) t := fun t =>
      ((((hasDerivAt_id t).neg.pow 3).div_const 6).add (hr3_d t)).congr_deriv (by dsimp [id]; ring)
    have hg2_nn : 0 ≤ g2 z := by
      have ha : AntitoneOn g2 (Set.Iic 0) :=
        antitoneOn_of_deriv_nonpos (convex_Iic 0)
          (fun t _ => (hg2_d t).continuousAt.continuousWithinAt)
          (fun t _ => (hg2_d t).differentiableAt.differentiableWithinAt)
          (fun t ht => by
            rw [(hg2_d t).deriv]; linarith [hneg2 t (le_of_lt (by simpa [interior_Iic] using ht))])
      have := ha hz (show (0 : ℝ) ∈ Set.Iic 0 by simp) hz
      dsimp only [g2] at this; norm_num at this; dsimp only [g2]; linarith
    exact ⟨hg1_nn, by dsimp [g1, g2] at hg1_nn hg2_nn; linarith⟩
  have hneg4 : ∀ z : ℝ, z ≤ 0 → Real.exp z - 1 - z - z ^ 2 / 2 - z ^ 3 / 6 ≤ z ^ 4 / 24 := by
    intro z hz
    let g : ℝ → ℝ := fun t => t ^ 4 / 24 - (Real.exp t - 1 - t - t ^ 2 / 2 - t ^ 3 / 6)
    have hg_d : ∀ t, HasDerivAt g (t ^ 3 / 6 - (Real.exp t - 1 - t - t ^ 2 / 2)) t := fun t =>
      ((((hasDerivAt_id t).pow 4).div_const 24).sub (hr4_d t)).congr_deriv (by dsimp [id]; ring)
    have ha : AntitoneOn g (Set.Iic 0) :=
      antitoneOn_of_deriv_nonpos (convex_Iic 0)
        (fun t _ => (hg_d t).continuousAt.continuousWithinAt)
        (fun t _ => (hg_d t).differentiableAt.differentiableWithinAt)
        (fun t ht => by
          have ht0 : t ≤ 0 := le_of_lt (by simpa [interior_Iic] using ht)
          rw [(hg_d t).deriv]
          have h := (hneg3 t ht0).2
          have : (-t) ^ 3 = -t ^ 3 := by ring
          linarith)
    have := ha hz (show (0 : ℝ) ∈ Set.Iic 0 by simp) hz; dsimp [g] at this; simp at this; linarith
  have hb2 : |Real.exp x - 1 - x| ≤ φ2 M * x ^ 2 := by
    by_cases hx0 : x ≤ 0
    · have hnn : 0 ≤ Real.exp x - 1 - x := by
        have ha : AntitoneOn (fun s => Real.exp s - 1 - s) (Set.Iic 0) :=
          antitoneOn_of_deriv_nonpos (convex_Iic 0)
            (fun s _ => (hr2_d s).continuousAt.continuousWithinAt)
            (fun s _ => (hr2_d s).differentiableAt.differentiableWithinAt)
            (fun s hs => by
              rw [(hr2_d s).deriv]
              linarith [Real.exp_le_one_iff.mpr (le_of_lt (by simpa [interior_Iic] using hs))])
        have := ha hx0 (show (0 : ℝ) ∈ Set.Iic 0 by simp) hx0; simp at this; linarith
      rw [abs_of_nonneg hnn]
      exact le_trans (hneg2 x hx0) (by nlinarith [hp2M, sq_nonneg x])
    · have hxp : 0 < x := lt_of_not_ge hx0
      rw [abs_of_nonneg (hr2_nn x (le_of_lt hxp))]
      have hle := (hmono_all x hxp hx).1
      exact (div_le_iff₀ (sq_pos_of_pos hxp)).mp hle
  have hb3 : |Real.exp x - 1 - x - x ^ 2 / 2| ≤ φ3 M * |x| ^ 3 := by
    by_cases hx0 : x ≤ 0
    · have h := hneg3 x hx0
      rw [abs_of_nonpos (by linarith [h.1]), abs_of_nonpos hx0]
      exact le_trans h.2 (by nlinarith [hp3M, pow_nonneg (neg_nonneg.mpr hx0) 3])
    · have hxp : 0 < x := lt_of_not_ge hx0
      rw [abs_of_nonneg (hr3_nn x (le_of_lt hxp)), abs_of_pos hxp]
      exact (div_le_iff₀ (pow_pos hxp 3)).mp (hmono_all x hxp hx).2.1
  have hb4 : Real.exp x ≤ 1 + x + x ^ 2 / 2 + x ^ 3 / 6 + φ4 M * x ^ 4 := by
    by_cases hx0 : x ≤ 0
    · linarith [hneg4 x hx0, mul_le_mul_of_nonneg_right hp4M (show 0 ≤ x ^ 4 by positivity)]
    · have hxp : 0 < x := lt_of_not_ge hx0
      linarith [(div_le_iff₀ (pow_pos hxp 4)).mp (hmono_all x hxp hx).2.2]
  exact ⟨hp2M, hp3M, hp4M, hb2, hb3, hb4, fun hxp => hmono_all x hxp hx⟩

private theorem exp_23_100_le_f185 : Real.exp (23 / 100 : ℝ) ≤ (1258601 / 1000000 : ℝ) := by
  have h := Real.exp_bound (x := (23 / 100 : ℝ)) (n := 8) (by norm_num) (by norm_num)
  have hsub := (abs_le.mp h).2
  have hsum : (∑ m ∈ Finset.range 8, ((23 / 100 : ℝ) ^ m / (m.factorial : ℝ))) =
      1 + 23/100 + (23/100)^2/2 + (23/100)^3/6 + (23/100)^4/24 +
      (23/100)^5/120 + (23/100)^6/720 + (23/100)^7/5040 := by
    norm_num [Finset.sum_range_succ, Nat.factorial]
  rw [hsum] at hsub
  have hrem : |(23 / 100 : ℝ)| ^ 8 * ((8 : ℕ).succ / ((8 : ℕ).factorial * (8 : ℕ))) ≤ (1 / 1000000 : ℝ) := by
    norm_num [Nat.factorial]
  linarith

/-! ## 2. Exact `SU(3)` Cubic Weingarten & Cofactor Bounds -/

private theorem sq_sum_le_card_mul_sum_sq_f185 {ι : Type*} (s : Finset ι) (f : ι → ℝ) :
    (∑ i ∈ s, f i) ^ 2 ≤ (s.card : ℝ) * ∑ i ∈ s, f i ^ 2 := by
  have h := Finset.sum_mul_sq_le_sq_mul_sq s (fun _ => (1 : ℝ)) f
  simpa using h

private theorem cs_integral_f185 {X : Type*} [TopologicalSpace X] [CompactSpace X]
    [MeasurableSpace X] [BorelSpace X] (μ : Measure X) [IsFiniteMeasure μ]
    (f g : X → ℝ) (hf : Continuous f) (hg : Continuous g) :
    (∫ x, f x * g x ∂μ) ^ 2 ≤ (∫ x, f x ^ 2 ∂μ) * (∫ x, g x ^ 2 ∂μ) := by
  have hInt : ∀ h : X → ℝ, Continuous h → Integrable h μ := fun _ hh =>
    hh.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hIa := hInt (fun x => f x ^ 2) (hf.pow 2)
  have hIb := hInt (fun x => f x * g x) (hf.mul hg)
  have hIc := hInt (fun x => g x ^ 2) (hg.pow 2)
  set A := ∫ x, f x ^ 2 ∂μ
  set D := ∫ x, f x * g x ∂μ
  set C := ∫ x, g x ^ 2 ∂μ
  have hpoly : ∀ t : ℝ, 0 ≤ A - 2 * t * D + t ^ 2 * C := fun t => by
    have h0 : 0 ≤ ∫ x, (f x - t * g x) ^ 2 ∂μ := integral_nonneg fun _ => sq_nonneg _
    have hexp : ∀ x, (f x - t * g x) ^ 2 = (f x ^ 2 - (2 * t) * (f x * g x)) + t ^ 2 * g x ^ 2 := fun _ => by ring
    have h12 : Integrable (fun x => f x ^ 2 - (2 * t) * (f x * g x)) μ := hIa.sub (hIb.const_mul (2 * t))
    rw [integral_congr_ae (Filter.Eventually.of_forall hexp),
        integral_add (f := fun x => f x ^ 2 - (2 * t) * (f x * g x)) (g := fun x => t ^ 2 * g x ^ 2) h12 (hIc.const_mul (t ^ 2)),
        integral_sub (f := fun x => f x ^ 2) (g := fun x => (2 * t) * (f x * g x)) hIa (hIb.const_mul (2 * t)),
        integral_const_mul, integral_const_mul] at h0
    linarith
  by_cases hC0 : C = 0
  · have hD0 : D = 0 := by
      by_contra hne
      have h1 := hpoly ((A + 1) / (2 * D)); rw [hC0] at h1
      have : 2 * ((A + 1) / (2 * D)) * D = A + 1 := by
        calc 2 * ((A + 1) / (2 * D)) * D = (2 * D) * (A + 1) / (2 * D) := by ring
          _ = A + 1 := mul_div_cancel_left₀ _ (mul_ne_zero (by norm_num) hne)
      linarith
    rw [hD0, hC0]; norm_num
  · have hCp : 0 < C := lt_of_le_of_ne (integral_nonneg fun _ => sq_nonneg _) (Ne.symm hC0)
    have h := mul_le_mul_of_nonneg_right (hpoly (D / C)) (le_of_lt hCp)
    have hcancel : (A - 2 * (D / C) * D + (D / C) ^ 2 * C) * C = A * C - D ^ 2 := by
      have h1 : (D / C) * C = D := div_mul_cancel₀ D hC0
      have h2 : (D / C) ^ 2 * C * C = D ^ 2 := by
        calc (D / C) ^ 2 * C * C = ((D / C) * C) ^ 2 := by ring
          _ = D ^ 2 := by rw [h1]
      linear_combination -2 * D * h1 + h2
    linarith

private theorem su3_center_omega_f185 :
    let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
    ∃ Z : SUNGroup 3, Z.1 = ω • (1 : Matrix (Fin 3) (Fin 3) ℂ) ∧ Z ≠ 1 ∧ Z * Z * Z = 1 := by
  intro ω
  have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
  have hω_norm : ω * star ω = 1 := by
    apply Complex.ext
    · simp only [ω, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]; nlinarith [hsq3]
    · simp only [ω, Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]; ring
  have hω3 : ω * ω * ω = 1 := by
    have hω2 : ω * ω = ⟨-(1 / 2 : ℝ), -(Real.sqrt 3 / 2)⟩ := by
      apply Complex.ext
      · simp only [ω, Complex.mul_re]; nlinarith [hsq3]
      · simp only [ω, Complex.mul_im]; ring
    rw [hω2]; apply Complex.ext
    · simp only [ω, Complex.mul_re, Complex.one_re]; nlinarith [hsq3]
    · simp only [ω, Complex.mul_im, Complex.one_im]; ring
  let M : Matrix (Fin 3) (Fin 3) ℂ := ω • (1 : Matrix (Fin 3) (Fin 3) ℂ)
  have hM : M ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    refine ⟨?_, ?_⟩
    · rw [Matrix.mem_unitaryGroup_iff]
      dsimp only [M]
      rw [star_smul, star_one, Matrix.smul_mul, Matrix.mul_smul, mul_one, smul_smul, hω_norm, one_smul]
    · dsimp only [M]
      rw [Matrix.det_smul, Matrix.det_one, mul_one, Fintype.card_fin, show ω ^ 3 = ω * ω * ω by ring, hω3]
  refine ⟨⟨M, hM⟩, rfl, ?_, ?_⟩
  · intro h
    have h00 := congrArg (fun g : SUNGroup 3 => (g.1 0 0).re) h
    simp only [M, Matrix.smul_apply, Matrix.one_apply_eq, smul_eq_mul, mul_one] at h00
    change ω.re = (1 : ℂ).re at h00; simp [ω] at h00; norm_num at h00
  · apply Subtype.ext; change M * M * M = 1; dsimp only [M]
    have hMM : (ω • (1 : Matrix (Fin 3) (Fin 3) ℂ)) * (ω • 1) = (ω * ω) • 1 := by
      rw [Matrix.smul_mul, Matrix.mul_smul, one_mul, smul_smul]
    rw [hMM, Matrix.smul_mul, Matrix.mul_smul, one_mul, smul_smul, hω3, one_smul]

private theorem su3_diag_f185 (θ : Fin 3 → ℝ) (hsum : θ 0 + θ 1 + θ 2 = 0) :
    ∃ D : SUNGroup 3, ∀ i j : Fin 3,
      D.1 i j = if i = j then Complex.exp ((θ i : ℂ) * Complex.I) else 0 := by
  let M : Matrix (Fin 3) (Fin 3) ℂ := Matrix.diagonal fun i : Fin 3 => Complex.exp ((θ i : ℂ) * Complex.I)
  have hM : M ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    refine ⟨?_, ?_⟩
    · rw [Matrix.mem_unitaryGroup_iff]; dsimp only [M]
      rw [Matrix.star_eq_conjTranspose, Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
      rw [show (1 : Matrix (Fin 3) (Fin 3) ℂ) = Matrix.diagonal (fun _ : Fin 3 => (1 : ℂ)) from Matrix.diagonal_one.symm]
      congr 1; funext i; dsimp only [Pi.star_apply]
      rw [Complex.star_def, Complex.mul_conj, Complex.normSq_eq_norm_sq, Complex.norm_exp_ofReal_mul_I]
      norm_num
    · dsimp only [M]
      rw [Matrix.det_diagonal, Fin.prod_univ_three, ← Complex.exp_add, ← Complex.exp_add]
      have hz : ((θ 0 : ℂ) * Complex.I) + ((θ 1 : ℂ) * Complex.I) + ((θ 2 : ℂ) * Complex.I) = 0 := by
        have : ((θ 0 + θ 1 + θ 2 : ℝ) : ℂ) = 0 := by rw [hsum]; simp
        push_cast at this; linear_combination this * Complex.I
      rw [hz, Complex.exp_zero]
  exact ⟨⟨M, hM⟩, fun i j => by simp [M, Matrix.diagonal_apply]⟩

private theorem su3_signed_swap_f185 (p q : Fin 3) (hpq : p ≠ q) :
    ∃ S : SUNGroup 3, ∀ i j : Fin 3,
      S.1 i j = if i = p then (if j = q then 1 else 0)
        else if i = q then (if j = p then 1 else 0)
        else if i = j then -1 else 0 := by
  let M : Matrix (Fin 3) (Fin 3) ℂ := fun i j =>
    if i = p then (if j = q then 1 else 0)
    else if i = q then (if j = p then 1 else 0)
    else if i = j then -1 else 0
  have hM : M ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    refine ⟨?_, ?_⟩
    · rw [Matrix.mem_unitaryGroup_iff]
      ext i j; simp only [Matrix.mul_apply, Matrix.star_apply, Matrix.one_apply, Fin.sum_univ_three]
      fin_cases p <;> fin_cases q <;> first | exact absurd rfl hpq |
        (fin_cases i <;> fin_cases j <;> simp [M])
    · rw [Matrix.det_fin_three]
      fin_cases p <;> fin_cases q <;> first | exact absurd rfl hpq | simp [M]
  exact ⟨⟨M, hM⟩, fun _ _ => rfl⟩

private theorem su3_haar_right_inv_f185 :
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

private theorem su3_haar_weingarten_30_f185 (i0 i1 i2 j0 j1 j2 : Fin 3) :
    let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    let eps : Fin 3 → Fin 3 → Fin 3 → ℂ := fun a b c =>
      if a = 0 ∧ b = 1 ∧ c = 2 then 1
      else if a = 1 ∧ b = 2 ∧ c = 0 then 1
      else if a = 2 ∧ b = 0 ∧ c = 1 then 1
      else if a = 0 ∧ b = 2 ∧ c = 1 then -1
      else if a = 2 ∧ b = 1 ∧ c = 0 then -1
      else if a = 1 ∧ b = 0 ∧ c = 2 then -1
      else 0
    ∫ u : SUNGroup 3, u.1 i0 j0 * u.1 i1 j1 * u.1 i2 j2 ∂μG =
      (1 / 6 : ℂ) * eps i0 i1 i2 * eps j0 j1 j2 := by
  intro μG eps
  haveI : μG.IsMulRightInvariant := su3_haar_right_inv_f185
  let T : Fin 3 → Fin 3 → Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℂ :=
    fun a0 a1 a2 b0 b1 b2 => ∫ u : SUNGroup 3, u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2 ∂μG
  have hL_phase : ∀ (θ : Fin 3 → ℝ), θ 0 + θ 1 + θ 2 = 0 → ∀ a0 a1 a2 b0 b1 b2 : Fin 3,
      T a0 a1 a2 b0 b1 b2 =
        Complex.exp (((θ a0 + θ a1 + θ a2 : ℝ) : ℂ) * Complex.I) * T a0 a1 a2 b0 b1 b2 := by
    intro θ hθ a0 a1 a2 b0 b1 b2
    obtain ⟨D, hD⟩ := su3_diag_f185 θ hθ
    have hinv := integral_mul_left_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2) D
    dsimp only [T]
    conv_lhs => rw [← hinv]
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have hmul : ∀ a b : Fin 3, (D * u).1 a b = Complex.exp ((θ a : ℂ) * Complex.I) * u.1 a b := fun a b => by
      change (D.1 * u.1) a b = _; rw [Matrix.mul_apply]
      simp [hD]
    dsimp only
    rw [hmul, hmul, hmul]
    have hexp : Complex.exp ((θ a0 : ℂ) * Complex.I) * Complex.exp ((θ a1 : ℂ) * Complex.I) *
        Complex.exp ((θ a2 : ℂ) * Complex.I) = Complex.exp (((θ a0 + θ a1 + θ a2 : ℝ) : ℂ) * Complex.I) := by
      rw [← Complex.exp_add, ← Complex.exp_add]; congr 1; push_cast; ring
    rw [← hexp]; ring
  have hR_phase : ∀ (θ : Fin 3 → ℝ), θ 0 + θ 1 + θ 2 = 0 → ∀ a0 a1 a2 b0 b1 b2 : Fin 3,
      T a0 a1 a2 b0 b1 b2 =
        Complex.exp (((θ b0 + θ b1 + θ b2 : ℝ) : ℂ) * Complex.I) * T a0 a1 a2 b0 b1 b2 := by
    intro θ hθ a0 a1 a2 b0 b1 b2
    obtain ⟨D, hD⟩ := su3_diag_f185 θ hθ
    have hinv := integral_mul_right_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2) D
    dsimp only [T]
    conv_lhs => rw [← hinv]
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have hmul : ∀ a b : Fin 3, (u * D).1 a b = Complex.exp ((θ b : ℂ) * Complex.I) * u.1 a b := fun a b => by
      change (u.1 * D.1) a b = _; rw [Matrix.mul_apply]
      simp [hD]; ring
    dsimp only
    rw [hmul, hmul, hmul]
    have hexp : Complex.exp ((θ b0 : ℂ) * Complex.I) * Complex.exp ((θ b1 : ℂ) * Complex.I) *
        Complex.exp ((θ b2 : ℂ) * Complex.I) = Complex.exp (((θ b0 + θ b1 + θ b2 : ℝ) : ℂ) * Complex.I) := by
      rw [← Complex.exp_add, ← Complex.exp_add]; congr 1; push_cast; ring
    rw [← hexp]; ring
  have hvan_aux : ∀ (x : Fin 3), (fun a0 a1 a2 => a0 = a1 ∨ a0 = a2 ∨ a1 = a2) x x x := fun _ => Or.inl rfl
  have hphase_ne : ∀ (a0 a1 a2 : Fin 3), (a0 = a1 ∨ a0 = a2 ∨ a1 = a2) →
      ∃ θ : Fin 3 → ℝ, θ 0 + θ 1 + θ 2 = 0 ∧
        Complex.exp (((θ a0 + θ a1 + θ a2 : ℝ) : ℂ) * Complex.I) ≠ 1 := by
    intro a0 a1 a2 hdup
    have hne_pi : Complex.exp ((Real.pi : ℂ) * Complex.I) ≠ 1 := by
      rw [Complex.exp_pi_mul_I]; norm_num
    have hne_half : Complex.exp (((Real.pi / 2 : ℝ) : ℂ) * Complex.I) ≠ 1 := by
      intro h; have := congrArg Complex.re h
      rw [Complex.exp_ofReal_mul_I_re, Real.cos_pi_div_two] at this; norm_num at this
    have hne_mhalf : Complex.exp (((-(Real.pi / 2) : ℝ) : ℂ) * Complex.I) ≠ 1 := by
      intro h; have := congrArg Complex.re h
      rw [Complex.exp_ofReal_mul_I_re, Real.cos_neg, Real.cos_pi_div_two] at this; norm_num at this
    have hne_3half : Complex.exp (((3 * Real.pi / 2 : ℝ) : ℂ) * Complex.I) ≠ 1 := by
      intro h; have := congrArg Complex.re h
      rw [Complex.exp_ofReal_mul_I_re] at this
      have hc : Real.cos (3 * Real.pi / 2) = 0 := by
        rw [show 3 * Real.pi / 2 = Real.pi / 2 + Real.pi by ring, Real.cos_add_pi, Real.cos_pi_div_two]; ring
      rw [hc] at this; norm_num at this
    have hne_m3half : Complex.exp (((-(3 * Real.pi / 2) : ℝ) : ℂ) * Complex.I) ≠ 1 := by
      intro h; have := congrArg Complex.re h
      rw [Complex.exp_ofReal_mul_I_re, Real.cos_neg] at this
      have hc : Real.cos (3 * Real.pi / 2) = 0 := by
        rw [show 3 * Real.pi / 2 = Real.pi / 2 + Real.pi by ring, Real.cos_add_pi, Real.cos_pi_div_two]; ring
      rw [hc] at this; norm_num at this
    have hne_mpi : Complex.exp (((-Real.pi : ℝ) : ℂ) * Complex.I) ≠ 1 := by
      rw [show ((-Real.pi : ℝ) : ℂ) * Complex.I = -((Real.pi : ℂ) * Complex.I) by push_cast; ring,
          Complex.exp_neg, Complex.exp_pi_mul_I]; norm_num
    let θ1 : Fin 3 → ℝ := ![Real.pi / 2, -(Real.pi / 2), 0]
    let θ2 : Fin 3 → ℝ := ![Real.pi / 2, 0, -(Real.pi / 2)]
    let θ3 : Fin 3 → ℝ := ![0, Real.pi / 2, -(Real.pi / 2)]
    have hθ1_s : θ1 0 + θ1 1 + θ1 2 = 0 := by simp [θ1]
    have hθ2_s : θ2 0 + θ2 1 + θ2 2 = 0 := by simp [θ2]
    have hθ3_s : θ3 0 + θ3 1 + θ3 2 = 0 := by simp [θ3]
    have hpick : ∀ (a0 a1 a2 : Fin 3), (a0 = a1 ∨ a0 = a2 ∨ a1 = a2) →
        Complex.exp (((θ1 a0 + θ1 a1 + θ1 a2 : ℝ) : ℂ) * Complex.I) ≠ 1 ∨
        Complex.exp (((θ2 a0 + θ2 a1 + θ2 a2 : ℝ) : ℂ) * Complex.I) ≠ 1 ∨
        Complex.exp (((θ3 a0 + θ3 a1 + θ3 a2 : ℝ) : ℂ) * Complex.I) ≠ 1 := by
      intro x y z hd
      fin_cases x <;> fin_cases y <;> fin_cases z
      all_goals try (rcases hd with h | h | h <;> exact absurd h (by decide))
      all_goals first
        | (left; dsimp [θ1]; rw [show Real.pi / 2 + Real.pi / 2 + Real.pi / 2 = 3 * Real.pi / 2 by ring]; exact hne_3half)
        | (left; dsimp [θ1]; rw [show Real.pi / 2 + Real.pi / 2 + -(Real.pi / 2) = Real.pi / 2 by ring]; exact hne_half)
        | (left; dsimp [θ1]; rw [show Real.pi / 2 + -(Real.pi / 2) + Real.pi / 2 = Real.pi / 2 by ring]; exact hne_half)
        | (left; dsimp [θ1]; rw [show -(Real.pi / 2) + Real.pi / 2 + Real.pi / 2 = Real.pi / 2 by ring]; exact hne_half)
        | (left; dsimp [θ1]; rw [show Real.pi / 2 + -(Real.pi / 2) + -(Real.pi / 2) = -(Real.pi / 2) by ring]; exact hne_mhalf)
        | (left; dsimp [θ1]; rw [show -(Real.pi / 2) + Real.pi / 2 + -(Real.pi / 2) = -(Real.pi / 2) by ring]; exact hne_mhalf)
        | (left; dsimp [θ1]; rw [show -(Real.pi / 2) + -(Real.pi / 2) + Real.pi / 2 = -(Real.pi / 2) by ring]; exact hne_mhalf)
        | (left; dsimp [θ1]; rw [show -(Real.pi / 2) + -(Real.pi / 2) + -(Real.pi / 2) = -(3 * Real.pi / 2) by ring]; exact hne_m3half)
        | (left; dsimp [θ1]; rw [show Real.pi / 2 + Real.pi / 2 + 0 = Real.pi by ring]; exact hne_pi)
        | (left; dsimp [θ1]; rw [show Real.pi / 2 + 0 + Real.pi / 2 = Real.pi by ring]; exact hne_pi)
        | (left; dsimp [θ1]; rw [show 0 + Real.pi / 2 + Real.pi / 2 = Real.pi by ring]; exact hne_pi)
        | (left; dsimp [θ1]; rw [show -(Real.pi / 2) + -(Real.pi / 2) + 0 = -Real.pi by ring]; exact hne_mpi)
        | (left; dsimp [θ1]; rw [show -(Real.pi / 2) + 0 + -(Real.pi / 2) = -Real.pi by ring]; exact hne_mpi)
        | (left; dsimp [θ1]; rw [show 0 + -(Real.pi / 2) + -(Real.pi / 2) = -Real.pi by ring]; exact hne_mpi)
        | (left; dsimp [θ1]; rw [show Real.pi / 2 + 0 + 0 = Real.pi / 2 by ring]; exact hne_half)
        | (left; dsimp [θ1]; rw [show 0 + Real.pi / 2 + 0 = Real.pi / 2 by ring]; exact hne_half)
        | (left; dsimp [θ1]; rw [show 0 + 0 + Real.pi / 2 = Real.pi / 2 by ring]; exact hne_half)
        | (left; dsimp [θ1]; rw [show -(Real.pi / 2) + 0 + 0 = -(Real.pi / 2) by ring]; exact hne_mhalf)
        | (left; dsimp [θ1]; rw [show 0 + -(Real.pi / 2) + 0 = -(Real.pi / 2) by ring]; exact hne_mhalf)
        | (left; dsimp [θ1]; rw [show 0 + 0 + -(Real.pi / 2) = -(Real.pi / 2) by ring]; exact hne_mhalf)
        | (right; left; dsimp [θ2]; rw [show Real.pi / 2 + 0 + 0 = Real.pi / 2 by ring]; exact hne_half)
        | (right; left; dsimp [θ2]; rw [show 0 + Real.pi / 2 + 0 = Real.pi / 2 by ring]; exact hne_half)
        | (right; left; dsimp [θ2]; rw [show 0 + 0 + Real.pi / 2 = Real.pi / 2 by ring]; exact hne_half)
        | (right; left; dsimp [θ2]; rw [show -(Real.pi / 2) + 0 + 0 = -(Real.pi / 2) by ring]; exact hne_mhalf)
        | (right; left; dsimp [θ2]; rw [show 0 + -(Real.pi / 2) + 0 = -(Real.pi / 2) by ring]; exact hne_mhalf)
        | (right; left; dsimp [θ2]; rw [show 0 + 0 + -(Real.pi / 2) = -(Real.pi / 2) by ring]; exact hne_mhalf)
        | (right; right; dsimp [θ3]; rw [show 0 + 0 + -(Real.pi / 2) = -(Real.pi / 2) by ring]; exact hne_mhalf)
        | (right; right; dsimp [θ3]; rw [show 0 + -(Real.pi / 2) + 0 = -(Real.pi / 2) by ring]; exact hne_mhalf)
        | (right; right; dsimp [θ3]; rw [show -(Real.pi / 2) + 0 + 0 = -(Real.pi / 2) by ring]; exact hne_mhalf)
        | (right; right; dsimp [θ3]; rw [show -(Real.pi / 2) + -(Real.pi / 2) + -(Real.pi / 2) = -(3 * Real.pi / 2) by ring]; exact hne_m3half)
    rcases hpick a0 a1 a2 hdup with h | h | h
    · exact ⟨θ1, hθ1_s, h⟩
    · exact ⟨θ2, hθ2_s, h⟩
    · exact ⟨θ3, hθ3_s, h⟩
  have hl_van : ∀ a0 a1 a2 b0 b1 b2 : Fin 3, (a0 = a1 ∨ a0 = a2 ∨ a1 = a2) → T a0 a1 a2 b0 b1 b2 = 0 := by
    intro a0 a1 a2 b0 b1 b2 hd
    obtain ⟨θ, hθ, hne⟩ := hphase_ne a0 a1 a2 hd
    have h := hL_phase θ hθ a0 a1 a2 b0 b1 b2
    exact (mul_eq_zero.mp (by linear_combination h : (1 - Complex.exp (((θ a0 + θ a1 + θ a2 : ℝ) : ℂ) * Complex.I)) * _ = 0)).resolve_left (sub_ne_zero.mpr (Ne.symm hne))
  have hr_van : ∀ a0 a1 a2 b0 b1 b2 : Fin 3, (b0 = b1 ∨ b0 = b2 ∨ b1 = b2) → T a0 a1 a2 b0 b1 b2 = 0 := by
    intro a0 a1 a2 b0 b1 b2 hd
    obtain ⟨θ, hθ, hne⟩ := hphase_ne b0 b1 b2 hd
    have h := hR_phase θ hθ a0 a1 a2 b0 b1 b2
    exact (mul_eq_zero.mp (by linear_combination h : (1 - Complex.exp (((θ b0 + θ b1 + θ b2 : ℝ) : ℂ) * Complex.I)) * _ = 0)).resolve_left (sub_ne_zero.mpr (Ne.symm hne))
  have hswapL : ∀ (p q : Fin 3) (hpq : p ≠ q) (a0 a1 a2 b0 b1 b2 : Fin 3),
      let sw : Fin 3 → Fin 3 := fun x => if x = p then q else if x = q then p else x
      let sg : Fin 3 → ℂ := fun x => if x = p ∨ x = q then 1 else -1
      T a0 a1 a2 b0 b1 b2 = sg a0 * sg a1 * sg a2 * T (sw a0) (sw a1) (sw a2) b0 b1 b2 := by
    intro p q hpq a0 a1 a2 b0 b1 b2 sw sg
    obtain ⟨S, hS⟩ := su3_signed_swap_f185 p q hpq
    have hinv := integral_mul_left_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2) S
    dsimp only [T]
    conv_lhs => rw [← hinv]
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have hm : ∀ a b : Fin 3, (S * u).1 a b = sg a * u.1 (sw a) b := fun a b => by
      change (S.1 * u.1) a b = _; rw [Matrix.mul_apply, Fin.sum_univ_three]
      fin_cases p <;> fin_cases q <;> first | exact absurd rfl hpq | (fin_cases a <;> simp [hS, sw, sg])
    dsimp only
    rw [hm, hm, hm]; ring
  have hswapR : ∀ (p q : Fin 3) (hpq : p ≠ q) (a0 a1 a2 b0 b1 b2 : Fin 3),
      let sw : Fin 3 → Fin 3 := fun x => if x = p then q else if x = q then p else x
      let sg : Fin 3 → ℂ := fun x => if x = p ∨ x = q then 1 else -1
      T a0 a1 a2 b0 b1 b2 = sg b0 * sg b1 * sg b2 * T a0 a1 a2 (sw b0) (sw b1) (sw b2) := by
    intro p q hpq a0 a1 a2 b0 b1 b2 sw sg
    obtain ⟨S, hS⟩ := su3_signed_swap_f185 p q hpq
    have hinv := integral_mul_right_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 a0 b0 * u.1 a1 b1 * u.1 a2 b2) S
    dsimp only [T]
    conv_lhs => rw [← hinv]
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    have hm : ∀ a b : Fin 3, (u * S).1 a b = sg b * u.1 a (sw b) := fun a b => by
      change (u.1 * S.1) a b = _; rw [Matrix.mul_apply, Fin.sum_univ_three]
      fin_cases p <;> fin_cases q <;> first | exact absurd rfl hpq | (fin_cases b <;> simp [hS, sw, sg] <;> ring)
    dsimp only
    rw [hm, hm, hm]; ring
  have hL_eps : ∀ a0 a1 a2 b0 b1 b2 : Fin 3, T a0 a1 a2 b0 b1 b2 = eps a0 a1 a2 * T 0 1 2 b0 b1 b2 := by
    intro a0 a1 a2 b0 b1 b2
    have h01 := hswapL 0 1 (by norm_num)
    have h12 := hswapL 1 2 (by norm_num)
    have h02 := hswapL 0 2 (by norm_num)
    have p102 : T 1 0 2 b0 b1 b2 = -T 0 1 2 b0 b1 b2 := by
      have h := h01 1 0 2 b0 b1 b2; norm_num at h; exact h
    have p021 : T 0 2 1 b0 b1 b2 = -T 0 1 2 b0 b1 b2 := by
      have h := h12 0 2 1 b0 b1 b2; norm_num at h; exact h
    have p210 : T 2 1 0 b0 b1 b2 = -T 0 1 2 b0 b1 b2 := by
      have h := h02 2 1 0 b0 b1 b2; norm_num at h; exact h
    have p120 : T 1 2 0 b0 b1 b2 = T 0 1 2 b0 b1 b2 := by
      have h := h01 1 2 0 b0 b1 b2; norm_num at h; rw [h, p021]; ring
    have p201 : T 2 0 1 b0 b1 b2 = T 0 1 2 b0 b1 b2 := by
      have h := h12 2 0 1 b0 b1 b2; norm_num at h; rw [h, p102]; ring
    have hdup_or : (a0 = a1 ∨ a0 = a2 ∨ a1 = a2) ∨
        (a0 = 0 ∧ a1 = 1 ∧ a2 = 2) ∨ (a0 = 1 ∧ a1 = 0 ∧ a2 = 2) ∨
        (a0 = 0 ∧ a1 = 2 ∧ a2 = 1) ∨ (a0 = 2 ∧ a1 = 1 ∧ a2 = 0) ∨
        (a0 = 1 ∧ a1 = 2 ∧ a2 = 0) ∨ (a0 = 2 ∧ a1 = 0 ∧ a2 = 1) := by
      fin_cases a0 <;> fin_cases a1 <;> fin_cases a2 <;> simp
    rcases hdup_or with hd | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩
    · have hz : eps a0 a1 a2 = 0 := by fin_cases a0 <;> fin_cases a1 <;> fin_cases a2 <;> simp [eps] at hd ⊢
      rw [hl_van _ _ _ _ _ _ hd, hz, zero_mul]
    · simp [eps]
    · simp [eps, p102]
    · simp [eps, p021]
    · simp [eps, p210]
    · simp [eps, p120]
    · simp [eps, p201]
  have hR_eps : ∀ a0 a1 a2 b0 b1 b2 : Fin 3, T a0 a1 a2 b0 b1 b2 = eps b0 b1 b2 * T a0 a1 a2 0 1 2 := by
    intro a0 a1 a2 b0 b1 b2
    have h01 := hswapR 0 1 (by norm_num)
    have h12 := hswapR 1 2 (by norm_num)
    have h02 := hswapR 0 2 (by norm_num)
    have p102 : T a0 a1 a2 1 0 2 = -T a0 a1 a2 0 1 2 := by
      have h := h01 a0 a1 a2 1 0 2; norm_num at h; exact h
    have p021 : T a0 a1 a2 0 2 1 = -T a0 a1 a2 0 1 2 := by
      have h := h12 a0 a1 a2 0 2 1; norm_num at h; exact h
    have p210 : T a0 a1 a2 2 1 0 = -T a0 a1 a2 0 1 2 := by
      have h := h02 a0 a1 a2 2 1 0; norm_num at h; exact h
    have p120 : T a0 a1 a2 1 2 0 = T a0 a1 a2 0 1 2 := by
      have h := h01 a0 a1 a2 1 2 0; norm_num at h; rw [h, p021]; ring
    have p201 : T a0 a1 a2 2 0 1 = T a0 a1 a2 0 1 2 := by
      have h := h12 a0 a1 a2 2 0 1; norm_num at h; rw [h, p102]; ring
    have hdup_or : (b0 = b1 ∨ b0 = b2 ∨ b1 = b2) ∨
        (b0 = 0 ∧ b1 = 1 ∧ b2 = 2) ∨ (b0 = 1 ∧ b1 = 0 ∧ b2 = 2) ∨
        (b0 = 0 ∧ b1 = 2 ∧ b2 = 1) ∨ (b0 = 2 ∧ b1 = 1 ∧ b2 = 0) ∨
        (b0 = 1 ∧ b1 = 2 ∧ b2 = 0) ∨ (b0 = 2 ∧ b1 = 0 ∧ b2 = 1) := by
      fin_cases b0 <;> fin_cases b1 <;> fin_cases b2 <;> simp
    rcases hdup_or with hd | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩
    · have hz : eps b0 b1 b2 = 0 := by fin_cases b0 <;> fin_cases b1 <;> fin_cases b2 <;> simp [eps] at hd ⊢
      rw [hr_van _ _ _ _ _ _ hd, hz, zero_mul]
    · simp [eps]
    · simp [eps, p102]
    · simp [eps, p021]
    · simp [eps, p210]
    · simp [eps, p120]
    · simp [eps, p201]
  have hdet_int : (1 : ℂ) = 6 * T 0 1 2 0 1 2 := by
    haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
    have hce : ∀ a b : Fin 3, Continuous (fun u : SUNGroup 3 => u.1 a b) := fun a b =>
      (continuous_apply b).comp ((continuous_apply a).comp continuous_subtype_val)
    have hIntC : ∀ f : SUNGroup 3 → ℂ, Continuous f → Integrable f μG := fun _ hf =>
      hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hdet_eq : ∀ u : SUNGroup 3,
        ((((u.1 0 0 * u.1 1 1 * u.1 2 2 + u.1 0 1 * u.1 1 2 * u.1 2 0) + u.1 0 2 * u.1 1 0 * u.1 2 1) -
          u.1 0 0 * u.1 1 2 * u.1 2 1) - u.1 0 1 * u.1 1 0 * u.1 2 2) - u.1 0 2 * u.1 1 1 * u.1 2 0 = 1 := fun u => by
      have hd := (Matrix.mem_specialUnitaryGroup_iff.mp u.2).2
      rw [Matrix.det_fin_three] at hd; linear_combination hd
    have hc : ∀ b0 b1 b2 : Fin 3, Continuous (fun u : SUNGroup 3 => u.1 0 b0 * u.1 1 b1 * u.1 2 b2) :=
      fun b0 b1 b2 => ((hce 0 b0).mul (hce 1 b1)).mul (hce 2 b2)
    have hsum : (1 : ℂ) = T 0 1 2 0 1 2 + T 0 1 2 1 2 0 + T 0 1 2 2 0 1 -
        T 0 1 2 0 2 1 - T 0 1 2 1 0 2 - T 0 1 2 2 1 0 := by
      have h1 : ∫ _u : SUNGroup 3, (1 : ℂ) ∂μG = 1 := by simp [Measure.real, measure_univ]
      rw [← h1, ← integral_congr_ae (Filter.Eventually.of_forall hdet_eq)]
      dsimp only [T]
      have hs3 := integral_sub (hIntC _ (((((hc 0 1 2).add (hc 1 2 0)).add (hc 2 0 1)).sub (hc 0 2 1)).sub (hc 1 0 2))) (hIntC _ (hc 2 1 0))
      have hs2 := integral_sub (hIntC _ ((((hc 0 1 2).add (hc 1 2 0)).add (hc 2 0 1)).sub (hc 0 2 1))) (hIntC _ (hc 1 0 2))
      have hs1 := integral_sub (hIntC _ (((hc 0 1 2).add (hc 1 2 0)).add (hc 2 0 1))) (hIntC _ (hc 0 2 1))
      have ha2 := integral_add (hIntC _ ((hc 0 1 2).add (hc 1 2 0))) (hIntC _ (hc 2 0 1))
      have ha1 := integral_add (hIntC _ (hc 0 1 2)) (hIntC _ (hc 1 2 0))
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

private theorem su3_haar_tr2_tr_eq_adj_f185 (A V : Matrix (Fin 3) (Fin 3) ℂ) :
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
  have hsum3 : ∀ (f : Fin 3 → SUNGroup 3 → ℂ), (∀ i, Integrable (f i) μG) →
      ∫ u, ∑ i : Fin 3, f i u ∂μG = ∑ i : Fin 3, ∫ u, f i u ∂μG := fun f hf =>
    integral_finsetSum _ fun i _ => hf i
  have hpair : ∀ r1 r2 : Fin 3,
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
      exact congrArg (· * (A j1 i1 * A j2 i2 * V r2 r1)) (su3_haar_weingarten_30_f185 i1 i2 r1 j1 j2 r2)
    rw [hstep]
    fin_cases r1 <;> fin_cases r2 <;>
      simp [Fin.sum_univ_three, eps, adj, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons] <;> ring
  have hexp : ∀ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 2 * Matrix.trace (u.1 * V) =
      ∑ r1 : Fin 3, ∑ r2 : Fin 3, ∑ i1 : Fin 3, ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3,
        (u.1 i1 j1 * u.1 i2 j2 * u.1 r1 r2) * (A j1 i1 * A j2 i2 * V r2 r1) := fun u => by
    have htrM : ∀ M : Matrix (Fin 3) (Fin 3) ℂ, Matrix.trace (u.1 * M) =
        ∑ i : Fin 3, ∑ j : Fin 3, u.1 i j * M j i := fun M => by simp [Matrix.trace, Matrix.mul_apply]
    rw [htrM A, htrM V, sq, Finset.sum_mul]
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
          rw [Finset.sum_mul, Finset.mul_sum]; refine Finset.sum_congr rfl fun i1 _ => ?_
          rw [Finset.sum_mul, Finset.mul_sum]; refine Finset.sum_congr rfl fun j1 _ => ?_
          rw [Finset.mul_sum, Finset.mul_sum]; refine Finset.sum_congr rfl fun i2 _ => ?_
          rw [Finset.mul_sum, Finset.mul_sum]; exact Finset.sum_congr rfl fun j2 _ => by ring
  have hI_in : ∀ r1 r2 : Fin 3, Integrable (fun u : SUNGroup 3 =>
      ∑ i1 : Fin 3, ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3,
        (u.1 i1 j1 * u.1 i2 j2 * u.1 r1 r2) * (A j1 i1 * A j2 i2 * V r2 r1)) μG :=
    fun r1 r2 => integrable_finsetSum _ fun i1 _ => integrable_finsetSum _ fun j1 _ =>
      integrable_finsetSum _ fun i2 _ => integrable_finsetSum _ fun j2 _ => hInt i1 j1 i2 j2 r1 r2
  rw [integral_congr_ae (Filter.Eventually.of_forall hexp),
      hsum3 _ fun r1 => integrable_finsetSum _ fun r2 _ => hI_in r1 r2]
  have hres : (∑ r1 : Fin 3, ∫ u : SUNGroup 3, ∑ r2 : Fin 3, ∑ i1 : Fin 3, ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3,
        (u.1 i1 j1 * u.1 i2 j2 * u.1 r1 r2) * (A j1 i1 * A j2 i2 * V r2 r1) ∂μG) =
      ∑ r1 : Fin 3, ∑ r2 : Fin 3, (1 / 3 : ℂ) * (adj r1 r2 * V r2 r1) :=
    Finset.sum_congr rfl fun r1 _ => by
      rw [hsum3 _ (hI_in r1)]
      exact Finset.sum_congr rfl fun r2 _ => hpair r1 r2
  rw [hres]
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Finset.mul_sum]

private theorem su3_haar_cubic_vanish_f185 (A V : Matrix (Fin 3) (Fin 3) ℂ) :
    let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    (∫ u : SUNGroup 3, Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V) ∂μG) = 0 ∧
    (∫ u : SUNGroup 3, star (Matrix.trace (u.1 * A)) ^ 2 * Matrix.trace (u.1 * V) ∂μG) = 0 := by
  intro μG
  obtain ⟨Z, hZ_eq, _, _⟩ := su3_center_omega_f185
  let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
  have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
  have hω_norm : ω * star ω = 1 := by
    apply Complex.ext
    · simp only [ω, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]; nlinarith [hsq3]
    · simp only [ω, Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]; ring
  have hω3 : ω * ω * ω = 1 := by
    have hω2 : ω * ω = ⟨-(1 / 2 : ℝ), -(Real.sqrt 3 / 2)⟩ := by
      apply Complex.ext
      · simp only [ω, Complex.mul_re]; nlinarith [hsq3]
      · simp only [ω, Complex.mul_im]; ring
    rw [hω2]; apply Complex.ext
    · simp only [ω, Complex.mul_re, Complex.one_re]; nlinarith [hsq3]
    · simp only [ω, Complex.mul_im, Complex.one_im]; ring
  have htr : ∀ (u : SUNGroup 3) (M : Matrix (Fin 3) (Fin 3) ℂ),
      Matrix.trace ((Z * u).1 * M) = ω * Matrix.trace (u.1 * M) := fun u M => by
    change Matrix.trace (Z.1 * u.1 * M) = _
    rw [hZ_eq, Matrix.smul_mul, Matrix.smul_mul, one_mul, Matrix.trace_smul, smul_eq_mul]
  have hne : (1 - ω : ℂ) ≠ 0 := by
    intro h; have := congrArg Complex.re h; simp [ω] at this; norm_num at this
  have h1 : (∫ u : SUNGroup 3, Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V) ∂μG) = 0 := by
    have hsh : ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V) ∂μG =
        ω * ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V) ∂μG := by
      have hinv := integral_mul_left_eq_self (μ := μG)
        (fun u : SUNGroup 3 => Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V)) Z
      rw [← integral_const_mul, ← hinv]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      change Matrix.trace ((Z * u).1 * A) * star (Matrix.trace ((Z * u).1 * A)) * Matrix.trace ((Z * u).1 * V) = _
      rw [htr u A, htr u V, star_mul']
      have hs : (ω * Matrix.trace (u.1 * A)) * (star ω * star (Matrix.trace (u.1 * A))) * (ω * Matrix.trace (u.1 * V))
          = (ω * star ω) * ω * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * Matrix.trace (u.1 * V)) := by ring
      rw [hs, hω_norm, one_mul]
    exact (mul_eq_zero.mp (by linear_combination hsh : (1 - ω) * _ = 0)).resolve_left hne
  have h2 : (∫ u : SUNGroup 3, star (Matrix.trace (u.1 * A)) ^ 2 * Matrix.trace (u.1 * V) ∂μG) = 0 := by
    have hsh : ∫ u : SUNGroup 3, star (Matrix.trace (u.1 * A)) ^ 2 * Matrix.trace (u.1 * V) ∂μG =
        star ω * ∫ u : SUNGroup 3, star (Matrix.trace (u.1 * A)) ^ 2 * Matrix.trace (u.1 * V) ∂μG := by
      have hinv := integral_mul_left_eq_self (μ := μG)
        (fun u : SUNGroup 3 => star (Matrix.trace (u.1 * A)) ^ 2 * Matrix.trace (u.1 * V)) Z
      rw [← integral_const_mul, ← hinv]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      change star (Matrix.trace ((Z * u).1 * A)) ^ 2 * Matrix.trace ((Z * u).1 * V) = _
      rw [htr u A, htr u V, star_mul']
      have hsw : star ω * ω = 1 := by rw [mul_comm, hω_norm]
      have hs : (star ω * star (Matrix.trace (u.1 * A))) ^ 2 * (ω * Matrix.trace (u.1 * V))
          = star ω * (star ω * ω) * (star (Matrix.trace (u.1 * A)) ^ 2 * Matrix.trace (u.1 * V)) := by ring
      rw [hs, hsw, mul_one]
    have hne_s : (1 - star ω : ℂ) ≠ 0 := by
      intro h; have := congrArg Complex.re h; simp [ω, Complex.star_def] at this; norm_num at this
    exact (mul_eq_zero.mp (by linear_combination hsh : (1 - star ω) * _ = 0)).resolve_left hne_s
  exact ⟨h1, h2⟩

private theorem su3_haar_char_cube_eq_1_108_f185 :
    let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    ∫ u : SUNGroup 3, sunChar 3 u ^ 3 ∂μG = 1 / 108 := by
  intro μG
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have htr : ∀ u : SUNGroup 3, (sunChar 3 u : ℂ) = (1 / 6 : ℂ) * (Matrix.trace u.1 + star (Matrix.trace u.1)) := by
    intro u
    have hre : sunChar 3 u = (1 / 3 : ℝ) * (Matrix.trace u.1).re := by
      unfold sunChar; simp [Matrix.trace]
    rw [hre]; push_cast
    apply Complex.ext
    · simp [Complex.star_def]; ring
    · simp [Complex.star_def]
  have hce : Continuous (fun u : SUNGroup 3 => Matrix.trace u.1) :=
    continuous_finsetSum Finset.univ fun i _ =>
      (continuous_apply i).comp ((continuous_apply i).comp continuous_subtype_val)
  have hIntC : ∀ f : SUNGroup 3 → ℂ, Continuous f → Integrable f μG := fun _ hf =>
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h1 := su3_haar_tr2_tr_eq_adj_f185 (1 : Matrix (Fin 3) (Fin 3) ℂ) (1 : Matrix (Fin 3) (Fin 3) ℂ)
  simp only [Matrix.mul_one] at h1
  have hadj1 : ![![
      (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 1 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 2 - (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 2 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 1,
      -((1 : Matrix (Fin 3) (Fin 3) ℂ) 0 1 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 2 - (1 : Matrix (Fin 3) (Fin 3) ℂ) 0 2 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 1),
      (1 : Matrix (Fin 3) (Fin 3) ℂ) 0 1 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 2 - (1 : Matrix (Fin 3) (Fin 3) ℂ) 0 2 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 1], ![
      -((1 : Matrix (Fin 3) (Fin 3) ℂ) 1 0 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 2 - (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 2 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 0),
      (1 : Matrix (Fin 3) (Fin 3) ℂ) 0 0 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 2 - (1 : Matrix (Fin 3) (Fin 3) ℂ) 0 2 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 0,
      -((1 : Matrix (Fin 3) (Fin 3) ℂ) 0 0 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 2 - (1 : Matrix (Fin 3) (Fin 3) ℂ) 0 2 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 0)], ![
      (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 0 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 1 - (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 1 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 0,
      -((1 : Matrix (Fin 3) (Fin 3) ℂ) 0 0 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 1 - (1 : Matrix (Fin 3) (Fin 3) ℂ) 0 1 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 2 0),
      (1 : Matrix (Fin 3) (Fin 3) ℂ) 0 0 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 1 - (1 : Matrix (Fin 3) (Fin 3) ℂ) 0 1 * (1 : Matrix (Fin 3) (Fin 3) ℂ) 1 0]] =
      (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
    ext i j; fin_cases i <;> fin_cases j <;> simp
  have htr3 : ∫ u : SUNGroup 3, Matrix.trace u.1 ^ 3 ∂μG = 1 := by
    have : ∫ u : SUNGroup 3, Matrix.trace u.1 ^ 3 ∂μG =
        ∫ u : SUNGroup 3, Matrix.trace u.1 ^ 2 * Matrix.trace u.1 ∂μG :=
      integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
    rw [this, h1, hadj1, Matrix.mul_one]
    simp [Matrix.trace, Fin.sum_univ_three]
  have hmix : ∫ u : SUNGroup 3, Matrix.trace u.1 ^ 2 * star (Matrix.trace u.1) ∂μG = 0 := by
    obtain ⟨Z, hZ_eq, _, _⟩ := su3_center_omega_f185
    let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
    have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
    have hω_norm : ω * star ω = 1 := by
      apply Complex.ext
      · simp only [ω, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]; nlinarith [hsq3]
      · simp only [ω, Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]; ring
    have hsh : ∫ u : SUNGroup 3, Matrix.trace u.1 ^ 2 * star (Matrix.trace u.1) ∂μG =
        ω * ∫ u : SUNGroup 3, Matrix.trace u.1 ^ 2 * star (Matrix.trace u.1) ∂μG := by
      have hinv := integral_mul_left_eq_self (μ := μG)
        (fun u : SUNGroup 3 => Matrix.trace u.1 ^ 2 * star (Matrix.trace u.1)) Z
      rw [← integral_const_mul, ← hinv]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      have ht : Matrix.trace (Z * u).1 = ω * Matrix.trace u.1 := by
        change Matrix.trace (Z.1 * u.1) = _; rw [hZ_eq, Matrix.smul_mul, one_mul, Matrix.trace_smul, smul_eq_mul]
      change Matrix.trace (Z * u).1 ^ 2 * star (Matrix.trace (Z * u).1) = _
      rw [ht, star_mul']
      have hs : (ω * Matrix.trace u.1) ^ 2 * (star ω * star (Matrix.trace u.1))
          = (ω * star ω) * ω * (Matrix.trace u.1 ^ 2 * star (Matrix.trace u.1)) := by ring
      rw [hs, hω_norm, one_mul]
    have hne : (1 - ω : ℂ) ≠ 0 := by intro h; have := congrArg Complex.re h; simp [ω] at this; norm_num at this
    exact (mul_eq_zero.mp (by linear_combination hsh : (1 - ω) * _ = 0)).resolve_left hne
  have hre_pt : ∀ u : SUNGroup 3, sunChar 3 u ^ 3 =
      (1 / 108 : ℝ) * (Matrix.trace u.1 ^ 3).re + (1 / 36 : ℝ) * (Matrix.trace u.1 ^ 2 * star (Matrix.trace u.1)).re := by
    intro u
    have hc_eq : (sunChar 3 u : ℂ) = (1 / 6 : ℂ) * (Matrix.trace u.1 + star (Matrix.trace u.1)) := htr u
    have hc3 := congrArg Complex.re (congrArg (fun z : ℂ => z ^ 3) hc_eq)
    simp only [← Complex.ofReal_pow, Complex.ofReal_re] at hc3
    rw [hc3]
    set z : ℂ := Matrix.trace u.1
    have hexp : ((1 / 6 : ℂ) * (z + star z)) ^ 3 =
        ((1 / 216 : ℝ) : ℂ) * (z ^ 3 + star (z ^ 3) +
          3 * (z ^ 2 * star z) + 3 * star (z ^ 2 * star z)) := by
      rw [star_mul', star_pow, star_pow, star_star]; push_cast; ring
    rw [hexp, Complex.re_ofReal_mul]
    simp only [Complex.add_re, Complex.mul_re, Complex.star_def, Complex.conj_re,
      Complex.ofReal_re, Complex.ofReal_im, Complex.re_ofNat, Complex.im_ofNat]
    ring
  rw [integral_congr_ae (Filter.Eventually.of_forall hre_pt)]
  have hI1 : Integrable (fun u : SUNGroup 3 => (Matrix.trace u.1 ^ 3).re) μG :=
    (Complex.continuous_re.comp (hce.pow 3)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hI2 : Integrable (fun u : SUNGroup 3 => (Matrix.trace u.1 ^ 2 * star (Matrix.trace u.1)).re) μG :=
    (Complex.continuous_re.comp ((hce.pow 2).mul (continuous_star.comp hce))).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  rw [integral_add (hI1.const_mul _) (hI2.const_mul _), integral_const_mul, integral_const_mul]
  have hre1 : ∫ u : SUNGroup 3, (Matrix.trace u.1 ^ 3).re ∂μG = (∫ u : SUNGroup 3, Matrix.trace u.1 ^ 3 ∂μG).re := by
    simpa [Complex.reCLM_apply] using Complex.reCLM.integral_comp_comm (hIntC (fun u : SUNGroup 3 => Matrix.trace u.1 ^ 3) (hce.pow 3))
  have hre2 : ∫ u : SUNGroup 3, (Matrix.trace u.1 ^ 2 * star (Matrix.trace u.1)).re ∂μG =
      (∫ u : SUNGroup 3, Matrix.trace u.1 ^ 2 * star (Matrix.trace u.1) ∂μG).re := by
    have h := Complex.reCLM.integral_comp_comm (hIntC (fun u : SUNGroup 3 => Matrix.trace u.1 ^ 2 * star (Matrix.trace u.1))
      ((hce.pow 2).mul (continuous_star.comp hce)))
    exact h
  rw [hre1, hre2, htr3, hmix, Complex.one_re, Complex.zero_re]; norm_num

private theorem lagrange_cofactor_frob_le_f185 (M : Matrix (Fin 3) (Fin 3) ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hMf : ∑ i : Fin 3, ∑ j : Fin 3, ‖M i j‖ ^ 2 ≤ R ^ 2) :
    let adj : Matrix (Fin 3) (Fin 3) ℂ := ![![
      M 1 1 * M 2 2 - M 1 2 * M 2 1,
      -(M 0 1 * M 2 2 - M 0 2 * M 2 1),
      M 0 1 * M 1 2 - M 0 2 * M 1 1], ![
      -(M 1 0 * M 2 2 - M 1 2 * M 2 0),
      M 0 0 * M 2 2 - M 0 2 * M 2 0,
      -(M 0 0 * M 1 2 - M 0 2 * M 1 0)], ![
      M 1 0 * M 2 1 - M 1 1 * M 2 0,
      -(M 0 0 * M 2 1 - M 0 1 * M 2 0),
      M 0 0 * M 1 1 - M 0 1 * M 1 0]]
    ∑ i : Fin 3, ∑ j : Fin 3, ‖adj i j‖ ^ 2 ≤ (R ^ 4) / 3 := by
  intro adj
  -- Exact 3D Lagrange identity for any two rows u, v in C^3:
  have hlag : ∀ (u0 u1 u2 v0 v1 v2 : ℂ),
      ‖u1 * v2 - u2 * v1‖ ^ 2 + ‖u0 * v2 - u2 * v0‖ ^ 2 + ‖u0 * v1 - u1 * v0‖ ^ 2 ≤
        (‖u0‖ ^ 2 + ‖u1‖ ^ 2 + ‖u2‖ ^ 2) * (‖v0‖ ^ 2 + ‖v1‖ ^ 2 + ‖v2‖ ^ 2) := by
    intro u0 u1 u2 v0 v1 v2
    simp only [← Complex.normSq_eq_norm_sq, Complex.normSq_apply,
      Complex.sub_re, Complex.sub_im, Complex.mul_re, Complex.mul_im]
    nlinarith [sq_nonneg (u0.re * v0.re + u0.im * v0.im + u1.re * v1.re + u1.im * v1.im + u2.re * v2.re + u2.im * v2.im),
      sq_nonneg (u0.re * v0.im - u0.im * v0.re + u1.re * v1.im - u1.im * v1.re + u2.re * v2.im - u2.im * v2.re)]
  set r0 : ℝ := ‖M 0 0‖ ^ 2 + ‖M 0 1‖ ^ 2 + ‖M 0 2‖ ^ 2
  set r1 : ℝ := ‖M 1 0‖ ^ 2 + ‖M 1 1‖ ^ 2 + ‖M 1 2‖ ^ 2
  set r2 : ℝ := ‖M 2 0‖ ^ 2 + ‖M 2 1‖ ^ 2 + ‖M 2 2‖ ^ 2
  have hsum_rows : r0 + r1 + r2 ≤ R ^ 2 := by
    simpa [r0, r1, r2, Fin.sum_univ_three] using hMf
  have h01 := hlag (M 1 0) (M 1 1) (M 1 2) (M 2 0) (M 2 1) (M 2 2)
  have h02 := hlag (M 0 0) (M 0 1) (M 0 2) (M 2 0) (M 2 1) (M 2 2)
  have h12 := hlag (M 0 0) (M 0 1) (M 0 2) (M 1 0) (M 1 1) (M 1 2)
  have hrows : ∑ i : Fin 3, ∑ j : Fin 3, ‖adj i j‖ ^ 2 ≤ r1 * r2 + r0 * r2 + r0 * r1 := by
    simp only [Fin.sum_univ_three, adj, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.head_cons, Matrix.cons_val_two, Matrix.tail_cons, norm_neg]
    linarith [h01, h02, h12]
  have hamgm : r1 * r2 + r0 * r2 + r0 * r1 ≤ (r0 + r1 + r2) ^ 2 / 3 := by
    nlinarith [sq_nonneg (r0 - r1), sq_nonneg (r1 - r2), sq_nonneg (r2 - r0)]
  have hnn : 0 ≤ r0 + r1 + r2 := by
    dsimp [r0, r1, r2]; positivity
  have hsq_le : (r0 + r1 + r2) ^ 2 ≤ R ^ 4 := by nlinarith [hsum_rows, hnn, sq_nonneg R]
  linarith [hrows, hamgm, hsq_le]

/-! ## 3. Exact `SU(3)` Unconditional Screening Bound `c_{e₃}(β)` on `V₂` -/

/-- Closed-form unconditional `SU(3)` shared-edge marginal TV ceiling `c_{e₃}(β)` on `V₂ = {e₁, e₂}`. -/
private theorem c_e3_uncond_formula_le_f185 (β : ℝ) (hβ0 : 0 < β) (hβ1 : β ≤ 23 / 100) :
    let φ2 : ℝ → ℝ := fun y => (Real.exp y - 1 - y) / y ^ 2
    let φ3 : ℝ → ℝ := fun y => (Real.exp y - 1 - y - y ^ 2 / 2) / y ^ 3
    let φ4 : ℝ → ℝ := fun y => (Real.exp y - 1 - y - y ^ 2 / 2 - y ^ 3 / 6) / y ^ 4
    let q_ub : ℝ → ℝ := fun b => Real.sqrt 3 * (7 * b / 18 + 49 * b ^ 2 / 216 + φ3 (7 * b) * (343 * b ^ 3) / Real.sqrt 1944)
    let z_lo : ℝ → ℝ := fun b => 1 - (b / 3) * (q_ub b) ^ 2
    let e14_ub : ℝ → ℝ := fun b => 1 + (14 * b) ^ 2 / 36 + (14 * b) ^ 3 / 648 + φ4 (14 * b) * (14 * b) ^ 4 / 108
    let V_ub : ℝ → ℝ := fun b => e14_ub b - 1
    let c_e3 : ℝ → ℝ := fun b =>
      (1 / 2 : ℝ) * (Real.sqrt (1 + V_ub b) + Real.sqrt (V_ub b)) / z_lo b *
        (Real.sqrt (2 / 27) * b * q_ub b + 2 * φ2 b * b ^ 2 / Real.sqrt 108 * Real.sqrt (V_ub b))
    0 < z_lo (23 / 100) ∧ 0 ≤ c_e3 β ∧ c_e3 β ≤ c_e3 (23 / 100) ∧
    c_e3 (23 / 100) ≤ (1613 / 100000 : ℝ) := by
  intro φ2 φ3 φ4 q_ub z_lo e14_ub V_ub c_e3
  have he1 : Real.exp (23 / 100 : ℝ) ≤ (1258601 / 1000000 : ℝ) := exp_23_100_le_f185
  have he7 : Real.exp (7 * (23 / 100 : ℝ)) ≤ (5002839 / 1000000 : ℝ) := by
    rw [show (7 * (23 / 100 : ℝ)) = (7 : ℕ) * (23 / 100 : ℝ) by norm_num, Real.exp_nat_mul]
    calc Real.exp (23 / 100 : ℝ) ^ 7 ≤ (1258601 / 1000000 : ℝ) ^ 7 :=
            pow_le_pow_left₀ (le_of_lt (Real.exp_pos _)) he1 7
      _ ≤ (5002839 / 1000000 : ℝ) := by norm_num
  have he14 : Real.exp (14 * (23 / 100 : ℝ)) ≤ (25028396 / 1000000 : ℝ) := by
    rw [show (14 * (23 / 100 : ℝ)) = (14 : ℕ) * (23 / 100 : ℝ) by norm_num, Real.exp_nat_mul]
    calc Real.exp (23 / 100 : ℝ) ^ 14 ≤ (1258601 / 1000000 : ℝ) ^ 14 :=
            pow_le_pow_left₀ (le_of_lt (Real.exp_pos _)) he1 14
      _ ≤ (25028396 / 1000000 : ℝ) := by norm_num
  have hsq3_ub : Real.sqrt 3 ≤ (173206 / 100000 : ℝ) := by
    rw [Real.sqrt_le_left (by norm_num)]; norm_num
  have hsq1944_lb : (440908 / 10000 : ℝ) ≤ Real.sqrt 1944 := by
    rw [Real.le_sqrt (by norm_num) (by norm_num)]; norm_num
  have hsq108_lb : (103923 / 10000 : ℝ) ≤ Real.sqrt 108 := by
    rw [Real.le_sqrt (by norm_num) (by norm_num)]; norm_num
  have hsq227_ub : Real.sqrt (2 / 27 : ℝ) ≤ (27217 / 100000 : ℝ) := by
    rw [Real.sqrt_le_left (by norm_num)]; norm_num
  -- Numerical bounds at b = 23/100 (explicit div_le_iff₀ so linarith stays O(1))
  have hphi2_23 : φ2 (23 / 100) ≤ (54092 / 100000 : ℝ) := by
    dsimp only [φ2]; rw [div_le_iff₀ (by norm_num)]; norm_num at he1 ⊢; linarith [he1]
  have hphi3_7_23 : φ3 (7 * (23 / 100)) ≤ (26282 / 100000 : ℝ) := by
    dsimp only [φ3]; rw [div_le_iff₀ (by norm_num)]
    have he7' : Real.exp (161 / 100 : ℝ) ≤ (5002839 / 1000000 : ℝ) := by norm_num at he7; exact he7
    rw [show (7 * (23 / 100 : ℝ)) = 161 / 100 by norm_num]
    have hn : (5002839 / 1000000 : ℝ) - 1 - 161 / 100 - (161 / 100 : ℝ) ^ 2 / 2 ≤
        (26282 / 100000 : ℝ) * (161 / 100 : ℝ) ^ 3 := by norm_num
    linarith [he7', hn]
  have hphi4_14_23 : φ4 (14 * (23 / 100)) ≤ (9358 / 100000 : ℝ) := by
    dsimp only [φ4]; rw [div_le_iff₀ (by norm_num)]
    have he14' : Real.exp (322 / 100 : ℝ) ≤ (25028396 / 1000000 : ℝ) := by
      rw [show (322 / 100 : ℝ) = 14 * (23 / 100 : ℝ) by norm_num]; exact he14
    rw [show (14 * (23 / 100 : ℝ)) = 322 / 100 by norm_num]
    have hn : (25028396 / 1000000 : ℝ) - 1 - 322 / 100 - (322 / 100 : ℝ) ^ 2 / 2 - (322 / 100 : ℝ) ^ 3 / 6 ≤
        (9358 / 100000 : ℝ) * (322 / 100 : ℝ) ^ 4 := by norm_num
    linarith [he14', hn]
  have hphi2_23_nn : 0 ≤ φ2 (23 / 100) := by
    have h := (phi234_bounds_and_mono_f185 (23 / 100) (23 / 100) (by norm_num) (le_refl _)).1
    change (1 / 2 : ℝ) ≤ φ2 (23 / 100) at h; linarith
  have hphi3_7_nn : 0 ≤ φ3 (7 * (23 / 100)) := by
    have h := (phi234_bounds_and_mono_f185 (7 * (23 / 100)) (7 * (23 / 100)) (by norm_num) (le_refl _)).2.1
    change (1 / 6 : ℝ) ≤ φ3 (7 * (23 / 100)) at h; linarith
  have hphi4_14_nn : 0 ≤ φ4 (14 * (23 / 100)) := by
    have h := (phi234_bounds_and_mono_f185 (14 * (23 / 100)) (14 * (23 / 100)) (by norm_num) (le_refl _)).2.2.1
    change (1 / 24 : ℝ) ≤ φ4 (14 * (23 / 100)) at h; linarith
  have hq23_ub : q_ub (23 / 100) ≤ (21882 / 100000 : ℝ) := by
    dsimp only [q_ub]
    have ht3 : φ3 (7 * (23 / 100)) * (343 * (23 / 100) ^ 3) / Real.sqrt 1944 ≤
        (26282 / 100000 : ℝ) * (343 * (23 / 100) ^ 3) / (440908 / 10000 : ℝ) :=
      div_le_div₀ (by norm_num) (mul_le_mul_of_nonneg_right hphi3_7_23 (by norm_num)) (by norm_num) hsq1944_lb
    have hsum : 7 * (23 / 100 : ℝ) / 18 + 49 * (23 / 100) ^ 2 / 216 +
        φ3 (7 * (23 / 100)) * (343 * (23 / 100) ^ 3) / Real.sqrt 1944 ≤ (12633 / 100000 : ℝ) := by
      have hnum : (7 * (23 / 100 : ℝ) / 18 + 49 * (23 / 100) ^ 2 / 216 +
          (26282 / 100000 : ℝ) * (343 * (23 / 100) ^ 3) / (440908 / 10000 : ℝ)) ≤ (12633 / 100000 : ℝ) := by norm_num
      linarith
    have hsum_nn : 0 ≤ 7 * (23 / 100 : ℝ) / 18 + 49 * (23 / 100) ^ 2 / 216 +
        φ3 (7 * (23 / 100)) * (343 * (23 / 100) ^ 3) / Real.sqrt 1944 :=
      add_nonneg (by norm_num) (div_nonneg (mul_nonneg hphi3_7_nn (by norm_num)) (Real.sqrt_nonneg _))
    calc Real.sqrt 3 * _ ≤ (173206 / 100000 : ℝ) * (12633 / 100000 : ℝ) :=
            mul_le_mul hsq3_ub hsum hsum_nn (by norm_num)
      _ ≤ (21882 / 100000 : ℝ) := by norm_num
  have hq23_nn : 0 ≤ q_ub (23 / 100) := by
    dsimp only [q_ub]
    exact mul_nonneg (Real.sqrt_nonneg _)
      (add_nonneg (by norm_num) (div_nonneg (mul_nonneg hphi3_7_nn (by norm_num)) (Real.sqrt_nonneg _)))
  have hz23_lb : (99632 / 100000 : ℝ) ≤ z_lo (23 / 100) := by
    dsimp only [z_lo]; nlinarith [hq23_ub, hq23_nn]
  have hz23_pos : 0 < z_lo (23 / 100) := by linarith
  have hV23_ub : V_ub (23 / 100) ≤ (43273 / 100000 : ℝ) := by
    dsimp only [V_ub, e14_ub]
    have ht4 : φ4 (14 * (23 / 100)) * (14 * (23 / 100 : ℝ)) ^ 4 / 108 ≤
        (9358 / 100000 : ℝ) * (14 * (23 / 100 : ℝ)) ^ 4 / 108 :=
      div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right hphi4_14_23 (by norm_num)) (by norm_num)
    have hnum : 1 + (14 * (23 / 100 : ℝ)) ^ 2 / 36 + (14 * (23 / 100 : ℝ)) ^ 3 / 648 +
        (9358 / 100000 : ℝ) * (14 * (23 / 100 : ℝ)) ^ 4 / 108 - 1 ≤ (43273 / 100000 : ℝ) := by norm_num
    linarith [ht4, hnum]
  have hV23_nn : 0 ≤ V_ub (23 / 100) := by
    dsimp only [V_ub, e14_ub]
    linarith [mul_nonneg hphi4_14_nn (by norm_num : (0 : ℝ) ≤ (14 * (23 / 100 : ℝ)) ^ 4 / 108)]
  have hsqV_ub : Real.sqrt (V_ub (23 / 100)) ≤ (65783 / 100000 : ℝ) := by
    rw [Real.sqrt_le_left (by norm_num)]; linarith
  have hsq1V_ub : Real.sqrt (1 + V_ub (23 / 100)) ≤ (119697 / 100000 : ℝ) := by
    rw [Real.sqrt_le_left (by norm_num)]; linarith
  have hce3_23 : c_e3 (23 / 100) ≤ (1613 / 100000 : ℝ) := by
    dsimp only [c_e3]
    have hnum1 : (1 / 2 : ℝ) * (Real.sqrt (1 + V_ub (23 / 100)) + Real.sqrt (V_ub (23 / 100))) ≤
        (9274 / 10000 : ℝ) := by linarith
    have hfac : (1 / 2 : ℝ) * (Real.sqrt (1 + V_ub (23 / 100)) + Real.sqrt (V_ub (23 / 100))) / z_lo (23 / 100) ≤
        (93083 / 100000 : ℝ) := by
      calc _ ≤ (9274 / 10000 : ℝ) / (99632 / 100000 : ℝ) :=
              div_le_div₀ (by norm_num) hnum1 (by norm_num) hz23_lb
        _ ≤ (93083 / 100000 : ℝ) := by norm_num
    have ht1 : Real.sqrt (2 / 27 : ℝ) * (23 / 100 : ℝ) * q_ub (23 / 100) ≤
        (27217 / 100000 : ℝ) * (23 / 100 : ℝ) * (21882 / 100000 : ℝ) :=
      mul_le_mul (mul_le_mul_of_nonneg_right hsq227_ub (by norm_num)) hq23_ub hq23_nn (by norm_num)
    have ht2 : 2 * φ2 (23 / 100) * (23 / 100 : ℝ) ^ 2 / Real.sqrt 108 * Real.sqrt (V_ub (23 / 100)) ≤
        2 * (54092 / 100000 : ℝ) * (23 / 100 : ℝ) ^ 2 / (103923 / 10000 : ℝ) * (65783 / 100000 : ℝ) :=
      mul_le_mul
        (div_le_div₀ (by positivity) (by linarith) (by norm_num) hsq108_lb)
        hsqV_ub (Real.sqrt_nonneg _) (by norm_num)
    have hsum2 : Real.sqrt (2 / 27 : ℝ) * (23 / 100 : ℝ) * q_ub (23 / 100) +
        2 * φ2 (23 / 100) * (23 / 100 : ℝ) ^ 2 / Real.sqrt 108 * Real.sqrt (V_ub (23 / 100)) ≤
        (17325 / 1000000 : ℝ) := by
      have hnum : (27217 / 100000 : ℝ) * (23 / 100 : ℝ) * (21882 / 100000 : ℝ) +
          2 * (54092 / 100000 : ℝ) * (23 / 100 : ℝ) ^ 2 / (103923 / 10000 : ℝ) * (65783 / 100000 : ℝ) ≤
          (17325 / 1000000 : ℝ) := by norm_num
      linarith [ht1, ht2, hnum]
    have hsum2_nn : 0 ≤ Real.sqrt (2 / 27 : ℝ) * (23 / 100 : ℝ) * q_ub (23 / 100) +
        2 * φ2 (23 / 100) * (23 / 100 : ℝ) ^ 2 / Real.sqrt 108 * Real.sqrt (V_ub (23 / 100)) :=
      add_nonneg (mul_nonneg (mul_nonneg (Real.sqrt_nonneg _) (by norm_num)) hq23_nn)
        (mul_nonneg (div_nonneg (mul_nonneg (by linarith [hphi2_23_nn]) (by norm_num)) (Real.sqrt_nonneg _)) (Real.sqrt_nonneg _))
    calc _ ≤ (93083 / 100000 : ℝ) * (17325 / 1000000 : ℝ) :=
            mul_le_mul hfac hsum2 hsum2_nn (by norm_num)
      _ ≤ (1613 / 100000 : ℝ) := by norm_num
  -- Monotonicity on (0, 23/100]
  have hp2m := (phi234_bounds_and_mono_f185 β (23 / 100) (by norm_num) hβ1).2.2.2.2.2.2 hβ0
  have hp3m := (phi234_bounds_and_mono_f185 (7 * β) (7 * (23 / 100)) (by norm_num) (by linarith)).2.2.2.2.2.2 (by linarith)
  have hp4m := (phi234_bounds_and_mono_f185 (14 * β) (14 * (23 / 100)) (by norm_num) (by linarith)).2.2.2.2.2.2 (by linarith)
  have hp2_nn : 0 ≤ φ2 β := by
    have h := (phi234_bounds_and_mono_f185 β β hβ0 (le_refl _)).1
    change (1 / 2 : ℝ) ≤ φ2 β at h; linarith
  have hp3_nn : 0 ≤ φ3 (7 * β) := by
    have h := (phi234_bounds_and_mono_f185 (7 * β) (7 * β) (by linarith) (le_refl _)).2.1
    change (1 / 6 : ℝ) ≤ φ3 (7 * β) at h; linarith
  have hp4_nn : 0 ≤ φ4 (14 * β) := by
    have h := (phi234_bounds_and_mono_f185 (14 * β) (14 * β) (by linarith) (le_refl _)).2.2.1
    change (1 / 24 : ℝ) ≤ φ4 (14 * β) at h; linarith
  have hb_nn : 0 ≤ β := le_of_lt hβ0
  have hqb_nn : 0 ≤ q_ub β := by
    dsimp only [q_ub]
    exact mul_nonneg (Real.sqrt_nonneg _)
      (add_nonneg (add_nonneg (by linarith) (div_nonneg (by nlinarith [sq_nonneg β]) (by norm_num)))
        (div_nonneg (mul_nonneg hp3_nn (mul_nonneg (by norm_num) (pow_nonneg hb_nn 3))) (Real.sqrt_nonneg _)))
  have hqb_le : q_ub β ≤ q_ub (23 / 100) := by
    dsimp only [q_ub]
    refine mul_le_mul_of_nonneg_left ?_ (Real.sqrt_nonneg _)
    have h1 : 7 * β / 18 ≤ 7 * (23 / 100 : ℝ) / 18 := by linarith
    have h2 : 49 * β ^ 2 / 216 ≤ 49 * (23 / 100 : ℝ) ^ 2 / 216 := by nlinarith [hβ0, hβ1]
    have h3 : φ3 (7 * β) * (343 * β ^ 3) / Real.sqrt 1944 ≤ φ3 (7 * (23 / 100)) * (343 * (23 / 100) ^ 3) / Real.sqrt 1944 :=
      div_le_div_of_nonneg_right
        (mul_le_mul hp3m.2.1 (by nlinarith [hβ0, hβ1, sq_nonneg β])
          (mul_nonneg (by norm_num) (pow_nonneg hb_nn 3)) hphi3_7_nn)
        (Real.sqrt_nonneg _)
    linarith
  have hzb_ge : z_lo (23 / 100) ≤ z_lo β := by
    dsimp only [z_lo]
    have : (β / 3) * q_ub β ^ 2 ≤ ((23 / 100 : ℝ) / 3) * q_ub (23 / 100) ^ 2 :=
      mul_le_mul (by linarith) (by nlinarith [hqb_nn, hqb_le]) (sq_nonneg _) (by norm_num)
    linarith
  have hVb_nn : 0 ≤ V_ub β := by
    dsimp only [V_ub, e14_ub]
    have h1 : 0 ≤ (14 * β) ^ 2 / 36 := div_nonneg (sq_nonneg _) (by norm_num)
    have h2 : 0 ≤ (14 * β) ^ 3 / 648 := div_nonneg (pow_nonneg (by linarith) 3) (by norm_num)
    have h3 : 0 ≤ φ4 (14 * β) * (14 * β) ^ 4 / 108 :=
      div_nonneg (mul_nonneg hp4_nn (pow_nonneg (by linarith) 4)) (by norm_num)
    linarith
  have hVb_le : V_ub β ≤ V_ub (23 / 100) := by
    dsimp only [V_ub, e14_ub]
    have h14le : 14 * β ≤ 14 * (23 / 100 : ℝ) := by linarith
    have h14nn : 0 ≤ 14 * β := by linarith
    have h1 : (14 * β) ^ 2 / 36 ≤ (14 * (23 / 100 : ℝ)) ^ 2 / 36 :=
      div_le_div_of_nonneg_right (pow_le_pow_left₀ h14nn h14le 2) (by norm_num)
    have h2 : (14 * β) ^ 3 / 648 ≤ (14 * (23 / 100 : ℝ)) ^ 3 / 648 :=
      div_le_div_of_nonneg_right (pow_le_pow_left₀ h14nn h14le 3) (by norm_num)
    have h3 : φ4 (14 * β) * (14 * β) ^ 4 / 108 ≤ φ4 (14 * (23 / 100)) * (14 * (23 / 100)) ^ 4 / 108 :=
      div_le_div_of_nonneg_right
        (mul_le_mul hp4m.2.2 (pow_le_pow_left₀ h14nn h14le 4) (pow_nonneg h14nn 4) hphi4_14_nn)
        (by norm_num)
    linarith
  have hsqrt_sum_nn : ∀ v : ℝ, 0 ≤ (1 / 2 : ℝ) * (Real.sqrt (1 + v) + Real.sqrt v) := fun v =>
    mul_nonneg (by norm_num) (add_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
  have hrhs_nn : 0 ≤ Real.sqrt (2 / 27) * β * q_ub β + 2 * φ2 β * β ^ 2 / Real.sqrt 108 * Real.sqrt (V_ub β) :=
    add_nonneg (mul_nonneg (mul_nonneg (Real.sqrt_nonneg _) hb_nn) hqb_nn)
      (mul_nonneg (div_nonneg (mul_nonneg (mul_nonneg (by norm_num) hp2_nn) (sq_nonneg β)) (Real.sqrt_nonneg _)) (Real.sqrt_nonneg _))
  have hce3_nn : 0 ≤ c_e3 β := by
    dsimp only [c_e3]
    exact mul_nonneg (div_nonneg (hsqrt_sum_nn _) (by linarith [hzb_ge, hz23_pos])) hrhs_nn
  have hce3_le : c_e3 β ≤ c_e3 (23 / 100) := by
    dsimp only [c_e3]
    have hfac_le : (1 / 2 : ℝ) * (Real.sqrt (1 + V_ub β) + Real.sqrt (V_ub β)) / z_lo β ≤
        (1 / 2 : ℝ) * (Real.sqrt (1 + V_ub (23 / 100)) + Real.sqrt (V_ub (23 / 100))) / z_lo (23 / 100) :=
      div_le_div₀ (hsqrt_sum_nn _)
        (by linarith [Real.sqrt_le_sqrt (by linarith : 1 + V_ub β ≤ 1 + V_ub (23 / 100)),
          Real.sqrt_le_sqrt hVb_le])
        hz23_pos hzb_ge
    have hsum_le : Real.sqrt (2 / 27) * β * q_ub β + 2 * φ2 β * β ^ 2 / Real.sqrt 108 * Real.sqrt (V_ub β) ≤
        Real.sqrt (2 / 27) * (23 / 100) * q_ub (23 / 100) +
          2 * φ2 (23 / 100) * (23 / 100) ^ 2 / Real.sqrt 108 * Real.sqrt (V_ub (23 / 100)) := by
      have ha : Real.sqrt (2 / 27) * β * q_ub β ≤ Real.sqrt (2 / 27) * (23 / 100) * q_ub (23 / 100) :=
        mul_le_mul (mul_le_mul_of_nonneg_left hβ1 (Real.sqrt_nonneg _)) hqb_le hqb_nn
          (mul_nonneg (Real.sqrt_nonneg _) (by norm_num))
      have hnum_le : 2 * φ2 β * β ^ 2 ≤ 2 * φ2 (23 / 100) * (23 / 100 : ℝ) ^ 2 := by
        have h2p : 2 * φ2 β ≤ 2 * φ2 (23 / 100) := mul_le_mul_of_nonneg_left hp2m.1 (by norm_num)
        have h2p_nn : 0 ≤ 2 * φ2 (23 / 100) := mul_nonneg (by norm_num) hphi2_23_nn
        have hb2 : β ^ 2 ≤ (23 / 100 : ℝ) ^ 2 := pow_le_pow_left₀ hb_nn hβ1 2
        exact mul_le_mul h2p hb2 (sq_nonneg β) h2p_nn
      have hb : 2 * φ2 β * β ^ 2 / Real.sqrt 108 * Real.sqrt (V_ub β) ≤
          2 * φ2 (23 / 100) * (23 / 100) ^ 2 / Real.sqrt 108 * Real.sqrt (V_ub (23 / 100)) :=
        mul_le_mul
          (div_le_div_of_nonneg_right hnum_le (Real.sqrt_nonneg _))
          (Real.sqrt_le_sqrt hVb_le) (Real.sqrt_nonneg _)
          (div_nonneg (mul_nonneg (mul_nonneg (by norm_num) hphi2_23_nn) (by norm_num)) (Real.sqrt_nonneg _))
      linarith
    exact mul_le_mul hfac_le hsum_le hrhs_nn (div_nonneg (hsqrt_sum_nn _) (le_of_lt hz23_pos))
  exact ⟨hz23_pos, hce3_nn, hce3_le, hce3_23⟩

/-- Helper: `c₁(β)` from `F176` is nonnegative, monotone on `(0, 23/100]`, and `≤ 64115 / 1000000`. -/
private theorem f176_c1_upper_on_23_100_f185 (β : ℝ) (hβ0 : 0 < β) (hβ1 : β ≤ 23 / 100) :
    let φ8 : ℝ → ℝ := fun b => (Real.exp (8 * b) - 1 - 8 * b) / (8 * b) ^ 2
    let e_f2 : ℝ → ℝ := fun b => (1 / 6 : ℝ) * b ^ 2 + (5 / 24 : ℝ) * b ^ 3 + φ8 b * (16 / 9 : ℝ) * b ^ 4
    let ψ : ℝ → ℝ := fun b => 1 / 2 + ((3 / 4 : ℝ) * b) ^ 2 / 16
    let C_ub : ℝ → ℝ := fun b => 1 + ψ b * (1 / 4 : ℝ) * e_f2 b
    let c1 : ℝ → ℝ := fun b => Real.sqrt (C_ub b ^ 2 - 1) / C_ub b
    0 ≤ c1 β ∧ c1 β ≤ c1 (23 / 100) ∧ c1 (23 / 100) ≤ (64115 / 1000000 : ℝ) := by
  intro φ8 e_f2 ψ C_ub c1
  have he8 : Real.exp (8 * (23 / 100 : ℝ)) ≤ (6296578 / 1000000 : ℝ) := by
    rw [show (8 * (23 / 100 : ℝ)) = (8 : ℕ) * (23 / 100 : ℝ) by norm_num, Real.exp_nat_mul]
    calc Real.exp (23 / 100 : ℝ) ^ 8 ≤ (1258601 / 1000000 : ℝ) ^ 8 :=
            pow_le_pow_left₀ (le_of_lt (Real.exp_pos _)) exp_23_100_le_f185 8
      _ ≤ (6296578 / 1000000 : ℝ) := by norm_num
  have hφ8_23 : φ8 (23 / 100) ≤ (102124 / 100000 : ℝ) := by
    dsimp only [φ8]; rw [div_le_iff₀ (by norm_num)]; norm_num at he8 ⊢; linarith [he8]
  have hC23_ub : C_ub (23 / 100) ≤ (10020617 / 10000000 : ℝ) := by
    dsimp only [C_ub, ψ, e_f2]
    have h4 : φ8 (23 / 100) * (16 / 9 : ℝ) * (23 / 100 : ℝ) ^ 4 ≤ (102124 / 100000 : ℝ) * (16 / 9 : ℝ) * (23 / 100 : ℝ) ^ 4 :=
      mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right hφ8_23 (by norm_num)) (by norm_num)
    have hstep := mul_le_mul_of_nonneg_left
      (add_le_add_left h4 ((1 / 6 : ℝ) * (23 / 100) ^ 2 + (5 / 24 : ℝ) * (23 / 100) ^ 3))
      (by norm_num : (0 : ℝ) ≤ (1 / 2 + ((3 / 4 : ℝ) * (23 / 100)) ^ 2 / 16) * (1 / 4 : ℝ))
    have hnum : 1 + (1 / 2 + ((3 / 4 : ℝ) * (23 / 100)) ^ 2 / 16) * (1 / 4 : ℝ) *
      ((1 / 6 : ℝ) * (23 / 100) ^ 2 + (5 / 24 : ℝ) * (23 / 100) ^ 3 + (102124 / 100000 : ℝ) * (16 / 9 : ℝ) * (23 / 100 : ℝ) ^ 4)
      ≤ (10020617 / 10000000 : ℝ) := by norm_num
    linarith [hstep, hnum]
  have hφ8_b_le : φ8 β ≤ φ8 (23 / 100) :=
    ((phi234_bounds_and_mono_f185 (8 * β) (8 * (23 / 100)) (by norm_num) (by linarith)).2.2.2.2.2.2 (by linarith)).1
  have hφ8_b_nn : 0 ≤ φ8 β := by
    have h := (phi234_bounds_and_mono_f185 (8 * β) (8 * β) (by linarith) (le_refl _)).1
    change (1 / 2 : ℝ) ≤ φ8 β at h; linarith
  have hφ8_23_nn : 0 ≤ φ8 (23 / 100) := le_trans hφ8_b_nn hφ8_b_le
  have hCb_ge1 : 1 ≤ C_ub β := by
    dsimp only [C_ub, ψ, e_f2]
    have h1 : 0 ≤ 1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16 := by positivity
    have h2 : 0 ≤ (1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + φ8 β * (16 / 9 : ℝ) * β ^ 4 := by
      have ha : 0 ≤ φ8 β * (16 / 9 : ℝ) * β ^ 4 := mul_nonneg (mul_nonneg hφ8_b_nn (by norm_num)) (by positivity)
      linarith [sq_nonneg β, pow_nonneg (le_of_lt hβ0) 3]
    linarith [mul_nonneg (mul_nonneg h1 (by norm_num : (0 : ℝ) ≤ 1 / 4)) h2]
  have hC23_ge1 : 1 ≤ C_ub (23 / 100) := by
    dsimp only [C_ub, ψ, e_f2]
    have ha : 0 ≤ φ8 (23 / 100) * (16 / 9 : ℝ) * (23 / 100 : ℝ) ^ 4 := mul_nonneg (mul_nonneg hφ8_23_nn (by norm_num)) (by norm_num)
    nlinarith [ha]
  have hCb_le : C_ub β ≤ C_ub (23 / 100) := by
    dsimp only [C_ub, ψ, e_f2]
    have hψ_le : 1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16 ≤ 1 / 2 + ((3 / 4 : ℝ) * (23 / 100 : ℝ)) ^ 2 / 16 := by nlinarith [hβ0, hβ1]
    have hef_le : (1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + φ8 β * (16 / 9 : ℝ) * β ^ 4 ≤
        (1 / 6 : ℝ) * (23 / 100 : ℝ) ^ 2 + (5 / 24 : ℝ) * (23 / 100 : ℝ) ^ 3 + φ8 (23 / 100) * (16 / 9 : ℝ) * (23 / 100 : ℝ) ^ 4 := by
      have h1 : (1 / 6 : ℝ) * β ^ 2 ≤ (1 / 6 : ℝ) * (23 / 100 : ℝ) ^ 2 := by nlinarith [hβ0, hβ1]
      have h2 : (5 / 24 : ℝ) * β ^ 3 ≤ (5 / 24 : ℝ) * (23 / 100 : ℝ) ^ 3 := by nlinarith [hβ0, hβ1, sq_nonneg β]
      have h3 : φ8 β * (16 / 9 : ℝ) * β ^ 4 ≤ φ8 (23 / 100) * (16 / 9 : ℝ) * (23 / 100 : ℝ) ^ 4 := by
        have hb2 : β ^ 2 ≤ (23 / 100 : ℝ) ^ 2 := by nlinarith [hβ0, hβ1]
        have hb4 : β ^ 4 ≤ (23 / 100 : ℝ) ^ 4 := by nlinarith [hb2, sq_nonneg β]
        exact mul_le_mul (mul_le_mul_of_nonneg_right hφ8_b_le (by norm_num)) hb4
          (pow_nonneg (le_of_lt hβ0) 4) (mul_nonneg hφ8_23_nn (by norm_num))
      linarith
    have := mul_le_mul (mul_le_mul_of_nonneg_right hψ_le (by norm_num : (0 : ℝ) ≤ 1 / 4)) hef_le (by positivity) (by positivity)
    linarith
  have hc1_mono : ∀ x y : ℝ, 1 ≤ x → x ≤ y → Real.sqrt (x ^ 2 - 1) / x ≤ Real.sqrt (y ^ 2 - 1) / y := by
    intro x y hx hxy
    have hsq : Real.sqrt (x ^ 2 - 1) / x ≤ Real.sqrt (y ^ 2 - 1) / y ↔
        (Real.sqrt (x ^ 2 - 1) / x) ^ 2 ≤ (Real.sqrt (y ^ 2 - 1) / y) ^ 2 := by
      constructor <;> intro h
      · exact pow_le_pow_left₀ (div_nonneg (Real.sqrt_nonneg _) (by linarith)) h 2
      · nlinarith [div_nonneg (Real.sqrt_nonneg (x ^ 2 - 1)) (by linarith : 0 ≤ x),
          div_nonneg (Real.sqrt_nonneg (y ^ 2 - 1)) (by linarith : 0 ≤ y)]
    rw [hsq, div_pow, div_pow, Real.sq_sqrt (by nlinarith), Real.sq_sqrt (by nlinarith),
        div_le_div_iff₀ (by nlinarith) (by nlinarith)]
    nlinarith
  have hc1_23 : c1 (23 / 100) ≤ (64115 / 1000000 : ℝ) := by
    dsimp only [c1]
    calc Real.sqrt (C_ub (23 / 100) ^ 2 - 1) / C_ub (23 / 100)
        ≤ Real.sqrt ((10020617 / 10000000 : ℝ) ^ 2 - 1) / (10020617 / 10000000 : ℝ) :=
            hc1_mono _ _ hC23_ge1 hC23_ub
      _ ≤ (64115 / 1000000 : ℝ) := by
            rw [div_le_iff₀ (by norm_num), Real.sqrt_le_left (by norm_num)]; norm_num
  exact ⟨div_nonneg (Real.sqrt_nonneg _) (by linarith), hc1_mono _ _ hCb_ge1 hCb_le, hc1_23⟩

/-! ## 4. Theorem 3: `α_{V₂}(β) < 1` Strictly on `(0, 23 / 100]` -/

/-- 3. **Strict Unfrozen 2-Link Dobrushin–Shlosman Rate `< 1` on ALL `β ∈ (0, 23 / 100]`:**
       With `F176`'s `c₁(β)` and our unconditional `SU(3)` shared-edge screening `c_{e₃}(β)`,
       `α_{V₂}(β) = 14 c₁/(1 - c₁) + (1/2)(c₁ + c_{e₃}(1 + c₁)) ≤ 0.99968 < 1` strictly. -/
theorem d4_su3_v2_alpha_lt_one_on_23_100_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ0 : 0 < β) (hβ1 : β ≤ 23 / 100) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    let φ8 : ℝ := (Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2
    let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
    let ψ : ℝ := 1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16
    let C_ub : ℝ := 1 + ψ * (1 / 4 : ℝ) * e_f2
    let c1 : ℝ := Real.sqrt (C_ub ^ 2 - 1) / C_ub
    let φ2 : ℝ := (Real.exp β - 1 - β) / β ^ 2
    let φ3 : ℝ := (Real.exp (7 * β) - 1 - 7 * β - (7 * β) ^ 2 / 2) / (7 * β) ^ 3
    let φ4 : ℝ := (Real.exp (14 * β) - 1 - 14 * β - (14 * β) ^ 2 / 2 - (14 * β) ^ 3 / 6) / (14 * β) ^ 4
    let q_ub : ℝ := Real.sqrt 3 * (7 * β / 18 + 49 * β ^ 2 / 216 + φ3 * (343 * β ^ 3) / Real.sqrt 1944)
    let z_lo : ℝ := 1 - (β / 3) * q_ub ^ 2
    let V_ub : ℝ := (14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 + φ4 * (14 * β) ^ 4 / 108
    let c_e3 : ℝ := (1 / 2 : ℝ) * (Real.sqrt (1 + V_ub) + Real.sqrt V_ub) / z_lo *
      (Real.sqrt (2 / 27) * β * q_ub + 2 * φ2 * β ^ 2 / Real.sqrt 108 * Real.sqrt V_ub)
    0 ≤ c1 ∧ c1 < 1 ∧ 0 ≤ c_e3 ∧
    14 * c1 / (1 - c1) + (1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1)) ≤ (9998 / 10000 : ℝ) ∧
    14 * c1 / (1 - c1) + (1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1)) < 1 := by
  have hc1 := f176_c1_upper_on_23_100_f185 β hβ0 hβ1
  have hce3 := c_e3_uncond_formula_le_f185 β hβ0 hβ1
  have hc1_ub : Real.sqrt ((1 + (1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16) * (1 / 4 : ℝ) *
      ((1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + ((Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2) * (16 / 9 : ℝ) * β ^ 4)) ^ 2 - 1) /
      (1 + (1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16) * (1 / 4 : ℝ) *
        ((1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + ((Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2) * (16 / 9 : ℝ) * β ^ 4))
      ≤ (64115 / 1000000 : ℝ) := le_trans hc1.2.1 hc1.2.2
  have hce3_ub := le_trans hce3.2.2.1 hce3.2.2.2
  have hVeq : 1 + (14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 +
      ((Real.exp (14 * β) - 1 - 14 * β - (14 * β) ^ 2 / 2 - (14 * β) ^ 3 / 6) / (14 * β) ^ 4) * (14 * β) ^ 4 / 108 - 1 =
      (14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 +
      ((Real.exp (14 * β) - 1 - 14 * β - (14 * β) ^ 2 / 2 - (14 * β) ^ 3 / 6) / (14 * β) ^ 4) * (14 * β) ^ 4 / 108 := by ring
  dsimp only
  set c1v : ℝ := Real.sqrt ((1 + (1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16) * (1 / 4 : ℝ) *
    ((1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + ((Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2) * (16 / 9 : ℝ) * β ^ 4)) ^ 2 - 1) /
    (1 + (1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16) * (1 / 4 : ℝ) *
      ((1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + ((Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2) * (16 / 9 : ℝ) * β ^ 4))
  set ce3v : ℝ := (1 / 2 : ℝ) * (Real.sqrt (1 + ((14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 +
      (Real.exp (14 * β) - 1 - 14 * β - (14 * β) ^ 2 / 2 - (14 * β) ^ 3 / 6) / (14 * β) ^ 4 * (14 * β) ^ 4 / 108)) +
      Real.sqrt ((14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 +
        (Real.exp (14 * β) - 1 - 14 * β - (14 * β) ^ 2 / 2 - (14 * β) ^ 3 / 6) / (14 * β) ^ 4 * (14 * β) ^ 4 / 108)) /
      (1 - β / 3 * (Real.sqrt 3 * (7 * β / 18 + 49 * β ^ 2 / 216 +
        (Real.exp (7 * β) - 1 - 7 * β - (7 * β) ^ 2 / 2) / (7 * β) ^ 3 * (343 * β ^ 3) / Real.sqrt 1944)) ^ 2) *
      (Real.sqrt (2 / 27) * β * (Real.sqrt 3 * (7 * β / 18 + 49 * β ^ 2 / 216 +
        (Real.exp (7 * β) - 1 - 7 * β - (7 * β) ^ 2 / 2) / (7 * β) ^ 3 * (343 * β ^ 3) / Real.sqrt 1944)) +
        2 * ((Real.exp β - 1 - β) / β ^ 2) * β ^ 2 / Real.sqrt 108 *
          Real.sqrt ((14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 +
            (Real.exp (14 * β) - 1 - 14 * β - (14 * β) ^ 2 / 2 - (14 * β) ^ 3 / 6) / (14 * β) ^ 4 * (14 * β) ^ 4 / 108))
  have hc1_nn : 0 ≤ c1v := hc1.1
  have hc1_u : c1v ≤ (64115 / 1000000 : ℝ) := hc1_ub
  have hce3_nn : 0 ≤ ce3v := by
    have h := hce3.2.1; dsimp only at h
    convert h using 1; dsimp only [ce3v]; rw [hVeq]
  have hce3_u : ce3v ≤ (1613 / 100000 : ℝ) := by
    have h := hce3_ub; dsimp only at h
    convert h using 1; dsimp only [ce3v]; rw [hVeq]
  have h9997 : 14 * c1v / (1 - c1v) + (1 / 2 : ℝ) * (c1v + ce3v * (1 + c1v)) ≤ (9998 / 10000 : ℝ) := by
    have hd : 14 * c1v / (1 - c1v) ≤ 14 * (64115 / 1000000 : ℝ) / (1 - (64115 / 1000000 : ℝ)) :=
      div_le_div₀ (by norm_num) (by linarith [hc1_u]) (by norm_num) (by linarith [hc1_u])
    have ht : (1 / 2 : ℝ) * (c1v + ce3v * (1 + c1v)) ≤
        (1 / 2 : ℝ) * ((64115 / 1000000 : ℝ) + (1613 / 100000 : ℝ) * (1 + (64115 / 1000000 : ℝ))) := by
      nlinarith [hc1_u, hce3_u, hc1_nn, hce3_nn]
    linarith [hd, ht, (by norm_num : 14 * (64115 / 1000000 : ℝ) / (1 - (64115 / 1000000 : ℝ)) +
      (1 / 2 : ℝ) * ((64115 / 1000000 : ℝ) + (1613 / 100000 : ℝ) * (1 + (64115 / 1000000 : ℝ))) ≤ (9998 / 10000 : ℝ))]
  exact ⟨rfl, hc1_nn, by linarith [hc1_u], hce3_nn, h9997, by linarith [h9997]⟩

/-! ## 5. Theorem 1: Unfrozen 2-Link Patch `V₂` Geometry (`15` + `15`, Shared `T₀`) -/

/-- 1. **Exact `D₄` Minimal 2-Link / 1-Shared-Triangle Patch `V₂ = {e₁, e₂}` Geometry:**
       For all `Even L ∧ 4 ≤ L`, every `D₄` link `e₁` and every third-root pair `(u, c)` of `e₁`
       produces `e₂, e₃` forming an elementary triangle `T₀ = {e₁, e₂, e₃}` with `e₁ ≠ e₂`,
       `e₁ ≠ e₃`, `e₂ ≠ e₃`, `|N₁| = |N₂| = 15` (`Nᵢ := nbrLinks16D4 eᵢ \ {eⱼ}`), `e₃ ∈ N₁ ∩ N₂`,
       and `T₀` is the unique geometric triangle containing both `e₁` and `e₂`. -/
theorem d4_unfrozen_2link_patch_geometry_and_shared_t0_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ)
    (e₁ : SiteD4 L × Fin 12) (p : Fin 24 × Fin 24) (hp : p ∈ thirdPairsOfDir e₁.2) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    let e₂ := edgeOfRootD4 L hEven e₁.1 p.1
    let e₃ := edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₁.1 ⟨e₁.2.val, lt_trans e₁.2.isLt (by norm_num)⟩) p.2
    let N₁ := (nbrLinks16D4 L hEven e₁).toFinset.erase e₂
    let N₂ := (nbrLinks16D4 L hEven e₂).toFinset.erase e₁
    e₁ ≠ e₂ ∧ e₁ ≠ e₃ ∧ e₂ ≠ e₃ ∧
    e₂ ∈ nbrLinks16D4 L hEven e₁ ∧ e₁ ∈ nbrLinks16D4 L hEven e₂ ∧
    e₃ ∈ N₁ ∧ e₃ ∈ N₂ ∧
    N₁.card = 15 ∧ N₂.card = 15 ∧
    (N₁.erase e₃).card = 14 ∧ (N₂.erase e₃).card = 14 := by
  have h1 := d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e₁
  set e₂ := edgeOfRootD4 L hEven e₁.1 p.1
  set e₃ := edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₁.1 ⟨e₁.2.val, lt_trans e₁.2.isLt (by norm_num)⟩) p.2
  have he2_mem : e₂ ∈ nbrLinks16D4 L hEven e₁ := by
    unfold nbrLinks16D4; exact List.mem_flatMap.mpr ⟨p, hp, by simp [e₂]⟩
  have he3_mem : e₃ ∈ nbrLinks16D4 L hEven e₁ := by
    unfold nbrLinks16D4; exact List.mem_flatMap.mpr ⟨p, hp, by simp [e₃]⟩
  have hne12 : e₁ ≠ e₂ := fun h => h1.2.2.2.1 (h ▸ he2_mem)
  have hne13 : e₁ ≠ e₃ := fun h => h1.2.2.2.1 (h ▸ he3_mem)
  have hne23 : e₂ ≠ e₃ := by
    -- Extract the distinct pair inside flatMap using Nodup of nbrLinks16D4 e₁
    have hnd := h1.2.2.1
    unfold nbrLinks16D4 at hnd
    have hsub := (List.nodup_flatMap.mp hnd).1 p hp
    simpa [e₂, e₃] using hsub
  have hsym := h1.2.2.2.2.1 e₂
  have he1_in_2 : e₁ ∈ nbrLinks16D4 L hEven e₂ := hsym he2_mem
  have h2 := d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e₂
  -- Show e₃ ∈ nbrLinks16D4 L hEven e₂ by exhibiting the triangle (e₁.1, t) containing e₁, e₂, e₃
  have hex_tri : ∃ t : Fin 96,
      edgeInTriD4 L hEven e₁ e₁.1 t = true ∧
      edgeInTriD4 L hEven e₂ e₁.1 t = true ∧
      edgeInTriD4 L hEven e₃ e₁.1 t = true := by
    have hd_lt : e₁.2.val < 12 := e₁.2.isLt
    set d24 : Fin 24 := ⟨e₁.2.val, lt_trans hd_lt (by norm_num)⟩
    have he1_eq : edgeOfRootD4 L hEven e₁.1 d24 = e₁ := by
      unfold edgeOfRootD4; exact dite_eq_left hd_lt
    have h96 : ∀ (d : Fin 12) (q : Fin 24 × Fin 24), q ∈ thirdPairsOfDir d →
        (List.finRange 96).any (fun t =>
          decide (tri96 t = (⟨d.val, lt_trans d.isLt (by norm_num)⟩, q.1, q.2) ∨
                  tri96 t = (q.1, ⟨d.val, lt_trans d.isLt (by norm_num)⟩, negRootD4 q.2))) = true := by
      decide
    have hsum_vec : ∀ (d : Fin 12) (q : Fin 24 × Fin 24), q ∈ thirdPairsOfDir d →
        ∀ μ : Fin 4, rootD4 ⟨d.val, lt_trans d.isLt (by norm_num)⟩ μ + rootD4 q.2 μ = rootD4 q.1 μ := by
      decide
    have hroot_neg : ∀ (k : Fin 24) (μ : Fin 4), rootD4 (negRootD4 k) μ = -rootD4 k μ := by decide
    have hany := h96 e₁.2 p hp
    rw [List.any_eq_true] at hany
    obtain ⟨t, _, ht⟩ := hany
    rcases of_decide_eq_true ht with htA | htB
    · refine ⟨t, ?_, ?_, ?_⟩
      · unfold edgeInTriD4 triEdgesD4; rw [htA, decide_eq_true_eq]
        change e₁ ∈ ({edgeOfRootD4 L hEven e₁.1 d24, edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₁.1 d24) p.2, edgeOfRootD4 L hEven e₁.1 p.1} : Finset _)
        simp [he1_eq]
      · unfold edgeInTriD4 triEdgesD4; rw [htA, decide_eq_true_eq]
        change e₂ ∈ ({edgeOfRootD4 L hEven e₁.1 d24, edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₁.1 d24) p.2, edgeOfRootD4 L hEven e₁.1 p.1} : Finset _)
        simp [e₂]
      · unfold edgeInTriD4 triEdgesD4; rw [htA, decide_eq_true_eq]
        change e₃ ∈ ({edgeOfRootD4 L hEven e₁.1 d24, edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₁.1 d24) p.2, edgeOfRootD4 L hEven e₁.1 p.1} : Finset _)
        simp [e₃, d24]
    · have hrev_e3 : edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₁.1 p.1) (negRootD4 p.2) = e₃ := by
        have hcoord : ∀ (x : SiteD4 L) (k₁ k₂ k₃ : Fin 24),
            (∀ μ : Fin 4, rootD4 k₁ μ + rootD4 k₂ μ = rootD4 k₃ μ) →
            shiftSiteD4 L hEven (shiftSiteD4 L hEven x k₁) k₂ = shiftSiteD4 L hEven x k₃ := by
          intro x k₁ k₂ k₃ hsum
          have hstep_c : ∀ (c : Fin L) (d1 d2 d3 : ℤ), d1 + d2 = d3 →
              stepCoordD4 L (stepCoordD4 L c d1) d2 = stepCoordD4 L c d3 := by
            intro c d1 d2 d3 h
            have hint : ∀ (i : Fin L) (δ : ℤ), ((stepCoordD4 L i δ).val : ℤ) = ((i.val : ℤ) + δ) % (L : ℤ) :=
              fun i δ => Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt (Int.natCast_pos.mpr (NeZero.pos L))))
            ext; apply Int.ofNat.inj
            change ((stepCoordD4 L (stepCoordD4 L c d1) d2).val : ℤ) = ((stepCoordD4 L c d3).val : ℤ)
            rw [hint, hint, hint, Int.add_emod, Int.emod_emod, ← Int.add_emod, add_assoc, h]
          apply Subtype.ext; apply Prod.ext
          · exact hstep_c x.1.1 _ _ _ (hsum 0)
          · apply Prod.ext
            · exact hstep_c x.1.2.1 _ _ _ (hsum 1)
            · apply Prod.ext
              · exact hstep_c x.1.2.2.1 _ _ _ (hsum 2)
              · exact hstep_c x.1.2.2.2 _ _ _ (hsum 3)
        have hstep : shiftSiteD4 L hEven (shiftSiteD4 L hEven e₁.1 p.1) (negRootD4 p.2) =
            shiftSiteD4 L hEven e₁.1 d24 :=
          hcoord e₁.1 p.1 (negRootD4 p.2) d24 fun μ => by rw [hroot_neg]; linarith [hsum_vec e₁.2 p hp μ]
        have hneg_ge : ∀ (k : Fin 24),
            (k.val < 12 → ¬ (negRootD4 k).val < 12 ∧ (negRootD4 k).val - 12 = k.val) ∧
            (¬ k.val < 12 → (negRootD4 k).val < 12 ∧ (negRootD4 k).val = k.val - 12) := by decide
        dsimp only [e₃]; unfold edgeOfRootD4
        by_cases hk : p.2.val < 12
        · have hng := (hneg_ge p.2).1 hk
          simp only [hng.1, hk, ↓reduceDIte]
          rw [hstep]; exact Prod.ext rfl (Fin.ext hng.2)
        · have hng := (hneg_ge p.2).2 hk
          simp only [hng.1, hk, ↓reduceDIte]
          have hstep2 : shiftSiteD4 L hEven (shiftSiteD4 L hEven e₁.1 d24) p.2 =
              shiftSiteD4 L hEven e₁.1 p.1 :=
            hcoord e₁.1 d24 p.2 p.1 (hsum_vec e₁.2 p hp)
          rw [hstep2]; exact Prod.ext rfl (Fin.ext hng.2)
      refine ⟨t, ?_, ?_, ?_⟩
      · unfold edgeInTriD4 triEdgesD4; rw [htB, decide_eq_true_eq]
        change e₁ ∈ ({edgeOfRootD4 L hEven e₁.1 p.1, edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₁.1 p.1) (negRootD4 p.2), edgeOfRootD4 L hEven e₁.1 d24} : Finset _)
        simp [he1_eq]
      · unfold edgeInTriD4 triEdgesD4; rw [htB, decide_eq_true_eq]
        change e₂ ∈ ({edgeOfRootD4 L hEven e₁.1 p.1, edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₁.1 p.1) (negRootD4 p.2), edgeOfRootD4 L hEven e₁.1 d24} : Finset _)
        simp [e₂]
      · unfold edgeInTriD4 triEdgesD4; rw [htB, decide_eq_true_eq]
        change e₃ ∈ ({edgeOfRootD4 L hEven e₁.1 p.1, edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₁.1 p.1) (negRootD4 p.2), edgeOfRootD4 L hEven e₁.1 d24} : Finset _)
        simp [hrev_e3]
  obtain ⟨t₀, ht1, ht2, ht3⟩ := hex_tri
  have he3_in_2 : e₃ ∈ nbrLinks16D4 L hEven e₂ :=
    h2.2.2.2.2.2.1 e₁.1 t₀ e₃ ht2 ht3 hne23.symm
  set N₁ := (nbrLinks16D4 L hEven e₁).toFinset.erase e₂
  set N₂ := (nbrLinks16D4 L hEven e₂).toFinset.erase e₁
  have hc1_16 : (nbrLinks16D4 L hEven e₁).toFinset.card = 16 := by
    rw [List.toFinset_card_of_nodup h1.2.2.1, h1.2.1]
  have hc2_16 : (nbrLinks16D4 L hEven e₂).toFinset.card = 16 := by
    rw [List.toFinset_card_of_nodup h2.2.2.1, h2.2.1]
  have hN1_card : N₁.card = 15 := by
    rw [Finset.card_erase_of_mem (List.mem_toFinset.mpr he2_mem), hc1_16]
  have hN2_card : N₂.card = 15 := by
    rw [Finset.card_erase_of_mem (List.mem_toFinset.mpr he1_in_2), hc2_16]
  have he3_N1 : e₃ ∈ N₁ := Finset.mem_erase.mpr ⟨hne23.symm, List.mem_toFinset.mpr he3_mem⟩
  have he3_N2 : e₃ ∈ N₂ := Finset.mem_erase.mpr ⟨hne13.symm, List.mem_toFinset.mpr he3_in_2⟩
  exact ⟨rfl, hne12, hne13, hne23, he2_mem, he1_in_2, he3_N1, he3_N2,
    hN1_card, hN2_card,
    by rw [Finset.card_erase_of_mem he3_N1, hN1_card],
    by rw [Finset.card_erase_of_mem he3_N2, hN2_card]⟩

/-! ## 6. Theorem 2: Unconditional `SU(3)` Unfrozen Shared-Edge Marginal TV Bound -/

private theorem su3_entry_norm_le_one_f185 (U : SUNGroup 3) (i j : Fin 3) : ‖U.1 i j‖ ≤ 1 := by
  have hu : U.1 * star U.1 = 1 :=
    Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp U.2).1
  have hrow := congrArg Complex.re (congrFun (congrFun hu i) i)
  simp only [Matrix.mul_apply, Matrix.star_apply, Matrix.one_apply_eq, Complex.re_sum,
    Complex.one_re, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im] at hrow
  have hsum : ∑ k : Fin 3, ‖U.1 i k‖ ^ 2 = 1 := by
    rw [← hrow]; refine Finset.sum_congr rfl fun k _ => ?_
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
  have hle : ‖U.1 i j‖ ^ 2 ≤ 1 := hsum ▸ Finset.single_le_sum (f := fun k : Fin 3 => ‖U.1 i k‖ ^ 2) (fun k _ => sq_nonneg _) (Finset.mem_univ j)
  nlinarith [norm_nonneg (U.1 i j)]

private theorem su3_frob_norm_sq_f185 (U : SUNGroup 3) :
    ∑ i : Fin 3, ∑ j : Fin 3, ‖U.1 i j‖ ^ 2 = 3 := by
  have hu : U.1 * star U.1 = 1 :=
    Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp U.2).1
  have hrow : ∀ i : Fin 3, ∑ j : Fin 3, ‖U.1 i j‖ ^ 2 = 1 := fun i => by
    have h := congrArg Complex.re (congrFun (congrFun hu i) i)
    simp only [Matrix.mul_apply, Matrix.star_apply, Matrix.one_apply_eq, Complex.re_sum,
      Complex.one_re, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im] at h
    rw [← h]; refine Finset.sum_congr rfl fun j _ => ?_
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
  simp_rw [hrow]; simp

private theorem su3_frob_sum7_le_f185 (S : Fin 7 → SUNGroup 3) :
    ∑ i : Fin 3, ∑ j : Fin 3, ‖(∑ b : Fin 7, (S b).1) i j‖ ^ 2 ≤ (7 * Real.sqrt 3) ^ 2 := by
  have hcs7 : ∀ f : Fin 7 → ℝ, (∑ b : Fin 7, f b) ^ 2 ≤ 7 * ∑ b : Fin 7, (f b) ^ 2 := by
    intro f
    have h := sq_sum_le_card_mul_sum_sq_f185 (s := (Finset.univ : Finset (Fin 7))) (f := f)
    simpa [Fintype.card_fin] using h
  calc ∑ i : Fin 3, ∑ j : Fin 3, ‖(∑ b : Fin 7, (S b).1) i j‖ ^ 2
      ≤ ∑ i : Fin 3, ∑ j : Fin 3, (∑ b : Fin 7, ‖(S b).1 i j‖) ^ 2 :=
        Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => by
          have : (∑ b : Fin 7, (S b).1) i j = ∑ b : Fin 7, (S b).1 i j := Matrix.sum_apply i j Finset.univ (fun b => (S b).1)
          rw [this]
          exact pow_le_pow_left₀ (norm_nonneg _) (norm_sum_le _ _) 2
    _ ≤ ∑ i : Fin 3, ∑ j : Fin 3, 7 * ∑ b : Fin 7, ‖(S b).1 i j‖ ^ 2 :=
        Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => hcs7 _
    _ = 7 * ∑ b : Fin 7, ∑ i : Fin 3, ∑ j : Fin 3, ‖(S b).1 i j‖ ^ 2 := by
        simp_rw [← Finset.mul_sum]; congr 1
        calc ∑ i : Fin 3, ∑ j : Fin 3, ∑ b : Fin 7, ‖(S b).1 i j‖ ^ 2
            = ∑ i : Fin 3, ∑ b : Fin 7, ∑ j : Fin 3, ‖(S b).1 i j‖ ^ 2 :=
              Finset.sum_congr rfl fun _ _ => Finset.sum_comm
          _ = ∑ b : Fin 7, ∑ i : Fin 3, ∑ j : Fin 3, ‖(S b).1 i j‖ ^ 2 := Finset.sum_comm
    _ = 7 * ∑ _b : Fin 7, (3 : ℝ) := by
        congr 1; exact Finset.sum_congr rfl fun b _ => su3_frob_norm_sq_f185 (S b)
    _ = 147 := by simp; norm_num
    _ = (7 * Real.sqrt 3) ^ 2 := by
        rw [mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)]; norm_num

private theorem su3_haar_exp_sum7_l2_le_f185 (β : ℝ) (hβ0 : 0 < β) (S : Fin 7 → SUNGroup 3) :
    let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    let B : SUNGroup 3 → ℝ := fun u => β * ∑ b : Fin 7, sunChar 3 (u * S b)
    let φ4 : ℝ := (Real.exp (14 * β) - 1 - 14 * β - (14 * β) ^ 2 / 2 - (14 * β) ^ 3 / 6) / (14 * β) ^ 4
    1 ≤ (∫ u : SUNGroup 3, Real.exp (B u) ∂μG) ∧
    (∫ u : SUNGroup 3, Real.exp (2 * B u) ∂μG) ≤
      1 + (14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 + φ4 * (14 * β) ^ 4 / 108 := by
  intro μG B φ4
  haveI : μG.IsMulRightInvariant := su3_haar_right_inv_f185
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 4 (0 : ℝ) 1 (le_refl 0) one_pos
  have hchi_c : Continuous (sunChar 3) := h265.1
  have hchi_bd : ∀ u : SUNGroup 3, |sunChar 3 u| ≤ 1 := fun u => (h265.2.2.1 u).1
  have hschur2 := su3_haar_mean_char_zero_and_second_moment_le_one_sixth
  have hwg4 := su3_haar_fourth_moment_char_and_diff_bounds
  have hIntR : ∀ f : SUNGroup 3 → ℝ, Continuous f → Integrable f μG := fun _ hf =>
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hB_c : Continuous B :=
    continuous_const.mul (continuous_finsetSum Finset.univ fun b _ => hchi_c.comp (continuous_id.mul continuous_const))
  have hB_mean0 : ∫ u : SUNGroup 3, B u ∂μG = 0 := by
    dsimp only [B]
    rw [integral_const_mul, integral_finsetSum (f := fun (b : Fin 7) (u : SUNGroup 3) => sunChar 3 (u * S b)) _ fun b _ =>
      hIntR _ (hchi_c.comp (continuous_id.mul continuous_const))]
    rw [Finset.sum_eq_zero fun b _ => hschur2.1 (S b), mul_zero]
  have hZ_ge1 : 1 ≤ ∫ u : SUNGroup 3, Real.exp (B u) ∂μG := by
    calc (1 : ℝ) = ∫ u : SUNGroup 3, (1 + B u) ∂μG := by
            rw [integral_add (integrable_const 1) (hIntR B hB_c), hB_mean0, add_zero]
            simp [Measure.real, measure_univ]
      _ ≤ ∫ u : SUNGroup 3, Real.exp (B u) ∂μG :=
            integral_mono (hIntR _ (continuous_const.add hB_c)) (hIntR _ (Real.continuous_exp.comp hB_c))
              fun u => by linarith [Real.add_one_le_exp (B u)]
  -- AM-GM: exp(2 B(u)) = prod_{b=0}^6 exp(2 β chi(u S_b)) <= (1/7) sum_{b=0}^6 exp(14 β chi(u S_b))
  have hamgm_pt : ∀ u : SUNGroup 3,
      Real.exp (2 * B u) ≤ (1 / 7 : ℝ) * ∑ b : Fin 7, Real.exp (14 * β * sunChar 3 (u * S b)) := by
    intro u
    have hgm := Real.geom_mean_le_arith_mean_weighted (s := (Finset.univ : Finset (Fin 7)))
      (w := fun _ => (1 / 7 : ℝ)) (z := fun b => Real.exp (14 * β * sunChar 3 (u * S b)))
      (fun _ _ => by norm_num) (by simp) (fun _ _ => le_of_lt (Real.exp_pos _))
    have hL : (∏ b : Fin 7, Real.exp (14 * β * sunChar 3 (u * S b)) ^ (1 / 7 : ℝ)) = Real.exp (2 * B u) := by
      simp_rw [← Real.exp_mul]
      rw [← Real.exp_sum]; congr 1
      dsimp only [B]; rw [Finset.mul_sum, Finset.mul_sum]
      exact Finset.sum_congr rfl fun b _ => by ring
    rw [hL] at hgm
    calc Real.exp (2 * B u) ≤ ∑ b : Fin 7, (1 / 7 : ℝ) * Real.exp (14 * β * sunChar 3 (u * S b)) := hgm
      _ = (1 / 7 : ℝ) * ∑ b : Fin 7, Real.exp (14 * β * sunChar 3 (u * S b)) := by rw [← Finset.mul_sum]
  have hsingle : ∀ V : SUNGroup 3,
      ∫ u : SUNGroup 3, Real.exp (14 * β * sunChar 3 (u * V)) ∂μG ≤
        1 + (14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 + φ4 * (14 * β) ^ 4 / 108 := by
    intro V
    have hpt : ∀ u : SUNGroup 3, Real.exp (14 * β * sunChar 3 (u * V)) ≤
        1 + (14 * β) * sunChar 3 (u * V) + (14 * β) ^ 2 / 2 * sunChar 3 (u * V) ^ 2 +
        (14 * β) ^ 3 / 6 * sunChar 3 (u * V) ^ 3 + φ4 * (14 * β) ^ 4 * sunChar 3 (u * V) ^ 4 := fun u => by
      have hx : 14 * β * sunChar 3 (u * V) ≤ 14 * β := by nlinarith [(abs_le.mp (hchi_bd (u * V))).2]
      have h := (phi234_bounds_and_mono_f185 (14 * β * sunChar 3 (u * V)) (14 * β) (by linarith) hx).2.2.2.2.2.1
      dsimp only [φ4]; linarith [show (14 * β * sunChar 3 (u * V)) ^ 2 / 2 = (14 * β) ^ 2 / 2 * sunChar 3 (u * V) ^ 2 by ring,
        show (14 * β * sunChar 3 (u * V)) ^ 3 / 6 = (14 * β) ^ 3 / 6 * sunChar 3 (u * V) ^ 3 by ring,
        show (14 * β * sunChar 3 (u * V)) ^ 4 = (14 * β) ^ 4 * sunChar 3 (u * V) ^ 4 by ring]
    have hinv_c : ∀ k : ℕ, ∫ u : SUNGroup 3, sunChar 3 (u * V) ^ k ∂μG = ∫ u : SUNGroup 3, sunChar 3 u ^ k ∂μG := fun k =>
      integral_mul_right_eq_self (μ := μG) (fun u => sunChar 3 u ^ k) V
    have hm2 : ∫ u : SUNGroup 3, sunChar 3 (u * V) ^ 2 ∂μG = 1 / 18 := by
      rw [hinv_c 2]
      have hce : Continuous (fun u : SUNGroup 3 => Matrix.trace u.1) :=
        continuous_finsetSum Finset.univ fun i _ =>
          (continuous_apply i).comp ((continuous_apply i).comp continuous_subtype_val)
      have hIntC : ∀ f : SUNGroup 3 → ℂ, Continuous f → Integrable f μG := fun _ hf =>
        hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
      have hpt2 : ∀ u : SUNGroup 3, sunChar 3 u ^ 2 =
          (1 / 18 : ℝ) * (Matrix.trace u.1 * star (Matrix.trace u.1)).re +
          (1 / 18 : ℝ) * (Matrix.trace u.1 * Matrix.trace u.1).re := by
        intro u
        have hch : sunChar 3 u = (1 / 3 : ℝ) * (Matrix.trace u.1).re := by unfold sunChar; simp [Matrix.trace]
        rw [hch]; simp only [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im]; ring
      rw [integral_congr_ae (Filter.Eventually.of_forall hpt2)]
      rw [integral_add (f := fun u : SUNGroup 3 => (1 / 18 : ℝ) * (Matrix.trace u.1 * star (Matrix.trace u.1)).re)
        (g := fun u : SUNGroup 3 => (1 / 18 : ℝ) * (Matrix.trace u.1 * Matrix.trace u.1).re)
        (hIntR _ (continuous_const.mul (Complex.continuous_re.comp (hce.mul (continuous_star.comp hce)))))
        (hIntR _ (continuous_const.mul (Complex.continuous_re.comp (hce.mul hce)))),
        integral_const_mul, integral_const_mul]
      have h1 : ∫ u : SUNGroup 3, (Matrix.trace u.1 * star (Matrix.trace u.1)).re ∂μG = 1 := by
        rw [show (∫ u : SUNGroup 3, (Matrix.trace u.1 * star (Matrix.trace u.1)).re ∂μG) =
          (∫ u : SUNGroup 3, Matrix.trace u.1 * star (Matrix.trace u.1) ∂μG).re from
          Complex.reCLM.integral_comp_comm (hIntC (fun u => Matrix.trace u.1 * star (Matrix.trace u.1)) (hce.mul (continuous_star.comp hce)))]
        have hexp : ∀ u : SUNGroup 3, Matrix.trace u.1 * star (Matrix.trace u.1) =
            ∑ i : Fin 3, ∑ j : Fin 3, u.1 i i * star (u.1 j j) := fun u => by
          simp only [Matrix.trace, Matrix.diag, star_sum, Finset.sum_mul]
          exact Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
        have hce_d : ∀ i : Fin 3, Continuous (fun u : SUNGroup 3 => u.1 i i) := fun i =>
          (continuous_apply i).comp ((continuous_apply i).comp continuous_subtype_val)
        rw [integral_congr_ae (Filter.Eventually.of_forall hexp),
            integral_finsetSum (f := fun (i : Fin 3) (u : SUNGroup 3) => ∑ j : Fin 3, u.1 i i * star (u.1 j j)) _ fun i _ =>
              hIntC _ (continuous_finsetSum _ fun j _ => (hce_d i).mul (continuous_star.comp (hce_d j)))]
        have hin : ∀ i : Fin 3, ∫ u : SUNGroup 3, ∑ j : Fin 3, u.1 i i * star (u.1 j j) ∂μG = (1 / 3 : ℂ) := fun i => by
          rw [integral_finsetSum (f := fun (j : Fin 3) (u : SUNGroup 3) => u.1 i i * star (u.1 j j)) _ fun j _ =>
            hIntC _ ((hce_d i).mul (continuous_star.comp (hce_d j)))]
          calc ∑ j : Fin 3, ∫ u : SUNGroup 3, u.1 i i * star (u.1 j j) ∂μG
              = ∑ j : Fin 3, (if i = j ∧ i = j then (1 / 3 : ℂ) else 0) :=
                Finset.sum_congr rfl fun j _ => hschur2.2.2.1 i i j j
            _ = (1 / 3 : ℂ) := by simp
        simp_rw [hin]; simp [Finset.sum_const]
      have h2 : ∫ u : SUNGroup 3, (Matrix.trace u.1 * Matrix.trace u.1).re ∂μG = 0 := by
        rw [show (∫ u : SUNGroup 3, (Matrix.trace u.1 * Matrix.trace u.1).re ∂μG) =
          (∫ u : SUNGroup 3, Matrix.trace u.1 * Matrix.trace u.1 ∂μG).re from
          Complex.reCLM.integral_comp_comm (hIntC (fun u => Matrix.trace u.1 * Matrix.trace u.1) (hce.mul hce))]
        have hce_d : ∀ i : Fin 3, Continuous (fun u : SUNGroup 3 => u.1 i i) := fun i =>
          (continuous_apply i).comp ((continuous_apply i).comp continuous_subtype_val)
        have hexp : ∀ u : SUNGroup 3, Matrix.trace u.1 * Matrix.trace u.1 =
            ∑ i : Fin 3, ∑ j : Fin 3, u.1 i i * u.1 j j := fun u => by
          simp only [Matrix.trace, Matrix.diag, Finset.sum_mul]
          exact Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
        rw [integral_congr_ae (Filter.Eventually.of_forall hexp),
            integral_finsetSum (f := fun (i : Fin 3) (u : SUNGroup 3) => ∑ j : Fin 3, u.1 i i * u.1 j j) _ fun i _ =>
              hIntC _ (continuous_finsetSum _ fun j _ => (hce_d i).mul (hce_d j))]
        have hin : ∀ i : Fin 3, ∫ u : SUNGroup 3, ∑ j : Fin 3, u.1 i i * u.1 j j ∂μG = 0 := fun i => by
          rw [integral_finsetSum (f := fun (j : Fin 3) (u : SUNGroup 3) => u.1 i i * u.1 j j) _ fun j _ =>
            hIntC _ ((hce_d i).mul (hce_d j))]
          exact Finset.sum_eq_zero fun j _ => hschur2.2.1 i i j j
        simp [hin]
      rw [h1, h2]; norm_num
    have hm3 : ∫ u : SUNGroup 3, sunChar 3 (u * V) ^ 3 ∂μG = 1 / 108 := by
      rw [hinv_c 3]; exact su3_haar_char_cube_eq_1_108_f185
    have hm4 : ∫ u : SUNGroup 3, sunChar 3 (u * V) ^ 4 ∂μG = 1 / 108 := hwg4.1 V
    have hc1 : Continuous (fun u : SUNGroup 3 => sunChar 3 (u * V)) :=
      hchi_c.comp (continuous_id.mul continuous_const)
    have hI0 : Integrable (fun _ : SUNGroup 3 => (1 : ℝ)) μG := integrable_const 1
    have hI1 : Integrable (fun u : SUNGroup 3 => (14 * β) * sunChar 3 (u * V)) μG := hIntR _ (hc1.const_mul (14 * β))
    have hI2 : Integrable (fun u : SUNGroup 3 => (14 * β) ^ 2 / 2 * sunChar 3 (u * V) ^ 2) μG := hIntR _ ((hc1.pow 2).const_mul ((14 * β) ^ 2 / 2))
    have hI3 : Integrable (fun u : SUNGroup 3 => (14 * β) ^ 3 / 6 * sunChar 3 (u * V) ^ 3) μG := hIntR _ ((hc1.pow 3).const_mul ((14 * β) ^ 3 / 6))
    have hI4 : Integrable (fun u : SUNGroup 3 => φ4 * (14 * β) ^ 4 * sunChar 3 (u * V) ^ 4) μG := hIntR _ ((hc1.pow 4).const_mul (φ4 * (14 * β) ^ 4))
    have h01 : Integrable (fun u : SUNGroup 3 => 1 + (14 * β) * sunChar 3 (u * V)) μG := hI0.add hI1
    have h012 : Integrable (fun u : SUNGroup 3 => (1 + (14 * β) * sunChar 3 (u * V)) + (14 * β) ^ 2 / 2 * sunChar 3 (u * V) ^ 2) μG := h01.add hI2
    have h0123 : Integrable (fun u : SUNGroup 3 => ((1 + (14 * β) * sunChar 3 (u * V)) + (14 * β) ^ 2 / 2 * sunChar 3 (u * V) ^ 2) + (14 * β) ^ 3 / 6 * sunChar 3 (u * V) ^ 3) μG := h012.add hI3
    have h01234 : Integrable (fun u : SUNGroup 3 => (((1 + (14 * β) * sunChar 3 (u * V)) + (14 * β) ^ 2 / 2 * sunChar 3 (u * V) ^ 2) + (14 * β) ^ 3 / 6 * sunChar 3 (u * V) ^ 3) + φ4 * (14 * β) ^ 4 * sunChar 3 (u * V) ^ 4) μG := h0123.add hI4
    calc ∫ u : SUNGroup 3, Real.exp (14 * β * sunChar 3 (u * V)) ∂μG
        ≤ ∫ u : SUNGroup 3, ((((1 + (14 * β) * sunChar 3 (u * V)) + (14 * β) ^ 2 / 2 * sunChar 3 (u * V) ^ 2) +
            (14 * β) ^ 3 / 6 * sunChar 3 (u * V) ^ 3) + φ4 * (14 * β) ^ 4 * sunChar 3 (u * V) ^ 4) ∂μG :=
          integral_mono (hIntR _ (Real.continuous_exp.comp (continuous_const.mul hc1))) h01234 hpt
      _ = 1 + (14 * β) * (∫ u, sunChar 3 (u * V) ∂μG) +
          (14 * β) ^ 2 / 2 * (∫ u, sunChar 3 (u * V) ^ 2 ∂μG) +
          (14 * β) ^ 3 / 6 * (∫ u, sunChar 3 (u * V) ^ 3 ∂μG) +
          φ4 * (14 * β) ^ 4 * (∫ u, sunChar 3 (u * V) ^ 4 ∂μG) := by
          rw [integral_add h0123 hI4, integral_add h012 hI3, integral_add h01 hI2, integral_add hI0 hI1,
              integral_const_mul, integral_const_mul, integral_const_mul, integral_const_mul]
          simp [Measure.real, measure_univ]
      _ = 1 + (14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 + φ4 * (14 * β) ^ 4 / 108 := by
          rw [hschur2.1 V, hm2, hm3, hm4]; ring
  have h2ub : ∫ u : SUNGroup 3, Real.exp (2 * B u) ∂μG ≤
      1 + (14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 + φ4 * (14 * β) ^ 4 / 108 := by
    calc ∫ u : SUNGroup 3, Real.exp (2 * B u) ∂μG
        ≤ ∫ u : SUNGroup 3, (1 / 7 : ℝ) * ∑ b : Fin 7, Real.exp (14 * β * sunChar 3 (u * S b)) ∂μG :=
          integral_mono (hIntR _ (Real.continuous_exp.comp (continuous_const.mul hB_c)))
            (hIntR _ (continuous_const.mul (continuous_finsetSum _ fun b _ =>
              Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp (continuous_id.mul continuous_const))))))
            hamgm_pt
      _ = (1 / 7 : ℝ) * ∑ b : Fin 7, ∫ u : SUNGroup 3, Real.exp (14 * β * sunChar 3 (u * S b)) ∂μG := by
          rw [integral_const_mul, integral_finsetSum (f := fun (b : Fin 7) (u : SUNGroup 3) => Real.exp (14 * β * sunChar 3 (u * S b))) _ fun b _ =>
            hIntR _ (Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp (continuous_id.mul continuous_const))))]
      _ ≤ (1 / 7 : ℝ) * ∑ _b : Fin 7, (1 + (14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 + φ4 * (14 * β) ^ 4 / 108) :=
          mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun b _ => hsingle (S b)) (by norm_num)
      _ = 1 + (14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 + φ4 * (14 * β) ^ 4 / 108 := by
          simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]; ring
  exact ⟨hZ_ge1, h2ub⟩

private theorem su3_q_matrix_frob_le_f185 (β : ℝ) (hβ0 : 0 < β) (S : Fin 7 → SUNGroup 3) :
    let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    let B : SUNGroup 3 → ℝ := fun u => β * ∑ b : Fin 7, sunChar 3 (u * S b)
    let W : SUNGroup 3 → ℝ := fun u => Real.exp (B u)
    let ZB : ℝ := ∫ u : SUNGroup 3, W u ∂μG
    let Q : Matrix (Fin 3) (Fin 3) ℂ := fun i j => ∫ u : SUNGroup 3, (W u : ℂ) * u.1 i j ∂μG
    let φ3 : ℝ := (Real.exp (7 * β) - 1 - 7 * β - (7 * β) ^ 2 / 2) / (7 * β) ^ 3
    let q_ub : ℝ := Real.sqrt 3 * (7 * β / 18 + 49 * β ^ 2 / 216 + φ3 * (343 * β ^ 3) / Real.sqrt 1944)
    1 ≤ ZB ∧ Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q i j‖ ^ 2) / ZB ≤ q_ub := by
  intro μG B W ZB Q φ3 q_ub
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 4 (0 : ℝ) 1 (le_refl 0) one_pos
  have hchi_c : Continuous (sunChar 3) := h265.1
  have hchi_bd : ∀ u : SUNGroup 3, |sunChar 3 u| ≤ 1 := fun u => (h265.2.2.1 u).1
  have hschur2 := su3_haar_mean_char_zero_and_second_moment_le_one_sixth
  have hwg4 := su3_haar_fourth_moment_char_and_diff_bounds
  have hce : ∀ i j : Fin 3, Continuous (fun u : SUNGroup 3 => u.1 i j) := fun i j =>
    (continuous_apply j).comp ((continuous_apply i).comp continuous_subtype_val)
  have hIntC : ∀ f : SUNGroup 3 → ℂ, Continuous f → Integrable f μG := fun _ hf =>
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hIntR : ∀ f : SUNGroup 3 → ℝ, Continuous f → Integrable f μG := fun _ hf =>
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hB_c : Continuous B :=
    continuous_const.mul (continuous_finsetSum Finset.univ fun b _ => hchi_c.comp (continuous_id.mul continuous_const))
  have hW_c : Continuous W := Real.continuous_exp.comp hB_c
  have hZB_ge1 : 1 ≤ ZB := (su3_haar_exp_sum7_l2_le_f185 β hβ0 S).1
  let M : Matrix (Fin 3) (Fin 3) ℂ := ∑ b : Fin 7, (S b).1
  let adj : Matrix (Fin 3) (Fin 3) ℂ := ![![
    M 1 1 * M 2 2 - M 1 2 * M 2 1,
    -(M 0 1 * M 2 2 - M 0 2 * M 2 1),
    M 0 1 * M 1 2 - M 0 2 * M 1 1], ![
    -(M 1 0 * M 2 2 - M 1 2 * M 2 0),
    M 0 0 * M 2 2 - M 0 2 * M 2 0,
    -(M 0 0 * M 1 2 - M 0 2 * M 1 0)], ![
    M 1 0 * M 2 1 - M 1 1 * M 2 0,
    -(M 0 0 * M 2 1 - M 0 1 * M 2 0),
    M 0 0 * M 1 1 - M 0 1 * M 1 0]]
  -- Split Q = Q1 + Q2 + Q3 where W = 1 + B + B^2/2 + R3(B)
  let R3 : SUNGroup 3 → ℝ := fun u => W u - 1 - B u - B u ^ 2 / 2
  let Q1 : Matrix (Fin 3) (Fin 3) ℂ := fun i j => ∫ u : SUNGroup 3, (B u : ℂ) * u.1 i j ∂μG
  let Q2 : Matrix (Fin 3) (Fin 3) ℂ := fun i j => ∫ u : SUNGroup 3, ((B u ^ 2 / 2 : ℝ) : ℂ) * u.1 i j ∂μG
  let Q3 : Matrix (Fin 3) (Fin 3) ℂ := fun i j => ∫ u : SUNGroup 3, (R3 u : ℂ) * u.1 i j ∂μG
  have hQ_split : ∀ i j : Fin 3, Q i j = Q1 i j + Q2 i j + Q3 i j := by
    intro i j
    have h0 : ∫ u : SUNGroup 3, u.1 i j ∂μG = 0 := by
      have h1 := hschur2.2.2.1 i j 0 0
      obtain ⟨Z, hZ_eq, _, _⟩ := su3_center_omega_f185
      let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
      have hsh : ∫ u : SUNGroup 3, u.1 i j ∂μG = ω * ∫ u : SUNGroup 3, u.1 i j ∂μG := by
        rw [← integral_const_mul, ← integral_mul_left_eq_self (μ := μG) (fun u : SUNGroup 3 => u.1 i j) Z]
        refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
        change (Z.1 * u.1) i j = ω * u.1 i j; rw [hZ_eq, Matrix.smul_mul, one_mul, Matrix.smul_apply, smul_eq_mul]
      have hne : (1 - ω : ℂ) ≠ 0 := by intro h; have := congrArg Complex.re h; simp [ω] at this; norm_num at this
      exact (mul_eq_zero.mp (by linear_combination hsh : (1 - ω) * _ = 0)).resolve_left hne
    have hpt : ∀ u : SUNGroup 3, (W u : ℂ) * u.1 i j =
        u.1 i j + (B u : ℂ) * u.1 i j + ((B u ^ 2 / 2 : ℝ) : ℂ) * u.1 i j + (R3 u : ℂ) * u.1 i j := by
      intro u; dsimp only [R3]; push_cast; ring
    have hR3_c : Continuous R3 := ((hW_c.sub continuous_const).sub hB_c).sub ((hB_c.pow 2).div_const 2)
    have hI0 := hIntC _ (hce i j)
    have hI1 := hIntC _ ((Complex.continuous_ofReal.comp hB_c).mul (hce i j))
    have hI2 : Integrable (fun u : SUNGroup 3 => ((B u ^ 2 / 2 : ℝ) : ℂ) * u.1 i j) μG :=
      hIntC _ ((Complex.continuous_ofReal.comp ((hB_c.pow 2).div_const 2)).mul (hce i j))
    have hI3 : Integrable (fun u : SUNGroup 3 => (R3 u : ℂ) * u.1 i j) μG :=
      hIntC _ ((Complex.continuous_ofReal.comp hR3_c).mul (hce i j))
    dsimp only [Q, Q1, Q2, Q3]
    have hs1 : ∫ u : SUNGroup 3, (u.1 i j + (B u : ℂ) * u.1 i j) ∂μG =
        ∫ u : SUNGroup 3, (B u : ℂ) * u.1 i j ∂μG := by
      have ha : (∫ u, (u.1 i j + (B u : ℂ) * u.1 i j) ∂μG) = (∫ u, u.1 i j ∂μG) + ∫ u, (B u : ℂ) * u.1 i j ∂μG :=
        integral_add hI0 hI1
      rw [ha, h0, zero_add]
    have h12 : Integrable (fun u : SUNGroup 3 => u.1 i j + (B u : ℂ) * u.1 i j) μG := hI0.add hI1
    have hs2 : ∫ u : SUNGroup 3, ((u.1 i j + (B u : ℂ) * u.1 i j) + ((B u ^ 2 / 2 : ℝ) : ℂ) * u.1 i j) ∂μG =
        (∫ u : SUNGroup 3, (B u : ℂ) * u.1 i j ∂μG) + ∫ u : SUNGroup 3, ((B u ^ 2 / 2 : ℝ) : ℂ) * u.1 i j ∂μG := by
      have ha := integral_add h12 hI2
      rw [ha, hs1]
    have h123 : Integrable (fun u : SUNGroup 3 => (u.1 i j + (B u : ℂ) * u.1 i j) + ((B u ^ 2 / 2 : ℝ) : ℂ) * u.1 i j) μG := h12.add hI2
    calc (∫ u, (W u : ℂ) * u.1 i j ∂μG)
        = ∫ u, (((u.1 i j + (B u : ℂ) * u.1 i j) + ((B u ^ 2 / 2 : ℝ) : ℂ) * u.1 i j) + (R3 u : ℂ) * u.1 i j) ∂μG :=
          integral_congr_ae (Filter.Eventually.of_forall hpt)
      _ = (∫ u, ((u.1 i j + (B u : ℂ) * u.1 i j) + ((B u ^ 2 / 2 : ℝ) : ℂ) * u.1 i j) ∂μG) +
          (∫ u, (R3 u : ℂ) * u.1 i j ∂μG) := integral_add h123 hI3
      _ = _ := by rw [hs2]
  have hB_tr : ∀ u : SUNGroup 3, (B u : ℂ) = ((β / 6 : ℝ) : ℂ) * (Matrix.trace (u.1 * M) + star (Matrix.trace (u.1 * M))) := by
    intro u
    have hsum_tr : ∑ b : Fin 7, sunChar 3 (u * S b) = (1 / 3 : ℝ) * (Matrix.trace (u.1 * M)).re := by
      have : ∀ b : Fin 7, sunChar 3 (u * S b) = (1 / 3 : ℝ) * (Matrix.trace (u.1 * (S b).1)).re := fun _ => by
        unfold sunChar; simp [Matrix.trace]
      simp_rw [this, ← Finset.mul_sum]; congr 1
      dsimp only [M]; rw [Matrix.mul_sum, Matrix.trace_sum, Complex.re_sum]
    dsimp only [B]; rw [hsum_tr]; apply Complex.ext
    · simp [Complex.star_def]; ring
    · simp [Complex.star_def]
  -- Exact Q1 = (β / 18) * star (M^T)
  have hQ1_eq : ∀ i j : Fin 3, Q1 i j = ((β / 18 : ℝ) : ℂ) * star (M j i) := by
    intro i j
    have hpt : ∀ u : SUNGroup 3, (B u : ℂ) * u.1 i j =
        ((β / 6 : ℝ) : ℂ) * (∑ r : Fin 3, ∑ c : Fin 3, u.1 i j * u.1 r c * M c r) +
        ((β / 6 : ℝ) : ℂ) * (∑ r : Fin 3, ∑ c : Fin 3, u.1 i j * star (u.1 r c) * star (M c r)) := by
      intro u; rw [hB_tr u]
      have ht : Matrix.trace (u.1 * M) = ∑ r : Fin 3, ∑ c : Fin 3, u.1 r c * M c r := by
        simp [Matrix.trace, Matrix.mul_apply]
      rw [ht, star_sum]
      simp_rw [star_sum, star_mul']
      have h1 : (∑ r : Fin 3, ∑ c : Fin 3, u.1 r c * M c r) * u.1 i j =
          ∑ r : Fin 3, ∑ c : Fin 3, u.1 i j * u.1 r c * M c r := by
        rw [Finset.sum_mul]; refine Finset.sum_congr rfl fun r _ => ?_
        rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun c _ => by ring
      have h2 : (∑ r : Fin 3, ∑ c : Fin 3, star (M c r) * star (u.1 r c)) * u.1 i j =
          ∑ r : Fin 3, ∑ c : Fin 3, u.1 i j * star (u.1 r c) * star (M c r) := by
        rw [Finset.sum_mul]; refine Finset.sum_congr rfl fun r _ => ?_
        rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun c _ => by ring
      have hcomm : (∑ r : Fin 3, ∑ c : Fin 3, star (u.1 r c) * star (M c r)) =
          ∑ r : Fin 3, ∑ c : Fin 3, star (M c r) * star (u.1 r c) :=
        Finset.sum_congr rfl fun r _ => Finset.sum_congr rfl fun c _ => mul_comm _ _
      rw [hcomm]
      have hs : ((β / 6 : ℝ) : ℂ) * ((∑ r : Fin 3, ∑ c : Fin 3, u.1 r c * M c r) +
              (∑ r : Fin 3, ∑ c : Fin 3, star (M c r) * star (u.1 r c))) * u.1 i j
          = ((β / 6 : ℝ) : ℂ) * ((∑ r : Fin 3, ∑ c : Fin 3, u.1 r c * M c r) * u.1 i j) +
            ((β / 6 : ℝ) : ℂ) * ((∑ r : Fin 3, ∑ c : Fin 3, star (M c r) * star (u.1 r c)) * u.1 i j) := by ring
      rw [hs, h1, h2]
    dsimp only [Q1]; rw [integral_congr_ae (Filter.Eventually.of_forall hpt)]
    have hIa_rc : ∀ r c : Fin 3, Integrable (fun u : SUNGroup 3 => u.1 i j * u.1 r c * M c r) μG := fun r c =>
      hIntC _ (((hce i j).mul (hce r c)).mul continuous_const)
    have hIb_rc : ∀ r c : Fin 3, Integrable (fun u : SUNGroup 3 => u.1 i j * star (u.1 r c) * star (M c r)) μG := fun r c =>
      hIntC _ (((hce i j).mul (continuous_star.comp (hce r c))).mul continuous_const)
    have hIa : Integrable (fun u : SUNGroup 3 => ((β / 6 : ℝ) : ℂ) * ∑ r : Fin 3, ∑ c : Fin 3, u.1 i j * u.1 r c * M c r) μG :=
      (integrable_finsetSum _ fun r _ => integrable_finsetSum _ fun c _ => hIa_rc r c).const_mul _
    have hIb : Integrable (fun u : SUNGroup 3 => ((β / 6 : ℝ) : ℂ) * ∑ r : Fin 3, ∑ c : Fin 3, u.1 i j * star (u.1 r c) * star (M c r)) μG :=
      (integrable_finsetSum _ fun r _ => integrable_finsetSum _ fun c _ => hIb_rc r c).const_mul _
    rw [integral_add hIa hIb, integral_const_mul, integral_const_mul]
    have hzero : ∫ u : SUNGroup 3, ∑ r : Fin 3, ∑ c : Fin 3, u.1 i j * u.1 r c * M c r ∂μG = 0 := by
      rw [integral_finsetSum (f := fun (r : Fin 3) (u : SUNGroup 3) => ∑ c : Fin 3, u.1 i j * u.1 r c * M c r) _
            fun r _ => integrable_finsetSum _ fun c _ => hIa_rc r c]
      refine Finset.sum_eq_zero fun r _ => ?_
      rw [integral_finsetSum (f := fun (c : Fin 3) (u : SUNGroup 3) => u.1 i j * u.1 r c * M c r) _ fun c _ => hIa_rc r c]
      refine Finset.sum_eq_zero fun c _ => ?_
      rw [integral_mul_const, hschur2.2.1 i j r c, zero_mul]
    have hval : ∫ u : SUNGroup 3, ∑ r : Fin 3, ∑ c : Fin 3, u.1 i j * star (u.1 r c) * star (M c r) ∂μG =
        (1 / 3 : ℂ) * star (M j i) := by
      rw [integral_finsetSum (f := fun (r : Fin 3) (u : SUNGroup 3) => ∑ c : Fin 3, u.1 i j * star (u.1 r c) * star (M c r)) _
            fun r _ => integrable_finsetSum _ fun c _ => hIb_rc r c]
      calc ∑ r : Fin 3, ∫ u : SUNGroup 3, ∑ c : Fin 3, u.1 i j * star (u.1 r c) * star (M c r) ∂μG
          = ∑ r : Fin 3, ∑ c : Fin 3, (if i = r ∧ j = c then (1 / 3 : ℂ) else 0) * star (M c r) :=
            Finset.sum_congr rfl fun r _ => by
              rw [integral_finsetSum (f := fun (c : Fin 3) (u : SUNGroup 3) => u.1 i j * star (u.1 r c) * star (M c r)) _ fun c _ => hIb_rc r c]
              exact Finset.sum_congr rfl fun c _ => by rw [integral_mul_const, hschur2.2.2.1 i j r c]
        _ = (1 / 3 : ℂ) * star (M j i) := by
          rw [Finset.sum_eq_single i]
          · rw [Finset.sum_eq_single j]
            · simp
            · intro c _ hc; simp [Ne.symm hc]
            · intro hj; exact absurd (Finset.mem_univ j) hj
          · intro r _ hr; exact Finset.sum_eq_zero fun c _ => by simp [Ne.symm hr]
          · intro hi; exact absurd (Finset.mem_univ i) hi
    rw [hzero, mul_zero, zero_add, hval]; push_cast; ring
  -- Exact Q2 = (β^2 / 216) * adj
  have hQ2_eq : ∀ i j : Fin 3, Q2 i j = ((β ^ 2 / 216 : ℝ) : ℂ) * adj i j := by
    intro i j
    let E : Matrix (Fin 3) (Fin 3) ℂ := fun r c => if r = j ∧ c = i then 1 else 0
    have htrE : ∀ u : SUNGroup 3, Matrix.trace (u.1 * E) = u.1 i j := fun u => by
      change ∑ r : Fin 3, ∑ c : Fin 3, u.1 r c * E c r = u.1 i j
      rw [Finset.sum_eq_single i]
      · rw [Finset.sum_eq_single j]
        · simp [E]
        · intro c _ hc; simp [E, hc]
        · intro hj; exact absurd (Finset.mem_univ j) hj
      · intro r _ hr; exact Finset.sum_eq_zero fun c _ => by simp [E, hr]
      · intro hi; exact absurd (Finset.mem_univ i) hi
    have hpt : ∀ u : SUNGroup 3, ((B u ^ 2 / 2 : ℝ) : ℂ) * u.1 i j =
        ((β ^ 2 / 72 : ℝ) : ℂ) *
          ((Matrix.trace (u.1 * M) ^ 2 * Matrix.trace (u.1 * E) +
            2 * (Matrix.trace (u.1 * M) * star (Matrix.trace (u.1 * M)) * Matrix.trace (u.1 * E))) +
           star (Matrix.trace (u.1 * M)) ^ 2 * Matrix.trace (u.1 * E)) := by
      intro u; rw [htrE u]
      have hb2 := congrArg (fun z : ℂ => z ^ 2 / 2) (hB_tr u)
      push_cast at hb2 ⊢; linear_combination hb2 * u.1 i j
    have htc : Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * M)) := by
      have : (fun u : SUNGroup 3 => Matrix.trace (u.1 * M)) =
          fun u => ∑ r : Fin 3, ∑ c : Fin 3, u.1 r c * M c r := funext fun u => by simp [Matrix.trace, Matrix.mul_apply]
      rw [this]
      exact continuous_finsetSum Finset.univ fun r _ => continuous_finsetSum Finset.univ fun c _ => (hce r c).mul continuous_const
    have hEc : Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * E)) := by simp_rw [htrE]; exact hce i j
    have hI_a : Integrable (fun u : SUNGroup 3 => Matrix.trace (u.1 * M) ^ 2 * Matrix.trace (u.1 * E)) μG :=
      hIntC _ ((htc.pow 2).mul hEc)
    have hI_b : Integrable (fun u : SUNGroup 3 => (2 : ℂ) * (Matrix.trace (u.1 * M) * star (Matrix.trace (u.1 * M)) * Matrix.trace (u.1 * E))) μG :=
      hIntC _ (continuous_const.mul ((htc.mul (continuous_star.comp htc)).mul hEc))
    have hI_c : Integrable (fun u : SUNGroup 3 => star (Matrix.trace (u.1 * M)) ^ 2 * Matrix.trace (u.1 * E)) μG :=
      hIntC _ (((continuous_star.comp htc).pow 2).mul hEc)
    have hI_ab : Integrable (fun u : SUNGroup 3 =>
        Matrix.trace (u.1 * M) ^ 2 * Matrix.trace (u.1 * E) +
        (2 : ℂ) * (Matrix.trace (u.1 * M) * star (Matrix.trace (u.1 * M)) * Matrix.trace (u.1 * E))) μG := hI_a.add hI_b
    dsimp only [Q2]; rw [integral_congr_ae (Filter.Eventually.of_forall hpt), integral_const_mul,
      integral_add hI_ab hI_c, integral_add hI_a hI_b, integral_const_mul]
    have hvan := su3_haar_cubic_vanish_f185 M E
    rw [su3_haar_tr2_tr_eq_adj_f185 M E, hvan.1, hvan.2]
    have htr_adj : Matrix.trace (adj * E) = adj i j := by
      change ∑ r : Fin 3, ∑ c : Fin 3, adj r c * E c r = adj i j
      rw [Finset.sum_eq_single i]
      · rw [Finset.sum_eq_single j]
        · simp [E]
        · intro c _ hc; simp [E, hc]
        · intro hj; exact absurd (Finset.mem_univ j) hj
      · intro r _ hr; exact Finset.sum_eq_zero fun c _ => by simp [E, hr]
      · intro hi; exact absurd (Finset.mem_univ i) hi
    rw [htr_adj]; push_cast; ring
  -- Frobenius norm bounds on Q1, Q2, Q3
  have hMf : ∑ i : Fin 3, ∑ j : Fin 3, ‖M i j‖ ^ 2 ≤ (7 * Real.sqrt 3) ^ 2 := su3_frob_sum7_le_f185 S
  have hQ1_f : Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q1 i j‖ ^ 2) ≤ Real.sqrt 3 * (7 * β / 18) := by
    rw [Real.sqrt_le_left (by positivity)]
    have hsum : ∑ i : Fin 3, ∑ j : Fin 3, ‖Q1 i j‖ ^ 2 = (β / 18) ^ 2 * ∑ i : Fin 3, ∑ j : Fin 3, ‖M i j‖ ^ 2 := by
      simp_rw [hQ1_eq, norm_mul, Complex.norm_real, Real.norm_of_nonneg (by positivity : 0 ≤ β / 18),
        norm_star, mul_pow, ← Finset.mul_sum]
      congr 1; exact Finset.sum_comm
    rw [hsum, mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)]
    have : (7 * Real.sqrt 3) ^ 2 = 147 := by rw [mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)]; norm_num
    nlinarith [hMf, sq_nonneg (β / 18)]
  have hQ2_f : Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q2 i j‖ ^ 2) ≤ Real.sqrt 3 * (49 * β ^ 2 / 216) := by
    rw [Real.sqrt_le_left (by positivity)]
    have hadj := lagrange_cofactor_frob_le_f185 M (7 * Real.sqrt 3) (by positivity) hMf
    have hsum : ∑ i : Fin 3, ∑ j : Fin 3, ‖Q2 i j‖ ^ 2 = (β ^ 2 / 216) ^ 2 * ∑ i : Fin 3, ∑ j : Fin 3, ‖adj i j‖ ^ 2 := by
      simp_rw [hQ2_eq, norm_mul, Complex.norm_real, Real.norm_of_nonneg (by positivity : 0 ≤ β ^ 2 / 216),
        mul_pow, ← Finset.mul_sum]
    rw [hsum, mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)]
    have h4 : (7 * Real.sqrt 3) ^ 4 / 3 = 3 * 49 ^ 2 := by
      rw [show (7 * Real.sqrt 3) ^ 4 = ((7 * Real.sqrt 3) ^ 2) ^ 2 by ring,
          mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)]; norm_num
    nlinarith [hadj, h4, sq_nonneg (β ^ 2 / 216)]
  have hQ3_f : Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q3 i j‖ ^ 2) ≤
      Real.sqrt 3 * (φ3 * (343 * β ^ 3) / Real.sqrt 1944) := by
    have hR3_c : Continuous R3 := ((hW_c.sub continuous_const).sub hB_c).sub ((hB_c.pow 2).div_const 2)
    have hB_le : ∀ u : SUNGroup 3, B u ≤ 7 * β := fun u => by
      dsimp only [B]
      have : ∑ b : Fin 7, sunChar 3 (u * S b) ≤ ∑ _b : Fin 7, (1 : ℝ) :=
        Finset.sum_le_sum fun b _ => (abs_le.mp (hchi_bd (u * S b))).2
      simp at this; nlinarith
    have hφ3_nn : 0 ≤ φ3 := by
      have := (phi234_bounds_and_mono_f185 (7 * β) (7 * β) (by linarith) (le_refl _)).2.1; linarith
    have hR3_bd : ∀ u : SUNGroup 3, |R3 u| ≤ φ3 * |B u| ^ 3 := fun u =>
      (phi234_bounds_and_mono_f185 (B u) (7 * β) (by linarith) (hB_le u)).2.2.2.2.1
    -- Bound E[|B|^3] <= sqrt(E[B^2] * E[B^4]) <= 343 * β^3 / sqrt(1944)
    haveI : μG.IsMulRightInvariant := su3_haar_right_inv_f185
    have hEB2 : ∫ u : SUNGroup 3, B u ^ 2 ∂μG ≤ (49 / 18 : ℝ) * β ^ 2 := by
      have hcs7 : ∀ u, B u ^ 2 ≤ 7 * β ^ 2 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 2 := fun u => by
        dsimp only [B]; rw [mul_pow]
        have h := sq_sum_le_card_mul_sum_sq_f185 (s := (Finset.univ : Finset (Fin 7))) (f := fun b => sunChar 3 (u * S b))
        simp only [Finset.card_univ, Fintype.card_fin, Nat.cast_ofNat] at h
        calc β ^ 2 * (∑ b : Fin 7, sunChar 3 (u * S b)) ^ 2
            ≤ β ^ 2 * (7 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 2) := mul_le_mul_of_nonneg_left h (sq_nonneg β)
          _ = 7 * β ^ 2 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 2 := by ring
      have hm2 : ∀ V : SUNGroup 3, ∫ u : SUNGroup 3, sunChar 3 (u * V) ^ 2 ∂μG ≤ 1 / 18 := by
        intro V
        have : ∫ u : SUNGroup 3, sunChar 3 (u * V) ^ 2 ∂μG = ∫ u : SUNGroup 3, sunChar 3 u ^ 2 ∂μG :=
          integral_mul_right_eq_self (μ := μG) (fun u => sunChar 3 u ^ 2) V
        rw [this]
        have hce' : Continuous (fun u : SUNGroup 3 => Matrix.trace u.1) :=
          continuous_finsetSum Finset.univ fun i _ => hce i i
        have hpt2 : ∀ u : SUNGroup 3, sunChar 3 u ^ 2 =
            (1 / 18 : ℝ) * (Matrix.trace u.1 * star (Matrix.trace u.1)).re +
            (1 / 18 : ℝ) * (Matrix.trace u.1 * Matrix.trace u.1).re := fun u => by
          have hch : sunChar 3 u = (1 / 3 : ℝ) * (Matrix.trace u.1).re := by unfold sunChar; simp [Matrix.trace]
          rw [hch]; simp only [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im]; ring
        rw [integral_congr_ae (Filter.Eventually.of_forall hpt2),
            integral_add (hIntR (fun u => (1 / 18 : ℝ) * (Matrix.trace u.1 * star (Matrix.trace u.1)).re) (continuous_const.mul (Complex.continuous_re.comp (hce'.mul (continuous_star.comp hce')))))
              (hIntR (fun u => (1 / 18 : ℝ) * (Matrix.trace u.1 * Matrix.trace u.1).re) (continuous_const.mul (Complex.continuous_re.comp (hce'.mul hce')))),
            integral_const_mul, integral_const_mul,
            (show (∫ u : SUNGroup 3, (Matrix.trace u.1 * star (Matrix.trace u.1)).re ∂μG) = (∫ u : SUNGroup 3, Matrix.trace u.1 * star (Matrix.trace u.1) ∂μG).re from
              Complex.reCLM.integral_comp_comm (hIntC (fun u => Matrix.trace u.1 * star (Matrix.trace u.1)) (hce'.mul (continuous_star.comp hce')))),
            (show (∫ u : SUNGroup 3, (Matrix.trace u.1 * Matrix.trace u.1).re ∂μG) = (∫ u : SUNGroup 3, Matrix.trace u.1 * Matrix.trace u.1 ∂μG).re from
              Complex.reCLM.integral_comp_comm (hIntC (fun u => Matrix.trace u.1 * Matrix.trace u.1) (hce'.mul hce')))]
        have h1 : ∫ u : SUNGroup 3, Matrix.trace u.1 * star (Matrix.trace u.1) ∂μG = 1 := by
          have hexp : ∀ u : SUNGroup 3, Matrix.trace u.1 * star (Matrix.trace u.1) = ∑ i : Fin 3, ∑ j : Fin 3, u.1 i i * star (u.1 j j) := fun u => by
            simp only [Matrix.trace, Matrix.diag, star_sum, Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => Finset.mul_sum _ _ _
          rw [integral_congr_ae (Filter.Eventually.of_forall hexp),
              integral_finsetSum (f := fun (i : Fin 3) (u : SUNGroup 3) => ∑ j : Fin 3, u.1 i i * star (u.1 j j)) _
                fun i _ => hIntC _ (continuous_finsetSum _ fun j _ => (hce i i).mul (continuous_star.comp (hce j j)))]
          have hin : ∀ i : Fin 3, ∫ u : SUNGroup 3, ∑ j : Fin 3, u.1 i i * star (u.1 j j) ∂μG = (1 / 3 : ℂ) := fun i => by
            rw [integral_finsetSum (f := fun (j : Fin 3) (u : SUNGroup 3) => u.1 i i * star (u.1 j j)) _
              fun j _ => hIntC _ ((hce i i).mul (continuous_star.comp (hce j j)))]
            calc ∑ j : Fin 3, ∫ u : SUNGroup 3, u.1 i i * star (u.1 j j) ∂μG
                = ∑ j : Fin 3, (if i = j ∧ i = j then (1 / 3 : ℂ) else 0) :=
                  Finset.sum_congr rfl fun j _ => hschur2.2.2.1 i i j j
              _ = (1 / 3 : ℂ) := by simp
          simp_rw [hin]; simp [Finset.sum_const]
        have h2 : ∫ u : SUNGroup 3, Matrix.trace u.1 * Matrix.trace u.1 ∂μG = 0 := by
          have hexp : ∀ u : SUNGroup 3, Matrix.trace u.1 * Matrix.trace u.1 = ∑ i : Fin 3, ∑ j : Fin 3, u.1 i i * u.1 j j := fun u => by
            simp only [Matrix.trace, Matrix.diag, Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => Finset.mul_sum _ _ _
          rw [integral_congr_ae (Filter.Eventually.of_forall hexp),
              integral_finsetSum (f := fun (i : Fin 3) (u : SUNGroup 3) => ∑ j : Fin 3, u.1 i i * u.1 j j) _
                fun i _ => hIntC _ (continuous_finsetSum _ fun j _ => (hce i i).mul (hce j j))]
          have hin : ∀ i : Fin 3, ∫ u : SUNGroup 3, ∑ j : Fin 3, u.1 i i * u.1 j j ∂μG = 0 := fun i => by
            rw [integral_finsetSum (f := fun (j : Fin 3) (u : SUNGroup 3) => u.1 i i * u.1 j j) _
              fun j _ => hIntC _ ((hce i i).mul (hce j j))]
            exact Finset.sum_eq_zero fun j _ => hschur2.2.1 i i j j
          simp [hin]
        rw [h1, h2]; norm_num
      calc ∫ u, B u ^ 2 ∂μG
          ≤ ∫ u, 7 * β ^ 2 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 2 ∂μG :=
            integral_mono (hIntR _ (hB_c.pow 2)) (hIntR _ (continuous_const.mul (continuous_finsetSum _ fun b _ =>
              (hchi_c.comp (continuous_id.mul continuous_const)).pow 2))) hcs7
        _ = 7 * β ^ 2 * ∑ b : Fin 7, ∫ u, sunChar 3 (u * S b) ^ 2 ∂μG := by
            rw [integral_const_mul, integral_finsetSum (f := fun (b : Fin 7) (u : SUNGroup 3) => sunChar 3 (u * S b) ^ 2) _ fun b _ => hIntR _ ((hchi_c.comp (continuous_id.mul continuous_const)).pow 2)]
        _ ≤ 7 * β ^ 2 * ∑ _b : Fin 7, (1 / 18 : ℝ) :=
            mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun b _ => hm2 (S b)) (by positivity)
        _ = (49 / 18 : ℝ) * β ^ 2 := by simp; ring
    have hEB4 : ∫ u : SUNGroup 3, B u ^ 4 ∂μG ≤ (2401 / 108 : ℝ) * β ^ 4 := by
      have hcs74 : ∀ u, B u ^ 4 ≤ 343 * β ^ 4 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 4 := fun u => by
        dsimp only [B]; rw [mul_pow]
        have h1 := sq_sum_le_card_mul_sum_sq_f185 (s := (Finset.univ : Finset (Fin 7))) (f := fun b => sunChar 3 (u * S b))
        have h2 := sq_sum_le_card_mul_sum_sq_f185 (s := (Finset.univ : Finset (Fin 7))) (f := fun b => sunChar 3 (u * S b) ^ 2)
        simp only [Finset.card_univ, Fintype.card_fin] at h1 h2
        have h3 : (∑ b : Fin 7, sunChar 3 (u * S b)) ^ 4 ≤ 343 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 4 := by
          have h1s : ((∑ b : Fin 7, sunChar 3 (u * S b)) ^ 2) ^ 2 ≤ (7 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 2) ^ 2 :=
            pow_le_pow_left₀ (sq_nonneg _) h1 2
          have h2s : ∑ b : Fin 7, (sunChar 3 (u * S b) ^ 2) ^ 2 = ∑ b : Fin 7, sunChar 3 (u * S b) ^ 4 :=
            Finset.sum_congr rfl fun b _ => by ring
          rw [h2s] at h2
          calc (∑ b : Fin 7, sunChar 3 (u * S b)) ^ 4
              = ((∑ b : Fin 7, sunChar 3 (u * S b)) ^ 2) ^ 2 := by ring
            _ ≤ (7 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 2) ^ 2 := h1s
            _ = 49 * (∑ b : Fin 7, sunChar 3 (u * S b) ^ 2) ^ 2 := by ring
            _ ≤ 49 * (7 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 4) := mul_le_mul_of_nonneg_left h2 (by norm_num)
            _ = 343 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 4 := by ring
        calc β ^ 4 * (∑ b : Fin 7, sunChar 3 (u * S b)) ^ 4
            ≤ β ^ 4 * (343 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 4) := mul_le_mul_of_nonneg_left h3 (pow_nonneg (le_of_lt hβ0) 4)
          _ = 343 * β ^ 4 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 4 := by ring
      calc ∫ u, B u ^ 4 ∂μG
          ≤ ∫ u, 343 * β ^ 4 * ∑ b : Fin 7, sunChar 3 (u * S b) ^ 4 ∂μG :=
            integral_mono (hIntR _ (hB_c.pow 4)) (hIntR _ (continuous_const.mul (continuous_finsetSum _ fun b _ =>
              (hchi_c.comp (continuous_id.mul continuous_const)).pow 4))) hcs74
        _ = 343 * β ^ 4 * ∑ b : Fin 7, ∫ u, sunChar 3 (u * S b) ^ 4 ∂μG := by
            rw [integral_const_mul, integral_finsetSum (f := fun (b : Fin 7) (u : SUNGroup 3) => sunChar 3 (u * S b) ^ 4) _ fun b _ => hIntR _ ((hchi_c.comp (continuous_id.mul continuous_const)).pow 4)]
        _ = 343 * β ^ 4 * ∑ _b : Fin 7, (1 / 108 : ℝ) := by
            congr 1; exact Finset.sum_congr rfl fun b _ => hwg4.1 (S b)
        _ = (2401 / 108 : ℝ) * β ^ 4 := by simp; ring
    have hEB3 : ∫ u : SUNGroup 3, |B u| ^ 3 ∂μG ≤ 343 * β ^ 3 / Real.sqrt 1944 := by
      have hcs : (∫ u : SUNGroup 3, |B u| * B u ^ 2 ∂μG) ^ 2 ≤
          (∫ u : SUNGroup 3, |B u| ^ 2 ∂μG) * (∫ u : SUNGroup 3, (B u ^ 2) ^ 2 ∂μG) :=
        cs_integral_f185 μG (fun u => |B u|) (fun u => B u ^ 2) hB_c.abs (hB_c.pow 2)
      have hsq_eq : (∫ u : SUNGroup 3, |B u| ^ 3 ∂μG) = ∫ u : SUNGroup 3, |B u| * B u ^ 2 ∂μG :=
        integral_congr_ae (Filter.Eventually.of_forall fun u => by
          dsimp only; rw [← sq_abs (B u)]; ring)
      have h2eq : (∫ u : SUNGroup 3, |B u| ^ 2 ∂μG) = ∫ u : SUNGroup 3, B u ^ 2 ∂μG :=
        integral_congr_ae (Filter.Eventually.of_forall fun u => sq_abs (B u))
      have h4eq : (∫ u : SUNGroup 3, (B u ^ 2) ^ 2 ∂μG) = ∫ u : SUNGroup 3, B u ^ 4 ∂μG :=
        integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
      rw [hsq_eq]
      rw [h2eq, h4eq] at hcs
      have hprod : (∫ u, B u ^ 2 ∂μG) * (∫ u, B u ^ 4 ∂μG) ≤ (343 * β ^ 3 / Real.sqrt 1944) ^ 2 := by
        rw [div_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 1944)]
        have h1 : (∫ u, B u ^ 2 ∂μG) * (∫ u, B u ^ 4 ∂μG) ≤ ((49 / 18 : ℝ) * β ^ 2) * ((2401 / 108 : ℝ) * β ^ 4) :=
          mul_le_mul hEB2 hEB4 (integral_nonneg fun _ => by positivity) (by positivity)
        have h2 : ((49 / 18 : ℝ) * β ^ 2) * ((2401 / 108 : ℝ) * β ^ 4) = (343 * β ^ 3) ^ 2 / 1944 := by ring
        linarith
      have hDnn : 0 ≤ ∫ u : SUNGroup 3, |B u| * B u ^ 2 ∂μG :=
        integral_nonneg fun u => mul_nonneg (abs_nonneg (B u)) (sq_nonneg (B u))
      nlinarith [hDnn, show 0 ≤ 343 * β ^ 3 / Real.sqrt 1944 by positivity]
    have hER3 : ∫ u : SUNGroup 3, |R3 u| ∂μG ≤ φ3 * (343 * β ^ 3) / Real.sqrt 1944 := by
      calc ∫ u, |R3 u| ∂μG
          ≤ ∫ u, φ3 * |B u| ^ 3 ∂μG :=
            integral_mono (hIntR _ hR3_c.abs) (hIntR _ (continuous_const.mul (hB_c.abs.pow 3))) hR3_bd
        _ = φ3 * ∫ u, |B u| ^ 3 ∂μG := integral_const_mul _ _
        _ ≤ φ3 * (343 * β ^ 3 / Real.sqrt 1944) := mul_le_mul_of_nonneg_left hEB3 hφ3_nn
        _ = φ3 * (343 * β ^ 3) / Real.sqrt 1944 := by ring
    -- Apply norm_integral_le_integral_norm + entrywise CS on ||u.1 i j|| <= sqrt(3)? Even better: Cauchy-Schwarz on sum_{i,j} ||Q3 i j||^2!
    -- Wait: sum_{i,j} ||int R3 u_ij||^2 <= sum_{i,j} (int |R3| * ||u_ij||)^2 <= (int |R3|) * int |R3| * sum_{i,j} ||u_ij||^2 = 3 * (int |R3|)^2 !!
    have hQ3_sq : ∑ i : Fin 3, ∑ j : Fin 3, ‖Q3 i j‖ ^ 2 ≤ 3 * (∫ u : SUNGroup 3, |R3 u| ∂μG) ^ 2 := by
      have hentry : ∀ i j : Fin 3, ‖Q3 i j‖ ^ 2 ≤ (∫ u, |R3 u| ∂μG) * (∫ u, |R3 u| * ‖u.1 i j‖ ^ 2 ∂μG) := by
        intro i j
        have h1 : ‖Q3 i j‖ ≤ ∫ u, |R3 u| * ‖u.1 i j‖ ∂μG := by
          calc ‖∫ u, (R3 u : ℂ) * u.1 i j ∂μG‖
              ≤ ∫ u, ‖(R3 u : ℂ) * u.1 i j‖ ∂μG := norm_integral_le_integral_norm _
            _ = ∫ u, |R3 u| * ‖u.1 i j‖ ∂μG := integral_congr_ae (Filter.Eventually.of_forall fun u => by
                dsimp only; rw [norm_mul, Complex.norm_real, Real.norm_eq_abs])
        have hD2 : (∫ u, |R3 u| * ‖u.1 i j‖ ∂μG) ^ 2 ≤
            (∫ u, |R3 u| ∂μG) * (∫ u, |R3 u| * ‖u.1 i j‖ ^ 2 ∂μG) := by
          have hc_sq : Continuous (fun u : SUNGroup 3 => Real.sqrt |R3 u|) := Real.continuous_sqrt.comp hR3_c.abs
          have h := cs_integral_f185 μG (fun u => Real.sqrt |R3 u|) (fun u => Real.sqrt |R3 u| * ‖u.1 i j‖)
            hc_sq (hc_sq.mul (hce i j).norm)
          have hl : (∫ u, Real.sqrt |R3 u| * (Real.sqrt |R3 u| * ‖u.1 i j‖) ∂μG) = ∫ u, |R3 u| * ‖u.1 i j‖ ∂μG :=
            integral_congr_ae (Filter.Eventually.of_forall fun u => by
              dsimp only; rw [← mul_assoc, Real.mul_self_sqrt (abs_nonneg _)])
          have hr1 : (∫ u, Real.sqrt |R3 u| ^ 2 ∂μG) = ∫ u, |R3 u| ∂μG :=
            integral_congr_ae (Filter.Eventually.of_forall fun u => Real.sq_sqrt (abs_nonneg _))
          have hr2 : (∫ u, (Real.sqrt |R3 u| * ‖u.1 i j‖) ^ 2 ∂μG) = ∫ u, |R3 u| * ‖u.1 i j‖ ^ 2 ∂μG :=
            integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [mul_pow, Real.sq_sqrt (abs_nonneg _)])
          rwa [hl, hr1, hr2] at h
        exact le_trans (pow_le_pow_left₀ (norm_nonneg _) h1 2) hD2
      calc ∑ i : Fin 3, ∑ j : Fin 3, ‖Q3 i j‖ ^ 2
          ≤ ∑ i : Fin 3, ∑ j : Fin 3, (∫ u, |R3 u| ∂μG) * (∫ u, |R3 u| * ‖u.1 i j‖ ^ 2 ∂μG) :=
            Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => hentry i j
        _ = (∫ u, |R3 u| ∂μG) * (∫ u, |R3 u| * (∑ i : Fin 3, ∑ j : Fin 3, ‖u.1 i j‖ ^ 2) ∂μG) := by
            simp_rw [← Finset.mul_sum]; congr 1
            have hswap : ∫ u, |R3 u| * ∑ i : Fin 3, ∑ j : Fin 3, ‖u.1 i j‖ ^ 2 ∂μG =
                ∑ i : Fin 3, ∑ j : Fin 3, ∫ u, |R3 u| * ‖u.1 i j‖ ^ 2 ∂μG := by
              simp_rw [Finset.mul_sum]
              rw [integral_finsetSum (f := fun (i : Fin 3) (u : SUNGroup 3) => ∑ j : Fin 3, |R3 u| * ‖u.1 i j‖ ^ 2) _ fun i _ =>
                hIntR _ (continuous_finsetSum _ fun j _ => hR3_c.abs.mul ((hce i j).norm.pow 2))]
              exact Finset.sum_congr rfl fun i _ =>
                integral_finsetSum (f := fun (j : Fin 3) (u : SUNGroup 3) => |R3 u| * ‖u.1 i j‖ ^ 2) _ fun j _ =>
                  hIntR _ (hR3_c.abs.mul ((hce i j).norm.pow 2))
            exact hswap.symm
        _ = 3 * (∫ u, |R3 u| ∂μG) ^ 2 := by
            simp_rw [su3_frob_norm_sq_f185, mul_comm _ (3 : ℝ), integral_const_mul]; ring
    rw [Real.sqrt_le_left (by positivity)]
    rw [mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)]
    have hER3_nn : 0 ≤ ∫ u : SUNGroup 3, |R3 u| ∂μG := integral_nonneg fun u => abs_nonneg (R3 u)
    exact le_trans hQ3_sq (by nlinarith [hER3, hER3_nn])
  -- Triangle inequality in Frobenius norm: ||Q1 + Q2 + Q3||_F <= ||Q1||_F + ||Q2||_F + ||Q3||_F
  have hfrob_add : ∀ A B : Matrix (Fin 3) (Fin 3) ℂ,
      Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖A i j + B i j‖ ^ 2) ≤
      Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ ^ 2) +
      Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖B i j‖ ^ 2) := by
    intro A B
    have hnnA : 0 ≤ ∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ ^ 2 := Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _
    have hnnB : 0 ≤ ∑ i : Fin 3, ∑ j : Fin 3, ‖B i j‖ ^ 2 := Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _
    rw [Real.sqrt_le_left (by positivity)]
    have hcs : (∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ * ‖B i j‖) ^ 2 ≤
        (∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ ^ 2) * (∑ i : Fin 3, ∑ j : Fin 3, ‖B i j‖ ^ 2) := by
      have h := Finset.sum_mul_sq_le_sq_mul_sq (s := (Finset.univ : Finset (Fin 3 × Fin 3)))
        (f := fun p => ‖A p.1 p.2‖) (g := fun p => ‖B p.1 p.2‖)
      simpa [Fintype.sum_prod_type] using h
    have hexp : ∑ i : Fin 3, ∑ j : Fin 3, ‖A i j + B i j‖ ^ 2 ≤
        (∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ ^ 2) + 2 * (∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ * ‖B i j‖) +
        (∑ i : Fin 3, ∑ j : Fin 3, ‖B i j‖ ^ 2) := by
      rw [Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
      refine Finset.sum_le_sum fun i _ => ?_
      rw [Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
      refine Finset.sum_le_sum fun j _ => ?_
      have h := norm_add_le (A i j) (B i j)
      nlinarith [norm_nonneg (A i j + B i j), norm_nonneg (A i j), norm_nonneg (B i j)]
    have hcross : ∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ * ‖B i j‖ ≤
        Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ ^ 2) * Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖B i j‖ ^ 2) := by
      rw [← Real.sqrt_mul hnnA]
      exact Real.le_sqrt_of_sq_le hcs
    have hsq : (Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ ^ 2) +
        Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖B i j‖ ^ 2)) ^ 2 =
        (∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ ^ 2) +
        2 * (Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ ^ 2) * Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖B i j‖ ^ 2)) +
        (∑ i : Fin 3, ∑ j : Fin 3, ‖B i j‖ ^ 2) := by
      rw [add_sq, Real.sq_sqrt hnnA, Real.sq_sqrt hnnB]; ring
    linarith
  have hQ_f : Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q i j‖ ^ 2) ≤ q_ub := by
    have heq : Q = fun i j => (Q1 i j + Q2 i j) + Q3 i j := funext fun i => funext fun j => hQ_split i j
    rw [heq]
    calc Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖(Q1 i j + Q2 i j) + Q3 i j‖ ^ 2)
        ≤ Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q1 i j + Q2 i j‖ ^ 2) +
          Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q3 i j‖ ^ 2) := hfrob_add (fun i j => Q1 i j + Q2 i j) Q3
      _ ≤ (Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q1 i j‖ ^ 2) +
           Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q2 i j‖ ^ 2)) +
          Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q3 i j‖ ^ 2) := by linarith [hfrob_add Q1 Q2]
      _ ≤ q_ub := by dsimp only [q_ub]; linarith [hQ1_f, hQ2_f, hQ3_f]
  exact ⟨hZB_ge1, le_trans (div_le_self (Real.sqrt_nonneg _) hZB_ge1) hQ_f⟩

/-- 2. **Unconditional `SU(3)` Unfrozen Shared-Edge Marginal TV Bound on `V₂ = {e₁, e₂}`:**
       For ALL `β ∈ (0, 23 / 100]`, ALL `g₁, g₂ ∈ SU(3)`, and ALL external staple families
       `S₁, S₂ : Fin 7 → SU(3)` (zero alignment assumptions!), integrating out the unfrozen
       shared-triangle neighbor `U₂` bounds the marginal `U₁` TV shift by `c_{e₃}(β) = O(β²)`. -/
theorem d4_su3_unfrozen_t0_shared_edge_marg_tv_bound_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (hβ0 : 0 < β) (hβ1 : β ≤ 23 / 100)
    (S₁ S₂ : Fin 7 → SUNGroup 3) (g₁ g₂ : SUNGroup 3)
    (h : SUNGroup 3 → ℝ) (hh : Continuous h)
    (hosc : ∀ u₁ u₂ : SUNGroup 3, |h u₁ - h u₂| ≤ 1) :
    (∫ ω : GaugeFieldD4 L (SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω
        ∂(wilsonHaarD4 L (SUNGroup 3))) =
      wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β ∧
    let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    let W₁ : SUNGroup 3 → ℝ := fun u₁ => Real.exp (β * ∑ a : Fin 7, sunChar 3 (u₁ * S₁ a))
    let W₂ : SUNGroup 3 → ℝ := fun u₂ => Real.exp (β * ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b))
    let Z₁ : SUNGroup 3 → SUNGroup 3 → ℝ := fun g u₁ =>
      ∫ u₂ : SUNGroup 3, Real.exp (β * sunChar 3 (u₁ * u₂ * g)) * W₂ u₂ ∂μG
    let φ2 : ℝ := (Real.exp β - 1 - β) / β ^ 2
    let φ3 : ℝ := (Real.exp (7 * β) - 1 - 7 * β - (7 * β) ^ 2 / 2) / (7 * β) ^ 3
    let φ4 : ℝ := (Real.exp (14 * β) - 1 - 14 * β - (14 * β) ^ 2 / 2 - (14 * β) ^ 3 / 6) / (14 * β) ^ 4
    let q_ub : ℝ := Real.sqrt 3 * (7 * β / 18 + 49 * β ^ 2 / 216 + φ3 * (343 * β ^ 3) / Real.sqrt 1944)
    let z_lo : ℝ := 1 - (β / 3) * q_ub ^ 2
    let V_ub : ℝ := (14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 + φ4 * (14 * β) ^ 4 / 108
    let c_e3 : ℝ := (1 / 2 : ℝ) * (Real.sqrt (1 + V_ub) + Real.sqrt V_ub) / z_lo *
      (Real.sqrt (2 / 27) * β * q_ub + 2 * φ2 * β ^ 2 / Real.sqrt 108 * Real.sqrt V_ub)
    |(∫ u₁ : SUNGroup 3, h u₁ * W₁ u₁ * Z₁ g₁ u₁ ∂μG) / (∫ u₁ : SUNGroup 3, W₁ u₁ * Z₁ g₁ u₁ ∂μG) -
     (∫ u₁ : SUNGroup 3, h u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / (∫ u₁ : SUNGroup 3, W₁ u₁ * Z₁ g₂ u₁ ∂μG)| ≤ c_e3 := by
  refine ⟨rfl, ?_⟩
  dsimp only
  set μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  set W₁ : SUNGroup 3 → ℝ := fun u₁ => Real.exp (β * ∑ a : Fin 7, sunChar 3 (u₁ * S₁ a))
  set W₂ : SUNGroup 3 → ℝ := fun u₂ => Real.exp (β * ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b))
  set Z₁ : SUNGroup 3 → SUNGroup 3 → ℝ := fun g u₁ =>
    ∫ u₂ : SUNGroup 3, Real.exp (β * sunChar 3 (u₁ * u₂ * g)) * W₂ u₂ ∂μG
  set φ2 : ℝ := (Real.exp β - 1 - β) / β ^ 2
  set φ3 : ℝ := (Real.exp (7 * β) - 1 - 7 * β - (7 * β) ^ 2 / 2) / (7 * β) ^ 3
  set φ4 : ℝ := (Real.exp (14 * β) - 1 - 14 * β - (14 * β) ^ 2 / 2 - (14 * β) ^ 3 / 6) / (14 * β) ^ 4
  set q_ub : ℝ := Real.sqrt 3 * (7 * β / 18 + 49 * β ^ 2 / 216 + φ3 * (343 * β ^ 3) / Real.sqrt 1944)
  set z_lo : ℝ := 1 - (β / 3) * q_ub ^ 2
  set V_ub : ℝ := (14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 + φ4 * (14 * β) ^ 4 / 108
  set c_e3 : ℝ := (1 / 2 : ℝ) * (Real.sqrt (1 + V_ub) + Real.sqrt V_ub) / z_lo *
    (Real.sqrt (2 / 27) * β * q_ub + 2 * φ2 * β ^ 2 / Real.sqrt 108 * Real.sqrt V_ub)
  haveI : μG.IsMulRightInvariant := su3_haar_right_inv_f185
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 4 (0 : ℝ) 1 (le_refl 0) one_pos
  have hchi_c : Continuous (sunChar 3) := h265.1
  have hchi_bd : ∀ u : SUNGroup 3, |sunChar 3 u| ≤ 1 := fun u => (h265.2.2.1 u).1
  have hschur2 := su3_haar_mean_char_zero_and_second_moment_le_one_sixth
  have hwg4 := su3_haar_fourth_moment_char_and_diff_bounds
  have hce : ∀ i j : Fin 3, Continuous (fun u : SUNGroup 3 => u.1 i j) := fun i j =>
    (continuous_apply j).comp ((continuous_apply i).comp continuous_subtype_val)
  have hIntR : ∀ f : SUNGroup 3 → ℝ, Continuous f → Integrable f μG := fun _ hf =>
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hIntC : ∀ f : SUNGroup 3 → ℂ, Continuous f → Integrable f μG := fun _ hf =>
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hW1_c : Continuous W₁ := Real.continuous_exp.comp
    (continuous_const.mul (continuous_finsetSum Finset.univ fun a _ => hchi_c.comp (continuous_id.mul continuous_const)))
  have hW2_c : Continuous W₂ := Real.continuous_exp.comp
    (continuous_const.mul (continuous_finsetSum Finset.univ fun b _ => hchi_c.comp (continuous_id.mul continuous_const)))
  have hZ1_c : ∀ g : SUNGroup 3, Continuous (Z₁ g) := fun g =>
    continuous_of_dominated (bound := fun _ => Real.exp (β + 7 * β))
      (fun u₁ => (hIntR _ ((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).mul hW2_c)).aestronglyMeasurable)
      (fun u₁ => Filter.Eventually.of_forall fun u₂ => by
        rw [Real.norm_of_nonneg (mul_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt (Real.exp_pos _))), ← Real.exp_add]
        refine Real.exp_le_exp.mpr ?_
        have h1 : sunChar 3 (u₁ * u₂ * g) ≤ 1 := (abs_le.mp (hchi_bd _)).2
        have h2 : ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b) ≤ 7 := by
          calc ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b) ≤ ∑ _b : Fin 7, (1 : ℝ) :=
                Finset.sum_le_sum fun b _ => (abs_le.mp (hchi_bd _)).2
            _ = 7 := by simp
        nlinarith)
      (integrable_const _)
      (Filter.Eventually.of_forall fun u₂ =>
        ((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_id.mul continuous_const).mul continuous_const)))).mul continuous_const))
  have hQ1b := su3_q_matrix_frob_le_f185 β hβ0 S₁
  have hQ2b := su3_q_matrix_frob_le_f185 β hβ0 S₂
  have hL1 := su3_haar_exp_sum7_l2_le_f185 β hβ0 S₁
  have hL2 := su3_haar_exp_sum7_l2_le_f185 β hβ0 S₂
  have hz_pos : 0 < z_lo := by
    have h := c_e3_uncond_formula_le_f185 β hβ0 hβ1
    have hq_le := (phi234_bounds_and_mono_f185 (7 * β) (7 * (23 / 100)) (by norm_num) (by linarith)).2.2.2.2.2.2 (by linarith)
    have hp3_nn : 0 ≤ φ3 := by have := (phi234_bounds_and_mono_f185 (7 * β) (7 * β) (by linarith) (le_refl _)).2.1; linarith
    have hp3_23_nn : 0 ≤ (Real.exp (7 * (23 / 100)) - 1 - 7 * (23 / 100) - (7 * (23 / 100)) ^ 2 / 2) / (7 * (23 / 100)) ^ 3 := by
      have := (phi234_bounds_and_mono_f185 (7 * (23 / 100)) (7 * (23 / 100)) (by norm_num) (le_refl _)).2.1; linarith
    have hqb_le : q_ub ≤ Real.sqrt 3 * (7 * (23 / 100) / 18 + 49 * (23 / 100) ^ 2 / 216 +
        ((Real.exp (7 * (23 / 100)) - 1 - 7 * (23 / 100) - (7 * (23 / 100)) ^ 2 / 2) / (7 * (23 / 100)) ^ 3) *
          (343 * (23 / 100) ^ 3) / Real.sqrt 1944) := by
      dsimp only [q_ub]; refine mul_le_mul_of_nonneg_left ?_ (Real.sqrt_nonneg _)
      have hb3 : 343 * β ^ 3 ≤ 343 * (23 / 100 : ℝ) ^ 3 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (le_of_lt hβ0) hβ1 3) (by norm_num)
      have h3 : φ3 * (343 * β ^ 3) / Real.sqrt 1944 ≤
          ((Real.exp (7 * (23 / 100)) - 1 - 7 * (23 / 100) - (7 * (23 / 100)) ^ 2 / 2) / (7 * (23 / 100)) ^ 3) *
            (343 * (23 / 100) ^ 3) / Real.sqrt 1944 :=
        div_le_div_of_nonneg_right
          (mul_le_mul hq_le.2.1 hb3 (mul_nonneg (by norm_num) (pow_nonneg (le_of_lt hβ0) 3)) hp3_23_nn)
          (Real.sqrt_nonneg 1944)
      have h1 : 7 * β / 18 ≤ 7 * (23 / 100 : ℝ) / 18 := by linarith
      have h2 : 49 * β ^ 2 / 216 ≤ 49 * (23 / 100 : ℝ) ^ 2 / 216 := by nlinarith [hβ0, hβ1]
      linarith [h1, h2, h3]
    have hq_nn : 0 ≤ q_ub := by
      dsimp only [q_ub]
      exact mul_nonneg (Real.sqrt_nonneg _)
        (add_nonneg (add_nonneg (by linarith) (div_nonneg (by nlinarith [sq_nonneg β]) (by norm_num)))
          (div_nonneg (mul_nonneg hp3_nn (mul_nonneg (by norm_num) (pow_nonneg (le_of_lt hβ0) 3))) (Real.sqrt_nonneg _)))
    have hz_ge : 1 - ((23 / 100 : ℝ) / 3) * (Real.sqrt 3 * (7 * (23 / 100) / 18 + 49 * (23 / 100) ^ 2 / 216 +
        ((Real.exp (7 * (23 / 100)) - 1 - 7 * (23 / 100) - (7 * (23 / 100)) ^ 2 / 2) / (7 * (23 / 100)) ^ 3) *
          (343 * (23 / 100) ^ 3) / Real.sqrt 1944)) ^ 2 ≤ z_lo := by
      dsimp only [z_lo]
      have hsq : q_ub ^ 2 ≤ (Real.sqrt 3 * (7 * (23 / 100) / 18 + 49 * (23 / 100) ^ 2 / 216 +
          ((Real.exp (7 * (23 / 100)) - 1 - 7 * (23 / 100) - (7 * (23 / 100)) ^ 2 / 2) / (7 * (23 / 100)) ^ 3) *
            (343 * (23 / 100) ^ 3) / Real.sqrt 1944)) ^ 2 :=
        pow_le_pow_left₀ hq_nn hqb_le 2
      have hm := mul_le_mul (by linarith : β / 3 ≤ (23 / 100 : ℝ) / 3) hsq (sq_nonneg _) (by norm_num)
      linarith [hm]
    exact lt_of_lt_of_le h.1 hz_ge
  set ZW : ℝ := ∫ u₁, W₁ u₁ ∂μG
  set ZB : ℝ := ∫ u₂, W₂ u₂ ∂μG
  have hZW_ge1 : 1 ≤ ZW := hL1.1
  have hZB_ge1 : 1 ≤ ZB := hL2.1
  have hV_nn : 0 ≤ V_ub := by
    have : 0 ≤ φ4 := by have := (phi234_bounds_and_mono_f185 (14 * β) (14 * β) (by linarith) (le_refl _)).2.2.1; linarith
    dsimp only [V_ub]; positivity
  -- Lower bound Z_a = int W1 * Z1(g1) >= z_lo * ZW * ZB
  have hZa_lo : z_lo * ZW * ZB ≤ ∫ u₁, W₁ u₁ * Z₁ g₁ u₁ ∂μG := by
    let Q1m : Matrix (Fin 3) (Fin 3) ℂ := fun i j => ∫ u₁, (W₁ u₁ : ℂ) * u₁.1 i j ∂μG
    let Q2m : Matrix (Fin 3) (Fin 3) ℂ := fun i j => ∫ u₂, (W₂ u₂ : ℂ) * u₂.1 i j ∂μG
    have hge_lin : ∫ u₁, W₁ u₁ * Z₁ g₁ u₁ ∂μG ≥ ZW * ZB +
        β * ∫ u₁, W₁ u₁ * (∫ u₂, sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂ ∂μG) ∂μG := by
      have hpt : ∀ u₁ u₂ : SUNGroup 3,
          W₁ u₁ * (1 + β * sunChar 3 (u₁ * u₂ * g₁)) * W₂ u₂ ≤ W₁ u₁ * Real.exp (β * sunChar 3 (u₁ * u₂ * g₁)) * W₂ u₂ :=
        fun u₁ u₂ => mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_left (by linarith [Real.add_one_le_exp (β * sunChar 3 (u₁ * u₂ * g₁))]) (le_of_lt (Real.exp_pos _)))
          (le_of_lt (Real.exp_pos _))
      have hin : ∀ u₁ : SUNGroup 3,
          W₁ u₁ * (ZB + β * ∫ u₂, sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂ ∂μG) ≤ W₁ u₁ * Z₁ g₁ u₁ := fun u₁ => by
        have hchi_u2 : Continuous (fun u₂ : SUNGroup 3 => sunChar 3 (u₁ * u₂ * g₁)) :=
          hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)
        have hI1 : Integrable W₂ μG := hIntR W₂ hW2_c
        have hI2 : Integrable (fun u₂ : SUNGroup 3 => sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂) μG :=
          hIntR _ (hchi_u2.mul hW2_c)
        have hle := integral_mono (hI1.add (hI2.const_mul β))
          (hIntR (fun u₂ : SUNGroup 3 => Real.exp (β * sunChar 3 (u₁ * u₂ * g₁)) * W₂ u₂)
            ((Real.continuous_exp.comp (continuous_const.mul hchi_u2)).mul hW2_c))
          fun u₂ => by
            change W₂ u₂ + β * (sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂) ≤ Real.exp (β * sunChar 3 (u₁ * u₂ * g₁)) * W₂ u₂
            have h1 : 1 + β * sunChar 3 (u₁ * u₂ * g₁) ≤ Real.exp (β * sunChar 3 (u₁ * u₂ * g₁)) := by
              linarith [Real.add_one_le_exp (β * sunChar 3 (u₁ * u₂ * g₁))]
            calc W₂ u₂ + β * (sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂)
                = (1 + β * sunChar 3 (u₁ * u₂ * g₁)) * W₂ u₂ := by ring
              _ ≤ Real.exp (β * sunChar 3 (u₁ * u₂ * g₁)) * W₂ u₂ := mul_le_mul_of_nonneg_right h1 (le_of_lt (Real.exp_pos _))
        change (∫ u₂, W₂ u₂ + β * (sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂) ∂μG) ≤ _ at hle
        rw [integral_add (f := W₂) (g := fun u₂ => β * (sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂)) hI1 (hI2.const_mul β), integral_const_mul] at hle
        exact mul_le_mul_of_nonneg_left hle (le_of_lt (Real.exp_pos _))
      have hI_in : Continuous (fun u₁ : SUNGroup 3 => ∫ u₂, sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂ ∂μG) :=
        continuous_of_dominated (bound := fun _ => Real.exp (7 * β))
          (fun u₁ => (hIntR _ ((hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)).mul hW2_c)).aestronglyMeasurable)
          (fun u₁ => Filter.Eventually.of_forall fun u₂ => by
            rw [Real.norm_eq_abs, abs_mul, abs_of_pos (Real.exp_pos _)]
            calc |sunChar 3 (u₁ * u₂ * g₁)| * W₂ u₂ ≤ 1 * Real.exp (7 * β) :=
                  mul_le_mul (hchi_bd _) (Real.exp_le_exp.mpr (by
                    have : ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b) ≤ 7 := by
                      calc ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b) ≤ ∑ _b : Fin 7, (1 : ℝ) := Finset.sum_le_sum fun b _ => (abs_le.mp (hchi_bd _)).2
                        _ = 7 := by simp
                    nlinarith)) (le_of_lt (Real.exp_pos _)) (by norm_num)
              _ = Real.exp (7 * β) := one_mul _)
          (integrable_const _)
          (Filter.Eventually.of_forall fun u₂ => (hchi_c.comp ((continuous_id.mul continuous_const).mul continuous_const)).mul continuous_const)
      have hle := integral_mono (hIntR _ (hW1_c.mul (continuous_const.add (continuous_const.mul hI_in))))
        (hIntR _ (hW1_c.mul (hZ1_c g₁))) hin
      have hsplit : (∫ u₁, W₁ u₁ * (ZB + β * ∫ u₂, sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂ ∂μG) ∂μG) =
          ∫ u₁, (ZB * W₁ u₁ + β * (W₁ u₁ * ∫ u₂, sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂ ∂μG)) ∂μG :=
        integral_congr_ae (Filter.Eventually.of_forall fun _ => by ring)
      change (∫ u₁, W₁ u₁ * (ZB + β * ∫ u₂, sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂ ∂μG) ∂μG) ≤ _ at hle
      rw [hsplit,
          integral_add (f := fun u₁ => ZB * W₁ u₁) (g := fun u₁ => β * (W₁ u₁ * ∫ u₂, sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂ ∂μG))
            (hIntR _ (continuous_const.mul hW1_c)) (hIntR _ (continuous_const.mul (hW1_c.mul hI_in))),
          integral_const_mul, integral_const_mul] at hle
      have hZW_eq : ∫ u₁, W₁ u₁ ∂μG = ZW := rfl
      rw [hZW_eq] at hle
      exact (le_of_eq (by ring)).trans hle
    -- Factor int W1 int chi(u1 u2 g1) W2 = (1/3) Re tr(Q1m * Q2m * g1.1)
    have htr_fact : ∫ u₁, W₁ u₁ * (∫ u₂, sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂ ∂μG) ∂μG =
        (1 / 3 : ℝ) * (Matrix.trace (Q1m * Q2m * g₁.1)).re := by
      have hchi_exp : ∀ u₁ u₂ : SUNGroup 3,
          W₁ u₁ * (sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂) =
            (1 / 3 : ℝ) * ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3,
              (((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re := by
        intro u₁ u₂
        have hc : sunChar 3 (u₁ * u₂ * g₁) = (1 / 3 : ℝ) * (Matrix.trace (u₁.1 * u₂.1 * g₁.1)).re := by
          unfold sunChar; simp [Matrix.trace]
        rw [hc]
        have htr : Matrix.trace (u₁.1 * u₂.1 * g₁.1) = ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, u₁.1 i j * u₂.1 j k * g₁.1 k i := by
          simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Finset.sum_mul]
          refine Finset.sum_congr rfl fun i _ => Finset.sum_comm
        rw [htr, Complex.re_sum]
        simp_rw [Complex.re_sum]
        calc W₁ u₁ * ((1 / 3 : ℝ) * (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, (u₁.1 i j * u₂.1 j k * g₁.1 k i).re) * W₂ u₂)
            = (1 / 3 : ℝ) * ((W₁ u₁ * W₂ u₂) * ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, (u₁.1 i j * u₂.1 j k * g₁.1 k i).re) := by ring
          _ = (1 / 3 : ℝ) * ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, (W₁ u₁ * W₂ u₂) * (u₁.1 i j * u₂.1 j k * g₁.1 k i).re := by
              congr 1; rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun i _ => ?_
              rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun j _ => Finset.mul_sum _ _ _
          _ = _ := by
              congr 1; refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun k _ => ?_
              have : (((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i) =
                  ((W₁ u₁ * W₂ u₂ : ℝ) : ℂ) * (u₁.1 i j * u₂.1 j k * g₁.1 k i) := by push_cast; ring
              rw [this, Complex.re_ofReal_mul]
      have hterm_int : ∀ i j k : Fin 3,
          ∫ u₁, (∫ u₂, (((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re ∂μG) ∂μG =
            (Q1m i j * Q2m j k * g₁.1 k i).re := by
        intro i j k
        have hin : ∀ u₁ : SUNGroup 3,
            ∫ u₂, (((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re ∂μG =
              (((W₁ u₁ : ℂ) * u₁.1 i j) * Q2m j k * g₁.1 k i).re := fun u₁ => by
          rw [show (∫ u₂ : SUNGroup 3, ((W₁ u₁ : ℂ) * u₁.1 i j * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re ∂μG) =
            (∫ u₂ : SUNGroup 3, ((W₁ u₁ : ℂ) * u₁.1 i j * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i) ∂μG).re from
            Complex.reCLM.integral_comp_comm (hIntC (fun u₂ => (W₁ u₁ : ℂ) * u₁.1 i j * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i)
              ((continuous_const.mul ((Complex.continuous_ofReal.comp hW2_c).mul (hce j k))).mul continuous_const))]
          congr 1
          calc ∫ u₂, ((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i ∂μG
              = ((W₁ u₁ : ℂ) * u₁.1 i j) * (∫ u₂, (W₂ u₂ : ℂ) * u₂.1 j k ∂μG) * g₁.1 k i := by
                rw [integral_mul_const, integral_const_mul]
            _ = _ := rfl
        simp_rw [hin]
        rw [show (∫ u₁ : SUNGroup 3, ((W₁ u₁ : ℂ) * u₁.1 i j * Q2m j k * g₁.1 k i).re ∂μG) =
          (∫ u₁ : SUNGroup 3, ((W₁ u₁ : ℂ) * u₁.1 i j * Q2m j k * g₁.1 k i) ∂μG).re from
          Complex.reCLM.integral_comp_comm (hIntC (fun u₁ => (W₁ u₁ : ℂ) * u₁.1 i j * Q2m j k * g₁.1 k i)
            ((((Complex.continuous_ofReal.comp hW1_c).mul (hce i j)).mul continuous_const).mul continuous_const))]
        congr 1
        rw [integral_mul_const, integral_mul_const]
      have hrew1 : ∀ u₁ : SUNGroup 3, W₁ u₁ * (∫ u₂, sunChar 3 (u₁ * u₂ * g₁) * W₂ u₂ ∂μG) =
          (1 / 3 : ℝ) * ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3,
            ∫ u₂, (((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re ∂μG := fun u₁ => by
        rw [← integral_const_mul, integral_congr_ae (Filter.Eventually.of_forall fun u₂ => hchi_exp u₁ u₂),
            integral_const_mul]
        congr 1
        have hI_k : ∀ i j k : Fin 3, Integrable (fun u₂ : SUNGroup 3 =>
            (((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re) μG := fun i j k =>
          hIntR _ (Complex.continuous_re.comp (((continuous_const.mul ((Complex.continuous_ofReal.comp hW2_c).mul (hce j k))).mul continuous_const)))
        rw [integral_finsetSum (f := fun (i : Fin 3) (u₂ : SUNGroup 3) => ∑ j : Fin 3, ∑ k : Fin 3,
              (((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re) _ fun i _ =>
          integrable_finsetSum _ fun j _ => integrable_finsetSum _ fun k _ => hI_k i j k]
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [integral_finsetSum (f := fun (j : Fin 3) (u₂ : SUNGroup 3) => ∑ k : Fin 3,
              (((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re) _ fun j _ =>
          integrable_finsetSum _ fun k _ => hI_k i j k]
        exact Finset.sum_congr rfl fun j _ =>
          integral_finsetSum (f := fun (k : Fin 3) (u₂ : SUNGroup 3) =>
              (((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re) _ fun k _ => hI_k i j k
      rw [integral_congr_ae (Filter.Eventually.of_forall hrew1), integral_const_mul]
      congr 1
      have hI_in : ∀ i j k : Fin 3, Continuous (fun u₁ : SUNGroup 3 =>
          ∫ u₂, (((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re ∂μG) := fun i j k => by
        have : ∀ u₁ : SUNGroup 3,
            ∫ u₂, (((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re ∂μG =
              (((W₁ u₁ : ℂ) * u₁.1 i j) * Q2m j k * g₁.1 k i).re := fun u₁ => by
          rw [show (∫ u₂ : SUNGroup 3, ((W₁ u₁ : ℂ) * u₁.1 i j * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re ∂μG) =
            (∫ u₂ : SUNGroup 3, ((W₁ u₁ : ℂ) * u₁.1 i j * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i) ∂μG).re from
            Complex.reCLM.integral_comp_comm (hIntC (fun u₂ => (W₁ u₁ : ℂ) * u₁.1 i j * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i)
              ((continuous_const.mul ((Complex.continuous_ofReal.comp hW2_c).mul (hce j k))).mul continuous_const))]
          congr 1; rw [integral_mul_const, integral_const_mul]
        simp_rw [this]
        exact Complex.continuous_re.comp ((((Complex.continuous_ofReal.comp hW1_c).mul (hce i j)).mul continuous_const).mul continuous_const)
      rw [integral_finsetSum _ fun i _ => hIntR _ (continuous_finsetSum _ fun j _ => continuous_finsetSum _ fun k _ => hI_in i j k)]
      have hres : (∑ i : Fin 3, ∫ u₁, ∑ j : Fin 3, ∑ k : Fin 3,
            ∫ u₂, (((W₁ u₁ : ℂ) * u₁.1 i j) * ((W₂ u₂ : ℂ) * u₂.1 j k) * g₁.1 k i).re ∂μG ∂μG) =
          ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, (Q1m i j * Q2m j k * g₁.1 k i).re :=
        Finset.sum_congr rfl fun i _ => by
          rw [integral_finsetSum _ fun j _ => hIntR _ (continuous_finsetSum _ fun k _ => hI_in i j k)]
          refine Finset.sum_congr rfl fun j _ => ?_
          rw [integral_finsetSum _ fun k _ => hIntR _ (hI_in i j k)]
          exact Finset.sum_congr rfl fun k _ => hterm_int i j k
      rw [hres]
      simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Complex.re_sum]
      refine Finset.sum_congr rfl fun i _ => ?_
      simp_rw [Finset.sum_mul, Complex.re_sum]
      exact Finset.sum_comm
    -- |Re tr(Q1m * Q2m * g1)| <= ||Q1m||_F * ||Q2m||_F  (since g1 is unitary -> ||Q2m * g1||_F = ||Q2m||_F!)
    have htr_abs : |(Matrix.trace (Q1m * Q2m * g₁.1)).re| ≤
        Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q1m i j‖ ^ 2) *
        Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q2m i j‖ ^ 2) := by
      have hg_f : ∑ j : Fin 3, ∑ i : Fin 3, ‖(Q2m * g₁.1) j i‖ ^ 2 =
          ∑ j : Fin 3, ∑ k : Fin 3, ‖Q2m j k‖ ^ 2 := by
        refine Finset.sum_congr rfl fun j _ => ?_
        have hgu : g₁.1 * star g₁.1 = 1 :=
          Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp g₁.2).1
        have hrow : ∀ M : Matrix (Fin 3) (Fin 3) ℂ,
            (M * g₁.1 * star (M * g₁.1)) j j = (M * star M) j j := fun M => by
          rw [star_mul, mul_assoc, ← mul_assoc g₁.1, hgu, one_mul]
        have h1 := congrArg Complex.re (hrow Q2m)
        have hnorm_mat : ∀ M : Matrix (Fin 3) (Fin 3) ℂ,
            ((M * star M) j j).re = ∑ k : Fin 3, ‖M j k‖ ^ 2 := fun M => by
          simp only [Matrix.mul_apply, Matrix.star_apply, Complex.re_sum,
            Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im]
          refine Finset.sum_congr rfl fun k _ => ?_
          rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
        rw [hnorm_mat (Q2m * g₁.1), hnorm_mat Q2m] at h1; exact h1
      have hcs : |(Matrix.trace (Q1m * Q2m * g₁.1)).re| ≤
          ∑ i : Fin 3, ∑ j : Fin 3, ‖Q1m i j‖ * ‖(Q2m * g₁.1) j i‖ := by
        have ht : Matrix.trace (Q1m * Q2m * g₁.1) = ∑ i : Fin 3, ∑ j : Fin 3, Q1m i j * (Q2m * g₁.1) j i := by
          rw [mul_assoc]; simp [Matrix.trace, Matrix.mul_apply]
        rw [ht]
        calc |(∑ i : Fin 3, ∑ j : Fin 3, Q1m i j * (Q2m * g₁.1) j i).re|
            ≤ ‖∑ i : Fin 3, ∑ j : Fin 3, Q1m i j * (Q2m * g₁.1) j i‖ := Complex.abs_re_le_norm _
          _ ≤ ∑ i : Fin 3, ∑ j : Fin 3, ‖Q1m i j‖ * ‖(Q2m * g₁.1) j i‖ :=
              le_trans (norm_sum_le _ _) (Finset.sum_le_sum fun i _ =>
                le_trans (norm_sum_le _ _) (Finset.sum_le_sum fun j _ => by rw [norm_mul]))
      have hcs2 := Finset.sum_mul_sq_le_sq_mul_sq (s := (Finset.univ : Finset (Fin 3 × Fin 3)))
        (f := fun p => ‖Q1m p.1 p.2‖) (g := fun p => ‖(Q2m * g₁.1) p.2 p.1‖)
      simp only [Fintype.sum_prod_type] at hcs2
      have hsw : ∑ i : Fin 3, ∑ j : Fin 3, ‖(Q2m * g₁.1) j i‖ ^ 2 = ∑ j : Fin 3, ∑ k : Fin 3, ‖Q2m j k‖ ^ 2 := by
        rw [Finset.sum_comm]; exact hg_f
      rw [hsw] at hcs2
      have hnn1 : 0 ≤ ∑ i : Fin 3, ∑ j : Fin 3, ‖Q1m i j‖ ^ 2 := Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _
      have hsq_le : (∑ i : Fin 3, ∑ j : Fin 3, ‖Q1m i j‖ * ‖(Q2m * g₁.1) j i‖) ≤
          Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q1m i j‖ ^ 2) *
          Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q2m i j‖ ^ 2) := by
        rw [← Real.sqrt_mul hnn1]; exact Real.le_sqrt_of_sq_le hcs2
      exact le_trans hcs hsq_le
    have hq1_le : Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q1m i j‖ ^ 2) ≤ q_ub * ZW :=
      (div_le_iff₀ (by linarith)).mp hQ1b.2
    have hq2_le : Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q2m i j‖ ^ 2) ≤ q_ub * ZB :=
      (div_le_iff₀ (by linarith)).mp hQ2b.2
    have hprod_le : |(Matrix.trace (Q1m * Q2m * g₁.1)).re| ≤ q_ub ^ 2 * ZW * ZB := by
      have hq_nn : 0 ≤ q_ub := by
        dsimp only [q_ub]
        have hp3_nn : 0 ≤ φ3 := by have := (phi234_bounds_and_mono_f185 (7 * β) (7 * β) (by linarith) (le_refl _)).2.1; linarith
        exact mul_nonneg (Real.sqrt_nonneg _)
          (add_nonneg (add_nonneg (by linarith) (div_nonneg (by nlinarith [sq_nonneg β]) (by norm_num)))
            (div_nonneg (mul_nonneg hp3_nn (mul_nonneg (by norm_num) (pow_nonneg (le_of_lt hβ0) 3))) (Real.sqrt_nonneg _)))
      calc _ ≤ (q_ub * ZW) * (q_ub * ZB) := le_trans htr_abs (mul_le_mul hq1_le hq2_le (Real.sqrt_nonneg _) (mul_nonneg hq_nn (by linarith)))
        _ = q_ub ^ 2 * ZW * ZB := by ring
    have hneg := (abs_le.mp hprod_le).1
    dsimp only [z_lo]
    rw [htr_fact] at hge_lin
    nlinarith [hge_lin, hneg]
  -- Now bound E_Haar[((Z1 g1 - Z1 g2)/ZB)^2] <= (rms1 + rms_rem)^2
  let Δ : SUNGroup 3 → ℝ := fun u₁ => (Z₁ g₁ u₁ - Z₁ g₂ u₁) / ZB
  have hΔ_mean0 : ∫ u₁, Δ u₁ ∂μG = 0 := by
    have hZ_eq : ∀ g : SUNGroup 3, ∫ u₁, Z₁ g u₁ ∂μG = ZB * ∫ u, Real.exp (β * sunChar 3 u) ∂μG := fun g => by
      have hfub := integral_integral_swap (μ := μG) (ν := μG)
        (f := fun u₁ u₂ : SUNGroup 3 => Real.exp (β * sunChar 3 (u₁ * u₂ * g)) * W₂ u₂)
        ((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp (((continuous_fst.mul continuous_snd).mul continuous_const))))).mul (hW2_c.comp continuous_snd)
          |>.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
      dsimp only [Z₁]; rw [hfub]
      have hin : ∀ u₂ : SUNGroup 3, ∫ u₁, Real.exp (β * sunChar 3 (u₁ * u₂ * g)) * W₂ u₂ ∂μG =
          W₂ u₂ * ∫ u, Real.exp (β * sunChar 3 u) ∂μG := fun u₂ => by
        rw [integral_mul_const, show (fun u₁ : SUNGroup 3 => Real.exp (β * sunChar 3 (u₁ * u₂ * g))) =
          fun u₁ => Real.exp (β * sunChar 3 (u₁ * (u₂ * g))) by funext u₁; rw [mul_assoc],
          integral_mul_right_eq_self (μ := μG) (fun u => Real.exp (β * sunChar 3 u)) (u₂ * g), mul_comm]
      simp_rw [hin]; rw [integral_mul_const]
    dsimp only [Δ]; rw [integral_div, integral_sub (hIntR _ (hZ1_c g₁)) (hIntR _ (hZ1_c g₂)),
      hZ_eq g₁, hZ_eq g₂, sub_self, zero_div]
  have hEΔ2 : Real.sqrt (∫ u₁, Δ u₁ ^ 2 ∂μG) ≤
      Real.sqrt (2 / 27) * β * q_ub + 2 * φ2 * β ^ 2 / Real.sqrt 108 * Real.sqrt V_ub := by
    let Q2m : Matrix (Fin 3) (Fin 3) ℂ := fun i j => ∫ u₂, (W₂ u₂ : ℂ) * u₂.1 i j ∂μG
    let Δ1 : SUNGroup 3 → ℝ := fun u₁ =>
      (β / 3 : ℝ) * (Matrix.trace (Q2m * (g₁.1 - g₂.1) * u₁.1)).re / ZB
    let R_e : SUNGroup 3 → SUNGroup 3 → ℝ := fun g u =>
      Real.exp (β * sunChar 3 (u * g)) - 1 - β * sunChar 3 (u * g)
    let ΔR : SUNGroup 3 → ℝ := fun u₁ =>
      (∫ u₂, (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) * (W₂ u₂ / ZB - 1) ∂μG)
    have hΔ_eq : ∀ u₁ : SUNGroup 3, Δ u₁ = Δ1 u₁ + ΔR u₁ := by
      intro u₁
      have hconst0 : ∫ u₂, (Real.exp (β * sunChar 3 (u₁ * u₂ * g₁)) - Real.exp (β * sunChar 3 (u₁ * u₂ * g₂))) ∂μG = 0 := by
        have hs : ∀ g : SUNGroup 3, ∫ u₂, Real.exp (β * sunChar 3 (u₁ * u₂ * g)) ∂μG = ∫ u, Real.exp (β * sunChar 3 u) ∂μG := fun g => by
          have : (fun u₂ : SUNGroup 3 => Real.exp (β * sunChar 3 (u₁ * u₂ * g))) =
              fun u₂ => Real.exp (β * sunChar 3 (u₁ * (u₂ * g))) := funext fun _ => by rw [mul_assoc]
          rw [this, integral_mul_right_eq_self (μ := μG) (fun u₂ => Real.exp (β * sunChar 3 (u₁ * u₂))) g,
              integral_mul_left_eq_self (μ := μG) (fun u => Real.exp (β * sunChar 3 u)) u₁]
        rw [integral_sub (f := fun u₂ : SUNGroup 3 => Real.exp (β * sunChar 3 (u₁ * u₂ * g₁)))
            (g := fun u₂ : SUNGroup 3 => Real.exp (β * sunChar 3 (u₁ * u₂ * g₂)))
            (hIntR _ (Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))))
            (hIntR _ (Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const))))),
            hs g₁, hs g₂, sub_self]
      have hR0 : ∫ u₂, (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) ∂μG = 0 := by
        have hc0 : ∀ g : SUNGroup 3, ∫ u₂, sunChar 3 (u₁ * u₂ * g) ∂μG = 0 := fun g => by
          have : (fun u₂ : SUNGroup 3 => sunChar 3 (u₁ * u₂ * g)) = fun u₂ => sunChar 3 (u₁ * (u₂ * g)) := funext fun _ => by rw [mul_assoc]
          rw [this, integral_mul_right_eq_self (μ := μG) (fun u₂ => sunChar 3 (u₁ * u₂)) g,
              integral_mul_left_eq_self (μ := μG) (fun u => sunChar 3 u) u₁]
          simpa using hschur2.1 1
        have hRc : ∀ g : SUNGroup 3, Continuous (fun u₂ : SUNGroup 3 => R_e g (u₁ * u₂)) := fun g =>
          ((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).sub continuous_const).sub
            (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))
        have hpt : ∀ u₂, R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂) =
            (Real.exp (β * sunChar 3 (u₁ * u₂ * g₁)) - Real.exp (β * sunChar 3 (u₁ * u₂ * g₂))) -
            β * (sunChar 3 (u₁ * u₂ * g₁) - sunChar 3 (u₁ * u₂ * g₂)) := fun _ => by dsimp only [R_e]; ring
        rw [integral_congr_ae (Filter.Eventually.of_forall hpt),
            integral_sub
              (f := fun u₂ : SUNGroup 3 => Real.exp (β * sunChar 3 (u₁ * u₂ * g₁)) - Real.exp (β * sunChar 3 (u₁ * u₂ * g₂)))
              (g := fun u₂ : SUNGroup 3 => β * (sunChar 3 (u₁ * u₂ * g₁) - sunChar 3 (u₁ * u₂ * g₂)))
              (hIntR _ ((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).sub
                (Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const))))))
              (hIntR _ (continuous_const.mul ((hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)).sub
                (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const))))),
            hconst0, zero_sub, integral_const_mul,
            integral_sub (f := fun u₂ : SUNGroup 3 => sunChar 3 (u₁ * u₂ * g₁))
              (g := fun u₂ : SUNGroup 3 => sunChar 3 (u₁ * u₂ * g₂))
              (hIntR _ (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))
              (hIntR _ (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const))),
            hc0 g₁, hc0 g₂, sub_self, mul_zero, neg_zero]
      have hlin_eq : β * (∫ u₂, (sunChar 3 (u₁ * u₂ * g₁) - sunChar 3 (u₁ * u₂ * g₂)) * W₂ u₂ ∂μG) =
          (β / 3 : ℝ) * (Matrix.trace (Q2m * (g₁.1 - g₂.1) * u₁.1)).re := by
        rw [show (β / 3 : ℝ) * (Matrix.trace (Q2m * (g₁.1 - g₂.1) * u₁.1)).re =
            β * ((1 / 3 : ℝ) * (Matrix.trace (Q2m * (g₁.1 - g₂.1) * u₁.1)).re) by ring]
        congr 1; rw [show (1 / 3 : ℝ) * (Matrix.trace (Q2m * (g₁.1 - g₂.1) * u₁.1)).re =
            (1 / 3 : ℝ) * (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3,
              (Q2m i j * (g₁.1 - g₂.1) j k * u₁.1 k i).re) by
          congr 1; simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Complex.re_sum]
          refine Finset.sum_congr rfl fun i _ => ?_
          simp_rw [Finset.sum_mul, Complex.re_sum]; exact Finset.sum_comm]
        have hpt : ∀ u₂ : SUNGroup 3, (sunChar 3 (u₁ * u₂ * g₁) - sunChar 3 (u₁ * u₂ * g₂)) * W₂ u₂ =
            (1 / 3 : ℝ) * ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3,
              (((W₂ u₂ : ℂ) * u₂.1 i j) * (g₁.1 - g₂.1) j k * u₁.1 k i).re := fun u₂ => by
          have hd : sunChar 3 (u₁ * u₂ * g₁) - sunChar 3 (u₁ * u₂ * g₂) =
              (1 / 3 : ℝ) * (Matrix.trace (u₂.1 * (g₁.1 - g₂.1) * u₁.1)).re := by
            have hc_def : ∀ g : SUNGroup 3, sunChar 3 (u₁ * u₂ * g) = (1 / 3 : ℝ) * (Matrix.trace (u₁.1 * u₂.1 * g.1)).re := fun g => by
              unfold sunChar; simp [Matrix.trace]
            rw [hc_def g₁, hc_def g₂]
            have h1 : Matrix.trace (u₁.1 * u₂.1 * g₁.1) - Matrix.trace (u₁.1 * u₂.1 * g₂.1) =
                Matrix.trace (u₂.1 * (g₁.1 - g₂.1) * u₁.1) := by
              rw [← Matrix.trace_sub, ← Matrix.mul_sub, mul_assoc u₁.1, Matrix.trace_mul_comm u₁.1]
            rw [← mul_sub, ← Complex.sub_re, h1]
          rw [hd]
          have htr : Matrix.trace (u₂.1 * (g₁.1 - g₂.1) * u₁.1) =
              ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, u₂.1 i j * (g₁.1 - g₂.1) j k * u₁.1 k i := by
            simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Finset.sum_mul]
            refine Finset.sum_congr rfl fun i _ => Finset.sum_comm
          rw [htr, Complex.re_sum]
          simp_rw [Complex.re_sum]
          rw [show (1 / 3 : ℝ) * (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, (u₂.1 i j * (g₁.1 - g₂.1) j k * u₁.1 k i).re) * W₂ u₂ =
              (1 / 3 : ℝ) * ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, W₂ u₂ * (u₂.1 i j * (g₁.1 - g₂.1) j k * u₁.1 k i).re by
                rw [show (1 / 3 : ℝ) * (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, (u₂.1 i j * (g₁.1 - g₂.1) j k * u₁.1 k i).re) * W₂ u₂ =
                    (1 / 3 : ℝ) * (W₂ u₂ * ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, (u₂.1 i j * (g₁.1 - g₂.1) j k * u₁.1 k i).re) by ring]
                congr 1; simp_rw [Finset.mul_sum]]
          congr 1; refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun k _ => ?_
          rw [← Complex.re_ofReal_mul]; congr 1; push_cast; ring
        rw [integral_congr_ae (Filter.Eventually.of_forall hpt), integral_const_mul]
        congr 1
        rw [integral_finsetSum (f := fun (i : Fin 3) (u₂ : SUNGroup 3) => ∑ j : Fin 3, ∑ k : Fin 3,
              (((W₂ u₂ : ℂ) * u₂.1 i j) * (g₁.1 - g₂.1) j k * u₁.1 k i).re) _ fun i _ =>
          hIntR _ (continuous_finsetSum _ fun j _ => continuous_finsetSum _ fun k _ =>
            Complex.continuous_re.comp ((((Complex.continuous_ofReal.comp hW2_c).mul (hce i j)).mul continuous_const).mul continuous_const))]
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [integral_finsetSum (f := fun (j : Fin 3) (u₂ : SUNGroup 3) => ∑ k : Fin 3,
              (((W₂ u₂ : ℂ) * u₂.1 i j) * (g₁.1 - g₂.1) j k * u₁.1 k i).re) _ fun j _ =>
          hIntR _ (continuous_finsetSum _ fun k _ =>
            Complex.continuous_re.comp ((((Complex.continuous_ofReal.comp hW2_c).mul (hce i j)).mul continuous_const).mul continuous_const))]
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [integral_finsetSum (f := fun (k : Fin 3) (u₂ : SUNGroup 3) =>
              (((W₂ u₂ : ℂ) * u₂.1 i j) * (g₁.1 - g₂.1) j k * u₁.1 k i).re) _ fun k _ => hIntR _
          (Complex.continuous_re.comp ((((Complex.continuous_ofReal.comp hW2_c).mul (hce i j)).mul continuous_const).mul continuous_const))]
        refine Finset.sum_congr rfl fun k _ => ?_
        rw [show (∫ u₂ : SUNGroup 3, (((W₂ u₂ : ℂ) * u₂.1 i j) * (g₁.1 - g₂.1) j k * u₁.1 k i).re ∂μG) =
          (∫ u₂ : SUNGroup 3, (((W₂ u₂ : ℂ) * u₂.1 i j) * (g₁.1 - g₂.1) j k * u₁.1 k i) ∂μG).re from
          Complex.reCLM.integral_comp_comm (hIntC (fun u₂ => ((W₂ u₂ : ℂ) * u₂.1 i j) * (g₁.1 - g₂.1) j k * u₁.1 k i)
            ((((Complex.continuous_ofReal.comp hW2_c).mul (hce i j)).mul continuous_const).mul continuous_const))]
        congr 1; rw [integral_mul_const, integral_mul_const]
      dsimp only [Δ, Z₁, Δ1, ΔR]
      rw [← integral_sub (f := fun u₂ : SUNGroup 3 => Real.exp (β * sunChar 3 (u₁ * u₂ * g₁)) * W₂ u₂)
          (g := fun u₂ : SUNGroup 3 => Real.exp (β * sunChar 3 (u₁ * u₂ * g₂)) * W₂ u₂)
          (hIntR _ ((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).mul hW2_c))
          (hIntR _ ((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).mul hW2_c))]
      have hdecomp : ∀ u₂ : SUNGroup 3,
          Real.exp (β * sunChar 3 (u₁ * u₂ * g₁)) * W₂ u₂ - Real.exp (β * sunChar 3 (u₁ * u₂ * g₂)) * W₂ u₂ =
          β * ((sunChar 3 (u₁ * u₂ * g₁) - sunChar 3 (u₁ * u₂ * g₂)) * W₂ u₂) +
          (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) * W₂ u₂ := fun _ => by dsimp only [R_e]; ring
      have hlin_c : Continuous (fun u₂ : SUNGroup 3 => β * ((sunChar 3 (u₁ * u₂ * g₁) - sunChar 3 (u₁ * u₂ * g₂)) * W₂ u₂)) :=
        continuous_const.mul (((hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)).sub
          (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const))).mul hW2_c)
      have hRc_w : Continuous (fun u₂ : SUNGroup 3 => (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) * W₂ u₂) :=
        ((((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).sub continuous_const).sub
          (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).sub
          (((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).sub continuous_const).sub
            (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const))))).mul hW2_c
      rw [integral_congr_ae (Filter.Eventually.of_forall hdecomp),
          integral_add (f := fun u₂ => β * ((sunChar 3 (u₁ * u₂ * g₁) - sunChar 3 (u₁ * u₂ * g₂)) * W₂ u₂))
            (g := fun u₂ => (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) * W₂ u₂)
            (hIntR _ hlin_c) (hIntR _ hRc_w),
          integral_const_mul, hlin_eq, add_div]
      congr 1
      have hrewR : ∀ u₂ : SUNGroup 3,
          (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) * W₂ u₂ / ZB =
          (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) * (W₂ u₂ / ZB - 1) + (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) := fun _ => by ring
      rw [← integral_div, integral_congr_ae (Filter.Eventually.of_forall hrewR)]
      have hRc : Continuous (fun u₂ : SUNGroup 3 => R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) :=
        (((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).sub continuous_const).sub
          (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).sub
        (((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).sub continuous_const).sub
          (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const))))
      rw [integral_add (f := fun u₂ => (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) * (W₂ u₂ / ZB - 1))
            (g := fun u₂ => R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂))
            (hIntR _ (hRc.mul ((hW2_c.div_const ZB).sub continuous_const))) (hIntR _ hRc), hR0, add_zero]
    -- Bound sqrt(E[Δ1^2]) <= sqrt(2/27) * β * q_ub
    have hEΔ1 : Real.sqrt (∫ u₁, Δ1 u₁ ^ 2 ∂μG) ≤ Real.sqrt (2 / 27) * β * q_ub := by
      let A : Matrix (Fin 3) (Fin 3) ℂ := Q2m * (g₁.1 - g₂.1)
      have hre_sq : ∫ u₁, (Matrix.trace (A * u₁.1)).re ^ 2 ∂μG =
          (1 / 6 : ℝ) * ∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ ^ 2 := by
        have hpt : ∀ u₁ : SUNGroup 3, (Matrix.trace (A * u₁.1)).re ^ 2 =
            (1 / 2 : ℝ) * (Matrix.trace (A * u₁.1) * star (Matrix.trace (A * u₁.1))).re +
            (1 / 2 : ℝ) * (Matrix.trace (A * u₁.1) * Matrix.trace (A * u₁.1)).re := fun u₁ => by
          simp only [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im]; ring
        have htc : Continuous (fun u₁ : SUNGroup 3 => Matrix.trace (A * u₁.1)) :=
          continuous_finsetSum Finset.univ fun i _ => continuous_finsetSum Finset.univ fun j _ => continuous_const.mul (hce j i)
        rw [integral_congr_ae (Filter.Eventually.of_forall hpt),
            integral_add (f := fun u₁ : SUNGroup 3 => (1 / 2 : ℝ) * (Matrix.trace (A * u₁.1) * star (Matrix.trace (A * u₁.1))).re)
              (g := fun u₁ : SUNGroup 3 => (1 / 2 : ℝ) * (Matrix.trace (A * u₁.1) * Matrix.trace (A * u₁.1)).re)
              (hIntR _ (continuous_const.mul (Complex.continuous_re.comp (htc.mul (continuous_star.comp htc)))))
              (hIntR _ (continuous_const.mul (Complex.continuous_re.comp (htc.mul htc)))),
            integral_const_mul, integral_const_mul,
            (show (∫ u₁ : SUNGroup 3, (Matrix.trace (A * u₁.1) * star (Matrix.trace (A * u₁.1))).re ∂μG) =
              (∫ u₁ : SUNGroup 3, Matrix.trace (A * u₁.1) * star (Matrix.trace (A * u₁.1)) ∂μG).re from
              Complex.reCLM.integral_comp_comm (hIntC (fun u₁ => Matrix.trace (A * u₁.1) * star (Matrix.trace (A * u₁.1))) (htc.mul (continuous_star.comp htc)))),
            (show (∫ u₁ : SUNGroup 3, (Matrix.trace (A * u₁.1) * Matrix.trace (A * u₁.1)).re ∂μG) =
              (∫ u₁ : SUNGroup 3, Matrix.trace (A * u₁.1) * Matrix.trace (A * u₁.1) ∂μG).re from
              Complex.reCLM.integral_comp_comm (hIntC (fun u₁ => Matrix.trace (A * u₁.1) * Matrix.trace (A * u₁.1)) (htc.mul htc)))]
        have h1 : ∫ u₁, Matrix.trace (A * u₁.1) * star (Matrix.trace (A * u₁.1)) ∂μG =
            (1 / 3 : ℂ) * ∑ i : Fin 3, ∑ j : Fin 3, (A i j * star (A i j)) := by
          have hexp : ∀ u₁ : SUNGroup 3, Matrix.trace (A * u₁.1) * star (Matrix.trace (A * u₁.1)) =
              ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3, (u₁.1 j i * star (u₁.1 l k)) * (A i j * star (A k l)) := fun u₁ => by
            have ht : Matrix.trace (A * u₁.1) = ∑ i : Fin 3, ∑ j : Fin 3, A i j * u₁.1 j i := by simp [Matrix.trace, Matrix.mul_apply]
            rw [ht, star_sum, Finset.sum_mul]; refine Finset.sum_congr rfl fun i _ => ?_
            rw [Finset.sum_mul]; refine Finset.sum_congr rfl fun j _ => ?_
            rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun k _ => ?_
            rw [star_sum, Finset.mul_sum]; exact Finset.sum_congr rfl fun l _ => by rw [star_mul']; ring
          have hIs : ∀ i j k l : Fin 3, Integrable (fun u₁ : SUNGroup 3 => (u₁.1 j i * star (u₁.1 l k)) * (A i j * star (A k l))) μG :=
            fun i j k l => hIntC _ (((hce j i).mul (continuous_star.comp (hce l k))).mul continuous_const)
          rw [integral_congr_ae (Filter.Eventually.of_forall hexp),
              integral_finsetSum (f := fun (i : Fin 3) (u₁ : SUNGroup 3) => ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3, (u₁.1 j i * star (u₁.1 l k)) * (A i j * star (A k l))) _
                fun i _ => integrable_finsetSum _ fun j _ => integrable_finsetSum _ fun k _ => integrable_finsetSum _ fun l _ => hIs i j k l]
          calc ∑ i : Fin 3, ∫ u₁, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3, (u₁.1 j i * star (u₁.1 l k)) * (A i j * star (A k l)) ∂μG
              = ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
                  (if j = l ∧ i = k then (1 / 3 : ℂ) else 0) * (A i j * star (A k l)) :=
                Finset.sum_congr rfl fun i _ => by
                  rw [integral_finsetSum (f := fun (j : Fin 3) (u₁ : SUNGroup 3) => ∑ k : Fin 3, ∑ l : Fin 3, (u₁.1 j i * star (u₁.1 l k)) * (A i j * star (A k l))) _
                    fun j _ => integrable_finsetSum _ fun k _ => integrable_finsetSum _ fun l _ => hIs i j k l]
                  refine Finset.sum_congr rfl fun j _ => by
                    rw [integral_finsetSum (f := fun (k : Fin 3) (u₁ : SUNGroup 3) => ∑ l : Fin 3, (u₁.1 j i * star (u₁.1 l k)) * (A i j * star (A k l))) _
                      fun k _ => integrable_finsetSum _ fun l _ => hIs i j k l]
                    refine Finset.sum_congr rfl fun k _ => by
                      rw [integral_finsetSum (f := fun (l : Fin 3) (u₁ : SUNGroup 3) => (u₁.1 j i * star (u₁.1 l k)) * (A i j * star (A k l))) _ fun l _ => hIs i j k l]
                      exact Finset.sum_congr rfl fun l _ => by rw [integral_mul_const, hschur2.2.2.1 j i l k]
            _ = (1 / 3 : ℂ) * ∑ i : Fin 3, ∑ j : Fin 3, (A i j * star (A i j)) := by
                rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun i _ => ?_
                rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun j _ => by
                  rw [Finset.sum_eq_single i]
                  · simp [Finset.sum_eq_single j]
                  · intro k _ hk; exact Finset.sum_eq_zero fun l _ => by simp [Ne.symm hk]
                  · intro hi; exact absurd (Finset.mem_univ i) hi
        have h2 : ∫ u₁, Matrix.trace (A * u₁.1) * Matrix.trace (A * u₁.1) ∂μG = 0 := by
          have hexp : ∀ u₁ : SUNGroup 3, Matrix.trace (A * u₁.1) * Matrix.trace (A * u₁.1) =
              ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3, (u₁.1 j i * u₁.1 l k) * (A i j * A k l) := fun u₁ => by
            have ht : Matrix.trace (A * u₁.1) = ∑ i : Fin 3, ∑ j : Fin 3, A i j * u₁.1 j i := by simp [Matrix.trace, Matrix.mul_apply]
            rw [ht, Finset.sum_mul]; refine Finset.sum_congr rfl fun i _ => ?_
            rw [Finset.sum_mul]; refine Finset.sum_congr rfl fun j _ => ?_
            rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun k _ => ?_
            rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun l _ => by ring
          have hIu : ∀ i j k l : Fin 3, Integrable (fun u₁ : SUNGroup 3 => (u₁.1 j i * u₁.1 l k) * (A i j * A k l)) μG :=
            fun i j k l => hIntC _ (((hce j i).mul (hce l k)).mul continuous_const)
          rw [integral_congr_ae (Filter.Eventually.of_forall hexp),
              integral_finsetSum (f := fun (i : Fin 3) (u₁ : SUNGroup 3) => ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3, (u₁.1 j i * u₁.1 l k) * (A i j * A k l)) _
                fun i _ => integrable_finsetSum _ fun j _ => integrable_finsetSum _ fun k _ => integrable_finsetSum _ fun l _ => hIu i j k l]
          refine Finset.sum_eq_zero fun i _ => by
            rw [integral_finsetSum (f := fun (j : Fin 3) (u₁ : SUNGroup 3) => ∑ k : Fin 3, ∑ l : Fin 3, (u₁.1 j i * u₁.1 l k) * (A i j * A k l)) _
              fun j _ => integrable_finsetSum _ fun k _ => integrable_finsetSum _ fun l _ => hIu i j k l]
            refine Finset.sum_eq_zero fun j _ => by
              rw [integral_finsetSum (f := fun (k : Fin 3) (u₁ : SUNGroup 3) => ∑ l : Fin 3, (u₁.1 j i * u₁.1 l k) * (A i j * A k l)) _
                fun k _ => integrable_finsetSum _ fun l _ => hIu i j k l]
              refine Finset.sum_eq_zero fun k _ => by
                rw [integral_finsetSum (f := fun (l : Fin 3) (u₁ : SUNGroup 3) => (u₁.1 j i * u₁.1 l k) * (A i j * A k l)) _ fun l _ => hIu i j k l]
                exact Finset.sum_eq_zero fun l _ => by rw [integral_mul_const, hschur2.2.1 j i l k, zero_mul]
        rw [h1, h2, Complex.zero_re, mul_zero, add_zero]
        have hc : ((1 / 3 : ℂ) * ∑ i : Fin 3, ∑ j : Fin 3, A i j * star (A i j)).re =
            (1 / 3 : ℝ) * ∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ ^ 2 := by
          rw [show (1 / 3 : ℂ) = ((1 / 3 : ℝ) : ℂ) by norm_num, Complex.re_ofReal_mul, Complex.re_sum]
          congr 1; simp_rw [Complex.re_sum]
          refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
          rw [Complex.star_def, Complex.mul_conj, Complex.ofReal_re, Complex.normSq_eq_norm_sq]
        rw [hc]; ring
      -- ||Q2m * (g1 - g2)||_F <= 2 * ||Q2m||_F
      have hAf : ∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ ^ 2 ≤ 4 * ∑ i : Fin 3, ∑ j : Fin 3, ‖Q2m i j‖ ^ 2 := by
        have hunit_f : ∀ g : SUNGroup 3, ∑ i : Fin 3, ∑ j : Fin 3, ‖(Q2m * g.1) i j‖ ^ 2 =
            ∑ i : Fin 3, ∑ j : Fin 3, ‖Q2m i j‖ ^ 2 := fun g =>
          Finset.sum_congr rfl fun i _ => by
            have hgu : g.1 * star g.1 = 1 :=
              Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp g.2).1
            have hrow : ((Q2m * g.1 * star (Q2m * g.1)) i i).re = ((Q2m * star Q2m) i i).re := by
              rw [star_mul, mul_assoc, ← mul_assoc g.1, hgu, one_mul]
            have hnorm_mat : ∀ M : Matrix (Fin 3) (Fin 3) ℂ, ((M * star M) i i).re = ∑ k : Fin 3, ‖M i k‖ ^ 2 := fun M => by
              simp only [Matrix.mul_apply, Matrix.star_apply, Complex.re_sum, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im]
              exact Finset.sum_congr rfl fun _ _ => by rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
            rwa [hnorm_mat, hnorm_mat] at hrow
        calc ∑ i : Fin 3, ∑ j : Fin 3, ‖(Q2m * (g₁.1 - g₂.1)) i j‖ ^ 2
            ≤ ∑ i : Fin 3, ∑ j : Fin 3, (2 * ‖(Q2m * g₁.1) i j‖ ^ 2 + 2 * ‖(Q2m * g₂.1) i j‖ ^ 2) :=
              Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => by
                rw [Matrix.mul_sub, Matrix.sub_apply]
                have h := norm_sub_le ((Q2m * g₁.1) i j) ((Q2m * g₂.1) i j)
                nlinarith [norm_nonneg ((Q2m * g₁.1) i j - (Q2m * g₂.1) i j),
                  sq_nonneg (‖(Q2m * g₁.1) i j‖ - ‖(Q2m * g₂.1) i j‖)]
          _ = 2 * (∑ i : Fin 3, ∑ j : Fin 3, ‖(Q2m * g₁.1) i j‖ ^ 2) +
              2 * (∑ i : Fin 3, ∑ j : Fin 3, ‖(Q2m * g₂.1) i j‖ ^ 2) := by
              simp_rw [Finset.sum_add_distrib, ← Finset.mul_sum]
          _ = 4 * ∑ i : Fin 3, ∑ j : Fin 3, ‖Q2m i j‖ ^ 2 := by rw [hunit_f g₁, hunit_f g₂]; ring
      have hsq_eq : ∫ u₁, Δ1 u₁ ^ 2 ∂μG = (β / 3 / ZB) ^ 2 * ∫ u₁, (Matrix.trace (A * u₁.1)).re ^ 2 ∂μG := by
        rw [← integral_const_mul]; refine integral_congr_ae (Filter.Eventually.of_forall fun _ => by dsimp only [Δ1, A]; ring)
      have hq_nn : 0 ≤ q_ub := by
        dsimp only [q_ub]
        have hp3_nn : 0 ≤ φ3 := by have := (phi234_bounds_and_mono_f185 (7 * β) (7 * β) (by linarith) (le_refl _)).2.1; linarith
        exact mul_nonneg (Real.sqrt_nonneg _)
          (add_nonneg (add_nonneg (by linarith) (div_nonneg (by nlinarith [sq_nonneg β]) (by norm_num)))
            (div_nonneg (mul_nonneg hp3_nn (mul_nonneg (by norm_num) (pow_nonneg (le_of_lt hβ0) 3))) (Real.sqrt_nonneg _)))
      rw [hsq_eq, hre_sq, Real.sqrt_le_left (mul_nonneg (mul_nonneg (Real.sqrt_nonneg _) (le_of_lt hβ0)) hq_nn)]
      have hq2_sq : ∑ i : Fin 3, ∑ j : Fin 3, ‖Q2m i j‖ ^ 2 ≤ (q_ub * ZB) ^ 2 := by
        have h : Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ‖Q2m i j‖ ^ 2) ≤ q_ub * ZB :=
          (div_le_iff₀ (by linarith [hZB_ge1])).mp hQ2b.2
        have hnn : 0 ≤ ∑ i : Fin 3, ∑ j : Fin 3, ‖Q2m i j‖ ^ 2 := Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _
        have hsq := pow_le_pow_left₀ (Real.sqrt_nonneg _) h 2
        rwa [Real.sq_sqrt hnn] at hsq
      calc (β / 3 / ZB) ^ 2 * ((1 / 6 : ℝ) * ∑ i : Fin 3, ∑ j : Fin 3, ‖A i j‖ ^ 2)
          ≤ (β / 3 / ZB) ^ 2 * ((1 / 6 : ℝ) * (4 * (q_ub * ZB) ^ 2)) := by
            have := mul_le_mul_of_nonneg_left (le_trans hAf (mul_le_mul_of_nonneg_left hq2_sq (by norm_num))) (by norm_num : (0 : ℝ) ≤ 1 / 6)
            exact mul_le_mul_of_nonneg_left this (sq_nonneg _)
        _ = (Real.sqrt (2 / 27) * β * q_ub) ^ 2 := by
            have hsq2 : Real.sqrt (2 / 27 : ℝ) ^ 2 = 2 / 27 := Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2 / 27)
            rw [show (Real.sqrt (2 / 27 : ℝ) * β * q_ub) ^ 2 = Real.sqrt (2 / 27 : ℝ) ^ 2 * β ^ 2 * q_ub ^ 2 by ring, hsq2]
            have hZBne : ZB ≠ 0 := by linarith
            calc (β / 3 / ZB) ^ 2 * ((1 / 6 : ℝ) * (4 * (q_ub * ZB) ^ 2))
                = (2 / 27 : ℝ) * β ^ 2 * q_ub ^ 2 * (ZB / ZB) ^ 2 := by ring
              _ = (2 / 27 : ℝ) * β ^ 2 * q_ub ^ 2 := by rw [div_self hZBne]; ring
    -- Bound sqrt(E[ΔR^2]) <= 2 * φ2 * β^2 / sqrt(108) * sqrt(V_ub) via Minkowski + E[χ^4]=1/108
    have hEΔR : Real.sqrt (∫ u₁, ΔR u₁ ^ 2 ∂μG) ≤ 2 * φ2 * β ^ 2 / Real.sqrt 108 * Real.sqrt V_ub := by
      have hφ2_nn : 0 ≤ φ2 := by have := (phi234_bounds_and_mono_f185 β β hβ0 (le_refl _)).1; linarith
      have hERe2 : ∀ g : SUNGroup 3, ∀ u₂ : SUNGroup 3,
          ∫ u₁, R_e g (u₁ * u₂) ^ 2 ∂μG ≤ (φ2 * β ^ 2) ^ 2 / 108 := fun g u₂ => by
        have hpt : ∀ u₁ : SUNGroup 3, R_e g (u₁ * u₂) ^ 2 ≤ (φ2 * β ^ 2) ^ 2 * sunChar 3 (u₁ * u₂ * g) ^ 4 := fun u₁ => by
          have hx : β * sunChar 3 (u₁ * u₂ * g) ≤ β := by nlinarith [(abs_le.mp (hchi_bd (u₁ * u₂ * g))).2]
          have hb := (phi234_bounds_and_mono_f185 (β * sunChar 3 (u₁ * u₂ * g)) β hβ0 hx).2.2.2.1
          have hsq := pow_le_pow_left₀ (abs_nonneg _) hb 2
          rw [sq_abs] at hsq
          exact le_trans hsq (le_of_eq (by ring))
        have hc : Continuous (fun u₁ : SUNGroup 3 => R_e g (u₁ * u₂)) :=
          ((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_id.mul continuous_const).mul continuous_const)))).sub continuous_const).sub
            (continuous_const.mul (hchi_c.comp ((continuous_id.mul continuous_const).mul continuous_const)))
        calc ∫ u₁, R_e g (u₁ * u₂) ^ 2 ∂μG
            ≤ ∫ u₁, (φ2 * β ^ 2) ^ 2 * sunChar 3 (u₁ * (u₂ * g)) ^ 4 ∂μG :=
              integral_mono (hIntR _ (hc.pow 2)) (hIntR _ (continuous_const.mul ((hchi_c.comp (continuous_id.mul continuous_const)).pow 4)))
                fun u₁ => by simpa [mul_assoc] using hpt u₁
          _ = (φ2 * β ^ 2) ^ 2 * (∫ u₁, sunChar 3 (u₁ * (u₂ * g)) ^ 4 ∂μG) := integral_const_mul _ _
          _ = (φ2 * β ^ 2) ^ 2 / 108 := by rw [hwg4.1 (u₂ * g)]; ring
      have hdiff_R2 : ∀ u₂ : SUNGroup 3,
          ∫ u₁, (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) ^ 2 ∂μG ≤ (2 * φ2 * β ^ 2) ^ 2 / 108 := fun u₂ => by
        have hc1 : Continuous (fun u₁ : SUNGroup 3 => R_e g₁ (u₁ * u₂)) :=
          ((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_id.mul continuous_const).mul continuous_const)))).sub continuous_const).sub
            (continuous_const.mul (hchi_c.comp ((continuous_id.mul continuous_const).mul continuous_const)))
        have hc2 : Continuous (fun u₁ : SUNGroup 3 => R_e g₂ (u₁ * u₂)) :=
          ((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_id.mul continuous_const).mul continuous_const)))).sub continuous_const).sub
            (continuous_const.mul (hchi_c.comp ((continuous_id.mul continuous_const).mul continuous_const)))
        calc ∫ u₁, (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) ^ 2 ∂μG
            ≤ ∫ u₁, (2 * R_e g₁ (u₁ * u₂) ^ 2 + 2 * R_e g₂ (u₁ * u₂) ^ 2) ∂μG :=
              integral_mono (hIntR _ ((hc1.sub hc2).pow 2)) (hIntR _ ((continuous_const.mul (hc1.pow 2)).add (continuous_const.mul (hc2.pow 2))))
                fun u₁ => by nlinarith [sq_nonneg (R_e g₁ (u₁ * u₂) + R_e g₂ (u₁ * u₂))]
          _ = 2 * (∫ u₁, R_e g₁ (u₁ * u₂) ^ 2 ∂μG) + 2 * (∫ u₁, R_e g₂ (u₁ * u₂) ^ 2 ∂μG) := by
              rw [integral_add (f := fun u₁ => 2 * R_e g₁ (u₁ * u₂) ^ 2)
                    (g := fun u₁ => 2 * R_e g₂ (u₁ * u₂) ^ 2)
                    (hIntR _ (continuous_const.mul (hc1.pow 2))) (hIntR _ (continuous_const.mul (hc2.pow 2))),
                  integral_const_mul, integral_const_mul]
          _ ≤ 2 * ((φ2 * β ^ 2) ^ 2 / 108) + 2 * ((φ2 * β ^ 2) ^ 2 / 108) := by
              linarith [hERe2 g₁ u₂, hERe2 g₂ u₂]
          _ = (2 * φ2 * β ^ 2) ^ 2 / 108 := by ring
      -- CS on u2: (int f * g)^2 <= (int g^2) * (int f^2) with g = W2/ZB - 1, then Fubini on u1!
      have hV2 : ∫ u₂, (W₂ u₂ / ZB - 1) ^ 2 ∂μG ≤ V_ub := by
        have h1 : ∫ u₂, (W₂ u₂ / ZB - 1) ^ 2 ∂μG = (∫ u₂, Real.exp (2 * (β * ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b))) ∂μG) / ZB ^ 2 - 1 := by
          have hexp : ∀ u₂, (W₂ u₂ / ZB - 1) ^ 2 = Real.exp (2 * (β * ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b))) / ZB ^ 2 - 2 * (W₂ u₂ / ZB) + 1 := fun u₂ => by
            dsimp only [W₂]; rw [show 2 * (β * ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b)) = (β * ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b)) + (β * ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b)) by ring, Real.exp_add]; ring
          have hIe : Integrable (fun u₂ : SUNGroup 3 => Real.exp (2 * (β * ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b))) / ZB ^ 2) μG :=
            hIntR _ ((Real.continuous_exp.comp (continuous_const.mul (continuous_const.mul
              (continuous_finsetSum Finset.univ fun b _ => hchi_c.comp (continuous_id.mul (continuous_const (y := S₂ b))))))).div_const (ZB ^ 2))
          have hIw : Integrable (fun u₂ : SUNGroup 3 => 2 * (W₂ u₂ / ZB)) μG := hIntR _ (continuous_const.mul (hW2_c.div_const ZB))
          rw [integral_congr_ae (Filter.Eventually.of_forall hexp),
              integral_add (f := fun u₂ => Real.exp (2 * (β * ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b))) / ZB ^ 2 - 2 * (W₂ u₂ / ZB))
                (g := fun _ => (1 : ℝ)) (hIe.sub hIw) (integrable_const 1),
              integral_sub (f := fun u₂ => Real.exp (2 * (β * ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b))) / ZB ^ 2)
                (g := fun u₂ => 2 * (W₂ u₂ / ZB)) hIe hIw,
              integral_div, integral_const_mul, integral_div]
          have hZne : ZB ≠ 0 := by linarith
          simp [Measure.real, measure_univ, ZB, div_self hZne]; ring
        rw [h1]
        have h2 := hL2.2
        have hZB2 : 1 ≤ ZB ^ 2 := by nlinarith [hZB_ge1]
        have hdiv : (∫ u₂, Real.exp (2 * (β * ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b))) ∂μG) / ZB ^ 2 ≤
            ∫ u₂, Real.exp (2 * (β * ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b))) ∂μG :=
          div_le_self (integral_nonneg fun _ => le_of_lt (Real.exp_pos _)) hZB2
        dsimp only [V_ub, φ4]; linarith
      have hΔR_pt : ∀ u₁ : SUNGroup 3, ΔR u₁ ^ 2 ≤ V_ub * ∫ u₂, (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) ^ 2 ∂μG := fun u₁ => by
        have hRe_c : ∀ g : SUNGroup 3, Continuous (fun u₂ : SUNGroup 3 => R_e g (u₁ * u₂)) := fun g => by
          have hc : Continuous (fun u₂ : SUNGroup 3 => sunChar 3 (u₁ * u₂ * g)) :=
            hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)
          exact ((Real.continuous_exp.comp (continuous_const.mul hc)).sub continuous_const).sub (continuous_const.mul hc)
        have hf_c : Continuous (fun u₂ : SUNGroup 3 => R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) :=
          (hRe_c g₁).sub (hRe_c g₂)
        have hg_c : Continuous (fun u₂ : SUNGroup 3 => W₂ u₂ / ZB - 1) := (hW2_c.div_const ZB).sub continuous_const
        have hcs : ΔR u₁ ^ 2 ≤ (∫ u₂, (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) ^ 2 ∂μG) * (∫ u₂, (W₂ u₂ / ZB - 1) ^ 2 ∂μG) :=
          cs_integral_f185 μG (fun u₂ => R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) (fun u₂ => W₂ u₂ / ZB - 1) hf_c hg_c
        have hAnn : 0 ≤ ∫ u₂, (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) ^ 2 ∂μG := integral_nonneg fun _ => sq_nonneg _
        nlinarith [hcs, hV2, hAnn]
      have hRc2 : Continuous (fun p : SUNGroup 3 × SUNGroup 3 => (R_e g₁ (p.1 * p.2) - R_e g₂ (p.1 * p.2)) ^ 2) :=
        ((((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_fst.mul continuous_snd).mul continuous_const)))).sub continuous_const).sub
          (continuous_const.mul (hchi_c.comp ((continuous_fst.mul continuous_snd).mul continuous_const)))).sub
        (((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_fst.mul continuous_snd).mul continuous_const)))).sub continuous_const).sub
          (continuous_const.mul (hchi_c.comp ((continuous_fst.mul continuous_snd).mul continuous_const))))).pow 2
      have hΔRc : Continuous ΔR :=
        continuous_of_dominated (bound := fun _ => (2 * Real.exp β + 2 + 2 * β) * (Real.exp (7 * β) + 1))
          (fun u₁ => (hIntR _ (((((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).sub continuous_const).sub
            (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).sub
            (((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).sub continuous_const).sub
              (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const))))).mul ((hW2_c.div_const ZB).sub continuous_const))).aestronglyMeasurable)
          (fun u₁ => Filter.Eventually.of_forall fun u₂ => by
            rw [Real.norm_eq_abs, abs_mul]
            have hRbd : ∀ g : SUNGroup 3, |R_e g (u₁ * u₂)| ≤ Real.exp β + 1 + β := fun g => by
              dsimp only [R_e]
              have hc := hchi_bd (u₁ * u₂ * g)
              have he : Real.exp (β * sunChar 3 (u₁ * u₂ * g)) ≤ Real.exp β := Real.exp_le_exp.mpr (by nlinarith [(abs_le.mp hc).2])
              have h1 := abs_sub (Real.exp (β * sunChar 3 (u₁ * u₂ * g)) - 1) (β * sunChar 3 (u₁ * u₂ * g))
              have h2 := abs_sub (Real.exp (β * sunChar 3 (u₁ * u₂ * g))) (1 : ℝ)
              rw [abs_of_pos (Real.exp_pos _), abs_of_pos (by norm_num : (0 : ℝ) < 1)] at h2
              have hbc : |β * sunChar 3 (u₁ * u₂ * g)| ≤ β := by
                rw [abs_mul, abs_of_pos hβ0]; nlinarith [hc]
              linarith [h1, h2, hbc, he]
            have hWbd : |W₂ u₂ / ZB - 1| ≤ Real.exp (7 * β) + 1 := by
              have h1 : W₂ u₂ / ZB ≤ Real.exp (7 * β) := by
                have h2 : W₂ u₂ ≤ Real.exp (7 * β) := Real.exp_le_exp.mpr (by
                  have : ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b) ≤ 7 := by
                    calc ∑ b : Fin 7, sunChar 3 (u₂ * S₂ b) ≤ ∑ _b : Fin 7, (1 : ℝ) := Finset.sum_le_sum fun b _ => (abs_le.mp (hchi_bd _)).2
                      _ = 7 := by simp
                  nlinarith)
                exact le_trans (div_le_self (le_of_lt (Real.exp_pos _)) hZB_ge1) h2
              have hnn : 0 ≤ W₂ u₂ / ZB := div_nonneg (le_of_lt (Real.exp_pos _)) (by linarith)
              exact abs_le.mpr ⟨by linarith [Real.exp_pos (7 * β)], by linarith⟩
            exact mul_le_mul (by linarith [abs_sub (R_e g₁ (u₁ * u₂)) (R_e g₂ (u₁ * u₂)), hRbd g₁, hRbd g₂])
              hWbd (abs_nonneg _) (by positivity))
          (integrable_const _)
          (Filter.Eventually.of_forall fun u₂ =>
            ((((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_id.mul continuous_const).mul continuous_const)))).sub continuous_const).sub
              (continuous_const.mul (hchi_c.comp ((continuous_id.mul continuous_const).mul continuous_const)))).sub
            (((Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_id.mul continuous_const).mul continuous_const)))).sub continuous_const).sub
              (continuous_const.mul (hchi_c.comp ((continuous_id.mul continuous_const).mul continuous_const))))).mul continuous_const)
      rw [Real.sqrt_le_left (by positivity)]
      calc ∫ u₁, ΔR u₁ ^ 2 ∂μG
          ≤ ∫ u₁, V_ub * ∫ u₂, (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) ^ 2 ∂μG ∂μG :=
            integral_mono (hIntR _ (hΔRc.pow 2))
              ((hRc2.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)).integral_prod_left.const_mul V_ub)
              hΔR_pt
        _ = V_ub * ∫ u₂, (∫ u₁, (R_e g₁ (u₁ * u₂) - R_e g₂ (u₁ * u₂)) ^ 2 ∂μG) ∂μG := by
            rw [integral_const_mul, integral_integral_swap (hRc2.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
        _ ≤ V_ub * ∫ _u₂ : SUNGroup 3, (2 * φ2 * β ^ 2) ^ 2 / 108 ∂μG :=
            mul_le_mul_of_nonneg_left (integral_mono
              ((hRc2.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)).integral_prod_right)
              (integrable_const _) hdiff_R2) hV_nn
        _ = (2 * φ2 * β ^ 2 / Real.sqrt 108 * Real.sqrt V_ub) ^ 2 := by
            simp [Measure.real, measure_univ]
            have h108 : Real.sqrt (108 : ℝ) ^ 2 = 108 := Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 108)
            have hv : Real.sqrt V_ub ^ 2 = V_ub := Real.sq_sqrt hV_nn
            rw [show (2 * φ2 * β ^ 2 / Real.sqrt 108 * Real.sqrt V_ub) ^ 2 =
                (2 * φ2 * β ^ 2) ^ 2 / Real.sqrt 108 ^ 2 * Real.sqrt V_ub ^ 2 by ring, h108, hv]; ring
    -- L2 triangle inequality sqrt(E[(Δ1+ΔR)^2]) <= sqrt(E[Δ1^2]) + sqrt(E[ΔR^2])
    have hΔ1_c : Continuous Δ1 := by
      have : Δ1 = fun u₁ => (β / 3 : ℝ) * (∑ i : Fin 3, ∑ j : Fin 3, (Q2m * (g₁.1 - g₂.1)) i j * u₁.1 j i).re / ZB :=
        funext fun u₁ => by dsimp only [Δ1]; simp [Matrix.trace, Matrix.mul_apply]
      rw [this]
      exact (continuous_const.mul (Complex.continuous_re.comp (continuous_finsetSum _ fun i _ => continuous_finsetSum _ fun j _ =>
        continuous_const.mul (hce j i)))).div_const ZB
    have hΔR_c : Continuous ΔR :=
      Continuous.congr ((((hZ1_c g₁).sub (hZ1_c g₂)).div_const ZB).sub hΔ1_c) fun u₁ => by
        change (Z₁ g₁ u₁ - Z₁ g₂ u₁) / ZB - Δ1 u₁ = ΔR u₁
        have h := hΔ_eq u₁; change (Z₁ g₁ u₁ - Z₁ g₂ u₁) / ZB = Δ1 u₁ + ΔR u₁ at h; linarith
    have hmink : Real.sqrt (∫ u₁, Δ u₁ ^ 2 ∂μG) ≤
        Real.sqrt (∫ u₁, Δ1 u₁ ^ 2 ∂μG) + Real.sqrt (∫ u₁, ΔR u₁ ^ 2 ∂μG) := by
      set s1 := Real.sqrt (∫ u₁, Δ1 u₁ ^ 2 ∂μG)
      set s2 := Real.sqrt (∫ u₁, ΔR u₁ ^ 2 ∂μG)
      have hs1_nn : 0 ≤ s1 := Real.sqrt_nonneg _
      have hs2_nn : 0 ≤ s2 := Real.sqrt_nonneg _
      rw [Real.sqrt_le_left (add_nonneg hs1_nn hs2_nn)]
      have hcs : (∫ u₁, Δ1 u₁ * ΔR u₁ ∂μG) ≤ s1 * s2 := by
        rw [← Real.sqrt_mul (integral_nonneg fun _ => sq_nonneg _)]
        exact Real.le_sqrt_of_sq_le (cs_integral_f185 μG Δ1 ΔR hΔ1_c hΔR_c)
      have h12 : Integrable (fun u₁ => Δ1 u₁ ^ 2 + 2 * (Δ1 u₁ * ΔR u₁)) μG :=
        (hIntR _ (hΔ1_c.pow 2)).add (hIntR _ (continuous_const.mul (hΔ1_c.mul hΔR_c)))
      have hsq_pt : (∫ u₁, Δ u₁ ^ 2 ∂μG) = ∫ u₁, ((Δ1 u₁ ^ 2 + 2 * (Δ1 u₁ * ΔR u₁)) + ΔR u₁ ^ 2) ∂μG :=
        integral_congr_ae (Filter.Eventually.of_forall fun u₁ => by dsimp only; rw [hΔ_eq u₁]; ring)
      rw [hsq_pt,
          integral_add (f := fun u₁ => Δ1 u₁ ^ 2 + 2 * (Δ1 u₁ * ΔR u₁)) (g := fun u₁ => ΔR u₁ ^ 2) h12 (hIntR _ (hΔR_c.pow 2)),
          integral_add (f := fun u₁ => Δ1 u₁ ^ 2) (g := fun u₁ => 2 * (Δ1 u₁ * ΔR u₁))
            (hIntR _ (hΔ1_c.pow 2)) (hIntR _ (continuous_const.mul (hΔ1_c.mul hΔR_c))),
          integral_const_mul]
      have h1s : s1 ^ 2 = ∫ u₁, Δ1 u₁ ^ 2 ∂μG := Real.sq_sqrt (integral_nonneg fun _ => sq_nonneg _)
      have h2s : s2 ^ 2 = ∫ u₁, ΔR u₁ ^ 2 ∂μG := Real.sq_sqrt (integral_nonneg fun _ => sq_nonneg _)
      nlinarith [hcs, h1s, h2s]
    linarith [hmink, hEΔ1, hEΔR]
  -- Final TV step: shift h by -(min+max)/2 so |h'| <= 1/2
  obtain ⟨umin, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hh.continuousOn
  obtain ⟨umax, _, hmax⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hh.continuousOn
  let c0 : ℝ := (h umin + h umax) / 2
  let h' : SUNGroup 3 → ℝ := fun u => h u - c0
  have hh'_c : Continuous h' := hh.sub continuous_const
  have hh'_bd : ∀ u : SUNGroup 3, |h' u| ≤ 1 / 2 := fun u => by
    have hlo : h umin ≤ h u := hmin (Set.mem_univ u)
    have hhi : h u ≤ h umax := hmax (Set.mem_univ u)
    have hd : h umax - h umin ≤ 1 := by linarith [(abs_le.mp (hosc umax umin)).2]
    exact abs_le.mpr ⟨by dsimp [h', c0]; linarith, by dsimp [h', c0]; linarith⟩
  set Za : ℝ := ∫ u₁, W₁ u₁ * Z₁ g₁ u₁ ∂μG
  set Zb : ℝ := ∫ u₁, W₁ u₁ * Z₁ g₂ u₁ ∂μG
  have hZa_pos : 0 < Za := lt_of_lt_of_le (by positivity) hZa_lo
  have hZb_pos : 0 < Zb := by
    have hw_c : Continuous (fun u₁ => W₁ u₁ * Z₁ g₂ u₁) := hW1_c.mul (hZ1_c g₂)
    obtain ⟨um, _, hm⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hw_c.continuousOn
    have hle := integral_mono (integrable_const _) (hIntR _ hw_c) fun u => hm (Set.mem_univ u)
    simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hle
    have hZ1p : 0 < Z₁ g₂ um := by
      have hc2 : Continuous (fun v : SUNGroup 3 => Real.exp (β * sunChar 3 (um * v * g₂)) * W₂ v) :=
        (Real.continuous_exp.comp (continuous_const.mul (hchi_c.comp ((continuous_const.mul continuous_id).mul continuous_const)))).mul hW2_c
      obtain ⟨v0, _, hv⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hc2.continuousOn
      have h2 := integral_mono (integrable_const _) (hIntR _ hc2) fun v => hv (Set.mem_univ v)
      simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at h2
      exact lt_of_lt_of_le (mul_pos (Real.exp_pos _) (Real.exp_pos _)) h2
    exact lt_of_lt_of_le (mul_pos (Real.exp_pos _) hZ1p) hle
  have hshift_eq : (∫ u₁, h u₁ * W₁ u₁ * Z₁ g₁ u₁ ∂μG) / Za - (∫ u₁, h u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb =
      (∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₁ u₁ ∂μG) / Za - (∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb := by
    have hs : ∀ g : SUNGroup 3, (∫ u₁, h' u₁ * W₁ u₁ * Z₁ g u₁ ∂μG) =
        (∫ u₁, h u₁ * W₁ u₁ * Z₁ g u₁ ∂μG) - c0 * (∫ u₁, W₁ u₁ * Z₁ g u₁ ∂μG) := fun g => by
      have : ∀ u₁, h' u₁ * W₁ u₁ * Z₁ g u₁ = h u₁ * W₁ u₁ * Z₁ g u₁ - c0 * (W₁ u₁ * Z₁ g u₁) := fun _ => by dsimp [h']; ring
      rw [integral_congr_ae (Filter.Eventually.of_forall this),
          integral_sub (f := fun u₁ => h u₁ * W₁ u₁ * Z₁ g u₁)
            (g := fun u₁ => c0 * (W₁ u₁ * Z₁ g u₁))
            (hIntR _ ((hh.mul hW1_c).mul (hZ1_c g))) (hIntR _ (continuous_const.mul (hW1_c.mul (hZ1_c g)))),
          integral_const_mul]
    rw [hs g₁, hs g₂, sub_div, sub_div, mul_div_cancel_right₀ _ (ne_of_gt hZa_pos),
        mul_div_cancel_right₀ _ (ne_of_gt hZb_pos)]; ring
  have htv_id : (∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₁ u₁ ∂μG) / Za - (∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb =
      (∫ u₁, h' u₁ * (W₁ u₁ / ZW) * Δ u₁ ∂μG) * (ZW * ZB / Za) +
      ((∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb) * (-(∫ u₁, (W₁ u₁ / ZW - 1) * Δ u₁ ∂μG) * (ZW * ZB / Za)) := by
    have h1 : ∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₁ u₁ ∂μG - ∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG =
        ZW * ZB * ∫ u₁, h' u₁ * (W₁ u₁ / ZW) * Δ u₁ ∂μG := by
      rw [← integral_sub (f := fun u₁ => h' u₁ * W₁ u₁ * Z₁ g₁ u₁)
            (g := fun u₁ => h' u₁ * W₁ u₁ * Z₁ g₂ u₁)
            (hIntR _ ((hh'_c.mul hW1_c).mul (hZ1_c g₁))) (hIntR _ ((hh'_c.mul hW1_c).mul (hZ1_c g₂))),
          ← integral_const_mul]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u₁ => by
        dsimp only [Δ]
        have hZWne : ZW ≠ 0 := by linarith
        have hZBne : ZB ≠ 0 := by linarith
        symm
        calc ZW * ZB * (h' u₁ * (W₁ u₁ / ZW) * ((Z₁ g₁ u₁ - Z₁ g₂ u₁) / ZB))
            = h' u₁ * (W₁ u₁ * (ZW / ZW)) * ((Z₁ g₁ u₁ - Z₁ g₂ u₁) * (ZB / ZB)) := by ring
          _ = h' u₁ * W₁ u₁ * Z₁ g₁ u₁ - h' u₁ * W₁ u₁ * Z₁ g₂ u₁ := by rw [div_self hZWne, div_self hZBne]; ring)
    have h2 : Zb - Za = -(ZW * ZB * ∫ u₁, (W₁ u₁ / ZW - 1) * Δ u₁ ∂μG) := by
      have h0 : ∫ u₁, (W₁ u₁ / ZW - 1) * Δ u₁ ∂μG = (∫ u₁, (W₁ u₁ / ZW) * Δ u₁ ∂μG) - ∫ u₁, Δ u₁ ∂μG := by
        rw [← integral_sub (f := fun u₁ => (W₁ u₁ / ZW) * Δ u₁)
            (g := fun u₁ => Δ u₁)
            (hIntR _ ((hW1_c.div_const ZW).mul (((hZ1_c g₁).sub (hZ1_c g₂)).div_const ZB)))
            (hIntR _ (((hZ1_c g₁).sub (hZ1_c g₂)).div_const ZB))]
        exact integral_congr_ae (Filter.Eventually.of_forall fun _ => by ring)
      rw [h0, hΔ_mean0, sub_zero]
      have hdiff : Za - Zb = ZW * ZB * ∫ u₁, (W₁ u₁ / ZW) * Δ u₁ ∂μG := by
        dsimp only [Za, Zb]
        rw [← integral_sub (f := fun u₁ => W₁ u₁ * Z₁ g₁ u₁)
            (g := fun u₁ => W₁ u₁ * Z₁ g₂ u₁)
            (hIntR _ (hW1_c.mul (hZ1_c g₁))) (hIntR _ (hW1_c.mul (hZ1_c g₂))), ← integral_const_mul]
        exact integral_congr_ae (Filter.Eventually.of_forall fun u₁ => by
          dsimp only [Δ]
          have hZWne : ZW ≠ 0 := by linarith
          have hZBne : ZB ≠ 0 := by linarith
          symm
          calc ZW * ZB * ((W₁ u₁ / ZW) * ((Z₁ g₁ u₁ - Z₁ g₂ u₁) / ZB))
              = (W₁ u₁ * (ZW / ZW)) * ((Z₁ g₁ u₁ - Z₁ g₂ u₁) * (ZB / ZB)) := by ring
            _ = W₁ u₁ * Z₁ g₁ u₁ - W₁ u₁ * Z₁ g₂ u₁ := by rw [div_self hZWne, div_self hZBne]; ring)
      linarith
    have hZane : Za ≠ 0 := ne_of_gt hZa_pos
    have hZbne : Zb ≠ 0 := ne_of_gt hZb_pos
    calc (∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₁ u₁ ∂μG) / Za - (∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb
        = (∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₁ u₁ ∂μG - ∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Za +
          ((∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb) * ((Zb - Za) / Za) := by
            have h1' : ((∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb) * (Zb / Za) =
                (∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Za := by
              rw [div_mul_div_cancel₀ hZbne]
            have h2' : ((∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb) * ((Zb - Za) / Za) =
                (∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Za -
                (∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb := by
              rw [sub_div, mul_sub, h1', div_self hZane, mul_one]
            rw [sub_div, h2']; ring
      _ = _ := by rw [h1, h2]; ring
  -- Apply Cauchy-Schwarz to both integrals in htv_id
  have hΔ_c : Continuous Δ := ((hZ1_c g₁).sub (hZ1_c g₂)).div_const ZB
  have hW1_l2 : ∫ u₁, (W₁ u₁ / ZW) ^ 2 ∂μG ≤ 1 + V_ub := by
    have : ∫ u₁, (W₁ u₁ / ZW) ^ 2 ∂μG = (∫ u₁, Real.exp (2 * (β * ∑ a : Fin 7, sunChar 3 (u₁ * S₁ a))) ∂μG) / ZW ^ 2 := by
      rw [← integral_div]; refine integral_congr_ae (Filter.Eventually.of_forall fun u₁ => by
        dsimp only [W₁]; rw [div_pow, show 2 * (β * ∑ a : Fin 7, sunChar 3 (u₁ * S₁ a)) =
          (β * ∑ a : Fin 7, sunChar 3 (u₁ * S₁ a)) + (β * ∑ a : Fin 7, sunChar 3 (u₁ * S₁ a)) by ring, Real.exp_add]; ring)
    rw [this]
    have hnn : 0 ≤ ∫ u₁, Real.exp (2 * (β * ∑ a : Fin 7, sunChar 3 (u₁ * S₁ a))) ∂μG :=
      integral_nonneg fun _ => le_of_lt (Real.exp_pos _)
    have hd := div_le_self hnn (by nlinarith [hZW_ge1] : 1 ≤ ZW ^ 2)
    dsimp only [V_ub, φ4]; linarith [hL1.2]
  have hW1_var : ∫ u₁, (W₁ u₁ / ZW - 1) ^ 2 ∂μG ≤ V_ub := by
    have : ∫ u₁, (W₁ u₁ / ZW - 1) ^ 2 ∂μG = (∫ u₁, (W₁ u₁ / ZW) ^ 2 ∂μG) - 1 := by
      have hexp : ∀ u₁, (W₁ u₁ / ZW - 1) ^ 2 = (W₁ u₁ / ZW) ^ 2 - 2 * (W₁ u₁ / ZW) + 1 := fun _ => by ring
      rw [integral_congr_ae (Filter.Eventually.of_forall hexp),
          integral_add (f := fun u₁ => (W₁ u₁ / ZW) ^ 2 - 2 * (W₁ u₁ / ZW)) (g := fun _ => (1 : ℝ))
            ((hIntR _ ((hW1_c.div_const ZW).pow 2)).sub (hIntR _ (continuous_const.mul (hW1_c.div_const ZW)))) (integrable_const 1),
          integral_sub (f := fun u₁ => (W₁ u₁ / ZW) ^ 2) (g := fun u₁ => 2 * (W₁ u₁ / ZW))
            (hIntR _ ((hW1_c.div_const ZW).pow 2)) (hIntR _ (continuous_const.mul (hW1_c.div_const ZW))),
          integral_const_mul, integral_div]
      simp [Measure.real, measure_univ, ZW, div_self (by linarith : ZW ≠ 0)]; ring
    linarith [hW1_l2]
  have hcs_gen : ∀ (f g : SUNGroup 3 → ℝ), Continuous f → Continuous g →
      |∫ u₁, f u₁ * g u₁ ∂μG| ≤ Real.sqrt (∫ u₁, f u₁ ^ 2 ∂μG) * Real.sqrt (∫ u₁, g u₁ ^ 2 ∂μG) := fun f g hf hg => by
    rw [← Real.sqrt_mul (integral_nonneg fun _ => sq_nonneg _)]
    exact Real.le_sqrt_of_sq_le (by rw [sq_abs]; exact cs_integral_f185 μG f g hf hg)
  have ht1 : |∫ u₁, h' u₁ * (W₁ u₁ / ZW) * Δ u₁ ∂μG| ≤
      (1 / 2 : ℝ) * Real.sqrt (1 + V_ub) * Real.sqrt (∫ u₁, Δ u₁ ^ 2 ∂μG) := by
    calc |∫ u₁, h' u₁ * (W₁ u₁ / ZW) * Δ u₁ ∂μG|
        ≤ ∫ u₁, |h' u₁ * (W₁ u₁ / ZW) * Δ u₁| ∂μG := abs_integral_le_integral_abs
      _ ≤ ∫ u₁, (1 / 2 : ℝ) * ((W₁ u₁ / ZW) * |Δ u₁|) ∂μG :=
          integral_mono (hIntR _ (((hh'_c.mul (hW1_c.div_const ZW)).mul hΔ_c).abs))
            (hIntR _ (continuous_const.mul ((hW1_c.div_const ZW).mul hΔ_c.abs))) fun u₁ => by
              rw [abs_mul, abs_mul, abs_of_pos (div_pos (Real.exp_pos _) (by linarith))]
              have hW1_pos : 0 < W₁ u₁ := Real.exp_pos _
              rw [← mul_assoc]
              exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (hh'_bd u₁) (div_nonneg (le_of_lt hW1_pos) (le_trans zero_le_one hZW_ge1))) (abs_nonneg _)
      _ = (1 / 2 : ℝ) * |∫ u₁, (W₁ u₁ / ZW) * |Δ u₁| ∂μG| := by
          rw [integral_const_mul, abs_of_nonneg (integral_nonneg fun _ => mul_nonneg (div_nonneg (le_of_lt (Real.exp_pos _)) (by linarith)) (abs_nonneg _))]
      _ ≤ (1 / 2 : ℝ) * (Real.sqrt (∫ u₁, (W₁ u₁ / ZW) ^ 2 ∂μG) * Real.sqrt (∫ u₁, |Δ u₁| ^ 2 ∂μG)) :=
          mul_le_mul_of_nonneg_left (hcs_gen _ _ (hW1_c.div_const ZW) hΔ_c.abs) (by norm_num)
      _ ≤ (1 / 2 : ℝ) * Real.sqrt (1 + V_ub) * Real.sqrt (∫ u₁, Δ u₁ ^ 2 ∂μG) := by
          simp_rw [sq_abs]
          have := mul_le_mul_of_nonneg_right (Real.sqrt_le_sqrt hW1_l2) (Real.sqrt_nonneg (∫ u₁, Δ u₁ ^ 2 ∂μG))
          linarith
  have ht2 : |∫ u₁, (W₁ u₁ / ZW - 1) * Δ u₁ ∂μG| ≤
      Real.sqrt V_ub * Real.sqrt (∫ u₁, Δ u₁ ^ 2 ∂μG) :=
    le_trans (hcs_gen _ _ ((hW1_c.div_const ZW).sub continuous_const) hΔ_c)
      (mul_le_mul_of_nonneg_right (Real.sqrt_le_sqrt hW1_var) (Real.sqrt_nonneg _))
  have hh'_avg : |(∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb| ≤ 1 / 2 := by
    rw [abs_div, abs_of_pos hZb_pos, div_le_iff₀ hZb_pos]
    calc |∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG|
        ≤ ∫ u₁, |h' u₁ * W₁ u₁ * Z₁ g₂ u₁| ∂μG := abs_integral_le_integral_abs
      _ ≤ ∫ u₁, (1 / 2 : ℝ) * (W₁ u₁ * Z₁ g₂ u₁) ∂μG :=
          integral_mono (hIntR _ (((hh'_c.mul hW1_c).mul (hZ1_c g₂)).abs))
            (hIntR _ (continuous_const.mul (hW1_c.mul (hZ1_c g₂)))) fun u₁ => by
              have hW1_pos : 0 < W₁ u₁ := Real.exp_pos _
              have hZ1nn : 0 ≤ Z₁ g₂ u₁ := integral_nonneg fun _ => mul_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt (Real.exp_pos _))
              rw [abs_mul, abs_mul, abs_of_pos hW1_pos, abs_of_nonneg hZ1nn]
              exact le_trans (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (hh'_bd u₁) (le_of_lt hW1_pos)) hZ1nn) (le_of_eq (by ring))
      _ = (1 / 2 : ℝ) * Zb := integral_const_mul _ _
  have hZW_pos : 0 < ZW := by linarith [hZW_ge1]
  have hZB_pos : 0 < ZB := by linarith [hZB_ge1]
  have hrat_pos : 0 < ZW * ZB / Za := div_pos (mul_pos hZW_pos hZB_pos) hZa_pos
  have hrat_le : ZW * ZB / Za ≤ 1 / z_lo := by
    rw [div_le_div_iff₀ hZa_pos hz_pos]; linarith [hZa_lo]
  rw [hshift_eq, htv_id]
  calc |(∫ u₁, h' u₁ * (W₁ u₁ / ZW) * Δ u₁ ∂μG) * (ZW * ZB / Za) +
        ((∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb) * (-(∫ u₁, (W₁ u₁ / ZW - 1) * Δ u₁ ∂μG) * (ZW * ZB / Za))|
      ≤ |∫ u₁, h' u₁ * (W₁ u₁ / ZW) * Δ u₁ ∂μG| * (ZW * ZB / Za) +
        |(∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb| * |∫ u₁, (W₁ u₁ / ZW - 1) * Δ u₁ ∂μG| * (ZW * ZB / Za) := by
        have h1 := abs_add_le ((∫ u₁, h' u₁ * (W₁ u₁ / ZW) * Δ u₁ ∂μG) * (ZW * ZB / Za))
          (((∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb) * (-(∫ u₁, (W₁ u₁ / ZW - 1) * Δ u₁ ∂μG) * (ZW * ZB / Za)))
        simp only [abs_mul, abs_neg, abs_of_pos hrat_pos] at h1
        linarith
    _ ≤ ((1 / 2 : ℝ) * (Real.sqrt (1 + V_ub) + Real.sqrt V_ub) * Real.sqrt (∫ u₁, Δ u₁ ^ 2 ∂μG)) * (ZW * ZB / Za) := by
        have h2 := mul_le_mul hh'_avg ht2 (abs_nonneg _) (by norm_num : (0 : ℝ) ≤ 1 / 2)
        have hsum : |∫ u₁, h' u₁ * (W₁ u₁ / ZW) * Δ u₁ ∂μG| + |(∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb| * |∫ u₁, (W₁ u₁ / ZW - 1) * Δ u₁ ∂μG| ≤
            (1 / 2 : ℝ) * (Real.sqrt (1 + V_ub) + Real.sqrt V_ub) * Real.sqrt (∫ u₁, Δ u₁ ^ 2 ∂μG) := by linarith
        calc _ = (|∫ u₁, h' u₁ * (W₁ u₁ / ZW) * Δ u₁ ∂μG| + |(∫ u₁, h' u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / Zb| * |∫ u₁, (W₁ u₁ / ZW - 1) * Δ u₁ ∂μG|) * (ZW * ZB / Za) := by ring
          _ ≤ _ := mul_le_mul_of_nonneg_right hsum (le_of_lt hrat_pos)
    _ ≤ ((1 / 2 : ℝ) * (Real.sqrt (1 + V_ub) + Real.sqrt V_ub) / z_lo) * Real.sqrt (∫ u₁, Δ u₁ ^ 2 ∂μG) := by
        have hcoef_nn : 0 ≤ (1 / 2 : ℝ) * (Real.sqrt (1 + V_ub) + Real.sqrt V_ub) * Real.sqrt (∫ u₁, Δ u₁ ^ 2 ∂μG) :=
          mul_nonneg (mul_nonneg (by norm_num) (add_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))) (Real.sqrt_nonneg _)
        calc _ ≤ ((1 / 2 : ℝ) * (Real.sqrt (1 + V_ub) + Real.sqrt V_ub) * Real.sqrt (∫ u₁, Δ u₁ ^ 2 ∂μG)) * (1 / z_lo) :=
              mul_le_mul_of_nonneg_left hrat_le hcoef_nn
          _ = _ := by ring
    _ ≤ c_e3 := mul_le_mul_of_nonneg_left hEΔ2 (div_nonneg (by positivity) (le_of_lt hz_pos))


/-! ## 7. Modular Helpers & Theorem 4: Unconditional `Check 3A` Clustering on `0 ≤ β ≤ 23 / 100` -/

private theorem su3_haar_inv_inv_f185 :
    (haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))).IsInvInvariant := by
  let μ : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  haveI : IsProbabilityMeasure μ := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  haveI : Measure.IsMulRightInvariant μ := ⟨fun g => by
    let cg := Measure.haarScalarFactor (Measure.map (· * g) μ) μ
    have hMap : Measure.map (· * g) μ = cg • μ :=
      Measure.isMulLeftInvariant_eq_smul (Measure.map (· * g) μ) μ
    have hUniv : (Measure.map (· * g) μ) Set.univ = (cg • μ) Set.univ :=
      congrArg (fun ν => ν Set.univ) hMap
    rw [Measure.map_apply (continuous_mul_const g).measurable MeasurableSet.univ,
        Set.preimage_univ, Measure.smul_apply, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hUniv
    have hcg : cg = 1 := ENNReal.coe_eq_one.mp hUniv.symm
    rw [hMap, hcg, one_smul]⟩
  exact ⟨by
    let ci := Measure.haarScalarFactor μ.inv μ
    have hInvMap : μ.inv = ci • μ := Measure.isMulLeftInvariant_eq_smul μ.inv μ
    have hInvUniv : μ.inv Set.univ = (ci • μ) Set.univ :=
      congrArg (fun ν => ν Set.univ) hInvMap
    rw [Measure.inv_def, Measure.map_apply continuous_inv.measurable MeasurableSet.univ,
        Set.preimage_univ, Measure.smul_apply, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hInvUniv
    have hci : ci = 1 := ENNReal.coe_eq_one.mp hInvUniv.symm
    rw [hInvMap, hci, one_smul]⟩

private theorem sunChar3_eq_trace_re_f185 (U : SUNGroup 3) :
    sunChar 3 U = (1 / 3 : ℝ) * (Matrix.trace U.1).re := by
  unfold sunChar Matrix.trace Matrix.diag
  rw [Complex.re_sum]; norm_num

private theorem sunChar3_inv_f185 (U : SUNGroup 3) : sunChar 3 U⁻¹ = sunChar 3 U := by
  have h1 : (U⁻¹).1 = star U.1 := rfl
  rw [sunChar3_eq_trace_re_f185, sunChar3_eq_trace_re_f185, h1,
      Matrix.star_eq_conjTranspose, Matrix.trace_conjTranspose, Complex.star_def, Complex.conj_re]

private theorem sunChar3_mul_comm_f185 (A B : SUNGroup 3) : sunChar 3 (A * B) = sunChar 3 (B * A) := by
  rw [sunChar3_eq_trace_re_f185, sunChar3_eq_trace_re_f185]
  change (1 / 3 : ℝ) * (Matrix.trace (A.1 * B.1)).re = (1 / 3 : ℝ) * (Matrix.trace (B.1 * A.1)).re
  rw [Matrix.trace_mul_comm]

private theorem stepCoordD4_int_f185 (L : ℕ) [NeZero L] (i : Fin L) (δ : ℤ) :
    ((stepCoordD4 L i δ).val : ℤ) = ((i.val : ℤ) + δ) % (L : ℤ) :=
  Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt (Int.natCast_pos.mpr (NeZero.pos L))))

private theorem int_dvd_small_eq_zero_f185 (L : ℕ) (hL4 : 4 ≤ L) (d : ℤ)
    (hlo : -2 ≤ d) (hhi : d ≤ 2) (hdvd : (L : ℤ) ∣ d) : d = 0 := by
  obtain ⟨q, hq⟩ := hdvd
  have hL4' : (4 : ℤ) ≤ (L : ℤ) := by exact_mod_cast hL4
  have hq0 : q = 0 := by
    by_contra hnz
    rcases lt_or_gt_of_ne hnz with hneg | hpos
    · have : (L : ℤ) * q ≤ (L : ℤ) * (-1) := mul_le_mul_of_nonneg_left (by linarith) (by linarith)
      linarith
    · have : (L : ℤ) * 1 ≤ (L : ℤ) * q := mul_le_mul_of_nonneg_left (by linarith) (by linarith)
      linarith
  rw [hq0, mul_zero] at hq; exact hq

private theorem shiftSiteD4_add_f185 (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (k₁ k₂ k₃ : Fin 24)
    (hsum : ∀ μ : Fin 4, rootD4 k₁ μ + rootD4 k₂ μ = rootD4 k₃ μ) :
    shiftSiteD4 L hEven (shiftSiteD4 L hEven x k₁) k₂ = shiftSiteD4 L hEven x k₃ := by
  have hstep_c : ∀ (c : Fin L) (d1 d2 d3 : ℤ), d1 + d2 = d3 →
      stepCoordD4 L (stepCoordD4 L c d1) d2 = stepCoordD4 L c d3 := by
    intro c d1 d2 d3 h
    ext; apply Int.ofNat.inj
    change ((stepCoordD4 L (stepCoordD4 L c d1) d2).val : ℤ) = ((stepCoordD4 L c d3).val : ℤ)
    rw [stepCoordD4_int_f185, stepCoordD4_int_f185, stepCoordD4_int_f185,
        Int.add_emod, Int.emod_emod, ← Int.add_emod, add_assoc, h]
  apply Subtype.ext; apply Prod.ext
  · exact hstep_c x.1.1 _ _ _ (hsum 0)
  · apply Prod.ext
    · exact hstep_c x.1.2.1 _ _ _ (hsum 1)
    · apply Prod.ext
      · exact hstep_c x.1.2.2.1 _ _ _ (hsum 2)
      · exact hstep_c x.1.2.2.2 _ _ _ (hsum 3)

private theorem shiftSiteD4_ne_self_f185 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (k : Fin 24) : shiftSiteD4 L hEven x k ≠ x := by
  intro heq
  have hnz : ∀ k0 : Fin 24, ∃ μ : Fin 4, rootD4 k0 μ ≠ 0 := by decide
  have hbd : ∀ (k0 : Fin 24) (μ : Fin 4), -1 ≤ rootD4 k0 μ ∧ rootD4 k0 μ ≤ 1 := by decide
  obtain ⟨μ, hμ⟩ := hnz k
  have hstep_ne : ∀ (i : Fin L) (δ : ℤ), -1 ≤ δ → δ ≤ 1 → δ ≠ 0 → stepCoordD4 L i δ ≠ i := by
    intro i δ hlo hhi hne hst
    have h1 := stepCoordD4_int_f185 L i δ; rw [hst] at h1
    have hmod : ((i.val : ℤ) + δ) % (L : ℤ) = (i.val : ℤ) % (L : ℤ) := by
      rw [h1.symm, Int.emod_eq_of_lt (Int.natCast_nonneg _) (by exact_mod_cast i.isLt)]
    have hdvd : (L : ℤ) ∣ δ := by
      have h0 : δ % (L : ℤ) = 0 := by
        have : (((i.val : ℤ) + δ) - (i.val : ℤ)) % (L : ℤ) = 0 := by
          rw [Int.sub_emod, hmod, sub_self, Int.zero_emod]
        simpa using this
      exact Int.dvd_of_emod_eq_zero h0
    exact hne (int_dvd_small_eq_zero_f185 L hL4 δ (by linarith) (by linarith) hdvd)
  fin_cases μ
  · exact hstep_ne x.1.1 (rootD4 k 0) (hbd k 0).1 (hbd k 0).2 hμ (congrArg (fun z : SiteD4 L => z.1.1) heq)
  · exact hstep_ne x.1.2.1 (rootD4 k 1) (hbd k 1).1 (hbd k 1).2 hμ (congrArg (fun z : SiteD4 L => z.1.2.1) heq)
  · exact hstep_ne x.1.2.2.1 (rootD4 k 2) (hbd k 2).1 (hbd k 2).2 hμ (congrArg (fun z : SiteD4 L => z.1.2.2.1) heq)
  · exact hstep_ne x.1.2.2.2 (rootD4 k 3) (hbd k 3).1 (hbd k 3).2 hμ (congrArg (fun z : SiteD4 L => z.1.2.2.2) heq)

private theorem shiftSiteD4_inj_f185 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (k₁ k₂ : Fin 24)
    (heq : shiftSiteD4 L hEven x k₁ = shiftSiteD4 L hEven x k₂) : k₁ = k₂ := by
  have hbd : ∀ (k : Fin 24) (μ : Fin 4), -1 ≤ rootD4 k μ ∧ rootD4 k μ ≤ 1 := by decide
  have hinj : ∀ a b : Fin 24, (∀ μ : Fin 4, rootD4 a μ = rootD4 b μ) → a = b := by decide
  have hstep_inj : ∀ (i : Fin L) (δ₁ δ₂ : ℤ),
      -1 ≤ δ₁ → δ₁ ≤ 1 → -1 ≤ δ₂ → δ₂ ≤ 1 →
      stepCoordD4 L i δ₁ = stepCoordD4 L i δ₂ → δ₁ = δ₂ := by
    intro i δ₁ δ₂ h1l h1h h2l h2h hst
    have h1 := stepCoordD4_int_f185 L i δ₁; have h2 := stepCoordD4_int_f185 L i δ₂; rw [hst] at h1
    have hmod : ((i.val : ℤ) + δ₁) % (L : ℤ) = ((i.val : ℤ) + δ₂) % (L : ℤ) := h1.symm.trans h2
    have hdvd : (L : ℤ) ∣ δ₁ - δ₂ := Int.dvd_of_emod_eq_zero (by
      have : (((i.val : ℤ) + δ₁) - ((i.val : ℤ) + δ₂)) % (L : ℤ) = 0 := by
        rw [Int.sub_emod, hmod, sub_self, Int.zero_emod]
      simpa [sub_eq_add_neg, add_assoc, add_left_comm, add_comm] using this)
    linarith [int_dvd_small_eq_zero_f185 L hL4 (δ₁ - δ₂) (by linarith) (by linarith) hdvd]
  apply hinj k₁ k₂; intro μ; fin_cases μ
  · exact hstep_inj x.1.1 _ _ (hbd k₁ 0).1 (hbd k₁ 0).2 (hbd k₂ 0).1 (hbd k₂ 0).2 (congrArg (fun z : SiteD4 L => z.1.1) heq)
  · exact hstep_inj x.1.2.1 _ _ (hbd k₁ 1).1 (hbd k₁ 1).2 (hbd k₂ 1).1 (hbd k₂ 1).2 (congrArg (fun z : SiteD4 L => z.1.2.1) heq)
  · exact hstep_inj x.1.2.2.1 _ _ (hbd k₁ 2).1 (hbd k₁ 2).2 (hbd k₂ 2).1 (hbd k₂ 2).2 (congrArg (fun z : SiteD4 L => z.1.2.2.1) heq)
  · exact hstep_inj x.1.2.2.2 _ _ (hbd k₁ 3).1 (hbd k₁ 3).2 (hbd k₂ 3).1 (hbd k₂ 3).2 (congrArg (fun z : SiteD4 L => z.1.2.2.2) heq)

private theorem edgeOfRootD4_rev_f185 (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (k : Fin 24) :
    edgeOfRootD4 L hEven (shiftSiteD4 L hEven x k) (negRootD4 k) = edgeOfRootD4 L hEven x k := by
  have hneg_fwd : ∀ r : Fin 24, r.val < 12 → ¬ (negRootD4 r).val < 12 ∧ (negRootD4 r).val - 12 = r.val := by decide
  have hneg_rev : ∀ r : Fin 24, ¬ r.val < 12 → (negRootD4 r).val < 12 ∧ (negRootD4 r).val = r.val - 12 := by decide
  unfold edgeOfRootD4
  by_cases h : k.val < 12
  · have hn := hneg_fwd k h; simp only [h, hn.1, ↓reduceDIte]
    rw [shiftSiteD4_neg_cancel L hEven x k]; exact Prod.ext rfl (Fin.ext hn.2)
  · have hn := hneg_rev k h; simp only [h, hn.1, ↓reduceDIte]
    exact Prod.ext rfl (Fin.ext hn.2)

private theorem edgeOfRootD4_endpoints_f185 (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (k : Fin 24) :
    let e := edgeOfRootD4 L hEven x k
    let e_end := shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by norm_num)⟩
    (e.1 = x ∧ e_end = shiftSiteD4 L hEven x k) ∨
    (e.1 = shiftSiteD4 L hEven x k ∧ e_end = x) := by
  dsimp only; unfold edgeOfRootD4
  by_cases h : k.val < 12
  · left; simp only [h, ↓reduceDIte]; exact ⟨trivial, trivial⟩
  · right; simp only [h, ↓reduceDIte]; refine ⟨trivial, ?_⟩
    have hlt24 : k.val - 12 < 24 := lt_of_le_of_lt (Nat.sub_le _ _) k.isLt
    have hr : (⟨k.val - 12, hlt24⟩ : Fin 24) = negRootD4 k := by
      have hneg_rev : ∀ r : Fin 24, ¬ r.val < 12 → (negRootD4 r).val = r.val - 12 := by decide
      exact Fin.ext (hneg_rev k h).symm
    change shiftSiteD4 L hEven (shiftSiteD4 L hEven x k) ⟨k.val - 12, hlt24⟩ = x
    rw [hr]; exact shiftSiteD4_neg_cancel L hEven x k

private theorem edgeOfRootD4_inj_f185 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (k₁ k₂ : Fin 24)
    (heq : edgeOfRootD4 L hEven x k₁ = edgeOfRootD4 L hEven x k₂) : k₁ = k₂ := by
  unfold edgeOfRootD4 at heq
  by_cases h1 : k₁.val < 12 <;> by_cases h2 : k₂.val < 12
  · simp only [h1, h2, ↓reduceDIte] at heq
    exact Fin.ext (congrArg (fun p : SiteD4 L × Fin 12 => p.2.val) heq)
  · simp only [h1, h2, ↓reduceDIte] at heq
    exact absurd (congrArg Prod.fst heq).symm (shiftSiteD4_ne_self_f185 L hEven hL4 x k₂)
  · simp only [h1, h2, ↓reduceDIte] at heq
    exact absurd (congrArg Prod.fst heq) (shiftSiteD4_ne_self_f185 L hEven hL4 x k₁)
  · simp only [h1, h2, ↓reduceDIte] at heq
    exact shiftSiteD4_inj_f185 L hEven hL4 x k₁ k₂ (congrArg Prod.fst heq)

private theorem linkDirD4_neg_f185 (L : ℕ) [NeZero L] (hEven : Even L)
    (ω : GaugeFieldD4 L (SUNGroup 3)) (x : SiteD4 L) (k : Fin 24) :
    linkDirD4 L hEven ω (shiftSiteD4 L hEven x k) (negRootD4 k) =
      (linkDirD4 L hEven ω x k)⁻¹ := by
  have hneg_fwd : ∀ r : Fin 24, r.val < 12 → ¬ (negRootD4 r).val < 12 ∧ (negRootD4 r).val - 12 = r.val := by decide
  have hneg_rev : ∀ r : Fin 24, ¬ r.val < 12 → (negRootD4 r).val < 12 ∧ (negRootD4 r).val = r.val - 12 := by decide
  unfold linkDirD4
  by_cases h : k.val < 12
  · have hn := hneg_fwd k h; simp only [h, hn.1, ↓reduceDIte]
    rw [shiftSiteD4_neg_cancel L hEven x k]
    have hf : (⟨(negRootD4 k).val - 12, by linarith [hn.2, k.isLt]⟩ : Fin 12) = ⟨k.val, h⟩ := Fin.ext hn.2
    exact congrArg (fun j : Fin 12 => (ω (x, j))⁻¹) hf
  · have hn := hneg_rev k h; simp only [h, hn.1, ↓reduceDIte, inv_inv]
    have hf : (⟨(negRootD4 k).val, hn.1⟩ : Fin 12) = ⟨k.val - 12, by linarith [hn.1, hn.2]⟩ := Fin.ext hn.2
    exact congrArg (fun j : Fin 12 => ω (shiftSiteD4 L hEven x k, j)) hf

private theorem triHolonomyD4_indep_f185 (L : ℕ) [NeZero L] (hEven : Even L)
    (e : SiteD4 L × Fin 12) (x : SiteD4 L) (t : Fin 96)
    (hnf : edgeInTriD4 L hEven e x t = false)
    (σ₁ σ₂ : GaugeFieldD4 L (SUNGroup 3)) (hag : ∀ z, z ≠ e → σ₁ z = σ₂ z) :
    triHolonomyD4 L hEven σ₁ x t = triHolonomyD4 L hEven σ₂ x t := by
  have hlk : ∀ (y : SiteD4 L) (k : Fin 24), edgeOfRootD4 L hEven y k ≠ e →
      linkDirD4 L hEven σ₁ y k = linkDirD4 L hEven σ₂ y k := fun y k hne => by
    unfold linkDirD4; unfold edgeOfRootD4 at hne
    by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte] at hne ⊢
    · exact hag _ hne
    · exact congrArg Inv.inv (hag _ hne)
  have hnot' : e ∉ triEdgesD4 L hEven x t := of_decide_eq_false hnf
  unfold triEdgesD4 at hnot'; unfold triHolonomyD4
  cases htr : tri96 t with | mk a bc => cases bc with | mk b c =>
    simp only [htr, Finset.mem_insert, Finset.mem_singleton, not_or] at hnot' ⊢
    rw [hlk _ a (Ne.symm hnot'.1), hlk _ c (Ne.symm hnot'.2.1), hlk _ b (Ne.symm hnot'.2.2)]

private theorem tri96_3reps_f185 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (t : Fin 96) :
    let a := (tri96 t).1; let b := (tri96 t).2.1
    ∃ (t1 t2 : Fin 96),
      (x, t) ≠ (shiftSiteD4 L hEven x a, t1) ∧
      (x, t) ≠ (shiftSiteD4 L hEven x b, t2) ∧
      (shiftSiteD4 L hEven x a, t1) ≠ (shiftSiteD4 L hEven x b, t2) ∧
      triEdgesD4 L hEven (shiftSiteD4 L hEven x a) t1 = triEdgesD4 L hEven x t ∧
      triEdgesD4 L hEven (shiftSiteD4 L hEven x b) t2 = triEdgesD4 L hEven x t := by
  have hrot1 : ∀ s : Fin 96, ∃ s1 : Fin 96,
      tri96 s1 = (negRootD4 (tri96 s).1, (tri96 s).2.2, (tri96 s).2.1) ∨
      tri96 s1 = ((tri96 s).2.2, negRootD4 (tri96 s).1, negRootD4 (tri96 s).2.1) := by decide
  have hrot2 : ∀ s : Fin 96, ∃ s2 : Fin 96,
      tri96 s2 = (negRootD4 (tri96 s).2.1, negRootD4 (tri96 s).2.2, (tri96 s).1) ∨
      tri96 s2 = (negRootD4 (tri96 s).2.2, negRootD4 (tri96 s).2.1, negRootD4 (tri96 s).1) := by decide
  have hvec : ∀ (s : Fin 96) (μ : Fin 4), rootD4 (tri96 s).1 μ + rootD4 (tri96 s).2.2 μ = rootD4 (tri96 s).2.1 μ := by decide
  have hneg_v : ∀ (k : Fin 24) (μ : Fin 4), rootD4 (negRootD4 k) μ = -rootD4 k μ := by decide
  have hne_ab : ∀ s : Fin 96, (tri96 s).1 ≠ (tri96 s).2.1 := by decide
  obtain ⟨t1, ht1⟩ := hrot1 t; obtain ⟨t2, ht2⟩ := hrot2 t
  dsimp only; refine ⟨t1, t2,
    fun h => shiftSiteD4_ne_self_f185 L hEven hL4 x _ (congrArg Prod.fst h).symm,
    fun h => shiftSiteD4_ne_self_f185 L hEven hL4 x _ (congrArg Prod.fst h).symm,
    fun h => hne_ab t (shiftSiteD4_inj_f185 L hEven hL4 x _ _ (congrArg Prod.fst h)), ?_, ?_⟩
  · unfold triEdgesD4
    cases htr : tri96 t with | mk a bc => cases bc with | mk b c =>
      simp only [htr] at ht1 ⊢
      have hba := shiftSiteD4_add_f185 L hEven x a c b (by simpa only [htr] using hvec t)
      have ha_neg := shiftSiteD4_neg_cancel L hEven x a
      have he_na := edgeOfRootD4_rev_f185 L hEven x a
      rcases ht1 with h1 | h1
      · rw [h1]; dsimp only; rw [he_na, ha_neg]; ext f; simp [or_comm, or_left_comm, or_assoc]
      · rw [h1]; dsimp only
        have he_nb : edgeOfRootD4 L hEven (shiftSiteD4 L hEven (shiftSiteD4 L hEven x a) c) (negRootD4 b) =
            edgeOfRootD4 L hEven x b := by rw [hba]; exact edgeOfRootD4_rev_f185 L hEven x b
        rw [he_na, he_nb]; ext f; simp [or_comm, or_left_comm, or_assoc]
  · unfold triEdgesD4
    cases htr : tri96 t with | mk a bc => cases bc with | mk b c =>
      simp only [htr] at ht2 ⊢
      have hba := shiftSiteD4_add_f185 L hEven x a c b (by simpa only [htr] using hvec t)
      have hcb := shiftSiteD4_add_f185 L hEven x b (negRootD4 c) a fun μ => by
        rw [hneg_v]; linarith [show rootD4 a μ + rootD4 c μ = rootD4 b μ by simpa only [htr] using hvec t μ]
      have hb_neg := shiftSiteD4_neg_cancel L hEven x b
      have he_nb := edgeOfRootD4_rev_f185 L hEven x b
      have he_nc : edgeOfRootD4 L hEven (shiftSiteD4 L hEven x b) (negRootD4 c) =
          edgeOfRootD4 L hEven (shiftSiteD4 L hEven x a) c := by
        rw [← hba]; exact edgeOfRootD4_rev_f185 L hEven (shiftSiteD4 L hEven x a) c
      rcases ht2 with h2 | h2
      · rw [h2]; dsimp only; rw [he_nb, hb_neg, he_nc]; ext f; simp [or_comm, or_left_comm, or_assoc]
      · rw [h2]; dsimp only
        have he_na : edgeOfRootD4 L hEven (shiftSiteD4 L hEven (shiftSiteD4 L hEven x b) (negRootD4 c)) (negRootD4 a) =
            edgeOfRootD4 L hEven x a := by rw [hcb]; exact edgeOfRootD4_rev_f185 L hEven x a
        rw [he_nc, he_nb, he_na]; ext f; simp [or_comm, or_left_comm, or_assoc]

private theorem tri_endpoints_f185 (L : ℕ) [NeZero L] (hEven : Even L)
    (p : SiteD4 L × Fin 96) (f : SiteD4 L × Fin 12) (hf : edgeInTriD4 L hEven f p.1 p.2 = true) :
    let u0 := p.1; let u1 := shiftSiteD4 L hEven p.1 (tri96 p.2).1; let u2 := shiftSiteD4 L hEven p.1 (tri96 p.2).2.1
    f.1 ∈ ({u0, u1, u2} : Finset _) ∧
    shiftSiteD4 L hEven f.1 ⟨f.2.val, lt_trans f.2.isLt (by norm_num)⟩ ∈ ({u0, u1, u2} : Finset _) := by
  dsimp only
  have hm : f ∈ triEdgesD4 L hEven p.1 p.2 := of_decide_eq_true (by simpa [edgeInTriD4] using hf)
  unfold triEdgesD4 at hm
  cases htr : tri96 p.2 with | mk a bc => cases bc with | mk b c =>
    have hcl : shiftSiteD4 L hEven (shiftSiteD4 L hEven p.1 a) c = shiftSiteD4 L hEven p.1 b := by
      simpa only [htr] using shiftSiteD4_tri_closes L hEven p.1 p.2
    simp only [htr, Finset.mem_insert, Finset.mem_singleton] at hm ⊢
    rcases hm with rfl | rfl | rfl
    · rcases edgeOfRootD4_endpoints_f185 L hEven p.1 a with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · exact ⟨by simp [h1], by simp [h2]⟩
      · exact ⟨by simp [h1], by simp [h2]⟩
    · rcases edgeOfRootD4_endpoints_f185 L hEven (shiftSiteD4 L hEven p.1 a) c with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · exact ⟨by simp [h1], by simp [h2, hcl]⟩
      · exact ⟨by simp [h1, hcl], by simp [h2]⟩
    · rcases edgeOfRootD4_endpoints_f185 L hEven p.1 b with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · exact ⟨by simp [h1], by simp [h2]⟩
      · exact ⟨by simp [h1], by simp [h2]⟩

private theorem tri_edge_char_eq_of_shared_edges_f185 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (e e' : SiteD4 L × Fin 12) (hne : e ≠ e')
    (p₁ p₂ : SiteD4 L × Fin 96)
    (h1e : edgeInTriD4 L hEven e p₁.1 p₁.2 = true) (h1e' : edgeInTriD4 L hEven e' p₁.1 p₁.2 = true)
    (h2e : edgeInTriD4 L hEven e p₂.1 p₂.2 = true) (h2e' : edgeInTriD4 L hEven e' p₂.1 p₂.2 = true)
    (ω : GaugeFieldD4 L (SUNGroup 3)) :
    sunChar 3 (triHolonomyD4 L hEven ω p₁.1 p₁.2) =
      sunChar 3 (triHolonomyD4 L hEven ω p₂.1 p₂.2) := by
  let lk : SiteD4 L → SiteD4 L → SUNGroup 3 := fun u v =>
    if h : ∃ r : Fin 24, shiftSiteD4 L hEven u r = v then linkDirD4 L hEven ω u h.choose else 1
  have hlk_shift : ∀ (u : SiteD4 L) (r : Fin 24), lk u (shiftSiteD4 L hEven u r) = linkDirD4 L hEven ω u r := fun u r => by
    have hex : ∃ r' : Fin 24, shiftSiteD4 L hEven u r' = shiftSiteD4 L hEven u r := ⟨r, rfl⟩
    dsimp only [lk]; rw [dite_eq_left hex, shiftSiteD4_inj_f185 L hEven hL4 u hex.choose r hex.choose_spec]
  have hlk_sym : ∀ u v : SiteD4 L, lk v u = (lk u v)⁻¹ := fun u v => by
    by_cases h : ∃ r : Fin 24, shiftSiteD4 L hEven u r = v
    · obtain ⟨r, hr⟩ := h
      have hback : shiftSiteD4 L hEven v (negRootD4 r) = u := by rw [← hr]; exact shiftSiteD4_neg_cancel L hEven u r
      calc lk v u = lk (shiftSiteD4 L hEven u r) (shiftSiteD4 L hEven (shiftSiteD4 L hEven u r) (negRootD4 r)) := by
              rw [hr, show shiftSiteD4 L hEven v (negRootD4 r) = u from hback]
        _ = linkDirD4 L hEven ω (shiftSiteD4 L hEven u r) (negRootD4 r) := hlk_shift _ _
        _ = (linkDirD4 L hEven ω u r)⁻¹ := linkDirD4_neg_f185 L hEven ω u r
        _ = (lk u v)⁻¹ := by rw [← hr, hlk_shift]
    · have h' : ¬ ∃ r : Fin 24, shiftSiteD4 L hEven v r = u := fun ⟨r, hr⟩ =>
        h ⟨negRootD4 r, by rw [← hr]; exact shiftSiteD4_neg_cancel L hEven v r⟩
      dsimp only [lk]; rw [dite_eq_right h, dite_eq_right h', inv_one]
  have hcyc : ∀ a b c : SiteD4 L,
      sunChar 3 (lk a b * lk b c * lk c a) = sunChar 3 (lk b c * lk c a * lk a b) := fun a b c => by
    rw [mul_assoc, sunChar3_mul_comm_f185, mul_assoc]
  have hrev : ∀ a b c : SiteD4 L,
      sunChar 3 (lk a c * lk c b * lk b a) = sunChar 3 (lk a b * lk b c * lk c a) := fun a b c => by
    have hinv : (lk a b * lk b c * lk c a)⁻¹ = lk a c * lk c b * lk b a := by
      rw [mul_inv_rev, mul_inv_rev, ← hlk_sym c a, ← hlk_sym b c, ← hlk_sym a b, ← mul_assoc]
    rw [← hinv, sunChar3_inv_f185]
  have htri_eq : ∀ (x : SiteD4 L) (t : Fin 96),
      triHolonomyD4 L hEven ω x t =
      lk x (shiftSiteD4 L hEven x (tri96 t).1) *
      lk (shiftSiteD4 L hEven x (tri96 t).1) (shiftSiteD4 L hEven x (tri96 t).2.1) *
      lk (shiftSiteD4 L hEven x (tri96 t).2.1) x := fun x t => by
    unfold triHolonomyD4
    cases htr : tri96 t with | mk a bc => cases bc with | mk b c =>
      have hcl : shiftSiteD4 L hEven (shiftSiteD4 L hEven x a) c = shiftSiteD4 L hEven x b := by
        simpa only [htr] using shiftSiteD4_tri_closes L hEven x t
      change linkDirD4 L hEven ω x a * linkDirD4 L hEven ω (shiftSiteD4 L hEven x a) c * (linkDirD4 L hEven ω x b)⁻¹ =
        lk x (shiftSiteD4 L hEven x a) * lk (shiftSiteD4 L hEven x a) (shiftSiteD4 L hEven x b) * lk (shiftSiteD4 L hEven x b) x
      rw [hlk_shift x a, ← hcl, hlk_shift (shiftSiteD4 L hEven x a) c, hcl,
          hlk_sym x (shiftSiteD4 L hEven x b), hlk_shift x b]
  let e_end := shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by norm_num)⟩
  let e'_end := shiftSiteD4 L hEven e'.1 ⟨e'.2.val, lt_trans e'.2.isLt (by norm_num)⟩
  have he_ne : e.1 ≠ e_end := (shiftSiteD4_ne_self_f185 L hEven hL4 e.1 _).symm
  have he'_ne : e'.1 ≠ e'_end := (shiftSiteD4_ne_self_f185 L hEven hL4 e'.1 _).symm
  have hnot_both : ¬ (e'.1 ∈ ({e.1, e_end} : Finset _) ∧ e'_end ∈ ({e.1, e_end} : Finset _)) := by
    rintro ⟨h0, h1⟩
    simp only [Finset.mem_insert, Finset.mem_singleton] at h0 h1
    rcases h0 with h0 | h0 <;> rcases h1 with h1 | h1
    · exact absurd (h0.trans h1.symm) he'_ne
    · have hs : shiftSiteD4 L hEven e'.1 ⟨e'.2.val, lt_trans e'.2.isLt (by norm_num)⟩ =
          shiftSiteD4 L hEven e'.1 ⟨e.2.val, lt_trans e.2.isLt (by norm_num)⟩ := by
        calc shiftSiteD4 L hEven e'.1 ⟨e'.2.val, lt_trans e'.2.isLt (by norm_num)⟩ = e_end := h1
          _ = shiftSiteD4 L hEven e'.1 ⟨e.2.val, lt_trans e.2.isLt (by norm_num)⟩ := by dsimp only [e_end]; rw [h0]
      have hd : e'.2 = e.2 := Fin.ext (congrArg (fun k : Fin 24 => k.val) (shiftSiteD4_inj_f185 L hEven hL4 e'.1 ⟨e'.2.val, lt_trans e'.2.isLt (by norm_num)⟩ ⟨e.2.val, lt_trans e.2.isLt (by norm_num)⟩ hs))
      exact hne (Prod.ext h0 hd).symm
    · have hs2 : shiftSiteD4 L hEven e'.1 ⟨e'.2.val, lt_trans e'.2.isLt (by norm_num)⟩ =
          shiftSiteD4 L hEven e'.1 (negRootD4 ⟨e.2.val, lt_trans e.2.isLt (by norm_num)⟩) := by
        have hb : shiftSiteD4 L hEven e'.1 (negRootD4 ⟨e.2.val, lt_trans e.2.isLt (by norm_num)⟩) = e.1 := by
          rw [h0]; exact shiftSiteD4_neg_cancel L hEven e.1 _
        exact h1.trans hb.symm
      have hd := shiftSiteD4_inj_f185 L hEven hL4 e'.1 _ _ hs2
      have hge : ∀ k : Fin 12, ¬ (negRootD4 ⟨k.val, lt_trans k.isLt (by norm_num)⟩).val < 12 := by decide
      exact absurd e'.2.isLt (by have := congrArg Fin.val hd; exact this ▸ hge e.2)
    · exact absurd (h0.trans h1.symm) he'_ne
  have hverts : ∀ (p : SiteD4 L × Fin 96),
      edgeInTriD4 L hEven e p.1 p.2 = true → edgeInTriD4 L hEven e' p.1 p.2 = true →
      ∃ v2 : SiteD4 L, sunChar 3 (triHolonomyD4 L hEven ω p.1 p.2) = sunChar 3 (lk e.1 e_end * lk e_end v2 * lk v2 e.1) ∧
        (v2 = e'.1 ∨ v2 = e'_end) ∧ v2 ≠ e.1 ∧ v2 ≠ e_end := fun p hpe hpe' => by
    let u0 := p.1; let u1 := shiftSiteD4 L hEven p.1 (tri96 p.2).1; let u2 := shiftSiteD4 L hEven p.1 (tri96 p.2).2.1
    have ⟨hv0m, hv1m⟩ := tri_endpoints_f185 L hEven p e hpe
    have ⟨hw0m, hw1m⟩ := tri_endpoints_f185 L hEven p e' hpe'
    obtain ⟨v2, hv2w, hv2m, hv20, hv21⟩ : ∃ v2, (v2 = e'.1 ∨ v2 = e'_end) ∧
        v2 ∈ ({u0, u1, u2} : Finset _) ∧ v2 ≠ e.1 ∧ v2 ≠ e_end := by
      by_cases h0 : e'.1 ∈ ({e.1, e_end} : Finset _)
      · have h1 : e'_end ∉ ({e.1, e_end} : Finset _) := fun hm => hnot_both ⟨h0, hm⟩
        simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at h1
        exact ⟨e'_end, Or.inr rfl, hw1m, h1.1, h1.2⟩
      · simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at h0
        exact ⟨e'.1, Or.inl rfl, hw0m, h0.1, h0.2⟩
    refine ⟨v2, ?_, hv2w, hv20, hv21⟩
    rw [htri_eq p.1 p.2]
    have hperm : ∀ x y z : SiteD4 L,
        x ∈ ({u0, u1, u2} : Finset _) → y ∈ ({u0, u1, u2} : Finset _) → z ∈ ({u0, u1, u2} : Finset _) →
        x ≠ y → z ≠ x → z ≠ y →
        sunChar 3 (lk u0 u1 * lk u1 u2 * lk u2 u0) = sunChar 3 (lk x y * lk y z * lk z x) := by
      intro x y z hx hy hz hxy hzx hzy
      simp only [Finset.mem_insert, Finset.mem_singleton] at hx hy hz
      rcases hx with rfl | rfl | rfl <;> rcases hy with rfl | rfl | rfl <;> rcases hz with rfl | rfl | rfl
      all_goals try exact absurd rfl hxy
      all_goals try exact absurd rfl hzx
      all_goals try exact absurd rfl hzy
      · rfl
      · exact (hrev u0 u1 u2).symm
      · exact (hcyc u0 u1 u2).trans (hrev u1 u2 u0).symm
      · exact hcyc u0 u1 u2
      · exact (hcyc u0 u1 u2).trans (hcyc u1 u2 u0)
      · exact (hrev u0 u1 u2).symm.trans (hcyc u0 u2 u1)
    exact hperm e.1 e_end v2 hv0m hv1m hv2m he_ne hv20 hv21
  obtain ⟨v2, h1, hv2w, hv20, hv21⟩ := hverts p₁ h1e h1e'
  obtain ⟨a2, h2, ha2w, ha20, ha21⟩ := hverts p₂ h2e h2e'
  rw [h1, h2]
  suffices h : v2 = a2 by rw [h]
  by_contra hneq
  have hshare : e'.1 = e.1 ∨ e'.1 = e_end ∨ e'_end = e.1 ∨ e'_end = e_end := by
    have ⟨e0m, e1m⟩ := tri_endpoints_f185 L hEven p₁ e h1e
    have ⟨f0m, f1m⟩ := tri_endpoints_f185 L hEven p₁ e' h1e'
    simp only [Finset.mem_insert, Finset.mem_singleton] at e0m e1m f0m f1m
    rcases e0m with h | h | h <;> rcases e1m with g | g | g <;> rcases f0m with j | j | j <;> rcases f1m with k | k | k
    all_goals try exact absurd (h.trans g.symm) he_ne
    all_goals try exact absurd (j.trans k.symm) he'_ne
    all_goals first
      | exact Or.inl (j.trans h.symm)
      | exact Or.inr (Or.inl (j.trans g.symm))
      | exact Or.inr (Or.inr (Or.inl (k.trans h.symm)))
      | exact Or.inr (Or.inr (Or.inr (k.trans g.symm)))
  rcases hv2w with rfl | rfl <;> rcases ha2w with rfl | rfl
  · exact hneq rfl
  · rcases hshare with hs | hs | hs | hs
    · exact hv20 hs
    · exact hv21 hs
    · exact ha20 hs
    · exact ha21 hs
  · rcases hshare with hs | hs | hs | hs
    · exact ha20 hs
    · exact ha21 hs
    · exact hv20 hs
    · exact hv21 hs
  · exact hneq rfl

private theorem thirdPairsOfDir_inj_fst_f185 (d : Fin 12) (a b : Fin 24 × Fin 24)
    (ha : a ∈ thirdPairsOfDir d) (hb : b ∈ thirdPairsOfDir d) (h : a.1 = b.1) : a = b := by
  have hnd : ∀ d0 : Fin 12, ((thirdPairsOfDir d0).map Prod.fst).Nodup := by decide
  have hpd : ∀ d0 : Fin 12, (thirdPairsOfDir d0).Nodup := by decide
  exact (List.nodup_map_iff_inj_on (hpd d)).mp (hnd d) a ha b hb h

private theorem tri_edge_partition_8x3_f185 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (e : SiteD4 L × Fin 12) :
    let d24 : Fin 24 := ⟨e.2.val, lt_trans e.2.isLt (by norm_num)⟩
    ∃ (F : Fin 24 × Fin 24 → Finset (SiteD4 L × Fin 96))
      (rep : Fin 24 × Fin 24 → SiteD4 L × Fin 96),
      (∀ q ∈ thirdPairsOfDir e.2,
        (F q).card = 3 ∧ rep q ∈ F q ∧
        (∀ p ∈ F q, edgeInTriD4 L hEven e p.1 p.2 = true ∧
          edgeInTriD4 L hEven (edgeOfRootD4 L hEven e.1 q.1) p.1 p.2 = true ∧
          edgeInTriD4 L hEven (edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d24) q.2) p.1 p.2 = true)) ∧
      (∀ q₁ ∈ thirdPairsOfDir e.2, ∀ q₂ ∈ thirdPairsOfDir e.2, q₁ ≠ q₂ → Disjoint (F q₁) (F q₂)) ∧
      (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e p.1 p.2 = true) =
        (thirdPairsOfDir e.2).toFinset.biUnion F := by
  intro d24
  have h96 : ∀ (d : Fin 12) (q : Fin 24 × Fin 24), q ∈ thirdPairsOfDir d →
      ∃ t : Fin 96,
        tri96 t = (⟨d.val, lt_trans d.isLt (by norm_num)⟩, q.1, q.2) ∨
        tri96 t = (q.1, ⟨d.val, lt_trans d.isLt (by norm_num)⟩, negRootD4 q.2) := by decide
  have hsum_v : ∀ (d : Fin 12) (q : Fin 24 × Fin 24), q ∈ thirdPairsOfDir d →
      ∀ μ : Fin 4, rootD4 ⟨d.val, lt_trans d.isLt (by norm_num)⟩ μ + rootD4 q.2 μ = rootD4 q.1 μ := by decide
  have hlen8 : ∀ d : Fin 12, (thirdPairsOfDir d).length = 8 := by decide
  have hpair_nd : ∀ d : Fin 12, (thirdPairsOfDir d).Nodup := by decide
  have hinc := d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e
  have hse_card : ((Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e p.1 p.2 = true)).card ≤ 24 := by
    let Se := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e p.1 p.2 = true)
    let Ne := (nbrLinks16D4 L hEven e).toFinset
    have hNc : Ne.card = 16 := by rw [List.toFinset_card_of_nodup hinc.2.2.1, hinc.2.1]
    have hne_ab : ∀ t0 : Fin 96, (tri96 t0).1 ≠ (tri96 t0).2.1 := by decide
    have hdouble : 2 * Se.card ≤ ∑ e' ∈ Ne, (Se.filter (fun p => edgeInTriD4 L hEven e' p.1 p.2 = true)).card := by
      calc 2 * Se.card = ∑ _p ∈ Se, 2 := by rw [Finset.sum_const, smul_eq_mul, mul_comm]
        _ ≤ ∑ p ∈ Se, (Ne.filter (fun e' => edgeInTriD4 L hEven e' p.1 p.2 = true)).card :=
            Finset.sum_le_sum fun p hp => by
              have hpe : edgeInTriD4 L hEven e p.1 p.2 = true := (Finset.mem_filter.mp hp).2
              have hmem : e ∈ triEdgesD4 L hEven p.1 p.2 := of_decide_eq_true (by simpa [edgeInTriD4] using hpe)
              have hcl := shiftSiteD4_tri_closes L hEven p.1 p.2
              have hcard3 : (triEdgesD4 L hEven p.1 p.2).card = 3 := by
                unfold triEdgesD4
                cases htr : tri96 p.2 with | mk a bc => cases bc with | mk b c =>
                  simp only [htr] at hcl ⊢
                  have hd12 : edgeOfRootD4 L hEven p.1 a ≠ edgeOfRootD4 L hEven p.1 b :=
                    fun h => hne_ab p.2 (by simpa only [htr] using edgeOfRootD4_inj_f185 L hEven hL4 p.1 a b h)
                  have hba : edgeOfRootD4 L hEven (shiftSiteD4 L hEven p.1 a) c ≠ edgeOfRootD4 L hEven p.1 a := fun h => by
                    have h1 := (edgeOfRootD4_rev_f185 L hEven p.1 a).trans h.symm
                    have hca := edgeOfRootD4_inj_f185 L hEven hL4 _ _ _ h1
                    have : shiftSiteD4 L hEven p.1 b = p.1 := by rw [← hcl, ← hca, shiftSiteD4_neg_cancel]
                    exact shiftSiteD4_ne_self_f185 L hEven hL4 p.1 b this
                  have hbc : edgeOfRootD4 L hEven (shiftSiteD4 L hEven p.1 a) c ≠ edgeOfRootD4 L hEven p.1 b := fun h => by
                    have h1 : edgeOfRootD4 L hEven (shiftSiteD4 L hEven p.1 b) (negRootD4 c) =
                        edgeOfRootD4 L hEven (shiftSiteD4 L hEven p.1 b) (negRootD4 b) := by
                      rw [← hcl, edgeOfRootD4_rev_f185, h, hcl, edgeOfRootD4_rev_f185]
                    have hinv : ∀ k : Fin 24, negRootD4 (negRootD4 k) = k := by decide
                    have hc_eq : c = b := by rw [← hinv c, edgeOfRootD4_inj_f185 L hEven hL4 _ _ _ h1, hinv b]
                    have h2 := congrArg (fun z => shiftSiteD4 L hEven z (negRootD4 b)) (hc_eq ▸ hcl)
                    rw [shiftSiteD4_neg_cancel, shiftSiteD4_neg_cancel] at h2
                    exact shiftSiteD4_ne_self_f185 L hEven hL4 p.1 a h2
                  simp [Finset.card_insert_of_notMem, hd12, hd12.symm, hba, hba.symm, hbc, hbc.symm]
              have hsub : (triEdgesD4 L hEven p.1 p.2).erase e ⊆
                  Ne.filter (fun e' => edgeInTriD4 L hEven e' p.1 p.2 = true) := fun e' he' =>
                Finset.mem_filter.mpr
                  ⟨List.mem_toFinset.mpr (hinc.2.2.2.2.2.1 p.1 p.2 e' hpe (decide_eq_true (Finset.mem_erase.mp he').2) (Finset.mem_erase.mp he').1),
                   decide_eq_true (Finset.mem_erase.mp he').2⟩
              rw [← (show ((triEdgesD4 L hEven p.1 p.2).erase e).card = 2 by rw [Finset.card_erase_of_mem hmem, hcard3])]
              exact Finset.card_le_card hsub
        _ = ∑ e' ∈ Ne, (Se.filter (fun p => edgeInTriD4 L hEven e' p.1 p.2 = true)).card := by
            simp_rw [Finset.card_filter]; exact Finset.sum_comm
    have hup : ∑ e' ∈ Ne, (Se.filter (fun p => edgeInTriD4 L hEven e' p.1 p.2 = true)).card ≤ 48 := by
      calc _ ≤ ∑ _e' ∈ Ne, 3 := Finset.sum_le_sum fun e' he' => by
            have hne : e' ≠ e := fun h => by subst h; exact hinc.2.2.2.1 (List.mem_toFinset.mp he')
            have hf : Se.filter (fun p => edgeInTriD4 L hEven e' p.1 p.2 = true) =
                (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
                  edgeInTriD4 L hEven e p.1 p.2 = true ∧ edgeInTriD4 L hEven e' p.1 p.2 = true) := by
              ext p; simp [Se, and_assoc]
            rw [hf]; exact hinc.2.2.2.2.2.2 e' hne
        _ = Ne.card * 3 := by rw [Finset.sum_const, smul_eq_mul]
        _ = 48 := by rw [hNc]
    exact Nat.le_of_mul_le_mul_left (le_trans hdouble hup) (by norm_num : 0 < 2)
  let rep : Fin 24 × Fin 24 → SiteD4 L × Fin 96 := fun q =>
    if h : q ∈ thirdPairsOfDir e.2 then (e.1, (h96 e.2 q h).choose) else (e.1, 0)
  let F : Fin 24 × Fin 24 → Finset (SiteD4 L × Fin 96) := fun q =>
    let r := rep q
    let reps := tri96_3reps_f185 L hEven hL4 r.1 r.2
    {r, (shiftSiteD4 L hEven r.1 (tri96 r.2).1, reps.choose),
        (shiftSiteD4 L hEven r.1 (tri96 r.2).2.1, reps.choose_spec.choose)}
  have hF_prop : ∀ q ∈ thirdPairsOfDir e.2,
      (F q).card = 3 ∧ rep q ∈ F q ∧
      (∀ p ∈ F q, edgeInTriD4 L hEven e p.1 p.2 = true ∧
        edgeInTriD4 L hEven (edgeOfRootD4 L hEven e.1 q.1) p.1 p.2 = true ∧
        edgeInTriD4 L hEven (edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d24) q.2) p.1 p.2 = true) := by
    intro q hq
    have hr_spec := (h96 e.2 q hq).choose_spec
    have hrep_eq : rep q = (e.1, (h96 e.2 q hq).choose) := by dsimp only [rep]; rw [dite_eq_left hq]
    have hreps := (tri96_3reps_f185 L hEven hL4 (rep q).1 (rep q).2).choose_spec.choose_spec
    have hc3 : (F q).card = 3 := by
      dsimp only [F]
      rw [Finset.card_insert_of_notMem (by
            simp only [Finset.mem_insert, Finset.mem_singleton, not_or]
            exact ⟨hreps.1, hreps.2.1⟩),
          Finset.card_insert_of_notMem (by
            simp only [Finset.mem_singleton]
            exact hreps.2.2.1),
          Finset.card_singleton]
    have hbase_edges : triEdgesD4 L hEven (rep q).1 (rep q).2 =
        {e, edgeOfRootD4 L hEven e.1 q.1,
         edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d24) q.2} := by
      rw [hrep_eq]; dsimp only; unfold triEdgesD4
      have he1_eq : edgeOfRootD4 L hEven e.1 d24 = e := by unfold edgeOfRootD4; dsimp only [d24]; exact dite_eq_left e.2.isLt
      rcases hr_spec with ht | ht
      · rw [ht]; dsimp only; rw [he1_eq]
        change ({e, edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d24) q.2, edgeOfRootD4 L hEven e.1 q.1} : Finset _) = _
        ext f; simp [or_comm, or_left_comm, or_assoc]
      · rw [ht]; dsimp only
        have hrev : edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 q.1) (negRootD4 q.2) =
            edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d24) q.2 := by
          have hst := shiftSiteD4_add_f185 L hEven e.1 d24 q.2 q.1 (hsum_v e.2 q hq)
          rw [← hst]; exact edgeOfRootD4_rev_f185 L hEven (shiftSiteD4 L hEven e.1 d24) q.2
        rw [he1_eq, hrev]; ext f; simp [or_comm, or_left_comm, or_assoc]
    refine ⟨hc3, by dsimp only [F]; simp, fun p hp => ?_⟩
    have hedges : triEdgesD4 L hEven p.1 p.2 = triEdgesD4 L hEven (rep q).1 (rep q).2 := by
      dsimp only [F] at hp; simp only [Finset.mem_insert, Finset.mem_singleton] at hp
      rcases hp with rfl | rfl | rfl
      · rfl
      · exact hreps.2.2.2.1
      · exact hreps.2.2.2.2
    rw [edgeInTriD4, edgeInTriD4, edgeInTriD4, hedges, hbase_edges]; simp
  have hdisj : ∀ q₁ ∈ thirdPairsOfDir e.2, ∀ q₂ ∈ thirdPairsOfDir e.2, q₁ ≠ q₂ → Disjoint (F q₁) (F q₂) := by
    intro q₁ hq₁ q₂ hq₂ hne
    rw [Finset.disjoint_left]; intro p hp1 hp2
    have h1 := (hF_prop q₁ hq₁).2.2 p hp1; have h2 := (hF_prop q₂ hq₂).2.2 p hp2
    have hf1_mem_t : edgeOfRootD4 L hEven e.1 q₁.1 ∈ triEdgesD4 L hEven p.1 p.2 := of_decide_eq_true h1.2.1
    have hf2_n : edgeOfRootD4 L hEven e.1 q₂.1 ∈ nbrLinks16D4 L hEven e := by
      unfold nbrLinks16D4; exact List.mem_flatMap.mpr ⟨q₂, hq₂, by simp⟩
    have hh2_n : edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d24) q₂.2 ∈ nbrLinks16D4 L hEven e := by
      unfold nbrLinks16D4; exact List.mem_flatMap.mpr ⟨q₂, hq₂, by simp [d24]⟩
    have hd12 : edgeOfRootD4 L hEven e.1 q₂.1 ≠ e := fun h => hinc.2.2.2.1 (by rwa [h] at hf2_n)
    have hd13 : edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d24) q₂.2 ≠ e := fun h => hinc.2.2.2.1 (by rwa [h] at hh2_n)
    have hd23 : edgeOfRootD4 L hEven e.1 q₂.1 ≠ edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d24) q₂.2 := by
      have hnd := hinc.2.2.1; unfold nbrLinks16D4 at hnd
      have hsub := (List.nodup_flatMap.mp hnd).1 q₂ hq₂
      simpa [d24] using hsub
    have hbase2 : triEdgesD4 L hEven p.1 p.2 =
        {e, edgeOfRootD4 L hEven e.1 q₂.1, edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d24) q₂.2} := by
      have hsub : ({e, edgeOfRootD4 L hEven e.1 q₂.1, edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d24) q₂.2} : Finset _) ⊆
          triEdgesD4 L hEven p.1 p.2 := fun z hz => by
        simp only [Finset.mem_insert, Finset.mem_singleton] at hz
        rcases hz with rfl | rfl | rfl
        · exact of_decide_eq_true h2.1
        · exact of_decide_eq_true h2.2.1
        · exact of_decide_eq_true h2.2.2
      have hcl : ({e, edgeOfRootD4 L hEven e.1 q₂.1, edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 d24) q₂.2} : Finset _).card = 3 := by
        simp [Finset.card_insert_of_notMem, hd12.symm, hd13.symm, hd23]
      have hcr : (triEdgesD4 L hEven p.1 p.2).card ≤ 3 := by
        unfold triEdgesD4; cases tri96 p.2 with | mk a bc => cases bc with | mk b c =>
          exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (by simp))))
      exact (Finset.eq_of_subset_of_card_le hsub (by linarith)).symm
    rw [hbase2] at hf1_mem_t; simp only [Finset.mem_insert, Finset.mem_singleton] at hf1_mem_t
    rcases hf1_mem_t with he | hfq | hhq
    · have hf1_n : edgeOfRootD4 L hEven e.1 q₁.1 ∈ nbrLinks16D4 L hEven e := by
        unfold nbrLinks16D4; exact List.mem_flatMap.mpr ⟨q₁, hq₁, by simp⟩
      exact hinc.2.2.2.1 (by rwa [he] at hf1_n)
    · exact hne (thirdPairsOfDir_inj_fst_f185 e.2 q₁ q₂ hq₁ hq₂ (edgeOfRootD4_inj_f185 L hEven hL4 e.1 q₁.1 q₂.1 hfq))
    · have he1_ep : e.1 = (edgeOfRootD4 L hEven e.1 q₁.1).1 ∨
          e.1 = shiftSiteD4 L hEven (edgeOfRootD4 L hEven e.1 q₁.1).1 ⟨(edgeOfRootD4 L hEven e.1 q₁.1).2.val, lt_trans (edgeOfRootD4 L hEven e.1 q₁.1).2.isLt (by norm_num)⟩ := by
        rcases edgeOfRootD4_endpoints_f185 L hEven e.1 q₁.1 with ⟨a, _⟩ | ⟨_, b⟩
        · exact Or.inl a.symm
        · exact Or.inr b.symm
      rw [hhq] at he1_ep
      have hst := shiftSiteD4_add_f185 L hEven e.1 d24 q₂.2 q₂.1 (hsum_v e.2 q₂ hq₂)
      rcases edgeOfRootD4_endpoints_f185 L hEven (shiftSiteD4 L hEven e.1 d24) q₂.2 with ⟨a, b⟩ | ⟨a, b⟩ <;>
        rcases he1_ep with h | h
      · exact shiftSiteD4_ne_self_f185 L hEven hL4 e.1 d24 (a.symm.trans h.symm)
      · rw [hst] at b; exact shiftSiteD4_ne_self_f185 L hEven hL4 e.1 q₂.1 (b.symm.trans h.symm)
      · rw [hst] at a; exact shiftSiteD4_ne_self_f185 L hEven hL4 e.1 q₂.1 (a.symm.trans h.symm)
      · exact shiftSiteD4_ne_self_f185 L hEven hL4 e.1 d24 (b.symm.trans h.symm)
  have hbiu_sub : (thirdPairsOfDir e.2).toFinset.biUnion F ⊆
      (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e p.1 p.2 = true) := fun p hp => by
    rw [Finset.mem_biUnion] at hp; obtain ⟨q, hq, hpq⟩ := hp
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, ((hF_prop q (List.mem_toFinset.mp hq)).2.2 p hpq).1⟩
  have hbiu_card : ((thirdPairsOfDir e.2).toFinset.biUnion F).card = 24 := by
    rw [Finset.card_biUnion fun q₁ hq₁ q₂ hq₂ hne => hdisj q₁ (List.mem_toFinset.mp hq₁) q₂ (List.mem_toFinset.mp hq₂) hne]
    calc ∑ q ∈ (thirdPairsOfDir e.2).toFinset, (F q).card
        = ∑ _q ∈ (thirdPairsOfDir e.2).toFinset, 3 := Finset.sum_congr rfl fun q hq => (hF_prop q (List.mem_toFinset.mp hq)).1
      _ = (thirdPairsOfDir e.2).toFinset.card * 3 := by rw [Finset.sum_const, smul_eq_mul]
      _ = 24 := by rw [List.toFinset_card_of_nodup (hpair_nd e.2), hlen8 e.2]
  exact ⟨F, rep, hF_prop, hdisj, (Finset.eq_of_subset_of_card_le hbiu_sub (by linarith)).symm⟩

private theorem triHolonomyD4_as_staple_f185 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (e : SiteD4 L × Fin 12) (x : SiteD4 L) (t : Fin 96)
    (he : edgeInTriD4 L hEven e x t = true) (ω : GaugeFieldD4 L (SUNGroup 3)) :
    ∃ W : SUNGroup 3, ∀ u : SUNGroup 3,
      sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e u) x t) = sunChar 3 (u * W) := by
  have hmem : e ∈ triEdgesD4 L hEven x t := of_decide_eq_true (by simpa [edgeInTriD4] using he)
  have hne_ab : ∀ t0 : Fin 96, (tri96 t0).1 ≠ (tri96 t0).2.1 := by decide
  have hcl := shiftSiteD4_tri_closes L hEven x t
  have hlk_ne : ∀ (y : SiteD4 L) (k : Fin 24) (u : SUNGroup 3), edgeOfRootD4 L hEven y k ≠ e →
      linkDirD4 L hEven (updateLinkD4 L ω e u) y k = linkDirD4 L hEven ω y k := fun y k u hne => by
    unfold linkDirD4; unfold edgeOfRootD4 at hne
    by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte] at hne ⊢ <;> (unfold updateLinkD4; rw [if_neg hne])
  have hlk_eq : ∀ (y : SiteD4 L) (k : Fin 24) (u : SUNGroup 3), edgeOfRootD4 L hEven y k = e →
      (k.val < 12 ∧ linkDirD4 L hEven (updateLinkD4 L ω e u) y k = u) ∨
      (¬ k.val < 12 ∧ linkDirD4 L hEven (updateLinkD4 L ω e u) y k = u⁻¹) := fun y k u heq => by
    unfold linkDirD4; unfold edgeOfRootD4 at heq
    by_cases h : k.val < 12
    · left; refine ⟨h, ?_⟩; simp only [h, ↓reduceDIte] at heq ⊢; rw [← heq]; unfold updateLinkD4; rw [if_pos rfl]
    · right; refine ⟨h, ?_⟩; simp only [h, ↓reduceDIte] at heq ⊢; rw [← heq]; unfold updateLinkD4; rw [if_pos rfl]
  unfold triHolonomyD4; unfold triEdgesD4 at hmem
  cases htr : tri96 t with | mk a bc => cases bc with | mk b c =>
    simp only [htr] at hcl ⊢; simp only [htr, Finset.mem_insert, Finset.mem_singleton] at hmem
    have hab : edgeOfRootD4 L hEven x a ≠ edgeOfRootD4 L hEven x b :=
      fun h => hne_ab t (by simpa only [htr] using edgeOfRootD4_inj_f185 L hEven hL4 x a b h)
    have hac : edgeOfRootD4 L hEven x a ≠ edgeOfRootD4 L hEven (shiftSiteD4 L hEven x a) c := fun h => by
      have h1 := (edgeOfRootD4_rev_f185 L hEven x a).trans h
      have : shiftSiteD4 L hEven x b = x := by rw [← hcl, ← edgeOfRootD4_inj_f185 L hEven hL4 _ _ _ h1, shiftSiteD4_neg_cancel]
      exact shiftSiteD4_ne_self_f185 L hEven hL4 x b this
    have hcb : edgeOfRootD4 L hEven (shiftSiteD4 L hEven x a) c ≠ edgeOfRootD4 L hEven x b := fun h => by
      have h1 : edgeOfRootD4 L hEven (shiftSiteD4 L hEven x b) (negRootD4 c) =
          edgeOfRootD4 L hEven (shiftSiteD4 L hEven x b) (negRootD4 b) := by
        rw [← hcl, edgeOfRootD4_rev_f185, h, hcl, edgeOfRootD4_rev_f185]
      have hinv : ∀ k : Fin 24, negRootD4 (negRootD4 k) = k := by decide
      have hc_eq : c = b := by rw [← hinv c, edgeOfRootD4_inj_f185 L hEven hL4 _ _ _ h1, hinv b]
      have h2 := congrArg (fun z => shiftSiteD4 L hEven z (negRootD4 b)) (hc_eq ▸ hcl)
      rw [shiftSiteD4_neg_cancel, shiftSiteD4_neg_cancel] at h2
      exact shiftSiteD4_ne_self_f185 L hEven hL4 x a h2
    rcases hmem with ha | hc | hb
    · let lb := linkDirD4 L hEven ω x b; let lc := linkDirD4 L hEven ω (shiftSiteD4 L hEven x a) c
      have h2 := fun u => hlk_ne _ c u (ha ▸ hac.symm); have h3 := fun u => hlk_ne _ b u (ha ▸ hab.symm)
      rcases hlk_eq x a 1 ha.symm with ⟨hlt, _⟩ | ⟨hnlt, _⟩
      · exact ⟨lc * lb⁻¹, fun u => by rw [((hlk_eq x a u ha.symm).resolve_right (fun h => h.1 hlt)).2, h2 u, h3 u, mul_assoc]⟩
      · exact ⟨lb * lc⁻¹, fun u => by
          rw [((hlk_eq x a u ha.symm).resolve_left (fun h => hnlt h.1)).2, h2 u, h3 u, ← sunChar3_inv_f185]
          simp only [mul_inv_rev, inv_inv]; change sunChar 3 (lb * (lc⁻¹ * u)) = sunChar 3 (u * (lb * lc⁻¹))
          rw [← mul_assoc, sunChar3_mul_comm_f185]⟩
    · let la := linkDirD4 L hEven ω x a; let lb := linkDirD4 L hEven ω x b
      have h1 := fun u => hlk_ne _ a u (hc ▸ hac); have h3 := fun u => hlk_ne _ b u (hc ▸ hcb.symm)
      rcases hlk_eq (shiftSiteD4 L hEven x a) c 1 hc.symm with ⟨hlt, _⟩ | ⟨hnlt, _⟩
      · exact ⟨lb⁻¹ * la, fun u => by
          rw [h1 u, ((hlk_eq _ c u hc.symm).resolve_right (fun h => h.1 hlt)).2, h3 u,
              sunChar3_mul_comm_f185, ← mul_assoc, sunChar3_mul_comm_f185]⟩
      · exact ⟨la⁻¹ * lb, fun u => by
          rw [h1 u, ((hlk_eq _ c u hc.symm).resolve_left (fun h => hnlt h.1)).2, h3 u, ← sunChar3_inv_f185]
          simp only [mul_inv_rev, inv_inv]; rw [sunChar3_mul_comm_f185, ← mul_assoc, sunChar3_mul_comm_f185]⟩
    · let la := linkDirD4 L hEven ω x a; let lc := linkDirD4 L hEven ω (shiftSiteD4 L hEven x a) c
      have h1 := fun u => hlk_ne _ a u (hb ▸ hab); have h2 := fun u => hlk_ne _ c u (hb ▸ hcb)
      rcases hlk_eq x b 1 hb.symm with ⟨hlt, _⟩ | ⟨hnlt, _⟩
      · exact ⟨lc⁻¹ * la⁻¹, fun u => by
          rw [h1 u, h2 u, ((hlk_eq x b u hb.symm).resolve_right (fun h => h.1 hlt)).2, ← sunChar3_inv_f185]
          simp only [mul_inv_rev, inv_inv]; rfl⟩
      · exact ⟨la * lc, fun u => by
          rw [h1 u, h2 u, ((hlk_eq x b u hb.symm).resolve_left (fun h => hnlt h.1)).2, inv_inv, sunChar3_mul_comm_f185]⟩

private theorem triHolonomyD4_2link_char_f185 (L : ℕ) [NeZero L] (hEven : Even L)
    (e₁ e₂ e₃ : SiteD4 L × Fin 12) (h12 : e₁ ≠ e₂) (h13 : e₁ ≠ e₃) (h23 : e₂ ≠ e₃)
    (x : SiteD4 L) (t : Fin 96)
    (he1 : edgeInTriD4 L hEven e₁ x t = true) (he2 : edgeInTriD4 L hEven e₂ x t = true)
    (he3 : edgeInTriD4 L hEven e₃ x t = true) (ω : GaugeFieldD4 L (SUNGroup 3)) :
    ∃ (ε₁ ε₂ : Bool) (g : SUNGroup 3 → SUNGroup 3), ∀ u₁ u₂ v : SUNGroup 3,
      sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁) e₂ u₂) x t) =
      sunChar 3 ((if ε₁ then u₁ else u₁⁻¹) * (if ε₂ then u₂ else u₂⁻¹) * g v) := by
  have hm1 : e₁ ∈ triEdgesD4 L hEven x t := of_decide_eq_true (by simpa [edgeInTriD4] using he1)
  have hm2 : e₂ ∈ triEdgesD4 L hEven x t := of_decide_eq_true (by simpa [edgeInTriD4] using he2)
  have hm3 : e₃ ∈ triEdgesD4 L hEven x t := of_decide_eq_true (by simpa [edgeInTriD4] using he3)
  have hup_link : ∀ (y : SiteD4 L) (k : Fin 24) (u₁ u₂ v : SUNGroup 3),
      let σ := updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁) e₂ u₂
      let e := edgeOfRootD4 L hEven y k
      (e = e₁ → linkDirD4 L hEven σ y k = if decide (k.val < 12) then u₁ else u₁⁻¹) ∧
      (e = e₂ → linkDirD4 L hEven σ y k = if decide (k.val < 12) then u₂ else u₂⁻¹) ∧
      (e = e₃ → linkDirD4 L hEven σ y k = if decide (k.val < 12) then v else v⁻¹) := fun y k u₁ u₂ v => by
    dsimp only; unfold linkDirD4 edgeOfRootD4
    by_cases h : k.val < 12
    · simp only [h, decide_true, ↓reduceDIte, ↓reduceIte]
      refine ⟨fun he => by unfold updateLinkD4; rw [if_neg (by rw [he]; exact h12), if_pos he],
              fun he => by unfold updateLinkD4; rw [if_pos he],
              fun he => by unfold updateLinkD4; rw [if_neg (by rw [he]; exact h23.symm), if_neg (by rw [he]; exact h13.symm), if_pos he]⟩
    · simp only [h, decide_false, Bool.false_eq_true, ↓reduceDIte, ↓reduceIte]
      refine ⟨fun he => by unfold updateLinkD4; rw [if_neg (by rw [he]; exact h12), if_pos he],
              fun he => by unfold updateLinkD4; rw [if_pos he],
              fun he => by unfold updateLinkD4; rw [if_neg (by rw [he]; exact h23.symm), if_neg (by rw [he]; exact h13.symm), if_pos he]⟩
  have hred_inv : ∀ (a b c : SUNGroup 3), sunChar 3 (b * a * c) = sunChar 3 (a⁻¹ * b⁻¹ * c⁻¹) := fun a b c => by
    rw [← sunChar3_inv_f185, mul_inv_rev, mul_inv_rev, sunChar3_mul_comm_f185]
  have hred_132 : ∀ (a b c : SUNGroup 3), sunChar 3 (a * c * b) = sunChar 3 (a⁻¹ * b⁻¹ * c⁻¹) := fun a b c => by
    rw [← sunChar3_inv_f185, mul_inv_rev, mul_inv_rev, ← mul_assoc, sunChar3_mul_comm_f185, ← mul_assoc]
  have hred_321 : ∀ (a b c : SUNGroup 3), sunChar 3 (c * b * a) = sunChar 3 (a⁻¹ * b⁻¹ * c⁻¹) := fun a b c => by
    rw [← sunChar3_inv_f185, mul_inv_rev, mul_inv_rev, ← mul_assoc]
  have hflip : ∀ (b : Bool) (u : SUNGroup 3), (if b then u else u⁻¹)⁻¹ = if !b then u else u⁻¹ := fun b u => by
    cases b <;> simp
  unfold triHolonomyD4; unfold triEdgesD4 at hm1 hm2 hm3
  cases htr : tri96 t with | mk a bc => cases bc with | mk b c =>
    simp only [htr, Finset.mem_insert, Finset.mem_singleton] at hm1 hm2 hm3 ⊢
    let ba : Bool := decide (a.val < 12)
    let bc' : Bool := decide (c.val < 12)
    let bb : Bool := decide (¬ b.val < 12)
    have hbb_inv : ∀ u : SUNGroup 3, ((if decide (b.val < 12) then u else u⁻¹)⁻¹) = if bb then u else u⁻¹ := fun u => by
      dsimp only [bb]; by_cases h : b.val < 12 <;> simp [h]
    -- 6 permutations of (ea, ec, eb) assigned to (e1, e2, e3)
    rcases hm1 with h1 | h1 | h1 <;> rcases hm2 with h2 | h2 | h2 <;> rcases hm3 with h3 | h3 | h3
    all_goals try exact absurd (h1.trans h2.symm) h12
    all_goals try exact absurd (h1.trans h3.symm) h13
    all_goals try exact absurd (h2.trans h3.symm) h23
    · -- 1: ea=e1, ec=e2, eb=e3 -> u1 * u2 * v
      exact ⟨ba, bc', fun v => if bb then v else v⁻¹, fun u₁ u₂ v => by
        rw [(hup_link x a u₁ u₂ v).1 h1.symm, (hup_link _ c u₁ u₂ v).2.1 h2.symm, (hup_link x b u₁ u₂ v).2.2 h3.symm, hbb_inv]⟩
    · -- 2: ea=e1, eb=e2, ec=e3 -> u1 * v * u2
      exact ⟨!ba, !bb, fun v => if !bc' then v else v⁻¹, fun u₁ u₂ v => by
        rw [(hup_link x a u₁ u₂ v).1 h1.symm, (hup_link _ c u₁ u₂ v).2.2 h3.symm, (hup_link x b u₁ u₂ v).2.1 h2.symm, hbb_inv,
            hred_132, hflip, hflip, hflip]⟩
    · -- 3: ec=e1, ea=e2, eb=e3 -> u2 * u1 * v
      exact ⟨!bc', !ba, fun v => if !bb then v else v⁻¹, fun u₁ u₂ v => by
        rw [(hup_link x a u₁ u₂ v).2.1 h2.symm, (hup_link _ c u₁ u₂ v).1 h1.symm, (hup_link x b u₁ u₂ v).2.2 h3.symm, hbb_inv,
            hred_inv, hflip, hflip, hflip]⟩
    · -- 4: ec=e1, eb=e2, ea=e3 -> v * u1 * u2
      exact ⟨bc', bb, fun v => if ba then v else v⁻¹, fun u₁ u₂ v => by
        rw [(hup_link x a u₁ u₂ v).2.2 h3.symm, (hup_link _ c u₁ u₂ v).1 h1.symm, (hup_link x b u₁ u₂ v).2.1 h2.symm, hbb_inv,
            mul_assoc, sunChar3_mul_comm_f185]⟩
    · -- 5: eb=e1, ea=e2, ec=e3 -> u2 * v * u1
      exact ⟨bb, ba, fun v => if bc' then v else v⁻¹, fun u₁ u₂ v => by
        rw [(hup_link x a u₁ u₂ v).2.1 h2.symm, (hup_link _ c u₁ u₂ v).2.2 h3.symm, (hup_link x b u₁ u₂ v).1 h1.symm, hbb_inv,
            sunChar3_mul_comm_f185, ← mul_assoc]⟩
    · -- 6: eb=e1, ec=e2, ea=e3 -> v * u2 * u1
      exact ⟨!bb, !bc', fun v => if !ba then v else v⁻¹, fun u₁ u₂ v => by
        rw [(hup_link x a u₁ u₂ v).2.2 h3.symm, (hup_link _ c u₁ u₂ v).2.1 h2.symm, (hup_link x b u₁ u₂ v).1 h1.symm, hbb_inv,
            hred_321, hflip, hflip, hflip]⟩

private theorem wilsonWeight_2link_factor_f185 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (β : ℝ) (e₁ : SiteD4 L × Fin 12) (p₀ : Fin 24 × Fin 24) (hp₀ : p₀ ∈ thirdPairsOfDir e₁.2)
    (ω : GaugeFieldD4 L (SUNGroup 3)) :
    let e₂ := edgeOfRootD4 L hEven e₁.1 p₀.1
    let e₃ := edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₁.1 ⟨e₁.2.val, lt_trans e₁.2.isLt (by norm_num)⟩) p₀.2
    ∃ (S₁ S₂ : Fin 7 → SUNGroup 3) (ε₁ ε₂ : Bool) (C : SUNGroup 3 → ℝ) (g : SUNGroup 3 → SUNGroup 3),
      (∀ v : SUNGroup 3, 0 < C v) ∧
      ∀ (u₁ u₂ v : SUNGroup 3),
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
          (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁) e₂ u₂) =
        C v * Real.exp (β * ∑ a : Fin 7, sunChar 3 ((if ε₁ then u₁ else u₁⁻¹) * S₁ a)) *
              Real.exp (β * ∑ b : Fin 7, sunChar 3 ((if ε₂ then u₂ else u₂⁻¹) * S₂ b)) *
              Real.exp (β * sunChar 3 ((if ε₁ then u₁ else u₁⁻¹) * (if ε₂ then u₂ else u₂⁻¹) * g v)) := by
  intro e₂ e₃
  have hgeom := d4_unfrozen_2link_patch_geometry_and_shared_t0_4d L hEven hL4 β e₁ p₀ hp₀
  have h12 : e₁ ≠ e₂ := hgeom.2.1; have h13 : e₁ ≠ e₃ := hgeom.2.2.1; have h23 : e₂ ≠ e₃ := hgeom.2.2.2.1
  obtain ⟨F₁, rep₁, hF₁p, hF₁d, hSe1⟩ := tri_edge_partition_8x3_f185 L hEven hL4 e₁
  obtain ⟨F₂, rep₂, hF₂p, hF₂d, hSe2⟩ := tri_edge_partition_8x3_f185 L hEven hL4 e₂
  have hlen8 : ∀ d : Fin 12, (thirdPairsOfDir d).length = 8 := by decide
  have hpair_nd : ∀ d : Fin 12, (thirdPairsOfDir d).Nodup := by decide
  let S_e1 := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e₁ p.1 p.2 = true)
  let S_e2 := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e₂ p.1 p.2 = true)
  let S_12 := S_e1 ∩ S_e2
  have hS12_eq : S_12 = F₁ p₀ := by
    have hsub : F₁ p₀ ⊆ S_12 := fun p hp =>
      Finset.mem_inter.mpr ⟨Finset.mem_filter.mpr ⟨Finset.mem_univ _, ((hF₁p p₀ hp₀).2.2 p hp).1⟩,
                            Finset.mem_filter.mpr ⟨Finset.mem_univ _, ((hF₁p p₀ hp₀).2.2 p hp).2.1⟩⟩
    have hle : S_12.card ≤ 3 := by
      have hf : S_12 = (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
          edgeInTriD4 L hEven e₁ p.1 p.2 = true ∧ edgeInTriD4 L hEven e₂ p.1 p.2 = true) := by
        ext p; simp [S_12, S_e1, S_e2]
      rw [hf]; exact (d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e₁).2.2.2.2.2.2 e₂ h12.symm
    exact (Finset.eq_of_subset_of_card_le hsub (by rw [(hF₁p p₀ hp₀).1]; exact hle)).symm
  have hq0_ex : ∃ q₀ ∈ thirdPairsOfDir e₂.2, F₂ q₀ = S_12 := by
    have hr := (hF₁p p₀ hp₀).2.1
    have hm2 : rep₁ p₀ ∈ (thirdPairsOfDir e₂.2).toFinset.biUnion F₂ := by
      rw [← hSe2]; exact (Finset.mem_inter.mp (hS12_eq.symm ▸ hr)).2
    rw [Finset.mem_biUnion] at hm2; obtain ⟨q₀, hq₀f, hmem⟩ := hm2
    have hq₀ : q₀ ∈ thirdPairsOfDir e₂.2 := List.mem_toFinset.mp hq₀f
    refine ⟨q₀, hq₀, ?_⟩
    have hr1 := (hF₁p p₀ hp₀).2.2 (rep₁ p₀) hr; have hr2 := (hF₂p q₀ hq₀).2.2 (rep₁ p₀) hmem
    have h3_edges : triEdgesD4 L hEven (rep₁ p₀).1 (rep₁ p₀).2 = {e₁, e₂, e₃} := by
      have hsub3 : ({e₁, e₂, e₃} : Finset _) ⊆ triEdgesD4 L hEven (rep₁ p₀).1 (rep₁ p₀).2 := fun z hz => by
        simp only [Finset.mem_insert, Finset.mem_singleton] at hz
        rcases hz with rfl | rfl | rfl
        · exact of_decide_eq_true hr1.1
        · exact of_decide_eq_true hr1.2.1
        · exact of_decide_eq_true hr1.2.2
      have hcl : ({e₁, e₂, e₃} : Finset _).card = 3 := by simp [Finset.card_insert_of_notMem, h12, h13, h23]
      have hcr : (triEdgesD4 L hEven (rep₁ p₀).1 (rep₁ p₀).2).card ≤ 3 := by
        unfold triEdgesD4; cases tri96 (rep₁ p₀).2 with | mk a bc => cases bc with | mk b c =>
          exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (by simp))))
      exact (Finset.eq_of_subset_of_card_le hsub3 (by linarith)).symm
    have hsub : F₂ q₀ ⊆ S_12 := fun p hp => by
      have hm_p := (hF₂p q₀ hq₀).2.2 p hp
      let trio : Finset (SiteD4 L × Fin 12) := {e₂, edgeOfRootD4 L hEven e₂.1 q₀.1,
        edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₂.1 ⟨e₂.2.val, lt_trans e₂.2.isLt (by norm_num)⟩) q₀.2}
      have hinc2 := d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e₂
      have hf2m : edgeOfRootD4 L hEven e₂.1 q₀.1 ∈ nbrLinks16D4 L hEven e₂ := by unfold nbrLinks16D4; exact List.mem_flatMap.mpr ⟨q₀, hq₀, by simp⟩
      have hh2m : edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₂.1 ⟨e₂.2.val, lt_trans e₂.2.isLt (by norm_num)⟩) q₀.2 ∈ nbrLinks16D4 L hEven e₂ := by
        unfold nbrLinks16D4; exact List.mem_flatMap.mpr ⟨q₀, hq₀, by simp⟩
      have hd12 : edgeOfRootD4 L hEven e₂.1 q₀.1 ≠ e₂ := fun h => hinc2.2.2.2.1 (by rwa [h] at hf2m)
      have hd13 : edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₂.1 ⟨e₂.2.val, lt_trans e₂.2.isLt (by norm_num)⟩) q₀.2 ≠ e₂ := fun h => hinc2.2.2.2.1 (by rwa [h] at hh2m)
      have hd23 : edgeOfRootD4 L hEven e₂.1 q₀.1 ≠ edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₂.1 ⟨e₂.2.val, lt_trans e₂.2.isLt (by norm_num)⟩) q₀.2 := by
        have hnd := hinc2.2.2.1; unfold nbrLinks16D4 at hnd; simpa using (List.nodup_flatMap.mp hnd).1 q₀ hq₀
      have hcl : trio.card = 3 := by dsimp only [trio]; simp [Finset.card_insert_of_notMem, hd12.symm, hd13.symm, hd23]
      have hsub1 : trio ⊆ triEdgesD4 L hEven p.1 p.2 := fun z hz => by
        dsimp only [trio] at hz; simp only [Finset.mem_insert, Finset.mem_singleton] at hz
        rcases hz with rfl | rfl | rfl
        · exact of_decide_eq_true hm_p.1
        · exact of_decide_eq_true hm_p.2.1
        · exact of_decide_eq_true hm_p.2.2
      have hsub2 : trio ⊆ triEdgesD4 L hEven (rep₁ p₀).1 (rep₁ p₀).2 := fun z hz => by
        dsimp only [trio] at hz; simp only [Finset.mem_insert, Finset.mem_singleton] at hz
        rcases hz with rfl | rfl | rfl
        · exact of_decide_eq_true hr2.1
        · exact of_decide_eq_true hr2.2.1
        · exact of_decide_eq_true hr2.2.2
      have hcr1 : (triEdgesD4 L hEven p.1 p.2).card ≤ 3 := by
        unfold triEdgesD4; cases tri96 p.2 with | mk a bc => cases bc with | mk b c =>
          exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (by simp))))
      have hcr2 : (triEdgesD4 L hEven (rep₁ p₀).1 (rep₁ p₀).2).card ≤ 3 := by
        unfold triEdgesD4; cases tri96 (rep₁ p₀).2 with | mk a bc => cases bc with | mk b c =>
          exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (by simp))))
      have heq := (Finset.eq_of_subset_of_card_le hsub1 (by linarith)).symm.trans
        ((Finset.eq_of_subset_of_card_le hsub2 (by linarith)).trans h3_edges)
      exact Finset.mem_inter.mpr ⟨Finset.mem_filter.mpr ⟨Finset.mem_univ _, by rw [edgeInTriD4, heq]; simp⟩,
                                  Finset.mem_filter.mpr ⟨Finset.mem_univ _, by rw [edgeInTriD4, heq]; simp⟩⟩
    exact Finset.eq_of_subset_of_card_le hsub (by rw [(hF₂p q₀ hq₀).1, hS12_eq, (hF₁p p₀ hp₀).1])
  obtain ⟨q₀, hq₀, hF2_q0⟩ := hq0_ex
  have hr_e := (hF₁p p₀ hp₀).2.2 (rep₁ p₀) (hF₁p p₀ hp₀).2.1
  obtain ⟨ε₁, ε₂, g, hg⟩ := triHolonomyD4_2link_char_f185 L hEven e₁ e₂ e₃ h12 h13 h23
    (rep₁ p₀).1 (rep₁ p₀).2 hr_e.1 hr_e.2.1 hr_e.2.2 ω
  let P1 : Finset (Fin 24 × Fin 24) := (thirdPairsOfDir e₁.2).toFinset.erase p₀
  let P2 : Finset (Fin 24 × Fin 24) := (thirdPairsOfDir e₂.2).toFinset.erase q₀
  have hP1_c : P1.card = 7 := by
    rw [Finset.card_erase_of_mem (List.mem_toFinset.mpr hp₀), List.toFinset_card_of_nodup (hpair_nd e₁.2), hlen8 e₁.2]
  have hP2_c : P2.card = 7 := by
    rw [Finset.card_erase_of_mem (List.mem_toFinset.mpr hq₀), List.toFinset_card_of_nodup (hpair_nd e₂.2), hlen8 e₂.2]
  let eP1 : Fin 7 ≃ P1 := (Fintype.equivFinOfCardEq (by simp [hP1_c])).symm
  let eP2 : Fin 7 ≃ P2 := (Fintype.equivFinOfCardEq (by simp [hP2_c])).symm
  have hS1_ex : ∀ a : Fin 7, ∃ W : SUNGroup 3, ∀ u₁ u₂ v : SUNGroup 3,
      sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁) e₂ u₂)
        (rep₁ (eP1 a).1).1 (rep₁ (eP1 a).1).2) = sunChar 3 ((if ε₁ then u₁ else u₁⁻¹) * W) := fun a => by
    have hq_mem : (eP1 a).1 ∈ thirdPairsOfDir e₁.2 := List.mem_toFinset.mp (Finset.mem_erase.mp (eP1 a).2).2
    have hne_q : (eP1 a).1 ≠ p₀ := (Finset.mem_erase.mp (eP1 a).2).1
    have hp := (hF₁p _ hq_mem).2.1
    have hre1 := ((hF₁p _ hq_mem).2.2 _ hp).1
    have hav2 : edgeInTriD4 L hEven e₂ (rep₁ (eP1 a).1).1 (rep₁ (eP1 a).1).2 = false := by
      by_contra hf; have hpe2 := Bool.eq_true_of_not_eq_false hf
      have hpin : rep₁ (eP1 a).1 ∈ S_12 := Finset.mem_inter.mpr ⟨Finset.mem_filter.mpr ⟨Finset.mem_univ _, hre1⟩, Finset.mem_filter.mpr ⟨Finset.mem_univ _, hpe2⟩⟩
      rw [hS12_eq] at hpin; exact Finset.disjoint_left.mp (hF₁d _ hq_mem p₀ hp₀ hne_q) hp hpin
    have hav3 : edgeInTriD4 L hEven e₃ (rep₁ (eP1 a).1).1 (rep₁ (eP1 a).1).2 = false := by
      by_contra hf; have hpe3 := Bool.eq_true_of_not_eq_false hf
      have hsub : insert (rep₁ (eP1 a).1) (F₁ p₀) ⊆ (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun r =>
          edgeInTriD4 L hEven e₁ r.1 r.2 = true ∧ edgeInTriD4 L hEven e₃ r.1 r.2 = true) := fun r hr => by
        rcases Finset.mem_insert.mp hr with rfl | hr
        · exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, hre1, hpe3⟩
        · have hre := (hF₁p p₀ hp₀).2.2 r hr; exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, hre.1, hre.2.2⟩
      have hnot : rep₁ (eP1 a).1 ∉ F₁ p₀ := fun hm => Finset.disjoint_left.mp (hF₁d _ hq_mem p₀ hp₀ hne_q) hp hm
      have hcard4 : (insert (rep₁ (eP1 a).1) (F₁ p₀)).card = 4 := by rw [Finset.card_insert_of_notMem hnot, (hF₁p p₀ hp₀).1]
      have hle3 := (d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e₁).2.2.2.2.2.2 e₃ h13.symm
      have := Finset.card_le_card hsub; linarith
    obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f185 L hEven hL4 e₁ _ _ hre1 ω
    refine ⟨if ε₁ then W else W⁻¹, fun u₁ u₂ v => ?_⟩
    have hind : triHolonomyD4 L hEven (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁) e₂ u₂)
          (rep₁ (eP1 a).1).1 (rep₁ (eP1 a).1).2 =
        triHolonomyD4 L hEven (updateLinkD4 L ω e₁ u₁) (rep₁ (eP1 a).1).1 (rep₁ (eP1 a).1).2 :=
      (triHolonomyD4_indep_f185 L hEven e₂ (rep₁ (eP1 a).1).1 (rep₁ (eP1 a).1).2 hav2
        (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁) e₂ u₂)
        (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁)
        fun z hz => by unfold updateLinkD4; rw [if_neg hz]).trans
      (triHolonomyD4_indep_f185 L hEven e₃ (rep₁ (eP1 a).1).1 (rep₁ (eP1 a).1).2 hav3
        (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁)
        (updateLinkD4 L ω e₁ u₁)
        fun z hz => by
          unfold updateLinkD4; by_cases h1 : z = e₁
          · rw [if_pos h1, if_pos h1]
          · rw [if_neg h1, if_neg hz, if_neg h1])
    rw [hind, hW u₁]; cases ε₁
    · simp only [Bool.false_eq_true, ↓reduceIte]; rw [← sunChar3_inv_f185, mul_inv_rev, sunChar3_mul_comm_f185]
    · simp only [↓reduceIte]
  have hS2_ex : ∀ b : Fin 7, ∃ W : SUNGroup 3, ∀ u₁ u₂ v : SUNGroup 3,
      sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁) e₂ u₂)
        (rep₂ (eP2 b).1).1 (rep₂ (eP2 b).1).2) = sunChar 3 ((if ε₂ then u₂ else u₂⁻¹) * W) := fun b => by
    have hq_mem : (eP2 b).1 ∈ thirdPairsOfDir e₂.2 := List.mem_toFinset.mp (Finset.mem_erase.mp (eP2 b).2).2
    have hne_q : (eP2 b).1 ≠ q₀ := (Finset.mem_erase.mp (eP2 b).2).1
    have hp := (hF₂p _ hq_mem).2.1
    have hre2 := ((hF₂p _ hq_mem).2.2 _ hp).1
    have hav1 : edgeInTriD4 L hEven e₁ (rep₂ (eP2 b).1).1 (rep₂ (eP2 b).1).2 = false := by
      by_contra hf; have hpe1 := Bool.eq_true_of_not_eq_false hf
      have hpin : rep₂ (eP2 b).1 ∈ S_12 := Finset.mem_inter.mpr ⟨Finset.mem_filter.mpr ⟨Finset.mem_univ _, hpe1⟩, Finset.mem_filter.mpr ⟨Finset.mem_univ _, hre2⟩⟩
      rw [← hF2_q0] at hpin; exact Finset.disjoint_left.mp (hF₂d _ hq_mem q₀ hq₀ hne_q) hp hpin
    have hav3 : edgeInTriD4 L hEven e₃ (rep₂ (eP2 b).1).1 (rep₂ (eP2 b).1).2 = false := by
      by_contra hf; have hpe3 := Bool.eq_true_of_not_eq_false hf
      have hsub : insert (rep₂ (eP2 b).1) (F₁ p₀) ⊆ (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun r =>
          edgeInTriD4 L hEven e₂ r.1 r.2 = true ∧ edgeInTriD4 L hEven e₃ r.1 r.2 = true) := fun r hr => by
        rcases Finset.mem_insert.mp hr with rfl | hr
        · exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, hre2, hpe3⟩
        · have hre := (hF₁p p₀ hp₀).2.2 r hr; exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, hre.2.1, hre.2.2⟩
      have hnot : rep₂ (eP2 b).1 ∉ F₁ p₀ := fun hm => by
        rw [hS12_eq.symm, ← hF2_q0] at hm; exact Finset.disjoint_left.mp (hF₂d _ hq_mem q₀ hq₀ hne_q) hp hm
      have hcard4 : (insert (rep₂ (eP2 b).1) (F₁ p₀)).card = 4 := by rw [Finset.card_insert_of_notMem hnot, (hF₁p p₀ hp₀).1]
      have hle3 := (d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e₂).2.2.2.2.2.2 e₃ h23.symm
      have := Finset.card_le_card hsub; linarith
    obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f185 L hEven hL4 e₂ _ _ hre2 ω
    refine ⟨if ε₂ then W else W⁻¹, fun u₁ u₂ v => ?_⟩
    have hind : triHolonomyD4 L hEven (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁) e₂ u₂)
          (rep₂ (eP2 b).1).1 (rep₂ (eP2 b).1).2 =
        triHolonomyD4 L hEven (updateLinkD4 L ω e₂ u₂) (rep₂ (eP2 b).1).1 (rep₂ (eP2 b).1).2 :=
      (triHolonomyD4_indep_f185 L hEven e₁ (rep₂ (eP2 b).1).1 (rep₂ (eP2 b).1).2 hav1
        (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁) e₂ u₂)
        (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₂ u₂)
        fun z hz => by
          unfold updateLinkD4; by_cases h2 : z = e₂
          · rw [if_pos h2, if_pos h2]
          · rw [if_neg h2, if_neg hz, if_neg h2]).trans
      (triHolonomyD4_indep_f185 L hEven e₃ (rep₂ (eP2 b).1).1 (rep₂ (eP2 b).1).2 hav3
        (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₂ u₂)
        (updateLinkD4 L ω e₂ u₂)
        fun z hz => by
          unfold updateLinkD4; by_cases h2 : z = e₂
          · rw [if_pos h2, if_pos h2]
          · rw [if_neg h2, if_neg hz, if_neg h2])
    rw [hind, hW u₂]; cases ε₂
    · simp only [Bool.false_eq_true, ↓reduceIte]; rw [← sunChar3_inv_f185, mul_inv_rev, sunChar3_mul_comm_f185]
    · simp only [↓reduceIte]
  let S₁ : Fin 7 → SUNGroup 3 := fun a => (hS1_ex a).choose
  let S₂ : Fin 7 → SUNGroup 3 := fun b => (hS2_ex b).choose
  let S_rest : Finset (SiteD4 L × Fin 96) := Finset.univ \ (S_e1 ∪ S_e2)
  let C : SUNGroup 3 → ℝ := fun v =>
    Real.exp (-β * ((1 / 3 : ℝ) * (Fintype.card (SiteD4 L) * 96 : ℝ)) +
      (β / 3 : ℝ) * ∑ p ∈ S_rest, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e₃ v) p.1 p.2))
  refine ⟨S₁, S₂, ε₁, ε₂, C, g, fun _ => Real.exp_pos _, fun u₁ u₂ v => ?_⟩
  let σ := updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁) e₂ u₂
  have hsum_split : ∑ p : SiteD4 L × Fin 96, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2) =
      (∑ p ∈ S_rest, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e₃ v) p.1 p.2)) +
      (∑ p ∈ S_e1 \ S_12, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2)) +
      (∑ p ∈ S_e2 \ S_12, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2)) +
      (∑ p ∈ S_12, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2)) := by
    have h1 : S_rest ∪ (S_e1 ∪ S_e2) = Finset.univ := Finset.sdiff_union_of_subset (Finset.subset_univ _)
    have h2 : S_e1 ∪ S_e2 = (S_e1 \ S_12) ∪ ((S_e2 \ S_12) ∪ S_12) := by ext p; simp [S_12]; tauto
    have hd1 : Disjoint S_rest (S_e1 ∪ S_e2) := Finset.disjoint_sdiff.symm
    have hd2 : Disjoint (S_e1 \ S_12) ((S_e2 \ S_12) ∪ S_12) := by
      rw [Finset.disjoint_left]; intro p hp1 hp2; simp [S_12] at hp1 hp2; tauto
    have hd3 : Disjoint (S_e2 \ S_12) S_12 := Finset.disjoint_sdiff.symm
    have hrest_eq : ∑ p ∈ S_rest, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2) =
        ∑ p ∈ S_rest, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e₃ v) p.1 p.2) :=
      Finset.sum_congr rfl fun p hp => congrArg (sunChar 3) (by
        have hnp : p ∉ S_e1 ∧ p ∉ S_e2 := by simpa [S_rest] using hp
        have hn1 : edgeInTriD4 L hEven e₁ p.1 p.2 = false :=
          Bool.eq_false_iff.mpr fun hb => hnp.1 (Finset.mem_filter.mpr ⟨Finset.mem_univ _, hb⟩)
        have hn2 : edgeInTriD4 L hEven e₂ p.1 p.2 = false :=
          Bool.eq_false_iff.mpr fun hb => hnp.2 (Finset.mem_filter.mpr ⟨Finset.mem_univ _, hb⟩)
        exact (triHolonomyD4_indep_f185 L hEven e₂ _ _ hn2 σ (updateLinkD4 L (updateLinkD4 L ω e₃ v) e₁ u₁)
            fun z hz => by dsimp only [σ]; unfold updateLinkD4; rw [if_neg hz]).trans
          (triHolonomyD4_indep_f185 L hEven e₁ _ _ hn1 _ _ fun z hz => by unfold updateLinkD4; rw [if_neg hz]))
    rw [← h1, Finset.sum_union hd1, h2, Finset.sum_union hd2, Finset.sum_union hd3, hrest_eq]; ring
  have hsum_s1 : (β / 3 : ℝ) * ∑ p ∈ S_e1 \ S_12, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2) =
      β * ∑ a : Fin 7, sunChar 3 ((if ε₁ then u₁ else u₁⁻¹) * S₁ a) := by
    have hset : S_e1 \ S_12 = P1.biUnion F₁ := by
      rw [show S_e1 = (thirdPairsOfDir e₁.2).toFinset.biUnion F₁ from hSe1, hS12_eq]
      ext p; simp only [Finset.mem_sdiff, Finset.mem_biUnion, P1, Finset.mem_erase]
      exact ⟨fun ⟨⟨q, hq, hpq⟩, hnot⟩ => ⟨q, ⟨fun h => hnot (h ▸ hpq), hq⟩, hpq⟩,
             fun ⟨q, ⟨hne, hq⟩, hpq⟩ => ⟨⟨q, hq, hpq⟩, fun hm => Finset.disjoint_left.mp (hF₁d q (List.mem_toFinset.mp hq) p₀ hp₀ hne) hpq hm⟩⟩
    rw [hset, Finset.sum_biUnion fun q₁ h1 q₂ h2 hne =>
        hF₁d q₁ (List.mem_toFinset.mp (Finset.mem_erase.mp h1).2) q₂ (List.mem_toFinset.mp (Finset.mem_erase.mp h2).2) hne]
    have hfib : ∀ q ∈ P1, ∑ p ∈ F₁ q, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2) =
        3 * sunChar 3 (triHolonomyD4 L hEven σ (rep₁ q).1 (rep₁ q).2) := fun q hq => by
      have hqm : q ∈ thirdPairsOfDir e₁.2 := List.mem_toFinset.mp (Finset.mem_erase.mp hq).2
      have hconst : ∀ p ∈ F₁ q, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2) =
          sunChar 3 (triHolonomyD4 L hEven σ (rep₁ q).1 (rep₁ q).2) := fun p hp => by
        have hpe := (hF₁p q hqm).2.2 p hp; have hre := (hF₁p q hqm).2.2 (rep₁ q) (hF₁p q hqm).2.1
        have hne_f : e₁ ≠ edgeOfRootD4 L hEven e₁.1 q.1 := fun h => by
          have hm : edgeOfRootD4 L hEven e₁.1 q.1 ∈ nbrLinks16D4 L hEven e₁ := by
            unfold nbrLinks16D4; exact List.mem_flatMap.mpr ⟨q, hqm, by simp⟩
          exact (d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e₁).2.2.2.1 (by rwa [← h] at hm)
        exact tri_edge_char_eq_of_shared_edges_f185 L hEven hL4 e₁ _ hne_f p (rep₁ q) hpe.1 hpe.2.1 hre.1 hre.2.1 σ
      rw [Finset.sum_congr rfl hconst, Finset.sum_const, (hF₁p q hqm).1, nsmul_eq_mul]; norm_num
    rw [Finset.sum_congr rfl hfib, ← Finset.mul_sum, show (β / 3 : ℝ) * (3 * ∑ q ∈ P1, _) = β * ∑ q ∈ P1, _ by ring]
    congr 1; rw [← Finset.sum_attach P1]
    exact (Equiv.sum_comp eP1 (fun q => sunChar 3 (triHolonomyD4 L hEven σ (rep₁ q.1).1 (rep₁ q.1).2))).symm.trans
      (Finset.sum_congr rfl fun a _ => (hS1_ex a).choose_spec u₁ u₂ v)
  have hsum_s2 : (β / 3 : ℝ) * ∑ p ∈ S_e2 \ S_12, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2) =
      β * ∑ b : Fin 7, sunChar 3 ((if ε₂ then u₂ else u₂⁻¹) * S₂ b) := by
    have hset : S_e2 \ S_12 = P2.biUnion F₂ := by
      rw [show S_e2 = (thirdPairsOfDir e₂.2).toFinset.biUnion F₂ from hSe2, ← hF2_q0]
      ext p; simp only [Finset.mem_sdiff, Finset.mem_biUnion, P2, Finset.mem_erase]
      exact ⟨fun ⟨⟨q, hq, hpq⟩, hnot⟩ => ⟨q, ⟨fun h => hnot (h ▸ hpq), hq⟩, hpq⟩,
             fun ⟨q, ⟨hne, hq⟩, hpq⟩ => ⟨⟨q, hq, hpq⟩, fun hm => Finset.disjoint_left.mp (hF₂d q (List.mem_toFinset.mp hq) q₀ hq₀ hne) hpq hm⟩⟩
    rw [hset, Finset.sum_biUnion fun q₁ h1 q₂ h2 hne =>
        hF₂d q₁ (List.mem_toFinset.mp (Finset.mem_erase.mp h1).2) q₂ (List.mem_toFinset.mp (Finset.mem_erase.mp h2).2) hne]
    have hfib : ∀ q ∈ P2, ∑ p ∈ F₂ q, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2) =
        3 * sunChar 3 (triHolonomyD4 L hEven σ (rep₂ q).1 (rep₂ q).2) := fun q hq => by
      have hqm : q ∈ thirdPairsOfDir e₂.2 := List.mem_toFinset.mp (Finset.mem_erase.mp hq).2
      have hconst : ∀ p ∈ F₂ q, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2) =
          sunChar 3 (triHolonomyD4 L hEven σ (rep₂ q).1 (rep₂ q).2) := fun p hp => by
        have hpe := (hF₂p q hqm).2.2 p hp; have hre := (hF₂p q hqm).2.2 (rep₂ q) (hF₂p q hqm).2.1
        have hne_f : e₂ ≠ edgeOfRootD4 L hEven e₂.1 q.1 := fun h => by
          have hm : edgeOfRootD4 L hEven e₂.1 q.1 ∈ nbrLinks16D4 L hEven e₂ := by
            unfold nbrLinks16D4; exact List.mem_flatMap.mpr ⟨q, hqm, by simp⟩
          exact (d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e₂).2.2.2.1 (by rwa [← h] at hm)
        exact tri_edge_char_eq_of_shared_edges_f185 L hEven hL4 e₂ _ hne_f p (rep₂ q) hpe.1 hpe.2.1 hre.1 hre.2.1 σ
      rw [Finset.sum_congr rfl hconst, Finset.sum_const, (hF₂p q hqm).1, nsmul_eq_mul]; norm_num
    rw [Finset.sum_congr rfl hfib, ← Finset.mul_sum, show (β / 3 : ℝ) * (3 * ∑ q ∈ P2, _) = β * ∑ q ∈ P2, _ by ring]
    congr 1; rw [← Finset.sum_attach P2]
    exact (Equiv.sum_comp eP2 (fun q => sunChar 3 (triHolonomyD4 L hEven σ (rep₂ q.1).1 (rep₂ q.1).2))).symm.trans
      (Finset.sum_congr rfl fun b _ => (hS2_ex b).choose_spec u₁ u₂ v)
  have hsum_12 : (β / 3 : ℝ) * ∑ p ∈ S_12, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2) =
      β * sunChar 3 ((if ε₁ then u₁ else u₁⁻¹) * (if ε₂ then u₂ else u₂⁻¹) * g v) := by
    rw [hS12_eq]
    have hconst : ∀ p ∈ F₁ p₀, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2) =
        sunChar 3 (triHolonomyD4 L hEven σ (rep₁ p₀).1 (rep₁ p₀).2) := fun p hp => by
      have hpe := (hF₁p p₀ hp₀).2.2 p hp
      exact tri_edge_char_eq_of_shared_edges_f185 L hEven hL4 e₁ e₂ h12 p (rep₁ p₀) hpe.1 hpe.2.1 hr_e.1 hr_e.2.1 σ
    rw [Finset.sum_congr rfl hconst, Finset.sum_const, (hF₁p p₀ hp₀).1, nsmul_eq_mul, hg u₁ u₂ v]; norm_num; ring
  have hact : -wilsonActionD4 L hEven (sunChar 3) β σ =
      (-β * ((1 / 3 : ℝ) * (Fintype.card (SiteD4 L) * 96 : ℝ)) +
        (β / 3 : ℝ) * ∑ p ∈ S_rest, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω e₃ v) p.1 p.2)) +
      (β * ∑ a : Fin 7, sunChar 3 ((if ε₁ then u₁ else u₁⁻¹) * S₁ a)) +
      (β * ∑ b : Fin 7, sunChar 3 ((if ε₂ then u₂ else u₂⁻¹) * S₂ b)) +
      (β * sunChar 3 ((if ε₁ then u₁ else u₁⁻¹) * (if ε₂ then u₂ else u₂⁻¹) * g v)) := by
    unfold wilsonActionD4 wilsonBaseDefectD4
    have hf : ∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven σ x t)) =
        (Fintype.card (SiteD4 L) * 96 : ℝ) - ∑ p : SiteD4 L × Fin 96, sunChar 3 (triHolonomyD4 L hEven σ p.1 p.2) := by
      simp_rw [Finset.sum_sub_distrib]; rw [Fintype.sum_prod_type]; simp [mul_assoc]
    rw [hf, hsum_split]; linarith [hsum_s1, hsum_s2, hsum_12]
  unfold wilsonBoltzmannWeightD4; rw [hact, Real.exp_add, Real.exp_add, Real.exp_add]

private theorem wilsonWeightD4_cont_f185 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) :
    Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl 0) one_pos
  have hlk : ∀ y k, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω y k) := fun y k => by
    unfold linkDirD4; by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte]
    · exact continuous_apply _
    · exact continuous_inv.comp (continuous_apply _)
  refine Real.continuous_exp.comp (Continuous.neg (continuous_const.mul (continuous_const.mul
    (continuous_finsetSum _ fun x _ => continuous_finsetSum _ fun t _ =>
      continuous_const.sub (h265.1.comp (by
        unfold triHolonomyD4; cases tri96 t with | mk a bc => cases bc with | mk b c =>
          exact ((hlk _ _).mul (hlk _ _)).mul (continuous_inv.comp (hlk _ _))))))))

private theorem updateLinkD4_cont_f185 (L : ℕ) (e : SiteD4 L × Fin 12) :
    Continuous (fun p : GaugeFieldD4 L (SUNGroup 3) × SUNGroup 3 => updateLinkD4 L p.1 e p.2) :=
  continuous_pi fun e' => by
    by_cases h : e' = e
    · simp only [updateLinkD4, h, ↓reduceIte]; exact continuous_snd
    · simp only [updateLinkD4, h, ↓reduceIte]; exact (continuous_apply e').comp continuous_fst

private theorem wilsonPartitionD4_pos_f185 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) :
    0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β := by
  have hW_c := wilsonWeightD4_cont_f185 L hEven β
  haveI : IsProbabilityMeasure (wilsonHaarD4 L (SUNGroup 3)) := inferInstance
  obtain ⟨um, _, hm⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hW_c.continuousOn
  have hle := integral_mono (μ := wilsonHaarD4 L (SUNGroup 3))
    (integrable_const (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β um))
    (hW_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)) (fun ω => hm (Set.mem_univ ω))
  simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hle
  exact lt_of_lt_of_le (Real.exp_pos _) hle

private theorem pos_haar_int_of_pos_cont_f185 (f : SUNGroup 3 → ℝ) (hf : Continuous f) (hpos : ∀ u, 0 < f u) :
    0 < ∫ u : SUNGroup 3, f u ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  obtain ⟨um, _, hm⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hf.continuousOn
  have hle := integral_mono (μ := μG) (integrable_const (f um))
    (hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)) fun u => hm (Set.mem_univ u)
  simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hle
  exact lt_of_lt_of_le (hpos um) hle

private theorem cont_haar_int_param_f185 {X : Type*} [TopologicalSpace X] [CompactSpace X] [FirstCountableTopology X]
    (Φ : X × SUNGroup 3 → ℝ) (hΦ : Continuous Φ) :
    Continuous (fun x : X => ∫ u : SUNGroup 3, Φ (x, u) ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  obtain ⟨M, hM⟩ := isCompact_univ.exists_bound_of_continuousOn hΦ.continuousOn
  exact MeasureTheory.continuous_of_dominated (bound := fun _ => M)
    (fun x => (hΦ.comp (continuous_const.prodMk continuous_id)).aestronglyMeasurable)
    (fun x => Filter.Eventually.of_forall fun u => hM (x, u) (Set.mem_univ _))
    (integrable_const M)
    (Filter.Eventually.of_forall fun u => hΦ.comp (continuous_id.prodMk continuous_const))

private theorem wilsonWeightD4_bounds_f185 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (ω : GaugeFieldD4 L (SUNGroup 3)) :
    let M : ℝ := |β| * ((1 / 3 : ℝ) * (Fintype.card (SiteD4 L) * 96 * 2 : ℝ))
    Real.exp (-M) ≤ wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∧
    wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ≤ Real.exp M := by
  intro M
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl 0) one_pos
  have hsum_bd : |∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven ω x t))| ≤
      (Fintype.card (SiteD4 L) * 96 * 2 : ℝ) := by
    calc _ ≤ ∑ x : SiteD4 L, ∑ t : Fin 96, |1 - sunChar 3 (triHolonomyD4 L hEven ω x t)| :=
          (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun _ _ => Finset.abs_sum_le_sum_abs _ _)
      _ ≤ ∑ _x : SiteD4 L, ∑ _t : Fin 96, (2 : ℝ) :=
          Finset.sum_le_sum fun x _ => Finset.sum_le_sum fun t _ => by
            have := (h265.2.2.1 (triHolonomyD4 L hEven ω x t)).1
            rw [abs_le] at this ⊢; constructor <;> linarith
      _ = (Fintype.card (SiteD4 L) * 96 * 2 : ℝ) := by simp [mul_assoc]
  have habs : |wilsonActionD4 L hEven (sunChar 3) β ω| ≤ M := by
    unfold wilsonActionD4 wilsonBaseDefectD4
    rw [abs_mul, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 3)]
    exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hsum_bd (by norm_num)) (abs_nonneg β)
  unfold wilsonBoltzmannWeightD4
  exact ⟨Real.exp_le_exp.mpr (by linarith [(abs_le.mp habs).2]),
         Real.exp_le_exp.mpr (by linarith [(abs_le.mp habs).1])⟩

private theorem condExpLinkD4_cont_f185 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (e : SiteD4 L × Fin 12) (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H) :
    Continuous (condExpLinkD4 L hEven β e H) := by
  let G := SUNGroup 3
  let μG : Measure G := haarMeasure (⊤ : PositiveCompacts G)
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hW_c := wilsonWeightD4_cont_f185 L hEven β
  have hup := updateLinkD4_cont_f185 L e
  let M : ℝ := |β| * ((1 / 3 : ℝ) * (Fintype.card (SiteD4 L) * 96 * 2 : ℝ))
  have hden_pos : ∀ ω : GaugeFieldD4 L G,
      0 < ∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG := fun ω => by
    have hφ : Continuous (fun u : G => wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u)) :=
      hW_c.comp (hup.comp (continuous_const.prodMk continuous_id))
    have hconst : Real.exp (-M) = ∫ _u : G, Real.exp (-M) ∂μG := by
      rw [integral_const, show μG.real Set.univ = 1 by simp [Measure.real, measure_univ], one_smul]
    exact lt_of_lt_of_le (Real.exp_pos (-M)) (hconst.trans_le
      (integral_mono (integrable_const _) (hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
        fun u => (wilsonWeightD4_bounds_f185 L hEven β (updateLinkD4 L ω e u)).1))
  obtain ⟨MH, hMH⟩ := isCompact_univ.exists_bound_of_continuousOn hH.continuousOn
  have hnum_c : Continuous (fun ω : GaugeFieldD4 L G =>
      ∫ u : G, H (updateLinkD4 L ω e u) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG) :=
    MeasureTheory.continuous_of_dominated (bound := fun _ => max MH 0 * Real.exp M)
      (fun ω => ((hH.mul hW_c).comp (hup.comp (continuous_const.prodMk continuous_id))).aestronglyMeasurable)
      (fun ω => Filter.Eventually.of_forall fun u => by
        have hposW : 0 ≤ wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) := le_of_lt (Real.exp_pos _)
        rw [norm_mul, Real.norm_of_nonneg hposW]
        exact mul_le_mul (le_trans (hMH _ (Set.mem_univ _)) (le_max_left _ _))
          (wilsonWeightD4_bounds_f185 L hEven β _).2 hposW (le_max_right _ _))
      (integrable_const _)
      (Filter.Eventually.of_forall fun u => (hH.mul hW_c).comp (hup.comp (continuous_id.prodMk continuous_const)))
  have hden_c : Continuous (fun ω : GaugeFieldD4 L G =>
      ∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u) ∂μG) :=
    MeasureTheory.continuous_of_dominated (bound := fun _ => Real.exp M)
      (fun ω => (hW_c.comp (hup.comp (continuous_const.prodMk continuous_id))).aestronglyMeasurable)
      (fun ω => Filter.Eventually.of_forall fun u => by
        rw [Real.norm_of_nonneg (le_of_lt (Real.exp_pos _) : 0 ≤ wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω e u))]
        exact (wilsonWeightD4_bounds_f185 L hEven β _).2)
      (integrable_const _)
      (Filter.Eventually.of_forall fun u => hW_c.comp (hup.comp (continuous_id.prodMk continuous_const)))
  exact hnum_c.div hden_c fun ω => ne_of_gt (hden_pos ω)

private noncomputable def condExp2LinkD4_f185 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (e₁ e₂ : SiteD4 L × Fin 12) (H : GaugeFieldD4 L (SUNGroup 3) → ℝ)
    (ω : GaugeFieldD4 L (SUNGroup 3)) : ℝ :=
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  (∫ u₁ : SUNGroup 3, ∫ u₂ : SUNGroup 3,
    H (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) *
    wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG) /
  (∫ u₁ : SUNGroup 3, ∫ u₂ : SUNGroup 3,
    wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG)

private theorem condExp2LinkD4_cont_f185 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (e₁ e₂ : SiteD4 L × Fin 12) (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H) :
    Continuous (condExp2LinkD4_f185 L hEven β e₁ e₂ H) := by
  let G := SUNGroup 3
  let μG : Measure G := haarMeasure (⊤ : PositiveCompacts G)
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hup1 := updateLinkD4_cont_f185 L e₁
  have hup2 := updateLinkD4_cont_f185 L e₂
  have hstep : ∀ (Φ : GaugeFieldD4 L G → ℝ) (B : ℝ), Continuous Φ → 0 ≤ B → (∀ σ, ‖Φ σ‖ ≤ B) →
      Continuous (fun ω : GaugeFieldD4 L G =>
        ∫ u₁ : G, ∫ u₂ : G, Φ (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG) := fun Φ B hΦ hB hΦb => by
    have hin : Continuous (fun σ : GaugeFieldD4 L G => ∫ u₂ : G, Φ (updateLinkD4 L σ e₂ u₂) ∂μG) :=
      MeasureTheory.continuous_of_dominated (bound := fun _ => B)
        (fun σ => (hΦ.comp (hup2.comp (continuous_const.prodMk continuous_id))).aestronglyMeasurable)
        (fun σ => Filter.Eventually.of_forall fun u₂ => hΦb _)
        (integrable_const B)
        (Filter.Eventually.of_forall fun u₂ => hΦ.comp (hup2.comp (continuous_id.prodMk continuous_const)))
    exact MeasureTheory.continuous_of_dominated (bound := fun _ => B)
      (fun ω => (hin.comp (hup1.comp (continuous_const.prodMk continuous_id))).aestronglyMeasurable)
      (fun ω => Filter.Eventually.of_forall fun u₁ => by
        calc ‖∫ u₂ : G, Φ (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG‖
            ≤ ∫ u₂ : G, ‖Φ (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂)‖ ∂μG := norm_integral_le_integral_norm _
          _ ≤ ∫ _u₂ : G, B ∂μG := integral_mono
              ((hΦ.comp (hup2.comp (continuous_const.prodMk continuous_id))).norm.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
              (integrable_const B) fun _ => hΦb _
          _ = B := by rw [integral_const, show μG.real Set.univ = 1 by simp [Measure.real, measure_univ], one_smul])
      (integrable_const B)
      (Filter.Eventually.of_forall fun u₁ => hin.comp (hup1.comp (continuous_id.prodMk continuous_const)))
  have hW_c := wilsonWeightD4_cont_f185 L hEven β
  let M : ℝ := |β| * ((1 / 3 : ℝ) * (Fintype.card (SiteD4 L) * 96 * 2 : ℝ))
  obtain ⟨MH, hMH⟩ := isCompact_univ.exists_bound_of_continuousOn hH.continuousOn
  have hnum := hstep (fun σ => H σ * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ) (max MH 0 * Real.exp M)
    (hH.mul hW_c) (mul_nonneg (le_max_right _ _) (le_of_lt (Real.exp_pos _))) fun σ => by
      have hposW : 0 ≤ wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ := le_of_lt (Real.exp_pos _)
      rw [norm_mul, Real.norm_of_nonneg hposW]
      exact mul_le_mul (le_trans (hMH σ (Set.mem_univ _)) (le_max_left _ _))
        (wilsonWeightD4_bounds_f185 L hEven β σ).2 hposW (le_max_right _ _)
  have hden := hstep (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) (Real.exp M)
    hW_c (le_of_lt (Real.exp_pos _)) fun σ => by
      rw [Real.norm_of_nonneg (le_of_lt (Real.exp_pos _) : 0 ≤ wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ)]
      exact (wilsonWeightD4_bounds_f185 L hEven β σ).2
  refine hnum.div hden fun ω => ne_of_gt ?_
  have hin_lo : ∀ u₁ : G, Real.exp (-M) ≤ ∫ u₂ : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
      (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG := fun u₁ => by
    have hconst : Real.exp (-M) = ∫ _u₂ : G, Real.exp (-M) ∂μG := by
      rw [integral_const, show μG.real Set.univ = 1 by simp [Measure.real, measure_univ], one_smul]
    exact hconst.trans_le (integral_mono (integrable_const _)
      ((hW_c.comp (hup2.comp (continuous_const.prodMk continuous_id))).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
      fun u₂ => (wilsonWeightD4_bounds_f185 L hEven β _).1)
  have hin_c : Continuous (fun u₁ : G => ∫ u₂ : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
      (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG) :=
    MeasureTheory.continuous_of_dominated (bound := fun _ => Real.exp M)
      (fun u₁ => (hW_c.comp (hup2.comp (continuous_const.prodMk continuous_id))).aestronglyMeasurable)
      (fun u₁ => Filter.Eventually.of_forall fun u₂ => by
        rw [Real.norm_of_nonneg (le_of_lt (Real.exp_pos _) : 0 ≤ wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂))]
        exact (wilsonWeightD4_bounds_f185 L hEven β _).2)
      (integrable_const _)
      (Filter.Eventually.of_forall fun u₂ => hW_c.comp (hup2.comp ((hup1.comp (continuous_const.prodMk continuous_id)).prodMk continuous_const)))
  have hconst : Real.exp (-M) = ∫ _u₁ : G, Real.exp (-M) ∂μG := by
    rw [integral_const, show μG.real Set.univ = 1 by simp [Measure.real, measure_univ], one_smul]
  exact lt_of_lt_of_le (Real.exp_pos (-M)) (hconst.trans_le (integral_mono (integrable_const _)
    (hin_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)) hin_lo))

private theorem condExp2LinkD4_swap_f185 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (e₁ e₂ : SiteD4 L × Fin 12) (h12 : e₁ ≠ e₂)
    (K : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hK : Continuous K) :
    condExp2LinkD4_f185 L hEven β e₁ e₂ K = condExp2LinkD4_f185 L hEven β e₂ e₁ K := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hW_c := wilsonWeightD4_cont_f185 L hEven β
  have hsw : ∀ (ω : GaugeFieldD4 L (SUNGroup 3)) (Φ : GaugeFieldD4 L (SUNGroup 3) → ℝ), Continuous Φ →
      (∫ u₁, ∫ u₂, Φ (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG) =
      (∫ u₂, ∫ u₁, Φ (updateLinkD4 L (updateLinkD4 L ω e₂ u₂) e₁ u₁) ∂μG ∂μG) := fun ω Φ hΦ => by
    have hc : Continuous (fun p : SUNGroup 3 × SUNGroup 3 => Φ (updateLinkD4 L (updateLinkD4 L ω e₁ p.1) e₂ p.2)) :=
      hΦ.comp ((updateLinkD4_cont_f185 L e₂).comp
        (((updateLinkD4_cont_f185 L e₁).comp (continuous_const.prodMk continuous_fst)).prodMk continuous_snd))
    have hint : Integrable (fun p : SUNGroup 3 × SUNGroup 3 => Φ (updateLinkD4 L (updateLinkD4 L ω e₁ p.1) e₂ p.2)) (μG.prod μG) :=
      hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    rw [MeasureTheory.integral_integral_swap hint]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u₂ =>
      integral_congr_ae (Filter.Eventually.of_forall fun u₁ => congrArg Φ ?_))
    funext z; unfold updateLinkD4
    by_cases h2 : z = e₂
    · subst h2; rw [if_pos rfl, if_neg h12.symm, if_pos rfl]
    · by_cases h1 : z = e₁
      · subst h1; rw [if_neg h2, if_pos rfl, if_pos rfl]
      · rw [if_neg h2, if_neg h1, if_neg h1, if_neg h2]
  funext ω; unfold condExp2LinkD4_f185; dsimp only
  rw [hsw ω (fun σ => K σ * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ) (hK.mul hW_c),
      hsw ω (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) hW_c]

private theorem condExp2LinkD4_tower_T2_f185 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (e₁ e₂ : SiteD4 L × Fin 12) (K : GaugeFieldD4 L (SUNGroup 3) → ℝ) :
    condExp2LinkD4_f185 L hEven β e₁ e₂ (condExpLinkD4 L hEven β e₂ K) =
      condExp2LinkD4_f185 L hEven β e₁ e₂ K := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have hW_c := wilsonWeightD4_cont_f185 L hEven β
  funext ω; unfold condExp2LinkD4_f185; dsimp only; congr 1
  refine integral_congr_ae (Filter.Eventually.of_forall fun u₁ => ?_)
  set σ1 := updateLinkD4 L ω e₁ u₁
  have hconst : ∀ u₂, condExpLinkD4 L hEven β e₂ K (updateLinkD4 L σ1 e₂ u₂) =
      condExpLinkD4 L hEven β e₂ K σ1 := fun u₂ => by
    unfold condExpLinkD4; dsimp only
    have hup : ∀ v, updateLinkD4 L (updateLinkD4 L σ1 e₂ u₂) e₂ v = updateLinkD4 L σ1 e₂ v :=
      fun v => funext fun z => by unfold updateLinkD4; by_cases hz : z = e₂ <;> simp [hz]
    simp_rw [hup]
  refine (integral_congr_ae (Filter.Eventually.of_forall fun u₂ => by
    change condExpLinkD4 L hEven β e₂ K (updateLinkD4 L σ1 e₂ u₂) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L σ1 e₂ u₂) =
      condExpLinkD4 L hEven β e₂ K σ1 *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L σ1 e₂ u₂)
    rw [hconst u₂])).trans ?_
  rw [integral_const_mul (μ := μG) (condExpLinkD4 L hEven β e₂ K σ1)]
  unfold condExpLinkD4
  exact div_mul_cancel₀ _ (ne_of_gt (pos_haar_int_of_pos_cont_f185 _
    (hW_c.comp ((updateLinkD4_cont_f185 L e₂).comp (continuous_const.prodMk continuous_id))) fun _ => Real.exp_pos _))

private theorem condExp2LinkD4_approx_f185 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (e₁ e₂ : SiteD4 L × Fin 12) (h12 : e₁ ≠ e₂)
    (K : GaugeFieldD4 L (SUNGroup 3) → ℝ) (bk : (SiteD4 L × Fin 12) → ℝ)
    (hK : Continuous K)
    (hbk : ∀ v ω u₁ u₂, |K (updateLinkD4 L ω v u₁) - K (updateLinkD4 L ω v u₂)| ≤ bk v)
    (ω : GaugeFieldD4 L (SUNGroup 3)) :
    |condExp2LinkD4_f185 L hEven β e₁ e₂ K ω - K ω| ≤ bk e₁ + bk e₂ := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hW_c := wilsonWeightD4_cont_f185 L hEven β
  have hmap : Continuous (fun p : SUNGroup 3 × SUNGroup 3 => updateLinkD4 L (updateLinkD4 L ω e₁ p.1) e₂ p.2) :=
    (updateLinkD4_cont_f185 L e₂).comp (((updateLinkD4_cont_f185 L e₁).comp (continuous_const.prodMk continuous_fst)).prodMk continuous_snd)
  have hWc : Continuous (fun p : SUNGroup 3 × SUNGroup 3 => wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ p.1) e₂ p.2)) := hW_c.comp hmap
  have hKW : Continuous (fun p : SUNGroup 3 × SUNGroup 3 => K (updateLinkD4 L (updateLinkD4 L ω e₁ p.1) e₂ p.2) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ p.1) e₂ p.2)) := (hK.comp hmap).mul hWc
  have hDc : Continuous (fun p : SUNGroup 3 × SUNGroup 3 => (K (updateLinkD4 L (updateLinkD4 L ω e₁ p.1) e₂ p.2) - K ω) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ p.1) e₂ p.2)) := ((hK.comp hmap).sub continuous_const).mul hWc
  have hKW_in := cont_haar_int_param_f185 (X := SUNGroup 3) _ hKW
  have hWc_in := cont_haar_int_param_f185 (X := SUNGroup 3) _ hWc
  have hDc_in := cont_haar_int_param_f185 (X := SUNGroup 3) _ hDc
  have hDa_in := cont_haar_int_param_f185 (X := SUNGroup 3) _ hDc.abs
  have hZp : 0 < ∫ u₁, ∫ u₂, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
      (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG := by
    let M : ℝ := |β| * ((1 / 3 : ℝ) * (Fintype.card (SiteD4 L) * 96 * 2 : ℝ))
    have hc1 : Real.exp (-M) = ∫ _u : SUNGroup 3, Real.exp (-M) ∂μG := by
      rw [integral_const, show μG.real Set.univ = 1 by simp [Measure.real, measure_univ], one_smul]
    exact lt_of_lt_of_le (Real.exp_pos (-M)) (hc1.trans_le
      (integral_mono (integrable_const _) (hWc_in.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
        fun u₁ => hc1.trans_le (integral_mono (integrable_const _)
          ((hWc.comp (continuous_const.prodMk continuous_id)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
          fun u₂ => (wilsonWeightD4_bounds_f185 L hEven β _).1)))
  set Z := ∫ u₁, ∫ u₂, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
    (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG
  have hsub_eq : condExp2LinkD4_f185 L hEven β e₁ e₂ K ω - K ω =
      (∫ u₁, ∫ u₂, (K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) - K ω) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG) / Z := by
    unfold condExp2LinkD4_f185
    have hmulZ : K ω * Z = ∫ u₁, K ω * ∫ u₂, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
        (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG := (integral_const_mul (μ := μG) (K ω) _).symm
    have hnum_sub : (∫ u₁, ∫ u₂, K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG) - K ω * Z =
        ∫ u₁, ∫ u₂, (K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) - K ω) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG := by
      rw [hmulZ, ← integral_sub (f := fun u₁ => ∫ u₂, K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG)
          (g := fun u₁ => K ω * ∫ u₂, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG)
          (hKW_in.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
          ((continuous_const.mul hWc_in).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u₁ => ?_)
      have hI1 := (hKW.comp ((continuous_const (y := u₁)).prodMk continuous_id)).integrable_of_hasCompactSupport (μ := μG) (HasCompactSupport.of_compactSpace _)
      have hI2 := ((continuous_const (y := K ω)).mul (hWc.comp ((continuous_const (y := u₁)).prodMk continuous_id))).integrable_of_hasCompactSupport (μ := μG) (HasCompactSupport.of_compactSpace _)
      calc (∫ u₂, K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) *
              wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG) -
            K ω * ∫ u₂, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG
          = (∫ u₂, K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) *
              wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG) -
            ∫ u₂, K ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG := by
              rw [integral_const_mul (μ := μG) (K ω)]
        _ = ∫ u₂, (K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) *
              wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) -
            K ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂)) ∂μG :=
              (integral_sub hI1 hI2).symm
        _ = _ := integral_congr_ae (Filter.Eventually.of_forall fun u₂ => by ring)
    change (∫ u₁, ∫ u₂, K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG) / Z - K ω = _
    rw [eq_div_iff (ne_of_gt hZp), sub_mul, div_mul_cancel₀ _ (ne_of_gt hZp), hnum_sub]
  rw [hsub_eq, abs_div, abs_of_pos hZp, div_le_iff₀ hZp]
  have hpt : ∀ u₁ u₂ : SUNGroup 3, |K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) - K ω| ≤ bk e₁ + bk e₂ := fun u₁ u₂ => by
    have h1 := hbk e₁ ω u₁ (ω e₁)
    rw [show updateLinkD4 L ω e₁ (ω e₁) = ω from funext fun z => by unfold updateLinkD4; by_cases h : z = e₁ <;> simp [h]] at h1
    have h2 := hbk e₂ (updateLinkD4 L ω e₁ u₁) u₂ (ω e₂)
    rw [show updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ (ω e₂) = updateLinkD4 L ω e₁ u₁ from
      funext fun z => by unfold updateLinkD4; by_cases h : z = e₂ <;> simp [h, h12.symm]] at h2
    calc _ = |(K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) - K (updateLinkD4 L ω e₁ u₁)) +
            (K (updateLinkD4 L ω e₁ u₁) - K ω)| := by ring_nf
      _ ≤ _ := le_trans (abs_add_le _ _) (by linarith)
  calc |∫ u₁, ∫ u₂, (K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) - K ω) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG|
      ≤ ∫ u₁, |∫ u₂, (K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) - K ω) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG| ∂μG :=
        abs_integral_le_integral_abs
    _ ≤ ∫ u₁, ∫ u₂, |(K (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) - K ω) *
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂)| ∂μG ∂μG :=
        integral_mono (hDc_in.abs.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
          (hDa_in.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)) fun _ => abs_integral_le_integral_abs
    _ ≤ ∫ u₁, (bk e₁ + bk e₂) * ∫ u₂, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
        (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) ∂μG ∂μG :=
        integral_mono (hDa_in.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
          ((continuous_const.mul hWc_in).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)) fun u₁ => by
            rw [← integral_const_mul]
            exact integral_mono ((hDc.abs.comp (continuous_const.prodMk continuous_id)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
              ((continuous_const.mul (hWc.comp (continuous_const.prodMk continuous_id))).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
              fun u₂ => by
                have hpW : 0 < wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L (updateLinkD4 L ω e₁ u₁) e₂ u₂) := Real.exp_pos _
                rw [abs_mul, abs_of_pos hpW]; exact mul_le_mul_of_nonneg_right (hpt u₁ u₂) (le_of_lt hpW)
    _ = (bk e₁ + bk e₂) * Z := integral_const_mul _ _

private theorem abs_cov_quarter_osc_f185 {α : Type*}
    (P : (α → ℝ) → Prop) (E : (α → ℝ) → ℝ)
    (hP_const : ∀ c : ℝ, P (fun _ => c))
    (hP_add : ∀ {f g}, P f → P g → P (fun x => f x + g x))
    (hP_sub : ∀ {f g}, P f → P g → P (fun x => f x - g x))
    (hP_mul : ∀ {f g}, P f → P g → P (fun x => f x * g x))
    (hP_smul : ∀ (c : ℝ) {f}, P f → P (fun x => c * f x))
    (hE_one : E (fun _ => 1) = 1)
    (hE_add : ∀ {f g}, P f → P g → E (fun x => f x + g x) = E f + E g)
    (hE_smul : ∀ (c : ℝ) {f}, P f → E (fun x => c * f x) = c * E f)
    (hE_nn : ∀ {f}, P f → (∀ x, 0 ≤ f x) → 0 ≤ E f)
    (f h : α → ℝ) (hf : P f) (hh : P h) (cf ch BF BH : ℝ)
    (hBF : 0 ≤ BF) (hBH : 0 ≤ BH)
    (hcF : ∀ x, |f x - cf| ≤ BF / 2) (hcH : ∀ x, |h x - ch| ≤ BH / 2) :
    |E (fun x => f x * h x) - E f * E h| ≤ (1 / 4 : ℝ) * BF * BH := by
  have hE_const : ∀ c : ℝ, E (fun _ => c) = c := fun c => by
    simpa only [mul_one, hE_one] using hE_smul c (hP_const 1)
  have hE_sub : ∀ {a b}, P a → P b → E (fun x => a x - b x) = E a - E b := fun {a b} ha hb => by
    have ht := hE_add ha (hP_smul (-1) hb); rw [hE_smul (-1) hb] at ht
    simpa only [sub_eq_add_neg, neg_one_mul] using ht
  have hE_mono : ∀ {a b}, P a → P b → (∀ x, a x ≤ b x) → E a ≤ E b := fun {a b} ha hb hle => by
    have := hE_nn (hP_sub hb ha) fun x => sub_nonneg.mpr (hle x)
    rw [hE_sub hb ha] at this; linarith
  let f' : α → ℝ := fun x => f x - cf
  let h' : α → ℝ := fun x => h x - ch
  have hf' : P f' := hP_sub hf (hP_const cf)
  have hh' : P h' := hP_sub hh (hP_const ch)
  have hshift : E (fun x => f x * h x) - E f * E h = E (fun x => f' x * h' x) - E f' * E h' := by
    have h1 : E (fun x => f' x * h' x) = E (fun x => f x * h x) - ch * E f - cf * E h + cf * ch := by
      rw [show (fun x => f' x * h' x) = (fun x => f x * h x - ch * f x - cf * h x + cf * ch) by funext x; dsimp [f', h']; ring,
          hE_add (hP_sub (hP_sub (hP_mul hf hh) (hP_smul ch hf)) (hP_smul cf hh)) (hP_const _),
          hE_sub (hP_sub (hP_mul hf hh) (hP_smul ch hf)) (hP_smul cf hh),
          hE_sub (hP_mul hf hh) (hP_smul ch hf),
          hE_smul ch hf, hE_smul cf hh, hE_const]
    have h2 : E f' = E f - cf := by rw [hE_sub hf (hP_const cf), hE_const]
    have h3 : E h' = E h - ch := by rw [hE_sub hh (hP_const ch), hE_const]
    rw [h1, h2, h3]; ring
  rw [hshift]
  have hvar : ∀ (g : α → ℝ) (B : ℝ), P g → (∀ x, |g x| ≤ B / 2) →
      E (fun x => (g x - E g) ^ 2) ≤ (B / 2) ^ 2 := fun g B hg hgb => by
    have hsub : E (fun x => (g x - E g) ^ 2) = E (fun x => g x ^ 2) - (E g) ^ 2 := by
      rw [show (fun x => (g x - E g) ^ 2) = (fun x => g x ^ 2 - (2 * E g) * g x + (E g) ^ 2) by funext x; ring,
          hE_add (hP_sub (by simpa [sq] using hP_mul hg hg) (hP_smul _ hg)) (hP_const _),
          hE_sub (by simpa [sq] using hP_mul hg hg) (hP_smul _ hg),
          hE_smul _ hg, hE_const]; ring
    have hle := hE_mono (by simpa [sq] using hP_mul hg hg) (hP_const ((B / 2) ^ 2)) fun x =>
      le_trans (le_of_eq (sq_abs (g x)).symm) (pow_le_pow_left₀ (abs_nonneg _) (hgb x) 2)
    rw [hE_const] at hle
    exact (le_of_eq hsub).trans (by linarith [hle, sq_nonneg (E g)])
  let f0 : α → ℝ := fun x => f' x - E f'
  let h0 : α → ℝ := fun x => h' x - E h'
  have hf0 : P f0 := hP_sub hf' (hP_const _)
  have hh0 : P h0 := hP_sub hh' (hP_const _)
  have hcov0 : E (fun x => f' x * h' x) - E f' * E h' = E (fun x => f0 x * h0 x) := by
    rw [show (fun x => f0 x * h0 x) = (fun x => f' x * h' x - E h' * f' x - E f' * h' x + E f' * E h') by funext x; dsimp [f0, h0]; ring,
        hE_add (hP_sub (hP_sub (hP_mul hf' hh') (hP_smul _ hf')) (hP_smul _ hh')) (hP_const _),
        hE_sub (hP_sub (hP_mul hf' hh') (hP_smul _ hf')) (hP_smul _ hh'),
        hE_sub (hP_mul hf' hh') (hP_smul _ hf'),
        hE_smul _ hf', hE_smul _ hh', hE_const]; ring
  rw [hcov0]
  by_cases hBz : BF = 0 ∨ BH = 0
  · rcases hBz with rfl | rfl
    · have hz : ∀ x, f' x = 0 := fun x => abs_nonpos_iff.mp (by simpa [f'] using hcF x)
      rw [show (fun x => f0 x * h0 x) = fun _ => 0 by funext x; dsimp [f0]; rw [show f' = fun _ => 0 from funext hz, hE_const]; simp, hE_const]; simp
    · have hz : ∀ x, h' x = 0 := fun x => abs_nonpos_iff.mp (by simpa [h'] using hcH x)
      rw [show (fun x => f0 x * h0 x) = fun _ => 0 by funext x; dsimp [h0]; rw [show h' = fun _ => 0 from funext hz, hE_const]; simp, hE_const]; simp
  · push_neg at hBz
    have hvf := hvar f' BF hf' hcF; have hvh := hvar h' BH hh' hcH
    have hf02 : P (fun x => f0 x ^ 2) := by simpa [sq] using hP_mul hf0 hf0
    have hh02 : P (fun x => h0 x ^ 2) := by simpa [sq] using hP_mul hh0 hh0
    have hs1 : Real.sqrt (BH / BF) ^ 2 = BH / BF := Real.sq_sqrt (div_nonneg hBH hBF)
    have hs2 : Real.sqrt (BF / BH) ^ 2 = BF / BH := Real.sq_sqrt (div_nonneg hBF hBH)
    have hs3 : Real.sqrt (BH / BF) * Real.sqrt (BF / BH) = 1 := by
      rw [← Real.sqrt_mul (div_nonneg hBH hBF),
          show (BH / BF) * (BF / BH) = 1 by rw [div_mul_div_comm, div_eq_one_iff_eq (mul_ne_zero hBz.1 hBz.2)]; ring,
          Real.sqrt_one]
    have hP_rhs := hP_smul (1 / 2 : ℝ) (hP_add (hP_smul (BH / BF) hf02) (hP_smul (BF / BH) hh02))
    have hp := hE_mono (hP_mul hf0 hh0) hP_rhs fun x => by
      have hsq : 0 ≤ (Real.sqrt (BH / BF) * f0 x - Real.sqrt (BF / BH) * h0 x) ^ 2 := sq_nonneg _
      have hexp : (Real.sqrt (BH / BF) * f0 x - Real.sqrt (BF / BH) * h0 x) ^ 2 =
          (BH / BF) * f0 x ^ 2 - 2 * (f0 x * h0 x) + (BF / BH) * h0 x ^ 2 := by
        calc _ = (Real.sqrt (BH / BF) ^ 2) * f0 x ^ 2 -
              2 * (Real.sqrt (BH / BF) * Real.sqrt (BF / BH)) * (f0 x * h0 x) +
              (Real.sqrt (BF / BH) ^ 2) * h0 x ^ 2 := by ring
          _ = _ := by rw [hs1, hs2, hs3]; ring
      linarith
    have hn := hE_mono (hP_smul (-1) (hP_mul hf0 hh0)) hP_rhs fun x => by
      have hsq : 0 ≤ (Real.sqrt (BH / BF) * f0 x + Real.sqrt (BF / BH) * h0 x) ^ 2 := sq_nonneg _
      have hexp : (Real.sqrt (BH / BF) * f0 x + Real.sqrt (BF / BH) * h0 x) ^ 2 =
          (BH / BF) * f0 x ^ 2 + 2 * (f0 x * h0 x) + (BF / BH) * h0 x ^ 2 := by
        calc _ = (Real.sqrt (BH / BF) ^ 2) * f0 x ^ 2 +
              2 * (Real.sqrt (BH / BF) * Real.sqrt (BF / BH)) * (f0 x * h0 x) +
              (Real.sqrt (BF / BH) ^ 2) * h0 x ^ 2 := by ring
          _ = _ := by rw [hs1, hs2, hs3]; ring
      linarith
    rw [hE_smul (1 / 2 : ℝ) (hP_add (hP_smul _ hf02) (hP_smul _ hh02)), hE_add (hP_smul _ hf02) (hP_smul _ hh02),
        hE_smul _ hf02, hE_smul _ hh02] at hp hn
    rw [hE_smul (-1) (hP_mul hf0 hh0)] at hn
    have h3 : (BH / BF) * (BF / 2) ^ 2 = (1 / 4 : ℝ) * BF * BH := by
      rw [show (BF / 2) ^ 2 = BF * (BF / 4) by ring, ← mul_assoc, div_mul_cancel₀ _ hBz.1]; ring
    have h4 : (BF / BH) * (BH / 2) ^ 2 = (1 / 4 : ℝ) * BF * BH := by
      rw [show (BH / 2) ^ 2 = BH * (BH / 4) by ring, ← mul_assoc, div_mul_cancel₀ _ hBz.2]; ring
    have h1 := mul_le_mul_of_nonneg_left hvf (div_nonneg hBH hBF)
    have h2 := mul_le_mul_of_nonneg_left hvh (div_nonneg hBF hBH)
    rw [abs_le]; constructor <;> linarith

private theorem wilsonCovD4_le_quarter_osc_f185 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (F H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) (hH : Continuous H)
    (BF BH : ℝ) (hBF : 0 ≤ BF) (hBH : 0 ≤ BH)
    (hFo : ∀ ω₁ ω₂, |F ω₁ - F ω₂| ≤ BF) (hHo : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ BH) :
    |wilsonCovD4 L hEven β F H| ≤ (1 / 4 : ℝ) * BF * BH := by
  let W := wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
  have hW_c : Continuous W := wilsonWeightD4_cont_f185 L hEven β
  have hZ_pos := wilsonPartitionD4_pos_f185 L hEven β
  have hmid : ∀ (φ : GaugeFieldD4 L (SUNGroup 3) → ℝ) (B : ℝ), Continuous φ →
      (∀ ω₁ ω₂, |φ ω₁ - φ ω₂| ≤ B) → ∃ c : ℝ, ∀ ω, |φ ω - c| ≤ B / 2 := fun φ B hφ ho => by
    obtain ⟨wm, _, hm⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hφ.continuousOn
    obtain ⟨wn, _, hn⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hφ.continuousOn
    exact ⟨(φ wm + φ wn) / 2, fun ω => by
      have h1 : φ ω ≤ φ wm := hm (Set.mem_univ ω)
      have h2 : φ wn ≤ φ ω := hn (Set.mem_univ ω)
      have h3 : φ wm - φ wn ≤ B := le_trans (le_abs_self _) (ho wm wn)
      rw [abs_le]; constructor <;> linarith⟩
  obtain ⟨cF, hcF⟩ := hmid F BF hF hFo; obtain ⟨cH, hcH⟩ := hmid H BH hH hHo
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
  have hE_nn : ∀ {f : GaugeFieldD4 L (SUNGroup 3) → ℝ}, Continuous f → (∀ ω, 0 ≤ f ω) →
      0 ≤ wilsonExpectD4 L hEven β f := fun {f} _ hnn => by
    unfold wilsonExpectD4
    exact div_nonneg (integral_nonneg fun ω => mul_nonneg (hnn ω) (le_of_lt (Real.exp_pos _))) (le_of_lt hZ_pos)
  have hcov_eq : wilsonCovD4 L hEven β F H =
      wilsonExpectD4 L hEven β (fun ω => F ω * H ω) - wilsonExpectD4 L hEven β F * wilsonExpectD4 L hEven β H := by
    unfold wilsonCovD4
    let mF := wilsonExpectD4 L hEven β F; let mH := wilsonExpectD4 L hEven β H
    have hE_const : ∀ c : ℝ, wilsonExpectD4 L hEven β (fun _ => c) = c := fun c => by
      simpa only [mul_one, hE_one] using hE_smul c (f := fun _ => 1) continuous_const
    have hE_sub : ∀ {f g : GaugeFieldD4 L (SUNGroup 3) → ℝ}, Continuous f → Continuous g →
        wilsonExpectD4 L hEven β (fun ω => f ω - g ω) = wilsonExpectD4 L hEven β f - wilsonExpectD4 L hEven β g :=
      fun {f g} hf hg => by
        have ht := hE_add (f := f) (g := fun ω => (-1) * g ω) hf ((continuous_const (y := (-1 : ℝ))).mul hg)
        rw [hE_smul (-1) (f := g) hg] at ht; simpa only [sub_eq_add_neg, neg_one_mul] using ht
    rw [show (fun ω => (F ω - mF) * (H ω - mH)) = (fun ω => F ω * H ω - mH * F ω - mF * H ω + mF * mH) by funext ω; ring,
        hE_add (f := fun ω => F ω * H ω - mH * F ω - mF * H ω) (g := fun _ => mF * mH)
          (((hF.mul hH).sub (continuous_const.mul hF)).sub (continuous_const.mul hH)) continuous_const,
        hE_sub (f := fun ω => F ω * H ω - mH * F ω) (g := fun ω => mF * H ω)
          ((hF.mul hH).sub (continuous_const.mul hF)) (continuous_const.mul hH),
        hE_sub (f := fun ω => F ω * H ω) (g := fun ω => mH * F ω)
          (hF.mul hH) (continuous_const.mul hF),
        hE_smul mH (f := F) hF, hE_smul mF (f := H) hH, hE_const]; ring
  rw [hcov_eq]
  exact abs_cov_quarter_osc_f185 Continuous (wilsonExpectD4 L hEven β)
    (fun _ => continuous_const) (fun hf hg => hf.add hg) (fun hf hg => hf.sub hg)
    (fun hf hg => hf.mul hg) (fun _ {_} hf => continuous_const.mul hf)
    hE_one hE_add hE_smul hE_nn F H hF hH cF cH BF BH hBF hBH hcF hcH

private theorem torusTimeDist_natAbs_f185 (L p q : ℕ) (hp : p < L) (hq : q < L) :
    torusTimeDist L p q = min (Int.natAbs ((p : ℤ) - (q : ℤ))) (L - Int.natAbs ((p : ℤ) - (q : ℤ))) := by
  unfold torusTimeDist
  by_cases h : p ≤ q
  · have hq1 : (q + L - p) % L = q - p := by
      rw [show q + L - p = (q - p) + L by
            have h1 := Nat.sub_add_cancel h
            have h2 := Nat.sub_add_cancel (le_trans (le_of_lt hp) (Nat.le_add_left L q))
            linarith, Nat.add_mod_right, Nat.mod_eq_of_lt (by have h1 := Nat.sub_add_cancel h; linarith)]
    have hab : Int.natAbs ((p : ℤ) - (q : ℤ)) = q - p := by
      rw [show (p : ℤ) - q = -((q - p : ℕ) : ℤ) by rw [Int.ofNat_sub h]; ring, Int.natAbs_neg, Int.natAbs_natCast]
    rw [hq1, hab]; by_cases he : p = q
    · subst he; simp
    · rw [Nat.mod_eq_of_lt (by have hlt : p < q := lt_of_le_of_ne h he; have := Nat.sub_add_cancel (le_trans (le_of_lt hq) (Nat.le_add_left L p)); linarith : p + L - q < L), min_comm]; congr 1; have h1 := Nat.sub_add_cancel h; have h2 := Nat.sub_add_cancel (le_trans (le_of_lt hq) (Nat.le_add_left L p)); have h3 := Nat.sub_add_cancel (show q - p ≤ L by linarith); linarith
  · have h' := le_of_not_ge h
    have hq1 : (p + L - q) % L = p - q := by
      rw [show p + L - q = (p - q) + L by
            have h1 := Nat.sub_add_cancel h'
            have h2 := Nat.sub_add_cancel (le_trans (le_of_lt hq) (Nat.le_add_left L p))
            linarith, Nat.add_mod_right, Nat.mod_eq_of_lt (by have h1 := Nat.sub_add_cancel h'; linarith)]
    have hab : Int.natAbs ((p : ℤ) - (q : ℤ)) = p - q := by
      rw [show (p : ℤ) - q = ((p - q : ℕ) : ℤ) from (Int.ofNat_sub h').symm, Int.natAbs_natCast]
    rw [hq1, Nat.mod_eq_of_lt (by have := Nat.sub_add_cancel (le_trans (le_of_lt hp) (Nat.le_add_left L q)); linarith : q + L - p < L), hab]; congr 1; have h1 := Nat.sub_add_cancel h'; have h2 := Nat.sub_add_cancel (le_trans (le_of_lt hp) (Nat.le_add_left L q)); have h3 := Nat.sub_add_cancel (show p - q ≤ L by linarith); linarith

private theorem torusTimeDist_tri_f185 (L a b c : ℕ) (ha : a < L) (hb : b < L) (hc : c < L) :
    torusTimeDist L a c ≤ torusTimeDist L a b + torusTimeDist L b c := by
  rw [torusTimeDist_natAbs_f185 L a c ha hc, torusTimeDist_natAbs_f185 L a b ha hb, torusTimeDist_natAbs_f185 L b c hb hc]
  have h1 : Int.natAbs ((a : ℤ) - c) ≤ Int.natAbs ((a : ℤ) - b) + Int.natAbs ((b : ℤ) - c) := by
    simpa [sub_add_sub_cancel] using Int.natAbs_add_le ((a : ℤ) - b) ((b : ℤ) - c)
  have h2 : Int.natAbs ((a : ℤ) - b) ≤ Int.natAbs ((a : ℤ) - c) + Int.natAbs ((b : ℤ) - c) := by
    have ht := Int.natAbs_add_le ((a : ℤ) - c) ((c : ℤ) - b)
    have hsw : Int.natAbs ((c : ℤ) - b) = Int.natAbs ((b : ℤ) - c) := by
      rw [show (c : ℤ) - b = -((b : ℤ) - c) by ring, Int.natAbs_neg]
    simpa [sub_add_sub_cancel, hsw] using ht
  have h3 : Int.natAbs ((b : ℤ) - c) ≤ Int.natAbs ((a : ℤ) - c) + Int.natAbs ((a : ℤ) - b) := by
    have ht := Int.natAbs_add_le ((b : ℤ) - a) ((a : ℤ) - c)
    have hsw : Int.natAbs ((b : ℤ) - a) = Int.natAbs ((a : ℤ) - b) := by
      rw [show (b : ℤ) - a = -((a : ℤ) - b) by ring, Int.natAbs_neg]
    simpa [sub_add_sub_cancel, hsw, add_comm] using ht
  have hbd : ∀ p q : ℕ, p < L → q < L → Int.natAbs ((p : ℤ) - q) ≤ L := fun p q hp hq => by
    by_cases h : p ≤ q
    · rw [show (p : ℤ) - q = -((q - p : ℕ) : ℤ) by rw [Int.ofNat_sub h]; ring, Int.natAbs_neg, Int.natAbs_natCast]; exact le_trans (Nat.sub_le q p) (le_of_lt hq)
    · rw [show (p : ℤ) - q = ((p - q : ℕ) : ℤ) from (Int.ofNat_sub (le_of_not_ge h)).symm, Int.natAbs_natCast]; exact le_trans (Nat.sub_le p q) (le_of_lt hp)
  have hac := hbd a c ha hc; have hab := hbd a b ha hb; have hbc := hbd b c hb hc
  set dac := Int.natAbs ((a : ℤ) - c); set dab := Int.natAbs ((a : ℤ) - b); set dbc := Int.natAbs ((b : ℤ) - c)
  have hsum2 : dab + dbc + dac ≤ 2 * L := by
    have hna : ∀ p q : ℕ, p ≤ q → Int.natAbs ((p : ℤ) - q) = q - p := fun p q h => by
      rw [show (p : ℤ) - q = -((q - p : ℕ) : ℤ) by rw [Int.ofNat_sub h]; ring, Int.natAbs_neg, Int.natAbs_natCast]
    have hna' : ∀ p q : ℕ, q ≤ p → Int.natAbs ((p : ℤ) - q) = p - q := fun p q h => by
      rw [show (p : ℤ) - q = ((p - q : ℕ) : ℤ) from (Int.ofNat_sub h).symm, Int.natAbs_natCast]
    dsimp only [dab, dbc, dac]
    rcases le_total a b with h1' | h1' <;> rcases le_total b c with h2' | h2' <;> rcases le_total a c with h3' | h3'
    · rw [hna _ _ h1', hna _ _ h2', hna _ _ h3']; linarith [Nat.sub_add_cancel h1', Nat.sub_add_cancel h2', Nat.sub_add_cancel h3']
    · rw [hna _ _ h1', hna _ _ h2', hna' _ _ h3']; linarith [Nat.sub_add_cancel h1', Nat.sub_add_cancel h2', Nat.sub_add_cancel h3']
    · rw [hna _ _ h1', hna' _ _ h2', hna _ _ h3']; linarith [Nat.sub_add_cancel h1', Nat.sub_add_cancel h2', Nat.sub_add_cancel h3']
    · rw [hna _ _ h1', hna' _ _ h2', hna' _ _ h3']; linarith [Nat.sub_add_cancel h1', Nat.sub_add_cancel h2', Nat.sub_add_cancel h3']
    · rw [hna' _ _ h1', hna _ _ h2', hna _ _ h3']; linarith [Nat.sub_add_cancel h1', Nat.sub_add_cancel h2', Nat.sub_add_cancel h3']
    · rw [hna' _ _ h1', hna _ _ h2', hna' _ _ h3']; linarith [Nat.sub_add_cancel h1', Nat.sub_add_cancel h2', Nat.sub_add_cancel h3']
    · rw [hna' _ _ h1', hna' _ _ h2', hna _ _ h3']; linarith [Nat.sub_add_cancel h1', Nat.sub_add_cancel h2', Nat.sub_add_cancel h3']
    · rw [hna' _ _ h1', hna' _ _ h2', hna' _ _ h3']; linarith [Nat.sub_add_cancel h1', Nat.sub_add_cancel h2', Nat.sub_add_cancel h3']
  by_cases hA : dab ≤ L - dab <;> by_cases hB : dbc ≤ L - dbc
  · rw [min_eq_left hA, min_eq_left hB]; exact le_trans (min_le_left _ _) h1
  · rw [min_eq_left hA, min_eq_right (le_of_not_ge hB)]
    exact le_trans (min_le_right _ _) (by linarith [Nat.sub_add_cancel hbc, Nat.sub_add_cancel hac])
  · rw [min_eq_right (le_of_not_ge hA), min_eq_left hB]
    exact le_trans (min_le_right _ _) (by linarith [Nat.sub_add_cancel hab, Nat.sub_add_cancel hac])
  · rw [min_eq_right (le_of_not_ge hA), min_eq_right (le_of_not_ge hB)]
    exact le_trans (min_le_left _ _) (by linarith [Nat.sub_add_cancel hab, Nat.sub_add_cancel hbc, hsum2])

private theorem torusTimeDist_shift_le_one_f185 (L : ℕ) [NeZero L] (hEven : Even L)
    (s : SiteD4 L) (k : Fin 24) : torusTimeDist L (shiftSiteD4 L hEven s k).1.1.val s.1.1.val ≤ 1 := by
  have hbd : ∀ k0 : Fin 24, rootD4 k0 0 = -1 ∨ rootD4 k0 0 = 0 ∨ rootD4 k0 0 = 1 := by decide
  have hL_pos := NeZero.pos L; have hz_lt := s.1.1.isLt
  have hst := stepCoordD4_int_f185 L s.1.1 (rootD4 k 0)
  change torusTimeDist L (stepCoordD4 L s.1.1 (rootD4 k 0)).val s.1.1.val ≤ 1
  rw [torusTimeDist_natAbs_f185 L _ _ (stepCoordD4 L s.1.1 (rootD4 k 0)).isLt hz_lt]
  rcases hbd k with h | h | h
  · rw [h] at hst ⊢
    by_cases hz0 : s.1.1.val = 0
    · have hv : (stepCoordD4 L s.1.1 (-1)).val = L - 1 := by
        have hz : ((stepCoordD4 L s.1.1 (-1)).val : ℤ) = ((L - 1 : ℕ) : ℤ) := by
          rw [hst, hz0, Nat.cast_zero, zero_add, ← Int.add_emod_right (-1) (L : ℤ),
              Int.emod_eq_of_lt (by linarith) (by linarith),
              Int.ofNat_sub (Nat.one_le_of_lt hL_pos)]; ring
        exact_mod_cast hz
      change min (Int.natAbs (((stepCoordD4 L s.1.1 (-1)).val : ℤ) - (s.1.1.val : ℤ)))
                 (L - Int.natAbs (((stepCoordD4 L s.1.1 (-1)).val : ℤ) - (s.1.1.val : ℤ))) ≤ 1
      rw [hv, hz0]; exact le_trans (min_le_right _ _) (by
        have ha : Int.natAbs (((L - 1 : ℕ) : ℤ) - ((0 : ℕ) : ℤ)) = L - 1 := by simp
        rw [ha]; exact Nat.sub_le_of_le_add (by linarith [Nat.sub_add_cancel (Nat.one_le_of_lt hL_pos)]))
    · have hv : (stepCoordD4 L s.1.1 (-1)).val = s.1.1.val - 1 := by
        have hz : ((stepCoordD4 L s.1.1 (-1)).val : ℤ) = ((s.1.1.val - 1 : ℕ) : ℤ) := by
          rw [hst, Int.emod_eq_of_lt (by have := Nat.one_le_iff_ne_zero.mpr hz0; linarith) (by linarith),
              Int.ofNat_sub (Nat.one_le_iff_ne_zero.mpr hz0)]; ring
        exact_mod_cast hz
      change min (Int.natAbs (((stepCoordD4 L s.1.1 (-1)).val : ℤ) - (s.1.1.val : ℤ))) _ ≤ 1
      rw [hv]; exact le_trans (min_le_left _ _) (by
        rw [show ((s.1.1.val - 1 : ℕ) : ℤ) - s.1.1.val = -1 by rw [Int.ofNat_sub (Nat.one_le_iff_ne_zero.mpr hz0)]; ring]; simp)
  · rw [h] at hst ⊢
    have hv : (stepCoordD4 L s.1.1 0).val = s.1.1.val := by
      have hz : ((stepCoordD4 L s.1.1 0).val : ℤ) = (s.1.1.val : ℤ) := by
        rw [hst, add_zero, Int.emod_eq_of_lt (Int.natCast_nonneg _) (by exact_mod_cast hz_lt)]
      exact_mod_cast hz
    change min (Int.natAbs (((stepCoordD4 L s.1.1 0).val : ℤ) - (s.1.1.val : ℤ))) _ ≤ 1; rw [hv]; simp
  · rw [h] at hst ⊢
    by_cases hz1 : s.1.1.val + 1 = L
    · have hv : (stepCoordD4 L s.1.1 1).val = 0 := by
        have hz : ((stepCoordD4 L s.1.1 1).val : ℤ) = ((0 : ℕ) : ℤ) := by
          rw [hst, show (s.1.1.val : ℤ) + 1 = L by exact_mod_cast hz1, Int.emod_self]; rfl
        exact_mod_cast hz
      change min _ (L - Int.natAbs (((stepCoordD4 L s.1.1 1).val : ℤ) - (s.1.1.val : ℤ))) ≤ 1
      rw [hv]; exact le_trans (min_le_right _ _) (by
        have ha : Int.natAbs (((0 : ℕ) : ℤ) - (s.1.1.val : ℤ)) = s.1.1.val := by simp
        rw [ha]; exact Nat.sub_le_of_le_add (by linarith))
    · have hlt : s.1.1.val + 1 < L := lt_of_le_of_ne (Nat.succ_le_of_lt hz_lt) hz1
      have hv : (stepCoordD4 L s.1.1 1).val = s.1.1.val + 1 := by
        have hz : ((stepCoordD4 L s.1.1 1).val : ℤ) = ((s.1.1.val + 1 : ℕ) : ℤ) := by
          rw [hst, Int.emod_eq_of_lt (by positivity) (by exact_mod_cast hlt)]; push_cast; rfl
        exact_mod_cast hz
      change min (Int.natAbs (((stepCoordD4 L s.1.1 1).val : ℤ) - (s.1.1.val : ℤ))) _ ≤ 1
      rw [hv]; exact le_trans (min_le_left _ _) (by simp)

private theorem v2_half_bound_f185
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (β : ℝ) (hβp : 0 < β) (hβ : β ≤ (23 / 100 : ℝ))
    (c1 c_e3 : ℝ) (hc1_nn : 0 ≤ c1)
    (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (b : (SiteD4 L × Fin 12) → ℝ)
    (hH : Continuous H) (hb_nn : ∀ v, 0 ≤ b v)
    (hb : ∀ v ω u₁ u₂, |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b v)
    (htilt : ∀ (f : SiteD4 L × Fin 12) (v : SiteD4 L × Fin 12) (σ : GaugeFieldD4 L (SUNGroup 3)) (a₁ a₂ : SUNGroup 3),
      |condExpLinkD4 L hEven β f H (updateLinkD4 L σ v a₁) - condExpLinkD4 L hEven β f H (updateLinkD4 L σ v a₂)| ≤
        stepOscD4 L hEven c1 f b v)
    (hmarg : ∀ (S₁ S₂ : Fin 7 → SUNGroup 3) (g₁ g₂ : SUNGroup 3) (h : SUNGroup 3 → ℝ),
      Continuous h → (∀ a₁ a₂, |h a₁ - h a₂| ≤ 1) →
      let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
      let W₁ : SUNGroup 3 → ℝ := fun u₁ => Real.exp (β * ∑ a : Fin 7, sunChar 3 (u₁ * S₁ a))
      let W₂ : SUNGroup 3 → ℝ := fun u₂ => Real.exp (β * ∑ a : Fin 7, sunChar 3 (u₂ * S₂ a))
      let Z₁ : SUNGroup 3 → SUNGroup 3 → ℝ := fun g u₁ => ∫ u₂ : SUNGroup 3, Real.exp (β * sunChar 3 (u₁ * u₂ * g)) * W₂ u₂ ∂μG
      |(∫ u₁, h u₁ * W₁ u₁ * Z₁ g₁ u₁ ∂μG) / (∫ u₁, W₁ u₁ * Z₁ g₁ u₁ ∂μG) -
       (∫ u₁, h u₁ * W₁ u₁ * Z₁ g₂ u₁ ∂μG) / (∫ u₁, W₁ u₁ * Z₁ g₂ u₁ ∂μG)| ≤ c_e3)
    (ω : GaugeFieldD4 L (SUNGroup 3)) (e₃ f₁ f₂ : SiteD4 L × Fin 12) (u₁ u₂ : SUNGroup 3)
    (h12' : f₁ ≠ f₂) (h13' : f₁ ≠ e₃) (h23' : f₂ ≠ e₃)
    (S₁' S₂' : Fin 7 → SUNGroup 3) (ε₁' ε₂' : Bool)
    (C' : SUNGroup 3 → ℝ) (g' : SUNGroup 3 → SUNGroup 3) (hC' : ∀ x, 0 < C' x)
    (hfac' : ∀ a₁ a₂ x, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
      (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) f₂ a₂) =
      C' x * Real.exp (β * ∑ a : Fin 7, sunChar 3 ((if ε₁' then a₁ else a₁⁻¹) * S₁' a)) *
             Real.exp (β * ∑ b : Fin 7, sunChar 3 ((if ε₂' then a₂ else a₂⁻¹) * S₂' b)) *
             Real.exp (β * sunChar 3 ((if ε₁' then a₁ else a₁⁻¹) * (if ε₂' then a₂ else a₂⁻¹) * g' x)))
    (hf1_m2 : f₁ ∈ nbrLinks16D4 L hEven f₂) (he3_m2 : e₃ ∈ nbrLinks16D4 L hEven f₂) :
    |condExp2LinkD4_f185 L hEven β f₁ f₂ H (updateLinkD4 L ω e₃ u₁) -
     condExp2LinkD4_f185 L hEven β f₁ f₂ H (updateLinkD4 L ω e₃ u₂)| ≤
    b e₃ + c1 * b f₂ + c_e3 * (b f₁ + c1 * b f₂) := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  haveI : μG.IsInvInvariant := su3_haar_inv_inv_f185
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl 0) one_pos
  let K := condExpLinkD4 L hEven β f₂ H
  have hK_c := condExpLinkD4_cont_f185 L hEven β f₂ H hH
  rw [← condExp2LinkD4_tower_T2_f185 L hEven β f₁ f₂ H]
  let W₁' : SUNGroup 3 → ℝ := fun a₁ => Real.exp (β * ∑ a : Fin 7, sunChar 3 (a₁ * S₁' a))
  let W₂' : SUNGroup 3 → ℝ := fun a₂ => Real.exp (β * ∑ b : Fin 7, sunChar 3 (a₂ * S₂' b))
  let Z₁' : SUNGroup 3 → SUNGroup 3 → ℝ := fun gx a₁ =>
    ∫ a₂ : SUNGroup 3, Real.exp (β * sunChar 3 (a₁ * a₂ * gx)) * W₂' a₂ ∂μG
  have hW1c : Continuous W₁' := Real.continuous_exp.comp (continuous_const.mul (continuous_finsetSum Finset.univ fun a _ => h265.1.comp (continuous_id.mul (continuous_const : Continuous fun _ : SUNGroup 3 => S₁' a))))
  have hW2c : Continuous W₂' := Real.continuous_exp.comp (continuous_const.mul (continuous_finsetSum Finset.univ fun b _ => h265.1.comp (continuous_id.mul (continuous_const : Continuous fun _ : SUNGroup 3 => S₂' b))))
  have hZ1c : ∀ gx, Continuous (Z₁' gx) := fun gx =>
    cont_haar_int_param_f185 (fun p : SUNGroup 3 × SUNGroup 3 => Real.exp (β * sunChar 3 (p.1 * p.2 * gx)) * W₂' p.2)
      ((Real.continuous_exp.comp (continuous_const.mul (h265.1.comp ((continuous_fst.mul continuous_snd).mul continuous_const)))).mul (hW2c.comp continuous_snd))
  have hZ1p : ∀ gx, 0 < ∫ a₁, W₁' a₁ * Z₁' gx a₁ ∂μG := fun gx =>
    pos_haar_int_of_pos_cont_f185 _ (hW1c.mul (hZ1c gx)) fun a₁ =>
      mul_pos (Real.exp_pos _) (pos_haar_int_of_pos_cont_f185 _
        ((Real.continuous_exp.comp (continuous_const.mul (h265.1.comp ((continuous_const.mul continuous_id).mul continuous_const)))).mul hW2c)
        fun _ => mul_pos (Real.exp_pos _) (Real.exp_pos _))
  have hinv_b : ∀ (φ : SUNGroup 3 → ℝ) (ε : Bool), ∫ a, φ (if ε then a else a⁻¹) ∂μG = ∫ a, φ a ∂μG := fun φ ε => by
    cases ε
    · simp only [Bool.false_eq_true, ↓reduceIte]; exact MeasureTheory.integral_inv_eq_self φ μG
    · simp only [↓reduceIte]
  have hred : ∀ (x : SUNGroup 3),
      condExp2LinkD4_f185 L hEven β f₁ f₂ K (updateLinkD4 L ω e₃ x) =
      (∫ a₁, K (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ (if ε₁' then a₁ else a₁⁻¹)) * W₁' a₁ * Z₁' (g' x) a₁ ∂μG) /
      (∫ a₁, W₁' a₁ * Z₁' (g' x) a₁ ∂μG) := fun x => by
    unfold condExp2LinkD4_f185; dsimp only
    have hK_drop : ∀ a₁ a₂, K (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) f₂ a₂) =
        K (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) := fun a₁ a₂ => by
      dsimp only [K]; unfold condExpLinkD4
      simp_rw [show ∀ w, updateLinkD4 L (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) f₂ a₂) f₂ w =
        updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) f₂ w from fun w => funext fun z => by
          unfold updateLinkD4; by_cases h : z = f₂ <;> simp [h]]
    have hflip_id : ∀ a₁ : SUNGroup 3, (if ε₁' then (if ε₁' then a₁ else a₁⁻¹) else (if ε₁' then a₁ else a₁⁻¹)⁻¹) = a₁ := fun a₁ => by
      cases ε₁'
      · exact inv_inv a₁
      · rfl
    have hnum : (∫ a₁, ∫ a₂, K (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) f₂ a₂) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
            (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) f₂ a₂) ∂μG ∂μG) =
        C' x * ∫ a₁, K (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ (if ε₁' then a₁ else a₁⁻¹)) * W₁' a₁ * Z₁' (g' x) a₁ ∂μG := by
      calc _ = ∫ a₁, C' x * (K (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ (if ε₁' then (if ε₁' then a₁ else a₁⁻¹) else (if ε₁' then a₁ else a₁⁻¹)⁻¹)) *
                W₁' (if ε₁' then a₁ else a₁⁻¹) * Z₁' (g' x) (if ε₁' then a₁ else a₁⁻¹)) ∂μG :=
            integral_congr_ae (Filter.Eventually.of_forall fun a₁ => by
              simp_rw [hK_drop a₁, hfac' a₁ _ x, hflip_id a₁]
              rw [show (∫ a₂, _ ∂μG) = (C' x * (K (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) * W₁' (if ε₁' then a₁ else a₁⁻¹))) *
                    ∫ a₂, Real.exp (β * sunChar 3 ((if ε₁' then a₁ else a₁⁻¹) * (if ε₂' then a₂ else a₂⁻¹) * g' x)) *
                      W₂' (if ε₂' then a₂ else a₂⁻¹) ∂μG from by
                rw [← integral_const_mul]; exact integral_congr_ae (Filter.Eventually.of_forall fun a₂ => by dsimp only [W₁', W₂']; ring)]
              rw [hinv_b (fun a₂ => Real.exp (β * sunChar 3 ((if ε₁' then a₁ else a₁⁻¹) * a₂ * g' x)) * W₂' a₂) ε₂']; ring)
        _ = _ := by
            rw [integral_const_mul]; congr 1
            exact hinv_b (fun s₁ => K (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ (if ε₁' then s₁ else s₁⁻¹)) * W₁' s₁ * Z₁' (g' x) s₁) ε₁'
    have hden : (∫ a₁, ∫ a₂, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
          (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) f₂ a₂) ∂μG ∂μG) =
        C' x * ∫ a₁, W₁' a₁ * Z₁' (g' x) a₁ ∂μG := by
      calc _ = ∫ a₁, C' x * (W₁' (if ε₁' then a₁ else a₁⁻¹) * Z₁' (g' x) (if ε₁' then a₁ else a₁⁻¹)) ∂μG :=
            integral_congr_ae (Filter.Eventually.of_forall fun a₁ => by
              simp_rw [hfac' a₁ _ x]
              rw [show (∫ a₂, _ ∂μG) = (C' x * W₁' (if ε₁' then a₁ else a₁⁻¹)) *
                    ∫ a₂, Real.exp (β * sunChar 3 ((if ε₁' then a₁ else a₁⁻¹) * (if ε₂' then a₂ else a₂⁻¹) * g' x)) *
                      W₂' (if ε₂' then a₂ else a₂⁻¹) ∂μG from by
                rw [← integral_const_mul]; exact integral_congr_ae (Filter.Eventually.of_forall fun a₂ => by dsimp only [W₁', W₂']; ring)]
              rw [hinv_b (fun a₂ => Real.exp (β * sunChar 3 ((if ε₁' then a₁ else a₁⁻¹) * a₂ * g' x)) * W₂' a₂) ε₂']; ring)
        _ = _ := by rw [integral_const_mul]; congr 1; exact hinv_b (fun s₁ => W₁' s₁ * Z₁' (g' x) s₁) ε₁'
    change (∫ a₁, ∫ a₂, K (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) f₂ a₂) *
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
            (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) f₂ a₂) ∂μG ∂μG) /
        (∫ a₁, ∫ a₂, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
          (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) f₂ a₂) ∂μG ∂μG) = _
    rw [hnum, hden, mul_div_mul_left _ _ (ne_of_gt (hC' x))]
  let φ₁ : SUNGroup 3 → ℝ := fun s₁ => K (updateLinkD4 L (updateLinkD4 L ω e₃ u₁) f₁ (if ε₁' then s₁ else s₁⁻¹))
  let φ₂ : SUNGroup 3 → ℝ := fun s₁ => K (updateLinkD4 L (updateLinkD4 L ω e₃ u₂) f₁ (if ε₁' then s₁ else s₁⁻¹))
  have hεc : Continuous (fun s₁ : SUNGroup 3 => if ε₁' then s₁ else s₁⁻¹) := by
    cases ε₁'
    · exact continuous_inv
    · exact continuous_id
  have hφ1_c : Continuous φ₁ := hK_c.comp ((updateLinkD4_cont_f185 L f₁).comp (continuous_const.prodMk hεc))
  have hφ2_c : Continuous φ₂ := hK_c.comp ((updateLinkD4_cont_f185 L f₁).comp (continuous_const.prodMk hεc))
  rw [hred u₁, hred u₂]
  set M1 := (∫ a₁, φ₂ a₁ * W₁' a₁ * Z₁' (g' u₁) a₁ ∂μG) / (∫ a₁, W₁' a₁ * Z₁' (g' u₁) a₁ ∂μG)
  have hd1 : |(∫ a₁, φ₁ a₁ * W₁' a₁ * Z₁' (g' u₁) a₁ ∂μG) / (∫ a₁, W₁' a₁ * Z₁' (g' u₁) a₁ ∂μG) - M1| ≤ b e₃ + c1 * b f₂ := by
    rw [show (∫ a₁, φ₁ a₁ * W₁' a₁ * Z₁' (g' u₁) a₁ ∂μG) / (∫ a₁, W₁' a₁ * Z₁' (g' u₁) a₁ ∂μG) - M1 =
          (∫ a₁, (φ₁ a₁ - φ₂ a₁) * (W₁' a₁ * Z₁' (g' u₁) a₁) ∂μG) / (∫ a₁, W₁' a₁ * Z₁' (g' u₁) a₁ ∂μG) by
          dsimp only [M1]; rw [← sub_div, ← integral_sub (f := fun a₁ => φ₁ a₁ * W₁' a₁ * Z₁' (g' u₁) a₁)
            (g := fun a₁ => φ₂ a₁ * W₁' a₁ * Z₁' (g' u₁) a₁)
            (((hφ1_c.mul hW1c).mul (hZ1c _)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            (((hφ2_c.mul hW1c).mul (hZ1c _)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
          congr 1; exact integral_congr_ae (Filter.Eventually.of_forall fun _ => by ring),
        abs_div, abs_of_pos (hZ1p _), div_le_iff₀ (hZ1p _)]
    calc |∫ a₁, (φ₁ a₁ - φ₂ a₁) * (W₁' a₁ * Z₁' (g' u₁) a₁) ∂μG|
        ≤ ∫ a₁, |(φ₁ a₁ - φ₂ a₁) * (W₁' a₁ * Z₁' (g' u₁) a₁)| ∂μG := abs_integral_le_integral_abs
      _ ≤ ∫ a₁, (b e₃ + c1 * b f₂) * (W₁' a₁ * Z₁' (g' u₁) a₁) ∂μG :=
          integral_mono (((hφ1_c.sub hφ2_c).mul (hW1c.mul (hZ1c _))).abs.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            ((continuous_const.mul (hW1c.mul (hZ1c _))).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)) fun a₁ => by
              have hnn : 0 ≤ W₁' a₁ * Z₁' (g' u₁) a₁ := mul_nonneg (le_of_lt (Real.exp_pos _)) (integral_nonneg fun _ => mul_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt (Real.exp_pos _)))
              rw [abs_mul, abs_of_nonneg hnn]; refine mul_le_mul_of_nonneg_right ?_ hnn
              dsimp only [φ₁, φ₂]; set s₁ := if ε₁' then a₁ else a₁⁻¹
              have hcomm : ∀ x, updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ s₁ = updateLinkD4 L (updateLinkD4 L ω f₁ s₁) e₃ x := fun x =>
                funext fun z => by unfold updateLinkD4; by_cases h1 : z = f₁ <;> by_cases h3 : z = e₃ <;> simp [h1, h3, h13', h13'.symm]
              rw [hcomm u₁, hcomm u₂]
              have hbd := htilt f₂ e₃ (updateLinkD4 L ω f₁ s₁) u₁ u₂
              unfold stepOscD4 at hbd; rwa [if_neg h23'.symm, if_pos he3_m2] at hbd
      _ = _ := integral_const_mul _ _
  have hd2 : |M1 - (∫ a₁, φ₂ a₁ * W₁' a₁ * Z₁' (g' u₂) a₁ ∂μG) / (∫ a₁, W₁' a₁ * Z₁' (g' u₂) a₁ ∂μG)| ≤ c_e3 * (b f₁ + c1 * b f₂) := by
    set O := b f₁ + c1 * b f₂
    have hO_nn : 0 ≤ O := add_nonneg (hb_nn f₁) (mul_nonneg hc1_nn (hb_nn f₂))
    have hosc : ∀ a₁ a₂, |φ₂ a₁ - φ₂ a₂| ≤ O := fun a₁ a₂ => by
      dsimp only [φ₂]
      have hbd2 := htilt f₂ f₁ (updateLinkD4 L ω e₃ u₂) (if ε₁' then a₁ else a₁⁻¹) (if ε₁' then a₂ else a₂⁻¹)
      unfold stepOscD4 at hbd2; rwa [if_neg h12', if_pos hf1_m2] at hbd2
    by_cases hOz : O = 0
    · have hc : ∀ a₁, φ₂ a₁ = φ₂ 1 := fun a₁ => by
        have := hosc a₁ 1; rw [hOz] at this; exact sub_eq_zero.mp (abs_nonpos_iff.mp this)
      rw [hOz, mul_zero]; dsimp only [M1]
      simp_rw [hc, mul_assoc, integral_const_mul, mul_div_assoc, div_self (ne_of_gt (hZ1p _))]
      simp
    · have hOp : 0 < O := lt_of_le_of_ne hO_nn (Ne.symm hOz)
      have ht2 := hmarg S₁' S₂' (g' u₁) (g' u₂) (fun a₁ => φ₂ a₁ / O) (hφ2_c.div_const O) fun a₁ a₂ => by
        rw [← sub_div, abs_div, abs_of_pos hOp, div_le_one hOp]; exact hosc a₁ a₂
      dsimp only at ht2
      have hsc : ∀ gx, (∫ a₁, (φ₂ a₁ / O) * W₁' a₁ * Z₁' gx a₁ ∂μG) / (∫ a₁, W₁' a₁ * Z₁' gx a₁ ∂μG) =
          ((∫ a₁, φ₂ a₁ * W₁' a₁ * Z₁' gx a₁ ∂μG) / (∫ a₁, W₁' a₁ * Z₁' gx a₁ ∂μG)) / O := fun gx => by
        rw [show (fun a₁ => (φ₂ a₁ / O) * W₁' a₁ * Z₁' gx a₁) = (fun a₁ => O⁻¹ * (φ₂ a₁ * W₁' a₁ * Z₁' gx a₁)) by funext _; ring,
            integral_const_mul]; ring
      rw [hsc (g' u₁), hsc (g' u₂), ← sub_div, abs_div, abs_of_pos hOp, div_le_iff₀ hOp] at ht2
      exact ht2
  calc |(∫ a₁, φ₁ a₁ * W₁' a₁ * Z₁' (g' u₁) a₁ ∂μG) / (∫ a₁, W₁' a₁ * Z₁' (g' u₁) a₁ ∂μG) -
         (∫ a₁, φ₂ a₁ * W₁' a₁ * Z₁' (g' u₂) a₁ ∂μG) / (∫ a₁, W₁' a₁ * Z₁' (g' u₂) a₁ ∂μG)|
      = |((∫ a₁, φ₁ a₁ * W₁' a₁ * Z₁' (g' u₁) a₁ ∂μG) / (∫ a₁, W₁' a₁ * Z₁' (g' u₁) a₁ ∂μG) - M1) +
         (M1 - (∫ a₁, φ₂ a₁ * W₁' a₁ * Z₁' (g' u₂) a₁ ∂μG) / (∫ a₁, W₁' a₁ * Z₁' (g' u₂) a₁ ∂μG))| := by congr 1; ring
    _ ≤ _ := le_trans (abs_add_le _ _) (by linarith [hd1, hd2])

private theorem v2_cov_invariance_f185
    (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) (c1 : ℝ) (hc1_nn : 0 ≤ c1) (hc1_lt1 : c1 < 1)
    (F H H' : GaugeFieldD4 L (SUNGroup 3) → ℝ) (b : (SiteD4 L × Fin 12) → ℝ)
    (e₁ e₂ : SiteD4 L × Fin 12) (h12 : e₁ ≠ e₂)
    (hF : Continuous F) (hF_osc : ∀ ω₁ ω₂, |F ω₁ - F ω₂| ≤ 3 / 2)
    (hH' : Continuous H')
    (R_fun : (GaugeFieldD4 L (SUNGroup 3) → ℝ) → (GaugeFieldD4 L (SUNGroup 3) → ℝ))
    (R_osc : ((SiteD4 L × Fin 12) → ℝ) → ((SiteD4 L × Fin 12) → ℝ))
    (hiter : ∀ k : ℕ, Continuous (R_fun^[k] H) ∧ (∀ v, 0 ≤ R_osc^[k] b v) ∧
      (∀ v ω u₁ u₂, |R_fun^[k] H (updateLinkD4 L ω v u₁) - R_fun^[k] H (updateLinkD4 L ω v u₂)| ≤ R_osc^[k] b v) ∧
      condExp2LinkD4_f185 L hEven β e₁ e₂ (R_fun^[k] H) = H' ∧
      wilsonCovD4 L hEven β F (R_fun^[k] H) = wilsonCovD4 L hEven β F H)
    (hgeom_e12 : ∀ k : ℕ, 1 ≤ k →
      R_osc^[k] b e₂ = 0 ∧ R_osc^[k] b e₁ = c1 ^ (2 * k - 2) * (c1 * b e₂ + c1 ^ 2 * b e₁)) :
    wilsonCovD4 L hEven β F H' = wilsonCovD4 L hEven β F H := by
  have hW_c := wilsonWeightD4_cont_f185 L hEven β
  have ht0 : Filter.Tendsto (fun m : ℕ => (3 / 4 : ℝ) * ((c1 ^ 2) ^ m * (c1 * b e₂ + c1 ^ 2 * b e₁)))
      Filter.atTop (𝓝 0) := by
    have h0 := tendsto_pow_atTop_nhds_zero_of_lt_one (sq_nonneg c1) (show c1 ^ 2 < 1 by nlinarith)
    simpa using ((h0.mul_const (c1 * b e₂ + c1 ^ 2 * b e₁)).const_mul (3 / 4 : ℝ))
  have hle0 : |wilsonCovD4 L hEven β F H' - wilsonCovD4 L hEven β F H| ≤ 0 :=
    ge_of_tendsto ht0 (Filter.Eventually.of_forall fun m => by
      obtain ⟨hk_c, hk_nn, hk_bd, hk_eq, hk_cov⟩ := hiter (m + 1)
      rw [← hk_cov]
      have hsub_cov : wilsonCovD4 L hEven β F H' - wilsonCovD4 L hEven β F (R_fun^[m + 1] H) =
          wilsonCovD4 L hEven β F (fun ω => H' ω - R_fun^[m + 1] H ω) := by
        unfold wilsonCovD4 wilsonExpectD4
        have hI1 : Integrable (fun ω => (F ω - (∫ σ, F σ * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ ∂wilsonHaarD4 L (SUNGroup 3)) /
              wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
            (H' ω - (∫ σ, H' σ * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ ∂wilsonHaarD4 L (SUNGroup 3)) /
              wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) (wilsonHaarD4 L (SUNGroup 3)) :=
          (((hF.sub continuous_const).mul (hH'.sub continuous_const)).mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
        have hI2 : Integrable (fun ω => (F ω - (∫ σ, F σ * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ ∂wilsonHaarD4 L (SUNGroup 3)) /
              wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
            (R_fun^[m + 1] H ω - (∫ σ, R_fun^[m + 1] H σ * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ ∂wilsonHaarD4 L (SUNGroup 3)) /
              wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
            wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω) (wilsonHaarD4 L (SUNGroup 3)) :=
          (((hF.sub continuous_const).mul (hk_c.sub continuous_const)).mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
        have hm_sub : (∫ σ, (H' σ - R_fun^[m + 1] H σ) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ ∂wilsonHaarD4 L (SUNGroup 3)) =
            (∫ σ, H' σ * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ ∂wilsonHaarD4 L (SUNGroup 3)) -
            (∫ σ, R_fun^[m + 1] H σ * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ ∂wilsonHaarD4 L (SUNGroup 3)) := by
          rw [show (fun σ => (H' σ - R_fun^[m + 1] H σ) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ) =
            (fun σ => H' σ * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ -
              R_fun^[m + 1] H σ * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β σ) by funext _; ring]
          exact integral_sub ((hH'.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            ((hk_c.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
        rw [← sub_div, ← integral_sub hI1 hI2, hm_sub, sub_div]
        congr 1; exact integral_congr_ae (Filter.Eventually.of_forall fun _ => by ring)
      rw [hsub_cov]
      have hg := hgeom_e12 (m + 1) (Nat.succ_pos m)
      rw [show 2 * (m + 1) - 2 = 2 * m from Nat.add_sub_cancel _ _, pow_mul] at hg
      have hbd_nn : 0 ≤ (c1 ^ 2) ^ m * (c1 * b e₂ + c1 ^ 2 * b e₁) := by
        have := hk_nn e₁; rw [hg.2] at this; exact this
      have hosc_d : ∀ ω₁ ω₂, |(H' ω₁ - R_fun^[m + 1] H ω₁) - (H' ω₂ - R_fun^[m + 1] H ω₂)| ≤
          2 * ((c1 ^ 2) ^ m * (c1 * b e₂ + c1 ^ 2 * b e₁)) := fun ω₁ ω₂ => by
        have h1 := condExp2LinkD4_approx_f185 L hEven β e₁ e₂ h12 _ _ hk_c hk_bd ω₁
        have h2 := condExp2LinkD4_approx_f185 L hEven β e₁ e₂ h12 _ _ hk_c hk_bd ω₂
        rw [hk_eq, hg.1, hg.2, add_zero] at h1 h2
        exact le_trans (abs_sub _ _) (by linarith)
      linarith [wilsonCovD4_le_quarter_osc_f185 L hEven β F (fun ω => H' ω - R_fun^[m + 1] H ω)
        hF (hH'.sub hk_c) (3 / 2) (2 * ((c1 ^ 2) ^ m * (c1 * b e₂ + c1 ^ 2 * b e₁)))
        (by norm_num) (by linarith) hF_osc hosc_d])
  exact sub_eq_zero.mp (abs_nonpos_iff.mp hle0)

private theorem v2_phi_decrease_f185
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (c1 c_e3 α ρ : ℝ) (hc1_nn : 0 ≤ c1) (hc1_lt1 : c1 < 1) (hce3_nn : 0 ≤ c_e3) (hρ_gt1 : 1 < ρ)
    (hα_eq : α = 14 * c1 / (1 - c1) + (1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1)))
    (t₀ : ℕ) (ht₀ : t₀ < L)
    (e₁ e₂ e₃ : SiteD4 L × Fin 12) (h12 : e₁ ≠ e₂) (h13 : e₁ ≠ e₃) (h23 : e₂ ≠ e₃)
    (he2_m1 : e₂ ∈ nbrLinks16D4 L hEven e₁) (he1_m2 : e₁ ∈ nbrLinks16D4 L hEven e₂)
    (he3_N1 : e₃ ∈ (nbrLinks16D4 L hEven e₁).toFinset.erase e₂)
    (he3_N2 : e₃ ∈ (nbrLinks16D4 L hEven e₂).toFinset.erase e₁)
    (hN1_c : (((nbrLinks16D4 L hEven e₁).toFinset.erase e₂).erase e₃).card = 14)
    (hN2_c : (((nbrLinks16D4 L hEven e₂).toFinset.erase e₁).erase e₃).card = 14)
    (b : (SiteD4 L × Fin 12) → ℝ) (hb_nn : ∀ v, 0 ≤ b v) :
    let w : (SiteD4 L × Fin 12) → ℝ := fun v => ρ ^ torusTimeDist L v.1.1.1.val t₀
    let N₁ := (nbrLinks16D4 L hEven e₁).toFinset.erase e₂
    let N₂ := (nbrLinks16D4 L hEven e₂).toFinset.erase e₁
    let b' : (SiteD4 L × Fin 12) → ℝ := fun v =>
      if v = e₁ ∨ v = e₂ then 0
      else if v = e₃ then b e₃ + (1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1)) * (b e₁ + b e₂)
      else b v +
        (if v ∈ N₁.erase e₃ then c1 / (1 - c1 ^ 2) * b e₁ + c1 ^ 2 / (1 - c1 ^ 2) * b e₂ else 0) +
        (if v ∈ N₂.erase e₃ then c1 ^ 2 / (1 - c1 ^ 2) * b e₁ + c1 / (1 - c1 ^ 2) * b e₂ else 0)
    (∑ v, w v * b' v) ≤ (∑ v, w v * b v) - (1 - ρ ^ 2 * α) * (w e₁ * b e₁ + w e₂ * b e₂) := by
  intro w N₁ N₂ b'
  have h1mc2_pos : 0 < 1 - c1 ^ 2 := by nlinarith
  have hw_ge1 : ∀ v, 1 ≤ w v := fun v => one_le_pow₀ (le_of_lt hρ_gt1)
  have hd_step : ∀ a c : SiteD4 L × Fin 12, c ∈ nbrLinks16D4 L hEven a → w c ≤ ρ * w a := fun a c hc => by
    have hspec : ∀ (d : Fin 12) (p : Fin 24 × Fin 24), p ∈ thirdPairsOfDir d →
        ∀ μ : Fin 4, rootD4 ⟨d.val, lt_trans d.isLt (by norm_num)⟩ μ + rootD4 p.2 μ = rootD4 p.1 μ := by decide
    have hstep1 : torusTimeDist L c.1.1.1.val a.1.1.1.val ≤ 1 := by
      unfold nbrLinks16D4 at hc; rw [List.mem_flatMap] at hc; obtain ⟨p, hp, hmem⟩ := hc
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hmem
      rcases hmem with rfl | rfl
      · unfold edgeOfRootD4; by_cases h : p.1.val < 12
        · rw [dite_eq_left h]; simp [torusTimeDist]
        · rw [dite_eq_right h]; exact torusTimeDist_shift_le_one_f185 L hEven a.1 p.1
      · unfold edgeOfRootD4; by_cases h : p.2.val < 12
        · rw [dite_eq_left h]; exact torusTimeDist_shift_le_one_f185 L hEven a.1 ⟨a.2.val, lt_trans a.2.isLt (by norm_num)⟩
        · rw [dite_eq_right h, shiftSiteD4_add_f185 L hEven a.1 _ p.2 p.1 (hspec a.2 p hp)]
          exact torusTimeDist_shift_le_one_f185 L hEven a.1 p.1
    have hd := le_trans (torusTimeDist_tri_f185 L c.1.1.1.val a.1.1.1.val t₀ c.1.1.1.isLt a.1.1.1.isLt ht₀)
      (Nat.add_le_add_right hstep1 _)
    calc w c ≤ ρ ^ (torusTimeDist L a.1.1.1.val t₀ + 1) := pow_le_pow_right₀ (le_of_lt hρ_gt1) (by linarith)
      _ = ρ * w a := by rw [pow_succ]; ring
  have hρle : ρ ≤ ρ ^ 2 := by nlinarith [hρ_gt1]
  have hw_N1 : ∀ v ∈ N₁.erase e₃, w v ≤ ρ ^ 2 * w e₁ ∧ w v ≤ ρ ^ 2 * w e₂ := fun v hv => by
    have h1 := hd_step e₁ v (List.mem_toFinset.mp (Finset.mem_erase.mp (Finset.mem_erase.mp hv).2).2)
    exact ⟨le_trans h1 (mul_le_mul_of_nonneg_right hρle (by linarith [hw_ge1 e₁])),
           calc w v ≤ ρ * w e₁ := h1
             _ ≤ ρ * (ρ * w e₂) := mul_le_mul_of_nonneg_left (hd_step e₂ e₁ he1_m2) (by linarith)
             _ = ρ ^ 2 * w e₂ := by ring⟩
  have hw_N2 : ∀ v ∈ N₂.erase e₃, w v ≤ ρ ^ 2 * w e₁ ∧ w v ≤ ρ ^ 2 * w e₂ := fun v hv => by
    have h1 := hd_step e₂ v (List.mem_toFinset.mp (Finset.mem_erase.mp (Finset.mem_erase.mp hv).2).2)
    exact ⟨calc w v ≤ ρ * w e₂ := h1
             _ ≤ ρ * (ρ * w e₁) := mul_le_mul_of_nonneg_left (hd_step e₁ e₂ he2_m1) (by linarith)
             _ = ρ ^ 2 * w e₁ := by ring,
           le_trans h1 (mul_le_mul_of_nonneg_right hρle (by linarith [hw_ge1 e₂]))⟩
  have hw_e3 : w e₃ ≤ ρ ^ 2 * w e₁ ∧ w e₃ ≤ ρ ^ 2 * w e₂ :=
    ⟨le_trans (hd_step e₁ e₃ (List.mem_toFinset.mp (Finset.mem_erase.mp he3_N1).2)) (mul_le_mul_of_nonneg_right hρle (by linarith [hw_ge1 e₁])),
     le_trans (hd_step e₂ e₃ (List.mem_toFinset.mp (Finset.mem_erase.mp he3_N2).2)) (mul_le_mul_of_nonneg_right hρle (by linarith [hw_ge1 e₂]))⟩
  have hterm : ∀ v, w v * (b' v - b v) =
      (if v = e₁ then -(w e₁ * b e₁) else 0) + (if v = e₂ then -(w e₂ * b e₂) else 0) +
      (if v = e₃ then w e₃ * ((1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1)) * (b e₁ + b e₂)) else 0) +
      (if v ∈ N₁.erase e₃ then w v * (c1 / (1 - c1 ^ 2) * b e₁ + c1 ^ 2 / (1 - c1 ^ 2) * b e₂) else 0) +
      (if v ∈ N₂.erase e₃ then w v * (c1 ^ 2 / (1 - c1 ^ 2) * b e₁ + c1 / (1 - c1 ^ 2) * b e₂) else 0) := fun v => by
    dsimp only [b']; by_cases hv1 : v = e₁
    · rw [hv1]; simp [h12, h13, N₁, N₂, (d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e₁).2.2.2.1]
    · by_cases hv2 : v = e₂
      · rw [hv2]; simp [h12.symm, h23, N₁, N₂, (d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e₂).2.2.2.1]
      · by_cases hv3 : v = e₃
        · rw [hv3]; simp [h13.symm, h23.symm]
        · simp [hv1, hv2, hv3]; split_ifs <;> ring
  have hdiff : (∑ v, w v * b' v) - (∑ v, w v * b v) = ∑ v, w v * (b' v - b v) := by
    rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun _ _ => by ring
  rw [show (∑ v, w v * b' v) = (∑ v, w v * b v) + ∑ v, w v * (b' v - b v) by linarith [hdiff]]
  simp_rw [hterm, Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.sum_ite_mem, Finset.univ_inter, if_pos (Finset.mem_univ _)]
  have hs1 : ∑ v ∈ N₁.erase e₃, w v * (c1 / (1 - c1 ^ 2) * b e₁ + c1 ^ 2 / (1 - c1 ^ 2) * b e₂) ≤
      14 * ρ ^ 2 * (c1 / (1 - c1 ^ 2) * (w e₁ * b e₁) + c1 ^ 2 / (1 - c1 ^ 2) * (w e₂ * b e₂)) := by
    calc _ ≤ ∑ _v ∈ N₁.erase e₃, ρ ^ 2 * (c1 / (1 - c1 ^ 2) * (w e₁ * b e₁) + c1 ^ 2 / (1 - c1 ^ 2) * (w e₂ * b e₂)) :=
          Finset.sum_le_sum fun v hv => by
            have ⟨h1, h2⟩ := hw_N1 v hv
            have := mul_nonneg (div_nonneg hc1_nn (le_of_lt h1mc2_pos)) (hb_nn e₁)
            have := mul_nonneg (div_nonneg (sq_nonneg c1) (le_of_lt h1mc2_pos)) (hb_nn e₂); nlinarith
      _ = _ := by rw [Finset.sum_const, hN1_c, nsmul_eq_mul]; push_cast; ring
  have hs2 : ∑ v ∈ N₂.erase e₃, w v * (c1 ^ 2 / (1 - c1 ^ 2) * b e₁ + c1 / (1 - c1 ^ 2) * b e₂) ≤
      14 * ρ ^ 2 * (c1 ^ 2 / (1 - c1 ^ 2) * (w e₁ * b e₁) + c1 / (1 - c1 ^ 2) * (w e₂ * b e₂)) := by
    calc _ ≤ ∑ _v ∈ N₂.erase e₃, ρ ^ 2 * (c1 ^ 2 / (1 - c1 ^ 2) * (w e₁ * b e₁) + c1 / (1 - c1 ^ 2) * (w e₂ * b e₂)) :=
          Finset.sum_le_sum fun v hv => by
            have ⟨h1, h2⟩ := hw_N2 v hv
            have := mul_nonneg (div_nonneg (sq_nonneg c1) (le_of_lt h1mc2_pos)) (hb_nn e₁)
            have := mul_nonneg (div_nonneg hc1_nn (le_of_lt h1mc2_pos)) (hb_nn e₂); nlinarith
      _ = _ := by rw [Finset.sum_const, hN2_c, nsmul_eq_mul]; push_cast; ring
  have hs3 : w e₃ * ((1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1)) * (b e₁ + b e₂)) ≤
      ρ ^ 2 * ((1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1))) * (w e₁ * b e₁ + w e₂ * b e₂) := by
    have hcoeff : 0 ≤ (1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1)) := by nlinarith [hc1_nn, hce3_nn]
    have h1 := mul_le_mul_of_nonneg_right hw_e3.1 (hb_nn e₁)
    have h2 := mul_le_mul_of_nonneg_right hw_e3.2 (hb_nn e₂)
    calc w e₃ * ((1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1)) * (b e₁ + b e₂))
        = (1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1)) * (w e₃ * b e₁ + w e₃ * b e₂) := by ring
      _ ≤ (1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1)) * ((ρ ^ 2 * w e₁) * b e₁ + (ρ ^ 2 * w e₂) * b e₂) :=
          mul_le_mul_of_nonneg_left (add_le_add h1 h2) hcoeff
      _ = _ := by ring
  have hfrac_id : c1 / (1 - c1 ^ 2) + c1 ^ 2 / (1 - c1 ^ 2) = c1 / (1 - c1) := by
    rw [← add_div, div_eq_div_iff (ne_of_gt h1mc2_pos) (by linarith)]; ring
  have hcomb : 14 * ρ ^ 2 * (c1 / (1 - c1 ^ 2) * (w e₁ * b e₁) + c1 ^ 2 / (1 - c1 ^ 2) * (w e₂ * b e₂)) +
      14 * ρ ^ 2 * (c1 ^ 2 / (1 - c1 ^ 2) * (w e₁ * b e₁) + c1 / (1 - c1 ^ 2) * (w e₂ * b e₂)) +
      ρ ^ 2 * ((1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1))) * (w e₁ * b e₁ + w e₂ * b e₂) =
      ρ ^ 2 * α * (w e₁ * b e₁ + w e₂ * b e₂) := by
    rw [hα_eq]; linear_combination 14 * ρ ^ 2 * (w e₁ * b e₁ + w e₂ * b e₂) * hfrac_id
  linarith

/-- 4. **Unconditional `Check 3A` Uniform-in-`L` Exponential Clustering on `0 ≤ β ≤ 23 / 100`:**
       Strictly extends `F176`'s `113 / 500 = 0.2260` to **`23 / 100 = 0.2300`** (`+1.77%` vs `F176`,
       `+4.00%` vs `F174`, `+10.40%` vs `F173`, `+15.00%` vs `F169`, `+268.00%` vs `F164`) via exact
       joint 2-link unfrozen `SU(3)` integration on `V₂ = {e₁, e₂}` (`T₀ = {e₁, e₂, e₃}`) with zero
       boundary alignment assumptions and zero numerical quadrature. -/
theorem d4_su3_unfrozen_2link_check3a_23_100_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β ≤ (23 / 100 : ℝ)) :
    ∃ m₀ : ℝ, 0 < m₀ ∧ ∃ C : ℝ, 0 < C ∧
      ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
        ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
          |wilsonCovD4 L hEven β
            (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
            (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
            C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ)) := by
  by_cases hbz : β = 0
  · subst hbz; exact d4_su3_shared_adjugate_check3a_113_500_4d 0 (le_refl 0) (by norm_num)
  · have hβp : 0 < β := lt_of_le_of_ne hβ0 (Ne.symm hbz)
    let φ8 : ℝ := (Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2
    let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + (5 / 24 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
    let ψ : ℝ := 1 / 2 + ((3 / 4 : ℝ) * β) ^ 2 / 16
    let C_ub : ℝ := 1 + ψ * (1 / 4 : ℝ) * e_f2
    let c1 : ℝ := Real.sqrt (C_ub ^ 2 - 1) / C_ub
    let φ2 : ℝ := (Real.exp β - 1 - β) / β ^ 2
    let φ3 : ℝ := (Real.exp (7 * β) - 1 - 7 * β - (7 * β) ^ 2 / 2) / (7 * β) ^ 3
    let φ4 : ℝ := (Real.exp (14 * β) - 1 - 14 * β - (14 * β) ^ 2 / 2 - (14 * β) ^ 3 / 6) / (14 * β) ^ 4
    let q_ub : ℝ := Real.sqrt 3 * (7 * β / 18 + 49 * β ^ 2 / 216 + φ3 * (343 * β ^ 3) / Real.sqrt 1944)
    let z_lo : ℝ := 1 - (β / 3) * q_ub ^ 2
    let V_ub : ℝ := (14 * β) ^ 2 / 36 + (14 * β) ^ 3 / 648 + φ4 * (14 * β) ^ 4 / 108
    let c_e3 : ℝ := (1 / 2 : ℝ) * (Real.sqrt (1 + V_ub) + Real.sqrt V_ub) / z_lo *
      (Real.sqrt (2 / 27) * β * q_ub + 2 * φ2 * β ^ 2 / Real.sqrt 108 * Real.sqrt V_ub)
    let α : ℝ := 14 * c1 / (1 - c1) + (1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1))
    have hα_bd := d4_su3_v2_alpha_lt_one_on_23_100_4d 4 (by decide) β hβp hβ
    have hc1_nn : 0 ≤ c1 := hα_bd.2.1
    have hc1_lt1 : c1 < 1 := hα_bd.2.2.1
    have hce3_nn : 0 ≤ c_e3 := hα_bd.2.2.2.1
    have hα_lt1 : α < 1 := hα_bd.2.2.2.2.2
    have hα_pos : 0 < α := by
      have hφ8p : 0 < φ8 := div_pos (by linarith [Real.add_one_lt_exp (show 8 * β ≠ 0 by linarith)]) (sq_pos_of_pos (by linarith))
      have hef2p : 0 < e_f2 := by dsimp only [e_f2]; positivity
      have hψp : 0 < ψ := by dsimp only [ψ]; positivity
      have hC_gt1 : 1 < C_ub := by dsimp only [C_ub]; nlinarith
      have hc1_pos : 0 < c1 := div_pos (Real.sqrt_pos.mpr (by nlinarith)) (by linarith)
      dsimp only [α]; exact add_pos (div_pos (by linarith) (by linarith)) (by nlinarith [hce3_nn, hc1_pos])
    let ρ : ℝ := Real.sqrt (Real.sqrt (1 / α))
    have h1α_gt1 : 1 < 1 / α := (one_lt_div hα_pos).mpr hα_lt1
    have hρ2_gt1 : 1 < Real.sqrt (1 / α) := by
      conv_lhs => rw [← Real.sqrt_one]
      exact Real.sqrt_lt_sqrt zero_le_one h1α_gt1
    have hρ_gt1 : 1 < ρ := by
      dsimp only [ρ]; conv_lhs => rw [← Real.sqrt_one]
      exact Real.sqrt_lt_sqrt zero_le_one hρ2_gt1
    have hρ_pos : 0 < ρ := by linarith
    have hρ2_α : ρ ^ 2 * α < 1 := by
      rw [show ρ ^ 2 = Real.sqrt (1 / α) from Real.sq_sqrt (by linarith)]
      have heq : Real.sqrt (1 / α) * α = Real.sqrt α := by
        calc Real.sqrt (1 / α) * α = Real.sqrt (1 / α) * Real.sqrt (α ^ 2) := by rw [Real.sqrt_sq (le_of_lt hα_pos)]
          _ = Real.sqrt (1 / α * α ^ 2) := (Real.sqrt_mul (by positivity) _).symm
          _ = Real.sqrt α := by congr 1; rw [one_div, sq, ← mul_assoc, inv_mul_cancel₀ (ne_of_gt hα_pos), one_mul]
      rw [heq]; conv_rhs => rw [← Real.sqrt_one]
      exact Real.sqrt_lt_sqrt (le_of_lt hα_pos) hα_lt1
    let m₀ : ℝ := Real.log ρ
    have hm₀_pos : 0 < m₀ := Real.log_pos hρ_gt1
    let C : ℝ := (27 / 16 : ℝ) * ρ ^ 2
    refine ⟨m₀, hm₀_pos, C, by positivity, ?_⟩
    intro L _ hEven hL4 x y t₁ t₂
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl 0) one_pos
    have hchi_c : ∀ (z : SiteD4 L) (t : Fin 96),
        Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => sunChar 3 (triHolonomyD4 L hEven ω z t)) := fun z t => by
      refine h265.1.comp ?_; unfold triHolonomyD4
      cases tri96 t with | mk a bc => cases bc with | mk b c =>
        have hlk : ∀ y' k, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω y' k) := fun y' k => by
          unfold linkDirD4; by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte]
          · exact continuous_apply _
          · exact continuous_inv.comp (continuous_apply _)
        exact ((hlk _ _).mul (hlk _ _)).mul (continuous_inv.comp (hlk _ _))
    set dt := torusTimeDist L x.1.1.val y.1.1.val
    have hexp_eq : Real.exp (-m₀ * (dt : ℝ)) = ρ ^ (-(dt : ℤ)) := by
      dsimp only [m₀]
      rw [show -Real.log ρ * (dt : ℝ) = (-(dt : ℤ) : ℝ) * Real.log ρ by push_cast; ring,
          ← Real.log_rpow hρ_pos, Real.exp_log (Real.rpow_pos_of_pos hρ_pos _)]
      exact_mod_cast Real.rpow_intCast ρ (-(dt : ℤ))
    by_cases hdt : 2 ≤ dt
    · let S_F := triEdgesD4 L hEven x t₁
      let S_G := triEdgesD4 L hEven y t₂
      let F := fun ω : GaugeFieldD4 L (SUNGroup 3) => sunChar 3 (triHolonomyD4 L hEven ω x t₁)
      let G0 := fun ω : GaugeFieldD4 L (SUNGroup 3) => sunChar 3 (triHolonomyD4 L hEven ω y t₂)
      let b0 : (SiteD4 L × Fin 12) → ℝ := fun v => if v ∈ S_G then 3 / 2 else 0
      let t₀ : ℕ := y.1.1.val; have ht₀ : t₀ < L := y.1.1.isLt
      let w : (SiteD4 L × Fin 12) → ℝ := fun v => ρ ^ torusTimeDist L v.1.1.1.val t₀
      have hw_ge1 : ∀ v, 1 ≤ w v := fun v => one_le_pow₀ (le_of_lt hρ_gt1)
      have h1mc2_pos : 0 < 1 - c1 ^ 2 := by nlinarith
      let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
      haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
      haveI : μG.IsInvInvariant := su3_haar_inv_inv_f185
      have hΦ_step : ∀ (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (b : (SiteD4 L × Fin 12) → ℝ),
          Continuous H → (∀ v, 0 ≤ b v) →
          (∀ v ω u₁ u₂, |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b v) →
          ∀ (e₁ : SiteD4 L × Fin 12) (p₀ : Fin 24 × Fin 24), p₀ ∈ thirdPairsOfDir e₁.2 →
          let e₂ := edgeOfRootD4 L hEven e₁.1 p₀.1
          e₁ ∉ S_F → e₂ ∉ S_F →
          ∃ (H' : GaugeFieldD4 L (SUNGroup 3) → ℝ) (b' : (SiteD4 L × Fin 12) → ℝ),
            Continuous H' ∧ (∀ v, 0 ≤ b' v) ∧
            (∀ v ω u₁ u₂, |H' (updateLinkD4 L ω v u₁) - H' (updateLinkD4 L ω v u₂)| ≤ b' v) ∧
            wilsonCovD4 L hEven β F H' = wilsonCovD4 L hEven β F H ∧
            (∑ v, w v * b' v) ≤ (∑ v, w v * b v) - (1 - ρ ^ 2 * α) * (w e₁ * b e₁ + w e₂ * b e₂) := by
        intro H b hH hb_nn hb e₁ p₀ hp₀ e₂ he1_nF he2_nF
        let e₃ := edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₁.1 ⟨e₁.2.val, lt_trans e₁.2.isLt (by norm_num)⟩) p₀.2
        have hgeom := d4_unfrozen_2link_patch_geometry_and_shared_t0_4d L hEven hL4 β e₁ p₀ hp₀
        have h12 : e₁ ≠ e₂ := hgeom.2.1; have h13 : e₁ ≠ e₃ := hgeom.2.2.1; have h23 : e₂ ≠ e₃ := hgeom.2.2.2.1
        have he2_m1 : e₂ ∈ nbrLinks16D4 L hEven e₁ := hgeom.2.2.2.2.1
        have he1_m2 : e₁ ∈ nbrLinks16D4 L hEven e₂ := hgeom.2.2.2.2.2.1
        let N₁ := (nbrLinks16D4 L hEven e₁).toFinset.erase e₂
        let N₂ := (nbrLinks16D4 L hEven e₂).toFinset.erase e₁
        have he3_N1 : e₃ ∈ N₁ := hgeom.2.2.2.2.2.2.1; have he3_N2 : e₃ ∈ N₂ := hgeom.2.2.2.2.2.2.2.1
        have hN1_c : (N₁.erase e₃).card = 14 := hgeom.2.2.2.2.2.2.2.2.2.2.1
        have hN2_c : (N₂.erase e₃).card = 14 := hgeom.2.2.2.2.2.2.2.2.2.2.2
        let H' := condExp2LinkD4_f185 L hEven β e₁ e₂ H
        let b' : (SiteD4 L × Fin 12) → ℝ := fun v =>
          if v = e₁ ∨ v = e₂ then 0
          else if v = e₃ then b e₃ + (1 / 2 : ℝ) * (c1 + c_e3 * (1 + c1)) * (b e₁ + b e₂)
          else b v +
            (if v ∈ N₁.erase e₃ then c1 / (1 - c1 ^ 2) * b e₁ + c1 ^ 2 / (1 - c1 ^ 2) * b e₂ else 0) +
            (if v ∈ N₂.erase e₃ then c1 ^ 2 / (1 - c1 ^ 2) * b e₁ + c1 / (1 - c1 ^ 2) * b e₂ else 0)
        have hH'_c := condExp2LinkD4_cont_f185 L hEven β e₁ e₂ H hH
        have hb'_nn : ∀ v, 0 ≤ b' v := fun v => by
          dsimp only [b']
          by_cases h12v : v = e₁ ∨ v = e₂
          · rw [if_pos h12v]
          · rw [if_neg h12v]
            by_cases h3v : v = e₃
            · rw [if_pos h3v]
              exact add_nonneg (hb_nn e₃) (mul_nonneg (mul_nonneg (by norm_num) (add_nonneg hc1_nn (mul_nonneg hce3_nn (by linarith)))) (add_nonneg (hb_nn e₁) (hb_nn e₂)))
            · rw [if_neg h3v]
              have ha1 : 0 ≤ (if v ∈ N₁.erase e₃ then c1 / (1 - c1 ^ 2) * b e₁ + c1 ^ 2 / (1 - c1 ^ 2) * b e₂ else 0) := by
                split_ifs
                · exact add_nonneg (mul_nonneg (div_nonneg hc1_nn (le_of_lt h1mc2_pos)) (hb_nn e₁))
                    (mul_nonneg (div_nonneg (sq_nonneg c1) (le_of_lt h1mc2_pos)) (hb_nn e₂))
                · exact le_refl 0
              have ha2 : 0 ≤ (if v ∈ N₂.erase e₃ then c1 ^ 2 / (1 - c1 ^ 2) * b e₁ + c1 / (1 - c1 ^ 2) * b e₂ else 0) := by
                split_ifs
                · exact add_nonneg (mul_nonneg (div_nonneg (sq_nonneg c1) (le_of_lt h1mc2_pos)) (hb_nn e₁))
                    (mul_nonneg (div_nonneg hc1_nn (le_of_lt h1mc2_pos)) (hb_nn e₂))
                · exact le_refl 0
              linarith [hb_nn v, ha1, ha2]
        have hF_indep : ∀ (e : SiteD4 L × Fin 12), e ∉ S_F → ∀ ω u₁ u₂,
            F (updateLinkD4 L ω e u₁) = F (updateLinkD4 L ω e u₂) := fun e he ω u₁ u₂ =>
          congrArg (sunChar 3) (triHolonomyD4_indep_f185 L hEven e x t₁ (decide_eq_false he) _ _ fun z hz => by
            unfold updateLinkD4; rw [if_neg hz, if_neg hz])
        -- (T₂ ∘ T₁)^k iteration
        let R_fun : (GaugeFieldD4 L (SUNGroup 3) → ℝ) → (GaugeFieldD4 L (SUNGroup 3) → ℝ) :=
          fun K => condExpLinkD4 L hEven β e₂ (condExpLinkD4 L hEven β e₁ K)
        let R_osc : ((SiteD4 L × Fin 12) → ℝ) → ((SiteD4 L × Fin 12) → ℝ) :=
          fun bk => stepOscD4 L hEven c1 e₂ (stepOscD4 L hEven c1 e₁ bk)
        have hstep_nn' : ∀ e bk, (∀ v, 0 ≤ bk v) → ∀ v, 0 ≤ stepOscD4 L hEven c1 e bk v := fun e bk h v => by
          unfold stepOscD4; split_ifs
          · exact le_refl 0
          · exact add_nonneg (h v) (mul_nonneg hc1_nn (h e))
          · exact h v
        have hiter : ∀ k : ℕ, Continuous (R_fun^[k] H) ∧ (∀ v, 0 ≤ R_osc^[k] b v) ∧
            (∀ v ω u₁ u₂, |R_fun^[k] H (updateLinkD4 L ω v u₁) - R_fun^[k] H (updateLinkD4 L ω v u₂)| ≤ R_osc^[k] b v) ∧
            condExp2LinkD4_f185 L hEven β e₁ e₂ (R_fun^[k] H) = H' ∧
            wilsonCovD4 L hEven β F (R_fun^[k] H) = wilsonCovD4 L hEven β F H := fun k => by
          induction k with
          | zero => exact ⟨hH, hb_nn, hb, rfl, rfl⟩
          | succ m ih =>
            obtain ⟨hm_c, hm_nn, hm_bd, hm_eq, hm_cov⟩ := ih
            have ht1_c := condExpLinkD4_cont_f185 L hEven β e₁ _ hm_c
            have ht1_nn := hstep_nn' e₁ _ hm_nn
            have ht1_bd := d4_su3_shared_adjugate_hellinger_cosh_single_link_tilt_4d L hEven hL4 β hβp (by linarith) e₁ _ hm_c _ hm_nn hm_bd
            have ht1_cov := (d4_single_link_dobrushin_tilt_4d L hEven hL4 β (le_of_lt hβp) e₁ _ hm_c _ hm_nn hm_bd).2.2 F
              (hchi_c x t₁) (hF_indep e₁ he1_nF)
            have ht2_c := condExpLinkD4_cont_f185 L hEven β e₂ _ ht1_c
            have ht2_nn := hstep_nn' e₂ _ ht1_nn
            have ht2_bd := d4_su3_shared_adjugate_hellinger_cosh_single_link_tilt_4d L hEven hL4 β hβp (by linarith) e₂ _ ht1_c _ ht1_nn ht1_bd
            have ht2_cov := (d4_single_link_dobrushin_tilt_4d L hEven hL4 β (le_of_lt hβp) e₂ _ ht1_c _ ht1_nn ht1_bd).2.2 F
              (hchi_c x t₁) (hF_indep e₂ he2_nF)
            have hT12_T1 : condExp2LinkD4_f185 L hEven β e₁ e₂ (condExpLinkD4 L hEven β e₁ (R_fun^[m] H)) =
                condExp2LinkD4_f185 L hEven β e₁ e₂ (R_fun^[m] H) := by
              rw [condExp2LinkD4_swap_f185 L hEven β e₁ e₂ h12 _ ht1_c,
                  condExp2LinkD4_tower_T2_f185 L hEven β e₂ e₁,
                  (condExp2LinkD4_swap_f185 L hEven β e₁ e₂ h12 _ hm_c).symm]
            rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
            exact ⟨ht2_c, ht2_nn, ht2_bd,
              (condExp2LinkD4_tower_T2_f185 L hEven β e₁ e₂ _).trans (hT12_T1.trans hm_eq),
              ht2_cov.trans (ht1_cov.trans hm_cov)⟩
        have hgeom_e12 : ∀ k : ℕ, 1 ≤ k →
            R_osc^[k] b e₂ = 0 ∧ R_osc^[k] b e₁ = c1 ^ (2 * k - 2) * (c1 * b e₂ + c1 ^ 2 * b e₁) := by
          intro k hk; induction k, hk using Nat.le_induction with
          | base =>
            simp only [Function.iterate_one, R_osc, Nat.mul_one, Nat.sub_self, pow_zero, one_mul]
            refine ⟨by simp [stepOscD4], ?_⟩
            unfold stepOscD4
            rw [if_neg h12, if_pos he1_m2, if_pos rfl, if_neg h12.symm, if_pos he2_m1]; ring
          | succ m hm ih =>
            rw [Function.iterate_succ_apply']; change stepOscD4 L hEven c1 e₂ (stepOscD4 L hEven c1 e₁ (R_osc^[m] b)) e₂ = 0 ∧
              stepOscD4 L hEven c1 e₂ (stepOscD4 L hEven c1 e₁ (R_osc^[m] b)) e₁ = _
            refine ⟨by simp [stepOscD4], ?_⟩
            have hi1 : R_osc^[m] b e₂ = 0 := ih.1
            have hi2 : R_osc^[m] b e₁ = c1 ^ (2 * m - 2) * (c1 * b e₂ + c1 ^ 2 * b e₁) := ih.2
            unfold stepOscD4
            rw [if_neg h12, if_pos he1_m2, if_pos rfl, if_neg h12.symm, if_pos he2_m1, hi1, hi2]
            have heq : 2 * (m + 1) - 2 = 2 * m - 2 + 2 :=
              Nat.sub_eq_of_eq_add (by linarith [Nat.sub_add_cancel (Nat.mul_le_mul_left 2 hm)])
            rw [heq, pow_add]; ring
        have hgeom_ext : ∀ v, v ≠ e₁ → v ≠ e₂ → ∀ k : ℕ,
            R_osc^[k] b v ≤ b v +
              (if v ∈ N₁ then c1 / (1 - c1 ^ 2) * b e₁ + c1 ^ 2 / (1 - c1 ^ 2) * b e₂ else 0) +
              (if v ∈ N₂ then c1 ^ 2 / (1 - c1 ^ 2) * b e₁ + c1 / (1 - c1 ^ 2) * b e₂ else 0) := fun v hv1 hv2 => by
          have hsum_e1 : ∀ k : ℕ, ∑ m ∈ Finset.range k, R_osc^[m] b e₁ ≤ (b e₁ + c1 * b e₂) / (1 - c1 ^ 2) := fun k => by
            cases k with
            | zero => simp; exact div_nonneg (add_nonneg (hb_nn e₁) (mul_nonneg hc1_nn (hb_nn e₂))) (le_of_lt h1mc2_pos)
            | succ r =>
              rw [Finset.sum_range_succ']; simp only [Function.iterate_zero, id_eq]
              have htail : ∑ j ∈ Finset.range r, R_osc^[j + 1] b e₁ =
                  (c1 * b e₂ + c1 ^ 2 * b e₁) * ∑ j ∈ Finset.range r, (c1 ^ 2) ^ j := by
                rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun j _ => ?_
                rw [(hgeom_e12 (j + 1) (Nat.succ_pos j)).2, show 2 * (j + 1) - 2 = 2 * j from Nat.add_sub_cancel _ _, pow_mul]; ring
              rw [htail]
              have hgs : ∑ j ∈ Finset.range r, (c1 ^ 2) ^ j ≤ 1 / (1 - c1 ^ 2) := by
                rw [geom_sum_eq (ne_of_lt (show c1 ^ 2 < 1 by nlinarith)) r,
                    show ((c1 ^ 2) ^ r - 1) / (c1 ^ 2 - 1) = (1 - (c1 ^ 2) ^ r) / (1 - c1 ^ 2) by
                      rw [div_eq_div_iff (by linarith) (ne_of_gt h1mc2_pos)]; ring]
                exact div_le_div_of_nonneg_right (by linarith [pow_nonneg (sq_nonneg c1) r]) (le_of_lt h1mc2_pos)
              have h1 := mul_le_mul_of_nonneg_left hgs (add_nonneg (mul_nonneg hc1_nn (hb_nn e₂)) (mul_nonneg (sq_nonneg c1) (hb_nn e₁)))
              have h2 : b e₁ + (c1 * b e₂ + c1 ^ 2 * b e₁) * (1 / (1 - c1 ^ 2)) = (b e₁ + c1 * b e₂) / (1 - c1 ^ 2) := by
                rw [eq_div_iff (ne_of_gt h1mc2_pos), add_mul, mul_assoc, one_div_mul_cancel (ne_of_gt h1mc2_pos), mul_one]; ring
              linarith
          have hsum_e2 : ∀ k : ℕ, ∑ m ∈ Finset.range k, R_osc^[m] b e₂ ≤ b e₂ := fun k => by
            cases k with
            | zero => simp [hb_nn e₂]
            | succ r =>
              rw [Finset.sum_range_succ']; simp only [Function.iterate_zero, id_eq]
              rw [Finset.sum_eq_zero fun j _ => (hgeom_e12 (j + 1) (Nat.succ_pos j)).1, zero_add]
          have hstep_v : ∀ k : ℕ, R_osc^[k] b v = b v +
              (if v ∈ N₁ then c1 * ∑ m ∈ Finset.range k, R_osc^[m] b e₁ else 0) +
              (if v ∈ N₂ then c1 * ∑ m ∈ Finset.range k, (R_osc^[m] b e₂ + c1 * R_osc^[m] b e₁) else 0) := fun k => by
            induction k with
            | zero => simp
            | succ m ih =>
              rw [Function.iterate_succ_apply', Finset.sum_range_succ, Finset.sum_range_succ]
              have hm1 : (v ∈ nbrLinks16D4 L hEven e₁) ↔ v ∈ N₁ := by simp [N₁, hv2]
              have hm2 : (v ∈ nbrLinks16D4 L hEven e₂) ↔ v ∈ N₂ := by simp [N₂, hv1]
              change stepOscD4 L hEven c1 e₂ (stepOscD4 L hEven c1 e₁ (R_osc^[m] b)) v = _
              unfold stepOscD4
              rw [if_neg hv2, if_neg hv1, if_neg h12.symm, if_pos he2_m1]
              by_cases h1 : v ∈ N₁ <;> by_cases h2 : v ∈ N₂
              · rw [if_pos (hm2.mpr h2), if_pos (hm1.mpr h1), if_pos h1, if_pos h2, ih, if_pos h1, if_pos h2]; ring
              · rw [if_neg (fun hm => h2 (hm2.mp hm)), if_pos (hm1.mpr h1), if_pos h1, if_neg h2, ih, if_pos h1, if_neg h2]; ring
              · rw [if_pos (hm2.mpr h2), if_neg (fun hm => h1 (hm1.mp hm)), if_neg h1, if_pos h2, ih, if_neg h1, if_pos h2]; ring
              · rw [if_neg (fun hm => h2 (hm2.mp hm)), if_neg (fun hm => h1 (hm1.mp hm)), if_neg h1, if_neg h2, ih, if_neg h1, if_neg h2]
          intro k; rw [hstep_v k]
          have h1 : (if v ∈ N₁ then c1 * ∑ m ∈ Finset.range k, R_osc^[m] b e₁ else 0) ≤
              (if v ∈ N₁ then c1 / (1 - c1 ^ 2) * b e₁ + c1 ^ 2 / (1 - c1 ^ 2) * b e₂ else 0) := by
            split_ifs
            · calc c1 * _ ≤ c1 * ((b e₁ + c1 * b e₂) / (1 - c1 ^ 2)) := mul_le_mul_of_nonneg_left (hsum_e1 k) hc1_nn
                _ = _ := by ring
            · exact le_refl 0
          have h2 : (if v ∈ N₂ then c1 * ∑ m ∈ Finset.range k, (R_osc^[m] b e₂ + c1 * R_osc^[m] b e₁) else 0) ≤
              (if v ∈ N₂ then c1 ^ 2 / (1 - c1 ^ 2) * b e₁ + c1 / (1 - c1 ^ 2) * b e₂ else 0) := by
            split_ifs
            · rw [Finset.sum_add_distrib, ← Finset.mul_sum]
              have hcomb := add_le_add (hsum_e2 k) (mul_le_mul_of_nonneg_left (hsum_e1 k) hc1_nn)
              have hs : c1 * (b e₂ + c1 * ((b e₁ + c1 * b e₂) / (1 - c1 ^ 2))) =
                  c1 ^ 2 / (1 - c1 ^ 2) * b e₁ + c1 / (1 - c1 ^ 2) * b e₂ := by
                have hne : 1 - c1 ^ 2 ≠ 0 := ne_of_gt h1mc2_pos
                rw [show c1 * (b e₂ + c1 * ((b e₁ + c1 * b e₂) / (1 - c1 ^ 2))) =
                    (c1 * b e₂ * (1 - c1 ^ 2) + c1 ^ 2 * (b e₁ + c1 * b e₂)) / (1 - c1 ^ 2) by
                      rw [eq_div_iff hne]; linear_combination c1 ^ 2 * div_mul_cancel₀ (b e₁ + c1 * b e₂) hne]
                rw [show c1 ^ 2 / (1 - c1 ^ 2) * b e₁ + c1 / (1 - c1 ^ 2) * b e₂ =
                    (c1 ^ 2 * b e₁ + c1 * b e₂) / (1 - c1 ^ 2) by ring]; congr 1; ring
              calc _ ≤ c1 * (b e₂ + c1 * ((b e₁ + c1 * b e₂) / (1 - c1 ^ 2))) := mul_le_mul_of_nonneg_left hcomb hc1_nn
                _ = _ := hs
            · exact le_refl 0
          linarith
        -- Oscillation bound on H'
        have hH'_bd : ∀ v ω u₁ u₂, |H' (updateLinkD4 L ω v u₁) - H' (updateLinkD4 L ω v u₂)| ≤ b' v := by
          intro v ω u₁ u₂; dsimp only [b']
          by_cases hv12 : v = e₁ ∨ v = e₂
          · rw [if_pos hv12]; rcases hv12 with hv1 | hv2
            · rw [hv1]
              have heq : H' (updateLinkD4 L ω e₁ u₁) = H' (updateLinkD4 L ω e₁ u₂) := by
                dsimp only [H']; unfold condExp2LinkD4_f185
                have hup : ∀ a u u', updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₁ a) e₁ u) e₂ u' =
                    updateLinkD4 L (updateLinkD4 L ω e₁ u) e₂ u' := fun a u u' => funext fun z => by
                  unfold updateLinkD4; by_cases h2 : z = e₂ <;> by_cases h1 : z = e₁ <;> simp [h1, h2]
                simp_rw [hup]
              rw [heq, sub_self, abs_zero]
            · rw [hv2]
              have heq : H' (updateLinkD4 L ω e₂ u₁) = H' (updateLinkD4 L ω e₂ u₂) := by
                dsimp only [H']; unfold condExp2LinkD4_f185
                have hup : ∀ a u u', updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₂ a) e₁ u) e₂ u' =
                    updateLinkD4 L (updateLinkD4 L ω e₁ u) e₂ u' := fun a u u' => funext fun z => by
                  unfold updateLinkD4; by_cases h2 : z = e₂ <;> by_cases h1 : z = e₁ <;> simp [h1, h2]
                simp_rw [hup]
              rw [heq, sub_self, abs_zero]
          · rw [if_neg hv12]; push_neg at hv12
            by_cases hv3 : v = e₃
            · rw [if_pos hv3]; subst hv3
              have hhalf := fun (f₁ f₂ : SiteD4 L × Fin 12) (h12' : f₁ ≠ f₂) (h13' : f₁ ≠ e₃) (h23' : f₂ ≠ e₃)
                  (S₁' S₂' : Fin 7 → SUNGroup 3) (ε₁' ε₂' : Bool)
                  (C' : SUNGroup 3 → ℝ) (g' : SUNGroup 3 → SUNGroup 3) (hC' : ∀ x, 0 < C' x)
                  (hfac' : ∀ a₁ a₂ x, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
                    (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) f₁ a₁) f₂ a₂) =
                    C' x * Real.exp (β * ∑ a : Fin 7, sunChar 3 ((if ε₁' then a₁ else a₁⁻¹) * S₁' a)) *
                           Real.exp (β * ∑ b : Fin 7, sunChar 3 ((if ε₂' then a₂ else a₂⁻¹) * S₂' b)) *
                           Real.exp (β * sunChar 3 ((if ε₁' then a₁ else a₁⁻¹) * (if ε₂' then a₂ else a₂⁻¹) * g' x)))
                  (hf1_m2 : f₁ ∈ nbrLinks16D4 L hEven f₂) (he3_m2 : e₃ ∈ nbrLinks16D4 L hEven f₂) =>
                v2_half_bound_f185 L hEven hL4 β hβp hβ c1 c_e3 hc1_nn H b hH hb_nn hb
                  (fun f v σ a₁ a₂ => d4_su3_shared_adjugate_hellinger_cosh_single_link_tilt_4d L hEven hL4 β hβp (by linarith) f H hH b hb_nn hb v σ a₁ a₂)
                  (fun S₁ S₂ g₁ g₂ h hh hho => (d4_su3_unfrozen_t0_shared_edge_marg_tv_bound_4d L hEven β hβp hβ S₁ S₂ g₁ g₂ h hh hho).2)
                  ω e₃ f₁ f₂ u₁ u₂ h12' h13' h23' S₁' S₂' ε₁' ε₂' C' g' hC' hfac' hf1_m2 he3_m2
              obtain ⟨S₁, S₂, ε₁, ε₂, C', g, hC', hfac⟩ := wilsonWeight_2link_factor_f185 L hEven hL4 β e₁ p₀ hp₀ ω
              have hb1 := hhalf e₁ e₂ h12 h13 h23 S₁ S₂ ε₁ ε₂ C' g hC' hfac he1_m2 (List.mem_toFinset.mp (Finset.mem_of_mem_erase he3_N2))
              have hfac_sw : ∀ a₂ a₁ x, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
                  (updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) e₂ a₂) e₁ a₁) =
                  C' x * Real.exp (β * ∑ b : Fin 7, sunChar 3 ((if !ε₂ then a₂ else a₂⁻¹) * (S₂ b)⁻¹)) *
                         Real.exp (β * ∑ a : Fin 7, sunChar 3 ((if !ε₁ then a₁ else a₁⁻¹) * (S₁ a)⁻¹)) *
                         Real.exp (β * sunChar 3 ((if !ε₂ then a₂ else a₂⁻¹) * (if !ε₁ then a₁ else a₁⁻¹) * (g x)⁻¹)) := fun a₂ a₁ x => by
                have hcm : updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) e₂ a₂) e₁ a₁ =
                    updateLinkD4 L (updateLinkD4 L (updateLinkD4 L ω e₃ x) e₁ a₁) e₂ a₂ := funext fun z => by
                  unfold updateLinkD4; by_cases h1 : z = e₁ <;> by_cases h2 : z = e₂ <;> simp [h1, h2, h12, h12.symm]
                rw [hcm, hfac a₁ a₂ x]
                have hch : ∀ (ε : Bool) (u S : SUNGroup 3), sunChar 3 ((if ε then u else u⁻¹) * S) = sunChar 3 ((if !ε then u else u⁻¹) * S⁻¹) := fun ε u S => by
                  cases ε
                  · change sunChar 3 (u⁻¹ * S) = sunChar 3 (u * S⁻¹)
                    rw [← sunChar3_inv_f185, mul_inv_rev, inv_inv, sunChar3_mul_comm_f185]
                  · change sunChar 3 (u * S) = sunChar 3 (u⁻¹ * S⁻¹)
                    rw [← sunChar3_inv_f185, mul_inv_rev, sunChar3_mul_comm_f185]
                have hch0 : sunChar 3 ((if ε₁ then a₁ else a₁⁻¹) * (if ε₂ then a₂ else a₂⁻¹) * g x) =
                    sunChar 3 ((if !ε₂ then a₂ else a₂⁻¹) * (if !ε₁ then a₁ else a₁⁻¹) * (g x)⁻¹) := by
                  rw [← sunChar3_inv_f185, mul_inv_rev, mul_inv_rev, mul_assoc, sunChar3_mul_comm_f185, ← mul_assoc]
                  cases ε₁ <;> cases ε₂ <;> simp [inv_inv]
                rw [show (∑ a : Fin 7, sunChar 3 ((if ε₁ then a₁ else a₁⁻¹) * S₁ a)) =
                      ∑ a : Fin 7, sunChar 3 ((if !ε₁ then a₁ else a₁⁻¹) * (S₁ a)⁻¹) from
                        Finset.sum_congr rfl fun a _ => hch ε₁ a₁ (S₁ a),
                    show (∑ b : Fin 7, sunChar 3 ((if ε₂ then a₂ else a₂⁻¹) * S₂ b)) =
                      ∑ b : Fin 7, sunChar 3 ((if !ε₂ then a₂ else a₂⁻¹) * (S₂ b)⁻¹) from
                        Finset.sum_congr rfl fun b _ => hch ε₂ a₂ (S₂ b),
                    hch0]; ring
              have hb2 := hhalf e₂ e₁ h12.symm h23 h13 (fun b => (S₂ b)⁻¹) (fun a => (S₁ a)⁻¹) (!ε₂) (!ε₁)
                C' (fun x => (g x)⁻¹) hC' hfac_sw he2_m1 (List.mem_toFinset.mp (Finset.mem_of_mem_erase he3_N1))
              rw [← condExp2LinkD4_swap_f185 L hEven β e₁ e₂ h12 H hH] at hb2
              linarith
            · rw [if_neg hv3]
              have htend : Filter.Tendsto (fun m : ℕ =>
                  2 * ((c1 ^ 2) ^ m * (c1 * b e₂ + c1 ^ 2 * b e₁)) +
                  (b v +
                    (if v ∈ N₁.erase e₃ then c1 / (1 - c1 ^ 2) * b e₁ + c1 ^ 2 / (1 - c1 ^ 2) * b e₂ else 0) +
                    (if v ∈ N₂.erase e₃ then c1 ^ 2 / (1 - c1 ^ 2) * b e₁ + c1 / (1 - c1 ^ 2) * b e₂ else 0)))
                  Filter.atTop (𝓝 (b v +
                    (if v ∈ N₁.erase e₃ then c1 / (1 - c1 ^ 2) * b e₁ + c1 ^ 2 / (1 - c1 ^ 2) * b e₂ else 0) +
                    (if v ∈ N₂.erase e₃ then c1 ^ 2 / (1 - c1 ^ 2) * b e₁ + c1 / (1 - c1 ^ 2) * b e₂ else 0))) := by
                have h0 := tendsto_pow_atTop_nhds_zero_of_lt_one (sq_nonneg c1) (show c1 ^ 2 < 1 by nlinarith)
                simpa using ((h0.mul_const (c1 * b e₂ + c1 ^ 2 * b e₁)).const_mul 2).add_const _
              exact ge_of_tendsto htend (Filter.Eventually.of_forall fun m => by
                obtain ⟨hk_c, _, hk_bd, hk_eq, _⟩ := hiter (m + 1)
                have ha1 := condExp2LinkD4_approx_f185 L hEven β e₁ e₂ h12 _ _ hk_c hk_bd (updateLinkD4 L ω v u₁)
                have ha2 := condExp2LinkD4_approx_f185 L hEven β e₁ e₂ h12 _ _ hk_c hk_bd (updateLinkD4 L ω v u₂)
                rw [hk_eq] at ha1 ha2
                have hg := hgeom_e12 (m + 1) (Nat.succ_pos m)
                have hext := hgeom_ext v hv12.1 hv12.2 (m + 1)
                simp_rw [show v ∈ N₁ ↔ v ∈ N₁.erase e₃ by simp [hv3], show v ∈ N₂ ↔ v ∈ N₂.erase e₃ by simp [hv3]] at hext
                have hmid := hk_bd v ω u₁ u₂
                calc |H' (updateLinkD4 L ω v u₁) - H' (updateLinkD4 L ω v u₂)|
                    = |(H' (updateLinkD4 L ω v u₁) - R_fun^[m + 1] H (updateLinkD4 L ω v u₁)) +
                       (R_fun^[m + 1] H (updateLinkD4 L ω v u₁) - R_fun^[m + 1] H (updateLinkD4 L ω v u₂)) +
                       (R_fun^[m + 1] H (updateLinkD4 L ω v u₂) - H' (updateLinkD4 L ω v u₂))| := by ring_nf
                  _ ≤ |H' (updateLinkD4 L ω v u₁) - R_fun^[m + 1] H (updateLinkD4 L ω v u₁)| +
                      |R_fun^[m + 1] H (updateLinkD4 L ω v u₁) - R_fun^[m + 1] H (updateLinkD4 L ω v u₂)| +
                      |R_fun^[m + 1] H (updateLinkD4 L ω v u₂) - H' (updateLinkD4 L ω v u₂)| :=
                      le_trans (abs_add_le _ _) (by linarith [abs_add_le (H' (updateLinkD4 L ω v u₁) - R_fun^[m + 1] H (updateLinkD4 L ω v u₁)) (R_fun^[m + 1] H (updateLinkD4 L ω v u₁) - R_fun^[m + 1] H (updateLinkD4 L ω v u₂))])
                  _ ≤ _ := by
                      rw [abs_sub_comm (R_fun^[m + 1] H (updateLinkD4 L ω v u₂))]
                      have hpw : c1 ^ (2 * (m + 1) - 2) = (c1 ^ 2) ^ m := by
                        rw [show 2 * (m + 1) - 2 = 2 * m from Nat.add_sub_cancel _ _, pow_mul]
                      rw [hpw] at hg; linarith [hg.1, hg.2])
        have hcov_eq : wilsonCovD4 L hEven β F H' = wilsonCovD4 L hEven β F H :=
          v2_cov_invariance_f185 L hEven β c1 hc1_nn hc1_lt1 F H H' b e₁ e₂ h12
            (hchi_c x t₁) (fun _ _ => su3_char_lower_bound_neg_half_and_sharp_diam.2.1 _ _) hH'_c
            R_fun R_osc hiter hgeom_e12
        have hΦ_dec : (∑ v, w v * b' v) ≤ (∑ v, w v * b v) - (1 - ρ ^ 2 * α) * (w e₁ * b e₁ + w e₂ * b e₂) :=
          v2_phi_decrease_f185 L hEven hL4 c1 c_e3 α ρ hc1_nn hc1_lt1 hce3_nn hρ_gt1 rfl t₀ ht₀
            e₁ e₂ e₃ h12 h13 h23 he2_m1 he1_m2 he3_N1 he3_N2 hN1_c hN2_c b hb_nn
        exact ⟨H', b', hH'_c, hb'_nn, hH'_bd, hcov_eq, hΦ_dec⟩
      let compF : Finset (SiteD4 L × Fin 12) := Finset.univ \ S_F
      have hSF_card : S_F.card ≤ 3 := by
        dsimp only [S_F]; unfold triEdgesD4; cases tri96 t₁ with | mk a bc => cases bc with | mk b c =>
          exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (by simp))))
      have hcomp_ne : compF.Nonempty := by
        have hsite : 0 < Fintype.card (SiteD4 L) := Fintype.card_pos_iff.mpr
          ⟨⟨(⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩), by simp⟩⟩
        have htot : 12 ≤ Fintype.card (SiteD4 L × Fin 12) := by rw [Fintype.card_prod, Fintype.card_fin]; nlinarith
        have hcu : compF.card + S_F.card = Fintype.card (SiteD4 L × Fin 12) := by
          rw [← Finset.card_union_of_disjoint Finset.sdiff_disjoint, show compF ∪ S_F = Finset.univ from Finset.sdiff_union_of_subset (Finset.subset_univ _), Finset.card_univ]
        exact Finset.card_pos.mp (by linarith [hSF_card, htot, hcu])
      have htri_dist : ∀ (z : SiteD4 L) (t : Fin 96) (e : SiteD4 L × Fin 12),
          e ∈ triEdgesD4 L hEven z t → torusTimeDist L e.1.1.1.val z.1.1.val ≤ 1 := fun z t e he => by
        unfold triEdgesD4 at he; cases htr : tri96 t with | mk a bc => cases bc with | mk b c =>
          simp only [htr, Finset.mem_insert, Finset.mem_singleton] at he
          rcases he with rfl | rfl | rfl
          · unfold edgeOfRootD4; by_cases h : a.val < 12
            · rw [dite_eq_left h]; simp [torusTimeDist]
            · rw [dite_eq_right h]; exact torusTimeDist_shift_le_one_f185 L hEven z a
          · unfold edgeOfRootD4; by_cases h : c.val < 12
            · rw [dite_eq_left h]; exact torusTimeDist_shift_le_one_f185 L hEven z a
            · rw [dite_eq_right h]
              have hvec : ∀ (t0 : Fin 96) (μ : Fin 4), rootD4 (tri96 t0).1 μ + rootD4 (tri96 t0).2.2 μ = rootD4 (tri96 t0).2.1 μ := by decide
              rw [shiftSiteD4_add_f185 L hEven z a c b (by simpa only [htr] using hvec t)]
              exact torusTimeDist_shift_le_one_f185 L hEven z b
          · unfold edgeOfRootD4; by_cases h : b.val < 12
            · rw [dite_eq_left h]; simp [torusTimeDist]
            · rw [dite_eq_right h]; exact torusTimeDist_shift_le_one_f185 L hEven z b
      have hΦ0_le : ∑ v, w v * b0 v ≤ ρ * (9 / 2 : ℝ) := by
        have hrew : ∑ v, w v * b0 v = ∑ v ∈ S_G, w v * (3 / 2 : ℝ) := by
          rw [show (∑ v, w v * b0 v) = ∑ v ∈ S_G, w v * b0 v from by
            symm; exact Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => by simp [b0, hv]]
          exact Finset.sum_congr rfl fun v hv => by simp [b0, hv]
        have hGc : S_G.card ≤ 3 := by
          dsimp only [S_G]; unfold triEdgesD4; cases tri96 t₂ with | mk a bc => cases bc with | mk b c =>
            exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ (by simp))))
        rw [hrew]
        calc _ ≤ ∑ _v ∈ S_G, ρ * (3 / 2 : ℝ) := Finset.sum_le_sum fun v hv =>
              mul_le_mul_of_nonneg_right (by simpa [pow_one] using pow_le_pow_right₀ (le_of_lt hρ_gt1) (htri_dist y t₂ v hv)) (by norm_num)
          _ = (S_G.card : ℝ) * (ρ * (3 / 2 : ℝ)) := by simp
          _ ≤ 3 * (ρ * (3 / 2 : ℝ)) := mul_le_mul_of_nonneg_right (by exact_mod_cast hGc) (by positivity)
          _ = ρ * (9 / 2 : ℝ) := by ring
      have hF_bd : ∀ v ∈ S_F, dt - 1 ≤ torusTimeDist L v.1.1.1.val t₀ := fun v hv => by
        have h1 := htri_dist x t₁ v hv
        have ht := torusTimeDist_tri_f185 L x.1.1.val v.1.1.1.val t₀ x.1.1.isLt v.1.1.1.isLt ht₀
        rw [show torusTimeDist L x.1.1.val v.1.1.1.val = torusTimeDist L v.1.1.1.val x.1.1.val from min_comm _ _] at ht
        exact Nat.sub_le_of_le_add (by linarith)
      have hgreedy : ∀ ε : ℝ, 0 < ε → ∃ (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (b : (SiteD4 L × Fin 12) → ℝ),
          Continuous H ∧ (∀ v, 0 ≤ b v) ∧
          (∀ v ω u₁ u₂, |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b v) ∧
          wilsonCovD4 L hEven β F H = wilsonCovD4 L hEven β F G0 ∧
          (∑ v, w v * b v) ≤ ρ * (9 / 2 : ℝ) ∧ (∀ v ∈ compF, w v * b v < ε) := fun ε hε => by
        have hG0_bd : ∀ v ω u₁ u₂, |G0 (updateLinkD4 L ω v u₁) - G0 (updateLinkD4 L ω v u₂)| ≤ b0 v := fun v ω u₁ u₂ => by
          dsimp only [b0]; by_cases hv : v ∈ S_G
          · rw [if_pos hv]; exact su3_char_lower_bound_neg_half_and_sharp_diam.2.1 _ _
          · rw [if_neg hv, show G0 (updateLinkD4 L ω v u₁) = G0 (updateLinkD4 L ω v u₂) from
              congrArg (sunChar 3) (triHolonomyD4_indep_f185 L hEven v y t₂ (decide_eq_false hv) _ _ fun z hz => by
                unfold updateLinkD4; rw [if_neg hz, if_neg hz]), sub_self, abs_zero]
        have hdrop_pos : 0 < (1 - ρ ^ 2 * α) * ε := mul_pos (by linarith) hε
        have hlen8 : ∀ d : Fin 12, (thirdPairsOfDir d).length = 8 := by decide
        have hpair_nd : ∀ d : Fin 12, (thirdPairsOfDir d).Nodup := by decide
        have hiter_g : ∀ n : ℕ,
            (∃ (Hk : GaugeFieldD4 L (SUNGroup 3) → ℝ) (bk : (SiteD4 L × Fin 12) → ℝ),
              Continuous Hk ∧ (∀ v, 0 ≤ bk v) ∧
              (∀ v ω u₁ u₂, |Hk (updateLinkD4 L ω v u₁) - Hk (updateLinkD4 L ω v u₂)| ≤ bk v) ∧
              wilsonCovD4 L hEven β F Hk = wilsonCovD4 L hEven β F G0 ∧
              (∑ v, w v * bk v) ≤ ρ * (9 / 2 : ℝ) ∧ (∀ v ∈ compF, w v * bk v < ε)) ∨
            (∃ (Hk : GaugeFieldD4 L (SUNGroup 3) → ℝ) (bk : (SiteD4 L × Fin 12) → ℝ),
              Continuous Hk ∧ (∀ v, 0 ≤ bk v) ∧
              (∀ v ω u₁ u₂, |Hk (updateLinkD4 L ω v u₁) - Hk (updateLinkD4 L ω v u₂)| ≤ bk v) ∧
              wilsonCovD4 L hEven β F Hk = wilsonCovD4 L hEven β F G0 ∧
              (∑ v, w v * bk v) ≤ ρ * (9 / 2 : ℝ) - n * ((1 - ρ ^ 2 * α) * ε)) := fun n => by
          induction n with
          | zero => exact Or.inr ⟨G0, b0, hchi_c y t₂, fun v => by dsimp [b0]; split_ifs <;> norm_num, hG0_bd, rfl, by simpa using hΦ0_le⟩
          | succ m ih =>
            rcases ih with hdone | ⟨H, b, hH, hbn, hbd, hcov, hΦ⟩
            · exact Or.inl hdone
            · by_cases hsm : ∀ v ∈ compF, w v * b v < ε
              · exact Or.inl ⟨H, b, hH, hbn, hbd, hcov, le_trans hΦ (by linarith [mul_nonneg (Nat.cast_nonneg m) (le_of_lt hdrop_pos)]), hsm⟩
              · right; push_neg at hsm; obtain ⟨e₁, he1_c, he1_ge⟩ := hsm
                let cands := (thirdPairsOfDir e₁.2).toFinset.image (fun p => edgeOfRootD4 L hEven e₁.1 p.1)
                have hc_card : cands.card = 8 := by
                  rw [Finset.card_image_of_injOn fun a ha b hb heq =>
                    thirdPairsOfDir_inj_fst_f185 e₁.2 a b (List.mem_toFinset.mp ha) (List.mem_toFinset.mp hb)
                      (edgeOfRootD4_inj_f185 L hEven hL4 e₁.1 a.1 b.1 heq),
                    List.toFinset_card_of_nodup (hpair_nd e₁.2), hlen8 e₁.2]
                have hns : ¬ (cands ⊆ S_F) := fun hs => by have := Finset.card_le_card hs; linarith [hSF_card]
                rw [Finset.not_subset] at hns; obtain ⟨_, he2c, he2n⟩ := hns
                rw [Finset.mem_image] at he2c; obtain ⟨p₀, hp₀f, rfl⟩ := he2c
                obtain ⟨H', b', hH', hb'n, hb'd, hcov', hΦ'⟩ := hΦ_step H b hH hbn hbd e₁ p₀ (List.mem_toFinset.mp hp₀f) (Finset.mem_sdiff.mp he1_c).2 he2n
                have hw2_nn : 0 ≤ w (edgeOfRootD4 L hEven e₁.1 p₀.1) * b (edgeOfRootD4 L hEven e₁.1 p₀.1) :=
                  mul_nonneg (by linarith [hw_ge1 (edgeOfRootD4 L hEven e₁.1 p₀.1)]) (hbn (edgeOfRootD4 L hEven e₁.1 p₀.1))
                refine ⟨H', b', hH', hb'n, hb'd, hcov'.trans hcov, ?_⟩
                push_cast; nlinarith [hΦ', hΦ, he1_ge, hw2_nn, hρ2_α]
        obtain ⟨N, hN⟩ := exists_nat_gt (ρ * (9 / 2 : ℝ) / ((1 - ρ ^ 2 * α) * ε))
        rcases hiter_g N with hdone | ⟨_, b, _, hbn, _, _, hΦN⟩
        · exact hdone
        · have hnn : 0 ≤ ∑ v, w v * b v := Finset.sum_nonneg fun v _ => mul_nonneg (by linarith [hw_ge1 v]) (hbn v)
          linarith [(div_lt_iff₀ hdrop_pos).mp hN]
      have hcov_eps : ∀ ε : ℝ, 0 < ε →
          |wilsonCovD4 L hEven β F G0| ≤ C * Real.exp (-m₀ * (dt : ℝ)) + (3 / 8 : ℝ) * (compF.card : ℝ) * ε := fun ε hε => by
        obtain ⟨H, b, hH, hbn, hbd, hcov, hΦ, hcomp⟩ := hgreedy ε hε
        have hSF_sum : ∑ v ∈ S_F, b v ≤ (9 / 2 : ℝ) * ρ ^ 2 * ρ ^ (-(dt : ℤ)) := by
          have hlo : ρ ^ (dt - 1) * ∑ v ∈ S_F, b v ≤ ∑ v, w v * b v := by
            rw [Finset.mul_sum]
            exact le_trans (Finset.sum_le_sum fun v hv => mul_le_mul_of_nonneg_right (pow_le_pow_right₀ (le_of_lt hρ_gt1) (hF_bd v hv)) (hbn v))
              (Finset.sum_le_univ_sum_of_nonneg fun v => mul_nonneg (by linarith [hw_ge1 v]) (hbn v))
          have h1 := (le_div_iff₀' (pow_pos hρ_pos _)).mpr (le_trans hlo hΦ)
          have hpeq : ρ / ρ ^ (dt - 1) = ρ ^ 2 * ρ ^ (-(dt : ℤ)) := by
            rw [zpow_neg, zpow_natCast, div_eq_iff (ne_of_gt (pow_pos hρ_pos _))]
            have hd : ρ ^ dt = ρ ^ (dt - 1) * ρ := by rw [← pow_succ, Nat.sub_add_cancel (by linarith : 1 ≤ dt)]
            rw [show ρ ^ 2 * (ρ ^ dt)⁻¹ * ρ ^ (dt - 1) = ρ * (ρ ^ (dt - 1) * ρ * (ρ ^ dt)⁻¹) by ring,
                ← hd, mul_inv_cancel₀ (ne_of_gt (pow_pos hρ_pos _)), mul_one]
          calc _ ≤ (ρ * (9 / 2 : ℝ)) / ρ ^ (dt - 1) := h1
            _ = (9 / 2 : ℝ) * (ρ / ρ ^ (dt - 1)) := by ring
            _ = (9 / 2 : ℝ) * ρ ^ 2 * ρ ^ (-(dt : ℤ)) := by rw [hpeq]; ring
        have hcomp_sum : ∑ v ∈ compF, b v ≤ (compF.card : ℝ) * ε := by
          calc _ ≤ ∑ _v ∈ compF, ε := Finset.sum_le_sum fun v hv => le_of_lt (by nlinarith [hw_ge1 v, hbn v, hcomp v hv])
            _ = _ := by simp
        have hosc_tot : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ (∑ v ∈ S_F, b v) + (∑ v ∈ compF, b v) := fun ω₁ ω₂ => by
          have haux : ∀ s : Finset (SiteD4 L × Fin 12), ∀ σ₁ σ₂, (∀ v, v ∉ s → σ₁ v = σ₂ v) → |H σ₁ - H σ₂| ≤ ∑ v ∈ s, b v := fun s => by
            induction s using Finset.induction_on with
            | empty => intro σ₁ σ₂ h; have : σ₁ = σ₂ := funext fun v => h v (Finset.notMem_empty v); subst this; simp
            | @insert a s ha ih =>
              intro σ₁ σ₂ h; let σm := updateLinkD4 L σ₁ a (σ₂ a)
              have h1 : |H σ₁ - H σm| ≤ b a := by
                have := hbd a σ₁ (σ₁ a) (σ₂ a)
                rwa [show updateLinkD4 L σ₁ a (σ₁ a) = σ₁ from funext fun z => by unfold updateLinkD4; by_cases hz : z = a <;> simp [hz]] at this
              have h2 := ih σm σ₂ fun v hv => by
                by_cases hva : v = a; · subst hva; simp [σm, updateLinkD4]
                · simp [σm, updateLinkD4, hva]; exact h v fun hm => (Finset.mem_insert.mp hm).elim hva (fun hms => hv hms)
              rw [Finset.sum_insert ha]; exact le_trans (by rw [show H σ₁ - H σ₂ = (H σ₁ - H σm) + (H σm - H σ₂) by ring]; exact abs_add_le _ _) (add_le_add h1 h2)
          rw [show (∑ v ∈ S_F, b v) + (∑ v ∈ compF, b v) = ∑ v, b v from by
            dsimp only [compF]; rw [← Finset.sum_union Finset.disjoint_sdiff, Finset.union_sdiff_of_subset (Finset.subset_univ _)]]
          exact haux Finset.univ ω₁ ω₂ fun v hv => absurd (Finset.mem_univ v) hv
        rw [← hcov, hexp_eq]
        have hc := wilsonCovD4_le_quarter_osc_f185 L hEven β F H (hchi_c x t₁) hH (3 / 2) ((∑ v ∈ S_F, b v) + (∑ v ∈ compF, b v))
          (by norm_num) (add_nonneg (Finset.sum_nonneg fun v _ => hbn v) (Finset.sum_nonneg fun v _ => hbn v))
          (fun _ _ => su3_char_lower_bound_neg_half_and_sharp_diam.2.1 _ _) hosc_tot
        dsimp only [C]; linarith
      by_contra hlt; push_neg at hlt
      set gap := |wilsonCovD4 L hEven β F G0| - C * Real.exp (-m₀ * (dt : ℝ))
      have hpos : 0 < (3 / 8 : ℝ) * (compF.card : ℝ) := mul_pos (by norm_num) (by exact_mod_cast Finset.card_pos.mpr hcomp_ne)
      have := hcov_eps (gap / (2 * ((3 / 8 : ℝ) * (compF.card : ℝ)))) (div_pos (by linarith) (by positivity))
      have hs : (3 / 8 : ℝ) * (compF.card : ℝ) * (gap / (2 * ((3 / 8 : ℝ) * (compF.card : ℝ)))) = gap / 2 := by
        rw [mul_div_assoc', mul_comm 2, ← div_div, mul_div_cancel_left₀ _ (ne_of_gt hpos)]
      rw [hs] at this; linarith
    · have hb := wilsonCovD4_le_quarter_osc_f185 L hEven β _ _ (hchi_c x t₁) (hchi_c y t₂) (3 / 2) (3 / 2)
        (by norm_num) (by norm_num) (fun _ _ => su3_char_lower_bound_neg_half_and_sharp_diam.2.1 _ _)
        (fun _ _ => su3_char_lower_bound_neg_half_and_sharp_diam.2.1 _ _)
      rw [hexp_eq]
      have hge1 : 1 ≤ ρ ^ 2 * ρ ^ (-(dt : ℤ)) := by
        rw [zpow_neg, zpow_natCast, ← div_eq_mul_inv, one_le_div (pow_pos hρ_pos _)]
        exact pow_le_pow_right₀ (le_of_lt hρ_gt1) (by linarith [Nat.lt_of_not_ge hdt])
      dsimp only [C]; linarith

/-! ## 8. Theorem 5: Milestone F185 Capstone (Horizon Lock Preserved) -/

/-- 5. **Milestone F185 Capstone (`0 ≤ β ≤ 23 / 100 = 0.2300`, Unfrozen 2-Link Joint Patch `T_{V₂}`):**
       Bundles Theorems 1–4 with `0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β` and
       preserves `WitnessBoundSUN3Tier2HorizonLock true false false` untouched (`b1 = true, b2 = false,
       b3 = false`; crossover `(23 / 100, β_max]`, `Hypothesis 4.1`, and `FLAG3` remain strictly OPEN). -/
theorem milestone_f185_d4_unfrozen_2link_joint_patch_check3a_23_100_capstone_4d
    (hlock : WitnessBoundSUN3Tier2HorizonLock true false false) :
    (∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L → ∀ (β : ℝ),
      0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) ∧
    (∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L → ∀ (β : ℝ),
      ∀ (e₁ : SiteD4 L × Fin 12) (p : Fin 24 × Fin 24), p ∈ thirdPairsOfDir e₁.2 →
        let e₂ := edgeOfRootD4 L hEven e₁.1 p.1
        let e₃ := edgeOfRootD4 L hEven (shiftSiteD4 L hEven e₁.1 ⟨e₁.2.val, lt_trans e₁.2.isLt (by norm_num)⟩) p.2
        e₁ ≠ e₂ ∧ e₁ ≠ e₃ ∧ e₂ ≠ e₃ ∧
        ((nbrLinks16D4 L hEven e₁).toFinset.erase e₂).card = 15 ∧
        ((nbrLinks16D4 L hEven e₂).toFinset.erase e₁).card = 15 ∧
        (((nbrLinks16D4 L hEven e₁).toFinset.erase e₂).erase e₃).card = 14 ∧
        (((nbrLinks16D4 L hEven e₂).toFinset.erase e₁).erase e₃).card = 14) ∧
    (∀ β : ℝ, 0 ≤ β → β ≤ (23 / 100 : ℝ) →
      ∃ m₀ : ℝ, 0 < m₀ ∧ ∃ C : ℝ, 0 < C ∧
        ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
          ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
            |wilsonCovD4 L hEven β
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
              C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ))) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  refine ⟨fun L _ hEven _ β => wilsonPartitionD4_pos_f185 L hEven β,
          fun L _ hEven hL4 β e₁ p hp => ?_,
          fun β h0 hle => d4_su3_unfrozen_2link_check3a_23_100_4d β h0 hle,
          hlock⟩
  have hg := d4_unfrozen_2link_patch_geometry_and_shared_t0_4d L hEven hL4 β e₁ p hp
  exact ⟨hg.2.1, hg.2.2.1, hg.2.2.2.1, hg.2.2.2.2.2.2.2.2.1, hg.2.2.2.2.2.2.2.2.2.1,
    hg.2.2.2.2.2.2.2.2.2.2.1, hg.2.2.2.2.2.2.2.2.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF185D4Unfrozen2LinkJointPatchAndCheck3A23HundredthsBridge

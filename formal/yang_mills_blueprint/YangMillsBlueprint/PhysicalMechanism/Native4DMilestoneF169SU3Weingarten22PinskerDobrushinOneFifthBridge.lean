import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FunProp
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF165D4TwoStepTimeShiftLogConvexityAndSpectralDecayBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF167SU3SharpDobrushinAndNeumannResolventBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF168SU3PinskerSchurDobrushinOneSeventhBridge

/-!
# Milestone F169: Exact `SU(3)` Weingarten `(2,2)` & `φ₂`-Taylor Pinsker Dobrushin Window (`0 ≤ β < 1 / 5`)

Author: Qamar Munawer (ai is being used as a tool.)
Epistemic Tier:
  - Tier 1A (strictly proved in Lean 4 below; 0 sorry, 0 custom axioms):
    1. Exact `SU(3)` Haar degree-`(2,2)` Weingarten orthogonality proved purely from
       diagonal phase (`ω₁ = e^{iπ/3}`), signed permutations (`P₀₁, P₁₂`), a `45°` `SO(2)`
       rotation `R ∈ SU(3)`, and unitarity `u uᴴ = I₃`:
         `∫ u_{i1 j1} u_{i2 j2} star(u_{k1 l1}) star(u_{k2 l2}) dμ =`
         `  (1/8)(δ_{i1 k1}δ_{i2 k2}δ_{j1 l1}δ_{j2 l2} + δ_{i1 k2}δ_{i2 k1}δ_{j1 l2}δ_{j2 l1})`
         `- (1/24)(δ_{i1 k1}δ_{i2 k2}δ_{j1 l2}δ_{j2 l1} + δ_{i1 k2}δ_{i2 k1}δ_{j1 l1}δ_{j2 l2})`.
    2. Exact fourth-moment character & difference bounds (zero Weyl quadrature):
         - `∫ (Re tr(u A))⁴ dμ = (3/8)((1/4)(tr(A Aᴴ))² - (1/12) tr((A Aᴴ)²))`
         - `∫ (sunChar 3 (u V))⁴ dμ = 1 / 108` for all `V ∈ SU(3)`
         - `∫ (sunChar 3 (u W₁) - sunChar 3 (u W₂))⁴ dμ ≤ 1 / 12` for all `W₁, W₂ ∈ SU(3)`.
    3. Sharp `φ₂(M) = (exp M - 1 - M) / M²` Pinsker tilt inequality:
         - `exp x - 1 - x ≤ φ₂(M) · x²` for all `x ≤ M` (`M > 0`)
         - `d_TV(ν, ν_f) ≤ √((1/2) · φ₂(M) · ∫ f² dν)` for `|f| ≤ M` (`M > 0`).
    4. Eliminating `F168`'s `exp(8 β)` numerator bloat via `e^{s_act} ≤ 1 + s_act + φ₂(8β) s_act²`
       and Cauchy–Schwarz with `E[f⁴] ≤ 1/12`, `E[s_act²] ≤ 32/9`, `E[s_act⁴] ≤ 1024/27`:
         `∫ f² dν ≤ (1/6) β² + √(8/27) β³ + φ₂(8β) · (16/9) β⁴`.
    5. Unconditional `Check 3A` uniform-in-`L` exponential clustering on **`0 ≤ β < 1 / 5`**
       (`+40.00%` over `F168`'s `1/7`, **`+140.00%` over `F167`'s `1/12`**,
       **`+220.00%` over `F164`'s `1/16`**), verified via exact rational `28016 / 28125 < 1`.
  - Epistemic Lock (Tier 2):
    `WitnessBoundSUN3Tier2HorizonLock true false false` stays 100% untouched; Wall 1 (`[1/5, β_max]`),
    Wall 2 (`rem(V)` RG), Wall 3 (`m_phys > 0`), Hypothesis 4.1, and all 4 Clay Millennium Problems
    remain strictly OPEN.
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 1200000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF169SU3Weingarten22PinskerDobrushinOneFifthBridge

open scoped BigOperators ENNReal Matrix ComplexConjugate
open MeasureTheory Measure Topology TopologicalSpace Set Filter
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF165D4TwoStepTimeShiftLogConvexityAndSpectralDecayBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF167SU3SharpDobrushinAndNeumannResolventBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF168SU3PinskerSchurDobrushinOneSeventhBridge

/-! ## Block 1: Sharp `φ₂(M)` Quadratic Exp Bound & Improved Pinsker Tilt Inequality -/

private theorem scalar_pinsker_csiszar_f169 (t : ℝ) (ht : 0 < t) :
    3 * (t - 1) ^ 2 ≤ (2 * t + 4) * (t * Real.log t - t + 1) := by
  let g : ℝ → ℝ := fun x => (2 * x + 4) * (x * Real.log x - x + 1) - 3 * (x - 1) ^ 2
  let g1 : ℝ → ℝ := fun x => (4 * x + 4) * Real.log x - 8 * (x - 1)
  have hg_deriv : ∀ x : ℝ, 0 < x → HasDerivAt g (g1 x) x := by
    intro x hx
    have hne : x ≠ 0 := ne_of_gt hx
    have hlog : HasDerivAt Real.log x⁻¹ x := Real.hasDerivAt_log hne
    have h1 : HasDerivAt (fun y : ℝ => 2 * y + 4) 2 x :=
      (((hasDerivAt_id x).const_mul (2 : ℝ)).add_const (4 : ℝ)).congr_deriv (by ring)
    have h2 : HasDerivAt (fun y : ℝ => y * Real.log y - y + 1) (Real.log x) x :=
      ((((hasDerivAt_id x).mul hlog).sub (hasDerivAt_id x)).add_const (1 : ℝ)).congr_deriv
        (by dsimp [id]; rw [one_mul, mul_inv_cancel₀ hne]; ring)
    have h3 : HasDerivAt (fun y : ℝ => 3 * (y - 1) ^ 2) (6 * (x - 1)) x :=
      ((((hasDerivAt_id x).sub_const (1 : ℝ)).pow 2).const_mul (3 : ℝ)).congr_deriv (by dsimp [id]; ring)
    exact ((h1.mul h2).sub h3).congr_deriv (by dsimp only [g1]; ring)
  have hg1_deriv : ∀ x : ℝ, 0 < x → HasDerivAt g1 (4 * (Real.log x + x⁻¹ - 1)) x := by
    intro x hx
    have hne : x ≠ 0 := ne_of_gt hx
    have hlog : HasDerivAt Real.log x⁻¹ x := Real.hasDerivAt_log hne
    have h1 : HasDerivAt (fun y : ℝ => 4 * y + 4) 4 x :=
      (((hasDerivAt_id x).const_mul (4 : ℝ)).add_const (4 : ℝ)).congr_deriv (by ring)
    have h2 : HasDerivAt (fun y : ℝ => 8 * (y - 1)) 8 x :=
      (((hasDerivAt_id x).sub_const (1 : ℝ)).const_mul (8 : ℝ)).congr_deriv (by ring)
    exact ((h1.mul hlog).sub h2).congr_deriv (by
      calc 4 * Real.log x + (4 * x + 4) * x⁻¹ - 8
          = 4 * Real.log x + (4 * (x * x⁻¹) + 4 * x⁻¹) - 8 := by ring
        _ = 4 * (Real.log x + x⁻¹ - 1) := by rw [mul_inv_cancel₀ hne]; ring)
  have hg1_d_nn : ∀ x : ℝ, 0 < x → 0 ≤ 4 * (Real.log x + x⁻¹ - 1) := by
    intro x hx
    have hinv_le : Real.log x⁻¹ ≤ x⁻¹ - 1 := Real.log_le_sub_one_of_pos (inv_pos.mpr hx)
    rw [Real.log_inv] at hinv_le; linarith
  have hg1_mono : MonotoneOn g1 (Set.Ioi 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ioi 0)
      (fun x hx => (hg1_deriv x hx).continuousAt.continuousWithinAt)
      (fun x hx => (hg1_deriv x (by simpa [interior_Ioi] using hx)).differentiableAt.differentiableWithinAt)
      (fun x hx => by
        have hxp : 0 < x := by simpa [interior_Ioi] using hx
        rw [(hg1_deriv x hxp).deriv]; exact hg1_d_nn x hxp)
  have hg1_zero : g1 1 = 0 := by dsimp [g1]; simp
  have hg_zero : g 1 = 0 := by dsimp [g]; simp
  have hg_nn : 0 ≤ g t := by
    by_cases h1 : 1 ≤ t
    · have hmono : MonotoneOn g (Set.Ici 1) :=
        monotoneOn_of_deriv_nonneg (convex_Ici 1)
          (fun x hx => (hg_deriv x (lt_of_lt_of_le zero_lt_one hx)).continuousAt.continuousWithinAt)
          (fun x hx => (hg_deriv x (lt_of_lt_of_le zero_lt_one (le_of_lt (by simpa [interior_Ici] using hx)))).differentiableAt.differentiableWithinAt)
          (fun x hx => by
            have hgt : 1 < x := by simpa [interior_Ici] using hx
            have hxp : 0 < x := lt_trans zero_lt_one hgt
            rw [(hg_deriv x hxp).deriv, ← hg1_zero]
            exact hg1_mono (show (0 : ℝ) < 1 by norm_num) hxp (le_of_lt hgt))
      rw [← hg_zero]; exact hmono (show (1 : ℝ) ∈ Set.Ici 1 by simp) h1 h1
    · have ht1 : t ≤ 1 := le_of_not_ge h1
      have hanti : AntitoneOn g (Set.Ioc 0 1) :=
        antitoneOn_of_deriv_nonpos (convex_Ioc 0 1)
          (fun x hx => (hg_deriv x hx.1).continuousAt.continuousWithinAt)
          (fun x hx => (hg_deriv x (interior_subset hx).1).differentiableAt.differentiableWithinAt)
          (fun x hx => by
            have hx' : 0 < x ∧ x < 1 := by simpa [interior_Ioc] using hx
            rw [(hg_deriv x hx'.1).deriv, ← hg1_zero]
            exact hg1_mono hx'.1 (show (0 : ℝ) < 1 by norm_num) (le_of_lt hx'.2))
      rw [← hg_zero]; exact hanti ⟨ht, ht1⟩ ⟨zero_lt_one, le_refl 1⟩ ht1
  dsimp only [g] at hg_nn; linarith

/-- Elementary monotonicity of `φ₂(x) = (e^x - 1 - x) / x²`: for any `M > 0` and any `x ≤ M`,
    `exp x - 1 - x ≤ ((exp M - 1 - M) / M²) * x²`. -/
private theorem exp_sub_one_sub_le_phi2_sq_f169 (x M : ℝ) (hM : 0 < M) (hx : x ≤ M) :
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

/-- Sharp `φ₂(M)` tilted-measure Pinsker TV bound: `d_TV(ν, ν_f) ≤ √((1/2) φ₂(M) ∫ f² dν)`. -/
private theorem measure_pinsker_tilt_tv_phi2_f169 {α : Type*}
    [TopologicalSpace α] [CompactSpace α] [MeasurableSpace α] [BorelSpace α]
    (ν : Measure α) [IsProbabilityMeasure ν]
    (f : α → ℝ) (hf_c : Continuous f) (M : ℝ) (hM : 0 < M) (hfM : ∀ u, |f u| ≤ M) :
    let c := ∫ u, Real.exp (f u) ∂ν
    ∫ u, max (Real.exp (f u) / c - 1) 0 ∂ν ≤
      Real.sqrt ((1 / 2 : ℝ) * ((Real.exp M - 1 - M) / M ^ 2) * ∫ u, f u ^ 2 ∂ν) := by
  intro c
  have hInt : ∀ φ : α → ℝ, Continuous φ → Integrable φ ν := fun _ hφ =>
    hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have he_c : Continuous (fun u => Real.exp (f u)) := Real.continuous_exp.comp hf_c
  have he_int : Integrable (fun u => Real.exp (f u)) ν := hInt _ he_c
  have hf_int : Integrable f ν := hInt f hf_c
  have hc_pos : 0 < c := by
    have hlo : Real.exp (-M) ≤ c := by
      calc Real.exp (-M) = ∫ _u : α, Real.exp (-M) ∂ν := by simp
        _ ≤ ∫ u : α, Real.exp (f u) ∂ν :=
            integral_mono (integrable_const _) he_int fun u => Real.exp_le_exp.mpr (abs_le.mp (hfM u)).1
    exact lt_of_lt_of_le (Real.exp_pos _) hlo
  let ρ : α → ℝ := fun u => c / Real.exp (f u)
  let qd : α → ℝ := fun u => Real.exp (f u) / c
  have hρ_pos : ∀ u, 0 < ρ u := fun u => div_pos hc_pos (Real.exp_pos _)
  have hqd_pos : ∀ u, 0 < qd u := fun u => div_pos (Real.exp_pos _) hc_pos
  have hρ_c : Continuous ρ := continuous_const.div he_c (fun u => ne_of_gt (Real.exp_pos _))
  have hqd_c : Continuous qd := he_c.div_const c
  have hqd_mean : ∫ u, qd u ∂ν = 1 := by
    dsimp only [qd]; rw [integral_div, div_self (ne_of_gt hc_pos)]
  have hsum_zero : ∫ u, (qd u - 1) ∂ν = 0 := by
    rw [integral_sub (hInt qd hqd_c) (integrable_const 1), hqd_mean]; simp
  have htv_eq : ∫ u, max (qd u - 1) 0 ∂ν = (1 / 2 : ℝ) * ∫ u, |qd u - 1| ∂ν := by
    have hpt : ∀ u, max (qd u - 1) 0 = (1 / 2 : ℝ) * (|qd u - 1| + (qd u - 1)) := by
      intro u; by_cases h : 0 ≤ qd u - 1
      · rw [max_eq_left h, abs_of_nonneg h]; ring
      · have hlt : qd u - 1 < 0 := lt_of_not_ge h
        rw [max_eq_right (le_of_lt hlt), abs_of_neg hlt]; ring
    rw [integral_congr_ae (Filter.Eventually.of_forall hpt), integral_const_mul,
        integral_add (f := fun u => |qd u - 1|) (g := fun u => qd u - 1)
          (hInt _ ((hqd_c.sub continuous_const).abs)) (hInt _ (hqd_c.sub continuous_const)),
        hsum_zero, add_zero]
  have hprod : ∀ u, ρ u * qd u = 1 := fun u => by
    dsimp only [ρ, qd]
    rw [div_mul_div_comm, mul_comm (Real.exp (f u)) c,
        div_self (mul_ne_zero (ne_of_gt hc_pos) (ne_of_gt (Real.exp_pos _)))]
  have habs_swap : ∀ u, |qd u - 1| = |ρ u - 1| * qd u := fun u => by
    have h1 : (ρ u - 1) * qd u = 1 - qd u := by rw [sub_mul, one_mul, hprod u]
    calc |qd u - 1| = |1 - qd u| := abs_sub_comm _ _
      _ = |(ρ u - 1) * qd u| := by rw [h1]
      _ = |ρ u - 1| * qd u := by rw [abs_mul, abs_of_pos (hqd_pos u)]
  let denom : α → ℝ := fun u => 2 * ρ u + 4
  have hden_pos : ∀ u, 0 < denom u := fun u => by dsimp [denom]; linarith [hρ_pos u]
  have hden_c : Continuous denom := (continuous_const.mul hρ_c).add continuous_const
  let kl : α → ℝ := fun u => ρ u * Real.log (ρ u) - ρ u + 1
  have hkl_c : Continuous kl :=
    ((hρ_c.mul (hρ_c.log (fun u => ne_of_gt (hρ_pos u)))).sub hρ_c).add continuous_const
  let t1f : α → ℝ := fun u => (ρ u - 1) ^ 2 / denom u * qd u
  let tcf : α → ℝ := fun u => |ρ u - 1| * qd u
  let t2f : α → ℝ := fun u => denom u * qd u
  have ht1_c : Continuous t1f :=
    (((hρ_c.sub continuous_const).pow 2).div hden_c (fun u => ne_of_gt (hden_pos u))).mul hqd_c
  have htc_c : Continuous tcf := ((hρ_c.sub continuous_const).abs).mul hqd_c
  have ht2_c : Continuous t2f := hden_c.mul hqd_c
  have hI2_eq : ∫ u, t2f u ∂ν = 6 := by
    have hpt : ∀ u, t2f u = 2 + 4 * qd u := fun u => by
      dsimp only [t2f, denom]; rw [add_mul, mul_assoc, hprod u, mul_one]
    rw [integral_congr_ae (Filter.Eventually.of_forall hpt),
        integral_add (f := fun _ => (2 : ℝ)) (g := fun u => 4 * qd u)
          (integrable_const 2) (hInt _ (continuous_const.mul hqd_c)),
        integral_const_mul, hqd_mean]
    simp; norm_num
  have hcs_sq : (∫ u, tcf u ∂ν) ^ 2 ≤ (∫ u, t1f u ∂ν) * 6 := by
    let I1 := ∫ u, t1f u ∂ν
    let Ic := ∫ u, tcf u ∂ν
    have hquad_nn : 0 ≤ (6 : ℝ) ^ 2 * I1 - 2 * 6 * Ic * Ic + Ic ^ 2 * 6 := by
      have hpt_eq : ∀ u,
          (6 * (|ρ u - 1| / Real.sqrt (denom u)) - Ic * Real.sqrt (denom u)) ^ 2 * qd u =
          ((6 : ℝ) ^ 2 * t1f u - (2 * 6 * Ic) * tcf u) + Ic ^ 2 * t2f u := by
        intro u
        have hsp : 0 < Real.sqrt (denom u) := Real.sqrt_pos.mpr (hden_pos u)
        have hsq : Real.sqrt (denom u) ^ 2 = denom u := Real.sq_sqrt (le_of_lt (hden_pos u))
        have hmid : (|ρ u - 1| / Real.sqrt (denom u)) * Real.sqrt (denom u) = |ρ u - 1| :=
          div_mul_cancel₀ _ (ne_of_gt hsp)
        have hleft : (|ρ u - 1| / Real.sqrt (denom u)) ^ 2 = (ρ u - 1) ^ 2 / denom u := by
          rw [div_pow, sq_abs, hsq]
        dsimp only [t1f, tcf, t2f]
        calc (6 * (|ρ u - 1| / Real.sqrt (denom u)) - Ic * Real.sqrt (denom u)) ^ 2 * qd u
            = (6 ^ 2 * (|ρ u - 1| / Real.sqrt (denom u)) ^ 2 -
                2 * 6 * Ic * ((|ρ u - 1| / Real.sqrt (denom u)) * Real.sqrt (denom u)) +
                Ic ^ 2 * Real.sqrt (denom u) ^ 2) * qd u := by ring
          _ = (6 ^ 2 * ((ρ u - 1) ^ 2 / denom u) - 2 * 6 * Ic * |ρ u - 1| +
                Ic ^ 2 * denom u) * qd u := by rw [hleft, hmid, hsq]
          _ = (6 ^ 2 * ((ρ u - 1) ^ 2 / denom u * qd u) - (2 * 6 * Ic) * (|ρ u - 1| * qd u)) +
                Ic ^ 2 * (denom u * qd u) := by ring
      have hint_nn : 0 ≤ ∫ u, (6 * (|ρ u - 1| / Real.sqrt (denom u)) - Ic * Real.sqrt (denom u)) ^ 2 * qd u ∂ν :=
        integral_nonneg fun u => mul_nonneg (sq_nonneg _) (le_of_lt (hqd_pos u))
      rw [integral_congr_ae (Filter.Eventually.of_forall hpt_eq),
          integral_add (f := fun u => 6 ^ 2 * t1f u - (2 * 6 * Ic) * tcf u) (g := fun u => Ic ^ 2 * t2f u)
            ((hInt _ (ht1_c.const_mul _)).sub (hInt _ (htc_c.const_mul _)))
            (hInt _ (ht2_c.const_mul _)),
          integral_sub (f := fun u => 6 ^ 2 * t1f u) (g := fun u => (2 * 6 * Ic) * tcf u)
            (hInt _ (ht1_c.const_mul _)) (hInt _ (htc_c.const_mul _)),
          integral_const_mul, integral_const_mul, integral_const_mul, hI2_eq] at hint_nn
      dsimp only [I1, Ic] at hint_nn ⊢; linarith
    nlinarith
  have hI1_le : ∫ u, t1f u ∂ν ≤ (1 / 3 : ℝ) * ∫ u, kl u * qd u ∂ν := by
    rw [← integral_const_mul]
    refine integral_mono (hInt _ ht1_c) (hInt _ (continuous_const.mul (hkl_c.mul hqd_c))) fun u => ?_
    have hpin := scalar_pinsker_csiszar_f169 (ρ u) (hρ_pos u)
    have hd : (ρ u - 1) ^ 2 / denom u ≤ (1 / 3 : ℝ) * kl u := by
      rw [div_le_iff₀ (hden_pos u)]; dsimp only [denom, kl] at hpin ⊢; linarith
    dsimp only [t1f]
    calc (ρ u - 1) ^ 2 / denom u * qd u ≤ ((1 / 3 : ℝ) * kl u) * qd u :=
          mul_le_mul_of_nonneg_right hd (le_of_lt (hqd_pos u))
      _ = (1 / 3 : ℝ) * (kl u * qd u) := by ring
  have hkl_eq : ∫ u, kl u * qd u ∂ν = Real.log c - ∫ u, f u ∂ν := by
    have hpt : ∀ u, kl u * qd u = (Real.log c - f u) + (qd u - 1) := fun u => by
      dsimp only [kl]
      have hlog : Real.log (ρ u) = Real.log c - f u := by
        dsimp only [ρ]; rw [Real.log_div (ne_of_gt hc_pos) (ne_of_gt (Real.exp_pos _)), Real.log_exp]
      rw [hlog]
      calc (ρ u * (Real.log c - f u) - ρ u + 1) * qd u
          = (ρ u * qd u) * (Real.log c - f u) - (ρ u * qd u) + qd u := by ring
        _ = (Real.log c - f u) + (qd u - 1) := by rw [hprod u]; ring
    rw [integral_congr_ae (Filter.Eventually.of_forall hpt),
        integral_add (f := fun u => Real.log c - f u) (g := fun u => qd u - 1)
          (hInt _ (continuous_const.sub hf_c)) (hInt _ (hqd_c.sub continuous_const)),
        hsum_zero, add_zero, integral_sub (integrable_const _) hf_int]
    simp
  have hkl_le : ∫ u, kl u * qd u ∂ν ≤ ((Real.exp M - 1 - M) / M ^ 2) * ∫ u, f u ^ 2 ∂ν := by
    rw [hkl_eq]
    have hlog_c : Real.log c ≤ c - 1 := Real.log_le_sub_one_of_pos hc_pos
    have h1 : ∫ u, (Real.exp (f u) - 1 - f u) ∂ν = c - 1 - ∫ u, f u ∂ν := by
      rw [integral_sub (f := fun u => Real.exp (f u) - 1) (g := f) (he_int.sub (integrable_const 1)) hf_int,
          integral_sub he_int (integrable_const 1)]
      simp [c]
    have h2 : ∫ u, (Real.exp (f u) - 1 - f u) ∂ν ≤
        ((Real.exp M - 1 - M) / M ^ 2) * ∫ u, f u ^ 2 ∂ν := by
      rw [← integral_const_mul]
      exact integral_mono (hInt _ ((he_c.sub continuous_const).sub hf_c))
        (hInt _ (continuous_const.mul (hf_c.pow 2)))
        fun u => exp_sub_one_sub_le_phi2_sq_f169 (f u) M hM (abs_le.mp (hfM u)).2
    linarith
  have htv_sq : (∫ u, max (qd u - 1) 0 ∂ν) ^ 2 ≤
      (1 / 2 : ℝ) * ((Real.exp M - 1 - M) / M ^ 2) * ∫ u, f u ^ 2 ∂ν := by
    rw [htv_eq, show (∫ u, |qd u - 1| ∂ν) = ∫ u, tcf u ∂ν from
      integral_congr_ae (Filter.Eventually.of_forall habs_swap)]
    nlinarith [hcs_sq, hI1_le, hkl_le]
  have htv_nn : 0 ≤ ∫ u, max (qd u - 1) 0 ∂ν := integral_nonneg fun _ => le_max_right _ _
  exact (Real.sqrt_sq htv_nn).symm.trans_le (Real.sqrt_le_sqrt htv_sq)

/-! ## Block 2: Exact `SU(3)` Haar Weingarten `(2,2)` & Fourth-Moment Character Bounds -/

private theorem su3_entry_cont_f169 (i j : Fin 3) :
    Continuous (fun u : SUNGroup 3 => u.1 i j) :=
  (continuous_apply j).comp ((continuous_apply i).comp continuous_subtype_val)

private theorem sunChar3_eq_trace_re_f169 (U : SUNGroup 3) :
    sunChar 3 U = (1 / 3 : ℝ) * (Matrix.trace U.1).re := by
  unfold sunChar Matrix.trace Matrix.diag
  rw [Complex.re_sum]; norm_num

private theorem su3_haar_right_inv_f169 :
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

private theorem su3_diag_f169 (d0 d1 d2 : ℂ)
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
    calc Matrix.diagonal (fun i => d i * star (d i)) = Matrix.diagonal (1 : Fin 3 → ℂ) := by rw [hfun]
      _ = 1 := Matrix.diagonal_one
  have hd_eq : Matrix.det (Matrix.diagonal d) = 1 := by
    rw [Matrix.det_diagonal, Fin.prod_univ_three]; simpa [d, mul_assoc] using hdet
  exact ⟨⟨Matrix.diagonal d, Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hunit, hd_eq⟩⟩, rfl⟩

private theorem su3_perm01_f169 :
    ∃ P : SUNGroup 3, P.1 = ![![0, -1, 0], ![1, 0, 0], ![0, 0, 1]] := by
  let p : Matrix (Fin 3) (Fin 3) ℂ := ![![0, -1, 0], ![1, 0, 0], ![0, 0, 1]]
  have hunit : p ∈ Matrix.unitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose]
    ext i j; fin_cases i <;> fin_cases j <;>
      simp only [Matrix.mul_apply, Fin.sum_univ_three, Matrix.conjTranspose_apply, Matrix.one_apply] <;>
      simp [p]
  have hdet : Matrix.det p = 1 := by rw [Matrix.det_fin_three]; simp [p]
  exact ⟨⟨p, Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hunit, hdet⟩⟩, rfl⟩

private theorem su3_perm12_f169 :
    ∃ P : SUNGroup 3, P.1 = ![![1, 0, 0], ![0, 0, -1], ![0, 1, 0]] := by
  let p : Matrix (Fin 3) (Fin 3) ℂ := ![![1, 0, 0], ![0, 0, -1], ![0, 1, 0]]
  have hunit : p ∈ Matrix.unitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose]
    ext i j; fin_cases i <;> fin_cases j <;>
      simp only [Matrix.mul_apply, Fin.sum_univ_three, Matrix.conjTranspose_apply, Matrix.one_apply] <;>
      simp [p]
  have hdet : Matrix.det p = 1 := by rw [Matrix.det_fin_three]; simp [p]
  exact ⟨⟨p, Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hunit, hdet⟩⟩, rfl⟩

private theorem su3_rot45_f169 :
    ∃ R : SUNGroup 3,
      let s : ℂ := ((1 / Real.sqrt 2 : ℝ) : ℂ)
      R.1 = ![![s, -s, 0], ![s, s, 0], ![0, 0, 1]] := by
  let s : ℂ := ((1 / Real.sqrt 2 : ℝ) : ℂ)
  have hs_sq : s * s = (1 / 2 : ℂ) := by
    have hr : (1 / Real.sqrt 2 : ℝ) * (1 / Real.sqrt 2) = 1 / 2 := by
      rw [div_mul_div_comm, one_mul, Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    have hc : s * s = (((1 / Real.sqrt 2 : ℝ) * (1 / Real.sqrt 2) : ℝ) : ℂ) := by
      dsimp only [s]; rw [Complex.ofReal_mul]
    rw [hc, hr]; norm_num
  have hs_st : star s = s := by dsimp only [s]; simp [Complex.star_def]
  let r : Matrix (Fin 3) (Fin 3) ℂ := ![![s, -s, 0], ![s, s, 0], ![0, 0, 1]]
  have hunit : r ∈ Matrix.unitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose]
    ext i j; fin_cases i <;> fin_cases j <;>
      simp only [Matrix.mul_apply, Fin.sum_univ_three, Matrix.conjTranspose_apply, Matrix.one_apply] <;>
      simp [r, hs_st] <;> ring_nf <;>
      (try rw [show s ^ 2 = s * s by ring, hs_sq]) <;> norm_num
  have hdet : Matrix.det r = 1 := by
    rw [Matrix.det_fin_three]; simp [r]
    calc s * s + s * s = 1 / 2 + 1 / 2 := by rw [hs_sq]
      _ = 1 := by norm_num
  exact ⟨⟨r, Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hunit, hdet⟩⟩, rfl⟩

private theorem su3_phase6_f169 :
    ∃ (z : ℂ), z * star z = 1 ∧ z ^ 3 = -1 ∧
      z ≠ 1 ∧ z ^ 2 ≠ 1 ∧ z ^ 3 ≠ 1 ∧ z ^ 4 ≠ 1 ∧
      star z ≠ 1 ∧ star z ^ 2 ≠ 1 ∧ star z ^ 3 ≠ 1 ∧ star z ^ 4 ≠ 1 := by
  let z : ℂ := ⟨1 / 2, Real.sqrt 3 / 2⟩
  have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
  have hz_ns : z * star z = 1 := by
    apply Complex.ext
    · simp only [z, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]; nlinarith [hsq3]
    · simp only [z, Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]; ring
  have hz2 : z ^ 2 = ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩ := by
    rw [sq]; apply Complex.ext
    · simp only [z, Complex.mul_re]; nlinarith [hsq3]
    · simp only [z, Complex.mul_im]; ring
  have hz3 : z ^ 3 = -1 := by
    rw [show z ^ 3 = z ^ 2 * z by ring, hz2]; apply Complex.ext
    · simp only [z, Complex.mul_re, Complex.neg_re, Complex.one_re]; nlinarith [hsq3]
    · simp only [z, Complex.mul_im, Complex.neg_im, Complex.one_im]; ring
  have hz4 : z ^ 4 = -z := by rw [show z ^ 4 = z ^ 3 * z by ring, hz3]; ring
  have hsz : star z = ⟨1 / 2, -(Real.sqrt 3 / 2)⟩ := by
    apply Complex.ext <;> simp [z, Complex.star_def]
  have hsz2 : star z ^ 2 = ⟨-(1 / 2 : ℝ), -(Real.sqrt 3 / 2)⟩ := by
    rw [← star_pow, hz2]; apply Complex.ext <;> simp [Complex.star_def]
  have hsz3 : star z ^ 3 = -1 := by rw [← star_pow, hz3]; simp
  have hsz4 : star z ^ 4 = -star z := by rw [← star_pow, hz4]; simp
  refine ⟨z, hz_ns, hz3, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro h; have := congrArg Complex.re h; dsimp [z] at this; norm_num at this
  · intro h; rw [hz2] at h; have := congrArg Complex.re h; norm_num at this
  · intro h; rw [hz3] at h; have := congrArg Complex.re h; norm_num at this
  · intro h; rw [hz4] at h; have := congrArg Complex.re h; dsimp [z] at this; norm_num at this
  · intro h; rw [hsz] at h; have := congrArg Complex.re h; norm_num at this
  · intro h; rw [hsz2] at h; have := congrArg Complex.re h; norm_num at this
  · intro h; rw [hsz3] at h; have := congrArg Complex.re h; norm_num at this
  · intro h; rw [hsz4, hsz] at h; have := congrArg Complex.re h; norm_num at this

private theorem su3_center_omega_f169 :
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

private theorem su3_phase_pow_ne_one_f169 (z : ℂ)
    (hz_ns : z * star z = 1) (hz3 : z ^ 3 = -1)
    (h1 : z ≠ 1) (h2 : z ^ 2 ≠ 1) (h3 : z ^ 3 ≠ 1) (h4 : z ^ 4 ≠ 1)
    (hm1 : star z ≠ 1) (hm2 : star z ^ 2 ≠ 1) (hm3 : star z ^ 3 ≠ 1) (hm4 : star z ^ 4 ≠ 1)
    (a b c d : Fin 3) (r : Fin 3)
    (hneq : ((if a = r then 1 else 0) + (if b = r then 1 else 0) -
              (if c = r then 1 else 0) - (if d = r then 1 else 0) : ℤ) ≠
             ((if a = r + 1 then 1 else 0) + (if b = r + 1 then 1 else 0) -
              (if c = r + 1 then 1 else 0) - (if d = r + 1 then 1 else 0) : ℤ)) :
    let dvec : Fin 3 → ℂ := fun i => if i = r then z else if i = r + 1 then star z else 1
    dvec a * dvec b * star (dvec c) * star (dvec d) ≠ 1 := by
  intro dvec
  have hst_z : star (star z) = z := star_star z
  have hz_st_mul : star z * z = 1 := by rw [mul_comm]; exact hz_ns
  have hz_pow_ne : ∀ k : ℕ, 1 ≤ k → k ≤ 4 → z ^ k ≠ 1 := by
    intro k hk1 hk4
    by_cases c1 : k = 1; · subst c1; simpa using h1
    by_cases c2 : k = 2; · subst c2; exact h2
    by_cases c3 : k = 3; · subst c3; exact h3
    · have : k = 4 := le_antisymm hk4 (Nat.add_one_le_iff.mpr (lt_of_le_of_ne
        (Nat.add_one_le_iff.mpr (lt_of_le_of_ne (Nat.add_one_le_iff.mpr (lt_of_le_of_ne hk1 (Ne.symm c1))) (Ne.symm c2))) (Ne.symm c3)))
      subst this; exact h4
  have hst_pow_ne : ∀ k : ℕ, 1 ≤ k → k ≤ 4 → star z ^ k ≠ 1 := by
    intro k hk1 hk4
    by_cases c1 : k = 1; · subst c1; simpa using hm1
    by_cases c2 : k = 2; · subst c2; exact hm2
    by_cases c3 : k = 3; · subst c3; exact hm3
    · have : k = 4 := le_antisymm hk4 (Nat.add_one_le_iff.mpr (lt_of_le_of_ne
        (Nat.add_one_le_iff.mpr (lt_of_le_of_ne (Nat.add_one_le_iff.mpr (lt_of_le_of_ne hk1 (Ne.symm c1))) (Ne.symm c2))) (Ne.symm c3)))
      subst this; exact hm4
  let exp_fn : Fin 3 → ℤ := fun i => if i = r then 1 else if i = r + 1 then -1 else 0
  have hd_eq : ∀ i : Fin 3, dvec i = if i = r then z else if i = r + 1 then star z else 1 := fun _ => rfl
  let pos_cnt := (if a = r then 1 else 0) + (if b = r then 1 else 0) + (if c = r + 1 then 1 else 0) + (if d = r + 1 then 1 else 0)
  let neg_cnt := (if a = r + 1 then 1 else 0) + (if b = r + 1 then 1 else 0) + (if c = r then 1 else 0) + (if d = r then 1 else 0)
  have hpc_le : pos_cnt ≤ 4 := by dsimp [pos_cnt]; split_ifs <;> decide
  have hnc_le : neg_cnt ≤ 4 := by dsimp [neg_cnt]; split_ifs <;> decide
  have hne_pn : pos_cnt ≠ neg_cnt := by
    intro heq; apply hneq
    have : (pos_cnt : ℤ) = (neg_cnt : ℤ) := congrArg (Nat.cast (R := ℤ)) heq
    dsimp [pos_cnt, neg_cnt] at this; push_cast at this; linarith
  have hprod_eq : dvec a * dvec b * star (dvec c) * star (dvec d) = z ^ pos_cnt * star z ^ neg_cnt := by
    have ha : dvec a = z ^ (if a = r then 1 else 0) * star z ^ (if a = r + 1 then 1 else 0) := by
      fin_cases r <;> fin_cases a <;> simp [dvec]
    have hb : dvec b = z ^ (if b = r then 1 else 0) * star z ^ (if b = r + 1 then 1 else 0) := by
      fin_cases r <;> fin_cases b <;> simp [dvec]
    have hc : star (dvec c) = z ^ (if c = r + 1 then 1 else 0) * star z ^ (if c = r then 1 else 0) := by
      fin_cases r <;> fin_cases c <;> simp [dvec, hst_z]
    have hd : star (dvec d) = z ^ (if d = r + 1 then 1 else 0) * star z ^ (if d = r then 1 else 0) := by
      fin_cases r <;> fin_cases d <;> simp [dvec, hst_z]
    rw [ha, hb, hc, hd]; dsimp only [pos_cnt, neg_cnt]
    simp only [pow_add]; ring
  rw [hprod_eq]
  by_cases hle : neg_cnt ≤ pos_cnt
  · have hlt : neg_cnt < pos_cnt := lt_of_le_of_ne hle (Ne.symm hne_pn)
    have hred : z ^ pos_cnt * star z ^ neg_cnt = z ^ (pos_cnt - neg_cnt) := by
      have : z ^ neg_cnt * star z ^ neg_cnt = 1 := by rw [← mul_pow, hz_ns, one_pow]
      calc z ^ pos_cnt * star z ^ neg_cnt = z ^ (pos_cnt - neg_cnt) * (z ^ neg_cnt * star z ^ neg_cnt) := by
            rw [← mul_assoc, ← pow_add, Nat.sub_add_cancel hle]
        _ = z ^ (pos_cnt - neg_cnt) := by rw [this, mul_one]
    rw [hred]
    exact hz_pow_ne (pos_cnt - neg_cnt) (Nat.sub_pos_of_lt hlt) (le_trans (Nat.sub_le _ _) hpc_le)
  · have hlt : pos_cnt < neg_cnt := lt_of_not_ge hle
    have hred : z ^ pos_cnt * star z ^ neg_cnt = star z ^ (neg_cnt - pos_cnt) := by
      have : z ^ pos_cnt * star z ^ pos_cnt = 1 := by rw [← mul_pow, hz_ns, one_pow]
      calc z ^ pos_cnt * star z ^ neg_cnt = (z ^ pos_cnt * star z ^ pos_cnt) * star z ^ (neg_cnt - pos_cnt) := by
            rw [mul_assoc, ← pow_add, Nat.add_sub_cancel' (le_of_lt hlt)]
        _ = star z ^ (neg_cnt - pos_cnt) := by rw [this, one_mul]
    rw [hred]
    exact hst_pow_ne (neg_cnt - pos_cnt) (Nat.sub_pos_of_lt hlt) (le_trans (Nat.sub_le _ _) hnc_le)

/-- Exact `SU(3)` Haar degree-`(2,2)` Weingarten formula (zero external representation theory). -/
private theorem su3_haar_weingarten22_f169 (i1 j1 i2 j2 k1 l1 k2 l2 : Fin 3) :
    ∫ u : SUNGroup 3, u.1 i1 j1 * u.1 i2 j2 * star (u.1 k1 l1) * star (u.1 k2 l2)
        ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) =
      (1 / 8 : ℂ) * ((if i1 = k1 ∧ i2 = k2 ∧ j1 = l1 ∧ j2 = l2 then 1 else 0) +
                     (if i1 = k2 ∧ i2 = k1 ∧ j1 = l2 ∧ j2 = l1 then 1 else 0)) -
      (1 / 24 : ℂ) * ((if i1 = k1 ∧ i2 = k2 ∧ j1 = l2 ∧ j2 = l1 then 1 else 0) +
                      (if i1 = k2 ∧ i2 = k1 ∧ j1 = l1 ∧ j2 = l2 then 1 else 0)) := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have : μG.IsMulRightInvariant := su3_haar_right_inv_f169
  have hIntC : ∀ φ : SUNGroup 3 → ℂ, Continuous φ → Integrable φ μG := fun _ hφ =>
    hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hcont4 : ∀ a1 b1 a2 b2 c1 d1 c2 d2 : Fin 3,
      Continuous (fun u : SUNGroup 3 => u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2)) :=
    fun a1 b1 a2 b2 c1 d1 c2 d2 =>
      (((su3_entry_cont_f169 a1 b1).mul (su3_entry_cont_f169 a2 b2)).mul
        (su3_entry_cont_f169 c1 d1).star).mul (su3_entry_cont_f169 c2 d2).star
  -- Vanishing whenever row multiset or column multiset mismatches
  obtain ⟨z, hz_ns, hz3, h1, h2, h3, h4, hm1, hm2, hm3, hm4⟩ := su3_phase6_f169
  have hst_ns : star z * z = 1 := by rw [mul_comm]; exact hz_ns
  have hdiag_L : ∀ (a1 b1 a2 b2 c1 d1 c2 d2 : Fin 3) (D : SUNGroup 3) (dv : Fin 3 → ℂ),
      D.1 = Matrix.diagonal dv → dv a1 * dv a2 * star (dv c1) * star (dv c2) ≠ 1 →
      ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG = 0 := by
    intro a1 b1 a2 b2 c1 d1 c2 d2 D dv hD hne
    have hsh := integral_mul_left_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2)) D
    have hmul : ∫ u : SUNGroup 3,
          (D * u).1 a1 b1 * (D * u).1 a2 b2 * star ((D * u).1 c1 d1) * star ((D * u).1 c2 d2) ∂μG =
        (dv a1 * dv a2 * star (dv c1) * star (dv c2)) *
        ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG := by
      rw [← integral_const_mul]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      change (D.1 * u.1) a1 b1 * (D.1 * u.1) a2 b2 * star ((D.1 * u.1) c1 d1) * star ((D.1 * u.1) c2 d2) = _
      rw [hD, Matrix.diagonal_mul, Matrix.diagonal_mul, Matrix.diagonal_mul, Matrix.diagonal_mul,
          star_mul', star_mul']; ring
    have heq : (dv a1 * dv a2 * star (dv c1) * star (dv c2) - 1) *
        ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG = 0 := by
      calc _ = (dv a1 * dv a2 * star (dv c1) * star (dv c2)) *
              ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG -
            ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG := by ring
        _ = 0 := by rw [← hmul, hsh, sub_self]
    exact (mul_eq_zero.mp heq).resolve_left (sub_ne_zero.mpr hne)
  have hdiag_R : ∀ (a1 b1 a2 b2 c1 d1 c2 d2 : Fin 3) (D : SUNGroup 3) (dv : Fin 3 → ℂ),
      D.1 = Matrix.diagonal dv → dv b1 * dv b2 * star (dv d1) * star (dv d2) ≠ 1 →
      ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG = 0 := by
    intro a1 b1 a2 b2 c1 d1 c2 d2 D dv hD hne
    have hsh := integral_mul_right_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2)) D
    have hmul : ∫ u : SUNGroup 3,
          (u * D).1 a1 b1 * (u * D).1 a2 b2 * star ((u * D).1 c1 d1) * star ((u * D).1 c2 d2) ∂μG =
        (dv b1 * dv b2 * star (dv d1) * star (dv d2)) *
        ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG := by
      rw [← integral_const_mul]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      change (u.1 * D.1) a1 b1 * (u.1 * D.1) a2 b2 * star ((u.1 * D.1) c1 d1) * star ((u.1 * D.1) c2 d2) = _
      rw [hD, Matrix.mul_diagonal, Matrix.mul_diagonal, Matrix.mul_diagonal, Matrix.mul_diagonal,
          star_mul', star_mul']; ring
    have heq : (dv b1 * dv b2 * star (dv d1) * star (dv d2) - 1) *
        ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG = 0 := by
      calc _ = (dv b1 * dv b2 * star (dv d1) * star (dv d2)) *
              ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG -
            ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG := by ring
        _ = 0 := by rw [← hmul, hsh, sub_self]
    exact (mul_eq_zero.mp heq).resolve_left (sub_ne_zero.mpr hne)
  obtain ⟨D01, hD01⟩ := su3_diag_f169 z (star z) 1 hz_ns (by rw [star_star]; exact hst_ns) (by simp) (by rw [hz_ns, one_mul])
  obtain ⟨D12, hD12⟩ := su3_diag_f169 1 z (star z) (by simp) hz_ns (by rw [star_star]; exact hst_ns) (by rw [one_mul, hz_ns])
  have hkill_multiset : ∀ a b c d : Fin 3, ¬ ((a = c ∧ b = d) ∨ (a = d ∧ b = c)) →
      (∃ r : Fin 3,
        ((if a = r then 1 else 0) + (if b = r then 1 else 0) -
         (if c = r then 1 else 0) - (if d = r then 1 else 0) : ℤ) ≠
        ((if a = r + 1 then 1 else 0) + (if b = r + 1 then 1 else 0) -
         (if c = r + 1 then 1 else 0) - (if d = r + 1 then 1 else 0) : ℤ)) := by
    intro a b c d hnm
    by_contra hall
    push_neg at hall
    have h0 := hall 0
    have h1' := hall 1
    have hbad : ∀ x y w t : Fin 3, ¬ ((x = w ∧ y = t) ∨ (x = t ∧ y = w)) →
        ¬ ((((if x = 0 then 1 else 0) + (if y = 0 then 1 else 0) -
             (if w = 0 then 1 else 0) - (if t = 0 then 1 else 0) : ℤ) =
            ((if x = 1 then 1 else 0) + (if y = 1 then 1 else 0) -
             (if w = 1 then 1 else 0) - (if t = 1 then 1 else 0) : ℤ)) ∧
           (((if x = 1 then 1 else 0) + (if y = 1 then 1 else 0) -
             (if w = 1 then 1 else 0) - (if t = 1 then 1 else 0) : ℤ) =
            ((if x = 2 then 1 else 0) + (if y = 2 then 1 else 0) -
             (if w = 2 then 1 else 0) - (if t = 2 then 1 else 0) : ℤ))) := by decide
    exact hbad a b c d hnm ⟨h0, h1'⟩
  have hvan_row : ∀ a1 b1 a2 b2 c1 d1 c2 d2 : Fin 3,
      ¬ ((a1 = c1 ∧ a2 = c2) ∨ (a1 = c2 ∧ a2 = c1)) →
      ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG = 0 := by
    intro a1 b1 a2 b2 c1 d1 c2 d2 hnm
    obtain ⟨r, hr⟩ := hkill_multiset a1 a2 c1 c2 hnm
    have hne := su3_phase_pow_ne_one_f169 z hz_ns hz3 h1 h2 h3 h4 hm1 hm2 hm3 hm4 a1 a2 c1 c2 r hr
    fin_cases r
    · refine hdiag_L a1 b1 a2 b2 c1 d1 c2 d2 D01 ![z, star z, 1] hD01 ?_
      have hd_eq : (fun i : Fin 3 => if i = 0 then z else if i = 1 then star z else 1) = ![z, star z, 1] := by
        funext i; fin_cases i <;> rfl
      rw [← hd_eq]; exact hne
    · refine hdiag_L a1 b1 a2 b2 c1 d1 c2 d2 D12 ![1, z, star z] hD12 ?_
      have hd_eq : (fun i : Fin 3 => if i = 1 then z else if i = 2 then star z else 1) = ![1, z, star z] := by
        funext i; fin_cases i <;> rfl
      rw [← hd_eq]; exact hne
    · obtain ⟨D20, hD20⟩ := su3_diag_f169 (star z) 1 z (by rw [star_star]; exact hst_ns) (by simp) hz_ns (by rw [mul_one, hst_ns])
      refine hdiag_L a1 b1 a2 b2 c1 d1 c2 d2 D20 ![star z, 1, z] hD20 ?_
      have hd_eq : (fun i : Fin 3 => if i = 2 then z else if i = 0 then star z else 1) = ![star z, 1, z] := by
        funext i; fin_cases i <;> rfl
      rw [← hd_eq]; exact hne
  have hvan_col : ∀ a1 b1 a2 b2 c1 d1 c2 d2 : Fin 3,
      ¬ ((b1 = d1 ∧ b2 = d2) ∨ (b1 = d2 ∧ b2 = d1)) →
      ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG = 0 := by
    intro a1 b1 a2 b2 c1 d1 c2 d2 hnm
    obtain ⟨r, hr⟩ := hkill_multiset b1 b2 d1 d2 hnm
    have hne := su3_phase_pow_ne_one_f169 z hz_ns hz3 h1 h2 h3 h4 hm1 hm2 hm3 hm4 b1 b2 d1 d2 r hr
    fin_cases r
    · refine hdiag_R a1 b1 a2 b2 c1 d1 c2 d2 D01 ![z, star z, 1] hD01 ?_
      have hd_eq : (fun i : Fin 3 => if i = 0 then z else if i = 1 then star z else 1) = ![z, star z, 1] := by
        funext i; fin_cases i <;> rfl
      rw [← hd_eq]; exact hne
    · refine hdiag_R a1 b1 a2 b2 c1 d1 c2 d2 D12 ![1, z, star z] hD12 ?_
      have hd_eq : (fun i : Fin 3 => if i = 1 then z else if i = 2 then star z else 1) = ![1, z, star z] := by
        funext i; fin_cases i <;> rfl
      rw [← hd_eq]; exact hne
    · obtain ⟨D20, hD20⟩ := su3_diag_f169 (star z) 1 z (by rw [star_star]; exact hst_ns) (by simp) hz_ns (by rw [mul_one, hst_ns])
      refine hdiag_R a1 b1 a2 b2 c1 d1 c2 d2 D20 ![star z, 1, z] hD20 ?_
      have hd_eq : (fun i : Fin 3 => if i = 2 then z else if i = 0 then star z else 1) = ![star z, 1, z] := by
        funext i; fin_cases i <;> rfl
      rw [← hd_eq]; exact hne
  -- Row & column permutation invariances using P01, P12
  obtain ⟨P01, hP01⟩ := su3_perm01_f169
  obtain ⟨P12, hP12⟩ := su3_perm12_f169
  let sw01 : Fin 3 → Fin 3 := fun r => if r = 0 then 1 else if r = 1 then 0 else 2
  let sw12 : Fin 3 → Fin 3 := fun r => if r = 1 then 2 else if r = 2 then 1 else 0
  have hL01_ent : ∀ (u : SUNGroup 3) (r c : Fin 3),
      (P01.1 * u.1) r c = (if r = 0 then -1 else 1) * u.1 (sw01 r) c := fun u r c => by
    rw [Matrix.mul_apply, hP01, Fin.sum_univ_three]; fin_cases r <;> simp [sw01]
  have hL12_ent : ∀ (u : SUNGroup 3) (r c : Fin 3),
      (P12.1 * u.1) r c = (if r = 1 then -1 else 1) * u.1 (sw12 r) c := fun u r c => by
    rw [Matrix.mul_apply, hP12, Fin.sum_univ_three]; fin_cases r <;> simp [sw12]
  have hR01_ent : ∀ (u : SUNGroup 3) (r c : Fin 3),
      (u.1 * P01.1) r c = (if c = 1 then -1 else 1) * u.1 r (sw01 c) := fun u r c => by
    rw [Matrix.mul_apply, hP01, Fin.sum_univ_three]; fin_cases c <;> simp [sw01]
  have hR12_ent : ∀ (u : SUNGroup 3) (r c : Fin 3),
      (u.1 * P12.1) r c = (if c = 2 then -1 else 1) * u.1 r (sw12 c) := fun u r c => by
    rw [Matrix.mul_apply, hP12, Fin.sum_univ_three]; fin_cases c <;> simp [sw12]
  have hsign_sq : ∀ (σ : Fin 3 → ℂ), (∀ r, σ r = 1 ∨ σ r = -1) →
      ∀ r, σ r * star (σ r) = 1 := fun σ hσ r => by
    rcases hσ r with h | h <;> simp [h]
  have hrow_sw01 : ∀ (a1 a2 c1 c2 b1 b2 d1 d2 : Fin 3),
      ((a1 = c1 ∧ a2 = c2) ∨ (a1 = c2 ∧ a2 = c1)) →
      ∫ u : SUNGroup 3, u.1 (sw01 a1) b1 * u.1 (sw01 a2) b2 * star (u.1 (sw01 c1) d1) * star (u.1 (sw01 c2) d2) ∂μG =
      ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG := by
    intro a1 a2 c1 c2 b1 b2 d1 d2 hm
    rw [← integral_mul_left_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2)) P01]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    change _ = (P01.1 * u.1) a1 b1 * (P01.1 * u.1) a2 b2 * star ((P01.1 * u.1) c1 d1) * star ((P01.1 * u.1) c2 d2)
    rw [hL01_ent, hL01_ent, hL01_ent, hL01_ent, star_mul', star_mul']
    have hs := hsign_sq (fun r => if r = 0 then (-1 : ℂ) else 1) (fun r => by split_ifs <;> simp)
    rcases hm with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · symm
      calc ((if a1 = 0 then (-1 : ℂ) else 1) * u.1 (sw01 a1) b1 *
              ((if a2 = 0 then (-1 : ℂ) else 1) * u.1 (sw01 a2) b2) *
              (star (if a1 = 0 then (-1 : ℂ) else 1) * star (u.1 (sw01 a1) d1)) *
              (star (if a2 = 0 then (-1 : ℂ) else 1) * star (u.1 (sw01 a2) d2)))
          = ((if a1 = 0 then (-1 : ℂ) else 1) * star (if a1 = 0 then (-1 : ℂ) else 1)) *
            ((if a2 = 0 then (-1 : ℂ) else 1) * star (if a2 = 0 then (-1 : ℂ) else 1)) *
            (u.1 (sw01 a1) b1 * u.1 (sw01 a2) b2 * star (u.1 (sw01 a1) d1) * star (u.1 (sw01 a2) d2)) := by ring
        _ = _ := by rw [hs a1, hs a2, one_mul, one_mul]
    · symm
      calc ((if a1 = 0 then (-1 : ℂ) else 1) * u.1 (sw01 a1) b1 *
              ((if a2 = 0 then (-1 : ℂ) else 1) * u.1 (sw01 a2) b2) *
              (star (if a2 = 0 then (-1 : ℂ) else 1) * star (u.1 (sw01 a2) d1)) *
              (star (if a1 = 0 then (-1 : ℂ) else 1) * star (u.1 (sw01 a1) d2)))
          = ((if a1 = 0 then (-1 : ℂ) else 1) * star (if a1 = 0 then (-1 : ℂ) else 1)) *
            ((if a2 = 0 then (-1 : ℂ) else 1) * star (if a2 = 0 then (-1 : ℂ) else 1)) *
            (u.1 (sw01 a1) b1 * u.1 (sw01 a2) b2 * star (u.1 (sw01 a2) d1) * star (u.1 (sw01 a1) d2)) := by ring
        _ = _ := by rw [hs a1, hs a2, one_mul, one_mul]
  have hrow_sw12 : ∀ (a1 a2 c1 c2 b1 b2 d1 d2 : Fin 3),
      ((a1 = c1 ∧ a2 = c2) ∨ (a1 = c2 ∧ a2 = c1)) →
      ∫ u : SUNGroup 3, u.1 (sw12 a1) b1 * u.1 (sw12 a2) b2 * star (u.1 (sw12 c1) d1) * star (u.1 (sw12 c2) d2) ∂μG =
      ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG := by
    intro a1 a2 c1 c2 b1 b2 d1 d2 hm
    rw [← integral_mul_left_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2)) P12]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    change _ = (P12.1 * u.1) a1 b1 * (P12.1 * u.1) a2 b2 * star ((P12.1 * u.1) c1 d1) * star ((P12.1 * u.1) c2 d2)
    rw [hL12_ent, hL12_ent, hL12_ent, hL12_ent, star_mul', star_mul']
    have hs := hsign_sq (fun r => if r = 1 then (-1 : ℂ) else 1) (fun r => by split_ifs <;> simp)
    rcases hm with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · symm
      calc ((if a1 = 1 then (-1 : ℂ) else 1) * u.1 (sw12 a1) b1 *
              ((if a2 = 1 then (-1 : ℂ) else 1) * u.1 (sw12 a2) b2) *
              (star (if a1 = 1 then (-1 : ℂ) else 1) * star (u.1 (sw12 a1) d1)) *
              (star (if a2 = 1 then (-1 : ℂ) else 1) * star (u.1 (sw12 a2) d2)))
          = ((if a1 = 1 then (-1 : ℂ) else 1) * star (if a1 = 1 then (-1 : ℂ) else 1)) *
            ((if a2 = 1 then (-1 : ℂ) else 1) * star (if a2 = 1 then (-1 : ℂ) else 1)) *
            (u.1 (sw12 a1) b1 * u.1 (sw12 a2) b2 * star (u.1 (sw12 a1) d1) * star (u.1 (sw12 a2) d2)) := by ring
        _ = _ := by rw [hs a1, hs a2, one_mul, one_mul]
    · symm
      calc ((if a1 = 1 then (-1 : ℂ) else 1) * u.1 (sw12 a1) b1 *
              ((if a2 = 1 then (-1 : ℂ) else 1) * u.1 (sw12 a2) b2) *
              (star (if a2 = 1 then (-1 : ℂ) else 1) * star (u.1 (sw12 a2) d1)) *
              (star (if a1 = 1 then (-1 : ℂ) else 1) * star (u.1 (sw12 a1) d2)))
          = ((if a1 = 1 then (-1 : ℂ) else 1) * star (if a1 = 1 then (-1 : ℂ) else 1)) *
            ((if a2 = 1 then (-1 : ℂ) else 1) * star (if a2 = 1 then (-1 : ℂ) else 1)) *
            (u.1 (sw12 a1) b1 * u.1 (sw12 a2) b2 * star (u.1 (sw12 a2) d1) * star (u.1 (sw12 a1) d2)) := by ring
        _ = _ := by rw [hs a1, hs a2, one_mul, one_mul]
  have hcol_sw01 : ∀ (a1 a2 c1 c2 b1 b2 d1 d2 : Fin 3),
      ((b1 = d1 ∧ b2 = d2) ∨ (b1 = d2 ∧ b2 = d1)) →
      ∫ u : SUNGroup 3, u.1 a1 (sw01 b1) * u.1 a2 (sw01 b2) * star (u.1 c1 (sw01 d1)) * star (u.1 c2 (sw01 d2)) ∂μG =
      ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG := by
    intro a1 a2 c1 c2 b1 b2 d1 d2 hm
    rw [← integral_mul_right_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2)) P01]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    change _ = (u.1 * P01.1) a1 b1 * (u.1 * P01.1) a2 b2 * star ((u.1 * P01.1) c1 d1) * star ((u.1 * P01.1) c2 d2)
    rw [hR01_ent, hR01_ent, hR01_ent, hR01_ent, star_mul', star_mul']
    have hs := hsign_sq (fun r => if r = 1 then (-1 : ℂ) else 1) (fun r => by split_ifs <;> simp)
    rcases hm with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · symm
      calc ((if b1 = 1 then (-1 : ℂ) else 1) * u.1 a1 (sw01 b1) *
              ((if b2 = 1 then (-1 : ℂ) else 1) * u.1 a2 (sw01 b2)) *
              (star (if b1 = 1 then (-1 : ℂ) else 1) * star (u.1 c1 (sw01 b1))) *
              (star (if b2 = 1 then (-1 : ℂ) else 1) * star (u.1 c2 (sw01 b2))))
          = ((if b1 = 1 then (-1 : ℂ) else 1) * star (if b1 = 1 then (-1 : ℂ) else 1)) *
            ((if b2 = 1 then (-1 : ℂ) else 1) * star (if b2 = 1 then (-1 : ℂ) else 1)) *
            (u.1 a1 (sw01 b1) * u.1 a2 (sw01 b2) * star (u.1 c1 (sw01 b1)) * star (u.1 c2 (sw01 b2))) := by ring
        _ = _ := by rw [hs b1, hs b2, one_mul, one_mul]
    · symm
      calc ((if b1 = 1 then (-1 : ℂ) else 1) * u.1 a1 (sw01 b1) *
              ((if b2 = 1 then (-1 : ℂ) else 1) * u.1 a2 (sw01 b2)) *
              (star (if b2 = 1 then (-1 : ℂ) else 1) * star (u.1 c1 (sw01 b2))) *
              (star (if b1 = 1 then (-1 : ℂ) else 1) * star (u.1 c2 (sw01 b1))))
          = ((if b1 = 1 then (-1 : ℂ) else 1) * star (if b1 = 1 then (-1 : ℂ) else 1)) *
            ((if b2 = 1 then (-1 : ℂ) else 1) * star (if b2 = 1 then (-1 : ℂ) else 1)) *
            (u.1 a1 (sw01 b1) * u.1 a2 (sw01 b2) * star (u.1 c1 (sw01 b2)) * star (u.1 c2 (sw01 b1))) := by ring
        _ = _ := by rw [hs b1, hs b2, one_mul, one_mul]
  have hcol_sw12 : ∀ (a1 a2 c1 c2 b1 b2 d1 d2 : Fin 3),
      ((b1 = d1 ∧ b2 = d2) ∨ (b1 = d2 ∧ b2 = d1)) →
      ∫ u : SUNGroup 3, u.1 a1 (sw12 b1) * u.1 a2 (sw12 b2) * star (u.1 c1 (sw12 d1)) * star (u.1 c2 (sw12 d2)) ∂μG =
      ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG := by
    intro a1 a2 c1 c2 b1 b2 d1 d2 hm
    rw [← integral_mul_right_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2)) P12]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    change _ = (u.1 * P12.1) a1 b1 * (u.1 * P12.1) a2 b2 * star ((u.1 * P12.1) c1 d1) * star ((u.1 * P12.1) c2 d2)
    rw [hR12_ent, hR12_ent, hR12_ent, hR12_ent, star_mul', star_mul']
    have hs := hsign_sq (fun r => if r = 2 then (-1 : ℂ) else 1) (fun r => by split_ifs <;> simp)
    rcases hm with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · symm
      calc ((if b1 = 2 then (-1 : ℂ) else 1) * u.1 a1 (sw12 b1) *
              ((if b2 = 2 then (-1 : ℂ) else 1) * u.1 a2 (sw12 b2)) *
              (star (if b1 = 2 then (-1 : ℂ) else 1) * star (u.1 c1 (sw12 b1))) *
              (star (if b2 = 2 then (-1 : ℂ) else 1) * star (u.1 c2 (sw12 b2))))
          = ((if b1 = 2 then (-1 : ℂ) else 1) * star (if b1 = 2 then (-1 : ℂ) else 1)) *
            ((if b2 = 2 then (-1 : ℂ) else 1) * star (if b2 = 2 then (-1 : ℂ) else 1)) *
            (u.1 a1 (sw12 b1) * u.1 a2 (sw12 b2) * star (u.1 c1 (sw12 b1)) * star (u.1 c2 (sw12 b2))) := by ring
        _ = _ := by rw [hs b1, hs b2, one_mul, one_mul]
    · symm
      calc ((if b1 = 2 then (-1 : ℂ) else 1) * u.1 a1 (sw12 b1) *
              ((if b2 = 2 then (-1 : ℂ) else 1) * u.1 a2 (sw12 b2)) *
              (star (if b2 = 2 then (-1 : ℂ) else 1) * star (u.1 c1 (sw12 b2))) *
              (star (if b1 = 2 then (-1 : ℂ) else 1) * star (u.1 c2 (sw12 b1))))
          = ((if b1 = 2 then (-1 : ℂ) else 1) * star (if b1 = 2 then (-1 : ℂ) else 1)) *
            ((if b2 = 2 then (-1 : ℂ) else 1) * star (if b2 = 2 then (-1 : ℂ) else 1)) *
            (u.1 a1 (sw12 b1) * u.1 a2 (sw12 b2) * star (u.1 c1 (sw12 b2)) * star (u.1 c2 (sw12 b1))) := by ring
        _ = _ := by rw [hs b1, hs b2, one_mul, one_mul]
  -- Define the 5 canonical SU(3) (2,2) moments
  let M4 := fun (a1 b1 a2 b2 c1 d1 c2 d2 : Fin 3) =>
    ∫ u : SUNGroup 3, u.1 a1 b1 * u.1 a2 b2 * star (u.1 c1 d1) * star (u.1 c2 d2) ∂μG
  let A := M4 0 0 0 0 0 0 0 0
  let Br := M4 0 0 1 0 0 0 1 0
  let Bc := M4 0 0 0 1 0 0 0 1
  let Cc := M4 0 0 1 1 0 0 1 1
  let Dd := M4 0 0 1 1 0 1 1 0
  -- All rows equal for A, Br, Bc, Cc, Dd via sw01, sw12
  have hA_eq : ∀ r c : Fin 3, M4 r c r c r c r c = A := by
    have hrow : ∀ r c : Fin 3, M4 r c r c r c r c = M4 0 c 0 c 0 c 0 c := fun r c => by
      fin_cases r
      · rfl
      · exact hrow_sw01 0 0 0 0 c c c c (Or.inl ⟨rfl, rfl⟩)
      · calc M4 2 c 2 c 2 c 2 c = M4 1 c 1 c 1 c 1 c := hrow_sw12 1 1 1 1 c c c c (Or.inl ⟨rfl, rfl⟩)
          _ = M4 0 c 0 c 0 c 0 c := hrow_sw01 0 0 0 0 c c c c (Or.inl ⟨rfl, rfl⟩)
    intro r c; rw [hrow r c]; fin_cases c
    · rfl
    · exact hcol_sw01 0 0 0 0 0 0 0 0 (Or.inl ⟨rfl, rfl⟩)
    · calc M4 0 2 0 2 0 2 0 2 = M4 0 1 0 1 0 1 0 1 := hcol_sw12 0 0 0 0 1 1 1 1 (Or.inl ⟨rfl, rfl⟩)
        _ = M4 0 0 0 0 0 0 0 0 := hcol_sw01 0 0 0 0 0 0 0 0 (Or.inl ⟨rfl, rfl⟩)
  have hBr_eq : ∀ r1 r2 c : Fin 3, r1 ≠ r2 → M4 r1 c r2 c r1 c r2 c = Br := by
    have hcol : ∀ r1 r2 c : Fin 3, M4 r1 c r2 c r1 c r2 c = M4 r1 0 r2 0 r1 0 r2 0 := fun r1 r2 c => by
      fin_cases c
      · rfl
      · exact hcol_sw01 r1 r2 r1 r2 0 0 0 0 (Or.inl ⟨rfl, rfl⟩)
      · calc M4 r1 2 r2 2 r1 2 r2 2 = M4 r1 1 r2 1 r1 1 r2 1 := hcol_sw12 r1 r2 r1 r2 1 1 1 1 (Or.inl ⟨rfl, rfl⟩)
          _ = M4 r1 0 r2 0 r1 0 r2 0 := hcol_sw01 r1 r2 r1 r2 0 0 0 0 (Or.inl ⟨rfl, rfl⟩)
    have hswap : ∀ r1 r2 : Fin 3, M4 r1 0 r2 0 r1 0 r2 0 = M4 r2 0 r1 0 r2 0 r1 0 := fun r1 r2 => by
      dsimp only [M4]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
    intro r1 r2 c hne; rw [hcol r1 r2 c]
    fin_cases r1 <;> fin_cases r2
    · exact absurd rfl hne
    · rfl
    · exact hrow_sw12 0 1 0 1 0 0 0 0 (Or.inl ⟨rfl, rfl⟩)
    · exact hswap 1 0
    · exact absurd rfl hne
    · exact (hrow_sw01 0 2 0 2 0 0 0 0 (Or.inl ⟨rfl, rfl⟩)).trans
        (hrow_sw12 0 1 0 1 0 0 0 0 (Or.inl ⟨rfl, rfl⟩))
    · exact (hswap 2 0).trans (hrow_sw12 0 1 0 1 0 0 0 0 (Or.inl ⟨rfl, rfl⟩))
    · exact (hswap 2 1).trans ((hrow_sw01 0 2 0 2 0 0 0 0 (Or.inl ⟨rfl, rfl⟩)).trans
        (hrow_sw12 0 1 0 1 0 0 0 0 (Or.inl ⟨rfl, rfl⟩)))
    · exact absurd rfl hne
  have hBc_eq : ∀ r c1 c2 : Fin 3, c1 ≠ c2 → M4 r c1 r c2 r c1 r c2 = Bc := by
    have hrow : ∀ r c1 c2 : Fin 3, M4 r c1 r c2 r c1 r c2 = M4 0 c1 0 c2 0 c1 0 c2 := fun r c1 c2 => by
      fin_cases r
      · rfl
      · exact hrow_sw01 0 0 0 0 c1 c2 c1 c2 (Or.inl ⟨rfl, rfl⟩)
      · calc M4 2 c1 2 c2 2 c1 2 c2 = M4 1 c1 1 c2 1 c1 1 c2 := hrow_sw12 1 1 1 1 c1 c2 c1 c2 (Or.inl ⟨rfl, rfl⟩)
          _ = M4 0 c1 0 c2 0 c1 0 c2 := hrow_sw01 0 0 0 0 c1 c2 c1 c2 (Or.inl ⟨rfl, rfl⟩)
    have hswap : ∀ c1 c2 : Fin 3, M4 0 c1 0 c2 0 c1 0 c2 = M4 0 c2 0 c1 0 c2 0 c1 := fun c1 c2 => by
      dsimp only [M4]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
    intro r c1 c2 hne; rw [hrow r c1 c2]
    fin_cases c1 <;> fin_cases c2
    · exact absurd rfl hne
    · rfl
    · exact hcol_sw12 0 0 0 0 0 1 0 1 (Or.inl ⟨rfl, rfl⟩)
    · exact hswap 1 0
    · exact absurd rfl hne
    · exact (hcol_sw01 0 0 0 0 0 2 0 2 (Or.inl ⟨rfl, rfl⟩)).trans
        (hcol_sw12 0 0 0 0 0 1 0 1 (Or.inl ⟨rfl, rfl⟩))
    · exact (hswap 2 0).trans (hcol_sw12 0 0 0 0 0 1 0 1 (Or.inl ⟨rfl, rfl⟩))
    · exact (hswap 2 1).trans ((hcol_sw01 0 0 0 0 0 2 0 2 (Or.inl ⟨rfl, rfl⟩)).trans
        (hcol_sw12 0 0 0 0 0 1 0 1 (Or.inl ⟨rfl, rfl⟩)))
    · exact absurd rfl hne
  -- Key step 1: 45° rotation R on LEFT gives A = 2 * Br; on RIGHT gives A = 2 * Bc!
  obtain ⟨R, hR⟩ := su3_rot45_f169
  have hA_eq_2Br : A = 2 * Br := by
    let s : ℂ := ((1 / Real.sqrt 2 : ℝ) : ℂ)
    have hs4 : s * s * s * s = (1 / 4 : ℂ) := by
      have hr : (1 / Real.sqrt 2 : ℝ) * (1 / Real.sqrt 2) = 1 / 2 := by
        rw [div_mul_div_comm, one_mul, Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
      have hs2 : s * s = (1 / 2 : ℂ) := by dsimp only [s]; rw [← Complex.ofReal_mul, hr]; norm_num
      rw [show s * s * s * s = (s * s) * (s * s) by ring, hs2]; norm_num
    have hs_st : star s = s := by dsimp only [s]; simp
    have hsh := integral_mul_left_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 0 0 * u.1 0 0 * star (u.1 0 0) * star (u.1 0 0)) R
    have hexp : ∀ u : SUNGroup 3,
        (R * u).1 0 0 * (R * u).1 0 0 * star ((R * u).1 0 0) * star ((R * u).1 0 0) =
        (1 / 4 : ℂ) * ∑ p : Fin 2 × Fin 2 × Fin 2 × Fin 2,
          (if p.1 = 1 then (-1 : ℂ) else 1) * (if p.2.1 = 1 then (-1 : ℂ) else 1) *
          (if p.2.2.1 = 1 then (-1 : ℂ) else 1) * (if p.2.2.2 = 1 then (-1 : ℂ) else 1) *
          (u.1 ⟨p.1.val, Nat.lt_trans p.1.isLt (by decide)⟩ 0 * u.1 ⟨p.2.1.val, Nat.lt_trans p.2.1.isLt (by decide)⟩ 0 *
           star (u.1 ⟨p.2.2.1.val, Nat.lt_trans p.2.2.1.isLt (by decide)⟩ 0) * star (u.1 ⟨p.2.2.2.val, Nat.lt_trans p.2.2.2.isLt (by decide)⟩ 0)) := by
      intro u
      have hent : (R.1 * u.1) 0 0 = s * (u.1 0 0 - u.1 1 0) := by
        rw [Matrix.mul_apply, hR, Fin.sum_univ_three]; dsimp only [s]; simp; ring
      change (R.1 * u.1) 0 0 * (R.1 * u.1) 0 0 * star ((R.1 * u.1) 0 0) * star ((R.1 * u.1) 0 0) = _
      rw [hent, star_mul', star_sub, hs_st]
      have hsum_exp : ∑ p : Fin 2 × Fin 2 × Fin 2 × Fin 2,
          (if p.1 = 1 then (-1 : ℂ) else 1) * (if p.2.1 = 1 then (-1 : ℂ) else 1) *
          (if p.2.2.1 = 1 then (-1 : ℂ) else 1) * (if p.2.2.2 = 1 then (-1 : ℂ) else 1) *
          (u.1 ⟨p.1.val, Nat.lt_trans p.1.isLt (by decide)⟩ 0 * u.1 ⟨p.2.1.val, Nat.lt_trans p.2.1.isLt (by decide)⟩ 0 *
           star (u.1 ⟨p.2.2.1.val, Nat.lt_trans p.2.2.1.isLt (by decide)⟩ 0) * star (u.1 ⟨p.2.2.2.val, Nat.lt_trans p.2.2.2.isLt (by decide)⟩ 0)) =
          (u.1 0 0 - u.1 1 0) * (u.1 0 0 - u.1 1 0) *
            (star (u.1 0 0) - star (u.1 1 0)) * (star (u.1 0 0) - star (u.1 1 0)) := by
        rw [Fintype.sum_prod_type]
        simp_rw [Fintype.sum_prod_type, Fin.sum_univ_two]
        have heq0 : (⟨(0 : Fin 2).val, Nat.lt_trans (0 : Fin 2).isLt (by decide)⟩ : Fin 3) = 0 := rfl
        have heq1 : (⟨(1 : Fin 2).val, Nat.lt_trans (1 : Fin 2).isLt (by decide)⟩ : Fin 3) = 1 := rfl
        have h01 : ¬ ((0 : Fin 2) = 1) := by decide
        have h11 : ((1 : Fin 2) = 1) := rfl
        simp only [heq0, heq1, h01, h11, ite_true, ite_false]
        ring
      rw [hsum_exp]
      have hlhs : s * (u.1 0 0 - u.1 1 0) * (s * (u.1 0 0 - u.1 1 0)) *
            (s * (star (u.1 0 0) - star (u.1 1 0))) * (s * (star (u.1 0 0) - star (u.1 1 0))) =
          (s * s * s * s) * ((u.1 0 0 - u.1 1 0) * (u.1 0 0 - u.1 1 0) *
            (star (u.1 0 0) - star (u.1 1 0)) * (star (u.1 0 0) - star (u.1 1 0))) := by ring
      rw [hlhs, hs4]
    have heq_sum : A = (1 / 4 : ℂ) * (2 * A + 4 * Br) := by
      have h1 : A = ∫ u : SUNGroup 3, (R * u).1 0 0 * (R * u).1 0 0 * star ((R * u).1 0 0) * star ((R * u).1 0 0) ∂μG := hsh.symm
      calc A = ∫ u : SUNGroup 3, (R * u).1 0 0 * (R * u).1 0 0 * star ((R * u).1 0 0) * star ((R * u).1 0 0) ∂μG := h1
        _ = (1 / 4 : ℂ) * (2 * A + 4 * Br) := by
          rw [integral_congr_ae (Filter.Eventually.of_forall hexp), integral_const_mul]
          refine congrArg ((1 / 4 : ℂ) * ·) ?_
          let g : (Fin 2 × Fin 2 × Fin 2 × Fin 2) → SUNGroup 3 → ℂ := fun p u =>
            (if p.1 = 1 then (-1 : ℂ) else 1) * (if p.2.1 = 1 then (-1 : ℂ) else 1) *
            (if p.2.2.1 = 1 then (-1 : ℂ) else 1) * (if p.2.2.2 = 1 then (-1 : ℂ) else 1) *
            (u.1 ⟨p.1.val, Nat.lt_trans p.1.isLt (by decide)⟩ 0 * u.1 ⟨p.2.1.val, Nat.lt_trans p.2.1.isLt (by decide)⟩ 0 *
             star (u.1 ⟨p.2.2.1.val, Nat.lt_trans p.2.2.1.isLt (by decide)⟩ 0) * star (u.1 ⟨p.2.2.2.val, Nat.lt_trans p.2.2.2.isLt (by decide)⟩ 0))
          have hgi : ∀ p ∈ (Finset.univ : Finset (Fin 2 × Fin 2 × Fin 2 × Fin 2)), Integrable (g p) μG :=
            fun p _ => hIntC _ (continuous_const.mul (hcont4 _ _ _ _ _ _ _ _))
          have hsum_eq : ∫ u : SUNGroup 3, ∑ p, g p u ∂μG =
              ∑ p : Fin 2 × Fin 2 × Fin 2 × Fin 2,
                (if p.1 = 1 then (-1 : ℂ) else 1) * (if p.2.1 = 1 then (-1 : ℂ) else 1) *
                (if p.2.2.1 = 1 then (-1 : ℂ) else 1) * (if p.2.2.2 = 1 then (-1 : ℂ) else 1) *
                M4 ⟨p.1.val, Nat.lt_trans p.1.isLt (by decide)⟩ 0 ⟨p.2.1.val, Nat.lt_trans p.2.1.isLt (by decide)⟩ 0
                   ⟨p.2.2.1.val, Nat.lt_trans p.2.2.1.isLt (by decide)⟩ 0 ⟨p.2.2.2.val, Nat.lt_trans p.2.2.2.isLt (by decide)⟩ 0 := by
            rw [integral_finsetSum Finset.univ hgi]
            exact Finset.sum_congr rfl fun p _ => integral_const_mul _ _
          rw [hsum_eq, Fintype.sum_prod_type]
          simp_rw [Fintype.sum_prod_type, Fin.sum_univ_two]
          have heq0 : (⟨(0 : Fin 2).val, Nat.lt_trans (0 : Fin 2).isLt (by decide)⟩ : Fin 3) = 0 := rfl
          have heq1 : (⟨(1 : Fin 2).val, Nat.lt_trans (1 : Fin 2).isLt (by decide)⟩ : Fin 3) = 1 := rfl
          have h01 : ¬ ((0 : Fin 2) = 1) := by decide
          simp only [heq0, heq1, h01, ite_true, ite_false]
          have h0000 : M4 0 0 0 0 0 0 0 0 = A := rfl
          have h1111 : M4 1 0 1 0 1 0 1 0 = A := hA_eq 1 0
          have h0101 : M4 0 0 1 0 0 0 1 0 = Br := rfl
          have h1010 : M4 1 0 0 0 1 0 0 0 = Br := hBr_eq 1 0 0 (by decide)
          have h0110 : M4 0 0 1 0 1 0 0 0 = Br := by
            dsimp only [M4, Br]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
          have h1001 : M4 1 0 0 0 0 0 1 0 = Br := by
            dsimp only [M4, Br]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
          have hv : ∀ a1 a2 c1 c2 : Fin 3, ¬ ((a1 = c1 ∧ a2 = c2) ∨ (a1 = c2 ∧ a2 = c1)) →
              M4 a1 0 a2 0 c1 0 c2 0 = 0 := fun a1 a2 c1 c2 h => hvan_row a1 0 a2 0 c1 0 c2 0 h
          rw [h0000, h1111, h0101, h1010, h0110, h1001,
              hv 0 0 0 1 (by decide), hv 0 0 1 0 (by decide), hv 0 0 1 1 (by decide),
              hv 0 1 0 0 (by decide), hv 0 1 1 1 (by decide), hv 1 0 0 0 (by decide),
              hv 1 0 1 1 (by decide), hv 1 1 0 0 (by decide), hv 1 1 0 1 (by decide),
              hv 1 1 1 0 (by decide)]
          ring
    have hhalf : (1 / 2 : ℂ) * A = Br := by
      have hsub : A - (1 / 2 : ℂ) * A = (1 / 4 : ℂ) * (2 * A + 4 * Br) - (1 / 2 : ℂ) * A :=
        congrArg (fun x => x - (1 / 2 : ℂ) * A) heq_sum
      calc (1 / 2 : ℂ) * A = A - (1 / 2 : ℂ) * A := by ring
        _ = (1 / 4 : ℂ) * (2 * A + 4 * Br) - (1 / 2 : ℂ) * A := hsub
        _ = Br := by ring
    exact (show A = 2 * ((1 / 2 : ℂ) * A) from by ring).trans (congrArg (2 * ·) hhalf)
  have hA_eq_2Bc : A = 2 * Bc := by
    let s : ℂ := ((1 / Real.sqrt 2 : ℝ) : ℂ)
    have hs4 : s * s * s * s = (1 / 4 : ℂ) := by
      have hr : (1 / Real.sqrt 2 : ℝ) * (1 / Real.sqrt 2) = 1 / 2 := by
        rw [div_mul_div_comm, one_mul, Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
      have hs2 : s * s = (1 / 2 : ℂ) := by dsimp only [s]; rw [← Complex.ofReal_mul, hr]; norm_num
      rw [show s * s * s * s = (s * s) * (s * s) by ring, hs2]; norm_num
    have hs_st : star s = s := by dsimp only [s]; simp
    have hsh := integral_mul_right_eq_self (μ := μG)
      (fun u : SUNGroup 3 => u.1 0 0 * u.1 0 0 * star (u.1 0 0) * star (u.1 0 0)) R
    have hexp : ∀ u : SUNGroup 3,
        (u * R).1 0 0 * (u * R).1 0 0 * star ((u * R).1 0 0) * star ((u * R).1 0 0) =
        (1 / 4 : ℂ) * ∑ p : Fin 2 × Fin 2 × Fin 2 × Fin 2,
          (u.1 0 ⟨p.1.val, Nat.lt_trans p.1.isLt (by decide)⟩ * u.1 0 ⟨p.2.1.val, Nat.lt_trans p.2.1.isLt (by decide)⟩ *
           star (u.1 0 ⟨p.2.2.1.val, Nat.lt_trans p.2.2.1.isLt (by decide)⟩) * star (u.1 0 ⟨p.2.2.2.val, Nat.lt_trans p.2.2.2.isLt (by decide)⟩)) := by
      intro u
      have hent : (u.1 * R.1) 0 0 = s * (u.1 0 0 + u.1 0 1) := by
        rw [Matrix.mul_apply, hR, Fin.sum_univ_three]; dsimp only [s]; simp; ring
      change (u.1 * R.1) 0 0 * (u.1 * R.1) 0 0 * star ((u.1 * R.1) 0 0) * star ((u.1 * R.1) 0 0) = _
      rw [hent, star_mul', star_add, hs_st]
      have hsum_exp : ∑ p : Fin 2 × Fin 2 × Fin 2 × Fin 2,
          (u.1 0 ⟨p.1.val, Nat.lt_trans p.1.isLt (by decide)⟩ * u.1 0 ⟨p.2.1.val, Nat.lt_trans p.2.1.isLt (by decide)⟩ *
           star (u.1 0 ⟨p.2.2.1.val, Nat.lt_trans p.2.2.1.isLt (by decide)⟩) * star (u.1 0 ⟨p.2.2.2.val, Nat.lt_trans p.2.2.2.isLt (by decide)⟩)) =
          (u.1 0 0 + u.1 0 1) * (u.1 0 0 + u.1 0 1) *
            (star (u.1 0 0) + star (u.1 0 1)) * (star (u.1 0 0) + star (u.1 0 1)) := by
        rw [Fintype.sum_prod_type]
        simp_rw [Fintype.sum_prod_type, Fin.sum_univ_two]
        have heq0 : (⟨(0 : Fin 2).val, Nat.lt_trans (0 : Fin 2).isLt (by decide)⟩ : Fin 3) = 0 := rfl
        have heq1 : (⟨(1 : Fin 2).val, Nat.lt_trans (1 : Fin 2).isLt (by decide)⟩ : Fin 3) = 1 := rfl
        simp only [heq0, heq1]
        ring
      rw [hsum_exp]
      have hlhs : s * (u.1 0 0 + u.1 0 1) * (s * (u.1 0 0 + u.1 0 1)) *
            (s * (star (u.1 0 0) + star (u.1 0 1))) * (s * (star (u.1 0 0) + star (u.1 0 1))) =
          (s * s * s * s) * ((u.1 0 0 + u.1 0 1) * (u.1 0 0 + u.1 0 1) *
            (star (u.1 0 0) + star (u.1 0 1)) * (star (u.1 0 0) + star (u.1 0 1))) := by ring
      rw [hlhs, hs4]
    have heq_sum : A = (1 / 4 : ℂ) * (2 * A + 4 * Bc) := by
      have h1 : A = ∫ u : SUNGroup 3, (u * R).1 0 0 * (u * R).1 0 0 * star ((u * R).1 0 0) * star ((u * R).1 0 0) ∂μG := hsh.symm
      calc A = ∫ u : SUNGroup 3, (u * R).1 0 0 * (u * R).1 0 0 * star ((u * R).1 0 0) * star ((u * R).1 0 0) ∂μG := h1
        _ = (1 / 4 : ℂ) * (2 * A + 4 * Bc) := by
          rw [integral_congr_ae (Filter.Eventually.of_forall hexp), integral_const_mul]
          refine congrArg ((1 / 4 : ℂ) * ·) ?_
          let g : (Fin 2 × Fin 2 × Fin 2 × Fin 2) → SUNGroup 3 → ℂ := fun p u =>
            u.1 0 ⟨p.1.val, Nat.lt_trans p.1.isLt (by decide)⟩ * u.1 0 ⟨p.2.1.val, Nat.lt_trans p.2.1.isLt (by decide)⟩ *
            star (u.1 0 ⟨p.2.2.1.val, Nat.lt_trans p.2.2.1.isLt (by decide)⟩) * star (u.1 0 ⟨p.2.2.2.val, Nat.lt_trans p.2.2.2.isLt (by decide)⟩)
          have hgi : ∀ p ∈ (Finset.univ : Finset (Fin 2 × Fin 2 × Fin 2 × Fin 2)), Integrable (g p) μG :=
            fun p _ => hIntC _ (hcont4 _ _ _ _ _ _ _ _)
          have hsum_eq : ∫ u : SUNGroup 3, ∑ p, g p u ∂μG =
              ∑ p : Fin 2 × Fin 2 × Fin 2 × Fin 2,
                M4 0 ⟨p.1.val, Nat.lt_trans p.1.isLt (by decide)⟩ 0 ⟨p.2.1.val, Nat.lt_trans p.2.1.isLt (by decide)⟩
                   0 ⟨p.2.2.1.val, Nat.lt_trans p.2.2.1.isLt (by decide)⟩ 0 ⟨p.2.2.2.val, Nat.lt_trans p.2.2.2.isLt (by decide)⟩ :=
            integral_finsetSum Finset.univ hgi
          rw [hsum_eq, Fintype.sum_prod_type]
          simp_rw [Fintype.sum_prod_type, Fin.sum_univ_two]
          have heq0 : (⟨(0 : Fin 2).val, Nat.lt_trans (0 : Fin 2).isLt (by decide)⟩ : Fin 3) = 0 := rfl
          have heq1 : (⟨(1 : Fin 2).val, Nat.lt_trans (1 : Fin 2).isLt (by decide)⟩ : Fin 3) = 1 := rfl
          simp only [heq0, heq1]
          have h0000 : M4 0 0 0 0 0 0 0 0 = A := rfl
          have h1111 : M4 0 1 0 1 0 1 0 1 = A := hA_eq 0 1
          have h0101 : M4 0 0 0 1 0 0 0 1 = Bc := rfl
          have h1010 : M4 0 1 0 0 0 1 0 0 = Bc := hBc_eq 0 1 0 (by decide)
          have h0110 : M4 0 0 0 1 0 1 0 0 = Bc := by
            dsimp only [M4, Bc]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
          have h1001 : M4 0 1 0 0 0 0 0 1 = Bc := by
            dsimp only [M4, Bc]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
          have hv : ∀ b1 b2 d1 d2 : Fin 3, ¬ ((b1 = d1 ∧ b2 = d2) ∨ (b1 = d2 ∧ b2 = d1)) →
              M4 0 b1 0 b2 0 d1 0 d2 = 0 := fun b1 b2 d1 d2 h => hvan_col 0 b1 0 b2 0 d1 0 d2 h
          rw [h0000, h1111, h0101, h1010, h0110, h1001,
              hv 0 0 0 1 (by decide), hv 0 0 1 0 (by decide), hv 0 0 1 1 (by decide),
              hv 0 1 0 0 (by decide), hv 0 1 1 1 (by decide), hv 1 0 0 0 (by decide),
              hv 1 0 1 1 (by decide), hv 1 1 0 0 (by decide), hv 1 1 0 1 (by decide),
              hv 1 1 1 0 (by decide)]
          ring
    have hhalf : (1 / 2 : ℂ) * A = Bc := by
      have hsub : A - (1 / 2 : ℂ) * A = (1 / 4 : ℂ) * (2 * A + 4 * Bc) - (1 / 2 : ℂ) * A :=
        congrArg (fun x => x - (1 / 2 : ℂ) * A) heq_sum
      calc (1 / 2 : ℂ) * A = A - (1 / 2 : ℂ) * A := by ring
        _ = (1 / 4 : ℂ) * (2 * A + 4 * Bc) - (1 / 2 : ℂ) * A := hsub
        _ = Bc := by ring
    exact (show A = 2 * ((1 / 2 : ℂ) * A) from by ring).trans (congrArg (2 * ·) hhalf)
  -- Key step 2: Unitarity sums pin A = 1/6, Br = Bc = 1/12, Cc = 1/8, Dd = -1/24
  have hrow_unit : ∀ (u : SUNGroup 3) (r s : Fin 3),
      ∑ j : Fin 3, u.1 r j * star (u.1 s j) = if r = s then 1 else 0 := fun u r s => by
    have hu : u.1 * star u.1 = 1 :=
      Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp u.2).1
    have h := congrFun (congrFun hu r) s
    simpa [Matrix.mul_apply, Matrix.star_apply, Matrix.one_apply] using h
  have hschur00 : ∫ u : SUNGroup 3, u.1 0 0 * star (u.1 0 0) ∂μG = (1 / 3 : ℂ) := by
    simpa using su3_haar_mean_char_zero_and_second_moment_le_one_sixth.2.2.1 0 0 0 0
  have hsum1 : A + 2 * Bc = (1 / 3 : ℂ) := by
    have hpt : ∀ u : SUNGroup 3,
        u.1 0 0 * u.1 0 0 * star (u.1 0 0) * star (u.1 0 0) +
        u.1 0 0 * u.1 0 1 * star (u.1 0 0) * star (u.1 0 1) +
        u.1 0 0 * u.1 0 2 * star (u.1 0 0) * star (u.1 0 2) =
        u.1 0 0 * star (u.1 0 0) := fun u => by
      have hu := hrow_unit u 0 0; rw [Fin.sum_univ_three] at hu; simp only [ite_true] at hu
      calc _ = (u.1 0 0 * star (u.1 0 0)) *
            (u.1 0 0 * star (u.1 0 0) + u.1 0 1 * star (u.1 0 1) + u.1 0 2 * star (u.1 0 2)) := by ring
        _ = _ := by rw [hu, mul_one]
    have hi := fun c : Fin 3 => hIntC _ (hcont4 0 0 0 c 0 0 0 c)
    have hsum_int : M4 0 0 0 0 0 0 0 0 + M4 0 0 0 1 0 0 0 1 + M4 0 0 0 2 0 0 0 2 = (1 / 3 : ℂ) := by
      dsimp only [M4]
      have h01 : Integrable (fun u : SUNGroup 3 =>
          u.1 0 0 * u.1 0 0 * star (u.1 0 0) * star (u.1 0 0) +
          u.1 0 0 * u.1 0 1 * star (u.1 0 0) * star (u.1 0 1)) μG :=
        hIntC _ ((hcont4 0 0 0 0 0 0 0 0).add (hcont4 0 0 0 1 0 0 0 1))
      rw [← integral_add (hi 0) (hi 1),
          ← integral_add (f := fun u : SUNGroup 3 =>
              u.1 0 0 * u.1 0 0 * star (u.1 0 0) * star (u.1 0 0) +
              u.1 0 0 * u.1 0 1 * star (u.1 0 0) * star (u.1 0 1)) h01 (hi 2),
          integral_congr_ae (Filter.Eventually.of_forall hpt), hschur00]
    rw [show M4 0 0 0 2 0 0 0 2 = Bc from hBc_eq 0 0 2 (by decide)] at hsum_int
    dsimp only [A, Bc] at hsum_int ⊢; linear_combination hsum_int
  have hBc_val : Bc = (1 / 12 : ℂ) := by linear_combination (hsum1 - hA_eq_2Bc) / 4
  have hA_val : A = (1 / 6 : ℂ) := by linear_combination hA_eq_2Bc + 2 * hBc_val
  have hBr_val : Br = (1 / 12 : ℂ) := by linear_combination (hA_val - hA_eq_2Br) / 2
  have hCc_eq : ∀ r1 r2 c1 c2 : Fin 3, r1 ≠ r2 → c1 ≠ c2 → M4 r1 c1 r2 c2 r1 c1 r2 c2 = Cc := by
    have hcs12 : ∀ r1 r2 b1 b2 : Fin 3, M4 r1 (sw12 b1) r2 (sw12 b2) r1 (sw12 b1) r2 (sw12 b2) = M4 r1 b1 r2 b2 r1 b1 r2 b2 :=
      fun r1 r2 b1 b2 => hcol_sw12 r1 r2 r1 r2 b1 b2 b1 b2 (Or.inl ⟨rfl, rfl⟩)
    have hcs01 : ∀ r1 r2 b1 b2 : Fin 3, M4 r1 (sw01 b1) r2 (sw01 b2) r1 (sw01 b1) r2 (sw01 b2) = M4 r1 b1 r2 b2 r1 b1 r2 b2 :=
      fun r1 r2 b1 b2 => hcol_sw01 r1 r2 r1 r2 b1 b2 b1 b2 (Or.inl ⟨rfl, rfl⟩)
    have hrs12 : ∀ a1 a2 c1 c2 : Fin 3, M4 (sw12 a1) c1 (sw12 a2) c2 (sw12 a1) c1 (sw12 a2) c2 = M4 a1 c1 a2 c2 a1 c1 a2 c2 :=
      fun a1 a2 c1 c2 => hrow_sw12 a1 a2 a1 a2 c1 c2 c1 c2 (Or.inl ⟨rfl, rfl⟩)
    have hrs01 : ∀ a1 a2 c1 c2 : Fin 3, M4 (sw01 a1) c1 (sw01 a2) c2 (sw01 a1) c1 (sw01 a2) c2 = M4 a1 c1 a2 c2 a1 c1 a2 c2 :=
      fun a1 a2 c1 c2 => hrow_sw01 a1 a2 a1 a2 c1 c2 c1 c2 (Or.inl ⟨rfl, rfl⟩)
    have hstep_c : ∀ r1 r2 c1 c2 : Fin 3, r1 ≠ r2 → c1 ≠ c2 →
        M4 r1 c1 r2 c2 r1 c1 r2 c2 = M4 r1 0 r2 1 r1 0 r2 1 := by
      intro r1 r2 c1 c2 _ hc
      fin_cases c1 <;> fin_cases c2
      · exact absurd rfl hc
      · rfl
      · exact hcs12 r1 r2 0 1
      · exact hcs01 r1 r2 0 1
      · exact absurd rfl hc
      · exact (hcs12 r1 r2 2 1).trans ((hcs01 r1 r2 2 0).trans ((hcs12 r1 r2 1 0).trans (hcs01 r1 r2 0 1)))
      · exact (hcs12 r1 r2 1 0).trans (hcs01 r1 r2 0 1)
      · exact (hcs01 r1 r2 2 0).trans ((hcs12 r1 r2 1 0).trans (hcs01 r1 r2 0 1))
      · exact absurd rfl hc
    intro r1 r2 c1 c2 hr hc; rw [hstep_c r1 r2 c1 c2 hr hc]
    fin_cases r1 <;> fin_cases r2
    · exact absurd rfl hr
    · rfl
    · exact hrs12 0 1 0 1
    · exact hrs01 0 1 0 1
    · exact absurd rfl hr
    · exact (hrs12 2 1 0 1).trans ((hrs01 2 0 0 1).trans ((hrs12 1 0 0 1).trans (hrs01 0 1 0 1)))
    · exact (hrs12 1 0 0 1).trans (hrs01 0 1 0 1)
    · exact (hrs01 2 0 0 1).trans ((hrs12 1 0 0 1).trans (hrs01 0 1 0 1))
    · exact absurd rfl hr
  have hsum2 : Br + 2 * Cc = (1 / 3 : ℂ) := by
    have hpt : ∀ u : SUNGroup 3,
        u.1 0 0 * u.1 1 0 * star (u.1 0 0) * star (u.1 1 0) +
        u.1 0 0 * u.1 1 1 * star (u.1 0 0) * star (u.1 1 1) +
        u.1 0 0 * u.1 1 2 * star (u.1 0 0) * star (u.1 1 2) =
        u.1 0 0 * star (u.1 0 0) := fun u => by
      have hu := hrow_unit u 1 1; rw [Fin.sum_univ_three] at hu; simp only [ite_true] at hu
      calc _ = (u.1 0 0 * star (u.1 0 0)) *
            (u.1 1 0 * star (u.1 1 0) + u.1 1 1 * star (u.1 1 1) + u.1 1 2 * star (u.1 1 2)) := by ring
        _ = _ := by rw [hu, mul_one]
    have hi := fun c : Fin 3 => hIntC _ (hcont4 0 0 1 c 0 0 1 c)
    have h01 : Integrable (fun u : SUNGroup 3 =>
        u.1 0 0 * u.1 1 0 * star (u.1 0 0) * star (u.1 1 0) +
        u.1 0 0 * u.1 1 1 * star (u.1 0 0) * star (u.1 1 1)) μG :=
      hIntC _ ((hcont4 0 0 1 0 0 0 1 0).add (hcont4 0 0 1 1 0 0 1 1))
    have hsum_int : M4 0 0 1 0 0 0 1 0 + M4 0 0 1 1 0 0 1 1 + M4 0 0 1 2 0 0 1 2 = (1 / 3 : ℂ) := by
      dsimp only [M4]
      rw [← integral_add (hi 0) (hi 1),
          ← integral_add (f := fun u : SUNGroup 3 =>
              u.1 0 0 * u.1 1 0 * star (u.1 0 0) * star (u.1 1 0) +
              u.1 0 0 * u.1 1 1 * star (u.1 0 0) * star (u.1 1 1)) h01 (hi 2),
          integral_congr_ae (Filter.Eventually.of_forall hpt), hschur00]
    rw [show M4 0 0 1 2 0 0 1 2 = Cc from hCc_eq 0 1 0 2 (by decide) (by decide)] at hsum_int
    dsimp only [Br, Cc] at hsum_int ⊢; linear_combination hsum_int
  have hCc_val : Cc = (1 / 8 : ℂ) := by linear_combination (hsum2 - hBr_val) / 2
  have hDd_eq : ∀ r1 r2 c1 c2 : Fin 3, r1 ≠ r2 → c1 ≠ c2 → M4 r1 c1 r2 c2 r1 c2 r2 c1 = Dd := by
    have hcd12 : ∀ r1 r2 b1 b2 : Fin 3, M4 r1 (sw12 b1) r2 (sw12 b2) r1 (sw12 b2) r2 (sw12 b1) = M4 r1 b1 r2 b2 r1 b2 r2 b1 :=
      fun r1 r2 b1 b2 => hcol_sw12 r1 r2 r1 r2 b1 b2 b2 b1 (Or.inr ⟨rfl, rfl⟩)
    have hcd01 : ∀ r1 r2 b1 b2 : Fin 3, M4 r1 (sw01 b1) r2 (sw01 b2) r1 (sw01 b2) r2 (sw01 b1) = M4 r1 b1 r2 b2 r1 b2 r2 b1 :=
      fun r1 r2 b1 b2 => hcol_sw01 r1 r2 r1 r2 b1 b2 b2 b1 (Or.inr ⟨rfl, rfl⟩)
    have hrd12 : ∀ a1 a2 c1 c2 : Fin 3, M4 (sw12 a1) c1 (sw12 a2) c2 (sw12 a1) c2 (sw12 a2) c1 = M4 a1 c1 a2 c2 a1 c2 a2 c1 :=
      fun a1 a2 c1 c2 => hrow_sw12 a1 a2 a1 a2 c1 c2 c2 c1 (Or.inl ⟨rfl, rfl⟩)
    have hrd01 : ∀ a1 a2 c1 c2 : Fin 3, M4 (sw01 a1) c1 (sw01 a2) c2 (sw01 a1) c2 (sw01 a2) c1 = M4 a1 c1 a2 c2 a1 c2 a2 c1 :=
      fun a1 a2 c1 c2 => hrow_sw01 a1 a2 a1 a2 c1 c2 c2 c1 (Or.inl ⟨rfl, rfl⟩)
    have hstep_c : ∀ r1 r2 c1 c2 : Fin 3, r1 ≠ r2 → c1 ≠ c2 →
        M4 r1 c1 r2 c2 r1 c2 r2 c1 = M4 r1 0 r2 1 r1 1 r2 0 := by
      intro r1 r2 c1 c2 _ hc
      fin_cases c1 <;> fin_cases c2
      · exact absurd rfl hc
      · rfl
      · exact hcd12 r1 r2 0 1
      · exact hcd01 r1 r2 0 1
      · exact absurd rfl hc
      · exact (hcd12 r1 r2 2 1).trans ((hcd01 r1 r2 2 0).trans ((hcd12 r1 r2 1 0).trans (hcd01 r1 r2 0 1)))
      · exact (hcd12 r1 r2 1 0).trans (hcd01 r1 r2 0 1)
      · exact (hcd01 r1 r2 2 0).trans ((hcd12 r1 r2 1 0).trans (hcd01 r1 r2 0 1))
      · exact absurd rfl hc
    intro r1 r2 c1 c2 hr hc; rw [hstep_c r1 r2 c1 c2 hr hc]
    fin_cases r1 <;> fin_cases r2
    · exact absurd rfl hr
    · rfl
    · exact hrd12 0 1 0 1
    · exact hrd01 0 1 0 1
    · exact absurd rfl hr
    · exact (hrd12 2 1 0 1).trans ((hrd01 2 0 0 1).trans ((hrd12 1 0 0 1).trans (hrd01 0 1 0 1)))
    · exact (hrd12 1 0 0 1).trans (hrd01 0 1 0 1)
    · exact (hrd01 2 0 0 1).trans ((hrd12 1 0 0 1).trans (hrd01 0 1 0 1))
    · exact absurd rfl hr
  have hsum3 : Br + 2 * Dd = 0 := by
    have hpt : ∀ u : SUNGroup 3,
        u.1 0 0 * u.1 1 0 * star (u.1 0 0) * star (u.1 1 0) +
        u.1 0 0 * u.1 1 1 * star (u.1 0 1) * star (u.1 1 0) +
        u.1 0 0 * u.1 1 2 * star (u.1 0 2) * star (u.1 1 0) = 0 := fun u => by
      have hu := hrow_unit u 1 0; rw [Fin.sum_univ_three] at hu
      simp only [show ¬ ((1 : Fin 3) = 0) by decide, ite_false] at hu
      calc _ = (u.1 0 0 * star (u.1 1 0)) *
            (u.1 1 0 * star (u.1 0 0) + u.1 1 1 * star (u.1 0 1) + u.1 1 2 * star (u.1 0 2)) := by ring
        _ = 0 := by rw [hu, mul_zero]
    have hi := fun c : Fin 3 => hIntC _ (hcont4 0 0 1 c 0 c 1 0)
    have hsum_int : M4 0 0 1 0 0 0 1 0 + M4 0 0 1 1 0 1 1 0 + M4 0 0 1 2 0 2 1 0 = 0 := by
      dsimp only [M4]
      have h01 : Integrable (fun u : SUNGroup 3 =>
          u.1 0 0 * u.1 1 0 * star (u.1 0 0) * star (u.1 1 0) +
          u.1 0 0 * u.1 1 1 * star (u.1 0 1) * star (u.1 1 0)) μG :=
        hIntC _ ((hcont4 0 0 1 0 0 0 1 0).add (hcont4 0 0 1 1 0 1 1 0))
      rw [← integral_add (hi 0) (hi 1),
          ← integral_add (f := fun u : SUNGroup 3 =>
              u.1 0 0 * u.1 1 0 * star (u.1 0 0) * star (u.1 1 0) +
              u.1 0 0 * u.1 1 1 * star (u.1 0 1) * star (u.1 1 0)) h01 (hi 2),
          integral_congr_ae (Filter.Eventually.of_forall hpt)]; simp
    rw [show M4 0 0 1 2 0 2 1 0 = Dd from hDd_eq 0 1 0 2 (by decide) (by decide)] at hsum_int
    dsimp only [Br, Dd] at hsum_int ⊢; linear_combination hsum_int
  have hDd_val : Dd = -(1 / 24 : ℂ) := by linear_combination (hsum3 - hBr_val) / 2
  -- Assemble all cases of (i1, j1, i2, j2, k1, l1, k2, l2)
  change M4 i1 j1 i2 j2 k1 l1 k2 l2 = _
  by_cases hrow : (i1 = k1 ∧ i2 = k2) ∨ (i1 = k2 ∧ i2 = k1)
  · by_cases hcol : (j1 = l1 ∧ j2 = l2) ∨ (j1 = l2 ∧ j2 = l1)
    · -- Swap k/l to normalize to i1 = k1 ∧ i2 = k2 (without changing integral or RHS!)
      have hM_swap_kl : M4 i1 j1 i2 j2 k1 l1 k2 l2 = M4 i1 j1 i2 j2 k2 l2 k1 l1 := by
        dsimp only [M4]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
      by_cases hi_eq : i1 = i2
      · subst i2
        have hk1 : k1 = i1 := by rcases hrow with ⟨h, _⟩ | ⟨_, h⟩ <;> exact h.symm
        have hk2 : k2 = i1 := by rcases hrow with ⟨_, h⟩ | ⟨h, _⟩ <;> exact h.symm
        subst k1; subst k2
        by_cases hj_eq : j1 = j2
        · subst j2
          have hl1 : l1 = j1 := by rcases hcol with ⟨h, _⟩ | ⟨_, h⟩ <;> exact h.symm
          have hl2 : l2 = j1 := by rcases hcol with ⟨_, h⟩ | ⟨h, _⟩ <;> exact h.symm
          subst l1; subst l2
          simp [hA_eq i1 j1, hA_val]; norm_num
        · rcases hcol with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
          · simp [hj_eq, Ne.symm hj_eq, hBc_eq i1 j1 j2 hj_eq, hBc_val]; norm_num
          · have hsw : M4 i1 j1 i1 j2 i1 j2 i1 j1 = M4 i1 j1 i1 j2 i1 j1 i1 j2 := by
              dsimp only [M4]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
            rw [hsw]; simp [hj_eq, Ne.symm hj_eq, hBc_eq i1 j1 j2 hj_eq, hBc_val]; norm_num
      · by_cases hj_eq : j1 = j2
        · subst j2
          have hl1 : l1 = j1 := by rcases hcol with ⟨h, _⟩ | ⟨_, h⟩ <;> exact h.symm
          have hl2 : l2 = j1 := by rcases hcol with ⟨_, h⟩ | ⟨h, _⟩ <;> exact h.symm
          subst l1; subst l2
          rcases hrow with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
          · simp [hi_eq, Ne.symm hi_eq, hBr_eq i1 i2 j1 hi_eq, hBr_val]; norm_num
          · have hsw : M4 i1 j1 i2 j1 i2 j1 i1 j1 = M4 i1 j1 i2 j1 i1 j1 i2 j1 := by
              dsimp only [M4]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by ring)
            rw [hsw]; simp [hi_eq, Ne.symm hi_eq, hBr_eq i1 i2 j1 hi_eq, hBr_val]; norm_num
        · rcases hrow with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> rcases hcol with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
          · simp [hi_eq, hj_eq, Ne.symm hi_eq, Ne.symm hj_eq, hCc_eq i1 i2 j1 j2 hi_eq hj_eq, hCc_val]
          · simp [hi_eq, hj_eq, Ne.symm hi_eq, Ne.symm hj_eq, hDd_eq i1 i2 j1 j2 hi_eq hj_eq, hDd_val]
          · rw [hM_swap_kl]
            simp [hi_eq, hj_eq, Ne.symm hi_eq, Ne.symm hj_eq, hDd_eq i1 i2 j1 j2 hi_eq hj_eq, hDd_val]
          · rw [hM_swap_kl]
            simp [hi_eq, hj_eq, Ne.symm hi_eq, Ne.symm hj_eq, hCc_eq i1 i2 j1 j2 hi_eq hj_eq, hCc_val]
    · have hv := hvan_col i1 j1 i2 j2 k1 l1 k2 l2 hcol
      change ∫ u : SUNGroup 3, u.1 i1 j1 * u.1 i2 j2 * star (u.1 k1 l1) * star (u.1 k2 l2) ∂μG = _
      rw [hv]
      have h1f : ¬ (i1 = k1 ∧ i2 = k2 ∧ j1 = l1 ∧ j2 = l2) := fun h => hcol (Or.inl ⟨h.2.2.1, h.2.2.2⟩)
      have h2f : ¬ (i1 = k2 ∧ i2 = k1 ∧ j1 = l2 ∧ j2 = l1) := fun h => hcol (Or.inr ⟨h.2.2.1, h.2.2.2⟩)
      have h3f : ¬ (i1 = k1 ∧ i2 = k2 ∧ j1 = l2 ∧ j2 = l1) := fun h => hcol (Or.inr ⟨h.2.2.1, h.2.2.2⟩)
      have h4f : ¬ (i1 = k2 ∧ i2 = k1 ∧ j1 = l1 ∧ j2 = l2) := fun h => hcol (Or.inl ⟨h.2.2.1, h.2.2.2⟩)
      simp [h1f, h2f, h3f, h4f]
  · have hv := hvan_row i1 j1 i2 j2 k1 l1 k2 l2 hrow
    change ∫ u : SUNGroup 3, u.1 i1 j1 * u.1 i2 j2 * star (u.1 k1 l1) * star (u.1 k2 l2) ∂μG = _
    rw [hv]
    have h1f : ¬ (i1 = k1 ∧ i2 = k2 ∧ j1 = l1 ∧ j2 = l2) := fun h => hrow (Or.inl ⟨h.1, h.2.1⟩)
    have h2f : ¬ (i1 = k2 ∧ i2 = k1 ∧ j1 = l2 ∧ j2 = l1) := fun h => hrow (Or.inr ⟨h.1, h.2.1⟩)
    have h3f : ¬ (i1 = k1 ∧ i2 = k2 ∧ j1 = l2 ∧ j2 = l1) := fun h => hrow (Or.inl ⟨h.1, h.2.1⟩)
    have h4f : ¬ (i1 = k2 ∧ i2 = k1 ∧ j1 = l1 ∧ j2 = l2) := fun h => hrow (Or.inr ⟨h.1, h.2.1⟩)
    simp [h1f, h2f, h3f, h4f]

private theorem sum_ite_pair_eq_f169 {α β : Type*} [Fintype α] [Fintype β] [DecidableEq α] [DecidableEq β]
    (a₀ : α) (b₀ : β) (f : α → β → ℂ) :
    ∑ a : α, ∑ b : β, (if a = a₀ ∧ b = b₀ then f a b else 0) = f a₀ b₀ := by
  have h1 : ∀ a : α, ∑ b : β, (if a = a₀ ∧ b = b₀ then f a b else 0) =
      if a = a₀ then f a b₀ else 0 := fun a => by
    by_cases ha : a = a₀
    · simp only [ha, true_and, ite_true, Finset.sum_ite_eq', Finset.mem_univ]
    · simp only [ha, false_and, ite_false, Finset.sum_const_zero]
  simp_rw [h1, Finset.sum_ite_eq', Finset.mem_univ, ite_true]

private theorem su3_wg_s3_s4_f169 (A : Matrix (Fin 3) (Fin 3) ℂ) :
    let idx := Fin 3 × Fin 3
    let M : Matrix (Fin 3) (Fin 3) ℂ := A * star A
    let coef : idx × idx × idx × idx → ℂ := fun p =>
      A p.1.2 p.1.1 * A p.2.1.2 p.2.1.1 * star (A p.2.2.1.2 p.2.2.1.1) * star (A p.2.2.2.2 p.2.2.2.1)
    (∑ p : idx × idx × idx × idx,
      coef p * (if p.1.1 = p.2.2.1.1 ∧ p.2.1.1 = p.2.2.2.1 ∧ p.1.2 = p.2.2.2.2 ∧ p.2.1.2 = p.2.2.1.2 then 1 else 0) =
      Matrix.trace (M * M)) ∧
    (∑ p : idx × idx × idx × idx,
      coef p * (if p.1.1 = p.2.2.2.1 ∧ p.2.1.1 = p.2.2.1.1 ∧ p.1.2 = p.2.2.1.2 ∧ p.2.1.2 = p.2.2.2.2 then 1 else 0) =
      Matrix.trace (M * M)) := by
  intro idx M coef
  have hM_def : ∀ j l : Fin 3, M j l = ∑ i : Fin 3, A j i * star (A l i) := fun j l => by
    dsimp only [M]; rw [Matrix.mul_apply]; exact Finset.sum_congr rfl fun i _ => rfl
  have hsum_pair_eq : ∀ (g1 g2 : idx → idx → ℂ),
      (∀ q1 q2, g1 q1 q2 = g2 q1 q2) → ∑ q1 : idx, ∑ q2 : idx, g1 q1 q2 = ∑ q1 : idx, ∑ q2 : idx, g2 q1 q2 :=
    fun _ _ h => Finset.sum_congr rfl fun q1 _ => Finset.sum_congr rfl fun q2 _ => h q1 q2
  have hsplit : ∀ (f : idx × idx × idx × idx → ℂ),
      ∑ p : idx × idx × idx × idx, f p =
      ∑ q1 : idx, ∑ q2 : idx, ∑ q3 : idx, ∑ q4 : idx, f (q1, q2, q3, q4) := fun f => by
    simp only [Fintype.sum_prod_type]
  have hrhs : Matrix.trace (M * M) =
      ∑ j1 : Fin 3, ∑ j2 : Fin 3, ∑ i1 : Fin 3, ∑ i2 : Fin 3, A j1 i1 * star (A j2 i1) * (A j2 i2 * star (A j1 i2)) := by
    change ∑ j1 : Fin 3, ∑ j2 : Fin 3, M j1 j2 * M j2 j1 = _
    refine Finset.sum_congr rfl fun j1 _ => Finset.sum_congr rfl fun j2 _ => ?_
    rw [hM_def j1 j2, hM_def j2 j1, Finset.sum_mul]
    exact Finset.sum_congr rfl fun _ _ => Finset.mul_sum _ _ _
  have hperm_eq : ∀ (g : Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℂ),
      (∀ i1 j1 i2 j2, g i1 j1 i2 j2 = A j1 i1 * star (A j2 i1) * (A j2 i2 * star (A j1 i2))) →
      ∑ i1 : Fin 3, ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3, g i1 j1 i2 j2 = Matrix.trace (M * M) := by
    intro g hg
    rw [hrhs]
    calc ∑ i1 : Fin 3, ∑ j1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3, g i1 j1 i2 j2
        = ∑ j1 : Fin 3, ∑ i1 : Fin 3, ∑ i2 : Fin 3, ∑ j2 : Fin 3, g i1 j1 i2 j2 := Finset.sum_comm
      _ = ∑ j1 : Fin 3, ∑ i1 : Fin 3, ∑ j2 : Fin 3, ∑ i2 : Fin 3, g i1 j1 i2 j2 :=
          Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => Finset.sum_comm
      _ = ∑ j1 : Fin 3, ∑ j2 : Fin 3, ∑ i1 : Fin 3, ∑ i2 : Fin 3, g i1 j1 i2 j2 :=
          Finset.sum_congr rfl fun _ _ => Finset.sum_comm
      _ = _ := Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ =>
          Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => hg _ _ _ _
  constructor
  · rw [hsplit]
    have hstep : ∑ q1 : idx, ∑ q2 : idx, ∑ q3 : idx, ∑ q4 : idx,
        coef (q1, q2, q3, q4) * (if q1.1 = q3.1 ∧ q2.1 = q4.1 ∧ q1.2 = q4.2 ∧ q2.2 = q3.2 then 1 else 0) =
        ∑ q1 : idx, ∑ q2 : idx, A q1.2 q1.1 * A q2.2 q2.1 * star (A q2.2 q1.1) * star (A q1.2 q2.1) :=
      hsum_pair_eq _ _ fun q1 q2 => by
        have hq : ∀ q3 q4 : idx,
            coef (q1, q2, q3, q4) * (if q1.1 = q3.1 ∧ q2.1 = q4.1 ∧ q1.2 = q4.2 ∧ q2.2 = q3.2 then 1 else 0) =
            if q3 = (q1.1, q2.2) ∧ q4 = (q2.1, q1.2) then coef (q1, q2, q3, q4) else 0 := fun q3 q4 => by
          have hiff : (q1.1 = q3.1 ∧ q2.1 = q4.1 ∧ q1.2 = q4.2 ∧ q2.2 = q3.2) ↔
              (q3 = (q1.1, q2.2) ∧ q4 = (q2.1, q1.2)) :=
            ⟨fun ⟨a, b, c, d⟩ => ⟨Prod.ext a.symm d.symm, Prod.ext b.symm c.symm⟩,
             fun ⟨h3, h4⟩ => ⟨(congrArg Prod.fst h3).symm, (congrArg Prod.fst h4).symm,
               (congrArg Prod.snd h4).symm, (congrArg Prod.snd h3).symm⟩⟩
          rw [mul_ite, mul_one, mul_zero]; exact if_congr hiff rfl rfl
        exact (hsum_pair_eq _ _ hq).trans (sum_ite_pair_eq_f169 (q1.1, q2.2) (q2.1, q1.2) (fun q3 q4 => coef (q1, q2, q3, q4)))
    rw [hstep]
    exact ((Finset.sum_congr rfl fun _ _ => Fintype.sum_prod_type _).trans (Fintype.sum_prod_type _)).trans
      (hperm_eq (fun i1 j1 i2 j2 => A j1 i1 * A j2 i2 * star (A j2 i1) * star (A j1 i2)) (fun _ _ _ _ => by ring))
  · rw [hsplit]
    have hstep : ∑ q1 : idx, ∑ q2 : idx, ∑ q3 : idx, ∑ q4 : idx,
        coef (q1, q2, q3, q4) * (if q1.1 = q4.1 ∧ q2.1 = q3.1 ∧ q1.2 = q3.2 ∧ q2.2 = q4.2 then 1 else 0) =
        ∑ q1 : idx, ∑ q2 : idx, A q1.2 q1.1 * A q2.2 q2.1 * star (A q1.2 q2.1) * star (A q2.2 q1.1) :=
      hsum_pair_eq _ _ fun q1 q2 => by
        have hq : ∀ q3 q4 : idx,
            coef (q1, q2, q3, q4) * (if q1.1 = q4.1 ∧ q2.1 = q3.1 ∧ q1.2 = q3.2 ∧ q2.2 = q4.2 then 1 else 0) =
            if q3 = (q2.1, q1.2) ∧ q4 = (q1.1, q2.2) then coef (q1, q2, q3, q4) else 0 := fun q3 q4 => by
          have hiff : (q1.1 = q4.1 ∧ q2.1 = q3.1 ∧ q1.2 = q3.2 ∧ q2.2 = q4.2) ↔
              (q3 = (q2.1, q1.2) ∧ q4 = (q1.1, q2.2)) :=
            ⟨fun ⟨a, b, c, d⟩ => ⟨Prod.ext b.symm c.symm, Prod.ext a.symm d.symm⟩,
             fun ⟨h3, h4⟩ => ⟨(congrArg Prod.fst h4).symm, (congrArg Prod.fst h3).symm,
               (congrArg Prod.snd h3).symm, (congrArg Prod.snd h4).symm⟩⟩
          rw [mul_ite, mul_one, mul_zero]; exact if_congr hiff rfl rfl
        exact (hsum_pair_eq _ _ hq).trans (sum_ite_pair_eq_f169 (q2.1, q1.2) (q1.1, q2.2) (fun q3 q4 => coef (q1, q2, q3, q4)))
    rw [hstep]
    exact ((Finset.sum_congr rfl fun _ _ => Fintype.sum_prod_type _).trans (Fintype.sum_prod_type _)).trans
      (hperm_eq (fun i1 j1 i2 j2 => A j1 i1 * A j2 i2 * star (A j1 i2) * star (A j2 i1)) (fun _ _ _ _ => by ring))

private theorem su3_haar_re_tr_pow4_f169 (A : Matrix (Fin 3) (Fin 3) ℂ) :
    ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A)).re ^ 4
        ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) =
      (3 / 8 : ℝ) * ((1 / 4 : ℝ) * (Matrix.trace (A * star A)).re ^ 2 -
                     (1 / 12 : ℝ) * (Matrix.trace ((A * star A) * (A * star A))).re) := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hIntC : ∀ φ : SUNGroup 3 → ℂ, Continuous φ → Integrable φ μG := fun _ hφ =>
    hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have htr_c : Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * A)) := by
    change Continuous (fun u : SUNGroup 3 => ∑ i : Fin 3, ∑ j : Fin 3, u.1 i j * A j i)
    exact continuous_finsetSum Finset.univ fun i _ =>
      continuous_finsetSum Finset.univ fun j _ => (su3_entry_cont_f169 i j).mul continuous_const
  obtain ⟨Z, hZ_eq, hω_ne1, hω2_ne1⟩ := su3_center_omega_f169
  let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
  have hω3 : ω ^ 3 = 1 := by
    have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
    have hω2 : ω * ω = ⟨-(1 / 2 : ℝ), -(Real.sqrt 3 / 2)⟩ := by
      apply Complex.ext
      · simp only [ω, Complex.mul_re]; nlinarith [hsq3]
      · simp only [ω, Complex.mul_im]; ring
    rw [show ω ^ 3 = ω * (ω * ω) by ring, hω2]; apply Complex.ext
    · simp only [ω, Complex.mul_re, Complex.one_re]; nlinarith [hsq3]
    · simp only [ω, Complex.mul_im, Complex.one_im]; ring
  have hω_ns : ω * star ω = 1 := by
    have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
    apply Complex.ext
    · simp only [ω, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]; nlinarith [hsq3]
    · simp only [ω, Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]; ring
  have hz4_zero : ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 4 ∂μG = 0 := by
    have hsh := integral_mul_left_eq_self (μ := μG) (fun u : SUNGroup 3 => Matrix.trace (u.1 * A) ^ 4) Z
    have hmul : ∫ u : SUNGroup 3, Matrix.trace ((Z * u).1 * A) ^ 4 ∂μG =
        ω * ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 4 ∂μG := by
      rw [← integral_const_mul]; refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      change Matrix.trace ((Z.1 * u.1) * A) ^ 4 = ω * Matrix.trace (u.1 * A) ^ 4
      rw [hZ_eq, Matrix.smul_mul, one_mul, Matrix.smul_mul, Matrix.trace_smul, smul_eq_mul, mul_pow,
          show ω ^ 4 = ω * ω ^ 3 by ring, hω3, mul_one]
    have heq : (ω - 1) * ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 4 ∂μG = 0 := by
      calc _ = ω * ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 4 ∂μG -
            ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 4 ∂μG := by ring
        _ = 0 := by rw [← hmul, hsh, sub_self]
    exact (mul_eq_zero.mp heq).resolve_left (sub_ne_zero.mpr hω_ne1)
  have hz31_zero : ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A)) ∂μG = 0 := by
    have hsh := integral_mul_left_eq_self (μ := μG)
      (fun u : SUNGroup 3 => Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A))) Z
    have hmul : ∫ u : SUNGroup 3, Matrix.trace ((Z * u).1 * A) ^ 3 * star (Matrix.trace ((Z * u).1 * A)) ∂μG =
        ω ^ 2 * ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A)) ∂μG := by
      rw [← integral_const_mul]; refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      dsimp only
      have htz : Matrix.trace ((Z * u).1 * A) = ω * Matrix.trace (u.1 * A) := by
        change Matrix.trace ((Z.1 * u.1) * A) = _
        rw [hZ_eq, Matrix.smul_mul, one_mul, Matrix.smul_mul, Matrix.trace_smul, smul_eq_mul]
      rw [htz, mul_pow, star_mul', hω3, one_mul]
      calc Matrix.trace (u.1 * A) ^ 3 * (star ω * star (Matrix.trace (u.1 * A)))
          = (ω ^ 2 * (ω * star ω)) * (Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A))) := by
              rw [show ω ^ 2 * (ω * star ω) = ω ^ 3 * star ω by ring, hω3, one_mul]; ring
        _ = _ := by rw [hω_ns, mul_one]
    have heq : (ω ^ 2 - 1) * ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A)) ∂μG = 0 := by
      calc _ = ω ^ 2 * ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A)) ∂μG -
            ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A)) ∂μG := by ring
        _ = 0 := by rw [← hmul, hsh, sub_self]
    exact (mul_eq_zero.mp heq).resolve_left (sub_ne_zero.mpr hω2_ne1)
  -- Exact (2,2) moment of tr(u * A) via Weingarten (2,2)
  let M : Matrix (Fin 3) (Fin 3) ℂ := A * star A
  have hM_def : ∀ j l : Fin 3, M j l = ∑ i : Fin 3, A j i * star (A l i) := fun j l => by
    dsimp only [M]; rw [Matrix.mul_apply]; exact Finset.sum_congr rfl fun i _ => rfl
  have hnorm4 : ∫ u : SUNGroup 3,
      Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * star (Matrix.trace (u.1 * A)) ∂μG =
      (1 / 4 : ℂ) * Matrix.trace M ^ 2 - (1 / 12 : ℂ) * Matrix.trace (M * M) := by
    let idx := Fin 3 × Fin 3
    let coef : idx × idx × idx × idx → ℂ := fun p =>
      A p.1.2 p.1.1 * A p.2.1.2 p.2.1.1 * star (A p.2.2.1.2 p.2.2.1.1) * star (A p.2.2.2.2 p.2.2.2.1)
    let ent : idx × idx × idx × idx → SUNGroup 3 → ℂ := fun p u =>
      u.1 p.1.1 p.1.2 * u.1 p.2.1.1 p.2.1.2 * star (u.1 p.2.2.1.1 p.2.2.1.2) * star (u.1 p.2.2.2.1 p.2.2.2.2)
    have hexp : ∀ u : SUNGroup 3,
        Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * star (Matrix.trace (u.1 * A)) =
        ∑ p : idx × idx × idx × idx, coef p * ent p u := fun u => by
      have htr : Matrix.trace (u.1 * A) = ∑ q : idx, u.1 q.1 q.2 * A q.2 q.1 := by
        rw [Fintype.sum_prod_type]; simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply]
      have htrs : star (Matrix.trace (u.1 * A)) = ∑ q : idx, star (u.1 q.1 q.2) * star (A q.2 q.1) := by
        rw [htr, star_sum]; exact Finset.sum_congr rfl fun q _ => by rw [star_mul']
      have hmul4 : ∀ (f1 f2 f3 f4 : idx → ℂ),
          (∑ a, f1 a) * (∑ b, f2 b) * (∑ c, f3 c) * (∑ d, f4 d) =
          ∑ p : idx × idx × idx × idx, f1 p.1 * f2 p.2.1 * f3 p.2.2.1 * f4 p.2.2.2 := fun f1 f2 f3 f4 => by
        have h2 : ∀ (g1 g2 : idx → ℂ), (∑ a : idx, g1 a) * (∑ b : idx, g2 b) = ∑ a : idx, ∑ b : idx, g1 a * g2 b :=
          fun _ _ => by rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => Finset.mul_sum _ _ _
        rw [Fintype.sum_prod_type (f := fun p : idx × idx × idx × idx => f1 p.1 * f2 p.2.1 * f3 p.2.2.1 * f4 p.2.2.2)]
        have hsp : ∀ (a : idx),
            (∑ p : idx × idx × idx, f1 a * f2 p.1 * f3 p.2.1 * f4 p.2.2) =
            ∑ b : idx, ∑ c : idx, ∑ d : idx, f1 a * f2 b * f3 c * f4 d := fun a => by
          rw [Fintype.sum_prod_type (f := fun p : idx × idx × idx => f1 a * f2 p.1 * f3 p.2.1 * f4 p.2.2)]
          exact Finset.sum_congr rfl fun b _ =>
            Fintype.sum_prod_type (f := fun p : idx × idx => f1 a * f2 b * f3 p.1 * f4 p.2)
        simp_rw [hsp]
        rw [show (∑ a : idx, f1 a) * (∑ b : idx, f2 b) * (∑ c : idx, f3 c) * (∑ d : idx, f4 d) =
              (∑ a : idx, f1 a) * ((∑ b : idx, f2 b) * ((∑ c : idx, f3 c) * (∑ d : idx, f4 d))) by ring,
            Finset.sum_mul]
        refine Finset.sum_congr rfl fun a _ => ?_
        rw [← mul_assoc, mul_comm (f1 a) (∑ b : idx, f2 b), mul_assoc, Finset.sum_mul]
        refine Finset.sum_congr rfl fun b _ => ?_
        rw [show f2 b * (f1 a * ((∑ c : idx, f3 c) * ∑ d : idx, f4 d)) =
              (f1 a * f2 b) * ((∑ c : idx, f3 c) * ∑ d : idx, f4 d) by ring,
            h2 f3 f4, Finset.mul_sum]
        refine Finset.sum_congr rfl fun c _ => ?_
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun d _ => by ring
      rw [show Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * star (Matrix.trace (u.1 * A)) =
          (∑ q : idx, u.1 q.1 q.2 * A q.2 q.1) * (∑ q : idx, u.1 q.1 q.2 * A q.2 q.1) *
          (∑ q : idx, star (u.1 q.1 q.2) * star (A q.2 q.1)) * (∑ q : idx, star (u.1 q.1 q.2) * star (A q.2 q.1)) by
        rw [← htrs, ← htr]]
      rw [hmul4]
      exact Finset.sum_congr rfl fun p _ => by dsimp only [coef, ent]; ring
    rw [integral_congr_ae (Filter.Eventually.of_forall hexp)]
    rw [integral_finsetSum (μ := μG) (s := (Finset.univ : Finset (idx × idx × idx × idx)))
      (f := fun p u => coef p * ent p u)
      (fun p _ => hIntC _ (continuous_const.mul ((((su3_entry_cont_f169 _ _).mul (su3_entry_cont_f169 _ _)).mul
        (su3_entry_cont_f169 _ _).star).mul (su3_entry_cont_f169 _ _).star)))]
    have hterm_wg : ∑ p : idx × idx × idx × idx, ∫ u : SUNGroup 3, coef p * ent p u ∂μG =
        ∑ p : idx × idx × idx × idx, coef p *
          ((1 / 8 : ℂ) * ((if p.1.1 = p.2.2.1.1 ∧ p.2.1.1 = p.2.2.2.1 ∧ p.1.2 = p.2.2.1.2 ∧ p.2.1.2 = p.2.2.2.2 then 1 else 0) +
                          (if p.1.1 = p.2.2.2.1 ∧ p.2.1.1 = p.2.2.1.1 ∧ p.1.2 = p.2.2.2.2 ∧ p.2.1.2 = p.2.2.1.2 then 1 else 0)) -
           (1 / 24 : ℂ) * ((if p.1.1 = p.2.2.1.1 ∧ p.2.1.1 = p.2.2.2.1 ∧ p.1.2 = p.2.2.2.2 ∧ p.2.1.2 = p.2.2.1.2 then 1 else 0) +
                           (if p.1.1 = p.2.2.2.1 ∧ p.2.1.1 = p.2.2.1.1 ∧ p.1.2 = p.2.2.1.2 ∧ p.2.1.2 = p.2.2.2.2 then 1 else 0))) := by
      refine Finset.sum_congr rfl fun p _ => ?_
      rw [integral_const_mul]; congr 1
      exact su3_haar_weingarten22_f169 p.1.1 p.1.2 p.2.1.1 p.2.1.2 p.2.2.1.1 p.2.2.1.2 p.2.2.2.1 p.2.2.2.2
    rw [hterm_wg]
    -- Split into the 4 Kronecker delta sums!
    have hsplit : ∀ (f : idx × idx × idx × idx → ℂ),
        ∑ p : idx × idx × idx × idx, f p =
        ∑ q1 : idx, ∑ q2 : idx, ∑ q3 : idx, ∑ q4 : idx, f (q1, q2, q3, q4) := fun f => by
      simp only [Fintype.sum_prod_type]
    have hS1 : ∑ p : idx × idx × idx × idx,
        coef p * (if p.1.1 = p.2.2.1.1 ∧ p.2.1.1 = p.2.2.2.1 ∧ p.1.2 = p.2.2.1.2 ∧ p.2.1.2 = p.2.2.2.2 then 1 else 0) =
        Matrix.trace M ^ 2 := by
      rw [hsplit]
      have hstep : ∑ q1 : idx, ∑ q2 : idx, ∑ q3 : idx, ∑ q4 : idx,
          coef (q1, q2, q3, q4) * (if q1.1 = q3.1 ∧ q2.1 = q4.1 ∧ q1.2 = q3.2 ∧ q2.2 = q4.2 then 1 else 0) =
          ∑ q1 : idx, ∑ q2 : idx, A q1.2 q1.1 * A q2.2 q2.1 * star (A q1.2 q1.1) * star (A q2.2 q2.1) := by
        refine Finset.sum_congr rfl fun q1 _ => Finset.sum_congr rfl fun q2 _ => ?_
        have hq : ∀ q3 q4 : idx,
            (q1.1 = q3.1 ∧ q2.1 = q4.1 ∧ q1.2 = q3.2 ∧ q2.2 = q4.2) ↔ (q3 = q1 ∧ q4 = q2) :=
          fun q3 q4 => ⟨fun ⟨a, b, c, d⟩ => ⟨Prod.ext a.symm c.symm, Prod.ext b.symm d.symm⟩,
            fun ⟨h3, h4⟩ => ⟨(congrArg Prod.fst h3).symm, (congrArg Prod.fst h4).symm,
              (congrArg Prod.snd h3).symm, (congrArg Prod.snd h4).symm⟩⟩
        simp_rw [hq, coef, mul_ite, mul_one, mul_zero, ite_and]
        simp
      rw [hstep]
      have ht : Matrix.trace M = ∑ q : idx, A q.2 q.1 * star (A q.2 q.1) := by
        rw [Fintype.sum_prod_type]; simp only [Matrix.trace, Matrix.diag, hM_def]; exact Finset.sum_comm
      rw [sq, ht]; simp only [Finset.sum_mul, Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
    have hS2 : ∑ p : idx × idx × idx × idx,
        coef p * (if p.1.1 = p.2.2.2.1 ∧ p.2.1.1 = p.2.2.1.1 ∧ p.1.2 = p.2.2.2.2 ∧ p.2.1.2 = p.2.2.1.2 then 1 else 0) =
        Matrix.trace M ^ 2 := by
      rw [hsplit]
      have hstep : ∑ q1 : idx, ∑ q2 : idx, ∑ q3 : idx, ∑ q4 : idx,
          coef (q1, q2, q3, q4) * (if q1.1 = q4.1 ∧ q2.1 = q3.1 ∧ q1.2 = q4.2 ∧ q2.2 = q3.2 then 1 else 0) =
          ∑ q1 : idx, ∑ q2 : idx, A q1.2 q1.1 * A q2.2 q2.1 * star (A q2.2 q2.1) * star (A q1.2 q1.1) := by
        refine Finset.sum_congr rfl fun q1 _ => Finset.sum_congr rfl fun q2 _ => ?_
        have hq : ∀ q3 q4 : idx,
            (q1.1 = q4.1 ∧ q2.1 = q3.1 ∧ q1.2 = q4.2 ∧ q2.2 = q3.2) ↔ (q3 = q2 ∧ q4 = q1) :=
          fun q3 q4 => ⟨fun ⟨a, b, c, d⟩ => ⟨Prod.ext b.symm d.symm, Prod.ext a.symm c.symm⟩,
            fun ⟨h3, h4⟩ => ⟨(congrArg Prod.fst h4).symm, (congrArg Prod.fst h3).symm,
              (congrArg Prod.snd h4).symm, (congrArg Prod.snd h3).symm⟩⟩
        simp_rw [hq, coef, mul_ite, mul_one, mul_zero, ite_and]
        simp
      rw [hstep]
      have ht : Matrix.trace M = ∑ q : idx, A q.2 q.1 * star (A q.2 q.1) := by
        rw [Fintype.sum_prod_type]; simp only [Matrix.trace, Matrix.diag, hM_def]; exact Finset.sum_comm
      rw [sq, ht]; simp only [Finset.sum_mul, Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
    have hS34 := su3_wg_s3_s4_f169 A
    have hS3 : ∑ p : idx × idx × idx × idx,
        coef p * (if p.1.1 = p.2.2.1.1 ∧ p.2.1.1 = p.2.2.2.1 ∧ p.1.2 = p.2.2.2.2 ∧ p.2.1.2 = p.2.2.1.2 then 1 else 0) =
        Matrix.trace (M * M) := hS34.1
    have hS4 : ∑ p : idx × idx × idx × idx,
        coef p * (if p.1.1 = p.2.2.2.1 ∧ p.2.1.1 = p.2.2.1.1 ∧ p.1.2 = p.2.2.1.2 ∧ p.2.1.2 = p.2.2.2.2 then 1 else 0) =
        Matrix.trace (M * M) := hS34.2
    calc ∑ p : idx × idx × idx × idx, coef p *
          ((1 / 8 : ℂ) * ((if p.1.1 = p.2.2.1.1 ∧ p.2.1.1 = p.2.2.2.1 ∧ p.1.2 = p.2.2.1.2 ∧ p.2.1.2 = p.2.2.2.2 then 1 else 0) +
                          (if p.1.1 = p.2.2.2.1 ∧ p.2.1.1 = p.2.2.1.1 ∧ p.1.2 = p.2.2.2.2 ∧ p.2.1.2 = p.2.2.1.2 then 1 else 0)) -
           (1 / 24 : ℂ) * ((if p.1.1 = p.2.2.1.1 ∧ p.2.1.1 = p.2.2.2.1 ∧ p.1.2 = p.2.2.2.2 ∧ p.2.1.2 = p.2.2.1.2 then 1 else 0) +
                           (if p.1.1 = p.2.2.2.1 ∧ p.2.1.1 = p.2.2.1.1 ∧ p.1.2 = p.2.2.1.2 ∧ p.2.1.2 = p.2.2.2.2 then 1 else 0)))
        = (1 / 8 : ℂ) * ((∑ p, coef p * (if p.1.1 = p.2.2.1.1 ∧ p.2.1.1 = p.2.2.2.1 ∧ p.1.2 = p.2.2.1.2 ∧ p.2.1.2 = p.2.2.2.2 then 1 else 0)) +
                         (∑ p, coef p * (if p.1.1 = p.2.2.2.1 ∧ p.2.1.1 = p.2.2.1.1 ∧ p.1.2 = p.2.2.2.2 ∧ p.2.1.2 = p.2.2.1.2 then 1 else 0))) -
          (1 / 24 : ℂ) * ((∑ p, coef p * (if p.1.1 = p.2.2.1.1 ∧ p.2.1.1 = p.2.2.2.1 ∧ p.1.2 = p.2.2.2.2 ∧ p.2.1.2 = p.2.2.1.2 then 1 else 0)) +
                          (∑ p, coef p * (if p.1.1 = p.2.2.2.1 ∧ p.2.1.1 = p.2.2.1.1 ∧ p.1.2 = p.2.2.1.2 ∧ p.2.1.2 = p.2.2.2.2 then 1 else 0))) := by
          simp_rw [mul_sub, mul_left_comm (coef _) (1 / 8 : ℂ), mul_left_comm (coef _) (1 / 24 : ℂ),
            mul_add, Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum]
      _ = (1 / 8 : ℂ) * (Matrix.trace M ^ 2 + Matrix.trace M ^ 2) -
          (1 / 24 : ℂ) * (Matrix.trace (M * M) + Matrix.trace (M * M)) := by rw [hS1, hS2, hS3, hS4]
      _ = (1 / 4 : ℂ) * Matrix.trace M ^ 2 - (1 / 12 : ℂ) * Matrix.trace (M * M) := by ring
  -- Re(z)^4 = (1/8) Re(z^4) + (1/2) Re(z^3 * conj z) + (3/8) Re(|z|^4)
  have hre4_id : ∀ w : ℂ, w.re ^ 4 =
      (1 / 8 : ℝ) * (w ^ 4).re + (1 / 2 : ℝ) * (w ^ 3 * star w).re + (3 / 8 : ℝ) * (w * w * star w * star w).re := by
    intro w; simp only [pow_succ, pow_zero, one_mul, Complex.star_def, Complex.mul_re, Complex.mul_im,
      Complex.conj_re, Complex.conj_im]; ring
  have htrM_im : (Matrix.trace M).im = 0 := by
    have hst : Mᴴ = M := by dsimp only [M]; rw [← Matrix.star_eq_conjTranspose, star_mul, star_star]
    have h1 : star (Matrix.trace M) = Matrix.trace M := by rw [← Matrix.trace_conjTranspose, hst]
    have := congrArg Complex.im h1; simp only [Complex.star_def, Complex.conj_im] at this; linarith
  have hre_z4 : ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) ^ 4).re ∂μG = 0 := by
    have hc := Complex.reCLM.integral_comp_comm (μ := μG)
      (φ := fun u : SUNGroup 3 => Matrix.trace (u.1 * A) ^ 4) (hIntC _ (htr_c.pow 4))
    change ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) ^ 4).re ∂μG =
      (∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 4 ∂μG).re at hc
    rw [hc, hz4_zero]; simp
  have hre_z31 : ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A))).re ∂μG = 0 := by
    have hc := Complex.reCLM.integral_comp_comm (μ := μG)
      (φ := fun u : SUNGroup 3 => Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A)))
      (hIntC _ ((htr_c.pow 3).mul htr_c.star))
    change ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A))).re ∂μG =
      (∫ u : SUNGroup 3, Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A)) ∂μG).re at hc
    rw [hc, hz31_zero]; simp
  have hre_n4 : ∫ u : SUNGroup 3,
      (Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * star (Matrix.trace (u.1 * A))).re ∂μG =
      (1 / 4 : ℝ) * (Matrix.trace M).re ^ 2 - (1 / 12 : ℝ) * (Matrix.trace (M * M)).re := by
    have hc := Complex.reCLM.integral_comp_comm (μ := μG)
      (φ := fun u : SUNGroup 3 => Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * star (Matrix.trace (u.1 * A)))
      (hIntC _ (((htr_c.mul htr_c).mul htr_c.star).mul htr_c.star))
    change ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * star (Matrix.trace (u.1 * A))).re ∂μG =
      (∫ u : SUNGroup 3, Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * star (Matrix.trace (u.1 * A)) ∂μG).re at hc
    rw [hc, hnorm4]
    simp only [Complex.sub_re, Complex.mul_re, sq, htrM_im]; norm_num
  have hi1 : Integrable (fun u : SUNGroup 3 => (1 / 8 : ℝ) * (Matrix.trace (u.1 * A) ^ 4).re) μG :=
    ((Complex.continuous_re.comp (htr_c.pow 4)).const_mul _).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hi2 : Integrable (fun u : SUNGroup 3 => (1 / 2 : ℝ) * (Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A))).re) μG :=
    ((Complex.continuous_re.comp ((htr_c.pow 3).mul htr_c.star)).const_mul _).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hi3 : Integrable (fun u : SUNGroup 3 => (3 / 8 : ℝ) * (Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * star (Matrix.trace (u.1 * A))).re) μG :=
    ((Complex.continuous_re.comp (((htr_c.mul htr_c).mul htr_c.star).mul htr_c.star)).const_mul _).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  calc ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A)).re ^ 4 ∂μG
      = ∫ u : SUNGroup 3,
          ((1 / 8 : ℝ) * (Matrix.trace (u.1 * A) ^ 4).re +
           (1 / 2 : ℝ) * (Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A))).re +
           (3 / 8 : ℝ) * (Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * star (Matrix.trace (u.1 * A))).re) ∂μG :=
        integral_congr_ae (Filter.Eventually.of_forall fun u => hre4_id (Matrix.trace (u.1 * A)))
    _ = (1 / 8 : ℝ) * ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) ^ 4).re ∂μG +
        (1 / 2 : ℝ) * ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A))).re ∂μG +
        (3 / 8 : ℝ) * ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * star (Matrix.trace (u.1 * A))).re ∂μG := by
        rw [integral_add (f := fun u : SUNGroup 3 => (1 / 8 : ℝ) * (Matrix.trace (u.1 * A) ^ 4).re + (1 / 2 : ℝ) * (Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A))).re)
              (g := fun u : SUNGroup 3 => (3 / 8 : ℝ) * (Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) * star (Matrix.trace (u.1 * A))).re)
              (hi1.add hi2) hi3,
            integral_add (f := fun u : SUNGroup 3 => (1 / 8 : ℝ) * (Matrix.trace (u.1 * A) ^ 4).re)
              (g := fun u : SUNGroup 3 => (1 / 2 : ℝ) * (Matrix.trace (u.1 * A) ^ 3 * star (Matrix.trace (u.1 * A))).re)
              hi1 hi2,
            integral_const_mul, integral_const_mul, integral_const_mul]
    _ = (3 / 8 : ℝ) * ((1 / 4 : ℝ) * (Matrix.trace M).re ^ 2 - (1 / 12 : ℝ) * (Matrix.trace (M * M)).re) := by
        rw [hre_z4, hre_z31, hre_n4]; ring

/-- 1. **Exact `SU(3)` fourth-moment character & difference bounds (zero Weyl quadrature).** -/
theorem su3_haar_fourth_moment_char_and_diff_bounds :
    let G := SUNGroup 3
    let μG : Measure G := haarMeasure (⊤ : PositiveCompacts G)
    (∀ V : G, ∫ u : G, sunChar 3 (u * V) ^ 4 ∂μG = 1 / 108) ∧
    (∀ W₁ W₂ : G, ∫ u : G, (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 4 ∂μG ≤ 1 / 12) := by
  intro G μG
  refine ⟨fun V => ?_, fun W₁ W₂ => ?_⟩
  · have hpt : ∀ u : G, sunChar 3 (u * V) ^ 4 = (1 / 81 : ℝ) * (Matrix.trace (u.1 * V.1)).re ^ 4 := fun u => by
      rw [sunChar3_eq_trace_re_f169 (u * V)]; change ((1 / 3 : ℝ) * (Matrix.trace (u.1 * V.1)).re) ^ 4 = _; ring
    have hv : V.1 * star V.1 = 1 :=
      Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp V.2).1
    have htr1 : (Matrix.trace (1 : Matrix (Fin 3) (Fin 3) ℂ)).re = 3 := by
      simp [Matrix.trace]
    rw [integral_congr_ae (Filter.Eventually.of_forall hpt), integral_const_mul,
        su3_haar_re_tr_pow4_f169 V.1, hv, one_mul, htr1]
    norm_num
  · let A : Matrix (Fin 3) (Fin 3) ℂ := W₁.1 - W₂.1
    let M : Matrix (Fin 3) (Fin 3) ℂ := A * star A
    have hpt : ∀ u : G, (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 4 =
        (1 / 81 : ℝ) * (Matrix.trace (u.1 * A)).re ^ 4 := fun u => by
      rw [sunChar3_eq_trace_re_f169, sunChar3_eq_trace_re_f169]
      change ((1 / 3 : ℝ) * (Matrix.trace (u.1 * W₁.1)).re - (1 / 3 : ℝ) * (Matrix.trace (u.1 * W₂.1)).re) ^ 4 = _
      have hd : (1 / 3 : ℝ) * (Matrix.trace (u.1 * W₁.1)).re - (1 / 3 : ℝ) * (Matrix.trace (u.1 * W₂.1)).re =
          (1 / 3 : ℝ) * (Matrix.trace (u.1 * A)).re := by
        dsimp only [A]; rw [Matrix.mul_sub, Matrix.trace_sub, Complex.sub_re]; ring
      rw [hd]; ring
    have hM_herm : Mᴴ = M := by dsimp only [M]; rw [← Matrix.star_eq_conjTranspose, star_mul, star_star]
    -- Elementary Cauchy-Schwarz: (tr M).re^2 <= 3 * (tr (M*M)).re for Hermitian 3x3 M
    have htr_cs : (Matrix.trace M).re ^ 2 ≤ 3 * (Matrix.trace (M * M)).re := by
      have hdiag_im : ∀ i : Fin 3, (M i i).im = 0 := fun i => by
        have h1 := congrFun (congrFun hM_herm i) i
        simp only [Matrix.conjTranspose_apply, Complex.star_def] at h1
        have := congrArg Complex.im h1; simp only [Complex.conj_im] at this; linarith
      have htr_eq : (Matrix.trace M).re = (M 0 0).re + (M 1 1).re + (M 2 2).re := by
        simp [Matrix.trace, Fin.sum_univ_three]
      have htr2_eq : (Matrix.trace (M * M)).re = ∑ i : Fin 3, ∑ j : Fin 3, ((M i j).re ^ 2 + (M i j).im ^ 2) := by
        simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Complex.re_sum]
        refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
        have hji : M j i = star (M i j) := by
          have := congrFun (congrFun hM_herm j) i; simpa [Matrix.conjTranspose_apply] using this.symm
        rw [hji]; simp only [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im]; ring
      have hdiag_le : (M 0 0).re ^ 2 + (M 1 1).re ^ 2 + (M 2 2).re ^ 2 ≤ (Matrix.trace (M * M)).re := by
        rw [htr2_eq, Fin.sum_univ_three]
        have hrow : ∀ i : Fin 3, (M i i).re ^ 2 ≤ ∑ j : Fin 3, ((M i j).re ^ 2 + (M i j).im ^ 2) := fun i => by
          have hmem : (M i i).re ^ 2 + (M i i).im ^ 2 ≤ ∑ j : Fin 3, ((M i j).re ^ 2 + (M i j).im ^ 2) :=
            Finset.single_le_sum (f := fun j : Fin 3 => (M i j).re ^ 2 + (M i j).im ^ 2)
              (fun j _ => add_nonneg (sq_nonneg _) (sq_nonneg _)) (Finset.mem_univ i)
          linarith [sq_nonneg (M i i).im]
        linarith [hrow 0, hrow 1, hrow 2]
      rw [htr_eq]
      nlinarith [sq_nonneg ((M 0 0).re - (M 1 1).re), sq_nonneg ((M 1 1).re - (M 2 2).re),
                 sq_nonneg ((M 0 0).re - (M 2 2).re), hdiag_le]
    have htrM_eq : (Matrix.trace M).re = 6 * (1 - sunChar 3 (W₁ * W₂⁻¹)) := by
      dsimp only [M, A]
      rw [star_sub, Matrix.sub_mul, Matrix.mul_sub, Matrix.mul_sub,
          Matrix.trace_sub, Matrix.trace_sub, Matrix.trace_sub]
      have hw1 : W₁.1 * star W₁.1 = 1 :=
        Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp W₁.2).1
      have hw2 : W₂.1 * star W₂.1 = 1 :=
        Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp W₂.2).1
      have htr1 : Matrix.trace (1 : Matrix (Fin 3) (Fin 3) ℂ) = 3 := by simp [Matrix.trace]
      have hconj_tr : (Matrix.trace (W₂.1 * star W₁.1)).re = (Matrix.trace (W₁.1 * star W₂.1)).re := by
        have hst : (W₁.1 * star W₂.1)ᴴ = W₂.1 * star W₁.1 := by
          rw [← Matrix.star_eq_conjTranspose, star_mul, star_star]
        rw [← hst, Matrix.trace_conjTranspose, Complex.star_def, Complex.conj_re]
      rw [hw1, hw2, htr1]; simp only [Complex.sub_re, hconj_tr]
      have hsc : sunChar 3 (W₁ * W₂⁻¹) = (1 / 3 : ℝ) * (Matrix.trace (W₁.1 * star W₂.1)).re := by
        rw [sunChar3_eq_trace_re_f169 (W₁ * W₂⁻¹)]; rfl
      have hre3 : (3 : ℂ).re = 3 := by norm_num
      rw [hsc, hre3]; ring
    have hchi_bd := su3_char_lower_bound_neg_half_and_sharp_diam.1 (W₁ * W₂⁻¹)
    have htrM_nn : 0 ≤ (Matrix.trace M).re := by rw [htrM_eq]; linarith [hchi_bd.2]
    have htrM_le9 : (Matrix.trace M).re ≤ 9 := by rw [htrM_eq]; linarith [hchi_bd.1]
    rw [integral_congr_ae (Filter.Eventually.of_forall hpt), integral_const_mul, su3_haar_re_tr_pow4_f169 A]
    have hM2_nn : (Matrix.trace M).re ^ 2 ≤ 81 := by nlinarith
    have : (1 / 4 : ℝ) * (Matrix.trace M).re ^ 2 - (1 / 12 : ℝ) * (Matrix.trace (M * M)).re ≤ 18 := by
      nlinarith [htr_cs, hM2_nn]
    linarith

/-! ## Block 3: Local Verified `D₄` Geometry & Continuity Helpers (Zero Changes to Prior Files) -/

private theorem pos_integral_of_pos_cont_f169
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

private theorem wilsonBoltzmannWeightD4_cont_f169 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) :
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

private theorem updateLinkD4_cont_f169 (L : ℕ) (e : SiteD4 L × Fin 12) :
    Continuous (fun p : GaugeFieldD4 L (SUNGroup 3) × SUNGroup 3 => updateLinkD4 L p.1 e p.2) := by
  rw [continuous_pi_iff]; intro e'
  by_cases h : e' = e
  · simp only [updateLinkD4, h, ↓reduceIte]; exact continuous_snd
  · simp only [updateLinkD4, h, ↓reduceIte]; exact (continuous_apply e').comp continuous_fst

private theorem condExpLinkD4_cont_f169 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (e : SiteD4 L × Fin 12) (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H) :
    Continuous (condExpLinkD4 L hEven β e H) := by
  let G := SUNGroup 3
  let μG : Measure G := haarMeasure (⊤ : PositiveCompacts G)
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hW_c : Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) :=
    wilsonBoltzmannWeightD4_cont_f169 L hEven β
  have hW_up : Continuous (fun p : GaugeFieldD4 L G × G =>
      wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L p.1 e p.2)) :=
    hW_c.comp (updateLinkD4_cont_f169 L e)
  have hHW_up : Continuous (fun p : GaugeFieldD4 L G × G =>
      H (updateLinkD4 L p.1 e p.2) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L p.1 e p.2)) :=
    (hH.comp (updateLinkD4_cont_f169 L e)).mul hW_up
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

private theorem torusTimeDist_self_f169 (L a : ℕ) : torusTimeDist L a a = 0 := by
  unfold torusTimeDist; rw [Nat.add_sub_cancel_left, Nat.mod_self]; simp

private theorem torusTimeDist_sym_f169 (L a b : ℕ) :
    torusTimeDist L a b = torusTimeDist L b a := min_comm _ _

private theorem stepCoordD4_int_f169 (L : ℕ) [NeZero L] (i : Fin L) (δ : ℤ) :
    ((stepCoordD4 L i δ).val : ℤ) = ((i.val : ℤ) + δ) % (L : ℤ) :=
  Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt (Int.natCast_pos.mpr (NeZero.pos L))))

private theorem stepCoordD4_add_f169 (L : ℕ) [NeZero L] (i : Fin L) (δ₁ δ₂ : ℤ) :
    stepCoordD4 L (stepCoordD4 L i δ₁) δ₂ = stepCoordD4 L i (δ₁ + δ₂) := by
  ext; apply Int.ofNat.inj
  change ((stepCoordD4 L (stepCoordD4 L i δ₁) δ₂).val : ℤ) = ((stepCoordD4 L i (δ₁ + δ₂)).val : ℤ)
  rw [stepCoordD4_int_f169, stepCoordD4_int_f169, stepCoordD4_int_f169,
      Int.add_emod, Int.emod_emod, ← Int.add_emod, add_assoc]

private theorem shiftSiteD4_add_f169 (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (k₁ k₂ k₃ : Fin 24)
    (h : ∀ μ : Fin 4, rootD4 k₁ μ + rootD4 k₂ μ = rootD4 k₃ μ) :
    shiftSiteD4 L hEven (shiftSiteD4 L hEven x k₁) k₂ = shiftSiteD4 L hEven x k₃ := by
  apply Subtype.ext; dsimp [shiftSiteD4]
  rw [stepCoordD4_add_f169, stepCoordD4_add_f169, stepCoordD4_add_f169, stepCoordD4_add_f169,
      h 0, h 1, h 2, h 3]

private theorem stepCoordD4_inj_f169 (L : ℕ) [NeZero L] (hL4 : 4 ≤ L)
    (i : Fin L) (δ₁ δ₂ : ℤ) (h1 : -1 ≤ δ₁ ∧ δ₁ ≤ 1) (h2 : -1 ≤ δ₂ ∧ δ₂ ≤ 1)
    (heq : stepCoordD4 L i δ₁ = stepCoordD4 L i δ₂) : δ₁ = δ₂ := by
  have hm : ((i.val : ℤ) + δ₁) % (L : ℤ) = ((i.val : ℤ) + δ₂) % (L : ℤ) := by
    have := congrArg (fun x : Fin L => (x.val : ℤ)) heq
    rwa [stepCoordD4_int_f169, stepCoordD4_int_f169] at this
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

private theorem shiftSiteD4_inj_f169 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (k₁ k₂ : Fin 24)
    (heq : shiftSiteD4 L hEven x k₁ = shiftSiteD4 L hEven x k₂) : k₁ = k₂ := by
  have hbd : ∀ (k : Fin 24) (μ : Fin 4), -1 ≤ rootD4 k μ ∧ rootD4 k μ ≤ 1 := by decide
  have h0 := stepCoordD4_inj_f169 L hL4 x.1.1 _ _ (hbd k₁ 0) (hbd k₂ 0) (congrArg (fun s : SiteD4 L => s.1.1) heq)
  have h1 := stepCoordD4_inj_f169 L hL4 x.1.2.1 _ _ (hbd k₁ 1) (hbd k₂ 1) (congrArg (fun s : SiteD4 L => s.1.2.1) heq)
  have h2 := stepCoordD4_inj_f169 L hL4 x.1.2.2.1 _ _ (hbd k₁ 2) (hbd k₂ 2) (congrArg (fun s : SiteD4 L => s.1.2.2.1) heq)
  have h3 := stepCoordD4_inj_f169 L hL4 x.1.2.2.2 _ _ (hbd k₁ 3) (hbd k₂ 3) (congrArg (fun s : SiteD4 L => s.1.2.2.2) heq)
  have hinj : ∀ a b : Fin 24,
      rootD4 a 0 = rootD4 b 0 → rootD4 a 1 = rootD4 b 1 →
      rootD4 a 2 = rootD4 b 2 → rootD4 a 3 = rootD4 b 3 → a = b := by decide
  exact hinj k₁ k₂ h0 h1 h2 h3

private theorem edgeOfRootD4_eq_iff_f169 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x₁ x₂ : SiteD4 L) (k₁ k₂ : Fin 24) :
    edgeOfRootD4 L hEven x₁ k₁ = edgeOfRootD4 L hEven x₂ k₂ ↔
      (x₁ = x₂ ∧ k₁ = k₂) ∨ (x₁ = shiftSiteD4 L hEven x₂ k₂ ∧ ∀ μ : Fin 4, rootD4 k₁ μ = -rootD4 k₂ μ) := by
  have hneg_lt : ∀ a : Fin 24, ¬ a.val < 12 → ∀ b : Fin 24, b.val = a.val - 12 →
      ∀ μ : Fin 4, rootD4 b μ = -rootD4 a μ := by decide
  have hstep_id : ∀ i : Fin L, stepCoordD4 L i 0 = i := fun i => by
    have h1 := stepCoordD4_int_f169 L i 0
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
            rw [stepCoordD4_add_f169, hneg' μ, neg_add_cancel]; exact hstep_id i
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
            rw [stepCoordD4_add_f169, hinv μ, add_neg_cancel]; exact hstep_id i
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
            rw [stepCoordD4_add_f169, hneg μ, add_neg_cancel]; exact hstep_id i
          rw [hs _ 0, hs _ 1, hs _ 2, hs _ 3]
        exact Prod.ext hsh (Fin.ext hval)

private theorem tri96_distinct_f169 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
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
    have h1 := stepCoordD4_int_f169 L i 0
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
    exact hμ (stepCoordD4_inj_f169 L hL4 _ _ 0 (hbd k μ) ⟨by norm_num, by norm_num⟩ hc)
  cases htr : tri96 t with
  | mk a bc => cases bc with | mk b c =>
    refine ⟨?_, ?_, ?_⟩
    · intro h
      rcases (edgeOfRootD4_eq_iff_f169 L hEven hL4 x (shiftSiteD4 L hEven x a) a c).mp h with ⟨hsh, _⟩ | ⟨_, hneg⟩
      · exact hsh_ne x a hsh.symm
      · exact hne_ac t (by simpa [htr] using hneg)
    · intro h
      rcases (edgeOfRootD4_eq_iff_f169 L hEven hL4 x x a b).mp h with ⟨_, hab⟩ | ⟨_, hneg⟩
      · exact hne_ab t (by simpa [htr] using hab)
      · exact hne_neg_ab t (by simpa [htr] using hneg)
    · intro h
      rcases (edgeOfRootD4_eq_iff_f169 L hEven hL4 (shiftSiteD4 L hEven x a) x c b).mp h with ⟨hsh, _⟩ | ⟨hsh, _⟩
      · exact hsh_ne x a hsh
      · exact hne_ab t (by simpa [htr] using shiftSiteD4_inj_f169 L hEven hL4 x a b hsh)

private theorem torusTimeDist_shift_le_one_f169 (L : ℕ) [NeZero L] (hEven : Even L)
    (u : SiteD4 L) (k : Fin 24) :
    torusTimeDist L (shiftSiteD4 L hEven u k).1.1.val u.1.1.val ≤ 1 := by
  have hb : -1 ≤ rootD4 k 0 ∧ rootD4 k 0 ≤ 1 := by revert k; decide
  have hstep := stepCoordD4_int_f169 L u.1.1 (rootD4 k 0)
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

private theorem torusTimeDist_tri_f169 (L : ℕ) [NeZero L] (a b c : ℕ) (ha : a < L) (hb : b < L) (hc : c < L) :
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

private theorem nbrLinks16D4_time_dist_step_f169 (L : ℕ) [NeZero L] (hEven : Even L)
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
      · rw [dif_pos h, torusTimeDist_self_f169]; exact Nat.zero_le 1
      · rw [dif_neg h]; exact torusTimeDist_shift_le_one_f169 L hEven e.1 p.1
    exact le_trans (torusTimeDist_tri_f169 L _ e.1.1.1.val t₀
      (edgeOfRootD4 L hEven e.1 p.1).1.1.1.isLt e.1.1.1.isLt ht₀) (by linarith)
  · have hstep : torusTimeDist L
        (edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩) p.2).1.1.1.val
        e.1.1.1.val ≤ 1 := by
      unfold edgeOfRootD4; by_cases h : p.2.val < 12
      · rw [dif_pos h]; exact torusTimeDist_shift_le_one_f169 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩
      · rw [dif_neg h, shiftSiteD4_add_f169 L hEven e.1 _ p.2 p.1 (hspec e.2 p hp)]
        exact torusTimeDist_shift_le_one_f169 L hEven e.1 p.1
    exact le_trans (torusTimeDist_tri_f169 L _ e.1.1.1.val t₀
      (edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩) p.2).1.1.1.isLt
      e.1.1.1.isLt ht₀) (by linarith)

private theorem diff_le_sum_osc_f169 {α : Type*} [Fintype α] [DecidableEq α] {G : Type*}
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

private theorem triHolonomyD4_indep_of_not_mem_f169 (L : ℕ) [NeZero L] (hEven : Even L)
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

private theorem sunChar3_inv_f169 (U : SUNGroup 3) : sunChar 3 U⁻¹ = sunChar 3 U := by
  have h1 : (U⁻¹).1 = star U.1 := rfl
  rw [sunChar3_eq_trace_re_f169, sunChar3_eq_trace_re_f169, h1]
  have hst : (Matrix.trace (star U.1)).re = (Matrix.trace U.1).re := by
    rw [Matrix.star_eq_conjTranspose, Matrix.trace_conjTranspose, Complex.star_def, Complex.conj_re]
  rw [hst]

private theorem sunChar3_mul_comm_f169 (A B : SUNGroup 3) : sunChar 3 (A * B) = sunChar 3 (B * A) := by
  rw [sunChar3_eq_trace_re_f169, sunChar3_eq_trace_re_f169]
  change (1 / 3 : ℝ) * (Matrix.trace (A.1 * B.1)).re = (1 / 3 : ℝ) * (Matrix.trace (B.1 * A.1)).re
  rw [Matrix.trace_mul_comm]

private theorem triHolonomyD4_as_staple_f169 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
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
  have htri_nd := tri96_distinct_f169 L hEven hL4 x t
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
        rw [h1, h2 u, h3 u, ← sunChar3_inv_f169]; simp only [mul_inv_rev, inv_inv]
        change sunChar 3 (lb * (lc⁻¹ * u)) = sunChar 3 (u * (lb * lc⁻¹))
        rw [← mul_assoc, sunChar3_mul_comm_f169]
    · let la := linkDirD4 L hEven ω x a
      let lb := linkDirD4 L hEven ω x b
      have h1 := fun u => hlk_ne _ a u (hc ▸ htri_nd.1)
      have h3 := fun u => hlk_ne _ b u (hc ▸ htri_nd.2.2.symm)
      rcases hlk_eq (shiftSiteD4 L hEven x a) c 1 hc.symm with ⟨hlt, _⟩ | ⟨hnlt, _⟩
      · refine ⟨lb⁻¹ * la, fun u => ?_⟩
        have h2 : linkDirD4 L hEven (updateLinkD4 L ω e u) (shiftSiteD4 L hEven x a) c = u :=
          ((hlk_eq _ c u hc.symm).resolve_right (fun h => h.1 hlt)).2
        rw [h1 u, h2, h3 u, sunChar3_mul_comm_f169, ← mul_assoc, sunChar3_mul_comm_f169]
      · refine ⟨la⁻¹ * lb, fun u => ?_⟩
        have h2 : linkDirD4 L hEven (updateLinkD4 L ω e u) (shiftSiteD4 L hEven x a) c = u⁻¹ :=
          ((hlk_eq _ c u hc.symm).resolve_left (fun h => hnlt h.1)).2
        rw [h1 u, h2, h3 u, ← sunChar3_inv_f169]; simp only [mul_inv_rev, inv_inv]
        rw [sunChar3_mul_comm_f169, ← mul_assoc, sunChar3_mul_comm_f169]
    · let la := linkDirD4 L hEven ω x a
      let lc := linkDirD4 L hEven ω (shiftSiteD4 L hEven x a) c
      have h1 := fun u => hlk_ne _ a u (hb ▸ htri_nd.2.1)
      have h2 := fun u => hlk_ne _ c u (hb ▸ htri_nd.2.2)
      rcases hlk_eq x b 1 hb.symm with ⟨hlt, _⟩ | ⟨hnlt, _⟩
      · refine ⟨lc⁻¹ * la⁻¹, fun u => ?_⟩
        have h3 : linkDirD4 L hEven (updateLinkD4 L ω e u) x b = u :=
          ((hlk_eq x b u hb.symm).resolve_right (fun h => h.1 hlt)).2
        rw [h1 u, h2 u, h3, ← sunChar3_inv_f169]; simp only [mul_inv_rev, inv_inv]
        change sunChar 3 (u * (lc⁻¹ * la⁻¹)) = sunChar 3 (u * (lc⁻¹ * la⁻¹)); rfl
      · refine ⟨la * lc, fun u => ?_⟩
        have h3 : linkDirD4 L hEven (updateLinkD4 L ω e u) x b = u⁻¹ :=
          ((hlk_eq x b u hb.symm).resolve_left (fun h => hnlt h.1)).2
        rw [h1 u, h2 u, h3, inv_inv, sunChar3_mul_comm_f169]

private theorem tri_edge_card_le_24_f169 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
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
            have hnd := tri96_distinct_f169 L hEven hL4 p.1 p.2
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

private theorem sq_sum_le_card_mul_sum_sq_f169 {ι : Type*} [DecidableEq ι]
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

private theorem pow4_sum_le_card_cube_mul_sum_pow4_f169 {ι : Type*} [DecidableEq ι]
    (s : Finset ι) (f : ι → ℝ) :
    (∑ i ∈ s, f i) ^ 4 ≤ (s.card : ℝ) ^ 3 * ∑ i ∈ s, f i ^ 4 := by
  have h1 := sq_sum_le_card_mul_sum_sq_f169 s f
  have h2 := sq_sum_le_card_mul_sum_sq_f169 s (fun i => f i ^ 2)
  have h1_sq : ((∑ i ∈ s, f i) ^ 2) ^ 2 ≤ ((s.card : ℝ) * ∑ i ∈ s, f i ^ 2) ^ 2 :=
    pow_le_pow_left₀ (sq_nonneg _) h1 2
  calc (∑ i ∈ s, f i) ^ 4 = ((∑ i ∈ s, f i) ^ 2) ^ 2 := by ring
    _ ≤ (s.card : ℝ) ^ 2 * (∑ i ∈ s, f i ^ 2) ^ 2 := by linarith
    _ ≤ (s.card : ℝ) ^ 2 * ((s.card : ℝ) * ∑ i ∈ s, (f i ^ 2) ^ 2) :=
        mul_le_mul_of_nonneg_left h2 (sq_nonneg _)
    _ = (s.card : ℝ) ^ 3 * ∑ i ∈ s, f i ^ 4 := by
        rw [← mul_assoc, show (s.card : ℝ) ^ 2 * (s.card : ℝ) = (s.card : ℝ) ^ 3 by ring]
        congr 1; exact Finset.sum_congr rfl fun _ _ => by ring

private theorem cauchy_schwarz_integral_f169 {G : Type*}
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

/-! ## Block 4: `F169` Single-Link `φ₂`-Taylor Weingarten `(2,2)` Dobrushin Tilt -/

/-- 2. **Sharp `F169` `D₄` single-link Dobrushin contraction** eliminating `exp(8 β)` via
       `e^{s_act} ≤ 1 + s_act + φ₂(8β) s_act²`, exact `SU(3)` Weingarten `(2,2)` fourth moments,
       and `φ₂(1.5 β)` Pinsker tilt. -/
theorem d4_su3_weingarten22_single_link_dobrushin_tilt_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (β : ℝ) (hβ : 0 < β)
    (e : SiteD4 L × Fin 12)
    (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H)
    (b : (SiteD4 L × Fin 12) → ℝ) (hb_nn : ∀ v, 0 ≤ b v)
    (hb : ∀ (v : SiteD4 L × Fin 12) (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
      |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b v) :
    let φ8 : ℝ := (Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2
    let φ15 : ℝ := (Real.exp ((3 / 2 : ℝ) * β) - 1 - (3 / 2 : ℝ) * β) / ((3 / 2 : ℝ) * β) ^ 2
    let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + Real.sqrt (8 / 27 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
    let α_edge : ℝ := Real.sqrt ((1 / 2 : ℝ) * φ15 * e_f2)
    ∀ (e' : SiteD4 L × Fin 12) (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
      |condExpLinkD4 L hEven β e H (updateLinkD4 L ω e' u₁) -
       condExpLinkD4 L hEven β e H (updateLinkD4 L ω e' u₂)| ≤
        stepOscD4 L hEven α_edge e b e' := by
  intro φ8 φ15 e_f2 α_edge e' ω u₁ u₂
  let G := SUNGroup 3
  let μG : Measure G := haarMeasure (⊤ : PositiveCompacts G)
  have : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl 0) one_pos
  have hchi_bd : ∀ U : G, |sunChar 3 U| ≤ 1 := fun U => (h265.2.2.1 U).1
  have hschur2 := su3_haar_mean_char_zero_and_second_moment_le_one_sixth
  have hwg4 := su3_haar_fourth_moment_char_and_diff_bounds
  have hαe_nn : 0 ≤ α_edge := Real.sqrt_nonneg _
  have hφ8_nn : 0 ≤ φ8 := div_nonneg (by linarith [Real.add_one_le_exp (8 * β)]) (sq_nonneg _)
  have hφ15_nn : 0 ≤ φ15 := div_nonneg (by linarith [Real.add_one_le_exp ((3 / 2 : ℝ) * β)]) (sq_nonneg _)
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
      have hSe_card : S_e.card ≤ 24 := tri_edge_card_le_24_f169 L hEven hL4 e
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
        obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f169 L hEven hL4 e p.1 p.2 hp ω₀
        exact (h265.1.comp (continuous_id.mul continuous_const)).congr (fun u => (hW u).symm)
      have hs_c : Continuous s_act :=
        continuous_const.mul (continuous_finsetSum S_e fun p hp => hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2)
      have hf_c : Continuous f :=
        continuous_const.mul (continuous_finsetSum S_both fun p hp =>
          (hchi_tri_c ω₁ p (Finset.mem_filter.mp hp).2.1).sub (hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2.1))
      let w₂_core : G → ℝ := fun u => Real.exp (s_act u)
      have hw₂c_c : Continuous w₂_core := Real.continuous_exp.comp hs_c
      let Z₂ : ℝ := ∫ u : G, w₂_core u ∂μG
      have hZ₂_pos : 0 < Z₂ := pos_integral_of_pos_cont_f169 μG w₂_core hw₂c_c (fun _ => Real.exp_pos _)
      have hs_mean0 : ∫ u : G, s_act u ∂μG = 0 := by
        dsimp only [s_act]; rw [integral_const_mul]
        have hsum0 : ∫ u : G, ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ∂μG = 0 := by
          rw [integral_finsetSum (μ := μG) (s := S_e) fun p hp => hIntR _ (hchi_tri_c ω₂ p (Finset.mem_filter.mp hp).2)]
          refine Finset.sum_eq_zero fun p hp => ?_
          obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f169 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₂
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
          fun u => sunChar3_eq_trace_re_f169 (u * W)
        have hd := (hschur2.2.2.2 W W).1
        -- Use exact SU(3) (2,2) / (1,1): for A = W, (tr(W * star W)).re = 3 => (1/9)*(1/6)*3 = 1/18
        -- Derive cleanly from hwg4? Even simpler: hschur2 gives E[(sunChar(u*W) - sunChar(u*Z*W))^2] = 1/6,
        -- and E[sunChar(u*W)^2] <= 1/18 via Cauchy-Schwarz? Better: from Weingarten (1,1) directly!
        -- Wait: sunChar(u W) = (1/3) Re tr(u W); we have hschur2.2.2 for (W₁, W₂) = (W, -W)?? -I ∉ SU(3).
        -- Instead use W₁ = W, W₂ = Z*W, Z²*W: |χ(uW)-χ(uZW)|² + |χ(uZW)-χ(uZ²W)|² + |χ(uZ²W)-χ(uW)|² = 3*(|χ(uW)|²+|χ(uZW)|²+|χ(uZ²W)|²)!!
        obtain ⟨Z, hZ_eq, _, _⟩ := su3_center_omega_f169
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
          intro u; rw [sunChar3_eq_trace_re_f169, sunChar3_eq_trace_re_f169, sunChar3_eq_trace_re_f169]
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
          have : μG.IsMulRightInvariant := su3_haar_right_inv_f169
          rw [← integral_mul_right_eq_self (μ := μG) (fun u : G => sunChar 3 (u * W) ^ 2) V]
          exact integral_congr_ae (Filter.Eventually.of_forall fun u => by simp only [mul_assoc])
        have hd_eq : ∀ A B : G, ∫ u : G, (sunChar 3 (u * A) - sunChar 3 (u * B)) ^ 2 ∂μG =
            (1 / 9 : ℝ) * (1 - sunChar 3 (A * B⁻¹)) := fun A B => (hschur2.2.2.2 A B).1
        have hZ_chi : sunChar 3 Z = -(1 / 2 : ℝ) := by
          rw [sunChar3_eq_trace_re_f169, hZ_eq, Matrix.trace_smul, smul_eq_mul,
              show Matrix.trace (1 : Matrix (Fin 3) (Fin 3) ℂ) = 3 by simp [Matrix.trace]]
          simp [Complex.mul_re]; norm_num
        have hZ_chi_inv : sunChar 3 Z⁻¹ = -(1 / 2 : ℝ) := by rw [sunChar3_inv_f169, hZ_chi]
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
          have hsq3 := le_trans (sq_sum_le_card_mul_sum_sq_f169 S_both (fun p =>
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
              obtain ⟨W1, hW1⟩ := triHolonomyD4_as_staple_f169 L hEven hL4 e p.1 p.2 hm ω₁
              obtain ⟨W2, hW2⟩ := triHolonomyD4_as_staple_f169 L hEven hL4 e p.1 p.2 hm ω₂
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
          have h4 := le_trans (pow4_sum_le_card_cube_mul_sum_pow4_f169 S_both (fun p =>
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
              obtain ⟨W1, hW1⟩ := triHolonomyD4_as_staple_f169 L hEven hL4 e p.1 p.2 hm ω₁
              obtain ⟨W2, hW2⟩ := triHolonomyD4_as_staple_f169 L hEven hL4 e p.1 p.2 hm ω₂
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
          have h2 := le_trans (sq_sum_le_card_mul_sum_sq_f169 S_e (fun p =>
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
              obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f169 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₂
              rw [integral_congr_ae (Filter.Eventually.of_forall fun u => by rw [hW u])]; exact hchi_sq_eq W
          _ = (β ^ 2 * 24 / 9) * ((S_e.card : ℝ) * (1 / 18)) := by simp
          _ ≤ (β ^ 2 * 24 / 9) * (24 * (1 / 18)) :=
              mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (by exact_mod_cast hSe_card) (by norm_num)) (by positivity)
          _ = (32 / 9 : ℝ) * β ^ 2 := by ring
      have hs4_haar : ∫ u : G, s_act u ^ 4 ∂μG ≤ (1024 / 27 : ℝ) * β ^ 4 := by
        have hpt : ∀ u : G, s_act u ^ 4 ≤ (β ^ 4 * 24 ^ 3 / 81) * ∑ p ∈ S_e,
            sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ^ 4 := fun u => by
          dsimp only [s_act]; rw [mul_pow]
          have h4 := le_trans (pow4_sum_le_card_cube_mul_sum_pow4_f169 S_e (fun p =>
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
              obtain ⟨W, hW⟩ := triHolonomyD4_as_staple_f169 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₂
              rw [integral_congr_ae (Filter.Eventually.of_forall fun u => by rw [hW u])]; exact hwg4.1 W
          _ = (β ^ 4 * 24 ^ 3 / 81) * ((S_e.card : ℝ) * (1 / 108)) := by simp
          _ ≤ (β ^ 4 * 24 ^ 3 / 81) * (24 * (1 / 108)) :=
              mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (by exact_mod_cast hSe_card) (by norm_num)) (by positivity)
          _ = (1024 / 27 : ℝ) * β ^ 4 := by ring
      -- Define single-link tilted probability measure ν
      let ν : Measure G := (ENNReal.ofReal Z₂⁻¹) • μG.withDensity (fun u => ENNReal.ofReal (w₂_core u))
      haveI : IsProbabilityMeasure ν := ⟨by
        rw [Measure.smul_apply, smul_eq_mul, withDensity_apply _ MeasurableSet.univ,
            Measure.restrict_univ, ← ofReal_integral_eq_lintegral_ofReal (hIntR _ hw₂c_c)
              (Filter.Eventually.of_forall fun _ => le_of_lt (Real.exp_pos _)),
            ← ENNReal.ofReal_mul (le_of_lt (inv_pos.mpr hZ₂_pos)), inv_mul_cancel₀ (ne_of_gt hZ₂_pos),
            ENNReal.ofReal_one]⟩
      have hν_int : ∀ φ : G → ℝ, Continuous φ → ∫ u : G, φ u ∂ν = (∫ u : G, φ u * w₂_core u ∂μG) / Z₂ := by
        intro φ hφ
        rw [integral_smul_measure, ENNReal.toReal_ofReal (le_of_lt (inv_pos.mpr hZ₂_pos)), smul_eq_mul,
            integral_withDensity_eq_integral_toReal_smul hw₂c_c.measurable.ennreal_ofReal
              (Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
        rw [show (∫ u : G, (ENNReal.ofReal (w₂_core u)).toReal • φ u ∂μG) = ∫ u : G, φ u * w₂_core u ∂μG from
          integral_congr_ae (Filter.Eventually.of_forall fun u => by
            dsimp only [w₂_core]; rw [ENNReal.toReal_ofReal (le_of_lt (Real.exp_pos _)), smul_eq_mul, mul_comm]),
            div_eq_inv_mul]
      -- KEY F169 BOUND: E_ν[f²] ≤ E_μ[f² e^{s_act}] ≤ e_f2 (NO exp(8β) factor!)
      have hf2_ν : ∫ u : G, f u ^ 2 ∂ν ≤ e_f2 := by
        rw [hν_int (fun u => f u ^ 2) (hf_c.pow 2)]
        have hnum_nn : 0 ≤ ∫ u : G, f u ^ 2 * w₂_core u ∂μG :=
          integral_nonneg fun _ => mul_nonneg (sq_nonneg _) (le_of_lt (Real.exp_pos _))
        have hdiv : (∫ u : G, f u ^ 2 * w₂_core u ∂μG) / Z₂ ≤ ∫ u : G, f u ^ 2 * w₂_core u ∂μG :=
          div_le_self hnum_nn hZ₂_ge1
        have hexp_pt : ∀ u : G, f u ^ 2 * w₂_core u ≤
            f u ^ 2 + f u ^ 2 * s_act u + φ8 * (f u ^ 2 * s_act u ^ 2) := fun u => by
          have ht := exp_sub_one_sub_le_phi2_sq_f169 (s_act u) (8 * β) (by linarith) (hs_le u)
          dsimp only [w₂_core, φ8]
          have h1 : Real.exp (s_act u) ≤ 1 + s_act u + φ8 * s_act u ^ 2 := by dsimp only [φ8]; linarith
          calc f u ^ 2 * Real.exp (s_act u) ≤ f u ^ 2 * (1 + s_act u + φ8 * s_act u ^ 2) :=
                mul_le_mul_of_nonneg_left h1 (sq_nonneg _)
            _ = _ := by ring
        have hcs1 : ∫ u : G, f u ^ 2 * s_act u ∂μG ≤ Real.sqrt (8 / 27 : ℝ) * β ^ 3 := by
          have hc := cauchy_schwarz_integral_f169 μG (fun u => f u ^ 2) s_act (hf_c.pow 2) hs_c
          have hf4' : ∫ u : G, (f u ^ 2) ^ 2 ∂μG ≤ (1 / 12 : ℝ) * β ^ 4 := by
            simpa only [show ∀ u : G, (f u ^ 2) ^ 2 = f u ^ 4 by intro _; ring] using hf4_haar
          have hmul : (∫ u : G, (f u ^ 2) ^ 2 ∂μG) * (∫ u : G, s_act u ^ 2 ∂μG) ≤ (8 / 27 : ℝ) * β ^ 6 := by
            calc _ ≤ ((1 / 12 : ℝ) * β ^ 4) * ((32 / 9 : ℝ) * β ^ 2) :=
                  mul_le_mul hf4' hs2_haar (integral_nonneg fun _ => sq_nonneg _) (by positivity)
              _ = (8 / 27 : ℝ) * β ^ 6 := by ring
          calc ∫ u : G, f u ^ 2 * s_act u ∂μG
              ≤ Real.sqrt ((8 / 27 : ℝ) * β ^ 6) := le_trans hc (Real.sqrt_le_sqrt hmul)
            _ = Real.sqrt (8 / 27 : ℝ) * Real.sqrt ((β ^ 3) ^ 2) := by
                rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 8 / 27)]; congr 2; ring
            _ = Real.sqrt (8 / 27 : ℝ) * β ^ 3 := by rw [Real.sqrt_sq (by positivity)]
        have hcs2 : ∫ u : G, f u ^ 2 * s_act u ^ 2 ∂μG ≤ (16 / 9 : ℝ) * β ^ 4 := by
          have hc := cauchy_schwarz_integral_f169 μG (fun u => f u ^ 2) (fun u => s_act u ^ 2) (hf_c.pow 2) (hs_c.pow 2)
          have hf4' : ∫ u : G, (f u ^ 2) ^ 2 ∂μG ≤ (1 / 12 : ℝ) * β ^ 4 := by
            simpa only [show ∀ u : G, (f u ^ 2) ^ 2 = f u ^ 4 by intro _; ring] using hf4_haar
          have hs4' : ∫ u : G, (s_act u ^ 2) ^ 2 ∂μG ≤ (1024 / 27 : ℝ) * β ^ 4 := by
            simpa only [show ∀ u : G, (s_act u ^ 2) ^ 2 = s_act u ^ 4 by intro _; ring] using hs4_haar
          have hmul : (∫ u : G, (f u ^ 2) ^ 2 ∂μG) * (∫ u : G, (s_act u ^ 2) ^ 2 ∂μG) ≤ ((16 / 9 : ℝ) * β ^ 4) ^ 2 := by
            calc _ ≤ ((1 / 12 : ℝ) * β ^ 4) * ((1024 / 27 : ℝ) * β ^ 4) :=
                  mul_le_mul hf4' hs4' (integral_nonneg fun _ => sq_nonneg _) (by positivity)
              _ = ((16 / 9 : ℝ) * β ^ 4) ^ 2 := by ring
          exact le_trans hc ((Real.sqrt_le_sqrt hmul).trans_eq (Real.sqrt_sq (by positivity)))
        have hI_f2 : Integrable (fun u : G => f u ^ 2) μG := hIntR _ (hf_c.pow 2)
        have hI_f2s : Integrable (fun u : G => f u ^ 2 * s_act u) μG := hIntR _ ((hf_c.pow 2).mul hs_c)
        have hI_f2s2 : Integrable (fun u : G => φ8 * (f u ^ 2 * s_act u ^ 2)) μG :=
          hIntR _ (((hf_c.pow 2).mul (hs_c.pow 2)).const_mul φ8)
        have hI_lhs : Integrable (fun u : G => f u ^ 2 * w₂_core u) μG := hIntR _ ((hf_c.pow 2).mul hw₂c_c)
        have hI_12 : Integrable (fun u : G => f u ^ 2 + f u ^ 2 * s_act u) μG :=
          hIntR _ ((hf_c.pow 2).add ((hf_c.pow 2).mul hs_c))
        have hI_rhs : Integrable (fun u : G => f u ^ 2 + f u ^ 2 * s_act u + φ8 * (f u ^ 2 * s_act u ^ 2)) μG :=
          hIntR _ (((hf_c.pow 2).add ((hf_c.pow 2).mul hs_c)).add (continuous_const.mul ((hf_c.pow 2).mul (hs_c.pow 2))))
        calc (∫ u : G, f u ^ 2 * w₂_core u ∂μG) / Z₂
            ≤ ∫ u : G, f u ^ 2 * w₂_core u ∂μG := hdiv
          _ ≤ ∫ u : G, (f u ^ 2 + f u ^ 2 * s_act u + φ8 * (f u ^ 2 * s_act u ^ 2)) ∂μG :=
              integral_mono hI_lhs hI_rhs hexp_pt
          _ = (∫ u : G, f u ^ 2 + f u ^ 2 * s_act u ∂μG) + ∫ u : G, φ8 * (f u ^ 2 * s_act u ^ 2) ∂μG :=
              integral_add hI_12 hI_f2s2
          _ = (∫ u : G, f u ^ 2 ∂μG) + (∫ u : G, f u ^ 2 * s_act u ∂μG) +
              φ8 * (∫ u : G, f u ^ 2 * s_act u ^ 2 ∂μG) := by
              rw [integral_add hI_f2 hI_f2s, integral_const_mul]
          _ ≤ e_f2 := by dsimp only [e_f2]; linarith [hf2_haar, hcs1, mul_le_mul_of_nonneg_left hcs2 hφ8_nn]
      have htv_bd : ∫ u : G, max (Real.exp (f u) / (∫ v : G, Real.exp (f v) ∂ν) - 1) 0 ∂ν ≤ α_edge := by
        have hp := measure_pinsker_tilt_tv_phi2_f169 ν f hf_c ((3 / 2 : ℝ) * β) (by linarith) hf_M
        exact le_trans hp (Real.sqrt_le_sqrt (mul_le_mul_of_nonneg_left hf2_ν (by positivity)))
      -- Exact same Boltzmann factorization and Pinsker TV triangle inequality as F168
      let h₁ : G → ℝ := fun u => H (updateLinkD4 L ω₁ e u)
      let h₂ : G → ℝ := fun u => H (updateLinkD4 L ω₂ e u)
      have hh₁_c : Continuous h₁ := hH.comp ((updateLinkD4_cont_f169 L e).comp (continuous_const.prodMk continuous_id))
      have hh₂_c : Continuous h₂ := hH.comp ((updateLinkD4_cont_f169 L e).comp (continuous_const.prodMk continuous_id))
      let S_not := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e p.1 p.2 = false)
      let c_const2 : ℝ := -(β * ((1 / 3 : ℝ) * ∑ p ∈ S_not,
        (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e 1) p.1 p.2)))) - β * ((1 / 3 : ℝ) * (S_e.card : ℝ))
      let c_diff : ℝ := β * ((1 / 3 : ℝ) * ∑ p ∈ S_not,
        (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e 1) p.1 p.2) -
         sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e 1) p.1 p.2)))
      have hw₂_fac : ∀ u : G,
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) = Real.exp c_const2 * w₂_core u := by
        intro u; dsimp only [w₂_core, c_const2, s_act]; rw [← Real.exp_add]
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
              congr 2; exact triHolonomyD4_indep_of_not_mem_f169 L hEven e p.1 p.2 (Finset.mem_filter.mp hp).2
                (updateLinkD4 L ω₂ e u) (updateLinkD4 L ω₂ e 1) (fun z hz => by unfold updateLinkD4; simp [hz])
          rw [h1s, hfs]; ring
        rw [hspl]; ring
      have hw₁_fac : ∀ u : G,
          wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) =
            Real.exp (c_diff + c_const2) * Real.exp (f u) * w₂_core u := by
        intro u
        have hstep : wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) =
            Real.exp c_diff * Real.exp (f u) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) := by
          rw [← Real.exp_add]; unfold wilsonBoltzmannWeightD4 wilsonActionD4 wilsonBaseDefectD4; rw [← Real.exp_add]; congr 1
          have hsub :
              -(β * ((1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t)))) -
              -(β * ((1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t)))) =
              c_diff + f u := by
            have hcombine : c_diff + f u = β * ((1 / 3 : ℝ) *
                ((∑ p ∈ S_not, (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e 1) p.1 p.2) -
                    sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e 1) p.1 p.2))) +
                 (∑ p ∈ S_both, (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                    sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))))) := by
              dsimp only [c_diff, f]; ring
            have hsub_eq : -(β * ((1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t)))) -
                -(β * ((1 / 3 : ℝ) * ∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t)))) =
                β * ((1 / 3 : ℝ) * ((∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t))) -
                  (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t))))) := by ring
            rw [hsub_eq, hcombine]; congr 2
            have hlhs : (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t))) -
                (∑ x : SiteD4 L, ∑ t : Fin 96, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t))) =
                ∑ p : SiteD4 L × Fin 96,
                  (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                   sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) := by
              rw [← Finset.sum_sub_distrib, Fintype.sum_prod_type]
              refine Finset.sum_congr rfl fun x _ => ?_; rw [← Finset.sum_sub_distrib]
              exact Finset.sum_congr rfl fun t _ => by ring
            rw [hlhs]; dsimp only [S_not, S_both]
            rw [Finset.sum_filter, Finset.sum_filter, ← Finset.sum_add_distrib]
            refine Finset.sum_congr rfl fun ⟨x, t⟩ _ => ?_
            by_cases he_in : edgeInTriD4 L hEven e x t = true
            · have he_nf : ¬ edgeInTriD4 L hEven e x t = false := by simp [he_in]
              rw [if_neg he_nf, zero_add]
              by_cases he'_in : edgeInTriD4 L hEven e' x t = true
              · rw [if_pos ⟨he_in, he'_in⟩]
              · rw [if_neg (fun h => he'_in h.2)]
                rw [triHolonomyD4_indep_of_not_mem_f169 L hEven e' x t (Bool.eq_false_iff.mpr he'_in)
                  (updateLinkD4 L ω₁ e u) (updateLinkD4 L ω₂ e u) (fun z hz => by
                    rw [hcomm u, hcomm2 u]; unfold updateLinkD4; simp [hz]), sub_self]
            · have he_f := Bool.eq_false_iff.mpr he_in
              rw [if_pos he_f, if_neg (fun h => he_in h.1), add_zero,
                  triHolonomyD4_indep_of_not_mem_f169 L hEven e x t he_f
                    (updateLinkD4 L ω₁ e u) (updateLinkD4 L ω₁ e 1) (fun z hz => by unfold updateLinkD4; simp [hz]),
                  triHolonomyD4_indep_of_not_mem_f169 L hEven e x t he_f
                    (updateLinkD4 L ω₂ e u) (updateLinkD4 L ω₂ e 1) (fun z hz => by unfold updateLinkD4; simp [hz])]
          linarith
        rw [hstep, hw₂_fac u, Real.exp_add]; ring
      let c_norm : ℝ := ∫ u : G, Real.exp (f u) ∂ν
      have hcn_pos : 0 < c_norm := by
        have h1 : Real.exp (-(3 / 2 * β)) ≤ c_norm := by
          calc _ = ∫ _u : G, Real.exp (-(3 / 2 * β)) ∂ν := by simp
            _ ≤ ∫ u : G, Real.exp (f u) ∂ν := integral_mono (integrable_const _)
                ((Real.continuous_exp.comp hf_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                (fun u => Real.exp_le_exp.mpr (abs_le.mp (hf_M u)).1)
        exact lt_of_lt_of_le (Real.exp_pos _) h1
      have hlhs1 : condExpLinkD4 L hEven β e H ω₁ = (∫ u : G, h₁ u * Real.exp (f u) ∂ν) / c_norm := by
        change (∫ u : G, h₁ u * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) /
               (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) = _
        have h1 : (∫ u : G, h₁ u * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) =
            Real.exp (c_diff + c_const2) * ∫ u : G, (h₁ u * Real.exp (f u)) * w₂_core u ∂μG := by
          rw [← integral_const_mul]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hw₁_fac u]; ring)
        have h2 : (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) =
            Real.exp (c_diff + c_const2) * ∫ u : G, Real.exp (f u) * w₂_core u ∂μG := by
          rw [← integral_const_mul]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hw₁_fac u]; ring)
        rw [h1, h2, mul_div_mul_left _ _ (ne_of_gt (Real.exp_pos _)),
            hν_int (fun u => h₁ u * Real.exp (f u)) (hh₁_c.mul (Real.continuous_exp.comp hf_c))]
        dsimp only [c_norm]
        rw [hν_int (fun u => Real.exp (f u)) (Real.continuous_exp.comp hf_c),
            div_div_div_cancel_right₀ (ne_of_gt hZ₂_pos)]
      have hlhs2 : condExpLinkD4 L hEven β e H ω₂ = ∫ u : G, h₂ u ∂ν := by
        change (∫ u : G, h₂ u * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) ∂μG) /
               (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) ∂μG) = _
        have h1 : (∫ u : G, h₂ u * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) ∂μG) =
            Real.exp c_const2 * ∫ u : G, h₂ u * w₂_core u ∂μG := by
          rw [← integral_const_mul]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hw₂_fac u]; ring)
        have h2 : (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) ∂μG) =
            Real.exp c_const2 * Z₂ := by
          rw [← integral_const_mul]; exact integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hw₂_fac u])
        rw [h1, h2, mul_div_mul_left _ _ (ne_of_gt (Real.exp_pos _)), hν_int h₂ hh₂_c]
      have hterm1 : |condExpLinkD4 L hEven β e H ω₁ - (∫ u : G, h₂ u * Real.exp (f u) ∂ν) / c_norm| ≤ b e' := by
        rw [hlhs1, ← sub_div, abs_div, abs_of_pos hcn_pos, div_le_iff₀ hcn_pos]
        calc |∫ u : G, h₁ u * Real.exp (f u) ∂ν - ∫ u : G, h₂ u * Real.exp (f u) ∂ν|
            = |∫ u : G, (h₁ u - h₂ u) * Real.exp (f u) ∂ν| := by
              rw [← integral_sub (f := fun u => h₁ u * Real.exp (f u)) (g := fun u => h₂ u * Real.exp (f u))
                ((hh₁_c.mul (Real.continuous_exp.comp hf_c)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                ((hh₂_c.mul (Real.continuous_exp.comp hf_c)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
              congr 1; exact integral_congr_ae (Filter.Eventually.of_forall fun _ => by ring)
          _ ≤ ∫ u : G, |(h₁ u - h₂ u) * Real.exp (f u)| ∂ν := by
              simpa only [Real.norm_eq_abs] using norm_integral_le_integral_norm (μ := ν) (fun u => (h₁ u - h₂ u) * Real.exp (f u))
          _ ≤ ∫ u : G, b e' * Real.exp (f u) ∂ν :=
              integral_mono
                ((((hh₁_c.sub hh₂_c).mul (Real.continuous_exp.comp hf_c)).abs).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                ((continuous_const.mul (Real.continuous_exp.comp hf_c)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                (fun u => by
                  rw [abs_mul, abs_of_pos (Real.exp_pos _)]
                  refine mul_le_mul_of_nonneg_right ?_ (le_of_lt (Real.exp_pos _))
                  dsimp [h₁, h₂]; rw [hcomm u, hcomm2 u]; exact hb e' (updateLinkD4 L ω e u) u₁ u₂)
          _ = b e' * c_norm := integral_const_mul _ _
      have hterm2 : |(∫ u : G, h₂ u * Real.exp (f u) ∂ν) / c_norm - condExpLinkD4 L hEven β e H ω₂| ≤ b e * α_edge := by
        rw [hlhs2]
        let qd : G → ℝ := fun u => Real.exp (f u) / c_norm
        have hqd_c : Continuous qd := (Real.continuous_exp.comp hf_c).div_const c_norm
        have hzero : ∫ u : G, (qd u - 1) ∂ν = 0 := by
          rw [integral_sub (hqd_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)) (integrable_const 1)]
          dsimp only [qd]; rw [integral_div, div_self (ne_of_gt hcn_pos)]; simp
        have habs_eq : ∫ u : G, |qd u - 1| ∂ν = 2 * ∫ u : G, max (qd u - 1) 0 ∂ν := by
          have hpt : ∀ u : G, max (qd u - 1) 0 = (1 / 2 : ℝ) * (|qd u - 1| + (qd u - 1)) := fun u => by
            by_cases h : 0 ≤ qd u - 1
            · rw [max_eq_left h, abs_of_nonneg h]; ring
            · have hlt := lt_of_not_ge h; rw [max_eq_right (le_of_lt hlt), abs_of_neg hlt]; ring
          have hm : ∫ u : G, max (qd u - 1) 0 ∂ν = (1 / 2 : ℝ) * ∫ u : G, |qd u - 1| ∂ν := by
            rw [integral_congr_ae (Filter.Eventually.of_forall hpt), integral_const_mul,
                integral_add (f := fun u => |qd u - 1|) (g := fun u => qd u - 1)
                  ((hqd_c.sub continuous_const).abs.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                  ((hqd_c.sub continuous_const).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)),
                hzero, add_zero]
          linarith
        obtain ⟨umax, _, hmax⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hh₂_c.continuousOn
        obtain ⟨umin, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hh₂_c.continuousOn
        let mid : ℝ := (h₂ umax + h₂ umin) / 2
        have hmid : ∀ u : G, |h₂ u - mid| ≤ b e / 2 := fun u => by
          have h1 : h₂ u ≤ h₂ umax := hmax (Set.mem_univ u)
          have h2 : h₂ umin ≤ h₂ u := hmin (Set.mem_univ u)
          have h3 : h₂ umax - h₂ umin ≤ b e := le_trans (le_abs_self _) (hb e ω₂ umax umin)
          dsimp only [mid]; rw [abs_le]; constructor <;> linarith
        have hrew_mid : (∫ u : G, h₂ u * Real.exp (f u) ∂ν) / c_norm - ∫ u : G, h₂ u ∂ν =
            ∫ u : G, (h₂ u - mid) * (qd u - 1) ∂ν := by
          rw [← integral_div, ← integral_sub (f := fun u => h₂ u * Real.exp (f u) / c_norm) (g := h₂)
              (((hh₂_c.mul (Real.continuous_exp.comp hf_c)).div_const c_norm).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
              (hh₂_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
          rw [integral_congr_ae (Filter.Eventually.of_forall fun u => by
                change h₂ u * Real.exp (f u) / c_norm - h₂ u = (h₂ u - mid) * (qd u - 1) + mid * (qd u - 1)
                dsimp only [qd]; ring),
              integral_add (f := fun u => (h₂ u - mid) * (qd u - 1)) (g := fun u => mid * (qd u - 1))
                (((hh₂_c.sub continuous_const).mul (hqd_c.sub continuous_const)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                ((continuous_const.mul (hqd_c.sub continuous_const)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)),
              integral_const_mul, hzero, mul_zero, add_zero]
        rw [hrew_mid]
        calc |∫ u : G, (h₂ u - mid) * (qd u - 1) ∂ν|
            ≤ ∫ u : G, |(h₂ u - mid) * (qd u - 1)| ∂ν := by
              simpa only [Real.norm_eq_abs] using norm_integral_le_integral_norm (μ := ν) (fun u => (h₂ u - mid) * (qd u - 1))
          _ ≤ ∫ u : G, (b e / 2) * |qd u - 1| ∂ν :=
              integral_mono
                ((((hh₂_c.sub continuous_const).mul (hqd_c.sub continuous_const)).abs).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                ((continuous_const.mul (hqd_c.sub continuous_const).abs).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                (fun u => by rw [abs_mul]; exact mul_le_mul_of_nonneg_right (hmid u) (abs_nonneg _))
          _ = (b e / 2) * ∫ u : G, |qd u - 1| ∂ν := integral_const_mul _ _
          _ = b e * ∫ u : G, max (qd u - 1) 0 ∂ν := by rw [habs_eq]; ring
          _ ≤ b e * α_edge := mul_le_mul_of_nonneg_left htv_bd (hb_nn e)
      calc |condExpLinkD4 L hEven β e H ω₁ - condExpLinkD4 L hEven β e H ω₂|
          = |(condExpLinkD4 L hEven β e H ω₁ - (∫ u : G, h₂ u * Real.exp (f u) ∂ν) / c_norm) +
             ((∫ u : G, h₂ u * Real.exp (f u) ∂ν) / c_norm - condExpLinkD4 L hEven β e H ω₂)| := by ring_nf
        _ ≤ _ := le_trans (abs_add_le _ _) (add_le_add hterm1 hterm2)
        _ = b e' + α_edge * b e := by ring
    · rw [if_neg hnbr]
      have := (d4_single_link_dobrushin_tilt_4d L hEven hL4 β hβ0 e H hH b hb_nn hb).2.1 e' ω u₁ u₂
      unfold stepOscD4 at this; simpa [heq, hnbr] using this

/-! ## Block 5: Rational `28016 / 28125 < 1` Threshold, Clustering & `Check 3A` (`0 ≤ β < 1 / 5`) -/

private theorem phi2_monotone_f169 (x M : ℝ) (hx : 0 < x) (hM : 0 < M) (hxM : x ≤ M) :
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
theorem weingarten22_pinsker_rate_lt_one_on_one_fifth (β : ℝ) (hβ0 : 0 < β) (hβ : β < (1 / 5 : ℝ)) :
    let φ8 : ℝ := (Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2
    let φ15 : ℝ := (Real.exp ((3 / 2 : ℝ) * β) - 1 - (3 / 2 : ℝ) * β) / ((3 / 2 : ℝ) * β) ^ 2
    let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + Real.sqrt (8 / 27 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
    16 * Real.sqrt ((1 / 2 : ℝ) * φ15 * e_f2) < 1 := by
  intro φ8 φ15 e_f2
  have he1 : Real.exp 1 < (272 / 100 : ℝ) := lt_trans Real.exp_one_lt_d9 (by norm_num)
  have hexp8 : Real.exp (8 / 5 : ℝ) < 5 := by
    have hpow : Real.exp (8 / 5 : ℝ) ^ 5 = Real.exp 1 ^ 8 := by
      rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]; norm_num
    have hlt : Real.exp (8 / 5 : ℝ) ^ 5 < (5 : ℝ) ^ 5 := by
      rw [hpow]
      calc Real.exp 1 ^ 8 < (272 / 100 : ℝ) ^ 8 := pow_lt_pow_left₀ he1 (le_of_lt (Real.exp_pos 1)) (by decide)
        _ < (5 : ℝ) ^ 5 := by norm_num
    by_contra hge; exact not_lt_of_ge (pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 5) (le_of_not_gt hge) 5) hlt
  have hexp15 : Real.exp (3 / 10 : ℝ) < (1351 / 1000 : ℝ) := by
    have hpow : Real.exp (3 / 10 : ℝ) ^ 10 = Real.exp 1 ^ 3 := by
      rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]; norm_num
    have hlt : Real.exp (3 / 10 : ℝ) ^ 10 < (1351 / 1000 : ℝ) ^ 10 := by
      rw [hpow]
      calc Real.exp 1 ^ 3 < (272 / 100 : ℝ) ^ 3 := pow_lt_pow_left₀ he1 (le_of_lt (Real.exp_pos 1)) (by decide)
        _ < (1351 / 1000 : ℝ) ^ 10 := by norm_num
    by_contra hge; exact not_lt_of_ge (pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 1351 / 1000) (le_of_not_gt hge) 10) hlt
  have hφ8_le : φ8 ≤ 15 / 16 := by
    calc φ8 ≤ (Real.exp (8 / 5 : ℝ) - 1 - 8 / 5) / (8 / 5 : ℝ) ^ 2 :=
          phi2_monotone_f169 (8 * β) (8 / 5) (by linarith) (by norm_num) (by linarith)
      _ ≤ (5 - 1 - 8 / 5) / (8 / 5 : ℝ) ^ 2 := div_le_div_of_nonneg_right (by linarith) (by norm_num)
      _ = 15 / 16 := by norm_num
  have hφ15_le : φ15 ≤ 17 / 30 := by
    calc φ15 ≤ (Real.exp (3 / 10 : ℝ) - 1 - 3 / 10) / (3 / 10 : ℝ) ^ 2 :=
          phi2_monotone_f169 ((3 / 2 : ℝ) * β) (3 / 10) (by linarith) (by norm_num) (by linarith)
      _ ≤ (1351 / 1000 - 1 - 3 / 10) / (3 / 10 : ℝ) ^ 2 := div_le_div_of_nonneg_right (by linarith) (by norm_num)
      _ = 17 / 30 := by norm_num
  have hsq827 : Real.sqrt (8 / 27 : ℝ) ≤ 11 / 20 := by
    exact (Real.sqrt_le_iff).mpr ⟨by norm_num, by norm_num⟩
  have hφ8_nn : 0 ≤ φ8 := div_nonneg (by linarith [Real.add_one_le_exp (8 * β)]) (sq_nonneg _)
  have hφ15_nn : 0 ≤ φ15 := div_nonneg (by linarith [Real.add_one_le_exp ((3 / 2 : ℝ) * β)]) (sq_nonneg _)
  have hb2 : β ^ 2 ≤ (1 / 5 : ℝ) ^ 2 := pow_le_pow_left₀ (le_of_lt hβ0) (le_of_lt hβ) 2
  have hb3 : β ^ 3 ≤ (1 / 5 : ℝ) ^ 3 := pow_le_pow_left₀ (le_of_lt hβ0) (le_of_lt hβ) 3
  have hb4 : β ^ 4 ≤ (1 / 5 : ℝ) ^ 4 := pow_le_pow_left₀ (le_of_lt hβ0) (le_of_lt hβ) 4
  have hef2_le : e_f2 ≤ (1 / 6 : ℝ) * (1 / 25) + (11 / 20 : ℝ) * (1 / 125) + (15 / 16 : ℝ) * (16 / 9) * (1 / 625) := by
    dsimp only [e_f2]
    have t1 : (1 / 6 : ℝ) * β ^ 2 ≤ (1 / 6 : ℝ) * (1 / 25) := by linarith
    have t2 : Real.sqrt (8 / 27 : ℝ) * β ^ 3 ≤ (11 / 20 : ℝ) * (1 / 125) := by
      calc _ ≤ (11 / 20 : ℝ) * β ^ 3 := mul_le_mul_of_nonneg_right hsq827 (by positivity)
        _ ≤ (11 / 20 : ℝ) * (1 / 125) := by linarith
    have t3 : φ8 * (16 / 9 : ℝ) * β ^ 4 ≤ (15 / 16 : ℝ) * (16 / 9) * (1 / 625) := by
      calc _ ≤ (15 / 16 : ℝ) * (16 / 9 : ℝ) * β ^ 4 :=
            mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right hφ8_le (by norm_num)) (by positivity)
        _ ≤ (15 / 16 : ℝ) * (16 / 9) * (1 / 625) := by linarith
    linarith
  have hef2_nn : 0 ≤ e_f2 := by dsimp only [e_f2]; positivity
  have harg_lt : (1 / 2 : ℝ) * φ15 * e_f2 < (1 / 16 : ℝ) ^ 2 := by
    calc (1 / 2 : ℝ) * φ15 * e_f2
        ≤ (1 / 2 : ℝ) * (17 / 30 : ℝ) * ((1 / 6 : ℝ) * (1 / 25) + (11 / 20 : ℝ) * (1 / 125) + (15 / 16 : ℝ) * (16 / 9) * (1 / 625)) :=
          mul_le_mul (by linarith) hef2_le hef2_nn (by norm_num)
      _ = (28016 / 28125 : ℝ) * (1 / 16 : ℝ) ^ 2 := by norm_num
      _ < (1 / 16 : ℝ) ^ 2 := by norm_num
  have hsqrt_lt : Real.sqrt ((1 / 2 : ℝ) * φ15 * e_f2) < 1 / 16 :=
    (Real.sqrt_lt' (by norm_num : (0 : ℝ) < 1 / 16)).mpr harg_lt
  linarith

private theorem abs_cov_le_quarter_osc_of_pos_exp_f169 {α : Type*}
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

private theorem wilsonCovD4_le_quarter_osc_f169 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (F H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) (hH : Continuous H)
    (BF BH : ℝ) (hBF : 0 ≤ BF) (hBH : 0 ≤ BH)
    (hF_osc : ∀ ω₁ ω₂, |F ω₁ - F ω₂| ≤ BF) (hH_osc : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ BH) :
    |wilsonCovD4 L hEven β F H| ≤ (1 / 4 : ℝ) * BF * BH := by
  let W := wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
  have hW_c : Continuous W := wilsonBoltzmannWeightD4_cont_f169 L hEven β
  have hZ_pos : 0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β :=
    pos_integral_of_pos_cont_f169 (wilsonHaarD4 L (SUNGroup 3)) W hW_c (fun _ => Real.exp_pos _)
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
  exact abs_cov_le_quarter_osc_of_pos_exp_f169 Continuous (wilsonExpectD4 L hEven β)
    (fun _ => continuous_const) (fun hf hg => hf.add hg) (fun hf hg => hf.sub hg)
    (fun hf hg => hf.mul hg) (fun _ {f} hf => continuous_const.mul hf)
    hE_one hE_add hE_smul hE_nonneg
    F H hF hH cF cH BF BH hBF hBH hcF hcH

/-- 4. **General `F169` `D₄` Weingarten `(2,2)` Pinsker weighted-sweep clustering** for any `β > 0`
       with `16 · α_edge(β) < 1`. -/
theorem d4_su3_weingarten22_dobrushin_clustering_gen_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (β : ℝ) (hβ : 0 < β)
    (hα_lt :
      let φ8 : ℝ := (Real.exp (8 * β) - 1 - 8 * β) / (8 * β) ^ 2
      let φ15 : ℝ := (Real.exp ((3 / 2 : ℝ) * β) - 1 - (3 / 2 : ℝ) * β) / ((3 / 2 : ℝ) * β) ^ 2
      let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + Real.sqrt (8 / 27 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
      16 * Real.sqrt ((1 / 2 : ℝ) * φ15 * e_f2) < 1)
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
    let φ15 : ℝ := (Real.exp ((3 / 2 : ℝ) * β) - 1 - (3 / 2 : ℝ) * β) / ((3 / 2 : ℝ) * β) ^ 2
    let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + Real.sqrt (8 / 27 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
    let α : ℝ := 16 * Real.sqrt ((1 / 2 : ℝ) * φ15 * e_f2)
    |wilsonCovD4 L hEven β F H| ≤
      (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) := by
  intro φ8 φ15 e_f2 α
  set α_edge : ℝ := Real.sqrt ((1 / 2 : ℝ) * φ15 * e_f2)
  have hα_eq : 16 * α_edge = α := rfl
  have hαe_nn : 0 ≤ α_edge := Real.sqrt_nonneg _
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
              have hd := nbrLinks16D4_time_dist_step_f169 L hEven e v (List.mem_toFinset.mp hv) t₀ ht₀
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
        exact ⟨condExpLinkD4_cont_f169 L hEven β e _ hi_c,
               hstep_nn e _ hi_nn,
               d4_su3_weingarten22_single_link_dobrushin_tilt_4d L hEven hL4 β hβ e _ hi_c _ hi_nn hi_b,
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
    have hα_pos : 0 < α := by
      have : 0 < (1 / 2 : ℝ) * φ15 * e_f2 := by
        have hφ8p : 0 < φ8 := div_pos (by linarith [Real.add_one_lt_exp (show 8 * β ≠ 0 by linarith)]) (sq_pos_of_pos (by linarith))
        have hφ15p : 0 < φ15 := div_pos (by linarith [Real.add_one_lt_exp (show (3 / 2 : ℝ) * β ≠ 0 by linarith)]) (sq_pos_of_pos (by linarith))
        have hef2p : 0 < e_f2 := by dsimp only [e_f2]; positivity
        positivity
      exact mul_pos (by norm_num) (Real.sqrt_pos.mpr this)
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
      have hd := diff_le_sum_osc_f169 ((sweepLinksD4 L hEven β es)^[n] H)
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
    have hcov := wilsonCovD4_le_quarter_osc_f169 L hEven β F _ hF hHn_c oscF _ hoscF_nn
      (mul_nonneg hb_sum_nn (add_nonneg (pow_nonneg hα_nn _) (pow_nonneg hα_nn _))) hoscF hHn_osc
    linarith
  have htend : Tendsto (fun n : ℕ =>
      (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * (α ^ (d_F - d_G) + α ^ n)) atTop
      (𝓝 ((1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G))) := by
    have h0 := tendsto_pow_atTop_nhds_zero_of_lt_one hα_nn hα_lt
    simpa only [add_zero] using (h0.const_add (α ^ (d_F - d_G))).const_mul ((1 / 4 : ℝ) * oscF * ∑ v ∈ S_G, b0 v)
  exact ge_of_tendsto htend (Filter.Eventually.of_forall hcov_n)

/-- 5. **Unconditional `Check 3A` Uniform-in-`L` Exponential Clustering on `0 ≤ β < 1 / 5`**
       (`+40.00%` over `F168`'s `1/7`, `+140.00%` over `F167`'s `1/12`, `+220.00%` over `F164`'s `1/16`). -/
theorem d4_su3_weingarten22_dobrushin_check3a_one_fifth_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 5 : ℝ)) :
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
    let φ15 : ℝ := (Real.exp ((3 / 2 : ℝ) * β) - 1 - (3 / 2 : ℝ) * β) / ((3 / 2 : ℝ) * β) ^ 2
    let e_f2 : ℝ := (1 / 6 : ℝ) * β ^ 2 + Real.sqrt (8 / 27 : ℝ) * β ^ 3 + φ8 * (16 / 9 : ℝ) * β ^ 4
    let α : ℝ := 16 * Real.sqrt ((1 / 2 : ℝ) * φ15 * e_f2)
    have hα_pos : 0 < α := by
      have hφ8p : 0 < φ8 := div_pos (by linarith [Real.add_one_lt_exp (show 8 * β ≠ 0 by linarith)]) (sq_pos_of_pos (by linarith))
      have hφ15p : 0 < φ15 := div_pos (by linarith [Real.add_one_lt_exp (show (3 / 2 : ℝ) * β ≠ 0 by linarith)]) (sq_pos_of_pos (by linarith))
      have hef2p : 0 < e_f2 := by dsimp only [e_f2]; positivity
      exact mul_pos (by norm_num) (Real.sqrt_pos.mpr (by positivity))
    have hα_lt : α < 1 := weingarten22_pinsker_rate_lt_one_on_one_fifth β hβp hβ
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
          · rw [dif_pos h, torusTimeDist_self_f169]; exact Nat.zero_le 1
          · rw [dif_neg h]; exact torusTimeDist_shift_le_one_f169 L hEven z a
        · unfold edgeOfRootD4; by_cases h : c.val < 12
          · rw [dif_pos h]; exact torusTimeDist_shift_le_one_f169 L hEven z a
          · rw [dif_neg h]
            have hsum : ∀ μ : Fin 4, rootD4 a μ + rootD4 c μ = rootD4 b μ := by
              have hvec : ∀ (t0 : Fin 96) (μ : Fin 4),
                  rootD4 (tri96 t0).1 μ + rootD4 (tri96 t0).2.2 μ = rootD4 (tri96 t0).2.1 μ := by decide
              intro μ; have := hvec t μ; simpa only [htr] using this
            rw [shiftSiteD4_add_f169 L hEven z a c b hsum]; exact torusTimeDist_shift_le_one_f169 L hEven z b
        · unfold edgeOfRootD4; by_cases h : b.val < 12
          · rw [dif_pos h, torusTimeDist_self_f169]; exact Nat.zero_le 1
          · rw [dif_neg h]; exact torusTimeDist_shift_le_one_f169 L hEven z b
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
      have hcl := d4_su3_weingarten22_dobrushin_clustering_gen_4d L hEven hL4 β hβp hα_lt S_F S_G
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
            rw [triHolonomyD4_indep_of_not_mem_f169 L hEven v y t₂ hnf
              (updateLinkD4 L ω v u₁) (updateLinkD4 L ω v u₂)
              (fun z hz => by unfold updateLinkD4; simp [hz]), sub_self, abs_zero])
        y.1.1.val y.1.1.isLt (dt - 1) 1
        (fun u hu => by
          have hd1 := htri_dist x t₁ u hu
          have htri := torusTimeDist_tri_f169 L x.1.1.val u.1.1.1.val y.1.1.val x.1.1.isLt u.1.1.1.isLt y.1.1.isLt
          rw [torusTimeDist_sym_f169 L u.1.1.1.val x.1.1.val] at hd1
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
    · have hb := wilsonCovD4_le_quarter_osc_f169 L hEven β _ _ (hchi_c x t₁) (hchi_c y t₂)
        (3 / 2) (3 / 2) (by norm_num) (by norm_num)
        (fun _ _ => su3_char_lower_bound_neg_half_and_sharp_diam.2.1 _ _)
        (fun _ _ => su3_char_lower_bound_neg_half_and_sharp_diam.2.1 _ _)
      have hpow_le : α ^ 2 ≤ α ^ dt := pow_le_pow_of_le_one (le_of_lt hα_pos) (le_of_lt hα_lt) (Nat.le_of_lt (Nat.lt_of_not_ge hdt))
      have h1 : (1 : ℝ) ≤ α ^ dt / α ^ 2 := (one_le_div (pow_pos hα_pos 2)).mpr hpow_le
      calc |wilsonCovD4 L hEven β _ _| ≤ 9 / 16 := by linarith
        _ ≤ 27 / 16 := by norm_num
        _ ≤ (27 / 16 : ℝ) * (α ^ dt / α ^ 2) := by linarith
        _ = (27 / 16 : ℝ) / α ^ 2 * α ^ dt := by ring

/-- 6. **Milestone `F169` Capstone (Strictly Preserving `WitnessBoundSUN3Tier2HorizonLock true false false`):**
       Bundles exact `SU(3)` Weingarten `(2,2)` fourth-moment character bounds (`1/108` and `1/12`),
       the exact rational `28016 / 28125 < 1` threshold verification on `(0, 1/5)`, and the
       unconditional `Check 3A` uniform-in-`L` exponential clustering theorem on
       `wilsonHaarD4 L (SUNGroup 3)` (`+40.00%` over `F168`, `+140.00%` over `F167`,
       `+220.00%` over `F164`). -/
theorem milestone_f169_su3_weingarten22_pinsker_dobrushin_capstone_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 5 : ℝ))
    (hlock : UniformLCrossoverAnalyticTransferGapBochner.WitnessBoundSUN3Tier2HorizonLock true false false) :
    UniformLCrossoverAnalyticTransferGapBochner.WitnessBoundSUN3Tier2HorizonLock true false false ∧
    (∀ V : SUNGroup 3, ∫ u : SUNGroup 3, sunChar 3 (u * V) ^ 4 ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) = 1 / 108) ∧
    (∀ W₁ W₂ : SUNGroup 3, ∫ u : SUNGroup 3, (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 4 ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) ≤ 1 / 12) ∧
    (∃ m₀ : ℝ, 0 < m₀ ∧
      ∃ C : ℝ, 0 < C ∧
        ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
          ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
            |wilsonCovD4 L hEven β
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
              C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ))) :=
  ⟨
    hlock,
    su3_haar_fourth_moment_char_and_diff_bounds.1,
    su3_haar_fourth_moment_char_and_diff_bounds.2,
    d4_su3_weingarten22_dobrushin_check3a_one_fifth_4d β hβ0 hβ
  ⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF169SU3Weingarten22PinskerDobrushinOneFifthBridge

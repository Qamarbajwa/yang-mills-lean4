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

/-!
# Milestone F168: Exact `SU(3)` Schur–Pinsker Dobrushin Window (`0 ≤ β < 1 / 7`, `+71.43%` over `F167`)

Author: Qamar Munawer (ai is being used as a tool.)
Epistemic Tier:
  - Tier 1A (strictly proved in Lean 4 below; 0 sorry, 0 custom axioms):
    1. Scalar Csiszar–Pinsker inequality `3(t - 1)² ≤ (2t + 4)(t log t - t + 1)` (`t > 0`),
       second-order exponential bound `exp x - 1 - x ≤ (1/2) exp M · x²` (`|x| ≤ M`), and
       tilted-measure Pinsker total-variation inequality `d_TV(ν, ν_f) ≤ √((1/4) exp M ∫ f² dν)`.
    2. Exact `SU(3)` Haar Schur orthogonality via center/diagonal/signed-permutation invariance:
       - `∫ sunChar 3 (u * W) ∂μ = 0`
       - `∫ u_{ij} * u_{kl} ∂μ = 0`
       - `∫ u_{ij} * star(u_{kl}) ∂μ = (1/3) δ_{ik} δ_{jl}`
       - `∫ (sunChar 3 (u * W₁) - sunChar 3 (u * W₂))² ∂μ = (1/9)(1 - sunChar 3 (W₁ * W₂⁻¹)) ≤ 1/6`.
    3. Elementary `e^x ≥ 1 + x` lower bound `Z_s ≥ 1` + double-count `|S_e| ≤ 24` giving `w₂/Z₂ ≤ exp(8 β)`.
    4. Exact Pinsker–Schur single-link Dobrushin weight `α_edge(β) = (1 / √24) · exp(4.75 β) · β`.
    5. Unconditional `Check 3A` uniform-in-`L` clustering on **`0 ≤ β < 1 / 7`** (`+71.43%` over
       `F167`'s `1/12`, **`+128.57%` over `F164`'s `1/16`**) via `48 / 49 < 1` and `Real.exp_one_lt_d9`.
    6. Fused `F165` `Δt = 2` OS correlator decay on `0 ≤ β < 1 / 7` with prefactor `27 / 16`.
  - Epistemic Lock (Tier 2):
    `WitnessBoundSUN3Tier2HorizonLock true false false` stays 100% untouched; Wall 1 (`[1/7, β_max]`),
    Wall 2 (`rem(V)` RG), Wall 3 (`m_phys > 0`), Hypothesis 4.1, and all 4 Clay Millennium Problems
    remain strictly OPEN.
-/

set_option linter.style.longLine false
set_option maxRecDepth 20000
set_option maxHeartbeats 800000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF168SU3PinskerSchurDobrushinOneSeventhBridge

open scoped BigOperators ENNReal Matrix ComplexConjugate
open MeasureTheory Measure Topology TopologicalSpace Set Filter
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF161TypedTier2TargetSpecBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF162D4LatticeActionAndFlag1AGaugeInvarianceBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF163D4SiteReflectionOSPositivityAndTwoStepPSDBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF164D4StrongCouplingDobrushinUniformClusteringBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF165D4TwoStepTimeShiftLogConvexityAndSpectralDecayBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF167SU3SharpDobrushinAndNeumannResolventBridge

/-! ## Block 1: Scalar Csiszar–Pinsker, Quadratic Exp Bound & Tilted-Measure TV Bound -/

private theorem scalar_pinsker_csiszar_f168 (t : ℝ) (ht : 0 < t) :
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
            exact hg1_mono (Set.mem_Ioi.mpr zero_lt_one) (Set.mem_Ioi.mpr hxp) (le_of_lt hgt))
      rw [← hg_zero]; exact hmono (Set.mem_Ici.mpr le_rfl) (Set.mem_Ici.mpr h1) h1
    · have hlt : t ≤ 1 := le_of_not_ge h1
      have hanti : AntitoneOn g (Set.Ioc 0 1) :=
        antitoneOn_of_deriv_nonpos (convex_Ioc 0 1)
          (fun x hx => (hg_deriv x hx.1).continuousAt.continuousWithinAt)
          (fun x hx => (hg_deriv x ((by simpa [interior_Ioc] using hx : x ∈ Set.Ioo 0 1).1)).differentiableAt.differentiableWithinAt)
          (fun x hx => by
            have hmem : x ∈ Set.Ioo 0 1 := by simpa [interior_Ioc] using hx
            rw [(hg_deriv x hmem.1).deriv, ← hg1_zero]
            exact hg1_mono (Set.mem_Ioi.mpr hmem.1) (Set.mem_Ioi.mpr zero_lt_one) (le_of_lt hmem.2))
      rw [← hg_zero]; exact hanti ⟨ht, hlt⟩ ⟨zero_lt_one, le_rfl⟩ hlt
  dsimp only [g] at hg_nn; linarith

private theorem exp_sub_one_sub_le_half_exp_sq_f168 (x M : ℝ) (hx : |x| ≤ M) :
    Real.exp x - 1 - x ≤ (1 / 2 : ℝ) * Real.exp M * x ^ 2 := by
  let h : ℝ → ℝ := fun y => (1 / 2 : ℝ) * Real.exp M * y ^ 2 - (Real.exp y - 1 - y)
  let h1 : ℝ → ℝ := fun y => Real.exp M * y - (Real.exp y - 1)
  have hh_d : ∀ y : ℝ, HasDerivAt h (h1 y) y := by
    intro y
    have hq : HasDerivAt (fun z : ℝ => (1 / 2 : ℝ) * Real.exp M * z ^ 2) (Real.exp M * y) y :=
      ((hasDerivAt_pow 2 y).const_mul ((1 / 2 : ℝ) * Real.exp M)).congr_deriv (by ring)
    have he : HasDerivAt (fun z : ℝ => Real.exp z - 1 - z) (Real.exp y - 1) y :=
      (((Real.hasDerivAt_exp y).sub_const (1 : ℝ)).sub (hasDerivAt_id y)).congr_deriv (by ring)
    exact hq.sub he
  have hh1_d : ∀ y : ℝ, HasDerivAt h1 (Real.exp M - Real.exp y) y := by
    intro y
    have h1l : HasDerivAt (fun z : ℝ => Real.exp M * z) (Real.exp M) y :=
      ((hasDerivAt_id y).const_mul (Real.exp M)).congr_deriv (by ring)
    have h2l : HasDerivAt (fun z : ℝ => Real.exp z - 1) (Real.exp y) y :=
      ((Real.hasDerivAt_exp y).sub_const (1 : ℝ)).congr_deriv (by ring)
    exact h1l.sub h2l
  have hh1_mono : MonotoneOn h1 (Set.Iic M) :=
    monotoneOn_of_deriv_nonneg (convex_Iic M)
      (fun y _ => (hh1_d y).continuousAt.continuousWithinAt)
      (fun y _ => (hh1_d y).differentiableAt.differentiableWithinAt)
      (fun y hy => by
        rw [(hh1_d y).deriv]
        have : y ≤ M := le_of_lt (by simpa [interior_Iic] using hy)
        linarith [Real.exp_le_exp.mpr this])
  have hM0 : 0 ≤ M := le_trans (abs_nonneg x) hx
  have hx_le : x ≤ M := (abs_le.mp hx).2
  have hh0 : h 0 = 0 := by dsimp [h]; simp
  have hh10 : h1 0 = 0 := by dsimp [h1]; simp
  have hh_nn : 0 ≤ h x := by
    by_cases h0 : 0 ≤ x
    · have hmono : MonotoneOn h (Set.Icc 0 M) :=
        monotoneOn_of_deriv_nonneg (convex_Icc 0 M)
          (fun y _ => (hh_d y).continuousAt.continuousWithinAt)
          (fun y _ => (hh_d y).differentiableAt.differentiableWithinAt)
          (fun y hy => by
            have hm : y ∈ Set.Ioo 0 M := by simpa [interior_Icc] using hy
            rw [(hh_d y).deriv, ← hh10]
            exact hh1_mono (Set.mem_Iic.mpr hM0) (Set.mem_Iic.mpr (le_of_lt hm.2)) (le_of_lt hm.1))
      rw [← hh0]; exact hmono ⟨le_rfl, hM0⟩ ⟨h0, hx_le⟩ h0
    · have hle : x ≤ 0 := le_of_not_ge h0
      have hanti : AntitoneOn h (Set.Iic 0) :=
        antitoneOn_of_deriv_nonpos (convex_Iic 0)
          (fun y _ => (hh_d y).continuousAt.continuousWithinAt)
          (fun y _ => (hh_d y).differentiableAt.differentiableWithinAt)
          (fun y hy => by
            have hm : y < 0 := by simpa [interior_Iic] using hy
            rw [(hh_d y).deriv, ← hh10]
            exact hh1_mono (Set.mem_Iic.mpr (le_trans (le_of_lt hm) hM0)) (Set.mem_Iic.mpr hM0) (le_of_lt hm))
      rw [← hh0]; exact hanti (Set.mem_Iic.mpr hle) (Set.mem_Iic.mpr le_rfl) hle
  dsimp only [h] at hh_nn; linarith

private theorem measure_pinsker_tilt_tv_le_f168 {α : Type*}
    [TopologicalSpace α] [CompactSpace α] [MeasurableSpace α] [BorelSpace α]
    (ν : Measure α) [IsProbabilityMeasure ν]
    (f : α → ℝ) (hf_c : Continuous f) (M : ℝ) (hM_nn : 0 ≤ M) (hfM : ∀ u, |f u| ≤ M) :
    let c : ℝ := ∫ u, Real.exp (f u) ∂ν
    ∫ u, max (Real.exp (f u) / c - 1) 0 ∂ν ≤
      Real.sqrt ((1 / 4 : ℝ) * Real.exp M * ∫ u, f u ^ 2 ∂ν) := by
  intro c
  have hInt : ∀ (φ : α → ℝ), Continuous φ → Integrable φ ν := fun _ hφ =>
    hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have he_c : Continuous (fun u => Real.exp (f u)) := Real.continuous_exp.comp hf_c
  have he_int : Integrable (fun u => Real.exp (f u)) ν := hInt _ he_c
  have hf_int : Integrable f ν := hInt _ hf_c
  have hc_pos : 0 < c := by
    have hlow : ∀ u, Real.exp (-M) ≤ Real.exp (f u) := fun u => Real.exp_le_exp.mpr (abs_le.mp (hfM u)).1
    have hi : Real.exp (-M) ≤ c := by
      calc Real.exp (-M) = ∫ _u, Real.exp (-M) ∂ν := by simp
        _ ≤ ∫ u, Real.exp (f u) ∂ν := integral_mono (integrable_const _) he_int hlow
    exact lt_of_lt_of_le (Real.exp_pos _) hi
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
  have habs_swap : ∀ u, |qd u - 1| = |ρ u - 1| * qd u := by
    intro u
    have hprod : ρ u * qd u = 1 := by
      dsimp only [ρ, qd]
      rw [div_mul_div_comm, mul_comm (Real.exp (f u)) c,
          div_self (mul_ne_zero (ne_of_gt hc_pos) (ne_of_gt (Real.exp_pos _)))]
    have h1 : (ρ u - 1) * qd u = 1 - qd u := by rw [sub_mul, one_mul, hprod]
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
    have hpt : ∀ u, t2f u = 2 + 4 * qd u := by
      intro u; dsimp only [t2f, denom]
      have hprod : ρ u * qd u = 1 := by
        dsimp only [ρ, qd]
        rw [div_mul_div_comm, mul_comm (Real.exp (f u)) c,
            div_self (mul_ne_zero (ne_of_gt hc_pos) (ne_of_gt (Real.exp_pos _)))]
      rw [add_mul, mul_assoc, hprod, mul_one]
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
    have hpin := scalar_pinsker_csiszar_f168 (ρ u) (hρ_pos u)
    have hd : (ρ u - 1) ^ 2 / denom u ≤ (1 / 3 : ℝ) * kl u := by
      rw [div_le_iff₀ (hden_pos u)]; dsimp only [denom, kl] at hpin ⊢; linarith
    dsimp only [t1f]
    calc (ρ u - 1) ^ 2 / denom u * qd u ≤ ((1 / 3 : ℝ) * kl u) * qd u :=
          mul_le_mul_of_nonneg_right hd (le_of_lt (hqd_pos u))
      _ = (1 / 3 : ℝ) * (kl u * qd u) := by ring
  have hkl_eq : ∫ u, kl u * qd u ∂ν = Real.log c - ∫ u, f u ∂ν := by
    have hpt : ∀ u, kl u * qd u = (Real.log c - f u) + (qd u - 1) := by
      intro u; dsimp only [kl]
      have hlog : Real.log (ρ u) = Real.log c - f u := by
        dsimp only [ρ]; rw [Real.log_div (ne_of_gt hc_pos) (ne_of_gt (Real.exp_pos _)), Real.log_exp]
      have hprod : ρ u * qd u = 1 := by
        dsimp only [ρ, qd]
        rw [div_mul_div_comm, mul_comm (Real.exp (f u)) c,
            div_self (mul_ne_zero (ne_of_gt hc_pos) (ne_of_gt (Real.exp_pos _)))]
      rw [hlog]
      calc (ρ u * (Real.log c - f u) - ρ u + 1) * qd u
          = (ρ u * qd u) * (Real.log c - f u) - (ρ u * qd u) + qd u := by ring
        _ = (Real.log c - f u) + (qd u - 1) := by rw [hprod]; ring
    rw [integral_congr_ae (Filter.Eventually.of_forall hpt),
        integral_add (f := fun u => Real.log c - f u) (g := fun u => qd u - 1)
          (hInt _ (continuous_const.sub hf_c)) (hInt _ (hqd_c.sub continuous_const)),
        hsum_zero, add_zero, integral_sub (integrable_const _) hf_int]
    simp
  have hkl_le : ∫ u, kl u * qd u ∂ν ≤ (1 / 2 : ℝ) * Real.exp M * ∫ u, f u ^ 2 ∂ν := by
    rw [hkl_eq]
    have hlog_c : Real.log c ≤ c - 1 := Real.log_le_sub_one_of_pos hc_pos
    have h1 : ∫ u, (Real.exp (f u) - 1 - f u) ∂ν = c - 1 - ∫ u, f u ∂ν := by
      rw [integral_sub (f := fun u => Real.exp (f u) - 1) (g := f) (he_int.sub (integrable_const 1)) hf_int,
          integral_sub (f := fun u => Real.exp (f u)) (g := fun _ => (1 : ℝ)) he_int (integrable_const 1)]
      simp [c]
    have h2 : ∫ u, (Real.exp (f u) - 1 - f u) ∂ν ≤ (1 / 2 : ℝ) * Real.exp M * ∫ u, f u ^ 2 ∂ν := by
      rw [← integral_const_mul]
      exact integral_mono (hInt _ ((he_c.sub continuous_const).sub hf_c))
        (hInt _ (continuous_const.mul (hf_c.pow 2)))
        (fun u => exp_sub_one_sub_le_half_exp_sq_f168 (f u) M (hfM u))
    linarith
  have htv_sq : (∫ u, max (qd u - 1) 0 ∂ν) ^ 2 ≤ (1 / 4 : ℝ) * Real.exp M * ∫ u, f u ^ 2 ∂ν := by
    have hrew : ∫ u, max (qd u - 1) 0 ∂ν = (1 / 2 : ℝ) * ∫ u, tcf u ∂ν := by
      rw [htv_eq]; congr 1; exact integral_congr_ae (Filter.Eventually.of_forall habs_swap)
    rw [hrew]; nlinarith [hcs_sq, hI1_le, hkl_le]
  have htv_nn : 0 ≤ ∫ u, max (qd u - 1) 0 ∂ν := integral_nonneg fun _ => le_max_right _ _
  calc ∫ u, max (qd u - 1) 0 ∂ν
      = Real.sqrt ((∫ u, max (qd u - 1) 0 ∂ν) ^ 2) := (Real.sqrt_sq htv_nn).symm
    _ ≤ Real.sqrt ((1 / 4 : ℝ) * Real.exp M * ∫ u, f u ^ 2 ∂ν) := Real.sqrt_le_sqrt htv_sq

/-! ## Block 2: Exact `SU(3)` Haar Schur Orthogonality & `1 / 6` Second-Moment Bound -/

private theorem su3_center_omega_f168 :
    ∃ (Z : SUNGroup 3),
      Z.1 = (⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩ : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) ∧
      (⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩ : ℂ) ≠ 1 ∧
      (⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩ : ℂ) * (⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩ : ℂ) ≠ 1 := by
  let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
  have hsq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num)
  have hω_ns : ω * star ω = 1 := by
    apply Complex.ext
    · simp only [ω, Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]
      nlinarith [hsq3]
    · simp only [ω, Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]
      ring
  have hω2 : ω * ω = ⟨-(1 / 2 : ℝ), -(Real.sqrt 3 / 2)⟩ := by
    apply Complex.ext
    · simp only [ω, Complex.mul_re]; nlinarith [hsq3]
    · simp only [ω, Complex.mul_im]; ring
  have hω3 : ω * (ω * ω) = 1 := by
    rw [hω2]; apply Complex.ext
    · simp only [ω, Complex.mul_re, Complex.one_re]; nlinarith [hsq3]
    · simp only [ω, Complex.mul_im, Complex.one_im]; ring
  have hunit : (ω • (1 : Matrix (Fin 3) (Fin 3) ℂ)) ∈ Matrix.unitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_unitaryGroup_iff]
    rw [star_smul, star_one, Matrix.smul_mul, Matrix.mul_smul, mul_one, smul_smul,
        show ω * star ω = 1 from hω_ns, one_smul]
  have hdet : Matrix.det (ω • (1 : Matrix (Fin 3) (Fin 3) ℂ)) = 1 := by
    rw [Matrix.det_smul, Matrix.det_one, mul_one, Fintype.card_fin]
    calc ω ^ 3 = ω * (ω * ω) := by ring
      _ = 1 := hω3
  refine ⟨⟨ω • 1, Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hunit, hdet⟩⟩, rfl, ?_, ?_⟩
  · intro h; have := congrArg Complex.re h; dsimp only [ω] at this; norm_num at this
  · intro h; rw [hω2] at h; have := congrArg Complex.re h; norm_num at this

private theorem su3_diag_sign_f168 (d0 d1 d2 : ℂ)
    (h0 : d0 * star d0 = 1) (h1 : d1 * star d1 = 1) (h2 : d2 * star d2 = 1)
    (hdet : d0 * d1 * d2 = 1) :
    ∃ (D : SUNGroup 3), D.1 = Matrix.diagonal ![d0, d1, d2] := by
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
    rw [Matrix.det_diagonal, Fin.prod_univ_three]
    simpa [d, mul_assoc] using hdet
  exact ⟨⟨Matrix.diagonal d, Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hunit, hd_eq⟩⟩, rfl⟩

private theorem su3_perm01_f168 :
    ∃ (P : SUNGroup 3), P.1 = ![![0, -1, 0], ![1, 0, 0], ![0, 0, 1]] := by
  let p : Matrix (Fin 3) (Fin 3) ℂ := ![![0, -1, 0], ![1, 0, 0], ![0, 0, 1]]
  have hunit : p ∈ Matrix.unitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose]
    ext i j; fin_cases i <;> fin_cases j <;>
      simp only [Matrix.mul_apply, Fin.sum_univ_three, Matrix.conjTranspose_apply, Matrix.one_apply] <;>
      simp [p]
  have hdet : Matrix.det p = 1 := by rw [Matrix.det_fin_three]; simp [p]
  exact ⟨⟨p, Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hunit, hdet⟩⟩, rfl⟩

private theorem su3_perm12_f168 :
    ∃ (P : SUNGroup 3), P.1 = ![![1, 0, 0], ![0, 0, -1], ![0, 1, 0]] := by
  let p : Matrix (Fin 3) (Fin 3) ℂ := ![![1, 0, 0], ![0, 0, -1], ![0, 1, 0]]
  have hunit : p ∈ Matrix.unitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose]
    ext i j; fin_cases i <;> fin_cases j <;>
      simp only [Matrix.mul_apply, Fin.sum_univ_three, Matrix.conjTranspose_apply, Matrix.one_apply] <;>
      simp [p]
  have hdet : Matrix.det p = 1 := by rw [Matrix.det_fin_three]; simp [p]
  exact ⟨⟨p, Matrix.mem_specialUnitaryGroup_iff.mpr ⟨hunit, hdet⟩⟩, rfl⟩

private theorem sunChar3_eq_trace_re_f168 (U : SUNGroup 3) :
    sunChar 3 U = (1 / 3 : ℝ) * (Matrix.trace U.1).re := by
  unfold sunChar Matrix.trace Matrix.diag
  rw [Complex.re_sum]; norm_num

private theorem su3_entry_cont_f168 (i j : Fin 3) :
    Continuous (fun u : SUNGroup 3 => u.1 i j) :=
  (continuous_apply j).comp ((continuous_apply i).comp continuous_subtype_val)

private theorem su3_haar_mean_zero_f168 (W : SUNGroup 3) :
    ∫ u : SUNGroup 3, sunChar 3 (u * W) ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) = 0 := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  haveI : μG.IsMulRightInvariant := ⟨fun g => by
    let cg := Measure.haarScalarFactor (Measure.map (· * g) μG) μG
    have hMap : Measure.map (· * g) μG = cg • μG :=
      Measure.isMulLeftInvariant_eq_smul (Measure.map (· * g) μG) μG
    have hUniv : (Measure.map (· * g) μG) Set.univ = (cg • μG) Set.univ :=
      congrArg (fun ν => ν Set.univ) hMap
    rw [Measure.map_apply (continuous_mul_const g).measurable MeasurableSet.univ,
        Set.preimage_univ, Measure.smul_apply, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hUniv
    have hcg : cg = 1 := ENNReal.coe_eq_one.mp hUniv.symm
    rw [hMap, hcg, one_smul]⟩
  obtain ⟨Z, hZ_eq, hω_ne1, _⟩ := su3_center_omega_f168
  let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
  have hshift : ∫ u : SUNGroup 3, Matrix.trace ((Z * u).1 * W.1) ∂μG =
      ∫ u : SUNGroup 3, Matrix.trace (u.1 * W.1) ∂μG :=
    integral_mul_left_eq_self (fun u : SUNGroup 3 => Matrix.trace (u.1 * W.1)) Z
  have hmul : ∫ u : SUNGroup 3, Matrix.trace ((Z * u).1 * W.1) ∂μG =
      ω * ∫ u : SUNGroup 3, Matrix.trace (u.1 * W.1) ∂μG := by
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    change Matrix.trace ((Z.1 * u.1) * W.1) = ω * Matrix.trace (u.1 * W.1)
    rw [hZ_eq, Matrix.smul_mul, one_mul, Matrix.smul_mul, Matrix.trace_smul, smul_eq_mul]
  have htr0 : ∫ u : SUNGroup 3, Matrix.trace (u.1 * W.1) ∂μG = 0 := by
    have heq : (ω - 1) * ∫ u : SUNGroup 3, Matrix.trace (u.1 * W.1) ∂μG = 0 := by
      calc _ = ω * ∫ u : SUNGroup 3, Matrix.trace (u.1 * W.1) ∂μG -
            ∫ u : SUNGroup 3, Matrix.trace (u.1 * W.1) ∂μG := by ring
        _ = 0 := by rw [← hmul, hshift, sub_self]
    exact (mul_eq_zero.mp heq).resolve_left (sub_ne_zero.mpr hω_ne1)
  have htr_c : Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * W.1)) := by
    change Continuous (fun u : SUNGroup 3 => ∑ i : Fin 3, ∑ j : Fin 3, u.1 i j * W.1 j i)
    exact continuous_finsetSum Finset.univ fun i _ =>
      continuous_finsetSum Finset.univ fun j _ => (su3_entry_cont_f168 i j).mul continuous_const
  have hre : ∫ u : SUNGroup 3, (Matrix.trace (u.1 * W.1)).re ∂μG = 0 := by
    have hcomp := Complex.reCLM.integral_comp_comm
      (μ := μG) (φ := fun u : SUNGroup 3 => Matrix.trace (u.1 * W.1))
      (htr_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
    change ∫ u : SUNGroup 3, (Matrix.trace (u.1 * W.1)).re ∂μG =
      (∫ u : SUNGroup 3, Matrix.trace (u.1 * W.1) ∂μG).re at hcomp
    rw [hcomp, htr0]; simp
  have hsc : ∀ u : SUNGroup 3, sunChar 3 (u * W) = (1 / 3 : ℝ) * (Matrix.trace (u.1 * W.1)).re :=
    fun u => sunChar3_eq_trace_re_f168 (u * W)
  rw [integral_congr_ae (Filter.Eventually.of_forall hsc), integral_const_mul, hre, mul_zero]

private theorem su3_haar_no_conj_f168 (i j k l : Fin 3) :
    ∫ u : SUNGroup 3, u.1 i j * u.1 k l ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) = 0 := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  haveI : μG.IsMulRightInvariant := ⟨fun g => by
    let cg := Measure.haarScalarFactor (Measure.map (· * g) μG) μG
    have hMap : Measure.map (· * g) μG = cg • μG :=
      Measure.isMulLeftInvariant_eq_smul (Measure.map (· * g) μG) μG
    have hUniv : (Measure.map (· * g) μG) Set.univ = (cg • μG) Set.univ :=
      congrArg (fun ν => ν Set.univ) hMap
    rw [Measure.map_apply (continuous_mul_const g).measurable MeasurableSet.univ,
        Set.preimage_univ, Measure.smul_apply, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hUniv
    have hcg : cg = 1 := ENNReal.coe_eq_one.mp hUniv.symm
    rw [hMap, hcg, one_smul]⟩
  obtain ⟨Z, hZ_eq, _, hω2_ne1⟩ := su3_center_omega_f168
  let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
  have hshift := integral_mul_left_eq_self (μ := μG) (fun u : SUNGroup 3 => u.1 i j * u.1 k l) Z
  have hmul : ∫ u : SUNGroup 3, (Z * u).1 i j * (Z * u).1 k l ∂μG =
      (ω * ω) * ∫ u : SUNGroup 3, u.1 i j * u.1 k l ∂μG := by
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
    change (Z.1 * u.1) i j * (Z.1 * u.1) k l = (ω * ω) * (u.1 i j * u.1 k l)
    rw [hZ_eq, Matrix.smul_mul, one_mul]; simp only [Matrix.smul_apply, smul_eq_mul]; ring
  have heq : (ω * ω - 1) * ∫ u : SUNGroup 3, u.1 i j * u.1 k l ∂μG = 0 := by
    calc _ = (ω * ω) * ∫ u : SUNGroup 3, u.1 i j * u.1 k l ∂μG -
          ∫ u : SUNGroup 3, u.1 i j * u.1 k l ∂μG := by ring
      _ = 0 := by rw [← hmul, hshift, sub_self]
  exact (mul_eq_zero.mp heq).resolve_left (sub_ne_zero.mpr hω2_ne1)

private theorem su3_haar_schur_f168 (i j k l : Fin 3) :
    ∫ u : SUNGroup 3, u.1 i j * star (u.1 k l) ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) =
      if i = k ∧ j = l then (1 / 3 : ℂ) else 0 := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  haveI : μG.IsMulRightInvariant := ⟨fun g => by
    let cg := Measure.haarScalarFactor (Measure.map (· * g) μG) μG
    have hMap : Measure.map (· * g) μG = cg • μG :=
      Measure.isMulLeftInvariant_eq_smul (Measure.map (· * g) μG) μG
    have hUniv : (Measure.map (· * g) μG) Set.univ = (cg • μG) Set.univ :=
      congrArg (fun ν => ν Set.univ) hMap
    rw [Measure.map_apply (continuous_mul_const g).measurable MeasurableSet.univ,
        Set.preimage_univ, Measure.smul_apply, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hUniv
    have hcg : cg = 1 := ENNReal.coe_eq_one.mp hUniv.symm
    rw [hMap, hcg, one_smul]⟩
  have hdiag_L : ∀ (D : SUNGroup 3) (d : Fin 3 → ℂ), D.1 = Matrix.diagonal d →
      d i * star (d k) ≠ 1 → ∫ u : SUNGroup 3, u.1 i j * star (u.1 k l) ∂μG = 0 := by
    intro D d hD hne
    have hshift := integral_mul_left_eq_self (μ := μG) (fun u : SUNGroup 3 => u.1 i j * star (u.1 k l)) D
    have hmul : ∫ u : SUNGroup 3, (D * u).1 i j * star ((D * u).1 k l) ∂μG =
        (d i * star (d k)) * ∫ u : SUNGroup 3, u.1 i j * star (u.1 k l) ∂μG := by
      rw [← integral_const_mul]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      change (D.1 * u.1) i j * star ((D.1 * u.1) k l) = _
      rw [hD, Matrix.diagonal_mul, Matrix.diagonal_mul, star_mul']; ring
    have heq : (d i * star (d k) - 1) * ∫ u : SUNGroup 3, u.1 i j * star (u.1 k l) ∂μG = 0 := by
      calc _ = (d i * star (d k)) * ∫ u : SUNGroup 3, u.1 i j * star (u.1 k l) ∂μG -
            ∫ u : SUNGroup 3, u.1 i j * star (u.1 k l) ∂μG := by ring
        _ = 0 := by rw [← hmul, hshift, sub_self]
    exact (mul_eq_zero.mp heq).resolve_left (sub_ne_zero.mpr hne)
  have hdiag_R : ∀ (D : SUNGroup 3) (d : Fin 3 → ℂ), D.1 = Matrix.diagonal d →
      d j * star (d l) ≠ 1 → ∫ u : SUNGroup 3, u.1 i j * star (u.1 k l) ∂μG = 0 := by
    intro D d hD hne
    have hshift := integral_mul_right_eq_self (μ := μG) (fun u : SUNGroup 3 => u.1 i j * star (u.1 k l)) D
    have hmul : ∫ u : SUNGroup 3, (u * D).1 i j * star ((u * D).1 k l) ∂μG =
        (d j * star (d l)) * ∫ u : SUNGroup 3, u.1 i j * star (u.1 k l) ∂μG := by
      rw [← integral_const_mul]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      change (u.1 * D.1) i j * star ((u.1 * D.1) k l) = _
      rw [hD, Matrix.mul_diagonal, Matrix.mul_diagonal, star_mul']; ring
    have heq : (d j * star (d l) - 1) * ∫ u : SUNGroup 3, u.1 i j * star (u.1 k l) ∂μG = 0 := by
      calc _ = (d j * star (d l)) * ∫ u : SUNGroup 3, u.1 i j * star (u.1 k l) ∂μG -
            ∫ u : SUNGroup 3, u.1 i j * star (u.1 k l) ∂μG := by ring
        _ = 0 := by rw [← hmul, hshift, sub_self]
    exact (mul_eq_zero.mp heq).resolve_left (sub_ne_zero.mpr hne)
  obtain ⟨D0, hD0⟩ := su3_diag_sign_f168 1 (-1) (-1) (by simp) (by simp) (by simp) (by norm_num)
  obtain ⟨D1, hD1⟩ := su3_diag_sign_f168 (-1) 1 (-1) (by simp) (by simp) (by simp) (by norm_num)
  by_cases h : i = k ∧ j = l
  · rw [if_pos h, h.1, h.2]
    obtain ⟨P01, hP01⟩ := su3_perm01_f168
    obtain ⟨P12, hP12⟩ := su3_perm12_f168
    have hrow01 : ∀ c : Fin 3,
        ∫ u : SUNGroup 3, u.1 0 c * star (u.1 0 c) ∂μG = ∫ u : SUNGroup 3, u.1 1 c * star (u.1 1 c) ∂μG := by
      intro c
      rw [← integral_mul_left_eq_self (μ := μG) (fun u : SUNGroup 3 => u.1 0 c * star (u.1 0 c)) P01]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      change (P01.1 * u.1) 0 c * star ((P01.1 * u.1) 0 c) = u.1 1 c * star (u.1 1 c)
      have he : (P01.1 * u.1) 0 c = -(u.1 1 c) := by
        rw [Matrix.mul_apply, hP01, Fin.sum_univ_three]; simp
      rw [he, star_neg, neg_mul_neg]
    have hrow12 : ∀ c : Fin 3,
        ∫ u : SUNGroup 3, u.1 1 c * star (u.1 1 c) ∂μG = ∫ u : SUNGroup 3, u.1 2 c * star (u.1 2 c) ∂μG := by
      intro c
      rw [← integral_mul_left_eq_self (μ := μG) (fun u : SUNGroup 3 => u.1 1 c * star (u.1 1 c)) P12]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      change (P12.1 * u.1) 1 c * star ((P12.1 * u.1) 1 c) = u.1 2 c * star (u.1 2 c)
      have he : (P12.1 * u.1) 1 c = -(u.1 2 c) := by
        rw [Matrix.mul_apply, hP12, Fin.sum_univ_three]; simp
      rw [he, star_neg, neg_mul_neg]
    have hcol01 : ∫ u : SUNGroup 3, u.1 0 0 * star (u.1 0 0) ∂μG = ∫ u : SUNGroup 3, u.1 0 1 * star (u.1 0 1) ∂μG := by
      rw [← integral_mul_right_eq_self (μ := μG) (fun u : SUNGroup 3 => u.1 0 0 * star (u.1 0 0)) P01]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      change (u.1 * P01.1) 0 0 * star ((u.1 * P01.1) 0 0) = u.1 0 1 * star (u.1 0 1)
      have he : (u.1 * P01.1) 0 0 = u.1 0 1 := by
        rw [Matrix.mul_apply, hP01, Fin.sum_univ_three]; simp
      rw [he]
    have hcol12 : ∫ u : SUNGroup 3, u.1 0 1 * star (u.1 0 1) ∂μG = ∫ u : SUNGroup 3, u.1 0 2 * star (u.1 0 2) ∂μG := by
      rw [← integral_mul_right_eq_self (μ := μG) (fun u : SUNGroup 3 => u.1 0 1 * star (u.1 0 1)) P12]
      refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
      change (u.1 * P12.1) 0 1 * star ((u.1 * P12.1) 0 1) = u.1 0 2 * star (u.1 0 2)
      have he : (u.1 * P12.1) 0 1 = u.1 0 2 := by
        rw [Matrix.mul_apply, hP12, Fin.sum_univ_three]; simp
      rw [he]
    have hi_c : ∀ c : Fin 3, Integrable (fun u : SUNGroup 3 => u.1 0 c * star (u.1 0 c)) μG :=
      fun c => ((su3_entry_cont_f168 0 c).mul (su3_entry_cont_f168 0 c).star).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hsum1 : (∫ u : SUNGroup 3, u.1 0 0 * star (u.1 0 0) ∂μG) +
        (∫ u : SUNGroup 3, u.1 0 1 * star (u.1 0 1) ∂μG) +
        (∫ u : SUNGroup 3, u.1 0 2 * star (u.1 0 2) ∂μG) = 1 := by
      rw [← integral_add (f := fun u : SUNGroup 3 => u.1 0 0 * star (u.1 0 0))
            (g := fun u : SUNGroup 3 => u.1 0 1 * star (u.1 0 1)) (hi_c 0) (hi_c 1),
          ← integral_add (f := fun u : SUNGroup 3 => u.1 0 0 * star (u.1 0 0) + u.1 0 1 * star (u.1 0 1))
            (g := fun u : SUNGroup 3 => u.1 0 2 * star (u.1 0 2)) ((hi_c 0).add (hi_c 1)) (hi_c 2)]
      have hpt : ∀ u : SUNGroup 3,
          u.1 0 0 * star (u.1 0 0) + u.1 0 1 * star (u.1 0 1) + u.1 0 2 * star (u.1 0 2) = 1 := by
        intro u
        have hu : u.1 * star u.1 = 1 := Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp u.2).1
        have h00 := congrFun (congrFun hu 0) 0
        simpa [Matrix.mul_apply, Fin.sum_univ_three, Matrix.star_apply, Matrix.one_apply] using h00
      rw [integral_congr_ae (Filter.Eventually.of_forall hpt)]; simp
    have h00 : ∫ u : SUNGroup 3, u.1 0 0 * star (u.1 0 0) ∂μG = (1 / 3 : ℂ) := by
      rw [← hcol12, ← hcol01] at hsum1
      calc ∫ u : SUNGroup 3, u.1 0 0 * star (u.1 0 0) ∂μG
          = (1 / 3 : ℂ) * ((∫ u : SUNGroup 3, u.1 0 0 * star (u.1 0 0) ∂μG) +
              (∫ u : SUNGroup 3, u.1 0 0 * star (u.1 0 0) ∂μG) +
              (∫ u : SUNGroup 3, u.1 0 0 * star (u.1 0 0) ∂μG)) := by ring
        _ = (1 / 3 : ℂ) := by rw [hsum1, mul_one]
    have hrow : ∫ u : SUNGroup 3, u.1 k l * star (u.1 k l) ∂μG = ∫ u : SUNGroup 3, u.1 0 l * star (u.1 0 l) ∂μG := by
      fin_cases k
      · rfl
      · exact (hrow01 l).symm
      · exact (hrow12 l).symm.trans (hrow01 l).symm
    rw [hrow]
    fin_cases l
    · exact h00
    · exact hcol01.symm.trans h00
    · exact hcol12.symm.trans (hcol01.symm.trans h00)
  · rw [if_neg h]
    by_cases hik : i = k
    · have hjl : j ≠ l := fun hj => h ⟨hik, hj⟩
      fin_cases j <;> fin_cases l
      · exact absurd rfl hjl
      · exact hdiag_R D0 ![1, -1, -1] hD0 (by norm_num)
      · exact hdiag_R D0 ![1, -1, -1] hD0 (by norm_num)
      · exact hdiag_R D0 ![1, -1, -1] hD0 (by norm_num)
      · exact absurd rfl hjl
      · exact hdiag_R D1 ![-1, 1, -1] hD1 (by norm_num)
      · exact hdiag_R D0 ![1, -1, -1] hD0 (by norm_num)
      · exact hdiag_R D1 ![-1, 1, -1] hD1 (by norm_num)
      · exact absurd rfl hjl
    · fin_cases i <;> fin_cases k
      · exact absurd rfl hik
      · exact hdiag_L D0 ![1, -1, -1] hD0 (by norm_num)
      · exact hdiag_L D0 ![1, -1, -1] hD0 (by norm_num)
      · exact hdiag_L D0 ![1, -1, -1] hD0 (by norm_num)
      · exact absurd rfl hik
      · exact hdiag_L D1 ![-1, 1, -1] hD1 (by norm_num)
      · exact hdiag_L D0 ![1, -1, -1] hD0 (by norm_num)
      · exact hdiag_L D1 ![-1, 1, -1] hD1 (by norm_num)
      · exact absurd rfl hik

private theorem su3_haar_tr_sq_f168 (A : Matrix (Fin 3) (Fin 3) ℂ) :
    ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A)).re ^ 2 ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) =
      (1 / 6 : ℝ) * (Matrix.trace (A * star A)).re := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have hIntC : ∀ (φ : SUNGroup 3 → ℂ), Continuous φ → Integrable φ μG := fun _ hφ =>
    hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have htr_c : Continuous (fun u : SUNGroup 3 => Matrix.trace (u.1 * A)) := by
    change Continuous (fun u : SUNGroup 3 => ∑ i : Fin 3, ∑ j : Fin 3, u.1 i j * A j i)
    exact continuous_finsetSum Finset.univ fun i _ =>
      continuous_finsetSum Finset.univ fun j _ => (su3_entry_cont_f168 i j).mul continuous_const
  have hprod0 : ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) ∂μG = 0 := by
    have hexp : ∀ u : SUNGroup 3, Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) =
        ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3, (A j i * A l k) * (u.1 i j * u.1 k l) := by
      intro u; simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Finset.sum_mul, Finset.mul_sum]
      exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ =>
        Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => by ring
    rw [integral_congr_ae (Filter.Eventually.of_forall hexp)]
    have h0 := integral_finsetSum (μ := μG) (s := (Finset.univ : Finset (Fin 3)))
      (f := fun i u => ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3, (A j i * A l k) * (u.1 i j * u.1 k l))
      (fun _ _ => hIntC _ (continuous_finsetSum _ fun _ _ =>
        continuous_finsetSum _ fun _ _ => continuous_finsetSum _ fun _ _ =>
          continuous_const.mul ((su3_entry_cont_f168 _ _).mul (su3_entry_cont_f168 _ _))))
    rw [h0]
    refine Finset.sum_eq_zero fun i _ => ?_
    have h1 := integral_finsetSum (μ := μG) (s := (Finset.univ : Finset (Fin 3)))
      (f := fun j u => ∑ k : Fin 3, ∑ l : Fin 3, (A j i * A l k) * (u.1 i j * u.1 k l))
      (fun _ _ => hIntC _ (continuous_finsetSum _ fun _ _ =>
        continuous_finsetSum _ fun _ _ => continuous_const.mul ((su3_entry_cont_f168 _ _).mul (su3_entry_cont_f168 _ _))))
    rw [h1]
    refine Finset.sum_eq_zero fun j _ => ?_
    have h2 := integral_finsetSum (μ := μG) (s := (Finset.univ : Finset (Fin 3)))
      (f := fun k u => ∑ l : Fin 3, (A j i * A l k) * (u.1 i j * u.1 k l))
      (fun _ _ => hIntC _ (continuous_finsetSum _ fun _ _ =>
        continuous_const.mul ((su3_entry_cont_f168 _ _).mul (su3_entry_cont_f168 _ _))))
    rw [h2]
    refine Finset.sum_eq_zero fun k _ => ?_
    have h3 := integral_finsetSum (μ := μG) (s := (Finset.univ : Finset (Fin 3)))
      (f := fun l u => (A j i * A l k) * (u.1 i j * u.1 k l))
      (fun _ _ => hIntC _ (continuous_const.mul ((su3_entry_cont_f168 _ _).mul (su3_entry_cont_f168 _ _))))
    rw [h3]
    refine Finset.sum_eq_zero fun l _ => ?_
    rw [integral_const_mul, su3_haar_no_conj_f168 i j k l, mul_zero]
  have hprodC : ∫ u : SUNGroup 3, Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) ∂μG =
      (1 / 3 : ℂ) * Matrix.trace (A * star A) := by
    have hexp : ∀ u : SUNGroup 3, Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) =
        ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
          (A j i * star (A l k)) * (u.1 i j * star (u.1 k l)) := by
      intro u
      simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, star_sum, star_mul', Finset.sum_mul]
      refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun k _ => ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun l _ => by ring
    rw [integral_congr_ae (Filter.Eventually.of_forall hexp)]
    have h0 := integral_finsetSum (μ := μG) (s := (Finset.univ : Finset (Fin 3)))
      (f := fun i u => ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3, (A j i * star (A l k)) * (u.1 i j * star (u.1 k l)))
      (fun _ _ => hIntC _ (continuous_finsetSum _ fun _ _ =>
        continuous_finsetSum _ fun _ _ => continuous_finsetSum _ fun _ _ =>
          continuous_const.mul ((su3_entry_cont_f168 _ _).mul (su3_entry_cont_f168 _ _).star)))
    rw [h0]
    have hinner : ∀ i : Fin 3,
        ∫ u : SUNGroup 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
          (A j i * star (A l k)) * (u.1 i j * star (u.1 k l)) ∂μG =
        ∑ j : Fin 3, (1 / 3 : ℂ) * (A j i * star (A j i)) := by
      intro i
      have h1 := integral_finsetSum (μ := μG) (s := (Finset.univ : Finset (Fin 3)))
        (f := fun j u => ∑ k : Fin 3, ∑ l : Fin 3, (A j i * star (A l k)) * (u.1 i j * star (u.1 k l)))
        (fun _ _ => hIntC _ (continuous_finsetSum _ fun _ _ =>
          continuous_finsetSum _ fun _ _ => continuous_const.mul ((su3_entry_cont_f168 _ _).mul (su3_entry_cont_f168 _ _).star)))
      rw [h1]
      refine Finset.sum_congr rfl fun j _ => ?_
      have h2 := integral_finsetSum (μ := μG) (s := (Finset.univ : Finset (Fin 3)))
        (f := fun k u => ∑ l : Fin 3, (A j i * star (A l k)) * (u.1 i j * star (u.1 k l)))
        (fun _ _ => hIntC _ (continuous_finsetSum _ fun _ _ =>
          continuous_const.mul ((su3_entry_cont_f168 _ _).mul (su3_entry_cont_f168 _ _).star)))
      rw [h2]
      have hk_eq : ∀ k : Fin 3,
          ∫ u : SUNGroup 3, ∑ l : Fin 3, (A j i * star (A l k)) * (u.1 i j * star (u.1 k l)) ∂μG =
          if i = k then (1 / 3 : ℂ) * (A j i * star (A j i)) else 0 := by
        intro k
        have h3 := integral_finsetSum (μ := μG) (s := (Finset.univ : Finset (Fin 3)))
          (f := fun l u => (A j i * star (A l k)) * (u.1 i j * star (u.1 k l)))
          (fun _ _ => hIntC _ (continuous_const.mul ((su3_entry_cont_f168 _ _).mul (su3_entry_cont_f168 _ _).star)))
        rw [h3]
        have hl_eq : ∀ l : Fin 3,
            ∫ u : SUNGroup 3, (A j i * star (A l k)) * (u.1 i j * star (u.1 k l)) ∂μG =
            if i = k ∧ j = l then (1 / 3 : ℂ) * (A j i * star (A j i)) else 0 := by
          intro l; rw [integral_const_mul, su3_haar_schur_f168 i j k l]
          by_cases h : i = k ∧ j = l
          · rw [if_pos h, if_pos h, h.1, h.2]; ring
          · rw [if_neg h, if_neg h, mul_zero]
        simp_rw [hl_eq]
        by_cases hik : i = k <;> simp [hik]
      simp_rw [hk_eq]; simp
    simp_rw [hinner]
    rw [Finset.sum_comm, Matrix.trace, Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    simp only [Matrix.diag, Matrix.mul_apply, Matrix.star_apply, Finset.mul_sum]
  have hre_id : ∀ z : ℂ, z.re ^ 2 = (1 / 2 : ℝ) * (z * star z).re + (1 / 2 : ℝ) * (z * z).re := by
    intro z; simp only [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im]; ring
  have hre1 : ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A))).re ∂μG =
      (1 / 3 : ℝ) * (Matrix.trace (A * star A)).re := by
    have hcomp := Complex.reCLM.integral_comp_comm
      (φ := fun u : SUNGroup 3 => Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)))
      (hIntC _ (htr_c.mul htr_c.star))
    change ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A))).re ∂μG =
      (∫ u : SUNGroup 3, Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A)) ∂μG).re at hcomp
    rw [hcomp, hprodC]; simp [Complex.mul_re]
  have hre2 : ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A)).re ∂μG = 0 := by
    have hcomp := Complex.reCLM.integral_comp_comm
      (φ := fun u : SUNGroup 3 => Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A))
      (hIntC _ (htr_c.mul htr_c))
    change ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A)).re ∂μG =
      (∫ u : SUNGroup 3, Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A) ∂μG).re at hcomp
    rw [hcomp, hprod0]; simp
  calc ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A)).re ^ 2 ∂μG
      = ∫ u : SUNGroup 3, ((1 / 2 : ℝ) * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A))).re +
          (1 / 2 : ℝ) * (Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A)).re) ∂μG :=
        integral_congr_ae (Filter.Eventually.of_forall fun u => hre_id (Matrix.trace (u.1 * A)))
    _ = (1 / 2 : ℝ) * ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A))).re ∂μG +
        (1 / 2 : ℝ) * ∫ u : SUNGroup 3, (Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A)).re ∂μG := by
        have hi1 : Integrable (fun u : SUNGroup 3 => (1 / 2 : ℝ) * (Matrix.trace (u.1 * A) * star (Matrix.trace (u.1 * A))).re) μG :=
          ((Complex.continuous_re.comp (htr_c.mul htr_c.star)).const_mul (1/2)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
        have hi2 : Integrable (fun u : SUNGroup 3 => (1 / 2 : ℝ) * (Matrix.trace (u.1 * A) * Matrix.trace (u.1 * A)).re) μG :=
          ((Complex.continuous_re.comp (htr_c.mul htr_c)).const_mul (1/2)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
        rw [integral_add hi1 hi2, integral_const_mul, integral_const_mul]
    _ = (1 / 6 : ℝ) * (Matrix.trace (A * star A)).re := by rw [hre1, hre2]; ring

/-- 1. **Exact `SU(3)` Haar Schur orthogonality & `1 / 6` fundamental-character second-moment ceiling.** -/
theorem su3_haar_mean_char_zero_and_second_moment_le_one_sixth :
    let G := SUNGroup 3
    let μG : Measure G := haarMeasure (⊤ : PositiveCompacts G)
    (∀ W : G, ∫ u : G, sunChar 3 (u * W) ∂μG = 0) ∧
    (∀ i j k l : Fin 3, ∫ u : G, u.1 i j * u.1 k l ∂μG = 0) ∧
    (∀ i j k l : Fin 3, ∫ u : G, u.1 i j * star (u.1 k l) ∂μG =
      if i = k ∧ j = l then (1 / 3 : ℂ) else 0) ∧
    (∀ W₁ W₂ : G,
      ∫ u : G, (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 2 ∂μG =
        (1 / 9 : ℝ) * (1 - sunChar 3 (W₁ * W₂⁻¹)) ∧
      ∫ u : G, (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 2 ∂μG ≤ 1 / 6) := by
  intro G μG
  refine ⟨su3_haar_mean_zero_f168, su3_haar_no_conj_f168, su3_haar_schur_f168, fun W₁ W₂ => ?_⟩
  let A : Matrix (Fin 3) (Fin 3) ℂ := W₁.1 - W₂.1
  have hpt : ∀ u : G, (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 2 =
      (1 / 9 : ℝ) * (Matrix.trace (u.1 * A)).re ^ 2 := by
    intro u
    have hdiff : sunChar 3 (u * W₁) - sunChar 3 (u * W₂) = (1 / 3 : ℝ) * (Matrix.trace (u.1 * A)).re := by
      rw [sunChar3_eq_trace_re_f168, sunChar3_eq_trace_re_f168]
      change (1 / 3 : ℝ) * (Matrix.trace (u.1 * W₁.1)).re -
             (1 / 3 : ℝ) * (Matrix.trace (u.1 * W₂.1)).re = _
      dsimp only [A]; rw [Matrix.mul_sub, Matrix.trace_sub, Complex.sub_re]; ring
    rw [hdiff]; ring
  have hAA : (Matrix.trace (A * star A)).re = 6 * (1 - sunChar 3 (W₁ * W₂⁻¹)) := by
    dsimp only [A]
    rw [star_sub, Matrix.sub_mul, Matrix.mul_sub, Matrix.mul_sub,
        Matrix.trace_sub, Matrix.trace_sub, Matrix.trace_sub]
    have hw1 : W₁.1 * star W₁.1 = 1 :=
      Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp W₁.2).1
    have hw2 : W₂.1 * star W₂.1 = 1 :=
      Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp W₂.2).1
    have htr1 : Matrix.trace (1 : Matrix (Fin 3) (Fin 3) ℂ) = 3 := by
      simp [Matrix.trace, Matrix.one_apply]
    have hconj_tr : (Matrix.trace (W₂.1 * star W₁.1)).re = (Matrix.trace (W₁.1 * star W₂.1)).re := by
      have hst : (W₁.1 * star W₂.1)ᴴ = W₂.1 * star W₁.1 := by
        rw [← Matrix.star_eq_conjTranspose, star_mul, star_star]
      rw [← hst, Matrix.trace_conjTranspose, Complex.star_def, Complex.conj_re]
    rw [hw1, hw2, htr1]
    simp only [Complex.sub_re, hconj_tr]
    have hsc : sunChar 3 (W₁ * W₂⁻¹) = (1 / 3 : ℝ) * (Matrix.trace (W₁.1 * star W₂.1)).re := by
      rw [sunChar3_eq_trace_re_f168 (W₁ * W₂⁻¹)]
      rfl
    have hre3 : (3 : ℂ).re = 3 := by norm_num
    rw [hsc, hre3]; ring
  have heq : ∫ u : G, (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 2 ∂μG =
      (1 / 9 : ℝ) * (1 - sunChar 3 (W₁ * W₂⁻¹)) := by
    rw [integral_congr_ae (Filter.Eventually.of_forall hpt), integral_const_mul, su3_haar_tr_sq_f168 A, hAA]; ring
  have hlow := (su3_char_lower_bound_neg_half_and_sharp_diam.1 (W₁ * W₂⁻¹)).1
  exact ⟨heq, by rw [heq]; linarith⟩

/-! ## Block 3: Local Verified `D₄` Geometry & Continuity Helpers (Zero `F167` Changes) -/

private theorem pos_integral_of_pos_cont_f168
    {G : Type*} [TopologicalSpace G] [CompactSpace G] [Nonempty G] [MeasurableSpace G] [BorelSpace G]
    (μ : Measure G) [IsProbabilityMeasure μ]
    (f : G → ℝ) (hf_c : Continuous f) (hf_pos : ∀ u, 0 < f u) :
    0 < ∫ u : G, f u ∂μ := by
  obtain ⟨um, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hf_c.continuousOn
  have hle := integral_mono (μ := μ) (f := fun _ : G => f um) (g := f)
    (integrable_const (f um))
    (hf_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
    (fun u => hmin (Set.mem_univ u))
  simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hle
  exact lt_of_lt_of_le (hf_pos um) hle

private theorem continuous_integral_compact_param_f168
    {X G : Type*} [TopologicalSpace X] [CompactSpace X] [Nonempty X] [FirstCountableTopology X]
    [TopologicalSpace G] [CompactSpace G] [Nonempty G] [MeasurableSpace G] [BorelSpace G]
    (μ : Measure G) [IsProbabilityMeasure μ]
    (F : X × G → ℝ) (hF : Continuous F) :
    Continuous (fun x : X => ∫ u : G, F (x, u) ∂μ) := by
  obtain ⟨pm, _, hM⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hF.abs.continuousOn
  exact continuous_of_dominated (bound := fun _ : G => |F pm|)
    (fun x => (hF.comp (Continuous.prodMk continuous_const continuous_id)).aestronglyMeasurable)
    (fun x => Filter.Eventually.of_forall fun u => by rw [Real.norm_eq_abs]; exact hM (Set.mem_univ (x, u)))
    (integrable_const _)
    (Filter.Eventually.of_forall fun u => hF.comp (Continuous.prodMk continuous_id continuous_const))

private theorem wilsonBoltzmannWeightD4_cont_f168 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ) :
    Continuous (wilsonBoltzmannWeightD4 L hEven (sunChar 3) β) := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  unfold wilsonBoltzmannWeightD4 wilsonActionD4 wilsonBaseDefectD4
  refine Real.continuous_exp.comp (Continuous.neg (continuous_const.mul (continuous_const.mul ?_)))
  refine continuous_finsetSum _ fun _ _ => continuous_finsetSum _ fun _ _ => continuous_const.sub (h265.1.comp ?_)
  have hlc : ∀ y k, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω y k) := fun y k => by
    unfold linkDirD4; by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte]
    · exact continuous_apply _
    · exact (continuous_apply _).inv
  unfold triHolonomyD4; exact ((hlc _ _).mul (hlc _ _)).mul (hlc _ _).inv

private theorem updateLinkD4_cont_f168 (L : ℕ) [NeZero L] (e : SiteD4 L × Fin 12) :
    Continuous (fun p : GaugeFieldD4 L (SUNGroup 3) × SUNGroup 3 => updateLinkD4 L p.1 e p.2) := by
  refine continuous_pi fun z => ?_; unfold updateLinkD4
  by_cases hz : z = e
  · simp only [hz, ↓reduceIte]; exact continuous_snd
  · simp only [hz, ↓reduceIte]; exact (continuous_apply z).comp continuous_fst

private theorem condExpLinkD4_cont_f168 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (e : SiteD4 L × Fin 12) (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H) :
    Continuous (condExpLinkD4 L hEven β e H) := by
  let μG : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  haveI : μG.IsMulRightInvariant := ⟨fun g => by
    let cg := Measure.haarScalarFactor (Measure.map (· * g) μG) μG
    have hMap : Measure.map (· * g) μG = cg • μG :=
      Measure.isMulLeftInvariant_eq_smul (Measure.map (· * g) μG) μG
    have hUniv : (Measure.map (· * g) μG) Set.univ = (cg • μG) Set.univ :=
      congrArg (fun ν => ν Set.univ) hMap
    rw [Measure.map_apply (continuous_mul_const g).measurable MeasurableSet.univ,
        Set.preimage_univ, Measure.smul_apply, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hUniv
    have hcg : cg = 1 := ENNReal.coe_eq_one.mp hUniv.symm
    rw [hMap, hcg, one_smul]⟩
  have hW_c := wilsonBoltzmannWeightD4_cont_f168 L hEven β
  have hup_c := updateLinkD4_cont_f168 L e
  exact Continuous.div
    (continuous_integral_compact_param_f168 μG
      (fun p : GaugeFieldD4 L (SUNGroup 3) × SUNGroup 3 =>
        H (updateLinkD4 L p.1 e p.2) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L p.1 e p.2))
      ((hH.comp hup_c).mul (hW_c.comp hup_c)))
    (continuous_integral_compact_param_f168 μG
      (fun p : GaugeFieldD4 L (SUNGroup 3) × SUNGroup 3 =>
        wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L p.1 e p.2))
      (hW_c.comp hup_c))
    (fun x => ne_of_gt (pos_integral_of_pos_cont_f168 μG _
      (hW_c.comp (hup_c.comp (continuous_const.prodMk continuous_id))) (fun _ => Real.exp_pos _)))

private theorem torusTimeDist_self_f168 (L a : ℕ) : torusTimeDist L a a = 0 := by
  unfold torusTimeDist; rw [Nat.add_sub_cancel_left, Nat.mod_self, min_self]

private theorem torusTimeDist_sym_f168 (L a b : ℕ) :
    torusTimeDist L a b = torusTimeDist L b a := min_comm _ _

private theorem stepCoordD4_int_f168 (L : ℕ) [NeZero L] (i : Fin L) (δ : ℤ) :
    ((stepCoordD4 L i δ).val : ℤ) = ((i.val : ℤ) + δ) % (L : ℤ) :=
  Int.toNat_of_nonneg (Int.emod_nonneg _ (ne_of_gt (Int.natCast_pos.mpr (NeZero.pos L))))

private theorem stepCoordD4_add_f168 (L : ℕ) [NeZero L] (i : Fin L) (δ₁ δ₂ : ℤ) :
    stepCoordD4 L (stepCoordD4 L i δ₁) δ₂ = stepCoordD4 L i (δ₁ + δ₂) := by
  ext; apply Int.ofNat.inj
  change ((stepCoordD4 L (stepCoordD4 L i δ₁) δ₂).val : ℤ) = ((stepCoordD4 L i (δ₁ + δ₂)).val : ℤ)
  rw [stepCoordD4_int_f168, stepCoordD4_int_f168, stepCoordD4_int_f168,
      Int.add_emod, Int.emod_emod, ← Int.add_emod, add_assoc]

private theorem shiftSiteD4_add_f168 (L : ℕ) [NeZero L] (hEven : Even L)
    (x : SiteD4 L) (k₁ k₂ k₃ : Fin 24)
    (h : ∀ μ : Fin 4, rootD4 k₁ μ + rootD4 k₂ μ = rootD4 k₃ μ) :
    shiftSiteD4 L hEven (shiftSiteD4 L hEven x k₁) k₂ = shiftSiteD4 L hEven x k₃ := by
  apply Subtype.ext; dsimp [shiftSiteD4]
  rw [stepCoordD4_add_f168, stepCoordD4_add_f168, stepCoordD4_add_f168, stepCoordD4_add_f168,
      h 0, h 1, h 2, h 3]

private theorem stepCoordD4_inj_f168 (L : ℕ) [NeZero L] (hL4 : 4 ≤ L)
    (i : Fin L) (δ₁ δ₂ : ℤ) (h1 : -1 ≤ δ₁ ∧ δ₁ ≤ 1) (h2 : -1 ≤ δ₂ ∧ δ₂ ≤ 1)
    (heq : stepCoordD4 L i δ₁ = stepCoordD4 L i δ₂) : δ₁ = δ₂ := by
  have hc : ((i.val : ℤ) + δ₁) % (L : ℤ) = ((i.val : ℤ) + δ₂) % (L : ℤ) := by
    rw [← stepCoordD4_int_f168, ← stepCoordD4_int_f168, heq]
  have hdvd : (L : ℤ) ∣ δ₁ - δ₂ := by
    have hmod : (δ₁ - δ₂) % (L : ℤ) = 0 := by
      have hsub : δ₁ - δ₂ = ((i.val : ℤ) + δ₁) - ((i.val : ℤ) + δ₂) := by ring
      rw [hsub, Int.sub_emod, hc, sub_self, Int.zero_emod]
    exact Int.dvd_of_emod_eq_zero hmod
  by_contra hne
  have hpos : 0 < |δ₁ - δ₂| := abs_pos.mpr (sub_ne_zero.mpr hne)
  have hle2 : |δ₁ - δ₂| ≤ 2 := abs_le.mpr ⟨by linarith, by linarith⟩
  have hLle : (L : ℤ) ≤ |δ₁ - δ₂| := Int.le_of_dvd hpos (by rwa [dvd_abs])
  have : (4 : ℤ) ≤ (L : ℤ) := by exact_mod_cast hL4
  linarith

private theorem shiftSiteD4_inj_f168 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (k₁ k₂ : Fin 24)
    (heq : shiftSiteD4 L hEven x k₁ = shiftSiteD4 L hEven x k₂) : k₁ = k₂ := by
  have hroot_bd : ∀ (k : Fin 24) (μ : Fin 4), -1 ≤ rootD4 k μ ∧ rootD4 k μ ≤ 1 := by decide
  have hcoord : ∀ μ : Fin 4, rootD4 k₁ μ = rootD4 k₂ μ := by
    intro μ
    have hc : stepCoordD4 L (match μ with
        | 0 => x.1.1 | 1 => x.1.2.1 | 2 => x.1.2.2.1 | 3 => x.1.2.2.2) (rootD4 k₁ μ) =
      stepCoordD4 L (match μ with
        | 0 => x.1.1 | 1 => x.1.2.1 | 2 => x.1.2.2.1 | 3 => x.1.2.2.2) (rootD4 k₂ μ) := by
      fin_cases μ
      · exact congrArg (fun s : SiteD4 L => s.1.1) heq
      · exact congrArg (fun s : SiteD4 L => s.1.2.1) heq
      · exact congrArg (fun s : SiteD4 L => s.1.2.2.1) heq
      · exact congrArg (fun s : SiteD4 L => s.1.2.2.2) heq
    exact stepCoordD4_inj_f168 L hL4 _ _ _ (hroot_bd k₁ μ) (hroot_bd k₂ μ) hc
  have hinj : ∀ a b : Fin 24, (∀ μ : Fin 4, rootD4 a μ = rootD4 b μ) → a = b := by decide
  exact hinj k₁ k₂ hcoord

private theorem edgeOfRootD4_eq_iff_f168 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x₁ x₂ : SiteD4 L) (k₁ k₂ : Fin 24) :
    edgeOfRootD4 L hEven x₁ k₁ = edgeOfRootD4 L hEven x₂ k₂ ↔
    (x₁ = x₂ ∧ k₁ = k₂) ∨
    (x₁ = shiftSiteD4 L hEven x₂ k₂ ∧ ∀ μ : Fin 4, rootD4 k₁ μ = -rootD4 k₂ μ) := by
  have hneg_lt : ∀ k : Fin 24, ¬ k.val < 12 → ∀ k' : Fin 24,
      k'.val = k.val - 12 → ∀ μ : Fin 4, rootD4 k' μ = -rootD4 k μ := by decide
  have hpos_ge : ∀ k : Fin 24, k.val < 12 → ∀ k' : Fin 24,
      k'.val = k.val + 12 → ∀ μ : Fin 4, rootD4 k' μ = -rootD4 k μ := by decide
  have hroot_bd : ∀ (k : Fin 24) (μ : Fin 4), -1 ≤ rootD4 k μ ∧ rootD4 k μ ≤ 1 := by decide
  have hno_neg_self : ∀ k₁ k₂ : Fin 24, k₁.val < 12 → k₂.val < 12 →
      ¬ (∀ μ : Fin 4, rootD4 k₁ μ = -rootD4 k₂ μ) := by decide
  have hno_neg_ge : ∀ k₁ k₂ : Fin 24, ¬ k₁.val < 12 → ¬ k₂.val < 12 →
      ¬ (∀ μ : Fin 4, rootD4 k₁ μ = -rootD4 k₂ μ) := by decide
  constructor
  · intro heq; unfold edgeOfRootD4 at heq
    by_cases h1 : k₁.val < 12 <;> by_cases h2 : k₂.val < 12 <;> simp only [h1, h2, ↓reduceDIte] at heq
    · have hx : x₁ = x₂ := congrArg Prod.fst heq
      have hk : k₁ = k₂ := Fin.ext (congrArg (fun p : SiteD4 L × Fin 12 => p.2.val) heq)
      exact Or.inl ⟨hx, hk⟩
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
          have hstep : ∀ i : Fin L, ∀ μ : Fin 4,
              stepCoordD4 L (stepCoordD4 L i (rootD4 k₁ μ)) (rootD4 k₂ μ) = i := fun i μ => by
            rw [stepCoordD4_add_f168, hneg' μ, neg_add_cancel]
            have h1 := stepCoordD4_int_f168 L i 0
            rw [add_zero, Int.emod_eq_of_lt (Int.natCast_nonneg _) (Int.ofNat_lt.mpr i.isLt)] at h1
            exact Fin.ext (Int.ofNat.inj h1)
          rw [hstep _ 0, hstep _ 1, hstep _ 2, hstep _ 3]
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
          have hstep : ∀ i : Fin L, ∀ μ : Fin 4,
              stepCoordD4 L (stepCoordD4 L i (rootD4 k₁ μ)) (rootD4 km μ) = i := fun i μ => by
            rw [stepCoordD4_add_f168, hinv μ, add_neg_cancel]
            have h1 := stepCoordD4_int_f168 L i 0
            rw [add_zero, Int.emod_eq_of_lt (Int.natCast_nonneg _) (Int.ofNat_lt.mpr i.isLt)] at h1
            exact Fin.ext (Int.ofNat.inj h1)
          rw [hstep _ 0, hstep _ 1, hstep _ 2, hstep _ 3]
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
          have hstep : ∀ i : Fin L, ∀ μ : Fin 4,
              stepCoordD4 L (stepCoordD4 L i (rootD4 k₂ μ)) (rootD4 k₁ μ) = i := fun i μ => by
            rw [stepCoordD4_add_f168, hneg μ, add_neg_cancel]
            have h1 := stepCoordD4_int_f168 L i 0
            rw [add_zero, Int.emod_eq_of_lt (Int.natCast_nonneg _) (Int.ofNat_lt.mpr i.isLt)] at h1
            exact Fin.ext (Int.ofNat.inj h1)
          rw [hstep _ 0, hstep _ 1, hstep _ 2, hstep _ 3]
        exact Prod.ext hsh (Fin.ext hval)

private theorem tri96_distinct_f168 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (x : SiteD4 L) (t : Fin 96) :
    let (a, b, c) := tri96 t
    edgeOfRootD4 L hEven x a ≠ edgeOfRootD4 L hEven (shiftSiteD4 L hEven x a) c ∧
    edgeOfRootD4 L hEven x a ≠ edgeOfRootD4 L hEven x b ∧
    edgeOfRootD4 L hEven (shiftSiteD4 L hEven x a) c ≠ edgeOfRootD4 L hEven x b := by
  have hvec : ∀ (t : Fin 96) (μ : Fin 4),
      rootD4 (tri96 t).1 μ + rootD4 (tri96 t).2.2 μ = rootD4 (tri96 t).2.1 μ := by decide
  have hne_ab : ∀ t : Fin 96, (tri96 t).1 ≠ (tri96 t).2.1 := by decide
  have hne_neg_ab : ∀ t : Fin 96, ¬ (∀ μ : Fin 4, rootD4 (tri96 t).1 μ = -rootD4 (tri96 t).2.1 μ) := by decide
  have hne_zero : ∀ k : Fin 24, ∃ μ : Fin 4, rootD4 k μ ≠ 0 := by decide
  have hne_ac : ∀ t : Fin 96, ¬ (∀ μ : Fin 4, rootD4 (tri96 t).1 μ = -rootD4 (tri96 t).2.2 μ) := by decide
  have hne_bc : ∀ t : Fin 96, (tri96 t).2.2 ≠ (tri96 t).2.1 := by decide
  have hsh_ne : ∀ (y : SiteD4 L) (k : Fin 24), shiftSiteD4 L hEven y k ≠ y := by
    intro y k heq
    obtain ⟨μ, hμ⟩ := hne_zero k
    have hbd : ∀ (k : Fin 24) (μ : Fin 4), -1 ≤ rootD4 k μ ∧ rootD4 k μ ≤ 1 := by decide
    have hc : stepCoordD4 L (match μ with
        | 0 => y.1.1 | 1 => y.1.2.1 | 2 => y.1.2.2.1 | 3 => y.1.2.2.2) (rootD4 k μ) =
      stepCoordD4 L (match μ with
        | 0 => y.1.1 | 1 => y.1.2.1 | 2 => y.1.2.2.1 | 3 => y.1.2.2.2) 0 := by
      have hid : ∀ i : Fin L, stepCoordD4 L i 0 = i := fun i => by
        have h1 := stepCoordD4_int_f168 L i 0
        rw [add_zero, Int.emod_eq_of_lt (Int.natCast_nonneg _) (Int.ofNat_lt.mpr i.isLt)] at h1
        exact Fin.ext (Int.ofNat.inj h1)
      rw [hid]
      fin_cases μ
      · exact congrArg (fun s : SiteD4 L => s.1.1) heq
      · exact congrArg (fun s : SiteD4 L => s.1.2.1) heq
      · exact congrArg (fun s : SiteD4 L => s.1.2.2.1) heq
      · exact congrArg (fun s : SiteD4 L => s.1.2.2.2) heq
    exact hμ (stepCoordD4_inj_f168 L hL4 _ _ 0 (hbd k μ) ⟨by norm_num, by norm_num⟩ hc)
  cases htr : tri96 t with
  | mk a bc => cases bc with | mk b c =>
    have hv : ∀ μ, rootD4 a μ + rootD4 c μ = rootD4 b μ := fun μ => by
      have := hvec t μ; simp only [htr] at this; exact this
    refine ⟨?_, ?_, ?_⟩
    · intro h
      rcases (edgeOfRootD4_eq_iff_f168 L hEven hL4 x (shiftSiteD4 L hEven x a) a c).mp h with ⟨hsh, _⟩ | ⟨_, hneg⟩
      · exact hsh_ne x a hsh.symm
      · exact hne_ac t (by simpa [htr] using hneg)
    · intro h
      rcases (edgeOfRootD4_eq_iff_f168 L hEven hL4 x x a b).mp h with ⟨_, hab⟩ | ⟨_, hneg⟩
      · exact hne_ab t (by simpa [htr] using hab)
      · exact hne_neg_ab t (by simpa [htr] using hneg)
    · intro h
      rcases (edgeOfRootD4_eq_iff_f168 L hEven hL4 (shiftSiteD4 L hEven x a) x c b).mp h with ⟨hsh, _⟩ | ⟨hsh, _⟩
      · exact hsh_ne x a hsh
      · have hsh_eq : shiftSiteD4 L hEven x a = shiftSiteD4 L hEven x b := hsh
        exact hne_ab t (by simpa [htr] using shiftSiteD4_inj_f168 L hEven hL4 x a b hsh_eq)

private theorem torusTimeDist_shift_le_one_f168 (L : ℕ) [NeZero L] (hEven : Even L)
    (u : SiteD4 L) (k : Fin 24) :
    torusTimeDist L (shiftSiteD4 L hEven u k).1.1.val u.1.1.val ≤ 1 := by
  have hb : -1 ≤ rootD4 k 0 ∧ rootD4 k 0 ≤ 1 := by revert k; decide
  have hstep := stepCoordD4_int_f168 L u.1.1 (rootD4 k 0)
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

private theorem torusTimeDist_tri_f168 (L : ℕ) [NeZero L] (a b c : ℕ) (ha : a < L) (hb : b < L) (hc : c < L) :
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
    set p := (x + L - y) % L
    set q := (z + L - y) % L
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

private theorem nbrLinks16D4_time_dist_step_f168 (L : ℕ) [NeZero L] (hEven : Even L)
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
      · rw [dif_pos h, torusTimeDist_self_f168]; exact Nat.zero_le 1
      · rw [dif_neg h]; exact torusTimeDist_shift_le_one_f168 L hEven e.1 p.1
    exact le_trans (torusTimeDist_tri_f168 L _ e.1.1.1.val t₀
      (edgeOfRootD4 L hEven e.1 p.1).1.1.1.isLt e.1.1.1.isLt ht₀) (by linarith)
  · have hstep : torusTimeDist L
        (edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩) p.2).1.1.1.val
        e.1.1.1.val ≤ 1 := by
      unfold edgeOfRootD4; by_cases h : p.2.val < 12
      · rw [dif_pos h]; exact torusTimeDist_shift_le_one_f168 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩
      · rw [dif_neg h]; dsimp
        rw [shiftSiteD4_add_f168 L hEven e.1 _ p.2 p.1 (hspec e.2 p hp)]
        exact torusTimeDist_shift_le_one_f168 L hEven e.1 p.1
    exact le_trans (torusTimeDist_tri_f168 L _ e.1.1.1.val t₀
      (edgeOfRootD4 L hEven (shiftSiteD4 L hEven e.1 ⟨e.2.val, lt_trans e.2.isLt (by decide)⟩) p.2).1.1.1.isLt
      e.1.1.1.isLt ht₀) (by linarith)

private theorem diff_le_sum_osc_f168 (L : ℕ) {G : Type*}
    (H : GaugeFieldD4 L G → ℝ) (b : (SiteD4 L × Fin 12) → ℝ)
    (hb : ∀ v ω u₁ u₂, |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b v) :
    ∀ (ls : List (SiteD4 L × Fin 12)) (ω₁ ω₂ : GaugeFieldD4 L G),
      (∀ e, e ∉ ls → ω₁ e = ω₂ e) →
      |H ω₁ - H ω₂| ≤ (ls.map b).sum := by
  intro ls; induction ls with
  | nil => intro ω₁ ω₂ h; have : ω₁ = ω₂ := funext fun e => h e (by simp); simp [this]
  | cons e rest ih =>
    intro ω₁ ω₂ h
    let ωmid := updateLinkD4 L ω₁ e (ω₂ e)
    have h1 : |H ω₁ - H ωmid| ≤ b e := by
      have : ω₁ = updateLinkD4 L ω₁ e (ω₁ e) := by funext z; unfold updateLinkD4; by_cases hz : z = e <;> simp [hz]
      calc |H ω₁ - H ωmid| = |H (updateLinkD4 L ω₁ e (ω₁ e)) - H (updateLinkD4 L ω₁ e (ω₂ e))| := by rw [← this]
        _ ≤ b e := hb e ω₁ (ω₁ e) (ω₂ e)
    have h2 : |H ωmid - H ω₂| ≤ (rest.map b).sum := ih ωmid ω₂ fun z hz => by
      dsimp [ωmid]; unfold updateLinkD4
      by_cases he : z = e
      · rw [if_pos he, he]
      · rw [if_neg he]; exact h z (by simp [he, hz])
    simp only [List.map_cons, List.sum_cons]
    calc |H ω₁ - H ω₂| = |(H ω₁ - H ωmid) + (H ωmid - H ω₂)| := by ring_nf
      _ ≤ |H ω₁ - H ωmid| + |H ωmid - H ω₂| := abs_add_le _ _
      _ ≤ b e + (rest.map b).sum := add_le_add h1 h2

private theorem triHolonomyD4_indep_of_not_mem_f168 (L : ℕ) [NeZero L] (hEven : Even L)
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

private theorem sunChar3_inv_f168 (U : SUNGroup 3) : sunChar 3 U⁻¹ = sunChar 3 U := by
  have h1 : (U⁻¹).1 = star U.1 := rfl
  rw [sunChar3_eq_trace_re_f168, sunChar3_eq_trace_re_f168, h1]
  have hst : (Matrix.trace (star U.1)).re = (Matrix.trace U.1).re := by
    rw [Matrix.star_eq_conjTranspose, Matrix.trace_conjTranspose, Complex.star_def, Complex.conj_re]
  rw [hst]

private theorem sunChar3_mul_comm_f168 (A B : SUNGroup 3) : sunChar 3 (A * B) = sunChar 3 (B * A) := by
  rw [sunChar3_eq_trace_re_f168, sunChar3_eq_trace_re_f168]
  change (1 / 3 : ℝ) * (Matrix.trace (A.1 * B.1)).re = (1 / 3 : ℝ) * (Matrix.trace (B.1 * A.1)).re
  rw [Matrix.trace_mul_comm]

private theorem triHolonomyD4_as_staple_f168 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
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
  have htri_nd := tri96_distinct_f168 L hEven hL4 x t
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
        rw [h1, h2 u, h3 u, ← sunChar3_inv_f168]
        simp only [mul_inv_rev, inv_inv]
        change sunChar 3 (lb * (lc⁻¹ * u)) = sunChar 3 (u * (lb * lc⁻¹))
        rw [← mul_assoc, sunChar3_mul_comm_f168]
    · let la := linkDirD4 L hEven ω x a
      let lb := linkDirD4 L hEven ω x b
      have h1 := fun u => hlk_ne _ a u (hc ▸ htri_nd.1)
      have h3 := fun u => hlk_ne _ b u (hc ▸ htri_nd.2.2.symm)
      rcases hlk_eq (shiftSiteD4 L hEven x a) c 1 hc.symm with ⟨hlt, _⟩ | ⟨hnlt, _⟩
      · refine ⟨lb⁻¹ * la, fun u => ?_⟩
        have h2 : linkDirD4 L hEven (updateLinkD4 L ω e u) (shiftSiteD4 L hEven x a) c = u :=
          ((hlk_eq _ c u hc.symm).resolve_right (fun h => h.1 hlt)).2
        rw [h1 u, h2, h3 u, sunChar3_mul_comm_f168, ← mul_assoc, sunChar3_mul_comm_f168]
      · refine ⟨la⁻¹ * lb, fun u => ?_⟩
        have h2 : linkDirD4 L hEven (updateLinkD4 L ω e u) (shiftSiteD4 L hEven x a) c = u⁻¹ :=
          ((hlk_eq _ c u hc.symm).resolve_left (fun h => hnlt h.1)).2
        rw [h1 u, h2, h3 u, ← sunChar3_inv_f168]; simp only [mul_inv_rev, inv_inv]
        rw [sunChar3_mul_comm_f168, ← mul_assoc, sunChar3_mul_comm_f168]
    · let la := linkDirD4 L hEven ω x a
      let lc := linkDirD4 L hEven ω (shiftSiteD4 L hEven x a) c
      have h1 := fun u => hlk_ne _ a u (hb ▸ htri_nd.2.1)
      have h2 := fun u => hlk_ne _ c u (hb ▸ htri_nd.2.2)
      rcases hlk_eq x b 1 hb.symm with ⟨hlt, _⟩ | ⟨hnlt, _⟩
      · refine ⟨lc⁻¹ * la⁻¹, fun u => ?_⟩
        have h3 : linkDirD4 L hEven (updateLinkD4 L ω e u) x b = u :=
          ((hlk_eq x b u hb.symm).resolve_right (fun h => h.1 hlt)).2
        rw [h1 u, h2 u, h3, ← sunChar3_inv_f168]
        simp only [mul_inv_rev, inv_inv]
        change sunChar 3 (u * (lc⁻¹ * la⁻¹)) = sunChar 3 (u * (lc⁻¹ * la⁻¹))
        rfl
      · refine ⟨la * lc, fun u => ?_⟩
        have h3 : linkDirD4 L hEven (updateLinkD4 L ω e u) x b = u⁻¹ :=
          ((hlk_eq x b u hb.symm).resolve_left (fun h => hnlt h.1)).2
        rw [h1 u, h2 u, h3, inv_inv, sunChar3_mul_comm_f168]

private theorem tri_edge_card_le_24_f168 (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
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
            have hnd := tri96_distinct_f168 L hEven hL4 p.1 p.2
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
            have he_not_e' : e ≠ e' := Ne.symm hne
            have hnbr := hinc.2.2.2.2.2.1 p.1 p.2 e' hpe hpe' hne
            have hmem_N : e' ∈ N_e := List.mem_toFinset.mpr hnbr
            exact Finset.mem_filter.mpr ⟨hmem_N, hpe'⟩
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

private theorem sq_sum_le_three_mul_sum_sq_f168 {ι : Type*} [DecidableEq ι]
    (s : Finset ι) (hs : s.card ≤ 3) (f : ι → ℝ) :
    (∑ i ∈ s, f i) ^ 2 ≤ 3 * ∑ i ∈ s, f i ^ 2 := by
  have hgen : ∀ (t : Finset ι), (∑ i ∈ t, f i) ^ 2 ≤ (t.card : ℝ) * ∑ i ∈ t, f i ^ 2 := by
    intro t; induction t using Finset.induction_on with
    | empty => simp
    | @insert a t ha ih =>
      rw [Finset.sum_insert ha, Finset.sum_insert ha, Finset.card_insert_of_notMem ha, Nat.cast_add, Nat.cast_one]
      have hcs : 2 * f a * ∑ i ∈ t, f i ≤ (t.card : ℝ) * f a ^ 2 + ∑ i ∈ t, f i ^ 2 := by
        have hsum_nn : 0 ≤ ∑ i ∈ t, (f a - f i) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
        have hexp : ∑ i ∈ t, (f a - f i) ^ 2 = (t.card : ℝ) * f a ^ 2 - 2 * f a * ∑ i ∈ t, f i + ∑ i ∈ t, f i ^ 2 := by
          simp_rw [sub_sq, Finset.sum_add_distrib, Finset.sum_sub_distrib]
          have h1 : ∑ _i ∈ t, f a ^ 2 = (t.card : ℝ) * f a ^ 2 := by simp
          have h2 : ∑ i ∈ t, 2 * f a * f i = 2 * f a * ∑ i ∈ t, f i := (Finset.mul_sum _ _ _).symm
          rw [h1, h2]
        linarith
      nlinarith
  have hnn : 0 ≤ ∑ i ∈ s, f i ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
  calc (∑ i ∈ s, f i) ^ 2 ≤ (s.card : ℝ) * ∑ i ∈ s, f i ^ 2 := hgen s
    _ ≤ 3 * ∑ i ∈ s, f i ^ 2 := mul_le_mul_of_nonneg_right (by exact_mod_cast hs) hnn

/-! ## Block 4: Pinsker–Schur Single-Link Dobrushin Tilt -/

/-- 2. **Sharp `SU(3)` Pinsker–Schur Single-Link Dobrushin Tilt:**
       Replaces `F167`'s `(3/4) * β` with **`(1 / √24) · exp(4.75 β) · β`**. -/
theorem d4_su3_pinsker_single_link_dobrushin_tilt_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L) (β : ℝ) (hβ : 0 ≤ β)
    (e : SiteD4 L × Fin 12)
    (H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hH : Continuous H)
    (b : (SiteD4 L × Fin 12) → ℝ) (hb_nn : ∀ v, 0 ≤ b v)
    (hb : ∀ (v : SiteD4 L × Fin 12) (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
      |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b v) :
    (∀ (e' : SiteD4 L × Fin 12) (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
      |condExpLinkD4 L hEven β e H (updateLinkD4 L ω e' u₁) -
       condExpLinkD4 L hEven β e H (updateLinkD4 L ω e' u₂)| ≤
        stepOscD4 L hEven ((1 / Real.sqrt 24) * Real.exp ((19 / 4 : ℝ) * β) * β) e b e') ∧
    (∀ (F : GaugeFieldD4 L (SUNGroup 3) → ℝ), Continuous F →
      (∀ (ω : GaugeFieldD4 L (SUNGroup 3)) (u₁ u₂ : SUNGroup 3),
        F (updateLinkD4 L ω e u₁) = F (updateLinkD4 L ω e u₂)) →
      wilsonCovD4 L hEven β F (condExpLinkD4 L hEven β e H) =
        wilsonCovD4 L hEven β F H) := by
  refine ⟨?_, (d4_single_link_dobrushin_tilt_4d L hEven hL4 β hβ e H hH b hb_nn hb).2.2⟩
  let G := SUNGroup 3
  let μG : Measure G := haarMeasure (⊤ : PositiveCompacts G)
  haveI : IsProbabilityMeasure μG := ⟨by rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
  have hschur := su3_haar_mean_char_zero_and_second_moment_le_one_sixth
  have hinc := d4_single_link_8_tris_and_16_nbrs_4d L hEven hL4 e
  have hcard_e := tri_edge_card_le_24_f168 L hEven hL4 e
  have hchi_bd := su3_char_lower_bound_neg_half_and_sharp_diam
  set α_edge : ℝ := (1 / Real.sqrt 24) * Real.exp ((19 / 4 : ℝ) * β) * β
  have hαe_nn : 0 ≤ α_edge := by positivity
  intro e' ω u₁ u₂
  unfold stepOscD4
  by_cases heq : e' = e
  · rw [if_pos heq, heq]
    exact le_of_eq ((d4_single_link_dobrushin_tilt_4d L hEven hL4 β hβ e H hH b hb_nn hb).1 ω u₁ u₂)
  · rw [if_neg heq]
    by_cases hnbr : e' ∈ nbrLinks16D4 L hEven e
    · rw [if_pos hnbr]
      set ω₁ := updateLinkD4 L ω e' u₁
      set ω₂ := updateLinkD4 L ω e' u₂
      let S_e := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p => edgeInTriD4 L hEven e p.1 p.2 = true)
      let S_both := (Finset.univ : Finset (SiteD4 L × Fin 96)).filter (fun p =>
        edgeInTriD4 L hEven e p.1 p.2 = true ∧ edgeInTriD4 L hEven e' p.1 p.2 = true)
      let s_act : G → ℝ := fun u =>
        (1 / 3 : ℝ) * ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)
      let f : G → ℝ := fun u =>
        β * ((1 / 3 : ℝ) * ∑ p ∈ S_both,
          (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
           sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)))
      have hcomm : ∀ u : G, updateLinkD4 L ω₁ e u = updateLinkD4 L (updateLinkD4 L ω e u) e' u₁ := by
        intro u; funext z
        by_cases h1 : z = e
        · subst h1; dsimp [updateLinkD4, ω₁]; rw [if_pos rfl, if_neg (Ne.symm heq), if_pos rfl]
        · by_cases h2 : z = e'
          · subst h2; dsimp [updateLinkD4, ω₁]; rw [if_neg h1, if_pos rfl, if_pos rfl]
          · dsimp [updateLinkD4, ω₁]; rw [if_neg h1, if_neg h2, if_neg h2, if_neg h1]
      have hcomm2 : ∀ u : G, updateLinkD4 L ω₂ e u = updateLinkD4 L (updateLinkD4 L ω e u) e' u₂ := by
        intro u; funext z
        by_cases h1 : z = e
        · subst h1; dsimp [updateLinkD4, ω₂]; rw [if_pos rfl, if_neg (Ne.symm heq), if_pos rfl]
        · by_cases h2 : z = e'
          · subst h2; dsimp [updateLinkD4, ω₂]; rw [if_neg h1, if_pos rfl, if_pos rfl]
          · dsimp [updateLinkD4, ω₂]; rw [if_neg h1, if_neg h2, if_neg h2, if_neg h1]
      have hs_act_c : Continuous s_act := by
        refine continuous_const.mul (continuous_finsetSum S_e fun p hp => ?_)
        obtain ⟨Wp, hWp⟩ := triHolonomyD4_as_staple_f168 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₂
        exact (h265.1.comp (continuous_id.mul continuous_const)).congr (fun u => (hWp u).symm)
      have hf_c : Continuous f := by
        refine continuous_const.mul (continuous_const.mul (continuous_finsetSum S_both fun p hp => ?_))
        have hm := (Finset.mem_filter.mp hp).2.1
        obtain ⟨W1, hW1⟩ := triHolonomyD4_as_staple_f168 L hEven hL4 e p.1 p.2 hm ω₁
        obtain ⟨W2, hW2⟩ := triHolonomyD4_as_staple_f168 L hEven hL4 e p.1 p.2 hm ω₂
        exact ((h265.1.comp (continuous_id.mul continuous_const)).congr (fun u => (hW1 u).symm)).sub
              ((h265.1.comp (continuous_id.mul continuous_const)).congr (fun u => (hW2 u).symm))
      let w₂_core : G → ℝ := fun u => Real.exp (β * s_act u)
      let Z₂ := ∫ u : G, w₂_core u ∂μG
      have hw₂c_c : Continuous w₂_core := Real.continuous_exp.comp (hs_act_c.const_mul β)
      have hs_mean0 : ∫ u : G, s_act u ∂μG = 0 := by
        dsimp only [s_act]; rw [integral_const_mul]
        have hzero : ∫ u : G, ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ∂μG = 0 := by
          rw [integral_finsetSum S_e fun p hp => by
            obtain ⟨Wp, hWp⟩ := triHolonomyD4_as_staple_f168 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₂
            exact ((h265.1.comp (continuous_id.mul continuous_const)).congr (fun u => (hWp u).symm)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)]
          refine Finset.sum_eq_zero fun p hp => ?_
          obtain ⟨Wp, hWp⟩ := triHolonomyD4_as_staple_f168 L hEven hL4 e p.1 p.2 (Finset.mem_filter.mp hp).2 ω₂
          rw [integral_congr_ae (Filter.Eventually.of_forall hWp)]; exact hschur.1 Wp
        rw [hzero, mul_zero]
      have hZ₂_ge1 : 1 ≤ Z₂ := by
        have h1 : ∫ u : G, (1 + β * s_act u) ∂μG ≤ Z₂ :=
          integral_mono ((integrable_const 1).add ((hs_act_c.const_mul β).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)))
            (hw₂c_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            (fun u => by linarith [Real.add_one_le_exp (β * s_act u)])
        have h2 : ∫ u : G, (1 + β * s_act u) ∂μG = 1 := by
          rw [integral_add (f := fun _ => (1 : ℝ)) (g := fun u => β * s_act u) (integrable_const 1)
                ((hs_act_c.const_mul β).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)),
              integral_const_mul, hs_mean0]; simp
        linarith
      have hZ₂_pos : 0 < Z₂ := lt_of_lt_of_le zero_lt_one hZ₂_ge1
      have hs_act_le8 : ∀ u : G, s_act u ≤ 8 := by
        intro u; dsimp only [s_act]
        have hsum : ∑ p ∈ S_e, sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2) ≤ 24 := by
          calc _ ≤ ∑ _p ∈ S_e, (1 : ℝ) := Finset.sum_le_sum fun _ _ => (hchi_bd.1 _).2
            _ = (S_e.card : ℝ) := by simp
            _ ≤ 24 := by exact_mod_cast hcard_e
        linarith
      have hρ_le : ∀ u : G, w₂_core u / Z₂ ≤ Real.exp (8 * β) := fun u => by
        dsimp only [w₂_core]
        calc Real.exp (β * s_act u) / Z₂ ≤ Real.exp (β * s_act u) / 1 :=
              div_le_div_of_nonneg_left (le_of_lt (Real.exp_pos _)) zero_lt_one hZ₂_ge1
          _ = Real.exp (β * s_act u) := div_one _
          _ ≤ Real.exp (8 * β) := Real.exp_le_exp.mpr (by nlinarith [hs_act_le8 u])
      let ρ₂ : G → ℝ≥0∞ := fun u => ENNReal.ofReal (w₂_core u / Z₂)
      let ν : Measure G := μG.withDensity ρ₂
      have hw₂c_int : Integrable w₂_core μG := hw₂c_c.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
      haveI : IsProbabilityMeasure ν := ⟨by
        rw [withDensity_apply _ MeasurableSet.univ, setLIntegral_univ,
            ← ofReal_integral_eq_lintegral_ofReal (hw₂c_int.div_const Z₂)
              (Filter.Eventually.of_forall fun u => div_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt hZ₂_pos)),
            integral_div, div_self (ne_of_gt hZ₂_pos), ENNReal.ofReal_one]⟩
      have hν_int : ∀ (φ : G → ℝ), Continuous φ → ∫ u : G, φ u ∂ν = (∫ u : G, φ u * w₂_core u ∂μG) / Z₂ := by
        intro φ _
        rw [integral_withDensity_eq_integral_toReal_smul
          ((hw₂c_c.div_const Z₂).measurable.ennreal_ofReal)
          (Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
        calc ∫ u : G, (ρ₂ u).toReal • φ u ∂μG
            = ∫ u : G, φ u * w₂_core u / Z₂ ∂μG := integral_congr_ae (Filter.Eventually.of_forall fun u => by
                change (ENNReal.ofReal (w₂_core u / Z₂)).toReal * φ u = φ u * w₂_core u / Z₂
                rw [ENNReal.toReal_ofReal (div_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt hZ₂_pos))]; ring)
          _ = (∫ u : G, φ u * w₂_core u ∂μG) / Z₂ := integral_div Z₂ _
      have hSb_card : S_both.card ≤ 3 := hinc.2.2.2.2.2.2 e' heq
      have hf_M : ∀ u : G, |f u| ≤ (3 / 2 : ℝ) * β := by
        intro u; dsimp only [f]
        have hsum_le : |∑ p ∈ S_both,
            (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
             sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))| ≤ 9 / 2 := by
          calc _ ≤ ∑ p ∈ S_both,
                |sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                 sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)| := Finset.abs_sum_le_sum_abs _ _
            _ ≤ ∑ _p ∈ S_both, (3 / 2 : ℝ) := Finset.sum_le_sum fun _ _ => hchi_bd.2.1 _ _
            _ = (S_both.card : ℝ) * (3 / 2) := by simp
            _ ≤ 3 * (3 / 2) := mul_le_mul_of_nonneg_right (by exact_mod_cast hSb_card) (by norm_num)
            _ = 9 / 2 := by norm_num
        rw [abs_mul, abs_mul, abs_of_nonneg hβ, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 3)]
        nlinarith
      have hf2_haar : ∫ u : G, f u ^ 2 ∂μG ≤ (1 / 6 : ℝ) * β ^ 2 := by
        have hpt : ∀ u : G, f u ^ 2 ≤ (β ^ 2 / 3) * ∑ p ∈ S_both,
            (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
             sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 2 := by
          intro u; dsimp only [f]
          have hcs := sq_sum_le_three_mul_sum_sq_f168 S_both hSb_card (fun p =>
            sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
            sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2))
          nlinarith
        calc ∫ u : G, f u ^ 2 ∂μG
            ≤ ∫ u : G, (β ^ 2 / 3) * ∑ p ∈ S_both,
                (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                 sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 2 ∂μG :=
              integral_mono
                ((hf_c.pow 2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                ((continuous_const.mul (continuous_finsetSum S_both fun p hp => by
                  have hm := (Finset.mem_filter.mp hp).2.1
                  obtain ⟨W1, hW1⟩ := triHolonomyD4_as_staple_f168 L hEven hL4 e p.1 p.2 hm ω₁
                  obtain ⟨W2, hW2⟩ := triHolonomyD4_as_staple_f168 L hEven hL4 e p.1 p.2 hm ω₂
                  exact (((h265.1.comp (continuous_id.mul continuous_const)).congr (fun u => (hW1 u).symm)).sub
                         ((h265.1.comp (continuous_id.mul continuous_const)).congr (fun u => (hW2 u).symm))).pow 2)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                hpt
          _ = (β ^ 2 / 3) * ∑ p ∈ S_both, ∫ u : G,
                (sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) p.1 p.2) -
                 sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) p.1 p.2)) ^ 2 ∂μG := by
              rw [integral_const_mul, integral_finsetSum S_both fun p hp => by
                have hm := (Finset.mem_filter.mp hp).2.1
                obtain ⟨W1, hW1⟩ := triHolonomyD4_as_staple_f168 L hEven hL4 e p.1 p.2 hm ω₁
                obtain ⟨W2, hW2⟩ := triHolonomyD4_as_staple_f168 L hEven hL4 e p.1 p.2 hm ω₂
                exact ((((h265.1.comp (continuous_id.mul continuous_const)).congr (fun u => (hW1 u).symm)).sub
                        ((h265.1.comp (continuous_id.mul continuous_const)).congr (fun u => (hW2 u).symm))).pow 2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)]
          _ ≤ (β ^ 2 / 3) * ∑ _p ∈ S_both, (1 / 6 : ℝ) := by
              refine mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun p hp => ?_) (by positivity)
              have hm := (Finset.mem_filter.mp hp).2.1
              obtain ⟨W1, hW1⟩ := triHolonomyD4_as_staple_f168 L hEven hL4 e p.1 p.2 hm ω₁
              obtain ⟨W2, hW2⟩ := triHolonomyD4_as_staple_f168 L hEven hL4 e p.1 p.2 hm ω₂
              rw [integral_congr_ae (Filter.Eventually.of_forall fun u => by rw [hW1 u, hW2 u])]
              exact (hschur.2.2.2 W1 W2).2
          _ = (β ^ 2 / 3) * ((S_both.card : ℝ) * (1 / 6)) := by simp
          _ ≤ (β ^ 2 / 3) * (3 * (1 / 6)) :=
              mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (by exact_mod_cast hSb_card) (by norm_num)) (by positivity)
          _ = (1 / 6 : ℝ) * β ^ 2 := by ring
      have hf2_ν : ∫ u : G, f u ^ 2 ∂ν ≤ Real.exp (8 * β) * ((1 / 6 : ℝ) * β ^ 2) := by
        rw [hν_int (fun u => f u ^ 2) (hf_c.pow 2), ← integral_div]
        calc ∫ u : G, f u ^ 2 * w₂_core u / Z₂ ∂μG
            ≤ ∫ u : G, f u ^ 2 * Real.exp (8 * β) ∂μG :=
              integral_mono
                ((((hf_c.pow 2).mul hw₂c_c).div_const Z₂).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                (((hf_c.pow 2).mul continuous_const).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
                (fun u => by rw [mul_div_assoc]; exact mul_le_mul_of_nonneg_left (hρ_le u) (sq_nonneg _))
          _ = Real.exp (8 * β) * ∫ u : G, f u ^ 2 ∂μG := by rw [integral_mul_const]; ring
          _ ≤ Real.exp (8 * β) * ((1 / 6 : ℝ) * β ^ 2) := mul_le_mul_of_nonneg_left hf2_haar (le_of_lt (Real.exp_pos _))
      have htv_bd : ∫ u : G, max (Real.exp (f u) / (∫ v : G, Real.exp (f v) ∂ν) - 1) 0 ∂ν ≤ α_edge := by
        have hp := measure_pinsker_tilt_tv_le_f168 ν f hf_c ((3 / 2 : ℝ) * β) (by linarith) hf_M
        have harg : (1 / 4 : ℝ) * Real.exp ((3 / 2 : ℝ) * β) * ∫ u : G, f u ^ 2 ∂ν ≤ α_edge ^ 2 := by
          have hexp_add : Real.exp ((3 / 2 : ℝ) * β) * Real.exp (8 * β) = Real.exp ((19 / 2 : ℝ) * β) := by
            rw [← Real.exp_add]; congr 1; ring
          have hsq_eq : α_edge ^ 2 = (1 / 24 : ℝ) * Real.exp ((19 / 2 : ℝ) * β) * β ^ 2 := by
            dsimp only [α_edge]
            rw [mul_pow, mul_pow, div_pow, one_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 24), ← Real.exp_nat_mul]
            rw [show (2 : ℕ) * ((19 / 4 : ℝ) * β) = (19 / 2 : ℝ) * β by push_cast; ring]
          rw [hsq_eq]
          calc (1 / 4 : ℝ) * Real.exp ((3 / 2 : ℝ) * β) * ∫ u : G, f u ^ 2 ∂ν
              ≤ (1 / 4 : ℝ) * Real.exp ((3 / 2 : ℝ) * β) * (Real.exp (8 * β) * ((1 / 6 : ℝ) * β ^ 2)) :=
                mul_le_mul_of_nonneg_left hf2_ν (by positivity)
            _ = (1 / 24 : ℝ) * (Real.exp ((3 / 2 : ℝ) * β) * Real.exp (8 * β)) * β ^ 2 := by ring
            _ = (1 / 24 : ℝ) * Real.exp ((19 / 2 : ℝ) * β) * β ^ 2 := by rw [hexp_add]
        exact le_trans hp ((Real.sqrt_le_sqrt harg).trans_eq (Real.sqrt_sq hαe_nn))
      let h₁ : G → ℝ := fun u => H (updateLinkD4 L ω₁ e u)
      let h₂ : G → ℝ := fun u => H (updateLinkD4 L ω₂ e u)
      have hh₁_c : Continuous h₁ := hH.comp ((updateLinkD4_cont_f168 L e).comp (continuous_const.prodMk continuous_id))
      have hh₂_c : Continuous h₂ := hH.comp ((updateLinkD4_cont_f168 L e).comp (continuous_const.prodMk continuous_id))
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
              congr 2; exact triHolonomyD4_indep_of_not_mem_f168 L hEven e p.1 p.2 (Finset.mem_filter.mp hp).2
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
            dsimp only [c_diff, f]
            rw [show -(β * ((1 / 3 : ℝ) * ∑ x, ∑ t, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t)))) -
                -(β * ((1 / 3 : ℝ) * ∑ x, ∑ t, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t)))) =
                β * ((1 / 3 : ℝ) * ((∑ x, ∑ t, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₂ e u) x t))) -
                  (∑ x, ∑ t, (1 - sunChar 3 (triHolonomyD4 L hEven (updateLinkD4 L ω₁ e u) x t))))) by ring,
                ← mul_add, ← mul_add]; congr 2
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
                rw [triHolonomyD4_indep_of_not_mem_f168 L hEven e' x t (Bool.eq_false_iff.mpr he'_in)
                  (updateLinkD4 L ω₁ e u) (updateLinkD4 L ω₂ e u) (fun z hz => by
                    rw [hcomm u, hcomm2 u]; unfold updateLinkD4; simp [hz]), sub_self]
            · have he_f := Bool.eq_false_iff.mpr he_in
              rw [if_pos he_f, if_neg (fun h => he_in h.1), add_zero,
                  triHolonomyD4_indep_of_not_mem_f168 L hEven e x t he_f
                    (updateLinkD4 L ω₁ e u) (updateLinkD4 L ω₁ e 1) (fun z hz => by unfold updateLinkD4; simp [hz]),
                  triHolonomyD4_indep_of_not_mem_f168 L hEven e x t he_f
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
          rw [← integral_const_mul]
          exact integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hw₁_fac u]; ring)
        have h2 : (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₁ e u) ∂μG) =
            Real.exp (c_diff + c_const2) * ∫ u : G, Real.exp (f u) * w₂_core u ∂μG := by
          rw [← integral_const_mul]
          exact integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hw₁_fac u]; ring)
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
          rw [← integral_const_mul]
          exact integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hw₂_fac u]; ring)
        have h2 : (∫ u : G, wilsonBoltzmannWeightD4 L hEven (sunChar 3) β (updateLinkD4 L ω₂ e u) ∂μG) =
            Real.exp c_const2 * Z₂ := by
          rw [← integral_const_mul]
          exact integral_congr_ae (Filter.Eventually.of_forall fun u => by dsimp only; rw [hw₂_fac u])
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
          have hpt : ∀ u : G, max (qd u - 1) 0 = (1 / 2 : ℝ) * (|qd u - 1| + (qd u - 1)) := by
            intro u; by_cases h : 0 ≤ qd u - 1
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
      have := (d4_single_link_dobrushin_tilt_4d L hEven hL4 β hβ e H hH b hb_nn hb).2.1 e' ω u₁ u₂
      unfold stepOscD4 at this; simpa [heq, hnbr] using this

/-! ## Block 5: Popoviciu Covariance Bound, General Clustering & `Check 3A` (`0 ≤ β < 1 / 7`) -/

private theorem abs_cov_le_quarter_osc_of_pos_exp_f168 {α : Type*}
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
    |E (fun x => (F x - E F) * (H x - E H))| ≤ (1 / 4 : ℝ) * BF * BH := by
  have hE_const : ∀ c, E (fun _ => c) = c := fun c => by
    have := hE_smul c (hP_const 1); simpa [hE_one] using this
  have hE_sub : ∀ {f g}, P f → P g → E (fun x => f x - g x) = E f - E g := fun {f g} hf hg => by
    have h1 := hE_add hf (hP_smul (-1) hg); have h2 := hE_smul (-1) hg
    have hfun : (fun x => f x - g x) = (fun x => f x + (-1) * g x) := by funext x; ring
    rw [hfun, h1, h2]; ring
  let X : α → ℝ := fun x => F x - cF
  let Y : α → ℝ := fun x => H x - cH
  have hX : P X := hP_sub hF (hP_const cF)
  have hY : P Y := hP_sub hH (hP_const cH)
  have hEX : E X = E F - cF := by change E (fun x => F x - cF) = _; rw [hE_sub hF (hP_const cF), hE_const]
  have hEY : E Y = E H - cH := by change E (fun x => H x - cH) = _; rw [hE_sub hH (hP_const cH), hE_const]
  have hcov_eq : E (fun x => (F x - E F) * (H x - E H)) = E (fun x => (X x - E X) * (Y x - E Y)) := by
    congr 1; funext x; dsimp only [X, Y]; rw [hEX, hEY]; ring
  have hquad : ∀ a b : ℝ,
      0 ≤ a ^ 2 * E (fun x => (X x - E X) * (X x - E X)) +
          2 * a * b * E (fun x => (X x - E X) * (Y x - E Y)) +
          b ^ 2 * E (fun x => (Y x - E Y) * (Y x - E Y)) := by
    intro a b
    let U : α → ℝ := fun x => X x - E X
    let V : α → ℝ := fun x => Y x - E Y
    have hU : P U := hP_sub hX (hP_const (E X)); have hV : P V := hP_sub hY (hP_const (E Y))
    have hnn := hE_nonneg (hP_mul (hP_add (hP_smul a hU) (hP_smul b hV))
      (hP_add (hP_smul a hU) (hP_smul b hV))) (fun _ => mul_self_nonneg _)
    have hpt : (fun x => (a * U x + b * V x) * (a * U x + b * V x)) =
        (fun x => (a ^ 2 * (U x * U x) + (2 * a * b) * (U x * V x)) + b ^ 2 * (V x * V x)) := by funext x; ring
    rw [hpt, hE_add (hP_add (hP_smul (a ^ 2) (hP_mul hU hU)) (hP_smul (2 * a * b) (hP_mul hU hV)))
          (hP_smul (b ^ 2) (hP_mul hV hV)),
        hE_add (hP_smul (a ^ 2) (hP_mul hU hU)) (hP_smul (2 * a * b) (hP_mul hU hV)),
        hE_smul (a ^ 2) (hP_mul hU hU), hE_smul (2 * a * b) (hP_mul hU hV),
        hE_smul (b ^ 2) (hP_mul hV hV)] at hnn
    exact hnn
  have hvar_bd : ∀ (Z : α → ℝ) (B : ℝ), P Z → (∀ x, |Z x| ≤ B / 2) →
      E (fun x => (Z x - E Z) * (Z x - E Z)) ≤ (B / 2) ^ 2 := by
    intro Z B hZ hbd
    have hpt : (fun x => (Z x - E Z) * (Z x - E Z)) =
        (fun x => (Z x * Z x - (2 * E Z) * Z x) + E Z * E Z) := by funext x; ring
    have heq : E (fun x => (Z x - E Z) * (Z x - E Z)) = E (fun x => Z x * Z x) - E Z * E Z := by
      rw [hpt, hE_add (hP_sub (hP_mul hZ hZ) (hP_smul (2 * E Z) hZ)) (hP_const (E Z * E Z)),
          hE_sub (hP_mul hZ hZ) (hP_smul (2 * E Z) hZ), hE_smul (2 * E Z) hZ, hE_const]; ring
    have hsq : E (fun x => Z x * Z x) ≤ (B / 2) ^ 2 := by
      have hnn := hE_nonneg (hP_sub (hP_const ((B / 2) ^ 2)) (hP_mul hZ hZ)) (fun x => by
        have h := hbd x; have hs : |Z x| ^ 2 ≤ (B / 2) ^ 2 := by nlinarith [abs_nonneg (Z x)]
        rw [sq_abs] at hs; linarith)
      rw [hE_sub (hP_const ((B / 2) ^ 2)) (hP_mul hZ hZ), hE_const] at hnn; linarith
    rw [heq]; nlinarith [mul_self_nonneg (E Z)]
  set vX := E (fun x => (X x - E X) * (X x - E X))
  set vY := E (fun x => (Y x - E Y) * (Y x - E Y))
  set cXY := E (fun x => (X x - E X) * (Y x - E Y))
  have hvX_nn : 0 ≤ vX := by simpa using hquad 1 0
  have hvY_nn : 0 ≤ vY := by simpa using hquad 0 1
  have hcs : cXY ^ 2 ≤ vX * vY := by
    by_cases hvY0 : vY = 0
    · have hc0 : cXY = 0 := by
        by_contra hne
        have hbad := hquad 1 (-(vX + 1) / (2 * cXY)); rw [hvY0] at hbad
        have hsimp : 2 * 1 * (-(vX + 1) / (2 * cXY)) * cXY = -(vX + 1) := by
          rw [mul_one, show 2 * (-(vX + 1) / (2 * cXY)) * cXY = (-(vX + 1) / (2 * cXY)) * (2 * cXY) by ring,
              div_mul_cancel₀ _ (mul_ne_zero (by norm_num) hne)]
        linarith
      rw [hc0, hvY0]; norm_num
    · have hvY_pos : 0 < vY := lt_of_le_of_ne hvY_nn (Ne.symm hvY0)
      have hbad := hquad vY (-cXY)
      have hfac : vY ^ 2 * vX + 2 * vY * (-cXY) * cXY + (-cXY) ^ 2 * vY = vY * (vX * vY - cXY ^ 2) := by ring
      rw [hfac] at hbad; nlinarith
  have hsq_bd : cXY ^ 2 ≤ ((1 / 4 : ℝ) * BF * BH) ^ 2 := by
    have hmul := mul_le_mul (hvar_bd X BF hX hcF) (hvar_bd Y BH hY hcH) hvY_nn (sq_nonneg _)
    nlinarith
  rw [hcov_eq, show |cXY| = Real.sqrt (cXY ^ 2) by rw [Real.sqrt_sq_eq_abs]]
  exact (Real.sqrt_le_sqrt hsq_bd).trans_eq (Real.sqrt_sq (by positivity))

private theorem wilsonCovD4_le_quarter_osc_f168 (L : ℕ) [NeZero L] (hEven : Even L) (β : ℝ)
    (F H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) (hH : Continuous H)
    (BF BH : ℝ) (hBF : 0 ≤ BF) (hBH : 0 ≤ BH)
    (hF_osc : ∀ ω₁ ω₂, |F ω₁ - F ω₂| ≤ BF) (hH_osc : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ BH) :
    |wilsonCovD4 L hEven β F H| ≤ (1 / 4 : ℝ) * BF * BH := by
  let W := wilsonBoltzmannWeightD4 L hEven (sunChar 3) β
  have hW_c : Continuous W := wilsonBoltzmannWeightD4_cont_f168 L hEven β
  have hZ_pos : 0 < wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β :=
    pos_integral_of_pos_cont_f168 (wilsonHaarD4 L (SUNGroup 3)) W hW_c (fun _ => Real.exp_pos _)
  have hmid : ∀ (φ : GaugeFieldD4 L (SUNGroup 3) → ℝ) (B : ℝ), Continuous φ →
      (∀ ω₁ ω₂, |φ ω₁ - φ ω₂| ≤ B) → ∃ c : ℝ, ∀ ω, |φ ω - c| ≤ B / 2 := by
    intro φ B hφ hosc
    obtain ⟨wmax, _, hmax⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hφ.continuousOn
    obtain ⟨wmin, _, hmin⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hφ.continuousOn
    refine ⟨(φ wmax + φ wmin) / 2, fun ω => ?_⟩
    have h1 : φ ω ≤ φ wmax := hmax (Set.mem_univ ω)
    have h2 : φ wmin ≤ φ ω := hmin (Set.mem_univ ω)
    have h3 : φ wmax - φ wmin ≤ B := le_trans (le_abs_self _) (hosc wmax wmin)
    rw [abs_le]; constructor <;> linarith
  obtain ⟨cF, hcF⟩ := hmid F BF hF hF_osc
  obtain ⟨cH, hcH⟩ := hmid H BH hH hH_osc
  exact abs_cov_le_quarter_osc_of_pos_exp_f168 Continuous (wilsonExpectD4 L hEven β)
    (fun _ => continuous_const) (fun hf hg => hf.add hg) (fun hf hg => hf.sub hg)
    (fun hf hg => hf.mul hg) (fun _ {f} hf => continuous_const.mul hf)
    (by unfold wilsonExpectD4; simp only [one_mul]; exact div_self (ne_of_gt hZ_pos))
    (fun {f g} hf hg => by
      unfold wilsonExpectD4
      rw [show (fun ω => (f ω + g ω) * W ω) = (fun ω => f ω * W ω + g ω * W ω) by funext ω; ring,
          integral_add (f := fun ω => f ω * W ω) (g := fun ω => g ω * W ω)
            ((hf.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            ((hg.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)),
          add_div])
    (fun c {f} _ => by
      unfold wilsonExpectD4
      rw [show (fun ω => c * f ω * W ω) = (fun ω => c * (f ω * W ω)) by funext ω; ring,
          integral_const_mul, mul_div_assoc])
    (fun {f} _ hnn => by
      unfold wilsonExpectD4
      exact div_nonneg (integral_nonneg fun ω => mul_nonneg (hnn ω) (le_of_lt (Real.exp_pos _))) (le_of_lt hZ_pos))
    F H hF hH cF cH BF BH hBF hBH hcF hcH

/-- 3. **Elementary `48 / 49 < 1` verification that `(16 / √24) · exp(4.75 β) · β < 1` on `0 ≤ β < 1 / 7`.** -/
theorem pinsker_rate_lt_one_on_one_seventh (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 7 : ℝ)) :
    (16 / Real.sqrt 24) * Real.exp ((19 / 4 : ℝ) * β) * β < 1 := by
  have h1 : (19 / 2 : ℝ) * β < 3 / 2 := by linarith
  have he3 : Real.exp 3 < (9 / 2 : ℝ) ^ 2 := by
    have he1 : Real.exp 1 < (272 / 100 : ℝ) := lt_trans Real.exp_one_lt_d9 (by norm_num)
    have hpow : Real.exp 3 = Real.exp 1 ^ 3 := by rw [← Real.exp_nat_mul]; norm_num
    rw [hpow]; nlinarith [Real.exp_pos 1, sq_nonneg (Real.exp 1)]
  have he32 : Real.exp (3 / 2 : ℝ) < 9 / 2 := by
    have hsq : Real.exp (3 / 2 : ℝ) ^ 2 = Real.exp 3 := by rw [← Real.exp_nat_mul]; norm_num
    nlinarith [Real.exp_pos (3 / 2 : ℝ), he3, hsq]
  have he_bd : Real.exp ((19 / 2 : ℝ) * β) < 9 / 2 := lt_trans (Real.exp_lt_exp.mpr h1) he32
  have hsq_lt : ((16 / Real.sqrt 24) * Real.exp ((19 / 4 : ℝ) * β) * β) ^ 2 < 1 := by
    rw [mul_pow, mul_pow, div_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 24), ← Real.exp_nat_mul]
    rw [show (2 : ℕ) * ((19 / 4 : ℝ) * β) = (19 / 2 : ℝ) * β by push_cast; ring]
    have hb2 : β ^ 2 < (1 / 7 : ℝ) ^ 2 := by nlinarith
    calc (16 ^ 2 / 24 : ℝ) * Real.exp ((19 / 2 : ℝ) * β) * β ^ 2
        ≤ (16 ^ 2 / 24 : ℝ) * Real.exp ((19 / 2 : ℝ) * β) * (1 / 7 : ℝ) ^ 2 :=
          mul_le_mul_of_nonneg_left (le_of_lt hb2) (by positivity)
      _ < (16 ^ 2 / 24 : ℝ) * (9 / 2 : ℝ) * (1 / 7 : ℝ) ^ 2 := by nlinarith
      _ = 48 / 49 := by norm_num
      _ < 1 := by norm_num
  have hnn : 0 ≤ (16 / Real.sqrt 24) * Real.exp ((19 / 4 : ℝ) * β) * β := by positivity
  nlinarith

/-- 4. **General `F168` `D₄` Pinsker–Schur weighted-sweep clustering** for ANY `β ≥ 0` with
       `α(β) = (16 / √24) · exp(4.75 β) · β < 1`. -/
theorem d4_su3_pinsker_dobrushin_clustering_gen_4d
    (L : ℕ) [NeZero L] (hEven : Even L) (hL4 : 4 ≤ L)
    (β : ℝ) (hβ0 : 0 ≤ β)
    (hα_lt : (16 / Real.sqrt 24) * Real.exp ((19 / 4 : ℝ) * β) * β < 1)
    (S_F S_G : Finset (SiteD4 L × Fin 12))
    (F H : GaugeFieldD4 L (SUNGroup 3) → ℝ) (hF : Continuous F) (hH : Continuous H)
    (hF_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ S_F, ω₁ e = ω₂ e) → F ω₁ = F ω₂)
    (hH_supp : ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3), (∀ e ∈ S_G, ω₁ e = ω₂ e) → H ω₁ = H ω₂)
    (oscF : ℝ) (hoscF_nn : 0 ≤ oscF) (hoscF : ∀ ω₁ ω₂, |F ω₁ - F ω₂| ≤ oscF)
    (b0 : (SiteD4 L × Fin 12) → ℝ) (hb0_nn : ∀ v, 0 ≤ b0 v)
    (hb0_supp : ∀ v, v ∉ S_G → b0 v = 0)
    (hb0 : ∀ v ω u₁ u₂, |H (updateLinkD4 L ω v u₁) - H (updateLinkD4 L ω v u₂)| ≤ b0 v)
    (t₀ : ℕ) (ht₀ : t₀ < L) (d_F d_G : ℕ)
    (hdF : ∀ u ∈ S_F, d_F ≤ torusTimeDist L u.1.1.1.val t₀)
    (hdG : ∀ v ∈ S_G, torusTimeDist L v.1.1.1.val t₀ ≤ d_G) :
    |wilsonCovD4 L hEven β F H| ≤
      (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) *
        ((16 / Real.sqrt 24) * Real.exp ((19 / 4 : ℝ) * β) * β) ^ (d_F - d_G) := by
  set α_edge : ℝ := (1 / Real.sqrt 24) * Real.exp ((19 / 4 : ℝ) * β) * β
  set α : ℝ := (16 / Real.sqrt 24) * Real.exp ((19 / 4 : ℝ) * β) * β
  have hα_eq : 16 * α_edge = α := by dsimp [α, α_edge]; ring
  have hαe_nn : 0 ≤ α_edge := by positivity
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
              have hd := nbrLinks16D4_time_dist_step_f168 L hEven e v (List.mem_toFinset.mp hv) t₀ ht₀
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
        ∃ (A : ℝ), 0 ≤ A ∧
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
      wilsonCovD4 L hEven β F Hn = wilsonCovD4 L hEven β F H ∧
      (∑ v ∈ compF, bn v) ≤ α ^ n * (∑ v ∈ compF, b0 v) := by
    intro n; induction n with
    | zero =>
      simp only [Function.iterate_zero, id_eq, pow_zero, one_mul]
      exact ⟨hH, hb0_nn, hb0, trivial, le_refl _⟩
    | succ n ih =>
      obtain ⟨hHn_c, hbn_nn, hbn_bd, hcov_n, hSn_le⟩ := ih
      have hfold_step : ∀ (ls : List (SiteD4 L × Fin 12)), (∀ e ∈ ls, e ∉ S_F) →
          Continuous (sweepLinksD4 L hEven β ls ((sweepLinksD4 L hEven β es)^[n] H)) ∧
          (∀ v, 0 ≤ sweepOscD4 L hEven α_edge ls ((sweepOscD4 L hEven α_edge es)^[n] b0) v) ∧
          (∀ v ω u₁ u₂,
            |sweepLinksD4 L hEven β ls ((sweepLinksD4 L hEven β es)^[n] H) (updateLinkD4 L ω v u₁) -
             sweepLinksD4 L hEven β ls ((sweepLinksD4 L hEven β es)^[n] H) (updateLinkD4 L ω v u₂)| ≤
              sweepOscD4 L hEven α_edge ls ((sweepOscD4 L hEven α_edge es)^[n] b0) v) ∧
          wilsonCovD4 L hEven β F (sweepLinksD4 L hEven β ls ((sweepLinksD4 L hEven β es)^[n] H)) =
            wilsonCovD4 L hEven β F ((sweepLinksD4 L hEven β es)^[n] H) := by
        intro ls hls; induction ls using List.reverseRecOn with
        | nil => exact ⟨hHn_c, hbn_nn, hbn_bd, rfl⟩
        | append_singleton pre e ihp =>
          obtain ⟨hpre_c, hpre_nn, hpre_bd, hpre_cov⟩ := ihp (fun x hx => hls x (by simp [hx]))
          have he_nf : e ∉ S_F := hls e (by simp)
          have hF_ind_e : ∀ ω u₁ u₂, F (updateLinkD4 L ω e u₁) = F (updateLinkD4 L ω e u₂) :=
            fun ω u₁ u₂ => hF_supp _ _ fun z hz => by
              unfold updateLinkD4; simp [show z ≠ e from fun h => he_nf (h ▸ hz)]
          have htilt := d4_su3_pinsker_single_link_dobrushin_tilt_4d L hEven hL4 β hβ0 e _ hpre_c _ hpre_nn hpre_bd
          have heqL : sweepLinksD4 L hEven β (pre ++ [e]) ((sweepLinksD4 L hEven β es)^[n] H) =
              condExpLinkD4 L hEven β e (sweepLinksD4 L hEven β pre ((sweepLinksD4 L hEven β es)^[n] H)) := by
            unfold sweepLinksD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
          have heqO : sweepOscD4 L hEven α_edge (pre ++ [e]) ((sweepOscD4 L hEven α_edge es)^[n] b0) =
              stepOscD4 L hEven α_edge e (sweepOscD4 L hEven α_edge pre ((sweepOscD4 L hEven α_edge es)^[n] b0)) := by
            unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
          rw [heqL, heqO]
          exact ⟨condExpLinkD4_cont_f168 L hEven β e _ hpre_c, hstep_nn e _ hpre_nn, htilt.1,
            by rw [htilt.2 F hF hF_ind_e, hpre_cov]⟩
      obtain ⟨hc', hnn', hbd', hcov'⟩ := hfold_step es (fun e he => (hmem_es e).mp he)
      refine ⟨by simpa [Function.iterate_succ_apply'] using hc',
              by simpa [Function.iterate_succ_apply'] using hnn',
              by simpa [Function.iterate_succ_apply'] using hbd',
              by rw [Function.iterate_succ_apply', hcov', hcov_n], ?_⟩
      rw [Function.iterate_succ_apply']
      calc ∑ v ∈ compF, sweepOscD4 L hEven α_edge es ((sweepOscD4 L hEven α_edge es)^[n] b0) v
          ≤ α * ∑ v ∈ compF, ((sweepOscD4 L hEven α_edge es)^[n] b0) v := hsweep_contract _ hbn_nn
        _ ≤ α * (α ^ n * ∑ v ∈ compF, b0 v) := mul_le_mul_of_nonneg_left hSn_le hα_nn
        _ = α ^ (n + 1) * ∑ v ∈ compF, b0 v := by rw [pow_succ]; ring
  by_cases hle_dg : d_G ≤ d_F
  · by_cases hβz : β = 0
    · subst hβz
      by_cases hdg : d_F - d_G = 0
      · rw [hdg, pow_zero, mul_one]
        have hH_osc : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ ∑ v ∈ S_G, b0 v := fun ω₁ ω₂ => by
          have := diff_le_sum_osc_f168 L H b0 hb0 (Finset.univ : Finset (SiteD4 L × Fin 12)).toList ω₁ ω₂
            (fun _ h => absurd (by simp) h)
          have hsum_eq : ((Finset.univ : Finset (SiteD4 L × Fin 12)).toList.map b0).sum = ∑ v ∈ S_G, b0 v := by
            rw [Finset.sum_map_toList]; symm
            exact Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => hb0_supp v hv
          exact hsum_eq ▸ this
        exact wilsonCovD4_le_quarter_osc_f168 L hEven 0 F H hF hH oscF (∑ v ∈ S_G, b0 v)
          hoscF_nn (Finset.sum_nonneg fun v _ => hb0_nn v) hoscF hH_osc
      · have hpos : 0 < d_F - d_G := Nat.pos_of_ne_zero hdg
        rw [show α = 0 by simp [α], zero_pow (ne_of_gt hpos), mul_zero]
        have hdisj : Disjoint S_F S_G := Finset.disjoint_left.mpr fun e heF heG =>
          absurd (le_trans (hdF e heF) (hdG e heG)) (not_le_of_gt (Nat.lt_of_sub_pos hpos))
        obtain ⟨hH1_c, hbn1_nn, hbd1, hcov1, hS1⟩ := hiter_props 1
        have hS1_zero : ∑ v ∈ compF, ((sweepOscD4 L hEven α_edge es)^[1] b0) v ≤ 0 := by simpa [α] using hS1
        have hsum_SF : ∀ v ∈ S_F, ((sweepOscD4 L hEven α_edge es)^[1] b0) v = 0 := by
          intro v hv
          have h0e : ∀ (ls : List (SiteD4 L × Fin 12)), ∀ v,
              v ∉ ls → sweepOscD4 L hEven α_edge ls b0 v = b0 v := by
            intro ls; induction ls using List.reverseRecOn with
            | nil => intro v _; rfl
            | append_singleton pre e ihp =>
              intro v hnv; unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
              unfold stepOscD4; rw [if_neg (fun h => hnv (by rw [h]; exact List.mem_append_right _ (List.mem_singleton_self e)))]
              have hpre_v : sweepOscD4 L hEven α_edge pre b0 v = b0 v :=
                ihp v (fun h => hnv (List.mem_append_left [e] h))
              split_ifs
              · change sweepOscD4 L hEven α_edge pre b0 v + α_edge * sweepOscD4 L hEven α_edge pre b0 e = b0 v
                rw [hpre_v, show α_edge = 0 by simp [α_edge], zero_mul, add_zero]
              · exact hpre_v
          change sweepOscD4 L hEven α_edge es b0 v = 0
          rw [h0e es v (fun hm => (hmem_es v).mp hm hv)]
          exact hb0_supp v (Finset.disjoint_left.mp hdisj hv)
        have hH1_const : ∀ ω₁ ω₂, (sweepLinksD4 L hEven 0 es)^[1] H ω₁ = (sweepLinksD4 L hEven 0 es)^[1] H ω₂ := by
          intro ω₁ ω₂
          have hle := diff_le_sum_osc_f168 L _ _ hbd1
            (Finset.univ : Finset (SiteD4 L × Fin 12)).toList ω₁ ω₂ (fun _ h => absurd (by simp) h)
          have hsum_all : ((Finset.univ : Finset (SiteD4 L × Fin 12)).toList.map
              ((sweepOscD4 L hEven α_edge es)^[1] b0)).sum = 0 := by
            rw [Finset.sum_map_toList, (Finset.sum_sdiff (Finset.subset_univ S_F)).symm,
                Finset.sum_eq_zero hsum_SF, le_antisymm hS1_zero (Finset.sum_nonneg fun v _ => hbn1_nn v), add_zero]
          rw [hsum_all] at hle; exact sub_eq_zero.mp (abs_nonpos_iff.mp hle)
        have hcov0 := wilsonCovD4_le_quarter_osc_f168 L hEven 0 F _ hF hH1_c oscF 0 hoscF_nn (le_refl 0) hoscF
          (fun ω₁ ω₂ => by rw [hH1_const ω₁ ω₂, sub_self, abs_zero])
        rw [← hcov1]; simpa using hcov0
    · have hα_pos : 0 < α := by have : 0 < β := lt_of_le_of_ne hβ0 (Ne.symm hβz); positivity
      set ρ : ℝ := 1 / α
      have hρ1 : 1 ≤ ρ := by dsimp [ρ]; rw [le_div_iff₀ hα_pos]; linarith
      have hρα : ρ * α ≤ 1 := by dsimp [ρ]; rw [div_mul_cancel₀ 1 (ne_of_gt hα_pos)]
      have hρ_pos : 0 < ρ := by linarith
      set w : (SiteD4 L × Fin 12) → ℝ := fun v => ρ ^ torusTimeDist L v.1.1.1.val t₀
      have hΦ_iter : ∀ n : ℕ, ∑ v, w v * ((sweepOscD4 L hEven α_edge es)^[n] b0) v ≤ ∑ v, w v * b0 v := by
        intro n; induction n with
        | zero => simp
        | succ n ih =>
          rw [Function.iterate_succ_apply']
          have hfold_Φ : ∀ (ls : List (SiteD4 L × Fin 12)),
              ∑ v, w v * sweepOscD4 L hEven α_edge ls ((sweepOscD4 L hEven α_edge es)^[n] b0) v ≤
              ∑ v, w v * ((sweepOscD4 L hEven α_edge es)^[n] b0) v := by
            intro ls; induction ls using List.reverseRecOn with
            | nil => exact le_refl _
            | append_singleton pre e ihp =>
              unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
              have hnn_pre : ∀ v, 0 ≤ sweepOscD4 L hEven α_edge pre ((sweepOscD4 L hEven α_edge es)^[n] b0) v := by
                have : ∀ (ms : List (SiteD4 L × Fin 12)), ∀ v,
                    0 ≤ sweepOscD4 L hEven α_edge ms ((sweepOscD4 L hEven α_edge es)^[n] b0) v := by
                  intro ms; induction ms using List.reverseRecOn with
                  | nil => exact (hiter_props n).2.1
                  | append_singleton p2 x ih2 =>
                    intro v; unfold sweepOscD4; rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
                    exact hstep_nn x _ ih2 v
                exact this pre
              exact le_trans (hΦ_mono ρ hρ1 hρα e _ hnn_pre) ihp
          exact le_trans (hfold_Φ es) ih
      have hΦ0_le : ∑ v, w v * b0 v ≤ ρ ^ d_G * ∑ v ∈ S_G, b0 v := by
        calc ∑ v, w v * b0 v = ∑ v ∈ S_G, w v * b0 v := by
              symm; exact Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => by rw [hb0_supp v hv, mul_zero]
          _ ≤ ∑ v ∈ S_G, ρ ^ d_G * b0 v := Finset.sum_le_sum fun v hv =>
              mul_le_mul_of_nonneg_right (pow_le_pow_right₀ hρ1 (hdG v hv)) (hb0_nn v)
          _ = ρ ^ d_G * ∑ v ∈ S_G, b0 v := (Finset.mul_sum _ _ _).symm
      have hbound_n : ∀ n : ℕ,
          |wilsonCovD4 L hEven β F H| ≤
            (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) +
            (1 / 2 : ℝ) * oscF * (α ^ n * ∑ v ∈ compF, b0 v) := by
        intro n
        obtain ⟨hHn_c, hbn_nn, hbn_bd, hcov_n, hSn_le⟩ := hiter_props n
        let Gn : GaugeFieldD4 L (SUNGroup 3) → ℝ := fun ω => (sweepLinksD4 L hEven β es)^[n] H (clampToD4 L S_F ω)
        have hclamp_c : Continuous (clampToD4 L (G := SUNGroup 3) S_F) := continuous_pi fun e' => by
          unfold clampToD4; by_cases h : e' ∈ S_F
          · simp only [h, ↓reduceIte]; exact continuous_apply e'
          · simp only [h, ↓reduceIte]; exact continuous_const
        have hGn_c : Continuous Gn := hHn_c.comp hclamp_c
        have happrox : ∀ ω, |(sweepLinksD4 L hEven β es)^[n] H ω - Gn ω| ≤ α ^ n * ∑ v ∈ compF, b0 v := fun ω => by
          have h1 := diff_le_sum_osc_f168 L _ _ hbn_bd es ω (clampToD4 L S_F ω) fun e' he' => by
            unfold clampToD4; rw [if_pos (not_not.mp (mt (hmem_es e').mpr he'))]
          exact le_trans h1 ((Finset.sum_map_toList compF ((sweepOscD4 L hEven α_edge es)^[n] b0)).symm ▸ hSn_le)
        have hGn_osc : ∀ ω₁ ω₂, |Gn ω₁ - Gn ω₂| ≤ (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G) := fun ω₁ ω₂ => by
          have h1 := diff_le_sum_osc_f168 L _ _ hbn_bd S_F.toList
            (clampToD4 L S_F ω₁) (clampToD4 L S_F ω₂) fun e' he' => by
              unfold clampToD4; have hnf : e' ∉ S_F := fun hm => he' (Finset.mem_toList.mpr hm)
              rw [if_neg hnf, if_neg hnf]
          rw [Finset.sum_map_toList S_F _] at h1
          have h2 : ρ ^ d_F * ∑ v ∈ S_F, ((sweepOscD4 L hEven α_edge es)^[n] b0) v ≤ ρ ^ d_G * ∑ v ∈ S_G, b0 v :=
            calc _ = ∑ v ∈ S_F, ρ ^ d_F * ((sweepOscD4 L hEven α_edge es)^[n] b0) v := Finset.mul_sum _ _ _
              _ ≤ ∑ v ∈ S_F, w v * ((sweepOscD4 L hEven α_edge es)^[n] b0) v :=
                  Finset.sum_le_sum fun v hv => mul_le_mul_of_nonneg_right (pow_le_pow_right₀ hρ1 (hdF v hv)) (hbn_nn v)
              _ ≤ ∑ v, w v * ((sweepOscD4 L hEven α_edge es)^[n] b0) v :=
                  Finset.sum_le_univ_sum_of_nonneg fun v => mul_nonneg (pow_nonneg (le_of_lt hρ_pos) _) (hbn_nn v)
              _ ≤ ∑ v, w v * b0 v := hΦ_iter n
              _ ≤ ρ ^ d_G * ∑ v ∈ S_G, b0 v := hΦ0_le
          have hpow_le : (ρ ^ d_G) / (ρ ^ d_F) ≤ α ^ (d_F - d_G) := by
            rw [show ρ ^ d_F = ρ ^ d_G * ρ ^ (d_F - d_G) by rw [← pow_add, Nat.add_sub_cancel' hle_dg],
                div_mul_eq_div_div, div_self (ne_of_gt (pow_pos hρ_pos d_G)), one_div, ← inv_pow,
                show ρ⁻¹ = α by dsimp [ρ]; rw [one_div, inv_inv]]
          have hstep_div := (le_div_iff₀' (pow_pos hρ_pos d_F)).mpr h2
          rw [mul_div_right_comm] at hstep_div
          exact le_trans h1 (le_trans hstep_div (by
            rw [mul_comm]; exact mul_le_mul_of_nonneg_left hpow_le (Finset.sum_nonneg fun v _ => hb0_nn v)))
        have hcov_split : wilsonCovD4 L hEven β F ((sweepLinksD4 L hEven β es)^[n] H) =
            wilsonCovD4 L hEven β F Gn +
            wilsonCovD4 L hEven β F (fun ω => (sweepLinksD4 L hEven β es)^[n] H ω - Gn ω) := by
          unfold wilsonCovD4 wilsonExpectD4
          have hW_c := wilsonBoltzmannWeightD4_cont_f168 L hEven β
          have hE_sub :
              ∫ ω, ((sweepLinksD4 L hEven β es)^[n] H ω - Gn ω) * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L (SUNGroup 3)) =
              (∫ ω, (sweepLinksD4 L hEven β es)^[n] H ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L (SUNGroup 3))) -
              (∫ ω, Gn ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω ∂(wilsonHaarD4 L (SUNGroup 3))) := by
            rw [← integral_sub
              (f := fun ω => (sweepLinksD4 L hEven β es)^[n] H ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
              (g := fun ω => Gn ω * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
              ((hHn_c.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
              ((hGn_c.mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
            exact integral_congr_ae (Filter.Eventually.of_forall fun _ => by ring)
          rw [← add_div, ← integral_add
            (f := fun ω => (F ω - (∫ ω', F ω' * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω' ∂(wilsonHaarD4 L (SUNGroup 3))) / wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
              (Gn ω - (∫ ω', Gn ω' * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω' ∂(wilsonHaarD4 L (SUNGroup 3))) / wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
              wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
            (g := fun ω => (F ω - (∫ ω', F ω' * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω' ∂(wilsonHaarD4 L (SUNGroup 3))) / wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
              (((sweepLinksD4 L hEven β es)^[n] H ω - Gn ω) - (∫ ω', ((sweepLinksD4 L hEven β es)^[n] H ω' - Gn ω') * wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω' ∂(wilsonHaarD4 L (SUNGroup 3))) / wilsonPartitionD4 L hEven (SUNGroup 3) (sunChar 3) β) *
              wilsonBoltzmannWeightD4 L hEven (sunChar 3) β ω)
            ((((hF.sub continuous_const).mul (hGn_c.sub continuous_const)).mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
            ((((hF.sub continuous_const).mul ((hHn_c.sub hGn_c).sub continuous_const)).mul hW_c).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))]
          congr 1; exact integral_congr_ae (Filter.Eventually.of_forall fun _ => by rw [hE_sub, sub_div]; ring)
        have hc1 := wilsonCovD4_le_quarter_osc_f168 L hEven β F Gn hF hGn_c oscF
          ((∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G)) hoscF_nn
          (mul_nonneg (Finset.sum_nonneg fun v _ => hb0_nn v) (pow_nonneg hα_nn _)) hoscF hGn_osc
        have hc2 := wilsonCovD4_le_quarter_osc_f168 L hEven β F (fun ω => (sweepLinksD4 L hEven β es)^[n] H ω - Gn ω)
          hF (hHn_c.sub hGn_c) oscF (2 * (α ^ n * ∑ v ∈ compF, b0 v)) hoscF_nn
          (mul_nonneg (by norm_num) (mul_nonneg (pow_nonneg hα_nn n) (Finset.sum_nonneg fun v _ => hb0_nn v))) hoscF
          (fun ω₁ ω₂ => by
            calc _ ≤ |(sweepLinksD4 L hEven β es)^[n] H ω₁ - Gn ω₁| + |(sweepLinksD4 L hEven β es)^[n] H ω₂ - Gn ω₂| := abs_sub _ _
              _ ≤ (α ^ n * ∑ v ∈ compF, b0 v) + (α ^ n * ∑ v ∈ compF, b0 v) := add_le_add (happrox ω₁) (happrox ω₂)
              _ = 2 * (α ^ n * ∑ v ∈ compF, b0 v) := by ring)
        rw [← hcov_n, hcov_split]
        calc _ ≤ |wilsonCovD4 L hEven β F Gn| +
                |wilsonCovD4 L hEven β F (fun ω => (sweepLinksD4 L hEven β es)^[n] H ω - Gn ω)| := abs_add_le _ _
          _ ≤ _ := add_le_add hc1 hc2
          _ = _ := by ring
      by_contra hlt; push_neg at hlt
      set target := (1 / 4 : ℝ) * oscF * (∑ v ∈ S_G, b0 v) * α ^ (d_F - d_G)
      set ε := |wilsonCovD4 L hEven β F H| - target
      have hε_pos : 0 < ε := sub_pos.mpr hlt
      set K := (1 / 2 : ℝ) * oscF * (∑ v ∈ compF, b0 v) + 1
      have hK_pos : 0 < K := by
        have hSnn : 0 ≤ ∑ v ∈ compF, b0 v := Finset.sum_nonneg fun v _ => hb0_nn v
        have : 0 ≤ (1 / 2 : ℝ) * oscF * ∑ v ∈ compF, b0 v :=
          mul_nonneg (mul_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2) hoscF_nn) hSnn
        dsimp [K]; linarith
      obtain ⟨n, hn⟩ := exists_pow_lt_of_lt_one (div_pos hε_pos hK_pos) hα_lt
      have hbn := hbound_n n
      have hsmall : (1 / 2 : ℝ) * oscF * (α ^ n * ∑ v ∈ compF, b0 v) < ε := by
        have h2 : α ^ n * K < ε := (lt_div_iff₀ hK_pos).mp hn
        have h3 : α ^ n * ((1 / 2 : ℝ) * oscF * ∑ v ∈ compF, b0 v) ≤ α ^ n * K :=
          mul_le_mul_of_nonneg_left (by dsimp [K]; linarith) (pow_nonneg hα_nn n)
        linarith
      linarith
  · rw [Nat.sub_eq_zero_of_le (le_of_not_ge hle_dg), pow_zero, mul_one]
    have hH_osc : ∀ ω₁ ω₂, |H ω₁ - H ω₂| ≤ ∑ v ∈ S_G, b0 v := fun ω₁ ω₂ => by
      have := diff_le_sum_osc_f168 L H b0 hb0 (Finset.univ : Finset (SiteD4 L × Fin 12)).toList ω₁ ω₂
        (fun _ h => absurd (by simp) h)
      have hsum_eq : ((Finset.univ : Finset (SiteD4 L × Fin 12)).toList.map b0).sum = ∑ v ∈ S_G, b0 v := by
        rw [Finset.sum_map_toList]; symm
        exact Finset.sum_subset (Finset.subset_univ S_G) fun v _ hv => hb0_supp v hv
      exact hsum_eq ▸ this
    exact wilsonCovD4_le_quarter_osc_f168 L hEven β F H hF hH oscF (∑ v ∈ S_G, b0 v)
      hoscF_nn (Finset.sum_nonneg fun v _ => hb0_nn v) hoscF hH_osc

/-- 5. **Unconditional `Check 3A` Pinsker–Schur Strong-Coupling Clustering (`0 ≤ β < 1 / 7`):**
       Expands `F167`'s `[0, 1/12)` window by **`+71.43%`** (`+128.57%` over `F164`'s `[0, 1/16)`)
       with `m₀ > 0` quantified strictly **outside** `∀ L` (`Even L ∧ 4 ≤ L`) on `wilsonHaarD4`. -/
theorem d4_su3_pinsker_dobrushin_check3a_one_seventh_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 7 : ℝ)) :
    ∃ m₀ : ℝ, 0 < m₀ ∧
      ∃ C : ℝ, 0 < C ∧
        ∀ (L : ℕ) [NeZero L], ∀ (hEven : Even L), 4 ≤ L →
          ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
            |wilsonCovD4 L hEven β
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
              (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
              C * Real.exp (-m₀ * (torusTimeDist L x.1.1.val y.1.1.val : ℝ)) := by
  set α : ℝ := (16 / Real.sqrt 24) * Real.exp ((19 / 4 : ℝ) * β) * β
  have hα_lt1 : α < 1 := pinsker_rate_lt_one_on_one_seventh β hβ0 hβ
  have hchi_diam : ∀ W₁ W₂ : SUNGroup 3, |sunChar 3 W₁ - sunChar 3 W₂| ≤ 3 / 2 :=
    su3_char_lower_bound_neg_half_and_sharp_diam.2.1
  have htri_bd : ∀ (L : ℕ) [NeZero L] (hEven : Even L), 4 ≤ L → ∀ (x y : SiteD4 L) (t₁ t₂ : Fin 96),
      |wilsonCovD4 L hEven β
        (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
        (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))| ≤
        (27 / 16 : ℝ) * α ^ (torusTimeDist L x.1.1.val y.1.1.val - 2) := by
    intro L _ hEven hL4 x y t₁ t₂
    have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L (0 : ℝ) 1 (le_refl (0 : ℝ)) one_pos
    have hlink_c : ∀ u k, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => linkDirD4 L hEven ω u k) :=
      fun u k => by unfold linkDirD4; by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte]
                    · exact continuous_apply _
                    · exact (continuous_apply _).inv
    have htri_c : ∀ u t, Continuous (fun ω : GaugeFieldD4 L (SUNGroup 3) => sunChar 3 (triHolonomyD4 L hEven ω u t)) :=
      fun u t => h265.1.comp (by unfold triHolonomyD4; exact ((hlink_c _ _).mul (hlink_c _ _)).mul (hlink_c _ _).inv)
    let SF := triEdgesD4 L hEven x t₁
    let SG := triEdgesD4 L hEven y t₂
    let b0 : (SiteD4 L × Fin 12) → ℝ := fun v => if v ∈ SG then (3 / 2 : ℝ) else 0
    have hsupp : ∀ u t, ∀ ω₁ ω₂ : GaugeFieldD4 L (SUNGroup 3),
        (∀ e ∈ triEdgesD4 L hEven u t, ω₁ e = ω₂ e) →
        sunChar 3 (triHolonomyD4 L hEven ω₁ u t) = sunChar 3 (triHolonomyD4 L hEven ω₂ u t) := by
      intro u t ω₁ ω₂ heq; congr 1
      have hlink : ∀ (z : SiteD4 L) (k : Fin 24), edgeOfRootD4 L hEven z k ∈ triEdgesD4 L hEven u t →
          linkDirD4 L hEven ω₁ z k = linkDirD4 L hEven ω₂ z k := by
        intro z k hm; unfold linkDirD4; unfold edgeOfRootD4 at hm
        by_cases h : k.val < 12 <;> simp only [h, ↓reduceDIte] at hm ⊢
        · exact heq _ hm
        · exact congrArg Inv.inv (heq _ hm)
      unfold triHolonomyD4; cases htr : tri96 t with
      | mk a bc => cases bc with | mk b c =>
        simp only [htr]
        rw [hlink u a (by simp [triEdgesD4, htr]),
            hlink (shiftSiteD4 L hEven u a) c (by simp [triEdgesD4, htr]),
            hlink u b (by simp [triEdgesD4, htr])]
    have hsum_b0 : ∑ v ∈ SG, b0 v ≤ (9 / 2 : ℝ) := by
      have hSG_card : SG.card ≤ 3 := by
        unfold SG triEdgesD4; exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ Finset.card_le_two)
      calc ∑ v ∈ SG, b0 v = ∑ _v ∈ SG, (3 / 2 : ℝ) := Finset.sum_congr rfl fun v hv => by simp [b0, hv]
        _ = (SG.card : ℝ) * (3 / 2 : ℝ) := by simp
        _ ≤ 3 * (3 / 2 : ℝ) := mul_le_mul_of_nonneg_right (by exact_mod_cast hSG_card) (by norm_num)
        _ = 9 / 2 := by norm_num
    have hd_edge : ∀ (u : SiteD4 L) (t : Fin 96) (e : SiteD4 L × Fin 12), e ∈ triEdgesD4 L hEven u t →
        torusTimeDist L e.1.1.1.val u.1.1.val ≤ 1 := by
      intro u t e he; unfold triEdgesD4 at he
      have hvec : ∀ (t : Fin 96) (μ : Fin 4),
          rootD4 (tri96 t).1 μ + rootD4 (tri96 t).2.2 μ = rootD4 (tri96 t).2.1 μ := by decide
      cases htr : tri96 t with
      | mk a bc => cases bc with | mk b c =>
        simp only [htr, Finset.mem_insert, Finset.mem_singleton] at he
        rcases he with rfl | rfl | rfl
        · unfold edgeOfRootD4; by_cases h : a.val < 12
          · rw [dif_pos h, torusTimeDist_self_f168]; exact Nat.zero_le 1
          · rw [dif_neg h]; exact torusTimeDist_shift_le_one_f168 L hEven u a
        · have hv : ∀ μ : Fin 4, rootD4 a μ + rootD4 c μ = rootD4 b μ := by
            intro μ; have := hvec t μ; simp only [htr] at this; exact this
          unfold edgeOfRootD4; by_cases h : c.val < 12
          · rw [dif_pos h]; exact torusTimeDist_shift_le_one_f168 L hEven u a
          · rw [dif_neg h]; dsimp; rw [shiftSiteD4_add_f168 L hEven u a c b hv]
            exact torusTimeDist_shift_le_one_f168 L hEven u b
        · unfold edgeOfRootD4; by_cases h : b.val < 12
          · rw [dif_pos h, torusTimeDist_self_f168]; exact Nat.zero_le 1
          · rw [dif_neg h]; exact torusTimeDist_shift_le_one_f168 L hEven u b
    have hmain := d4_su3_pinsker_dobrushin_clustering_gen_4d L hEven hL4 β hβ0 hα_lt1 SF SG
      (fun ω => sunChar 3 (triHolonomyD4 L hEven ω x t₁))
      (fun ω => sunChar 3 (triHolonomyD4 L hEven ω y t₂))
      (htri_c x t₁) (htri_c y t₂) (hsupp x t₁) (hsupp y t₂)
      (3 / 2 : ℝ) (by norm_num) (fun _ _ => hchi_diam _ _)
      b0 (fun v => by dsimp [b0]; split_ifs <;> norm_num)
      (fun v hv => by simp [b0, hv])
      (fun v ω u₁ u₂ => by
        dsimp [b0]; by_cases hv : v ∈ SG
        · rw [if_pos hv]; exact hchi_diam _ _
        · rw [if_neg hv]
          have heq := hsupp y t₂ (updateLinkD4 L ω v u₁) (updateLinkD4 L ω v u₂) fun z hz => by
            unfold updateLinkD4; simp [show z ≠ v from fun h => hv (h ▸ hz)]
          rw [heq, sub_self, abs_zero])
      y.1.1.val y.1.1.isLt (torusTimeDist L x.1.1.val y.1.1.val - 1) 1
      (fun e he => by
        have hstep := hd_edge x t₁ e he
        have htri := torusTimeDist_tri_f168 L x.1.1.val e.1.1.1.val y.1.1.val x.1.1.isLt e.1.1.1.isLt y.1.1.isLt
        rw [torusTimeDist_sym_f168 L x.1.1.val e.1.1.1.val] at htri
        exact Nat.sub_le_of_le_add (by linarith))
      (fun v hv => hd_edge y t₂ v hv)
    rw [Nat.sub_sub] at hmain
    exact le_trans hmain (mul_le_mul_of_nonneg_right (by linarith) (pow_nonneg (by positivity) _))
  by_cases hβz : β = 0
  · subst hβz; refine ⟨1, by norm_num, (27 / 16 : ℝ) * Real.exp 2, by positivity, ?_⟩
    intro L _ hEven hL4 x y t₁ t₂
    have hb := htri_bd L hEven hL4 x y t₁ t₂
    have hα0 : α = 0 := by simp [α]
    rw [hα0] at hb
    by_cases hd : 2 < torusTimeDist L x.1.1.val y.1.1.val
    · rw [zero_pow (Nat.sub_ne_zero_of_lt hd), mul_zero] at hb; exact le_trans hb (by positivity)
    · have hle2 : (torusTimeDist L x.1.1.val y.1.1.val : ℝ) ≤ 2 := by
        exact_mod_cast (Nat.le_of_not_lt hd : torusTimeDist L x.1.1.val y.1.1.val ≤ 2)
      calc |wilsonCovD4 L hEven 0 _ _|
          ≤ (27 / 16 : ℝ) * (0 : ℝ) ^ (torusTimeDist L x.1.1.val y.1.1.val - 2) := hb
        _ ≤ (27 / 16 : ℝ) * 1 := mul_le_mul_of_nonneg_left (by cases torusTimeDist L x.1.1.val y.1.1.val - 2 <;> simp) (by norm_num)
        _ ≤ (27 / 16 : ℝ) * Real.exp (2 - (torusTimeDist L x.1.1.val y.1.1.val : ℝ)) :=
            mul_le_mul_of_nonneg_left (Real.one_le_exp (by linarith)) (by norm_num)
        _ = (27 / 16 : ℝ) * Real.exp 2 * Real.exp (-1 * (torusTimeDist L x.1.1.val y.1.1.val : ℝ)) := by
            rw [mul_assoc, ← Real.exp_add]; congr 2; ring
  · have hα_pos : 0 < α := by have : 0 < β := lt_of_le_of_ne hβ0 (Ne.symm hβz); positivity
    refine ⟨-Real.log α, neg_pos.mpr (Real.log_neg hα_pos hα_lt1), (27 / 16 : ℝ) / α ^ 2, by positivity, ?_⟩
    intro L _ hEven hL4 x y t₁ t₂
    have hb := htri_bd L hEven hL4 x y t₁ t₂
    set dt := torusTimeDist L x.1.1.val y.1.1.val
    rw [show Real.exp (-(-Real.log α) * (dt : ℝ)) = α ^ dt by
      rw [neg_neg, Real.exp_mul, Real.exp_log hα_pos, Real.rpow_natCast]]
    by_cases hge2 : 2 ≤ dt
    · rw [show α ^ dt = α ^ 2 * α ^ (dt - 2) by rw [← pow_add, Nat.add_sub_cancel' hge2],
          show ((27 / 16 : ℝ) / α ^ 2) * (α ^ 2 * α ^ (dt - 2)) = (27 / 16 : ℝ) * α ^ (dt - 2) by
            rw [← mul_assoc, div_mul_cancel₀ _ (ne_of_gt (pow_pos hα_pos 2))]]
      exact hb
    · rw [Nat.sub_eq_zero_of_le (le_of_not_ge hge2), pow_zero, mul_one] at hb
      have hpow_le : α ^ 2 ≤ α ^ dt := pow_le_pow_of_le_one (le_of_lt hα_pos) (le_of_lt hα_lt1) (le_of_lt (lt_of_not_ge hge2))
      have h1 : (1 : ℝ) ≤ α ^ dt / α ^ 2 := (one_le_div (pow_pos hα_pos 2)).mpr hpow_le
      calc |wilsonCovD4 L hEven β _ _| ≤ 27 / 16 := hb
        _ ≤ (27 / 16 : ℝ) * (α ^ dt / α ^ 2) := by linarith
        _ = (27 / 16 : ℝ) / α ^ 2 * α ^ dt := by ring

/-- 6. **Milestone `F168` Capstone (Strictly Preserving `WitnessBoundSUN3Tier2HorizonLock true false false`):**
       Jointly bundles exact `SU(3)` Schur orthogonality (`1 / 6` second moment), elementary
       `48 / 49 < 1` threshold verification on `[0, 1/7)`, and the unconditional `Check 3A`
       uniform-in-`L` exponential clustering theorem on `wilsonHaarD4 L (SUNGroup 3)` (`+71.43%`
       over `F167`'s `1 / 12`, `+128.57%` over `F164`'s `1 / 16`). -/
theorem milestone_f168_su3_pinsker_schur_dobrushin_capstone_4d
    (β : ℝ) (hβ0 : 0 ≤ β) (hβ : β < (1 / 7 : ℝ))
    (hlock : UniformLCrossoverAnalyticTransferGapBochner.WitnessBoundSUN3Tier2HorizonLock true false false) :
    UniformLCrossoverAnalyticTransferGapBochner.WitnessBoundSUN3Tier2HorizonLock true false false ∧
    (∀ W₁ W₂ : SUNGroup 3,
      ∫ u : SUNGroup 3, (sunChar 3 (u * W₁) - sunChar 3 (u * W₂)) ^ 2 ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))) ≤ 1 / 6) ∧
    (16 / Real.sqrt 24) * Real.exp ((19 / 4 : ℝ) * β) * β < 1 ∧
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
    fun W₁ W₂ => (su3_haar_mean_char_zero_and_second_moment_le_one_sixth.2.2.2 W₁ W₂).2,
    pinsker_rate_lt_one_on_one_seventh β hβ0 hβ,
    d4_su3_pinsker_dobrushin_check3a_one_seventh_4d β hβ0 hβ
  ⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF168SU3PinskerSchurDobrushinOneSeventhBridge

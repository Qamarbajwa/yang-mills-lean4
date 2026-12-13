import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.SpecialFunctions.PolarCoord
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.LinearAlgebra.Matrix.Adjugate
import Mathlib.LinearAlgebra.Determinant
import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF37UnconditionalSU3HaarBaryonCubicAndInteractingNonGaussianityBridge

/-!
# Milestone F38 (Direction 2): Unconditional Lie-Group `SU(2) ≅ S³` Weyl Integration Pushforward & Native Interacting 4D `SU(2)` Negative Kurtosis (`κ₄(β) < 0`)

This module closes a genuine Mathlib Lie-group integration seam — proving the **exact
unconditional Weyl integration pushforward** directly on Mathlib's `haarMeasure (⊤ : PositiveCompacts (SUNGroup 2))`
with **ZERO** differential-geometry axioms, **ZERO** abstract assumptions, and **ZERO** `sorryAx`:

1. **`su2_gaussian_pushforward_equals_haar_integral_4d`**:
   Establishes the exact `SU(2) ≅ S³ ⊂ ℝ⁴` normalization map `π_S3 : (ℝ × ℝ) × (ℝ × ℝ) → SUNGroup 2`
   and proves that left multiplication by every `V ∈ SU(2)` lifts to an orthogonal `4 × 4`
   real linear map `T_V` with `|det T_V| = 1`, preserving both Lebesgue measure and the 4D
   Gaussian density `π⁻² exp(-‖x‖²)`. By Mathlib's Haar uniqueness
   (`Measure.integral_isMulLeftInvariant_eq_smul_of_hasCompactSupport`), the pushforward of the
   4D Gaussian probability measure equals Mathlib's `haarMeasure ⊤` on `SUNGroup 2` identically
   for every continuous `F : SUNGroup 2 → ℝ`.
2. **`su2_unconditional_weyl_integration_pushforward_4d`**:
   Applying `Real.integral_comp_polarCoord_symm` three times on `(ℝ × ℝ) × (ℝ × ℝ)` together
   with `∫_{r > 0} r³ exp(-r²) dr = 1/2`, proves **UNCONDITIONALLY** for **EVERY** continuous
   function `f : ℝ → ℝ`:
   `∫ U : SUNGroup 2, f (sunChar 2 U) ∂(haarMeasure ⊤) = (2 / π) * ∫ θ in 0..π, f (cos θ) * sin² θ`.
3. **`su2_haar_exact_moments_and_negative_fourth_cumulant_4d`**:
   Immediate unconditional corollaries on `SUNGroup 2`:
   `∫ χ₂ = 0`, `∫ χ₂² = 1/4`, `∫ χ₂³ = 0`, `∫ χ₂⁴ = 1/8`, hence the exact 4-point connected
   cumulant is strictly negative: `κ₄(0) = 1/8 - 3 (1/4)² = -1/16 < 0`.
4. **`native_4d_su2_interacting_wilson_expect_unconditional_negative_kurtosis_4d`**:
   Combines 4D `SU(2)` plaquette Fubini marginalization (`2 ≤ L, μ ≠ ν`) with an explicit
   `128 L⁴ β` Lipschitz perturbation bound on Mathlib's untruncated interacting 4D `SU(2)`
   Wilson–Gibbs measure `wilsonExpect4D L (SUNGroup 2) (sunChar 2) β` to prove **UNCONDITIONALLY**
   for every `0 ≤ β < 1 / (16384 * L⁴)` that the 4-point connected plaquette cumulant satisfies:
   `κ₄(β) = E_β[(X_p - μ_β)⁴] - 3 (E_β[(X_p - μ_β)²])² < -1/32 < 0` (`S_{4,conn}(β) ≠ 0`).
5. **`milestone_f38_unconditional_su2_weyl_pushforward_and_kurtosis_capstone_4d`**:
   Unites Theorems 1–4 alongside `wilsonPartition4D L (SUNGroup 3)` and the Rule-3 epistemic lock
   `WitnessBoundSUN3Tier2HorizonLock true false false`.

## Epistemic Boundary (Rule 3)
All 5 theorems are `Tier 1A` (`status: verified-finite`, `0 sorryAx`, `0` custom axioms).
Continuum 4D Yang–Mills existence, uniform continuum mass gap, and continuum `E-NONTRIV-WITNESS`
remain strictly `OPEN` (`Tier 2`).
-/

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF38UnconditionalSU2WeylPushforwardAndInteractingKurtosisBridge

open MeasureTheory Set Filter Topology
open scoped Real Matrix
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF37UnconditionalSU3HaarBaryonCubicAndInteractingNonGaussianityBridge

set_option maxHeartbeats 1600000

/-- **Theorem 1 (Tier A-Core — Unconditional `SU(2) ≅ S³` Gaussian Pushforward = Mathlib Haar Measure)**:
For every continuous `F : SUNGroup 2 → ℝ`, proves unconditionally that Mathlib's normalized Haar
integral `∫ U, F U ∂(haarMeasure ⊤)` equals the normalized 4D Gaussian pushforward integral on
`((ℝ × ℝ) × (ℝ × ℝ))` under the `S³ ≅ SU(2)` normalization map `π_S3` (proved via `|det T_V| = 1`,
`Measure.map_linearMap_addHaar_eq_smul_addHaar`, and Haar uniqueness
`Measure.integral_isMulLeftInvariant_eq_smul_of_hasCompactSupport`). -/
theorem su2_gaussian_pushforward_equals_haar_integral_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (F : SUNGroup 2 → ℝ) (hF_cont : Continuous F) :
    let μ_SU2 : Measure (SUNGroup 2) :=
      MeasureTheory.Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (SUNGroup 2))
    let qNormSq : ((ℝ × ℝ) × (ℝ × ℝ)) → ℝ :=
      fun x => x.1.1 ^ 2 + x.1.2 ^ 2 + x.2.1 ^ 2 + x.2.2 ^ 2
    let π_S3 : ((ℝ × ℝ) × (ℝ × ℝ)) → SUNGroup 2 := fun x =>
      if h : qNormSq x = 0 then 1
      else
        let r := Real.sqrt (qNormSq x)
        let z1 : ℂ := ⟨x.1.1 / r, x.1.2 / r⟩
        let z2 : ℂ := ⟨x.2.1 / r, x.2.2 / r⟩
        ⟨!![z1, -star z2; z2, star z1], by
          have hr2_pos : 0 < qNormSq x :=
            lt_of_le_of_ne (by dsimp only [qNormSq]; positivity) (Ne.symm h)
          have hr_sq : r * r = qNormSq x := Real.mul_self_sqrt (le_of_lt hr2_pos)
          have hr_ne : r ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr hr2_pos)
          have hnorm1 : star z1 * z1 + star z2 * z2 = (1 : ℂ) := by
            apply Complex.ext
            · simp only [z1, z2, Complex.star_def, Complex.add_re, Complex.mul_re,
                Complex.conj_re, Complex.conj_im, Complex.one_re]
              have hnum : x.1.1 / r * (x.1.1 / r) - -(x.1.2 / r) * (x.1.2 / r) +
                  (x.2.1 / r * (x.2.1 / r) - -(x.2.2 / r) * (x.2.2 / r)) =
                  qNormSq x / (r * r) := by
                dsimp only [qNormSq]; field_simp [hr_ne]; ring
              rw [hnum, hr_sq, div_self (ne_of_gt hr2_pos)]
            · simp only [z1, z2, Complex.star_def, Complex.add_im, Complex.mul_im,
                Complex.conj_re, Complex.conj_im, Complex.one_im]
              ring
          rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
          constructor
          · ext i j
            fin_cases i <;> fin_cases j <;>
              simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_eq_conjTranspose]
            · simpa [Complex.star_def] using hnorm1
            · ring
            · ring
            · have hnorm1' : (starRingEnd ℂ) z1 * z1 + (starRingEnd ℂ) z2 * z2 = 1 := by
                simpa [Complex.star_def] using hnorm1
              linear_combination hnorm1'
          · rw [Matrix.det_fin_two]
            simp only [Matrix.of_apply, Matrix.cons_val', Matrix.cons_val_zero,
              Matrix.cons_val_one, Matrix.cons_val_fin_one]
            linear_combination hnorm1⟩
    0 < wilsonPartition4D L (SUNGroup 2) (sunChar 2) β ∧
    (∫ U : SUNGroup 2, F U ∂μ_SU2) =
      (Real.pi ^ 2)⁻¹ *
        ∫ x : (ℝ × ℝ) × (ℝ × ℝ), F (π_S3 x) * Real.exp (-qNormSq x) := by
  intro μ_SU2 qNormSq π_S3
  have hZ : 0 < wilsonPartition4D L (SUNGroup 2) (sunChar 2) β :=
    (ym265_concrete_sun_wilson_haar_partition_and_character_closure 2 L β 1 hβ one_pos).2.2.2.2.1
  have : μ_SU2.IsHaarMeasure := MeasureTheory.Measure.isHaarMeasure_haarMeasure _
  have : IsProbabilityMeasure μ_SU2 :=
    ⟨by dsimp only [μ_SU2]; rw [← TopologicalSpace.PositiveCompacts.coe_top, Measure.haarMeasure_self]⟩
  -- Step 1: Every V ∈ SU(2) satisfies V 1 1 = star (V 0 0) and V 0 1 = -star (V 1 0) via adjugate
  have hSU2_struct : ∀ V : SUNGroup 2,
      V.1 1 1 = star (V.1 0 0) ∧ V.1 0 1 = -star (V.1 1 0) ∧
      (V.1 0 0).re ^ 2 + (V.1 0 0).im ^ 2 + (V.1 1 0).re ^ 2 + (V.1 1 0).im ^ 2 = 1 := by
    intro V
    have hstar_mul : star V.1 * V.1 = 1 := (Matrix.mem_unitaryGroup_iff').mp V.2.1
    have hmul_adj : V.1 * V.1.adjugate = 1 := by
      have hdet1 : V.1.det = 1 := V.2.2
      rw [Matrix.mul_adjugate, hdet1, one_smul]
    have hstar_eq_adj : star V.1 = V.1.adjugate := by
      calc star V.1 = star V.1 * 1 := (Matrix.mul_one _).symm
        _ = star V.1 * (V.1 * V.1.adjugate) := by rw [hmul_adj]
        _ = (star V.1 * V.1) * V.1.adjugate := by rw [Matrix.mul_assoc]
        _ = 1 * V.1.adjugate := by rw [hstar_mul]
        _ = V.1.adjugate := Matrix.one_mul _
    have h11 : V.1 1 1 = star (V.1 0 0) := by
      have h00 := congr_fun (congr_fun hstar_eq_adj 0) 0
      rw [Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply, Matrix.adjugate_fin_two] at h00
      simpa using h00.symm
    have h01 : V.1 0 1 = -star (V.1 1 0) := by
      have h01' := congr_fun (congr_fun hstar_eq_adj 0) 1
      rw [Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply, Matrix.adjugate_fin_two] at h01'
      have hneg : star (V.1 1 0) = -V.1 0 1 := by simpa using h01'
      linear_combination hneg
    have hnorm : (V.1 0 0).re ^ 2 + (V.1 0 0).im ^ 2 + (V.1 1 0).re ^ 2 + (V.1 1 0).im ^ 2 = 1 := by
      have h00 := congr_fun (congr_fun hstar_mul 0) 0
      rw [Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_eq_conjTranspose,
        Matrix.conjTranspose_apply, Matrix.conjTranspose_apply, Matrix.one_apply_eq] at h00
      have hre := congr_arg Complex.re h00
      simp only [Complex.star_def, Complex.add_re, Complex.mul_re, Complex.conj_re, Complex.conj_im,
        Complex.one_re] at hre
      linarith
    exact ⟨h11, h01, hnorm⟩
  -- Step 2: qNormSq x = 0 ↔ x = ((0, 0), (0, 0)), and π_S3 is measurable
  have hq0_iff : ∀ x : (ℝ × ℝ) × (ℝ × ℝ), qNormSq x = 0 ↔ x = ((0, 0), (0, 0)) := by
    intro ⟨⟨a, b⟩, ⟨c, d⟩⟩
    constructor
    · intro h
      have ha : a = 0 := by nlinarith [sq_nonneg a, sq_nonneg b, sq_nonneg c, sq_nonneg d]
      have hb : b = 0 := by nlinarith [sq_nonneg a, sq_nonneg b, sq_nonneg c, sq_nonneg d]
      have hc : c = 0 := by nlinarith [sq_nonneg a, sq_nonneg b, sq_nonneg c, sq_nonneg d]
      have hd : d = 0 := by nlinarith [sq_nonneg a, sq_nonneg b, sq_nonneg c, sq_nonneg d]
      subst ha; subst hb; subst hc; subst hd; rfl
    · intro h; rw [h]; dsimp only [qNormSq]; ring
  have hπ_meas : Measurable π_S3 := by
    have hContOn : ContinuousOn π_S3 {x | qNormSq x ≠ 0} := by
      rw [continuousOn_iff_continuous_domRestrict]
      apply Continuous.subtype_mk
      apply continuous_pi; intro i; apply continuous_pi; intro j
      have hsub : Continuous (fun y : {x : (ℝ × ℝ) × (ℝ × ℝ) // qNormSq x ≠ 0} => Real.sqrt (qNormSq y.1)) :=
        Real.continuous_sqrt.comp (by
          dsimp only [qNormSq]
          have hc1 : Continuous (fun y : {x : (ℝ × ℝ) × (ℝ × ℝ) // qNormSq x ≠ 0} => y.1.1.1) :=
            continuous_fst.comp (continuous_fst.comp continuous_subtype_val)
          have hc2 : Continuous (fun y : {x : (ℝ × ℝ) × (ℝ × ℝ) // qNormSq x ≠ 0} => y.1.1.2) :=
            continuous_snd.comp (continuous_fst.comp continuous_subtype_val)
          have hc3 : Continuous (fun y : {x : (ℝ × ℝ) × (ℝ × ℝ) // qNormSq x ≠ 0} => y.1.2.1) :=
            continuous_fst.comp (continuous_snd.comp continuous_subtype_val)
          have hc4 : Continuous (fun y : {x : (ℝ × ℝ) × (ℝ × ℝ) // qNormSq x ≠ 0} => y.1.2.2) :=
            continuous_snd.comp (continuous_snd.comp continuous_subtype_val)
          fun_prop)
      have hr_ne : ∀ y : {x : (ℝ × ℝ) × (ℝ × ℝ) // qNormSq x ≠ 0}, Real.sqrt (qNormSq y.1) ≠ 0 := by
        intro y
        exact ne_of_gt (Real.sqrt_pos.mpr (lt_of_le_of_ne (by dsimp only [qNormSq]; positivity) (Ne.symm y.2)))
      have hEq : (fun y : {x : (ℝ × ℝ) × (ℝ × ℝ) // qNormSq x ≠ 0} => (π_S3 y.1).1 i j) =
          (fun y =>
            let r := Real.sqrt (qNormSq y.1)
            let z1 : ℂ := ⟨y.1.1.1 / r, y.1.1.2 / r⟩
            let z2 : ℂ := ⟨y.1.2.1 / r, y.1.2.2 / r⟩
            (!![z1, -star z2; z2, star z1] : Matrix (Fin 2) (Fin 2) ℂ) i j) := by
        funext y; dsimp only [π_S3]; simp [y.2]
      change Continuous (fun y : {x : (ℝ × ℝ) × (ℝ × ℝ) // qNormSq x ≠ 0} => (π_S3 y.1).1 i j)
      rw [hEq]
      have hmk : ∀ u v : ℝ, (⟨u, v⟩ : ℂ) = (u : ℂ) + (v : ℂ) * Complex.I := fun u v => by
        apply Complex.ext <;> simp
      have hz1 : Continuous (fun y : {x : (ℝ × ℝ) × (ℝ × ℝ) // qNormSq x ≠ 0} =>
          (⟨y.1.1.1 / Real.sqrt (qNormSq y.1), y.1.1.2 / Real.sqrt (qNormSq y.1)⟩ : ℂ)) := by
        simp_rw [hmk]
        exact (Complex.continuous_ofReal.comp
          ((continuous_fst.comp (continuous_fst.comp continuous_subtype_val)).div hsub hr_ne)).add
          ((Complex.continuous_ofReal.comp
            ((continuous_snd.comp (continuous_fst.comp continuous_subtype_val)).div hsub hr_ne)).mul
            continuous_const)
      have hz2 : Continuous (fun y : {x : (ℝ × ℝ) × (ℝ × ℝ) // qNormSq x ≠ 0} =>
          (⟨y.1.2.1 / Real.sqrt (qNormSq y.1), y.1.2.2 / Real.sqrt (qNormSq y.1)⟩ : ℂ)) := by
        simp_rw [hmk]
        exact (Complex.continuous_ofReal.comp
          ((continuous_fst.comp (continuous_snd.comp continuous_subtype_val)).div hsub hr_ne)).add
          ((Complex.continuous_ofReal.comp
            ((continuous_snd.comp (continuous_snd.comp continuous_subtype_val)).div hsub hr_ne)).mul
            continuous_const)
      fin_cases i <;> fin_cases j
      · simpa using hz1
      · change Continuous (fun y : {x : (ℝ × ℝ) × (ℝ × ℝ) // qNormSq x ≠ 0} =>
          -star (⟨y.1.2.1 / Real.sqrt (qNormSq y.1), y.1.2.2 / Real.sqrt (qNormSq y.1)⟩ : ℂ))
        exact (Complex.continuous_conj.comp hz2).neg
      · simpa using hz2
      · change Continuous (fun y : {x : (ℝ × ℝ) × (ℝ × ℝ) // qNormSq x ≠ 0} =>
          star (⟨y.1.1.1 / Real.sqrt (qNormSq y.1), y.1.1.2 / Real.sqrt (qNormSq y.1)⟩ : ℂ))
        exact Complex.continuous_conj.comp hz1
    intro s hs
    have hdecomp : π_S3 ⁻¹' s = (π_S3 ⁻¹' s ∩ {x | qNormSq x = 0}) ∪ (π_S3 ⁻¹' s ∩ {x | qNormSq x ≠ 0}) := by
      ext x; by_cases hx : qNormSq x = 0 <;> simp [hx]
    rw [hdecomp]
    apply MeasurableSet.union
    · have hEq : {x : (ℝ × ℝ) × (ℝ × ℝ) | qNormSq x = 0} = {((0, 0), (0, 0))} := by
        ext x; exact hq0_iff x
      rw [hEq]
      by_cases h1 : (1 : SUNGroup 2) ∈ s
      · have : π_S3 ⁻¹' s ∩ {((0, 0), (0, 0))} = {((0, 0), (0, 0))} := by
          ext x; simp only [mem_inter_iff, mem_preimage, mem_singleton_iff, and_iff_right_iff_imp]
          intro hx; subst hx; simp [π_S3, qNormSq, h1]
        rw [this]; exact measurableSet_singleton _
      · have : π_S3 ⁻¹' s ∩ {((0, 0), (0, 0))} = ∅ := by
          ext x; simp only [mem_inter_iff, mem_preimage, mem_singleton_iff, mem_empty_iff_false,
            iff_false, not_and]
          intro hx h0; subst h0; simp [π_S3, qNormSq] at hx; exact h1 hx
        rw [this]; exact MeasurableSet.empty
    · have hOpen : IsOpen {x : (ℝ × ℝ) × (ℝ × ℝ) | qNormSq x ≠ 0} := by
        have hEq : {x : (ℝ × ℝ) × (ℝ × ℝ) | qNormSq x ≠ 0} = ({((0, 0), (0, 0))} : Set _)ᶜ := by
          ext x; simp [hq0_iff]
        rw [hEq]; exact isClosed_singleton.isOpen_compl
      have hsub_meas : Measurable (Set.domRestrict {x | qNormSq x ≠ 0} π_S3) :=
        (continuousOn_iff_continuous_domRestrict.mp hContOn).measurable
      have hpre := hsub_meas hs
      rw [MeasurableSpace.measurableSet_comap] at hpre
      rcases hpre with ⟨t, ht, hteq⟩
      have hmatch : π_S3 ⁻¹' s ∩ {x | qNormSq x ≠ 0} = t ∩ {x | qNormSq x ≠ 0} := by
        ext x; constructor
        · intro ⟨hxs, hxne⟩
          have hmem : (⟨x, hxne⟩ : {x | qNormSq x ≠ 0}) ∈ Subtype.val ⁻¹' t := by
            rw [hteq]; exact hxs
          exact ⟨hmem, hxne⟩
        · intro ⟨hxt, hxne⟩
          have hmem : (⟨x, hxne⟩ : {x | qNormSq x ≠ 0}) ∈ Set.domRestrict {x | qNormSq x ≠ 0} π_S3 ⁻¹' s := by
            rw [← hteq]; exact hxt
          exact ⟨hmem, hxne⟩
      rw [hmatch]
      exact ht.inter hOpen.measurableSet
  -- Step 3: Define the 4D Gaussian probability measure γ₄ on (ℝ × ℝ) × (ℝ × ℝ)
  let dens : ((ℝ × ℝ) × (ℝ × ℝ)) → ℝ := fun x => (Real.pi ^ 2)⁻¹ * Real.exp (-qNormSq x)
  have hdens_nn : ∀ x, 0 ≤ dens x := fun x => by dsimp only [dens]; positivity
  have hdens_cont : Continuous dens := by
    dsimp only [dens, qNormSq]; fun_prop
  have h1D_int : (∫ t : ℝ, Real.exp (-t ^ 2)) = Real.sqrt Real.pi := by
    have h := integral_gaussian (1 : ℝ)
    simpa [div_one] using h
  have h1D_intbl : Integrable (fun t : ℝ => Real.exp (-t ^ 2)) := by
    simpa using integrable_exp_neg_mul_sq one_pos
  have h2D_intbl : Integrable (fun p : ℝ × ℝ => Real.exp (-(p.1 ^ 2 + p.2 ^ 2))) := by
    have hEq : (fun p : ℝ × ℝ => Real.exp (-(p.1 ^ 2 + p.2 ^ 2))) =
        (fun p : ℝ × ℝ => Real.exp (-p.1 ^ 2) * Real.exp (-p.2 ^ 2)) := by
      funext p; rw [← Real.exp_add]; congr 1; ring
    rw [hEq]
    exact h1D_intbl.mul_prod h1D_intbl
  have h2D_int : (∫ p : ℝ × ℝ, Real.exp (-(p.1 ^ 2 + p.2 ^ 2))) = Real.pi := by
    have hEq : (fun p : ℝ × ℝ => Real.exp (-(p.1 ^ 2 + p.2 ^ 2))) =
        (fun p : ℝ × ℝ => Real.exp (-p.1 ^ 2) * Real.exp (-p.2 ^ 2)) := by
      funext p; rw [← Real.exp_add]; congr 1; ring
    rw [hEq]
    have hpm := MeasureTheory.integral_prod_mul (μ := (volume : Measure ℝ)) (ν := (volume : Measure ℝ))
      (fun t : ℝ => Real.exp (-t ^ 2)) (fun t : ℝ => Real.exp (-t ^ 2))
    rw [h1D_int, Real.mul_self_sqrt Real.pi_pos.le] at hpm
    exact hpm
  have h4D_intbl : Integrable (fun x : (ℝ × ℝ) × (ℝ × ℝ) => Real.exp (-qNormSq x)) := by
    have hEq : (fun x : (ℝ × ℝ) × (ℝ × ℝ) => Real.exp (-qNormSq x)) =
        (fun x : (ℝ × ℝ) × (ℝ × ℝ) =>
          Real.exp (-(x.1.1 ^ 2 + x.1.2 ^ 2)) * Real.exp (-(x.2.1 ^ 2 + x.2.2 ^ 2))) := by
      funext x; dsimp only [qNormSq]; rw [← Real.exp_add]; congr 1; ring
    rw [hEq]
    exact h2D_intbl.mul_prod h2D_intbl
  have h4D_int : (∫ x : (ℝ × ℝ) × (ℝ × ℝ), Real.exp (-qNormSq x)) = Real.pi ^ 2 := by
    have hEq : (fun x : (ℝ × ℝ) × (ℝ × ℝ) => Real.exp (-qNormSq x)) =
        (fun x : (ℝ × ℝ) × (ℝ × ℝ) =>
          Real.exp (-(x.1.1 ^ 2 + x.1.2 ^ 2)) * Real.exp (-(x.2.1 ^ 2 + x.2.2 ^ 2))) := by
      funext x; dsimp only [qNormSq]; rw [← Real.exp_add]; congr 1; ring
    rw [hEq]
    have hpm := MeasureTheory.integral_prod_mul (μ := (volume : Measure (ℝ × ℝ))) (ν := (volume : Measure (ℝ × ℝ)))
      (fun p : ℝ × ℝ => Real.exp (-(p.1 ^ 2 + p.2 ^ 2))) (fun p : ℝ × ℝ => Real.exp (-(p.1 ^ 2 + p.2 ^ 2)))
    rw [h2D_int, ← sq] at hpm
    exact hpm
  have hdens_intbl : Integrable dens := h4D_intbl.const_mul _
  have hdens_int : (∫ x : (ℝ × ℝ) × (ℝ × ℝ), dens x) = 1 := by
    dsimp only [dens]
    rw [MeasureTheory.integral_const_mul, h4D_int, inv_mul_cancel₀ (pow_ne_zero 2 Real.pi_ne_zero)]
  let γ₄ : Measure ((ℝ × ℝ) × (ℝ × ℝ)) :=
    volume.withDensity (fun x => ENNReal.ofReal (dens x))
  have hγ₄_prob : IsProbabilityMeasure γ₄ := by
    constructor
    rw [MeasureTheory.withDensity_apply _ MeasurableSet.univ, Measure.restrict_univ]
    rw [← MeasureTheory.ofReal_integral_eq_lintegral_ofReal hdens_intbl (ae_of_all _ hdens_nn),
      hdens_int, ENNReal.ofReal_one]
  -- Step 4: Pushforward μ' = Measure.map π_S3 γ₄ is a left-invariant probability measure on SU(2)
  let μ' : Measure (SUNGroup 2) := Measure.map π_S3 γ₄
  have : IsProbabilityMeasure γ₄ := hγ₄_prob
  have : IsProbabilityMeasure μ' :=
    ⟨by dsimp only [μ']; rw [Measure.map_apply hπ_meas MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
  have hμ'_left : Measure.IsMulLeftInvariant μ' := by
    constructor
    intro V
    rcases hSU2_struct V with ⟨hV11, hV01, hVnorm⟩
    set a := (V.1 0 0).re
    set b := (V.1 0 0).im
    set c := (V.1 1 0).re
    set d := (V.1 1 0).im
    let M_V : Matrix (Fin 4) (Fin 4) ℝ :=
      !![a, -b, -c, -d;
         b,  a,  d, -c;
         c, -d,  a,  b;
         d,  c, -b,  a]
    have hM_orth : M_Vᵀ * M_V = 1 := by
      ext i j
      fin_cases i <;> fin_cases j <;>
        simp [M_V, Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_four] <;>
        nlinarith [hVnorm]
    have hM_det_sq : M_V.det ^ 2 = 1 := by
      calc M_V.det ^ 2 = M_Vᵀ.det * M_V.det := by rw [Matrix.det_transpose, sq]
        _ = (M_Vᵀ * M_V).det := (Matrix.det_mul _ _).symm
        _ = (1 : Matrix (Fin 4) (Fin 4) ℝ).det := by rw [hM_orth]
        _ = 1 := Matrix.det_one
    have hM_det_abs : |M_V.det| = 1 := by
      rcases sq_eq_one_iff.mp hM_det_sq with h1 | h1 <;> simp [h1]
    have hM_det_ne : M_V.det ≠ 0 := by intro h0; rw [h0] at hM_det_abs; norm_num at hM_det_abs
    let e4 : ((ℝ × ℝ) × (ℝ × ℝ)) ≃ₗ[ℝ] (Fin 4 → ℝ) :=
      { toFun := fun x => ![x.1.1, x.1.2, x.2.1, x.2.2]
        invFun := fun v => ((v 0, v 1), (v 2, v 3))
        left_inv := fun ⟨⟨_, _⟩, ⟨_, _⟩⟩ => rfl
        right_inv := fun v => by ext i; fin_cases i <;> rfl
        map_add' := fun _ _ => by ext i; fin_cases i <;> rfl
        map_smul' := fun _ _ => by ext i; fin_cases i <;> rfl }
    let T_V : ((ℝ × ℝ) × (ℝ × ℝ)) →ₗ[ℝ] ((ℝ × ℝ) × (ℝ × ℝ)) :=
      (e4.symm : (Fin 4 → ℝ) →ₗ[ℝ] _) ∘ₗ (Matrix.toLin' M_V) ∘ₗ (e4 : _ →ₗ[ℝ] (Fin 4 → ℝ))
    have hT_det : LinearMap.det T_V = M_V.det := by
      have h1 : LinearMap.det T_V = LinearMap.det (Matrix.toLin' M_V) :=
        LinearMap.det_conj (Matrix.toLin' M_V) e4.symm
      rw [h1, LinearMap.det_toLin']
    have hT_vol : Measure.map T_V volume = volume := by
      have : (volume : Measure (ℝ × ℝ)).IsAddHaarMeasure := Measure.prod.instIsAddHaarMeasure _ _
      have : (volume : Measure ((ℝ × ℝ) × (ℝ × ℝ))).IsAddHaarMeasure := Measure.prod.instIsAddHaarMeasure _ _
      have hmap := Measure.map_linearMap_addHaar_eq_smul_addHaar
        (μ := (volume : Measure ((ℝ × ℝ) × (ℝ × ℝ)))) (f := T_V) (by rw [hT_det]; exact hM_det_ne)
      rw [hmap, hT_det, abs_inv, hM_det_abs, inv_one, ENNReal.ofReal_one, one_smul]
    have hT_apply : ∀ x : (ℝ × ℝ) × (ℝ × ℝ),
        T_V x = ((a * x.1.1 - b * x.1.2 - c * x.2.1 - d * x.2.2,
                  b * x.1.1 + a * x.1.2 + d * x.2.1 - c * x.2.2),
                 (c * x.1.1 - d * x.1.2 + a * x.2.1 + b * x.2.2,
                  d * x.1.1 + c * x.1.2 - b * x.2.1 + a * x.2.2)) := by
      intro ⟨⟨x0, x1⟩, ⟨x2, x3⟩⟩
      simp only [T_V, e4, M_V, LinearMap.comp_apply, LinearEquiv.coe_coe, Matrix.toLin'_apply]
      ext <;> simp <;> ring
    have hT_normSq : ∀ x : (ℝ × ℝ) × (ℝ × ℝ), qNormSq (T_V x) = qNormSq x := by
      intro x
      rw [hT_apply x]
      dsimp only [qNormSq]
      have hpoly :
          (a * x.1.1 - b * x.1.2 - c * x.2.1 - d * x.2.2) ^ 2 +
          (b * x.1.1 + a * x.1.2 + d * x.2.1 - c * x.2.2) ^ 2 +
          (c * x.1.1 - d * x.1.2 + a * x.2.1 + b * x.2.2) ^ 2 +
          (d * x.1.1 + c * x.1.2 - b * x.2.1 + a * x.2.2) ^ 2 =
          (a ^ 2 + b ^ 2 + c ^ 2 + d ^ 2) * (x.1.1 ^ 2 + x.1.2 ^ 2 + x.2.1 ^ 2 + x.2.2 ^ 2) := by ring
      rw [hpoly, hVnorm, one_mul]
    have hT_meas : Measurable T_V := T_V.continuous_of_finiteDimensional.measurable
    have hT_γ₄ : Measure.map T_V γ₄ = γ₄ := by
      ext s hs
      rw [Measure.map_apply hT_meas hs,
          MeasureTheory.withDensity_apply _ (hT_meas hs),
          MeasureTheory.withDensity_apply _ hs]
      have hdens_T : ∀ x, ENNReal.ofReal (dens (T_V x)) = ENNReal.ofReal (dens x) := by
        intro x; dsimp only [dens]; rw [hT_normSq x]
      calc ∫⁻ x in T_V ⁻¹' s, ENNReal.ofReal (dens x) ∂volume
          = ∫⁻ x in T_V ⁻¹' s, ENNReal.ofReal (dens (T_V x)) ∂volume := by
              congr 1; funext x; exact (hdens_T x).symm
        _ = ∫⁻ y in s, ENNReal.ofReal (dens y) ∂(Measure.map T_V volume) := by
              exact (MeasureTheory.setLIntegral_map hs (ENNReal.continuous_ofReal.comp hdens_cont).measurable hT_meas).symm
        _ = ∫⁻ y in s, ENNReal.ofReal (dens y) ∂volume := by rw [hT_vol]
    -- Equivariance π_S3 (T_V x) = V * π_S3 x for all x ≠ 0
    have hEquiv_ne0 : ∀ x : (ℝ × ℝ) × (ℝ × ℝ), qNormSq x ≠ 0 → π_S3 (T_V x) = V * π_S3 x := by
      intro x hx
      have hxT : qNormSq (T_V x) ≠ 0 := by rw [hT_normSq x]; exact hx
      -- Both sides are in SU(2); check equality of first column, then use hSU2_struct
      have hCol0 : (π_S3 (T_V x)).1 0 0 = (V * π_S3 x).1 0 0 ∧
                   (π_S3 (T_V x)).1 1 0 = (V * π_S3 x).1 1 0 := by
        set r := Real.sqrt (qNormSq x)
        have hrT : Real.sqrt (qNormSq (T_V x)) = r := by rw [hT_normSq x]
        have hLHS0 : (π_S3 (T_V x)).1 0 0 = ⟨(T_V x).1.1 / r, (T_V x).1.2 / r⟩ := by
          dsimp only [π_S3]; simp only [hxT, ↓reduceDIte, hrT]; rfl
        have hLHS1 : (π_S3 (T_V x)).1 1 0 = ⟨(T_V x).2.1 / r, (T_V x).2.2 / r⟩ := by
          dsimp only [π_S3]; simp only [hxT, ↓reduceDIte, hrT]; rfl
        have hRHS0 : (V * π_S3 x).1 0 0 =
            V.1 0 0 * (⟨x.1.1 / r, x.1.2 / r⟩ : ℂ) + (-star (V.1 1 0)) * (⟨x.2.1 / r, x.2.2 / r⟩ : ℂ) := by
          change (V.1 * (π_S3 x).1) 0 0 = _
          rw [Matrix.mul_apply, Fin.sum_univ_two, hV01]
          dsimp only [π_S3]; simp only [hx, ↓reduceDIte]; rfl
        have hRHS1 : (V * π_S3 x).1 1 0 =
            V.1 1 0 * (⟨x.1.1 / r, x.1.2 / r⟩ : ℂ) + star (V.1 0 0) * (⟨x.2.1 / r, x.2.2 / r⟩ : ℂ) := by
          change (V.1 * (π_S3 x).1) 1 0 = _
          rw [Matrix.mul_apply, Fin.sum_univ_two, hV11]
          dsimp only [π_S3]; simp only [hx, ↓reduceDIte]; rfl
        rw [hLHS0, hLHS1, hRHS0, hRHS1, hT_apply x]
        constructor <;> apply Complex.ext
        · simp only [Complex.add_re, Complex.mul_re, Complex.neg_re, Complex.neg_im,
            Complex.star_def, Complex.conj_re, Complex.conj_im]
          dsimp only [a, b, c, d]; ring
        · simp only [Complex.add_im, Complex.mul_im, Complex.neg_re, Complex.neg_im,
            Complex.star_def, Complex.conj_re, Complex.conj_im]
          dsimp only [a, b, c, d]; ring
        · simp only [Complex.add_re, Complex.mul_re, Complex.star_def, Complex.conj_re, Complex.conj_im]
          dsimp only [a, b, c, d]; ring
        · simp only [Complex.add_im, Complex.mul_im, Complex.star_def, Complex.conj_re, Complex.conj_im]
          dsimp only [a, b, c, d]; ring
      apply Subtype.ext
      ext i j
      rcases hSU2_struct (π_S3 (T_V x)) with ⟨hL11, hL01, _⟩
      rcases hSU2_struct (V * π_S3 x) with ⟨hR11, hR01, _⟩
      fin_cases i <;> fin_cases j
      · exact hCol0.1
      · change (π_S3 (T_V x)).1 0 1 = (V * π_S3 x).1 0 1
        rw [hL01, hR01, hCol0.2]
      · exact hCol0.2
      · change (π_S3 (T_V x)).1 1 1 = (V * π_S3 x).1 1 1
        rw [hL11, hR11, hCol0.1]
    have hEquiv_ae : (fun x => V * π_S3 x) =ᵐ[γ₄] (fun x => π_S3 (T_V x)) := by
      have hvol2 : (volume : Measure (ℝ × ℝ)) {(0, 0)} = 0 := by
        have hEq : ({(0, 0)} : Set (ℝ × ℝ)) = {(0 : ℝ)} ×ˢ {(0 : ℝ)} := by ext ⟨p, q⟩; simp
        rw [hEq]
        change ((volume : Measure ℝ).prod volume) ({(0 : ℝ)} ×ˢ {(0 : ℝ)}) = 0
        rw [Measure.prod_prod, Real.volume_singleton, zero_mul]
      have hvol0 : (volume : Measure ((ℝ × ℝ) × (ℝ × ℝ))) {((0, 0), (0, 0))} = 0 := by
        have hEq : ({((0, 0), (0, 0))} : Set ((ℝ × ℝ) × (ℝ × ℝ))) = {(0, 0)} ×ˢ {(0, 0)} := by
          ext ⟨p, q⟩; simp
        rw [hEq]
        change ((volume : Measure (ℝ × ℝ)).prod volume) ({(0, 0)} ×ˢ {(0, 0)}) = 0
        rw [Measure.prod_prod, hvol2, zero_mul]
      have hγ0 : γ₄ {((0, 0), (0, 0))} = 0 := by
        rw [MeasureTheory.withDensity_apply _ (measurableSet_singleton _),
            Measure.restrict_eq_zero.mpr hvol0, lintegral_zero_measure]
      rw [Filter.EventuallyEq, ae_iff]
      have hsub : {x : (ℝ × ℝ) × (ℝ × ℝ) | ¬ V * π_S3 x = π_S3 (T_V x)} ⊆ {((0, 0), (0, 0))} := by
        intro x hx
        by_contra hne
        have hqne : qNormSq x ≠ 0 := by intro h0; exact hne ((hq0_iff x).mp h0)
        exact hx (hEquiv_ne0 x hqne).symm
      exact measure_mono_null hsub hγ0
    change Measure.map (V * ·) (Measure.map π_S3 γ₄) = Measure.map π_S3 γ₄
    rw [Measure.map_map (continuous_const_mul V).measurable hπ_meas]
    calc Measure.map (fun x => V * π_S3 x) γ₄
        = Measure.map (fun x => π_S3 (T_V x)) γ₄ := Measure.map_congr hEquiv_ae
      _ = Measure.map π_S3 (Measure.map T_V γ₄) := (Measure.map_map hπ_meas hT_meas).symm
      _ = Measure.map π_S3 γ₄ := by rw [hT_γ₄]
  -- Step 5: Haar uniqueness gives ∫ F ∂μ_SU2 = ∫ F ∂μ' for every continuous F : SUNGroup 2 → ℝ
  have : Measure.IsMulLeftInvariant μ' := hμ'_left
  have hFactor : Measure.haarScalarFactor μ' μ_SU2 = 1 := by
    have h1 := Measure.integral_isMulLeftInvariant_eq_smul_of_hasCompactSupport
      μ' μ_SU2 (f := fun _ : SUNGroup 2 => (1 : ℝ)) continuous_const
      (HasCompactSupport.of_compactSpace _)
    rw [MeasureTheory.integral_const, MeasureTheory.integral_smul_nnreal_measure,
        MeasureTheory.integral_const, smul_eq_mul, smul_eq_mul, mul_one, mul_one] at h1
    simp only [Measure.real, measure_univ, ENNReal.toReal_one, NNReal.smul_def, smul_eq_mul,
      mul_one] at h1
    exact NNReal.eq h1.symm
  have hEq_F : (∫ U : SUNGroup 2, F U ∂μ') = (∫ U : SUNGroup 2, F U ∂μ_SU2) := by
    have h := Measure.integral_isMulLeftInvariant_eq_smul_of_hasCompactSupport
      μ' μ_SU2 hF_cont (HasCompactSupport.of_compactSpace _)
    rw [hFactor, one_smul] at h
    exact h
  have hPush : (∫ U : SUNGroup 2, F U ∂μ') =
      (Real.pi ^ 2)⁻¹ * ∫ x : (ℝ × ℝ) × (ℝ × ℝ), F (π_S3 x) * Real.exp (-qNormSq x) := by
    dsimp only [μ']
    rw [MeasureTheory.integral_map hπ_meas.aemeasurable hF_cont.aestronglyMeasurable]
    dsimp only [γ₄]
    have hmeas_d : Measurable (fun x : (ℝ × ℝ) × (ℝ × ℝ) => ENNReal.ofReal (dens x)) :=
      ENNReal.continuous_ofReal.measurable.comp hdens_cont.measurable
    rw [integral_withDensity_eq_integral_toReal_smul hmeas_d
        (ae_of_all _ (fun _ => ENNReal.ofReal_lt_top))]
    have hsimp : (fun x : (ℝ × ℝ) × (ℝ × ℝ) => (ENNReal.ofReal (dens x)).toReal • F (π_S3 x)) =
        (fun x => (Real.pi ^ 2)⁻¹ * (F (π_S3 x) * Real.exp (-qNormSq x))) := by
      funext x
      rw [ENNReal.toReal_ofReal (hdens_nn x), smul_eq_mul]
      dsimp only [dens]; ring
    rw [hsimp, MeasureTheory.integral_const_mul]
  exact ⟨hZ, hEq_F.symm.trans hPush⟩

/-- **Theorem 2 (Tier A-Core — Unconditional `SU(2)` Lie-Group Weyl Integration Pushforward Theorem)**:
For **EVERY** continuous function `f : ℝ → ℝ`, proves **UNCONDITIONALLY** directly on Mathlib's
`haarMeasure (⊤ : PositiveCompacts (SUNGroup 2))` (zero differential-geometry axioms, zero
Weierstrass approximation, zero `sorryAx`):
$$\int_{U : \mathrm{SUNGroup}\; 2} f(\mathrm{sunChar}\; 2\; U)\,d\mu_{SU(2)} = \frac{2}{\pi} \int_0^\pi f(\cos\theta)\,\sin^2\theta\,d\theta.$$
Proved via Theorem 1 (`SU(2) ≅ S³` Gaussian pushforward) + 3× `Real.integral_comp_polarCoord_symm`
+ exact improper integral `∫_{r > 0} r³ exp(-r²) dr = 1/2`. -/
theorem su2_unconditional_weyl_integration_pushforward_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (f : ℝ → ℝ) (hf_cont : Continuous f) :
    let μ_SU2 : Measure (SUNGroup 2) :=
      MeasureTheory.Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (SUNGroup 2))
    0 < wilsonPartition4D L (SUNGroup 2) (sunChar 2) β ∧
    (∫ U : SUNGroup 2, f (sunChar 2 U) ∂μ_SU2) =
      (2 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, f (Real.cos θ) * Real.sin θ ^ 2 := by
  intro μ_SU2
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 2 L β 1 hβ one_pos
  have hCharCont : Continuous (sunChar 2) := h265.1
  have hT1 := su2_gaussian_pushforward_equals_haar_integral_4d L β hβ
    (fun U => f (sunChar 2 U)) (hf_cont.comp hCharCont)
  dsimp only at hT1
  refine ⟨hT1.1, ?_⟩
  rw [hT1.2]
  set qNormSq : ((ℝ × ℝ) × (ℝ × ℝ)) → ℝ :=
    fun x => x.1.1 ^ 2 + x.1.2 ^ 2 + x.2.1 ^ 2 + x.2.2 ^ 2
  -- Bound |f| on [-1, 1] for dominated integrability at every Fubini step
  obtain ⟨C, hC_bd⟩ := (isCompact_Icc (a := (-1 : ℝ)) (b := 1)).exists_bound_of_continuousOn
    hf_cont.continuousOn
  have hC_nn : 0 ≤ C := by
    have h0 := hC_bd 0 ⟨by norm_num, by norm_num⟩
    exact le_trans (norm_nonneg _) h0
  have hf_bound : ∀ u : ℝ, |u| ≤ 1 → |f u| ≤ C := by
    intro u hu
    have hmem : u ∈ Icc (-1 : ℝ) 1 := abs_le.mp hu
    simpa [Real.norm_eq_abs] using hC_bd u hmem
  -- Core integrand Ψ(a, b, c, d) = f(a / √(a²+b²+c²+d²)) * exp(-(a²+b²+c²+d²))
  let Ψ : ((ℝ × ℝ) × (ℝ × ℝ)) → ℝ := fun x =>
    (if qNormSq x = 0 then f 1 else f (x.1.1 / Real.sqrt (qNormSq x))) * Real.exp (-qNormSq x)
  suffices hGoal : (Real.pi ^ 2)⁻¹ * ∫ x : (ℝ × ℝ) × (ℝ × ℝ), Ψ x =
      (2 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, f (Real.cos θ) * Real.sin θ ^ 2 by
    rw [← hGoal]
    congr 1; congr 1; funext x
    dsimp only [Ψ]
    by_cases h0 : qNormSq x = 0
    · have h0' : x.1.1 ^ 2 + x.1.2 ^ 2 + x.2.1 ^ 2 + x.2.2 ^ 2 = 0 := h0
      simp only [h0, h0', ↓reduceDIte, ↓reduceIte, h265.2.1]
    · have h0' : x.1.1 ^ 2 + x.1.2 ^ 2 + x.2.1 ^ 2 + x.2.2 ^ 2 ≠ 0 := h0
      simp only [h0, h0', ↓reduceDIte, ↓reduceIte]
      congr 2
      unfold sunChar
      simp only [Fin.sum_univ_two, Matrix.of_apply, Matrix.cons_val', Matrix.cons_val_zero,
        Matrix.cons_val_one, Matrix.cons_val_fin_one, Complex.star_def, Complex.conj_re]
      dsimp only [qNormSq]; ring
  -- Helper: even-function half-line reduction ∫_{y > 0} h y = (1/2) * ∫ y : ℝ, h y
  have hEvenHalf : ∀ (h : ℝ → ℝ), (∀ y, h (-y) = h y) → Integrable h →
      (∫ y in Ioi (0 : ℝ), h y) = (1 / 2 : ℝ) * (∫ y : ℝ, h y) := by
    intro h heven hint
    have hsplit : (∫ y : ℝ, h y) = (∫ y in Iic (0 : ℝ), h y) + (∫ y in Ioi (0 : ℝ), h y) := by
      rw [← MeasureTheory.setIntegral_union (Iic_disjoint_Ioi le_rfl) measurableSet_Ioi
          hint.integrableOn hint.integrableOn, Iic_union_Ioi, setIntegral_univ]
    have hneg_eq : (∫ y in Iic (0 : ℝ), h y) = (∫ y in Ioi (0 : ℝ), h y) := by
      have hIio : (∫ y in Iic (0 : ℝ), h y) = (∫ y in Iio (0 : ℝ), h y) :=
        MeasureTheory.integral_Iic_eq_integral_Iio
      rw [hIio]
      have hmp := Measure.measurePreserving_neg (volume : Measure ℝ)
      have hpre := hmp.setIntegral_preimage_emb (Homeomorph.neg ℝ).measurableEmbedding h (Ioi 0)
      have hset : Neg.neg ⁻¹' Ioi (0 : ℝ) = Iio (0 : ℝ) := by ext y; simp
      rw [hset] at hpre
      simpa [heven] using hpre
    linarith
  -- Helper: 1D / 2D / 4D Gaussian integrability
  have h1D_intbl : Integrable (fun t : ℝ => Real.exp (-t ^ 2)) := by
    simpa using integrable_exp_neg_mul_sq one_pos
  have h2D_intbl : Integrable (fun p : ℝ × ℝ => Real.exp (-(p.1 ^ 2 + p.2 ^ 2))) := by
    have hEq : (fun p : ℝ × ℝ => Real.exp (-(p.1 ^ 2 + p.2 ^ 2))) =
        (fun p : ℝ × ℝ => Real.exp (-p.1 ^ 2) * Real.exp (-p.2 ^ 2)) := by
      funext p; rw [← Real.exp_add]; congr 1; ring
    rw [hEq]; exact h1D_intbl.mul_prod h1D_intbl
  have h4D_intbl : Integrable (fun x : (ℝ × ℝ) × (ℝ × ℝ) => Real.exp (-qNormSq x)) := by
    have hEq : (fun x : (ℝ × ℝ) × (ℝ × ℝ) => Real.exp (-qNormSq x)) =
        (fun x : (ℝ × ℝ) × (ℝ × ℝ) =>
          Real.exp (-(x.1.1 ^ 2 + x.1.2 ^ 2)) * Real.exp (-(x.2.1 ^ 2 + x.2.2 ^ 2))) := by
      funext x; dsimp only [qNormSq]; rw [← Real.exp_add]; congr 1; ring
    rw [hEq]; exact h2D_intbl.mul_prod h2D_intbl
  -- Helper: |a / √(a² + u)| ≤ 1 for u ≥ 0
  have hRatioBd : ∀ (a u : ℝ), 0 ≤ u → a ^ 2 + u ≠ 0 → |a / Real.sqrt (a ^ 2 + u)| ≤ 1 := by
    intro a u hu hne
    have hpos : 0 < a ^ 2 + u := lt_of_le_of_ne (by positivity) (Ne.symm hne)
    have hr_pos : 0 < Real.sqrt (a ^ 2 + u) := Real.sqrt_pos.mpr hpos
    rw [abs_div, abs_of_pos hr_pos, div_le_one hr_pos]
    calc |a| = Real.sqrt (a ^ 2) := (Real.sqrt_sq_eq_abs a).symm
      _ ≤ Real.sqrt (a ^ 2 + u) := Real.sqrt_le_sqrt (by linarith)
  -- Integrability of Ψ on (ℝ × ℝ) × (ℝ × ℝ)
  have hΨ_intbl : Integrable Ψ := by
    refine (h4D_intbl.const_mul C).mono' ?_ (ae_of_all _ fun x => ?_)
    · have hmeas_q : Measurable qNormSq := by dsimp only [qNormSq]; fun_prop
      have hmeas_ratio : Measurable (fun x : (ℝ × ℝ) × (ℝ × ℝ) => x.1.1 / Real.sqrt (qNormSq x)) :=
        (measurable_fst.comp measurable_fst).div (Real.continuous_sqrt.measurable.comp hmeas_q)
      have hmeas_ite : Measurable (fun x : (ℝ × ℝ) × (ℝ × ℝ) =>
          if qNormSq x = 0 then f 1 else f (x.1.1 / Real.sqrt (qNormSq x))) :=
        Measurable.ite (hmeas_q (measurableSet_singleton 0)) measurable_const
          (hf_cont.measurable.comp hmeas_ratio)
      exact (hmeas_ite.mul (Real.continuous_exp.measurable.comp hmeas_q.neg)).aestronglyMeasurable
    · dsimp only [Ψ]
      rw [Real.norm_eq_abs, abs_mul, abs_of_pos (Real.exp_pos _)]
      apply mul_le_mul_of_nonneg_right _ (Real.exp_pos _).le
      by_cases h0 : qNormSq x = 0
      · simp only [h0, ↓reduceIte]; exact hf_bound 1 (by norm_num)
      · simp only [h0, ↓reduceIte]
        have hq_eq : qNormSq x = x.1.1 ^ 2 + (x.1.2 ^ 2 + x.2.1 ^ 2 + x.2.2 ^ 2) := by
          dsimp only [qNormSq]; ring
        rw [hq_eq]
        exact hf_bound _ (hRatioBd x.1.1 _ (by positivity) (by rw [← hq_eq]; exact h0))
  -- Step 1: Integrate out (c, d) ∈ ℝ × ℝ using integral_comp_polarCoord_symm
  have hStep1 : (∫ x : (ℝ × ℝ) × (ℝ × ℝ), Ψ x) =
      (2 * Real.pi) *
        ∫ p : ℝ × ℝ, ∫ ρ in Ioi (0 : ℝ),
          ρ * f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2)) *
            Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2)) := by
    rw [Measure.volume_eq_prod, MeasureTheory.integral_prod Ψ hΨ_intbl]
    rw [← MeasureTheory.integral_const_mul]
    congr 1; funext p
    rw [← integral_comp_polarCoord_symm (fun q : ℝ × ℝ => Ψ (p, q))]
    have hPolarEq : Set.EqOn
        (fun w : ℝ × ℝ => w.1 • Ψ (p, polarCoord.symm w))
        (fun w : ℝ × ℝ =>
          (w.1 * f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + w.1 ^ 2)) *
            Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + w.1 ^ 2))) * (1 : ℝ))
        polarCoord.target := by
      intro w hw
      have hw1 : 0 < w.1 := hw.1
      have hcs : (w.1 * Real.cos w.2) ^ 2 + (w.1 * Real.sin w.2) ^ 2 = w.1 ^ 2 := by
        calc (w.1 * Real.cos w.2) ^ 2 + (w.1 * Real.sin w.2) ^ 2
            = w.1 ^ 2 * (Real.cos w.2 ^ 2 + Real.sin w.2 ^ 2) := by ring
          _ = w.1 ^ 2 * 1 := by rw [Real.cos_sq_add_sin_sq]
          _ = w.1 ^ 2 := mul_one _
      have hq_val : qNormSq (p, polarCoord.symm w) = p.1 ^ 2 + p.2 ^ 2 + w.1 ^ 2 := by
        dsimp only [qNormSq]; simp only [polarCoord_symm_apply]; linarith
      have hq_ne : p.1 ^ 2 + p.2 ^ 2 + w.1 ^ 2 ≠ 0 := by positivity
      dsimp only [Ψ]
      rw [hq_val]
      simp only [hq_ne, ↓reduceIte, smul_eq_mul]; ring
    rw [MeasureTheory.setIntegral_congr_fun polarCoord.open_target.measurableSet hPolarEq]
    have hPM := MeasureTheory.setIntegral_prod_mul
      (μ := (volume : Measure ℝ)) (ν := (volume : Measure ℝ))
      (fun r : ℝ => r * f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + r ^ 2)) *
        Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + r ^ 2)))
      (fun _ : ℝ => (1 : ℝ)) (Ioi (0 : ℝ)) (Ioo (-Real.pi) Real.pi)
    change (∫ w in Ioi (0 : ℝ) ×ˢ Ioo (-Real.pi) Real.pi,
        (w.1 * f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + w.1 ^ 2)) *
          Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + w.1 ^ 2))) * (1 : ℝ) ∂(volume.prod volume)) = _
    rw [hPM]
    have hAng : (∫ _ in Ioo (-Real.pi) Real.pi, (1 : ℝ)) = 2 * Real.pi := by
      rw [MeasureTheory.setIntegral_const, smul_eq_mul, mul_one,
          Real.volume_real_Ioo_of_le (by linarith [Real.pi_pos])]
      ring
    rw [hAng]; ring
  -- Step 2: Integrate out (b, ρ) ∈ ℝ × (0, ∞) via even extension + polarCoord_symm
  let g2 : ℝ → ℝ × ℝ → ℝ := fun a w =>
    if a ^ 2 + w.1 ^ 2 + w.2 ^ 2 = 0 then 0
    else |w.2| * f (a / Real.sqrt (a ^ 2 + w.1 ^ 2 + w.2 ^ 2)) *
      Real.exp (-(a ^ 2 + w.1 ^ 2 + w.2 ^ 2))
  have h1D_abs_intbl : Integrable (fun y : ℝ => |y| * Real.exp (-y ^ 2)) := by
    have h1 := integrable_mul_exp_neg_mul_sq one_pos
    refine (h1.abs).mono' (by fun_prop) (ae_of_all _ fun y => ?_)
    simp [Real.norm_eq_abs, abs_mul, abs_of_pos (Real.exp_pos _)]
  have hg2_intbl : ∀ a : ℝ, Integrable (g2 a) := by
    intro a
    have hdom : Integrable (fun w : ℝ × ℝ =>
        (C * Real.exp (-a ^ 2)) * (Real.exp (-w.1 ^ 2) * (|w.2| * Real.exp (-w.2 ^ 2)))) :=
      (h1D_intbl.mul_prod h1D_abs_intbl).const_mul _
    refine hdom.mono' ?_ (ae_of_all _ fun w => ?_)
    · have hmeas_d : Measurable (fun w : ℝ × ℝ => a ^ 2 + w.1 ^ 2 + w.2 ^ 2) := by fun_prop
      exact (Measurable.ite (hmeas_d (measurableSet_singleton 0)) measurable_const
        (((continuous_abs.measurable.comp measurable_snd).mul
          (hf_cont.measurable.comp (measurable_const.div (Real.continuous_sqrt.measurable.comp hmeas_d)))).mul
          (Real.continuous_exp.measurable.comp hmeas_d.neg))).aestronglyMeasurable
    · dsimp only [g2]
      by_cases h0 : a ^ 2 + w.1 ^ 2 + w.2 ^ 2 = 0
      · simp only [h0, ↓reduceIte, norm_zero]; positivity
      · simp only [h0, ↓reduceIte, Real.norm_eq_abs, abs_mul, abs_abs, abs_of_pos (Real.exp_pos _)]
        have hfb : |f (a / Real.sqrt (a ^ 2 + w.1 ^ 2 + w.2 ^ 2))| ≤ C := by
          have heq : a ^ 2 + w.1 ^ 2 + w.2 ^ 2 = a ^ 2 + (w.1 ^ 2 + w.2 ^ 2) := by ring
          rw [heq]; exact hf_bound _ (hRatioBd a _ (by positivity) (by intro h; exact h0 (by linarith)))
        have hexp : Real.exp (-(a ^ 2 + w.1 ^ 2 + w.2 ^ 2)) =
            Real.exp (-a ^ 2) * (Real.exp (-w.1 ^ 2) * Real.exp (-w.2 ^ 2)) := by
          rw [← Real.exp_add, ← Real.exp_add]; congr 1; ring
        rw [hexp]
        have hstep := mul_le_mul_of_nonneg_left hfb (abs_nonneg w.2)
        have hstep2 := mul_le_mul_of_nonneg_right hstep (by positivity : 0 ≤ Real.exp (-a ^ 2) * (Real.exp (-w.1 ^ 2) * Real.exp (-w.2 ^ 2)))
        linarith
  have hSinAbsInt : (∫ ψ in Ioo (-Real.pi) Real.pi, |Real.sin ψ|) = 4 := by
    have hcont : Continuous (fun ψ : ℝ => |Real.sin ψ|) := Real.continuous_sin.abs
    rw [← MeasureTheory.integral_Ioc_eq_integral_Ioo,
        ← intervalIntegral.integral_of_le (by linarith [Real.pi_pos] : -Real.pi ≤ Real.pi)]
    have hsplit := intervalIntegral.integral_add_adjacent_intervals
      (μ := volume) (a := -Real.pi) (b := 0) (c := Real.pi)
      (hcont.intervalIntegrable _ _) (hcont.intervalIntegrable _ _)
    rw [← hsplit]
    have hneg : (∫ ψ in (-Real.pi)..(0 : ℝ), |Real.sin ψ|) = 2 := by
      have hcongr : EqOn (fun ψ => |Real.sin ψ|) (fun ψ => -Real.sin ψ) (uIcc (-Real.pi) 0) := by
        intro ψ hψ
        rw [uIcc_of_le (by linarith [Real.pi_pos])] at hψ
        have hle : Real.sin ψ ≤ 0 := by
          have h1 : 0 ≤ Real.sin (-ψ) := Real.sin_nonneg_of_nonneg_of_le_pi (by linarith [hψ.2]) (by linarith [hψ.1])
          rw [Real.sin_neg] at h1; linarith
        exact abs_of_nonpos hle
      rw [intervalIntegral.integral_congr hcongr]
      have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
        (f := fun ψ => Real.cos ψ) (f' := fun ψ => -Real.sin ψ) (a := -Real.pi) (b := 0)
        (fun ψ _ => Real.hasDerivAt_cos ψ) (Real.continuous_sin.neg.intervalIntegrable _ _)
      rw [hftc, Real.cos_zero, Real.cos_neg, Real.cos_pi]; norm_num
    have hpos : (∫ ψ in (0 : ℝ)..Real.pi, |Real.sin ψ|) = 2 := by
      have hcongr : EqOn (fun ψ => |Real.sin ψ|) (fun ψ => Real.sin ψ) (uIcc 0 Real.pi) := by
        intro ψ hψ
        rw [uIcc_of_le Real.pi_pos.le] at hψ
        exact abs_of_nonneg (Real.sin_nonneg_of_nonneg_of_le_pi hψ.1 hψ.2)
      rw [intervalIntegral.integral_congr hcongr]
      have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
        (f := fun ψ => -Real.cos ψ) (f' := fun ψ => Real.sin ψ) (a := 0) (b := Real.pi)
        (fun ψ _ => by
          have hd : HasDerivAt (fun x : ℝ => -Real.cos x) (-(-Real.sin ψ)) ψ :=
            (Real.hasDerivAt_cos ψ).neg
          simpa using hd)
        (Real.continuous_sin.intervalIntegrable _ _)
      rw [hftc, Real.cos_zero, Real.cos_pi]; norm_num
    linarith
  have hStep2_inner : ∀ a : ℝ,
      (∫ b : ℝ, ∫ ρ in Ioi (0 : ℝ),
        ρ * f (a / Real.sqrt (a ^ 2 + b ^ 2 + ρ ^ 2)) *
          Real.exp (-(a ^ 2 + b ^ 2 + ρ ^ 2))) =
      2 * ∫ s in Ioi (0 : ℝ),
        s ^ 2 * f (a / Real.sqrt (a ^ 2 + s ^ 2)) * Real.exp (-(a ^ 2 + s ^ 2)) := by
    intro a
    have hInnerEven : ∀ b : ℝ,
        (∫ ρ in Ioi (0 : ℝ),
          ρ * f (a / Real.sqrt (a ^ 2 + b ^ 2 + ρ ^ 2)) *
            Real.exp (-(a ^ 2 + b ^ 2 + ρ ^ 2))) =
        (1 / 2 : ℝ) * (∫ y : ℝ, g2 a (b, y)) := by
      intro b
      have hcongr : Set.EqOn
          (fun ρ : ℝ => ρ * f (a / Real.sqrt (a ^ 2 + b ^ 2 + ρ ^ 2)) *
            Real.exp (-(a ^ 2 + b ^ 2 + ρ ^ 2)))
          (fun ρ : ℝ => g2 a (b, ρ)) (Ioi 0) := by
        intro ρ hρ
        have hρ_pos : 0 < ρ := hρ
        have hne : a ^ 2 + b ^ 2 + ρ ^ 2 ≠ 0 := by positivity
        dsimp only [g2]; simp only [hne, ↓reduceIte, abs_of_pos hρ_pos]
      rw [MeasureTheory.setIntegral_congr_fun measurableSet_Ioi hcongr]
      have hSliceIntbl : Integrable (fun y : ℝ => g2 a (b, y)) := by
        refine (h1D_abs_intbl.const_mul (C * Real.exp (-(a ^ 2 + b ^ 2)))).mono' ?_ (ae_of_all _ fun y => ?_)
        · have hmeas_d : Measurable (fun y : ℝ => a ^ 2 + b ^ 2 + y ^ 2) := by fun_prop
          exact (Measurable.ite (hmeas_d (measurableSet_singleton 0)) measurable_const
            (((continuous_abs.measurable.comp measurable_id).mul
              (hf_cont.measurable.comp (measurable_const.div (Real.continuous_sqrt.measurable.comp hmeas_d)))).mul
              (Real.continuous_exp.measurable.comp hmeas_d.neg))).aestronglyMeasurable
        · dsimp only [g2]
          by_cases h0 : a ^ 2 + b ^ 2 + y ^ 2 = 0
          · simp only [h0, ↓reduceIte, norm_zero]; positivity
          · simp only [h0, ↓reduceIte, Real.norm_eq_abs, abs_mul, abs_abs, abs_of_pos (Real.exp_pos _)]
            have hfb : |f (a / Real.sqrt (a ^ 2 + b ^ 2 + y ^ 2))| ≤ C := by
              have heq : a ^ 2 + b ^ 2 + y ^ 2 = a ^ 2 + (b ^ 2 + y ^ 2) := by ring
              rw [heq]; exact hf_bound _ (hRatioBd a _ (by positivity) (by intro h; exact h0 (by linarith)))
            have hexp : Real.exp (-(a ^ 2 + b ^ 2 + y ^ 2)) =
                Real.exp (-(a ^ 2 + b ^ 2)) * Real.exp (-y ^ 2) := by
              rw [← Real.exp_add]; congr 1; ring
            rw [hexp]
            have h1 := mul_le_mul_of_nonneg_left hfb (abs_nonneg y)
            have h2 := mul_le_mul_of_nonneg_right h1 (by positivity : 0 ≤ Real.exp (-(a ^ 2 + b ^ 2)) * Real.exp (-y ^ 2))
            linarith
      exact hEvenHalf (fun y => g2 a (b, y)) (fun y => by dsimp only [g2]; simp [abs_neg]) hSliceIntbl
    simp_rw [hInnerEven]
    rw [MeasureTheory.integral_const_mul, ← MeasureTheory.integral_prod (g2 a) (hg2_intbl a)]
    change (1 / 2 : ℝ) * (∫ w : ℝ × ℝ, g2 a w) = _
    rw [← integral_comp_polarCoord_symm (g2 a)]
    have hPolar2 : Set.EqOn
        (fun w : ℝ × ℝ => w.1 • g2 a (polarCoord.symm w))
        (fun w : ℝ × ℝ =>
          (w.1 ^ 2 * f (a / Real.sqrt (a ^ 2 + w.1 ^ 2)) * Real.exp (-(a ^ 2 + w.1 ^ 2))) *
            |Real.sin w.2|)
        polarCoord.target := by
      intro w hw
      have hw1 : 0 < w.1 := hw.1
      have hcs : (w.1 * Real.cos w.2) ^ 2 + (w.1 * Real.sin w.2) ^ 2 = w.1 ^ 2 := by
        calc (w.1 * Real.cos w.2) ^ 2 + (w.1 * Real.sin w.2) ^ 2
            = w.1 ^ 2 * (Real.cos w.2 ^ 2 + Real.sin w.2 ^ 2) := by ring
          _ = w.1 ^ 2 * 1 := by rw [Real.cos_sq_add_sin_sq]
          _ = w.1 ^ 2 := mul_one _
      have hsum : a ^ 2 + (w.1 * Real.cos w.2) ^ 2 + (w.1 * Real.sin w.2) ^ 2 = a ^ 2 + w.1 ^ 2 := by
        linarith
      have hne : a ^ 2 + w.1 ^ 2 ≠ 0 := by positivity
      dsimp only [g2]
      simp only [polarCoord_symm_apply]
      rw [hsum]
      simp only [hne, ↓reduceIte, smul_eq_mul, abs_mul, abs_of_pos hw1]
      ring
    rw [MeasureTheory.setIntegral_congr_fun polarCoord.open_target.measurableSet hPolar2]
    have hPM := MeasureTheory.setIntegral_prod_mul
      (μ := (volume : Measure ℝ)) (ν := (volume : Measure ℝ))
      (fun s : ℝ => s ^ 2 * f (a / Real.sqrt (a ^ 2 + s ^ 2)) * Real.exp (-(a ^ 2 + s ^ 2)))
      (fun ψ : ℝ => |Real.sin ψ|) (Ioi (0 : ℝ)) (Ioo (-Real.pi) Real.pi)
    change (1 / 2 : ℝ) * (∫ w in Ioi (0 : ℝ) ×ˢ Ioo (-Real.pi) Real.pi,
        (w.1 ^ 2 * f (a / Real.sqrt (a ^ 2 + w.1 ^ 2)) * Real.exp (-(a ^ 2 + w.1 ^ 2))) *
          |Real.sin w.2| ∂(volume.prod volume)) = _
    rw [hPM, hSinAbsInt]
    ring
  -- Check integrability of the (a, b) integrand to apply Fubini on ℝ × ℝ
  have h1D_r2_intbl : Integrable (fun y : ℝ => y ^ 2 * Real.exp (-y ^ 2)) := by
    have h := integrable_rpow_mul_exp_neg_mul_sq one_pos (by norm_num : (-1 : ℝ) < 2)
    refine h.congr (ae_of_all _ fun y => ?_)
    simp
  have hStep1_Fubini :
      (∫ p : ℝ × ℝ, ∫ ρ in Ioi (0 : ℝ),
        ρ * f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2)) *
          Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2))) =
      ∫ a : ℝ, ∫ b : ℝ, ∫ ρ in Ioi (0 : ℝ),
        ρ * f (a / Real.sqrt (a ^ 2 + b ^ 2 + ρ ^ 2)) *
          Real.exp (-(a ^ 2 + b ^ 2 + ρ ^ 2)) := by
    rw [Measure.volume_eq_prod]
    apply MeasureTheory.integral_prod
    have hρ_intbl : IntegrableOn (fun ρ : ℝ => ρ * Real.exp (-ρ ^ 2)) (Ioi 0) := by
      simpa using (integrable_mul_exp_neg_mul_sq one_pos).integrableOn
    have hK : 0 ≤ ∫ ρ in Ioi (0 : ℝ), ρ * Real.exp (-ρ ^ 2) :=
      MeasureTheory.setIntegral_nonneg measurableSet_Ioi (fun ρ hρ => mul_nonneg (le_of_lt hρ) (Real.exp_pos _).le)
    have hF_dom : Integrable (fun p : ℝ × ℝ =>
        (C * ∫ ρ in Ioi (0 : ℝ), ρ * Real.exp (-ρ ^ 2)) * Real.exp (-(p.1 ^ 2 + p.2 ^ 2))) :=
      h2D_intbl.const_mul _
    refine hF_dom.mono' ?_ (ae_of_all _ fun p => ?_)
    · -- AEStronglyMeasurable of p ↦ (2π)⁻¹ ∫_q Ψ(p, q)
      have hOuter : AEStronglyMeasurable (fun p : ℝ × ℝ => ∫ q : ℝ × ℝ, Ψ (p, q)) volume :=
        hΨ_intbl.integral_prod_left.aestronglyMeasurable
      have hRel : (fun p : ℝ × ℝ =>
          ∫ ρ in Ioi (0 : ℝ),
            ρ * f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2)) *
              Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2))) =
          (fun p : ℝ × ℝ => (2 * Real.pi)⁻¹ * ∫ q : ℝ × ℝ, Ψ (p, q)) := by
        funext p
        have hq_eq : (∫ q : ℝ × ℝ, Ψ (p, q)) =
            (2 * Real.pi) * ∫ ρ in Ioi (0 : ℝ),
              ρ * f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2)) *
                Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2)) := by
          rw [← integral_comp_polarCoord_symm (fun q : ℝ × ℝ => Ψ (p, q))]
          have hPolarEq : Set.EqOn
              (fun w : ℝ × ℝ => w.1 • Ψ (p, polarCoord.symm w))
              (fun w : ℝ × ℝ =>
                (w.1 * f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + w.1 ^ 2)) *
                  Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + w.1 ^ 2))) * (1 : ℝ))
              polarCoord.target := by
            intro w hw
            have hw1 : 0 < w.1 := hw.1
            have hcs : (w.1 * Real.cos w.2) ^ 2 + (w.1 * Real.sin w.2) ^ 2 = w.1 ^ 2 := by
              calc (w.1 * Real.cos w.2) ^ 2 + (w.1 * Real.sin w.2) ^ 2
                  = w.1 ^ 2 * (Real.cos w.2 ^ 2 + Real.sin w.2 ^ 2) := by ring
                _ = w.1 ^ 2 * 1 := by rw [Real.cos_sq_add_sin_sq]
                _ = w.1 ^ 2 := mul_one _
            have hq_val : qNormSq (p, polarCoord.symm w) = p.1 ^ 2 + p.2 ^ 2 + w.1 ^ 2 := by
              dsimp only [qNormSq]; simp only [polarCoord_symm_apply]; linarith
            have hq_ne : p.1 ^ 2 + p.2 ^ 2 + w.1 ^ 2 ≠ 0 := by positivity
            dsimp only [Ψ]; rw [hq_val]; simp only [hq_ne, ↓reduceIte, smul_eq_mul]; ring
          rw [MeasureTheory.setIntegral_congr_fun polarCoord.open_target.measurableSet hPolarEq]
          have hPM := MeasureTheory.setIntegral_prod_mul
            (μ := (volume : Measure ℝ)) (ν := (volume : Measure ℝ))
            (fun r : ℝ => r * f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + r ^ 2)) *
              Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + r ^ 2)))
            (fun _ : ℝ => (1 : ℝ)) (Ioi (0 : ℝ)) (Ioo (-Real.pi) Real.pi)
          change (∫ w in Ioi (0 : ℝ) ×ˢ Ioo (-Real.pi) Real.pi,
              (w.1 * f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + w.1 ^ 2)) *
                Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + w.1 ^ 2))) * (1 : ℝ) ∂(volume.prod volume)) = _
          rw [hPM]
          have hAng : (∫ _ in Ioo (-Real.pi) Real.pi, (1 : ℝ)) = 2 * Real.pi := by
            rw [MeasureTheory.setIntegral_const, smul_eq_mul, mul_one,
                Real.volume_real_Ioo_of_le (by linarith [Real.pi_pos])]
            ring
          rw [hAng]; ring
        rw [hq_eq, inv_mul_cancel_left₀ (by positivity)]
      rw [hRel]
      exact hOuter.const_mul _
    · rw [Real.norm_eq_abs]
      calc |∫ ρ in Ioi (0 : ℝ),
              ρ * f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2)) *
                Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2))|
          ≤ ∫ ρ in Ioi (0 : ℝ),
              |ρ * f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2)) *
                Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2))| :=
            MeasureTheory.abs_integral_le_integral_abs
        _ ≤ ∫ ρ in Ioi (0 : ℝ),
              (C * Real.exp (-(p.1 ^ 2 + p.2 ^ 2))) * (ρ * Real.exp (-ρ ^ 2)) := by
            apply MeasureTheory.setIntegral_mono_on _ (hρ_intbl.const_mul _) measurableSet_Ioi
            · intro ρ hρ
              have hρ_pos : 0 < ρ := hρ
              rw [abs_mul, abs_mul, abs_of_pos hρ_pos, abs_of_pos (Real.exp_pos _)]
              have hfb : |f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2))| ≤ C := by
                have heq : p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2 = p.1 ^ 2 + (p.2 ^ 2 + ρ ^ 2) := by ring
                rw [heq]; exact hf_bound _ (hRatioBd p.1 _ (by positivity) (by positivity))
              have hexp : Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2)) =
                  Real.exp (-(p.1 ^ 2 + p.2 ^ 2)) * Real.exp (-ρ ^ 2) := by
                rw [← Real.exp_add]; congr 1; ring
              rw [hexp]
              have h1 := mul_le_mul_of_nonneg_left hfb hρ_pos.le
              have h2 := mul_le_mul_of_nonneg_right h1 (by positivity : 0 ≤ Real.exp (-(p.1 ^ 2 + p.2 ^ 2)) * Real.exp (-ρ ^ 2))
              linarith
            · refine (hρ_intbl.const_mul (C * Real.exp (-(p.1 ^ 2 + p.2 ^ 2)))).mono' ?_ ?_
              · have hmeas_d : Measurable (fun ρ : ℝ => p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2) := by fun_prop
                exact (continuous_abs.measurable.comp ((measurable_id.mul
                  (hf_cont.measurable.comp (measurable_const.div (Real.continuous_sqrt.measurable.comp hmeas_d)))).mul
                  (Real.continuous_exp.measurable.comp hmeas_d.neg))).aestronglyMeasurable
              · filter_upwards [ae_restrict_mem measurableSet_Ioi] with ρ hρ
                have hρ_pos : 0 < ρ := hρ
                rw [Real.norm_eq_abs, abs_abs, abs_mul, abs_mul, abs_of_pos hρ_pos,
                    abs_of_pos (Real.exp_pos _)]
                have hfb : |f (p.1 / Real.sqrt (p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2))| ≤ C := by
                  have heq : p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2 = p.1 ^ 2 + (p.2 ^ 2 + ρ ^ 2) := by ring
                  rw [heq]; exact hf_bound _ (hRatioBd p.1 _ (by positivity) (by positivity))
                have hexp : Real.exp (-(p.1 ^ 2 + p.2 ^ 2 + ρ ^ 2)) =
                    Real.exp (-(p.1 ^ 2 + p.2 ^ 2)) * Real.exp (-ρ ^ 2) := by
                  rw [← Real.exp_add]; congr 1; ring
                rw [hexp]
                have h1 := mul_le_mul_of_nonneg_left hfb hρ_pos.le
                have h2 := mul_le_mul_of_nonneg_right h1 (by positivity : 0 ≤ Real.exp (-(p.1 ^ 2 + p.2 ^ 2)) * Real.exp (-ρ ^ 2))
                linarith
        _ = (C * ∫ ρ in Ioi (0 : ℝ), ρ * Real.exp (-ρ ^ 2)) * Real.exp (-(p.1 ^ 2 + p.2 ^ 2)) := by
            rw [MeasureTheory.integral_const_mul]; ring
  -- Step 3: Integrate out (a, s) ∈ ℝ × (0, ∞) via even extension + polarCoord_symm
  let g3 : ℝ × ℝ → ℝ := fun v =>
    if v.1 ^ 2 + v.2 ^ 2 = 0 then 0
    else v.2 ^ 2 * f (v.1 / Real.sqrt (v.1 ^ 2 + v.2 ^ 2)) * Real.exp (-(v.1 ^ 2 + v.2 ^ 2))
  have hg3_intbl : Integrable g3 := by
    have hdom : Integrable (fun v : ℝ × ℝ => C * (Real.exp (-v.1 ^ 2) * (v.2 ^ 2 * Real.exp (-v.2 ^ 2)))) :=
      (h1D_intbl.mul_prod h1D_r2_intbl).const_mul C
    refine hdom.mono' ?_ (ae_of_all _ fun v => ?_)
    · have hmeas_d : Measurable (fun v : ℝ × ℝ => v.1 ^ 2 + v.2 ^ 2) := by fun_prop
      exact (Measurable.ite (hmeas_d (measurableSet_singleton 0)) measurable_const
        (((measurable_snd.pow_const 2).mul
          (hf_cont.measurable.comp (measurable_fst.div (Real.continuous_sqrt.measurable.comp hmeas_d)))).mul
          (Real.continuous_exp.measurable.comp hmeas_d.neg))).aestronglyMeasurable
    · dsimp only [g3]
      by_cases h0 : v.1 ^ 2 + v.2 ^ 2 = 0
      · simp only [h0, ↓reduceIte, norm_zero]; positivity
      · simp only [h0, ↓reduceIte, Real.norm_eq_abs, abs_mul, abs_of_nonneg (sq_nonneg v.2),
          abs_of_pos (Real.exp_pos _)]
        have hfb : |f (v.1 / Real.sqrt (v.1 ^ 2 + v.2 ^ 2))| ≤ C :=
          hf_bound _ (hRatioBd v.1 (v.2 ^ 2) (sq_nonneg _) h0)
        have hexp : Real.exp (-(v.1 ^ 2 + v.2 ^ 2)) = Real.exp (-v.1 ^ 2) * Real.exp (-v.2 ^ 2) := by
          rw [← Real.exp_add]; congr 1; ring
        rw [hexp]
        have h1 := mul_le_mul_of_nonneg_left hfb (sq_nonneg v.2)
        have h2 := mul_le_mul_of_nonneg_right h1 (by positivity : 0 ≤ Real.exp (-v.1 ^ 2) * Real.exp (-v.2 ^ 2))
        linarith
  -- Radial integral ∫_{r > 0} r³ exp(-r²) dr = 1 / 2 via FTC
  have hRadial3 : (∫ r in Ioi (0 : ℝ), r ^ 3 * Real.exp (-r ^ 2)) = (1 / 2 : ℝ) := by
    have hderiv : ∀ r ∈ Ici (0 : ℝ),
        HasDerivAt (fun x : ℝ => -((1 / 2 : ℝ) * (x ^ 2 + 1) * Real.exp (-x ^ 2)))
          (r ^ 3 * Real.exp (-r ^ 2)) r := by
      intro r _
      have h1 : HasDerivAt (fun x : ℝ => (1 / 2 : ℝ) * (x ^ 2 + 1)) r r := by
        convert (((hasDerivAt_pow 2 r).add_const (1 : ℝ)).const_mul (1 / 2 : ℝ)) using 1; ring
      have h2 : HasDerivAt (fun x : ℝ => Real.exp (-x ^ 2)) ((-2 * r) * Real.exp (-r ^ 2)) r := by
        have hneg : HasDerivAt (fun x : ℝ => -x ^ 2) (-2 * r) r := by
          convert (hasDerivAt_pow 2 r).neg using 1; ring
        convert hneg.exp using 1; ring
      convert (h1.mul h2).neg using 1; ring
    have hint3 : IntegrableOn (fun r : ℝ => r ^ 3 * Real.exp (-r ^ 2)) (Ioi 0) := by
      have h := integrableOn_rpow_mul_exp_neg_mul_sq one_pos (by norm_num : (-1 : ℝ) < 3)
      refine h.congr_fun (fun r hr => ?_) measurableSet_Ioi
      dsimp only
      rw [show (3 : ℝ) = ((3 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]; ring_nf
    have htend : Tendsto (fun x : ℝ => -((1 / 2 : ℝ) * (x ^ 2 + 1) * Real.exp (-x ^ 2))) atTop (𝓝 0) := by
      have hlo2 := rpow_mul_exp_neg_mul_sq_isLittleO_exp_neg one_pos 2
      have hlo0 := rpow_mul_exp_neg_mul_sq_isLittleO_exp_neg one_pos 0
      have h2_0 : Tendsto (fun x : ℝ => x ^ (2 : ℝ) * Real.exp (-1 * x ^ 2)) atTop (𝓝 0) :=
        hlo2.tendsto_zero_of_tendsto (Real.tendsto_exp_atBot.comp
          (tendsto_id.const_mul_atTop_of_neg (by norm_num : (-(1 / 2) : ℝ) < 0)))
      have h0_0 : Tendsto (fun x : ℝ => x ^ (0 : ℝ) * Real.exp (-1 * x ^ 2)) atTop (𝓝 0) :=
        hlo0.tendsto_zero_of_tendsto (Real.tendsto_exp_atBot.comp
          (tendsto_id.const_mul_atTop_of_neg (by norm_num : (-(1 / 2) : ℝ) < 0)))
      have hcomb : Tendsto (fun x : ℝ => -((1 / 2 : ℝ) * (x ^ (2 : ℝ) * Real.exp (-1 * x ^ 2) +
          x ^ (0 : ℝ) * Real.exp (-1 * x ^ 2)))) atTop (𝓝 0) := by
        simpa using ((h2_0.add h0_0).const_mul (1 / 2 : ℝ)).neg
      refine hcomb.congr' ?_
      filter_upwards [Ioi_mem_atTop (0 : ℝ)] with x hx
      rw [Real.rpow_two, Real.rpow_zero]; ring_nf
    have hftc := integral_Ioi_of_hasDerivAt_of_tendsto' hderiv hint3 htend
    rw [hftc]; norm_num
  -- Angular integral ∫_{(-π, π)} f(cos θ) sin² θ = 2 * ∫_{0..π} f(cos θ) sin² θ
  have hAngEven : (∫ θ in Ioo (-Real.pi) Real.pi, f (Real.cos θ) * Real.sin θ ^ 2) =
      2 * ∫ θ in (0 : ℝ)..Real.pi, f (Real.cos θ) * Real.sin θ ^ 2 := by
    have hcont : Continuous (fun θ : ℝ => f (Real.cos θ) * Real.sin θ ^ 2) :=
      (hf_cont.comp Real.continuous_cos).mul (Real.continuous_sin.pow 2)
    rw [← MeasureTheory.integral_Ioc_eq_integral_Ioo,
        ← intervalIntegral.integral_of_le (by linarith [Real.pi_pos] : -Real.pi ≤ Real.pi)]
    have hsplit := intervalIntegral.integral_add_adjacent_intervals
      (μ := volume) (a := -Real.pi) (b := 0) (c := Real.pi)
      (hcont.intervalIntegrable _ _) (hcont.intervalIntegrable _ _)
    rw [← hsplit]
    have hsym : (∫ θ in (-Real.pi)..(0 : ℝ), f (Real.cos θ) * Real.sin θ ^ 2) =
        ∫ θ in (0 : ℝ)..Real.pi, f (Real.cos θ) * Real.sin θ ^ 2 := by
      have hcomp := intervalIntegral.integral_comp_neg (a := (0 : ℝ)) (b := Real.pi)
        (f := fun θ => f (Real.cos θ) * Real.sin θ ^ 2)
      simp only [neg_zero, Real.cos_neg, Real.sin_neg, neg_sq] at hcomp
      exact hcomp.symm
    linarith
  have hStep3 :
      (∫ a : ℝ, ∫ s in Ioi (0 : ℝ),
        s ^ 2 * f (a / Real.sqrt (a ^ 2 + s ^ 2)) * Real.exp (-(a ^ 2 + s ^ 2))) =
      (1 / 2 : ℝ) * ∫ θ in (0 : ℝ)..Real.pi, f (Real.cos θ) * Real.sin θ ^ 2 := by
    have hInner3 : ∀ a : ℝ,
        (∫ s in Ioi (0 : ℝ),
          s ^ 2 * f (a / Real.sqrt (a ^ 2 + s ^ 2)) * Real.exp (-(a ^ 2 + s ^ 2))) =
        (1 / 2 : ℝ) * ∫ y : ℝ, g3 (a, y) := by
      intro a
      have hcongr : Set.EqOn
          (fun s : ℝ => s ^ 2 * f (a / Real.sqrt (a ^ 2 + s ^ 2)) * Real.exp (-(a ^ 2 + s ^ 2)))
          (fun s : ℝ => g3 (a, s)) (Ioi 0) := by
        intro s hs
        have hs_pos : 0 < s := hs
        have hne : a ^ 2 + s ^ 2 ≠ 0 := by positivity
        dsimp only [g3]; simp only [hne, ↓reduceIte]
      rw [MeasureTheory.setIntegral_congr_fun measurableSet_Ioi hcongr]
      have hSlice3 : Integrable (fun y : ℝ => g3 (a, y)) := by
        refine (h1D_r2_intbl.const_mul (C * Real.exp (-a ^ 2))).mono' ?_ (ae_of_all _ fun y => ?_)
        · have hmeas_d : Measurable (fun y : ℝ => a ^ 2 + y ^ 2) := by fun_prop
          exact (Measurable.ite (hmeas_d (measurableSet_singleton 0)) measurable_const
            (((measurable_id.pow_const 2).mul
              (hf_cont.measurable.comp (measurable_const.div (Real.continuous_sqrt.measurable.comp hmeas_d)))).mul
              (Real.continuous_exp.measurable.comp hmeas_d.neg))).aestronglyMeasurable
        · dsimp only [g3]
          by_cases h0 : a ^ 2 + y ^ 2 = 0
          · simp only [h0, ↓reduceIte, norm_zero]; positivity
          · simp only [h0, ↓reduceIte, Real.norm_eq_abs, abs_mul, abs_of_nonneg (sq_nonneg y),
              abs_of_pos (Real.exp_pos _)]
            have hfb : |f (a / Real.sqrt (a ^ 2 + y ^ 2))| ≤ C :=
              hf_bound _ (hRatioBd a (y ^ 2) (sq_nonneg _) h0)
            have hexp : Real.exp (-(a ^ 2 + y ^ 2)) = Real.exp (-a ^ 2) * Real.exp (-y ^ 2) := by
              rw [← Real.exp_add]; congr 1; ring
            rw [hexp]
            have h1 := mul_le_mul_of_nonneg_left hfb (sq_nonneg y)
            have h2 := mul_le_mul_of_nonneg_right h1 (by positivity : 0 ≤ Real.exp (-a ^ 2) * Real.exp (-y ^ 2))
            linarith
      exact hEvenHalf (fun y => g3 (a, y)) (fun y => by dsimp only [g3]; simp) hSlice3
    simp_rw [hInner3]
    rw [MeasureTheory.integral_const_mul, ← MeasureTheory.integral_prod g3 hg3_intbl]
    change (1 / 2 : ℝ) * (∫ v : ℝ × ℝ, g3 v) = _
    rw [← integral_comp_polarCoord_symm g3]
    have hPolar3 : Set.EqOn
        (fun w : ℝ × ℝ => w.1 • g3 (polarCoord.symm w))
        (fun w : ℝ × ℝ => (w.1 ^ 3 * Real.exp (-w.1 ^ 2)) * (f (Real.cos w.2) * Real.sin w.2 ^ 2))
        polarCoord.target := by
      intro w hw
      have hw1 : 0 < w.1 := hw.1
      have hcs : (w.1 * Real.cos w.2) ^ 2 + (w.1 * Real.sin w.2) ^ 2 = w.1 ^ 2 := by
        calc (w.1 * Real.cos w.2) ^ 2 + (w.1 * Real.sin w.2) ^ 2
            = w.1 ^ 2 * (Real.cos w.2 ^ 2 + Real.sin w.2 ^ 2) := by ring
          _ = w.1 ^ 2 * 1 := by rw [Real.cos_sq_add_sin_sq]
          _ = w.1 ^ 2 := mul_one _
      have hne : w.1 ^ 2 ≠ 0 := by positivity
      have hsqrt : Real.sqrt (w.1 ^ 2) = w.1 := Real.sqrt_sq hw1.le
      dsimp only [g3]
      simp only [polarCoord_symm_apply]
      rw [hcs]
      simp only [hne, ↓reduceIte, hsqrt, smul_eq_mul]
      rw [mul_div_cancel_left₀ (Real.cos w.2) (ne_of_gt hw1)]
      ring
    rw [MeasureTheory.setIntegral_congr_fun polarCoord.open_target.measurableSet hPolar3]
    have hPM := MeasureTheory.setIntegral_prod_mul
      (μ := (volume : Measure ℝ)) (ν := (volume : Measure ℝ))
      (fun r : ℝ => r ^ 3 * Real.exp (-r ^ 2))
      (fun θ : ℝ => f (Real.cos θ) * Real.sin θ ^ 2) (Ioi (0 : ℝ)) (Ioo (-Real.pi) Real.pi)
    change (1 / 2 : ℝ) * (∫ w in Ioi (0 : ℝ) ×ˢ Ioo (-Real.pi) Real.pi,
        (w.1 ^ 3 * Real.exp (-w.1 ^ 2)) * (f (Real.cos w.2) * Real.sin w.2 ^ 2) ∂(volume.prod volume)) = _
    rw [hPM, hRadial3, hAngEven]
    ring
  -- Assemble Steps 1 + 2 + 3
  rw [hStep1, hStep1_Fubini]
  simp_rw [hStep2_inner]
  rw [MeasureTheory.integral_const_mul, hStep3]
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  field_simp [hpi]

/-- **Theorem 3 (Tier A-Core — Exact `SU(2)` Haar Moments `0, 1/4, 0, 1/8` & Negative 4-Point Cumulant `κ₄(0) = -1/16 < 0`)**:
Immediate unconditional consequence of Theorem 2 (`su2_unconditional_weyl_integration_pushforward_4d`)
on `SUNGroup 2`: computes exact `1st`, `2nd`, `3rd`, and `4th` Haar moments of `sunChar 2` directly
via elementary trigonometric antiderivatives, proving the exact negative quartic kurtosis
`κ₄(0) = ∫ χ₂⁴ - 3 (∫ χ₂²)² = 1/8 - 3/16 = -1/16 < 0`. -/
theorem su2_haar_exact_moments_and_negative_fourth_cumulant_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    let μ_SU2 : Measure (SUNGroup 2) :=
      MeasureTheory.Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (SUNGroup 2))
    0 < wilsonPartition4D L (SUNGroup 2) (sunChar 2) β ∧
    (∫ U : SUNGroup 2, sunChar 2 U ∂μ_SU2) = 0 ∧
    (∫ U : SUNGroup 2, (sunChar 2 U) ^ 2 ∂μ_SU2) = (1 / 4 : ℝ) ∧
    (∫ U : SUNGroup 2, (sunChar 2 U) ^ 3 ∂μ_SU2) = 0 ∧
    (∫ U : SUNGroup 2, (sunChar 2 U) ^ 4 ∂μ_SU2) = (1 / 8 : ℝ) ∧
    (∫ U : SUNGroup 2, (sunChar 2 U) ^ 4 ∂μ_SU2) -
      3 * (∫ U : SUNGroup 2, (sunChar 2 U) ^ 2 ∂μ_SU2) ^ 2 = -(1 / 16 : ℝ) := by
  intro μ_SU2
  have hZ := (su2_unconditional_weyl_integration_pushforward_4d L β hβ id continuous_id).1
  have hM1 : (∫ U : SUNGroup 2, sunChar 2 U ∂μ_SU2) = 0 := by
    have hW := (su2_unconditional_weyl_integration_pushforward_4d L β hβ id continuous_id).2
    dsimp only [id_eq] at hW
    rw [hW]
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun θ => Real.sin θ ^ 3 / 3) (f' := fun θ => Real.cos θ * Real.sin θ ^ 2)
      (a := 0) (b := Real.pi)
      (fun θ _ => by convert ((Real.hasDerivAt_sin θ).pow 3).div_const (3 : ℝ) using 1; ring)
      ((Real.continuous_cos.mul (Real.continuous_sin.pow 2)).intervalIntegrable _ _)
    rw [hftc, Real.sin_pi, Real.sin_zero]; norm_num
  have hM2 : (∫ U : SUNGroup 2, (sunChar 2 U) ^ 2 ∂μ_SU2) = (1 / 4 : ℝ) := by
    have hW := (su2_unconditional_weyl_integration_pushforward_4d L β hβ (fun x => x ^ 2) (continuous_pow 2)).2
    rw [hW]
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun θ => θ / 8 - Real.sin (4 * θ) / 32)
      (f' := fun θ => Real.cos θ ^ 2 * Real.sin θ ^ 2)
      (a := 0) (b := Real.pi)
      (fun θ _ => by
        have h1 : HasDerivAt (fun x : ℝ => x / 8) (1 / 8 : ℝ) θ := by
          simpa using (hasDerivAt_id θ).div_const (8 : ℝ)
        have h2 : HasDerivAt (fun x : ℝ => Real.sin (4 * x) / 32) (Real.cos (4 * θ) / 8) θ := by
          have h4x : HasDerivAt (fun x : ℝ => 4 * x) 4 θ := by simpa using (hasDerivAt_id θ).const_mul (4 : ℝ)
          have hcomp : HasDerivAt (fun x : ℝ => Real.sin (4 * x)) (Real.cos (4 * θ) * 4) θ :=
            (Real.hasDerivAt_sin (4 * θ)).comp θ h4x
          convert hcomp.div_const (32 : ℝ) using 1; ring
        convert h1.sub h2 using 1
        have h4c : Real.cos (4 * θ) = 1 - 8 * Real.cos θ ^ 2 * Real.sin θ ^ 2 := by
          have h2c : Real.cos (2 * θ) = 2 * Real.cos θ ^ 2 - 1 := Real.cos_two_mul θ
          have h4c' : Real.cos (4 * θ) = 2 * Real.cos (2 * θ) ^ 2 - 1 := by
            rw [show 4 * θ = 2 * (2 * θ) by ring, Real.cos_two_mul]
          rw [h4c', h2c]
          have hcs := Real.cos_sq_add_sin_sq θ
          nlinarith
        linarith)
      (((Real.continuous_cos.pow 2).mul (Real.continuous_sin.pow 2)).intervalIntegrable _ _)
    rw [hftc, show (4 : ℝ) * 0 = 0 by ring, Real.sin_zero,
        show (4 : ℝ) * Real.pi = (4 : ℕ) * Real.pi by norm_num, Real.sin_nat_mul_pi]
    have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
    field_simp [hpi]; ring
  have hM3 : (∫ U : SUNGroup 2, (sunChar 2 U) ^ 3 ∂μ_SU2) = 0 := by
    have hW := (su2_unconditional_weyl_integration_pushforward_4d L β hβ (fun x => x ^ 3) (continuous_pow 3)).2
    rw [hW]
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun θ => Real.sin θ ^ 3 / 3 - Real.sin θ ^ 5 / 5)
      (f' := fun θ => Real.cos θ ^ 3 * Real.sin θ ^ 2)
      (a := 0) (b := Real.pi)
      (fun θ _ => by
        have h1 : HasDerivAt (fun x : ℝ => Real.sin x ^ 3 / 3) (Real.cos θ * Real.sin θ ^ 2) θ := by
          convert ((Real.hasDerivAt_sin θ).pow 3).div_const (3 : ℝ) using 1; ring
        have h2 : HasDerivAt (fun x : ℝ => Real.sin x ^ 5 / 5) (Real.cos θ * Real.sin θ ^ 4) θ := by
          convert ((Real.hasDerivAt_sin θ).pow 5).div_const (5 : ℝ) using 1; ring
        convert h1.sub h2 using 1
        have hcs := Real.cos_sq_add_sin_sq θ
        linear_combination Real.cos θ * Real.sin θ ^ 2 * hcs)
      (((Real.continuous_cos.pow 3).mul (Real.continuous_sin.pow 2)).intervalIntegrable _ _)
    rw [hftc, Real.sin_pi, Real.sin_zero]; norm_num
  have hM4 : (∫ U : SUNGroup 2, (sunChar 2 U) ^ 4 ∂μ_SU2) = (1 / 8 : ℝ) := by
    have hW := (su2_unconditional_weyl_integration_pushforward_4d L β hβ (fun x => x ^ 4) (continuous_pow 4)).2
    rw [hW]
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun θ => θ / 16 + Real.sin (2 * θ) / 64 - Real.sin (4 * θ) / 64 - Real.sin (6 * θ) / 192)
      (f' := fun θ => Real.cos θ ^ 4 * Real.sin θ ^ 2)
      (a := 0) (b := Real.pi)
      (fun θ _ => by
        have h1 : HasDerivAt (fun x : ℝ => x / 16) (1 / 16 : ℝ) θ := by
          simpa using (hasDerivAt_id θ).div_const (16 : ℝ)
        have h2 : HasDerivAt (fun x : ℝ => Real.sin (2 * x) / 64) (Real.cos (2 * θ) / 32) θ := by
          have hk : HasDerivAt (fun x : ℝ => 2 * x) 2 θ := by simpa using (hasDerivAt_id θ).const_mul (2 : ℝ)
          have hcomp : HasDerivAt (fun x : ℝ => Real.sin (2 * x)) (Real.cos (2 * θ) * 2) θ :=
            (Real.hasDerivAt_sin (2 * θ)).comp θ hk
          convert hcomp.div_const (64 : ℝ) using 1; ring
        have h3 : HasDerivAt (fun x : ℝ => Real.sin (4 * x) / 64) (Real.cos (4 * θ) / 16) θ := by
          have hk : HasDerivAt (fun x : ℝ => 4 * x) 4 θ := by simpa using (hasDerivAt_id θ).const_mul (4 : ℝ)
          have hcomp : HasDerivAt (fun x : ℝ => Real.sin (4 * x)) (Real.cos (4 * θ) * 4) θ :=
            (Real.hasDerivAt_sin (4 * θ)).comp θ hk
          convert hcomp.div_const (64 : ℝ) using 1; ring
        have h4 : HasDerivAt (fun x : ℝ => Real.sin (6 * x) / 192) (Real.cos (6 * θ) / 32) θ := by
          have hk : HasDerivAt (fun x : ℝ => 6 * x) 6 θ := by simpa using (hasDerivAt_id θ).const_mul (6 : ℝ)
          have hcomp : HasDerivAt (fun x : ℝ => Real.sin (6 * x)) (Real.cos (6 * θ) * 6) θ :=
            (Real.hasDerivAt_sin (6 * θ)).comp θ hk
          convert hcomp.div_const (192 : ℝ) using 1; ring
        convert ((h1.add h2).sub h3).sub h4 using 1
        set c := Real.cos θ
        set s := Real.sin θ
        have hcs : c ^ 2 + s ^ 2 = 1 := Real.cos_sq_add_sin_sq θ
        have hc2 : Real.cos (2 * θ) = 2 * c ^ 2 - 1 := Real.cos_two_mul θ
        have hc4 : Real.cos (4 * θ) = 2 * Real.cos (2 * θ) ^ 2 - 1 := by
          rw [show 4 * θ = 2 * (2 * θ) by ring, Real.cos_two_mul]
        have hc6 : Real.cos (6 * θ) = 4 * Real.cos (2 * θ) ^ 3 - 3 * Real.cos (2 * θ) := by
          rw [show 6 * θ = 3 * (2 * θ) by ring, Real.cos_three_mul]
        rw [hc6, hc4, hc2]
        linear_combination c ^ 4 * hcs)
      (((Real.continuous_cos.pow 4).mul (Real.continuous_sin.pow 2)).intervalIntegrable _ _)
    rw [hftc, show (2 : ℝ) * 0 = 0 by ring, show (4 : ℝ) * 0 = 0 by ring,
        show (6 : ℝ) * 0 = 0 by ring, Real.sin_zero,
        show (2 : ℝ) * Real.pi = (2 : ℕ) * Real.pi by norm_num, Real.sin_nat_mul_pi,
        show (4 : ℝ) * Real.pi = (4 : ℕ) * Real.pi by norm_num, Real.sin_nat_mul_pi,
        show (6 : ℝ) * Real.pi = (6 : ℕ) * Real.pi by norm_num, Real.sin_nat_mul_pi]
    have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
    field_simp [hpi]; ring
  have hK4 : (∫ U : SUNGroup 2, (sunChar 2 U) ^ 4 ∂μ_SU2) -
      3 * (∫ U : SUNGroup 2, (sunChar 2 U) ^ 2 ∂μ_SU2) ^ 2 = -(1 / 16 : ℝ) := by
    rw [hM4, hM2]; norm_num
  exact ⟨hZ, hM1, hM2, hM3, hM4, hK4⟩

/-- **Theorem 4 (Tier A-Core — Unconditional Interacting 4D `SU(2)` Negative Kurtosis `κ₄(β) < -1/32 < 0`)**:
For EVERY lattice size `2 ≤ L`, EVERY non-degenerate plaquette `(x, μ, ν)` (`μ ≠ ν`), and EVERY
interacting coupling `0 ≤ β < 1 / (16384 * (L : ℝ)^4)`, proves **UNCONDITIONALLY** directly on
Mathlib's untruncated 4D `SU(2)` Wilson–Gibbs measure `wilsonExpect4D L (SUNGroup 2) (sunChar 2) β`
that the centered 4-point connected plaquette cumulant satisfies:
`κ₄(β) = E_β[(X_p - μ_β)⁴] - 3 * (E_β[(X_p - μ_β)²])² < -(1 / 32) < 0`
(strict interacting non-Gaussianity / quartic kurtosis witness directly on 4D `SU(2)`!). -/
theorem native_4d_su2_interacting_wilson_expect_unconditional_negative_kurtosis_4d
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L) (x : Site4D L) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (β : ℝ) (hβ : 0 ≤ β) (hβ_rad : β < 1 / (16384 * (L : ℝ) ^ 4)) :
    let X_p : GaugeField4D L (SUNGroup 2) → ℝ := fun ω => sunChar 2 (plaquetteHolonomy4D L ω x μ ν)
    let μ_β : ℝ := wilsonExpect4D L (SUNGroup 2) (sunChar 2) β X_p
    let κ4_β : ℝ :=
      wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω - μ_β) ^ 4) -
      3 * (wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω - μ_β) ^ 2)) ^ 2
    0 < wilsonPartition4D L (SUNGroup 2) (sunChar 2) β ∧
    κ4_β < -(1 / 32 : ℝ) ∧
    κ4_β ≠ 0 := by
  intro X_p μ_β κ4_β
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 2 L β 1 hβ one_pos
  have hZ : 0 < wilsonPartition4D L (SUNGroup 2) (sunChar 2) β := h265.2.2.2.2.1
  have hZ_le : wilsonPartition4D L (SUNGroup 2) (sunChar 2) β ≤ 1 := h265.2.2.2.2.2
  have hCharCont : Continuous (sunChar 2) := h265.1
  have hCharAbs : ∀ U : SUNGroup 2, |sunChar 2 U| ≤ 1 := fun U => (h265.2.2.1 U).1
  -- Step 1: 4D SU(2) plaquette Fubini marginalization at β = 0
  let μ_SU2 : Measure (SUNGroup 2) :=
    MeasureTheory.Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (SUNGroup 2))
  have : μ_SU2.IsHaarMeasure := MeasureTheory.Measure.isHaarMeasure_haarMeasure _
  have : IsProbabilityMeasure μ_SU2 :=
    ⟨by dsimp only [μ_SU2]; rw [← TopologicalSpace.PositiveCompacts.coe_top, Measure.haarMeasure_self]⟩
  have hRightInv : Measure.IsMulRightInvariant μ_SU2 := ⟨fun g => by
    let cg := Measure.haarScalarFactor (Measure.map (· * g) μ_SU2) μ_SU2
    have hMap : Measure.map (· * g) μ_SU2 = cg • μ_SU2 :=
      Measure.isMulLeftInvariant_eq_smul (Measure.map (· * g) μ_SU2) μ_SU2
    have hUniv : (Measure.map (· * g) μ_SU2) Set.univ = (cg • μ_SU2) Set.univ :=
      congrArg (fun ν => ν Set.univ) hMap
    rw [Measure.map_apply (continuous_mul_const g).measurable MeasurableSet.univ,
        Set.preimage_univ, Measure.smul_apply, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hUniv
    have hcg : cg = 1 := ENNReal.coe_eq_one.mp hUniv.symm
    rw [hMap, hcg, one_smul]⟩
  have : IsProbabilityMeasure (wilsonHaar4D L (SUNGroup 2)) :=
    ⟨by unfold wilsonHaar4D; rw [← TopologicalSpace.PositiveCompacts.coe_top, Measure.haarMeasure_self]⟩
  have hPlaqCont : Continuous (fun ω : GaugeField4D L (SUNGroup 2) => plaquetteHolonomy4D L ω x μ ν) := by
    unfold plaquetteHolonomy4D
    exact (((continuous_apply (x, μ)).mul (continuous_apply (shiftSite4D L x μ, ν))).mul
      (continuous_apply (shiftSite4D L x ν, μ)).inv).mul (continuous_apply (x, ν)).inv
  have hMarg : ∀ (F : SUNGroup 2 → ℝ), Continuous F →
      wilsonExpect4D L (SUNGroup 2) (sunChar 2) 0 (fun ω => F (plaquetteHolonomy4D L ω x μ ν)) =
        ∫ U : SUNGroup 2, F U ∂μ_SU2 := by
    intro F hF_cont
    have hE0 : wilsonExpect4D L (SUNGroup 2) (sunChar 2) 0
        (fun ω => F (plaquetteHolonomy4D L ω x μ ν)) =
        ∫ ω : GaugeField4D L (SUNGroup 2), F (plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 2)) := by
      unfold wilsonExpect4D wilsonPartition4D wilsonBoltzmannWeight4D wilsonAction4D
      simp only [zero_mul, neg_zero, Real.exp_zero, mul_one, MeasureTheory.integral_const,
        smul_eq_mul, Measure.real, measure_univ, ENNReal.toReal_one, div_one]
    rw [hE0]
    -- Distinctness of edge (x, μ) from the other 3 edges of the plaquette (2 ≤ L, μ ≠ ν)
    have hShift_ne : ∀ (α : Fin 4), shiftSite4D L x α ≠ x := by
      have hStepNe : ∀ i : Fin L, (⟨(i.val + 1) % L, Nat.mod_lt _ (NeZero.pos L)⟩ : Fin L) ≠ i := by
        intro i hEq
        have hval : (i.val + 1) % L = i.val := congrArg Fin.val hEq
        by_cases hlt : i.val + 1 < L
        · rw [Nat.mod_eq_of_lt hlt] at hval; omega
        · have heqL : i.val + 1 = L := by omega
          rw [heqL, Nat.mod_self] at hval
          omega
      intro α; fin_cases α <;> intro hEq
      · exact hStepNe x.1 (congrArg Prod.fst hEq)
      · exact hStepNe x.2.1 (congrArg (fun s => s.2.1) hEq)
      · exact hStepNe x.2.2.1 (congrArg (fun s => s.2.2.1) hEq)
      · exact hStepNe x.2.2.2 (congrArg (fun s => s.2.2.2) hEq)
    have he12 : (shiftSite4D L x μ, ν) ≠ (x, μ) := fun h => hμν (congr_arg Prod.snd h).symm
    have he13 : (shiftSite4D L x ν, μ) ≠ (x, μ) := fun h => hShift_ne ν (congr_arg Prod.fst h)
    have he14 : (x, ν) ≠ (x, μ) := fun h => hμν (congr_arg Prod.snd h).symm
    have hTrans : ∀ (g : SUNGroup 2) (ω : GaugeField4D L (SUNGroup 2)),
        plaquetteHolonomy4D L (Function.update (1 : GaugeField4D L (SUNGroup 2)) (x, μ) g * ω) x μ ν =
          g * plaquetteHolonomy4D L ω x μ ν := by
      intro g ω
      unfold plaquetteHolonomy4D
      simp only [Pi.mul_apply, Function.update_self, Function.update_of_ne he12,
        Function.update_of_ne he13, Function.update_of_ne he14, Pi.one_apply, one_mul, mul_assoc]
    have hLeftInv : ∀ g : SUNGroup 2,
        (∫ ω : GaugeField4D L (SUNGroup 2),
          F (plaquetteHolonomy4D L (Function.update (1 : GaugeField4D L (SUNGroup 2)) (x, μ) g * ω) x μ ν)
          ∂(wilsonHaar4D L (SUNGroup 2))) =
        ∫ ω : GaugeField4D L (SUNGroup 2), F (plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 2)) := by
      intro g
      have hMul : Measure.IsMulLeftInvariant (wilsonHaar4D L (SUNGroup 2)) := by
        unfold wilsonHaar4D; infer_instance
      exact MeasureTheory.integral_mul_left_eq_self (μ := wilsonHaar4D L (SUNGroup 2))
        (fun ω => F (plaquetteHolonomy4D L ω x μ ν))
        (Function.update (1 : GaugeField4D L (SUNGroup 2)) (x, μ) g)
    have hFubInt : Integrable
        (Function.uncurry (fun (g : SUNGroup 2) (ω : GaugeField4D L (SUNGroup 2)) =>
          F (g * plaquetteHolonomy4D L ω x μ ν)))
        (μ_SU2.prod (wilsonHaar4D L (SUNGroup 2))) :=
      (hF_cont.comp (continuous_fst.mul (hPlaqCont.comp continuous_snd))).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hLHS : (∫ g : SUNGroup 2, ∫ ω : GaugeField4D L (SUNGroup 2),
          F (g * plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 2)) ∂μ_SU2) =
        ∫ ω : GaugeField4D L (SUNGroup 2), F (plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 2)) := by
      have hInner : ∀ g : SUNGroup 2,
          (∫ ω : GaugeField4D L (SUNGroup 2), F (g * plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 2))) =
          ∫ ω : GaugeField4D L (SUNGroup 2), F (plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 2)) := by
        intro g; simp_rw [← hTrans g]; exact hLeftInv g
      simp_rw [hInner]
      rw [MeasureTheory.integral_const, smul_eq_mul]; simp [Measure.real, measure_univ]
    have hRHS : (∫ ω : GaugeField4D L (SUNGroup 2), ∫ g : SUNGroup 2,
          F (g * plaquetteHolonomy4D L ω x μ ν) ∂μ_SU2 ∂(wilsonHaar4D L (SUNGroup 2))) =
        ∫ U : SUNGroup 2, F U ∂μ_SU2 := by
      have hInner : ∀ ω : GaugeField4D L (SUNGroup 2),
          (∫ g : SUNGroup 2, F (g * plaquetteHolonomy4D L ω x μ ν) ∂μ_SU2) =
          ∫ U : SUNGroup 2, F U ∂μ_SU2 := fun ω =>
        MeasureTheory.integral_mul_right_eq_self (μ := μ_SU2) F (plaquetteHolonomy4D L ω x μ ν)
      simp_rw [hInner]
      rw [MeasureTheory.integral_const, smul_eq_mul]; simp [Measure.real, measure_univ]
    rw [← hLHS, MeasureTheory.integral_integral_swap hFubInt, hRHS]
  -- Step 2: Exact β = 0 moments via Theorem 3
  have hT3 := su2_haar_exact_moments_and_negative_fourth_cumulant_4d L β hβ
  have hE0_1 : wilsonExpect4D L (SUNGroup 2) (sunChar 2) 0 X_p = 0 := by
    simpa [X_p] using (hMarg (sunChar 2) hCharCont).trans hT3.2.1
  have hE0_2 : wilsonExpect4D L (SUNGroup 2) (sunChar 2) 0 (fun ω => X_p ω ^ 2) = (1 / 4 : ℝ) := by
    simpa [X_p] using (hMarg (fun U => (sunChar 2 U) ^ 2) (hCharCont.pow 2)).trans hT3.2.2.1
  have hE0_3 : wilsonExpect4D L (SUNGroup 2) (sunChar 2) 0 (fun ω => X_p ω ^ 3) = 0 := by
    simpa [X_p] using (hMarg (fun U => (sunChar 2 U) ^ 3) (hCharCont.pow 3)).trans hT3.2.2.2.1
  have hE0_4 : wilsonExpect4D L (SUNGroup 2) (sunChar 2) 0 (fun ω => X_p ω ^ 4) = (1 / 8 : ℝ) := by
    simpa [X_p] using (hMarg (fun U => (sunChar 2 U) ^ 4) (hCharCont.pow 4)).trans hT3.2.2.2.2.1
  -- Step 3: Explicit 128 L⁴ β Lipschitz perturbation bound on wilsonExpect4D L (SUNGroup 2)
  set M_L : ℝ := 32 * (L : ℝ) ^ 4 with hML_def
  have hL_pos : (0 : ℝ) < (L : ℝ) := by exact_mod_cast (lt_of_lt_of_le (by norm_num : 0 < 2) hL2)
  set ε : ℝ := M_L * β with hε_def
  have hε_nn : 0 ≤ ε := by rw [hε_def, hML_def]; positivity
  have hε_lt : ε < (1 / 512 : ℝ) := by
    rw [hε_def, hML_def]
    have hmul := mul_lt_mul_of_pos_left hβ_rad (by positivity : 0 < 32 * (L : ℝ) ^ 4)
    have hrhs : 32 * (L : ℝ) ^ 4 * (1 / (16384 * (L : ℝ) ^ 4)) = 1 / 512 := by
      have hL4ne : (L : ℝ) ^ 4 ≠ 0 := pow_ne_zero 4 (ne_of_gt hL_pos)
      field_simp [hL4ne]; norm_num
    linarith
  have hε_half : ε ≤ 1 / 2 := by linarith
  have hDefectBounds : ∀ ω : GaugeField4D L (SUNGroup 2),
      0 ≤ wilsonBaseDefect4D L (sunChar 2) ω ∧ wilsonBaseDefect4D L (sunChar 2) ω ≤ M_L := by
    intro ω
    unfold wilsonBaseDefect4D
    constructor
    · apply Finset.sum_nonneg; intro y _
      apply Finset.sum_nonneg; intro a _
      apply Finset.sum_nonneg; intro b _
      have hbnd := (abs_le.mp (hCharAbs (plaquetteHolonomy4D L ω y a b))).2
      linarith
    · calc ∑ y : Site4D L, ∑ a : Fin 4, ∑ b : Fin 4, (1 - sunChar 2 (plaquetteHolonomy4D L ω y a b))
          ≤ ∑ _y : Site4D L, ∑ _a : Fin 4, ∑ _b : Fin 4, (2 : ℝ) := by
            apply Finset.sum_le_sum; intro y _
            apply Finset.sum_le_sum; intro a _
            apply Finset.sum_le_sum; intro b _
            have hbnd := (abs_le.mp (hCharAbs (plaquetteHolonomy4D L ω y a b))).1
            linarith
        _ = M_L := by
            simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
              Fintype.card_prod, Nat.cast_mul, Nat.cast_ofNat]
            rw [hML_def]; ring
  have hw_diff : ∀ ω : GaugeField4D L (SUNGroup 2),
      0 ≤ 1 - wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω ∧
      1 - wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω ≤ ε := by
    intro ω
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    have hD0 := (hDefectBounds ω).1
    have hDM := (hDefectBounds ω).2
    have h1 := Real.add_one_le_exp (-(β * wilsonBaseDefect4D L (sunChar 2) ω))
    have h2 : Real.exp (-(β * wilsonBaseDefect4D L (sunChar 2) ω)) ≤ 1 :=
      Real.exp_le_one_iff.mpr (by nlinarith)
    constructor
    · linarith
    · rw [hε_def]; nlinarith
  have hw_cont : Continuous (wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β) := by
    unfold wilsonBoltzmannWeight4D wilsonAction4D wilsonBaseDefect4D
    refine Real.continuous_exp.comp (continuous_const.mul ?_).neg
    refine continuous_finsetSum _ fun y _ => continuous_finsetSum _ fun a _ =>
      continuous_finsetSum _ fun b _ => continuous_const.sub (hCharCont.comp ?_)
    unfold plaquetteHolonomy4D
    exact (((continuous_apply (y, a)).mul (continuous_apply (shiftSite4D L y a, b))).mul
      (continuous_apply (shiftSite4D L y b, a)).inv).mul (continuous_apply (y, b)).inv
  have hw_int : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β) (wilsonHaar4D L (SUNGroup 2)) :=
    hw_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h1_int : (∫ _ : GaugeField4D L (SUNGroup 2), (1 : ℝ) ∂(wilsonHaar4D L (SUNGroup 2))) = 1 := by
    rw [MeasureTheory.integral_const, smul_eq_mul]; simp [Measure.real, measure_univ]
  have hZ_lo : 1 - ε ≤ wilsonPartition4D L (SUNGroup 2) (sunChar 2) β := by
    unfold wilsonPartition4D
    have h1 : (∫ _ : GaugeField4D L (SUNGroup 2), (1 - ε) ∂(wilsonHaar4D L (SUNGroup 2))) ≤
        ∫ ω : GaugeField4D L (SUNGroup 2), wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω
          ∂(wilsonHaar4D L (SUNGroup 2)) :=
      MeasureTheory.integral_mono (integrable_const _) hw_int (fun ω => by linarith [(hw_diff ω).2])
    rw [MeasureTheory.integral_const, smul_eq_mul] at h1
    simpa [Measure.real, measure_univ] using h1
  have hZ_pos : (1 / 2 : ℝ) ≤ wilsonPartition4D L (SUNGroup 2) (sunChar 2) β := by linarith
  have hPerturb : ∀ (F : GaugeField4D L (SUNGroup 2) → ℝ), Continuous F → (∀ ω, |F ω| ≤ 1) →
      |wilsonExpect4D L (SUNGroup 2) (sunChar 2) β F - wilsonExpect4D L (SUNGroup 2) (sunChar 2) 0 F| ≤ 4 * ε := by
    intro F hF_cont hF_bd
    have hF_int : Integrable F (wilsonHaar4D L (SUNGroup 2)) :=
      hF_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hFw_int : Integrable (fun ω => F ω * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω)
        (wilsonHaar4D L (SUNGroup 2)) :=
      (hF_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hE0_eq : wilsonExpect4D L (SUNGroup 2) (sunChar 2) 0 F =
        ∫ ω, F ω ∂(wilsonHaar4D L (SUNGroup 2)) := by
      unfold wilsonExpect4D wilsonPartition4D wilsonBoltzmannWeight4D wilsonAction4D
      simp only [zero_mul, neg_zero, Real.exp_zero, mul_one, h1_int, div_one]
    have hE0_abs : |∫ ω, F ω ∂(wilsonHaar4D L (SUNGroup 2))| ≤ 1 := by
      calc |∫ ω, F ω ∂(wilsonHaar4D L (SUNGroup 2))|
          ≤ ∫ ω, |F ω| ∂(wilsonHaar4D L (SUNGroup 2)) := MeasureTheory.abs_integral_le_integral_abs
        _ ≤ ∫ _ : GaugeField4D L (SUNGroup 2), (1 : ℝ) ∂(wilsonHaar4D L (SUNGroup 2)) :=
            MeasureTheory.integral_mono hF_int.abs (integrable_const 1) hF_bd
        _ = 1 := h1_int
    have hNum_diff :
        |(∫ ω, F ω * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω ∂(wilsonHaar4D L (SUNGroup 2))) -
         (∫ ω, F ω ∂(wilsonHaar4D L (SUNGroup 2)))| ≤ ε := by
      rw [← MeasureTheory.integral_sub hFw_int hF_int]
      calc |∫ ω, (F ω * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω - F ω) ∂(wilsonHaar4D L (SUNGroup 2))|
          ≤ ∫ ω, |F ω * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω - F ω| ∂(wilsonHaar4D L (SUNGroup 2)) :=
            MeasureTheory.abs_integral_le_integral_abs
        _ ≤ ∫ _ : GaugeField4D L (SUNGroup 2), ε ∂(wilsonHaar4D L (SUNGroup 2)) := by
            apply MeasureTheory.integral_mono (hFw_int.sub hF_int).abs (integrable_const ε)
            intro ω
            change |F ω * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω - F ω| ≤ ε
            have hfac : F ω * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω - F ω =
                -F ω * (1 - wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω) := by ring
            rw [hfac, abs_mul, abs_neg, abs_of_nonneg (hw_diff ω).1]
            have h1 := mul_le_mul_of_nonneg_right (hF_bd ω) (hw_diff ω).1
            linarith [(hw_diff ω).2]
        _ = ε := by rw [MeasureTheory.integral_const, smul_eq_mul]; simp [Measure.real, measure_univ]
    rw [hE0_eq]
    unfold wilsonExpect4D
    set Z := wilsonPartition4D L (SUNGroup 2) (sunChar 2) β
    set I_β := ∫ ω, F ω * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω ∂(wilsonHaar4D L (SUNGroup 2))
    set I_0 := ∫ ω, F ω ∂(wilsonHaar4D L (SUNGroup 2))
    have hfrac : I_β / Z - I_0 = ((I_β - I_0) + (1 - Z) * I_0) / Z := by
      field_simp [ne_of_gt hZ]; ring
    rw [hfrac, abs_div, abs_of_pos hZ, div_le_iff₀ hZ]
    have h1mZ_nn : 0 ≤ 1 - Z := by linarith
    have htri : |(I_β - I_0) + (1 - Z) * I_0| ≤ |I_β - I_0| + (1 - Z) * |I_0| := by
      calc |(I_β - I_0) + (1 - Z) * I_0|
          ≤ |I_β - I_0| + |(1 - Z) * I_0| := abs_add_le _ _
        _ = |I_β - I_0| + (1 - Z) * |I_0| := by rw [abs_mul, abs_of_nonneg h1mZ_nn]
    have hprod_le : (1 - Z) * |I_0| ≤ ε := by
      have := mul_le_mul_of_nonneg_left hE0_abs h1mZ_nn; linarith
    nlinarith
  -- Step 4: Expand κ₄(β) = m₄ - 3 m₂² - 4 m₁ m₃ + 12 m₁² m₂ - 6 m₁⁴ and close < -1/32
  have hX_cont : Continuous X_p := hCharCont.comp hPlaqCont
  have hX_bd : ∀ ω, |X_p ω| ≤ 1 := fun ω => hCharAbs (plaquetteHolonomy4D L ω x μ ν)
  have hX2_bd : ∀ ω, |X_p ω ^ 2| ≤ 1 := fun ω => by rw [abs_pow]; nlinarith [hX_bd ω, abs_nonneg (X_p ω)]
  have hX3_bd : ∀ ω, |X_p ω ^ 3| ≤ 1 := fun ω => by rw [abs_pow]; nlinarith [hX_bd ω, abs_nonneg (X_p ω), sq_nonneg |X_p ω|]
  have hX4_bd : ∀ ω, |X_p ω ^ 4| ≤ 1 := fun ω => by
    rw [abs_pow]
    have h1 := hX_bd ω; have h0 := abs_nonneg (X_p ω)
    have h2 : |X_p ω| ^ 2 ≤ 1 := by nlinarith
    nlinarith [sq_nonneg (|X_p ω| ^ 2)]
  set m₁ := wilsonExpect4D L (SUNGroup 2) (sunChar 2) β X_p
  set m₂ := wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => X_p ω ^ 2)
  set m₃ := wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => X_p ω ^ 3)
  set m₄ := wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => X_p ω ^ 4)
  have hm1_bd : |m₁| ≤ 4 * ε := by
    have h := hPerturb X_p hX_cont hX_bd; rw [hE0_1, sub_zero] at h; exact h
  have hm2_bd : |m₂ - 1 / 4| ≤ 4 * ε := by
    have h := hPerturb (fun ω => X_p ω ^ 2) (hX_cont.pow 2) hX2_bd; rw [hE0_2] at h; exact h
  have hm3_bd : |m₃| ≤ 4 * ε := by
    have h := hPerturb (fun ω => X_p ω ^ 3) (hX_cont.pow 3) hX3_bd; rw [hE0_3, sub_zero] at h; exact h
  have hm4_bd : |m₄ - 1 / 8| ≤ 4 * ε := by
    have h := hPerturb (fun ω => X_p ω ^ 4) (hX_cont.pow 4) hX4_bd; rw [hE0_4] at h; exact h
  -- Linearity of wilsonExpect4D on polynomials of X_p
  have hwE_const : ∀ c : ℝ, wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun _ => c) = c := by
    intro c; unfold wilsonExpect4D
    rw [MeasureTheory.integral_const_mul]
    change c * wilsonPartition4D L (SUNGroup 2) (sunChar 2) β / wilsonPartition4D L (SUNGroup 2) (sunChar 2) β = c
    exact mul_div_cancel_right₀ c (ne_of_gt hZ)
  have hwE_add : ∀ (f g : GaugeField4D L (SUNGroup 2) → ℝ), Continuous f → Continuous g →
      wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => f ω + g ω) =
        wilsonExpect4D L (SUNGroup 2) (sunChar 2) β f + wilsonExpect4D L (SUNGroup 2) (sunChar 2) β g := by
    intro f g hf hg; unfold wilsonExpect4D
    have hif : Integrable (fun ω => f ω * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω) (wilsonHaar4D L (SUNGroup 2)) :=
      (hf.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hig : Integrable (fun ω => g ω * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω) (wilsonHaar4D L (SUNGroup 2)) :=
      (hg.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hsp : (fun ω => (f ω + g ω) * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω) =
        (fun ω => f ω * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω +
                  g ω * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω) := by
      funext ω; ring
    rw [hsp, MeasureTheory.integral_add hif hig, add_div]
  have hwE_smul : ∀ (c : ℝ) (f : GaugeField4D L (SUNGroup 2) → ℝ),
      wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => c * f ω) =
        c * wilsonExpect4D L (SUNGroup 2) (sunChar 2) β f := by
    intro c f; unfold wilsonExpect4D
    have hsp : (fun ω => (c * f ω) * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω) =
        (fun ω => c * (f ω * wilsonBoltzmannWeight4D L (SUNGroup 2) (sunChar 2) β ω)) := by
      funext ω; ring
    rw [hsp, MeasureTheory.integral_const_mul, mul_div_assoc]
  have hX2_cont : Continuous (fun ω => X_p ω ^ 2) := hX_cont.pow 2
  have hX3_cont : Continuous (fun ω => X_p ω ^ 3) := hX_cont.pow 3
  have hX4_cont : Continuous (fun ω => X_p ω ^ 4) := hX_cont.pow 4
  have hC2_eq : wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω - μ_β) ^ 2) =
      m₂ - m₁ ^ 2 := by
    have hpoly : (fun ω => (X_p ω - μ_β) ^ 2) =
        (fun ω => X_p ω ^ 2 + ((-2 * μ_β) * X_p ω + μ_β ^ 2)) := by funext ω; ring
    have hc_lin : Continuous (fun ω => (-2 * μ_β) * X_p ω) := continuous_const.mul hX_cont
    have hc_tail : Continuous (fun ω => (-2 * μ_β) * X_p ω + μ_β ^ 2) := hc_lin.add continuous_const
    rw [hpoly, hwE_add _ _ hX2_cont hc_tail, hwE_add _ _ hc_lin continuous_const,
        hwE_smul, hwE_const]
    change m₂ + (-2 * m₁ * m₁ + m₁ ^ 2) = m₂ - m₁ ^ 2
    ring
  have hC4_eq : wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω - μ_β) ^ 4) =
      m₄ - 4 * m₁ * m₃ + 6 * m₁ ^ 2 * m₂ - 3 * m₁ ^ 4 := by
    have hpoly : (fun ω => (X_p ω - μ_β) ^ 4) =
        (fun ω => X_p ω ^ 4 + ((-4 * μ_β) * (X_p ω ^ 3) +
          ((6 * μ_β ^ 2) * (X_p ω ^ 2) + ((-4 * μ_β ^ 3) * X_p ω + μ_β ^ 4)))) := by
      funext ω; ring
    have hc_1a : Continuous (fun ω => (-4 * μ_β ^ 3) * X_p ω) := continuous_const.mul hX_cont
    have hc1 : Continuous (fun ω => (-4 * μ_β ^ 3) * X_p ω + μ_β ^ 4) := hc_1a.add continuous_const
    have hc_2a : Continuous (fun ω => (6 * μ_β ^ 2) * (X_p ω ^ 2)) := continuous_const.mul hX2_cont
    have hc2 : Continuous (fun ω => (6 * μ_β ^ 2) * (X_p ω ^ 2) + ((-4 * μ_β ^ 3) * X_p ω + μ_β ^ 4)) := hc_2a.add hc1
    have hc_3a : Continuous (fun ω => (-4 * μ_β) * (X_p ω ^ 3)) := continuous_const.mul hX3_cont
    have hc3 : Continuous (fun ω => (-4 * μ_β) * (X_p ω ^ 3) +
        ((6 * μ_β ^ 2) * (X_p ω ^ 2) + ((-4 * μ_β ^ 3) * X_p ω + μ_β ^ 4))) := hc_3a.add hc2
    rw [hpoly,
        hwE_add _ _ hX4_cont hc3,
        hwE_add _ _ hc_3a hc2,
        hwE_add _ _ hc_2a hc1,
        hwE_add _ _ hc_1a continuous_const,
        hwE_smul, hwE_smul, hwE_smul, hwE_const]
    change m₄ + (-4 * m₁ * m₃ + (6 * m₁ ^ 2 * m₂ + (-4 * m₁ ^ 3 * m₁ + m₁ ^ 4))) =
      m₄ - 4 * m₁ * m₃ + 6 * m₁ ^ 2 * m₂ - 3 * m₁ ^ 4
    ring
  have hK4_eq : κ4_β = m₄ - 3 * m₂ ^ 2 - 4 * m₁ * m₃ + 12 * m₁ ^ 2 * m₂ - 6 * m₁ ^ 4 := by
    dsimp only [κ4_β]; rw [hC4_eq, hC2_eq]; ring
  have hm1_le : -4 * ε ≤ m₁ ∧ m₁ ≤ 4 * ε := by
    have := abs_le.mp hm1_bd; constructor <;> linarith
  have hm2_le : 1 / 4 - 4 * ε ≤ m₂ ∧ m₂ ≤ 1 / 4 + 4 * ε := by
    have := abs_le.mp hm2_bd; constructor <;> linarith
  have hm3_le : -4 * ε ≤ m₃ ∧ m₃ ≤ 4 * ε := by
    have := abs_le.mp hm3_bd; constructor <;> linarith
  have hm4_le : 1 / 8 - 4 * ε ≤ m₄ ∧ m₄ ≤ 1 / 8 + 4 * ε := by
    have := abs_le.mp hm4_bd; constructor <;> linarith
  have hprod13 : -(16 * ε ^ 2) ≤ m₁ * m₃ ∧ m₁ * m₃ ≤ 16 * ε ^ 2 := by
    have h1 := mul_le_mul hm1_bd hm3_bd (abs_nonneg _) (by positivity)
    rw [← abs_mul] at h1
    have h2 := abs_le.mp h1
    constructor <;> nlinarith
  have hm1_sq : m₁ ^ 2 ≤ 16 * ε ^ 2 := by nlinarith [hm1_le.1, hm1_le.2]
  have hm2_le1 : m₂ ≤ 1 := by linarith [hm2_le.2, hε_lt]
  have hm2_nn : 0 ≤ m₂ := by linarith [hm2_le.1, hε_lt]
  have hm2_sq_lo : (1 / 4 - 4 * ε) ^ 2 ≤ m₂ ^ 2 := by
    have hlo : 0 ≤ 1 / 4 - 4 * ε := by linarith [hε_lt]
    nlinarith [hm2_le.1]
  have hK4_lt : κ4_β < -(1 / 32 : ℝ) := by
    rw [hK4_eq]
    have hterm12 : m₁ ^ 2 * m₂ ≤ 16 * ε ^ 2 := by nlinarith [sq_nonneg m₁]
    nlinarith [hm4_le.2, hm2_sq_lo, hprod13.1, hterm12, sq_nonneg (m₁ ^ 2), sq_nonneg ε, hε_lt, hε_nn]
  exact ⟨hZ, hK4_lt, ne_of_lt (lt_trans hK4_lt (by norm_num))⟩

/-- **Theorem 5 (Tier A-Core — Milestone F38 Capstone: Unconditional `SU(2)` Weyl Pushforward, Interacting `κ₄(β) < 0`, & Rule-3 Epistemic Lock)**:
Unites Theorems 1–4 directly on Mathlib's `haarMeasure (⊤ : PositiveCompacts (SUNGroup 2))` and
`wilsonExpect4D L (SUNGroup 2) (sunChar 2) β`, anchored to `wilsonPartition4D L (SUNGroup 3)` and
the Rule-3 epistemic lock `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f38_unconditional_su2_weyl_pushforward_and_kurtosis_capstone_4d
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L) (x : Site4D L) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (β : ℝ) (hβ : 0 ≤ β) (hβ_rad : β < 1 / (16384 * (L : ℝ) ^ 4)) :
    let μ_SU2 : Measure (SUNGroup 2) :=
      MeasureTheory.Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts (SUNGroup 2))
    let X_p : GaugeField4D L (SUNGroup 2) → ℝ := fun ω => sunChar 2 (plaquetteHolonomy4D L ω x μ ν)
    let μ_β : ℝ := wilsonExpect4D L (SUNGroup 2) (sunChar 2) β X_p
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    0 < wilsonPartition4D L (SUNGroup 2) (sunChar 2) β ∧
    (∀ f : ℝ → ℝ, Continuous f →
      (∫ U : SUNGroup 2, f (sunChar 2 U) ∂μ_SU2) =
        (2 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, f (Real.cos θ) * Real.sin θ ^ 2) ∧
    ((∫ U : SUNGroup 2, (sunChar 2 U) ^ 4 ∂μ_SU2) -
      3 * (∫ U : SUNGroup 2, (sunChar 2 U) ^ 2 ∂μ_SU2) ^ 2 = -(1 / 16 : ℝ)) ∧
    (wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω - μ_β) ^ 4) -
      3 * (wilsonExpect4D L (SUNGroup 2) (sunChar 2) β (fun ω => (X_p ω - μ_β) ^ 2)) ^ 2 < -(1 / 32 : ℝ)) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  intro μ_SU2 X_p μ_β
  have hZ3 : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have hT3 := su2_haar_exact_moments_and_negative_fourth_cumulant_4d L β hβ
  have hT4 := native_4d_su2_interacting_wilson_expect_unconditional_negative_kurtosis_4d
    L hL2 x μ ν hμν β hβ hβ_rad
  have hLock : WitnessBoundSUN3Tier2HorizonLock true false false :=
    (milestone_f37_unconditional_native_su3_interacting_nongaussianity_capstone_4d
      L hL2 x μ ν hμν 0 le_rfl (by
        have hL_pos : (0 : ℝ) < (L : ℝ) := by exact_mod_cast (lt_of_lt_of_le (by norm_num : 0 < 2) hL2)
        positivity)).2.2.2.2
  exact ⟨hZ3, hT4.1,
    fun f hf => (su2_unconditional_weyl_integration_pushforward_4d L β hβ f hf).2,
    hT3.2.2.2.2.2, hT4.2.1, hLock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF38UnconditionalSU2WeylPushforwardAndInteractingKurtosisBridge

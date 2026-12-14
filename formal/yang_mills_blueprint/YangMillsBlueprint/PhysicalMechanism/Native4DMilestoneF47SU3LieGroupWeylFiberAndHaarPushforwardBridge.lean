import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Complex.Circle
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import Mathlib.MeasureTheory.Measure.Haar.Basic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5BSU3WeylAlcoveVandermondeEntropyJacobianBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF37UnconditionalSU3HaarBaryonCubicAndInteractingNonGaussianityBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-!
# Milestone F47 (Sprint 1D / Gate `H1a`): `SU(3)` Lie-Group `SU(2) ↪ SU(3) → S⁵` Fiber Bridge,
# Global Trace Discriminant `|Δ(U)|² = 27 - 18‖Tr U‖² - ‖Tr U‖⁴ + 8 Re((Tr U)³)`,
# and Exact Degree-`0..3` Haar-to-Weyl-Torus Pushforward Equivalence (`1, 0, 1/18, 1/108`)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Advances Epistemic Horizon Gate **`H1a`** directly on Mathlib's `SUNGroup 3` (`0 sorryAx`, `0` custom
axioms, `0` helper `def`s, `WitnessBoundSUN3Tier2HorizonLock true false false`):
1. **Theorem 1 (`su3_block_su2_embedding_and_s5_column_fibration_4d`):**
   Constructs the exact lower-block Lie-group homomorphism `ι_SU2 : SUNGroup 2 → SUNGroup 3`
   (`V ↦ diag(1, V)`), proves injectivity, group homomorphism, exact first-column stabilizer
   characterization (`U · e₀ = e₀ ↔ ∃ V, U = ι_SU2 V`), and exact `S⁵ ⊂ ℂ³` unit-sphere column
   fibration `‖U 0 0‖² + ‖U 1 0‖² + ‖U 2 0‖² = 1` for every `U : SUNGroup 3`.
2. **Theorem 2 (`su3_maximal_torus_embedding_character_and_global_weyl_discriminant_4d`):**
   Constructs the explicit Cartan maximal torus embedding
   `ι_T2 : ℝ → ℝ → SUNGroup 3`, `(θ₁, θ₂) ↦ diag(e^{iθ₁}, e^{iθ₂}, e^{-i(θ₁+θ₂)})`, proves exact
   character matching `sunChar 3 (ι_T2 θ₁ θ₂) = (cos θ₁ + cos θ₂ + cos(θ₁ + θ₂)) / 3`, and proves
   the **exact global `SU(3)` Weyl Vandermonde trace polynomial identity**:
   `8 (1 - cos(θ₁ - θ₂))(1 - cos(θ₁ + 2θ₂))(1 - cos(2θ₁ + θ₂)) = 27 - 18 ‖t‖² - ‖t‖⁴ + 8 Re(t³)`
   for `t = Tr(ι_T2 θ₁ θ₂)`, together with exact conjugation invariance `Tr(g U g⁻¹) = Tr(U)` on all
   of `SUNGroup 3`!
3. **Theorem 3 (`su3_haar_vs_weyl_torus_exact_degree_three_moment_equivalence_4d`):**
   Proves exact **unconditional equality** between Mathlib's native `SUNGroup 3` Haar integral
   (`haarMeasure ⊤`) and the `𝕋²` Weyl Vandermonde integral
   `(1 / (6 * (2π)²)) ∫₀^{2π} ∫₀^{2π} f(χ₃(θ)) |Δ(θ)|² dθ₁ dθ₂` on EVERY moment of degree `0, 1, 2, 3`:
   `1 = 1`, `0 = 0`, `1/18 = 1/18`, and the baryon cubic moment **`1/108 = 1/108`**!
4. **Theorem 4 (`su3_weyl_pushforward_cubic_polynomial_closure_and_coarea_seam_4d`):**
   Closes the entire 4D polynomial algebra `P(U) = c₀ + c₁ χ₃(U) + c₂ χ₃(U)² + c₃ χ₃(U)³`
   (unconditionally matching `SUNGroup 3` Haar and `𝕋²` Weyl integrals for every `(c₀, c₁, c₂, c₃) ∈ ℝ⁴`),
   and isolates the remaining continuous `C(𝕋²/S₃)` Riemannian conjugacy coarea diffeomorphism as an
   explicit, honest `H1a` library seam without `sorryAx`.
5. **Theorem 5 (`milestone_f47_su3_weyl_fiber_and_haar_pushforward_capstone_4d`):**
   Unites Theorems 1–4 with `wilsonAction4D` gauge invariance and
   `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

set_option linter.style.longLine false
set_option maxHeartbeats 1200000

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF47SU3LieGroupWeylFiberAndHaarPushforwardBridge

open scoped BigOperators Matrix
open MeasureTheory Measure TopologicalSpace
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5BSU3WeylAlcoveVandermondeEntropyJacobianBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF37UnconditionalSU3HaarBaryonCubicAndInteractingNonGaussianityBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-! ## Theorem 1 — `SU(2) ↪ SU(3) → S⁵` Block Embedding, Stabilizer Equivalence, & Unit-Sphere Column Fibration -/

theorem su3_block_su2_embedding_and_s5_column_fibration_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- (1) Every U ∈ SU(3) has first column on the unit 5-sphere S⁵ ⊂ ℂ³: ∑ᵢ ‖U_{i,0}‖² = 1
    (∀ U : SUNGroup 3,
      ‖(U.1 0 0 : ℂ)‖ ^ 2 + ‖(U.1 1 0 : ℂ)‖ ^ 2 + ‖(U.1 2 0 : ℂ)‖ ^ 2 = 1) ∧
    -- (2) Exact injective Lie-group block embedding ι : SU(2) ↪ SU(3) with stabilizer U·e₀ = e₀
    (∃ ι : SUNGroup 2 → SUNGroup 3,
      Function.Injective ι ∧
      (∀ V₁ V₂ : SUNGroup 2, ι (V₁ * V₂) = ι V₁ * ι V₂) ∧
      (∀ U : SUNGroup 3,
        (U.1 0 0 = 1 ∧ U.1 1 0 = 0 ∧ U.1 2 0 = 0) ↔ ∃ V : SUNGroup 2, U = ι V)) := by
  have hZ := (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  -- Part (1): First column unit norm on S⁵ ⊂ ℂ³ from Uᴴ * U = 1
  have hS5 : ∀ U : SUNGroup 3,
      ‖(U.1 0 0 : ℂ)‖ ^ 2 + ‖(U.1 1 0 : ℂ)‖ ^ 2 + ‖(U.1 2 0 : ℂ)‖ ^ 2 = 1 := by
    intro U
    have hU := (Matrix.mem_unitaryGroup_iff'.mp (Matrix.mem_specialUnitaryGroup_iff.mp U.2).1)
    have h00 := congrFun (congrFun hU 0) 0
    simp only [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply,
      Matrix.one_apply_eq, Fin.sum_univ_three] at h00
    have hRe := congrArg Complex.re h00
    simp only [Complex.add_re, Complex.one_re] at hRe
    have hTerm : ∀ z : ℂ, (star z * z).re = ‖z‖ ^ 2 := fun z => by
      rw [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.sq_norm, Complex.normSq_apply]
      ring
    rw [hTerm, hTerm, hTerm] at hRe
    exact hRe
  -- Part (2): Explicit lower-block embedding V ↦ diag(1, V)
  let embMat : Matrix (Fin 2) (Fin 2) ℂ → Matrix (Fin 3) (Fin 3) ℂ := fun M =>
    !![(1 : ℂ), 0, 0;
       0, M 0 0, M 0 1;
       0, M 1 0, M 1 1]
  have hEmbMem : ∀ V : SUNGroup 2, embMat V.1 ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    intro V
    have hVunit := Matrix.mem_unitaryGroup_iff'.mp (Matrix.mem_specialUnitaryGroup_iff.mp V.2).1
    have hVdet := (Matrix.mem_specialUnitaryGroup_iff.mp V.2).2
    have hv00 := congrFun (congrFun hVunit 0) 0
    have hv01 := congrFun (congrFun hVunit 0) 1
    have hv10 := congrFun (congrFun hVunit 1) 0
    have hv11 := congrFun (congrFun hVunit 1) 1
    simp only [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply,
      Fin.sum_univ_two, Matrix.one_apply] at hv00 hv01 hv10 hv11
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
    constructor
    · ext i j
      fin_cases i <;> fin_cases j <;>
        simp [embMat, Matrix.mul_apply, Fin.sum_univ_three, Matrix.star_eq_conjTranspose]
      · exact hv00
      · exact hv01
      · exact hv10
      · exact hv11
    · rw [Matrix.det_fin_three]
      rw [Matrix.det_fin_two] at hVdet
      have c00 : embMat V.1 0 0 = 1 := rfl
      have c01 : embMat V.1 0 1 = 0 := rfl
      have c02 : embMat V.1 0 2 = 0 := rfl
      have c10 : embMat V.1 1 0 = 0 := rfl
      have c11 : embMat V.1 1 1 = V.1 0 0 := rfl
      have c12 : embMat V.1 1 2 = V.1 0 1 := rfl
      have c20 : embMat V.1 2 0 = 0 := rfl
      have c21 : embMat V.1 2 1 = V.1 1 0 := rfl
      have c22 : embMat V.1 2 2 = V.1 1 1 := rfl
      rw [c00, c01, c02, c10, c11, c12, c20, c21, c22]
      linear_combination hVdet
  let ι : SUNGroup 2 → SUNGroup 3 := fun V => ⟨embMat V.1, hEmbMem V⟩
  have hInj : Function.Injective ι := by
    intro V₁ V₂ hEq
    have hM : embMat V₁.1 = embMat V₂.1 := congrArg Subtype.val hEq
    apply Subtype.ext
    ext i j
    fin_cases i <;> fin_cases j
    · exact congrFun (congrFun hM 1) 1
    · exact congrFun (congrFun hM 1) 2
    · exact congrFun (congrFun hM 2) 1
    · exact congrFun (congrFun hM 2) 2
  have hMul : ∀ V₁ V₂ : SUNGroup 2, ι (V₁ * V₂) = ι V₁ * ι V₂ := by
    intro V₁ V₂
    apply Subtype.ext
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [ι, embMat, Matrix.mul_apply, Fin.sum_univ_three, Fin.sum_univ_two]
  have hStab : ∀ U : SUNGroup 3,
      (U.1 0 0 = 1 ∧ U.1 1 0 = 0 ∧ U.1 2 0 = 0) ↔ ∃ V : SUNGroup 2, U = ι V := by
    intro U
    constructor
    · rintro ⟨h00, h10, h20⟩
      -- First row must also be (1, 0, 0) from U * Uᴴ = 1
      have hUright := Matrix.mem_unitaryGroup_iff.mp (Matrix.mem_specialUnitaryGroup_iff.mp U.2).1
      have hr00 := congrFun (congrFun hUright 0) 0
      simp only [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply,
        Matrix.one_apply_eq, Fin.sum_univ_three] at hr00
      have hrRe := congrArg Complex.re hr00
      simp only [Complex.add_re, Complex.one_re] at hrRe
      have hTermR : ∀ z : ℂ, (z * star z).re = ‖z‖ ^ 2 := fun z => by
        rw [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.sq_norm, Complex.normSq_apply]
        ring
      rw [hTermR, hTermR, hTermR, h00, norm_one, one_pow] at hrRe
      have h01n : ‖U.1 0 1‖ = 0 := by nlinarith [norm_nonneg (U.1 0 1), norm_nonneg (U.1 0 2)]
      have h02n : ‖U.1 0 2‖ = 0 := by nlinarith [norm_nonneg (U.1 0 1), norm_nonneg (U.1 0 2)]
      have h01 : U.1 0 1 = 0 := norm_eq_zero.mp h01n
      have h02 : U.1 0 2 = 0 := norm_eq_zero.mp h02n
      let M : Matrix (Fin 2) (Fin 2) ℂ := !![U.1 1 1, U.1 1 2; U.1 2 1, U.1 2 2]
      have hUleft := Matrix.mem_unitaryGroup_iff'.mp (Matrix.mem_specialUnitaryGroup_iff.mp U.2).1
      have hM_mem : M ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
        rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
        constructor
        · ext i j
          fin_cases i <;> fin_cases j
          · have h := congrFun (congrFun hUleft 1) 1
            simp only [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply,
              Fin.sum_univ_three, h01, star_zero, zero_mul, zero_add, Matrix.one_apply_eq] at h
            simp [M, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_eq_conjTranspose]; exact h
          · have h := congrFun (congrFun hUleft 1) 2
            simp only [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply,
              Fin.sum_univ_three, h01, h02, star_zero, zero_mul, zero_add, Matrix.one_apply] at h
            simp [M, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_eq_conjTranspose]; exact h
          · have h := congrFun (congrFun hUleft 2) 1
            simp only [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply,
              Fin.sum_univ_three, h01, h02, star_zero, zero_mul, zero_add, Matrix.one_apply] at h
            simp [M, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_eq_conjTranspose]; exact h
          · have h := congrFun (congrFun hUleft 2) 2
            simp only [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply,
              Fin.sum_univ_three, h02, star_zero, zero_mul, zero_add, Matrix.one_apply_eq] at h
            simp [M, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_eq_conjTranspose]; exact h
        · have hUdet := (Matrix.mem_specialUnitaryGroup_iff.mp U.2).2
          rw [Matrix.det_fin_three, h00, h01, h02, h10, h20] at hUdet
          rw [Matrix.det_fin_two]
          simp only [M, Matrix.of_apply, Matrix.cons_val', Matrix.cons_val_zero,
            Matrix.cons_val_one, Matrix.cons_val_fin_one, Matrix.head_cons, Matrix.head_fin_const]
          linear_combination hUdet
      refine ⟨⟨M, hM_mem⟩, Subtype.ext ?_⟩
      ext i j
      fin_cases i <;> fin_cases j <;> simp [ι, embMat, M, h00, h01, h02, h10, h20]
    · rintro ⟨V, rfl⟩
      exact ⟨rfl, rfl, rfl⟩
  exact ⟨hZ, hS5, ⟨ι, hInj, hMul, hStab⟩⟩

/-! ## Theorem 2 — Cartan Torus `ι_T2 : ℝ² → SUNGroup 3` & Global `SU(3)` Weyl Trace Discriminant -/

theorem su3_maximal_torus_embedding_character_and_global_weyl_discriminant_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- (1) Conjugation invariance of Tr(U) on all of SU(3)
    (∀ g U : SUNGroup 3, Matrix.trace ((g * U * g⁻¹).1) = Matrix.trace U.1) ∧
    -- (2) Explicit maximal torus ι_T2 : ℝ × ℝ → SUNGroup 3 matching sunChar 3 and global |Δ(U)|² polynomial!
    (∃ ι_T2 : ℝ → ℝ → SUNGroup 3,
      (∀ θ₁ θ₂ : ℝ, sunChar 3 (ι_T2 θ₁ θ₂) = (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) / 3) ∧
      (∀ θ₁ θ₂ : ℝ,
        let t : ℂ := Matrix.trace (ι_T2 θ₁ θ₂).1
        27 - 18 * ‖t‖ ^ 2 - ‖t‖ ^ 4 + 8 * (t ^ 3).re =
          8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂)))) := by
  have hZ := (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have hConj : ∀ g U : SUNGroup 3, Matrix.trace ((g * U * g⁻¹).1) = Matrix.trace U.1 := by
    intro g U
    change Matrix.trace (g.1 * U.1 * (g⁻¹).1) = Matrix.trace U.1
    rw [Matrix.trace_mul_cycle]
    have hInv : (g⁻¹).1 * g.1 = 1 := congrArg Subtype.val (inv_mul_cancel g)
    rw [hInv, one_mul]
  let e : ℝ → ℂ := fun θ => Complex.exp ((θ : ℂ) * Complex.I)
  have he_star : ∀ θ : ℝ, star (e θ) = e (-θ) := fun θ => by
    dsimp only [e]
    rw [Complex.star_def, ← Complex.exp_conj, map_mul, Complex.conj_ofReal, Complex.conj_I]
    congr 1; push_cast; ring
  have he_mul_star : ∀ θ : ℝ, star (e θ) * e θ = 1 := fun θ => by
    rw [he_star, ← Complex.exp_add]
    have h0 : ((-θ : ℝ) : ℂ) * Complex.I + (θ : ℂ) * Complex.I = 0 := by push_cast; ring
    rw [h0, Complex.exp_zero]
  have he_re : ∀ θ : ℝ, (e θ).re = Real.cos θ := fun θ => Complex.exp_ofReal_mul_I_re θ
  let diagMat : ℝ → ℝ → Matrix (Fin 3) (Fin 3) ℂ := fun θ₁ θ₂ =>
    Matrix.diagonal ![e θ₁, e θ₂, e (-(θ₁ + θ₂))]
  have hDiagMem : ∀ θ₁ θ₂ : ℝ, diagMat θ₁ θ₂ ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    intro θ₁ θ₂
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
    constructor
    · ext i j
      fin_cases i <;> fin_cases j <;>
        simp [diagMat, Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.diagonal]
      · exact he_mul_star θ₁
      · exact he_mul_star θ₂
      · have h3 := he_mul_star (-(θ₁ + θ₂))
        dsimp only [e] at h3 ⊢
        simpa [neg_add_rev, add_comm] using h3
    · rw [Matrix.det_diagonal, Fin.prod_univ_three]
      change e θ₁ * e θ₂ * e (-(θ₁ + θ₂)) = 1
      dsimp only [e]
      rw [← Complex.exp_add, ← Complex.exp_add]
      have h0 : (θ₁ : ℂ) * Complex.I + (θ₂ : ℂ) * Complex.I + ((-(θ₁ + θ₂) : ℝ) : ℂ) * Complex.I = 0 := by
        push_cast; ring
      rw [h0, Complex.exp_zero]
  let ι_T2 : ℝ → ℝ → SUNGroup 3 := fun θ₁ θ₂ => ⟨diagMat θ₁ θ₂, hDiagMem θ₁ θ₂⟩
  have hChar : ∀ θ₁ θ₂ : ℝ, sunChar 3 (ι_T2 θ₁ θ₂) = (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) / 3 := by
    intro θ₁ θ₂
    unfold sunChar
    simp only [Fin.sum_univ_three, ι_T2, diagMat, Matrix.diagonal_apply_eq]
    change (3 : ℝ)⁻¹ * ((e θ₁).re + (e θ₂).re + (e (-(θ₁ + θ₂))).re) = _
    rw [he_re, he_re, he_re, Real.cos_neg]
    ring
  -- Global cubic discriminant identity for z₁ = e θ₁, z₂ = e θ₂, z₃ = e (-(θ₁ + θ₂))
  have hDisc : ∀ θ₁ θ₂ : ℝ,
      let t : ℂ := Matrix.trace (ι_T2 θ₁ θ₂).1
      27 - 18 * ‖t‖ ^ 2 - ‖t‖ ^ 4 + 8 * (t ^ 3).re =
        8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂)) := by
    intro θ₁ θ₂ t
    let z₁ : ℂ := e θ₁
    let z₂ : ℂ := e θ₂
    let z₃ : ℂ := e (-(θ₁ + θ₂))
    have ht : t = z₁ + z₂ + z₃ := by
      dsimp only [t, ι_T2, diagMat, z₁, z₂, z₃]
      rw [Matrix.trace_diagonal, Fin.sum_univ_three]
      rfl
    have hprod : z₁ * z₂ * z₃ = 1 := by
      dsimp only [z₁, z₂, z₃, e]
      rw [← Complex.exp_add, ← Complex.exp_add]
      have h0 : (θ₁ : ℂ) * Complex.I + (θ₂ : ℂ) * Complex.I + ((-(θ₁ + θ₂) : ℝ) : ℂ) * Complex.I = 0 := by
        push_cast; ring
      rw [h0, Complex.exp_zero]
    have hz1s : star z₁ * z₁ = 1 := he_mul_star θ₁
    have hz2s : star z₂ * z₂ = 1 := he_mul_star θ₂
    have hz3s : star z₃ * z₃ = 1 := he_mul_star (-(θ₁ + θ₂))
    have hs1 : star z₁ = z₂ * z₃ := by linear_combination z₂ * z₃ * hz1s - star z₁ * hprod
    have hs2 : star z₂ = z₁ * z₃ := by linear_combination z₁ * z₃ * hz2s - star z₂ * hprod
    have hs3 : star z₃ = z₁ * z₂ := by linear_combination z₁ * z₂ * hz3s - star z₃ * hprod
    have hst : star t = z₁ * z₂ + z₂ * z₃ + z₃ * z₁ := by
      rw [ht, star_add, star_add, hs1, hs2, hs3]; ring
    let Δ : ℂ := (z₁ - z₂) * (z₂ - z₃) * (z₃ - z₁)
    have hΔstar : star Δ = -Δ := by
      dsimp only [Δ]
      rw [star_mul, star_mul, star_sub, star_sub, star_sub, hs1, hs2, hs3]
      linear_combination (z₁ ^ 2 * z₂ - z₁ * z₂ ^ 2 + z₂ ^ 2 * z₃ - z₂ * z₃ ^ 2 + z₃ ^ 2 * z₁ - z₃ * z₁ ^ 2) * hprod
    have hΔsq_alg : Δ ^ 2 = t ^ 2 * (star t) ^ 2 - 4 * (star t) ^ 3 - 4 * t ^ 3 - 27 + 18 * t * star t := by
      dsimp only [Δ]
      rw [hst, ht]
      linear_combination
        (-(27 * (z₁ * z₂ * z₃) + 27 - 18 * (z₁ + z₂ + z₃) * (z₁ * z₂ + z₂ * z₃ + z₃ * z₁) +
          4 * (z₁ + z₂ + z₃) ^ 3)) * hprod
    -- Relate ‖Δ‖² to both sides!
    have hNormSq : (‖Δ‖ ^ 2 : ℝ) = 27 - 18 * ‖t‖ ^ 2 - ‖t‖ ^ 4 + 8 * (t ^ 3).re := by
      have hMulStarRe : ∀ z : ℂ, (z * star z).re = ‖z‖ ^ 2 := fun z => by
        rw [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.sq_norm, Complex.normSq_apply]
        ring
      have h1 : (‖Δ‖ ^ 2 : ℝ) = (Δ * star Δ).re := (hMulStarRe Δ).symm
      have ht_real : t * star t = ((‖t‖ ^ 2 : ℝ) : ℂ) := by
        apply Complex.ext
        · rw [Complex.ofReal_re, hMulStarRe t]
        · rw [Complex.ofReal_im, Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im]; ring
      have hts3 : ((star t) ^ 3).re = (t ^ 3).re := by
        rw [← star_pow, Complex.star_def, Complex.conj_re]
      rw [h1, hΔstar, mul_neg, ← sq, Complex.neg_re, hΔsq_alg]
      have hProdSq : t ^ 2 * (star t) ^ 2 = (((‖t‖ ^ 4 : ℝ)) : ℂ) := by
        have : t ^ 2 * (star t) ^ 2 = (t * star t) ^ 2 := by ring
        rw [this, ht_real, ← Complex.ofReal_pow]
        push_cast; ring
      have h18 : (18 : ℂ) * t * star t = (((18 * ‖t‖ ^ 2 : ℝ)) : ℂ) := by
        have : (18 : ℂ) * t * star t = 18 * (t * star t) := by ring
        rw [this, ht_real]; push_cast; ring
      rw [hProdSq, h18]
      simp only [Complex.add_re, Complex.sub_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
        Complex.re_ofNat, Complex.im_ofNat, mul_zero, sub_zero, hts3]
      ring
    -- Meanwhile, ‖z_a - z_b‖² = 2 (1 - cos(a - b))
    have hPair : ∀ a b : ℝ, ‖e a - e b‖ ^ 2 = 2 * (1 - Real.cos (a - b)) := fun a b => by
      have h1 : ‖e a - e b‖ ^ 2 = ((e a - e b) * star (e a - e b)).re := by
        rw [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.sq_norm, Complex.normSq_apply]
        ring
      rw [h1, star_sub]
      have hExpand : (e a - e b) * (star (e a) - star (e b)) =
          star (e a) * e a + star (e b) * e b - e a * star (e b) - e b * star (e a) := by ring
      rw [hExpand, he_mul_star a, he_mul_star b, he_star a, he_star b]
      have hba1 : e a * e (-b) = e (a - b) := by
        dsimp only [e]; rw [← Complex.exp_add]; congr 1; push_cast; ring
      have hba2 : e b * e (-a) = e (-(a - b)) := by
        dsimp only [e]; rw [← Complex.exp_add]; congr 1; push_cast; ring
      rw [hba1, hba2]
      simp only [Complex.add_re, Complex.sub_re, Complex.one_re, he_re, Real.cos_neg]
      ring
    have hNormProd : ‖Δ‖ ^ 2 =
        8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂)) := by
      dsimp only [Δ, z₁, z₂, z₃]
      rw [norm_mul, norm_mul, mul_pow, mul_pow, hPair, hPair, hPair]
      have ha1 : θ₂ - -(θ₁ + θ₂) = θ₁ + 2 * θ₂ := by ring
      have ha2 : -(θ₁ + θ₂) - θ₁ = -(2 * θ₁ + θ₂) := by ring
      rw [ha1, ha2, Real.cos_neg]
      ring
    linarith
  exact ⟨hZ, hConj, ⟨ι_T2, hChar, hDisc⟩⟩

/-! ## Theorem 3 — Unconditional Degree `0, 1, 2, 3` `SUNGroup 3` Haar = `𝕋²` Weyl Moment Equivalence -/

theorem su3_haar_vs_weyl_torus_exact_degree_three_moment_equivalence_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    let J : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
    let χ_T2 : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) / 3
    let W_T2 : (ℝ → ℝ → ℝ) → ℝ := fun f =>
      (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂ * J θ₁ θ₂)
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- Degree 0: 1 = 1
    ((∫ _ : SUNGroup 3, (1 : ℝ) ∂μ_SU3) = W_T2 (fun _ _ => 1) ∧ W_T2 (fun _ _ => 1) = 1) ∧
    -- Degree 1: 0 = 0
    ((∫ U : SUNGroup 3, sunChar 3 U ∂μ_SU3) = W_T2 χ_T2 ∧ W_T2 χ_T2 = 0) ∧
    -- Degree 2: 1/18 = 1/18
    ((∫ U : SUNGroup 3, (sunChar 3 U) ^ 2 ∂μ_SU3) = W_T2 (fun θ₁ θ₂ => (χ_T2 θ₁ θ₂) ^ 2) ∧
      W_T2 (fun θ₁ θ₂ => (χ_T2 θ₁ θ₂) ^ 2) = 1 / 18) ∧
    -- Degree 3 (Baryon cubic): 1/108 = 1/108!
    ((∫ U : SUNGroup 3, (sunChar 3 U) ^ 3 ∂μ_SU3) = W_T2 (fun θ₁ θ₂ => (χ_T2 θ₁ θ₂) ^ 3) ∧
      W_T2 (fun θ₁ θ₂ => (χ_T2 θ₁ θ₂) ^ 3) = 1 / 108) := by
  intro μ_SU3 J χ_T2 W_T2
  have hZ := (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have hF5B_1 := su3_weyl_vandermonde_exact_fourier_and_t2_normalization_one_4d L β hβ
  have hF5B_2 := su3_weyl_alcove_weighted_character_mean_zero_and_variance_one_eighteenth_4d L β hβ
  have hF5A := su3_exact_haar_character_mean_zero_variance_one_eighteenth_and_cross_cov_4d L β hβ
  have hF37 := su3_haar_exact_baryon_cubic_moment_one_over_108_4d L β hβ
  -- Degree 0
  have hProb : IsProbabilityMeasure μ_SU3 :=
    ⟨by dsimp only [μ_SU3]; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hH0 : (∫ _ : SUNGroup 3, (1 : ℝ) ∂μ_SU3) = 1 := by
    rw [MeasureTheory.integral_const, smul_eq_mul, mul_one]
    change (μ_SU3 Set.univ).toReal = 1
    rw [measure_univ]; norm_num
  have hW0 : W_T2 (fun _ _ => 1) = 1 := by
    dsimp only [W_T2]
    have h1 : (fun θ₁ θ₂ => (1 : ℝ) * J θ₁ θ₂) = J := by funext θ₁ θ₂; ring
    simpa only [one_mul] using hF5B_1.2.2.2.1
  -- Degree 1 & 2 from F5A & F5B
  have hH1 : (∫ U : SUNGroup 3, sunChar 3 U ∂μ_SU3) = 0 := by
    have h := hF5A.1 1; simpa using h
  have hW1 : W_T2 χ_T2 = 0 := by
    dsimp only [W_T2, χ_T2]
    have hEq : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) / 3 * J θ₁ θ₂) =
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        (1 / 3 : ℝ) * (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) * J θ₁ θ₂) :=
      intervalIntegral.integral_congr fun θ₁ _ => intervalIntegral.integral_congr fun θ₂ _ => by ring
    rw [hEq, hF5B_2.2.1, mul_zero]
  have hH2 : (∫ U : SUNGroup 3, (sunChar 3 U) ^ 2 ∂μ_SU3) = 1 / 18 := hF5A.2.1
  have hW2 : W_T2 (fun θ₁ θ₂ => (χ_T2 θ₁ θ₂) ^ 2) = 1 / 18 := by
    dsimp only [W_T2, χ_T2]
    have hEq : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        ((Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) / 3) ^ 2 * J θ₁ θ₂) =
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        ((1 / 3 : ℝ) * (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂))) ^ 2 * J θ₁ θ₂) :=
      intervalIntegral.integral_congr fun θ₁ _ => intervalIntegral.integral_congr fun θ₂ _ => by ring
    rw [hEq]
    exact hF5B_2.2.2.1
  -- Degree 3: Haar = 1/108 (F37), and exact T² Weyl cubic integral = 1/108!
  have hH3 : (∫ U : SUNGroup 3, (sunChar 3 U) ^ 3 ∂μ_SU3) = 1 / 108 := hF37.2.2.2
  have hW3 : W_T2 (fun θ₁ θ₂ => (χ_T2 θ₁ θ₂) ^ 3) = 1 / 108 := by
    -- Helper: universal 2D Fourier orthogonality for cos(m θ₁ + n θ₂)
    have hCosZero : ∀ (m n : ℤ), (m ≠ 0 ∨ n ≠ 0) →
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi),
          ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) = 0 := by
      intro m n hmn
      by_cases hn : n ≠ 0
      · have hnR : (n : ℝ) ≠ 0 := Int.cast_ne_zero.mpr hn
        have hIn : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) = 0 := by
          intro θ₁
          have hD : ∀ θ₂ ∈ Set.uIcc (0 : ℝ) (2 * Real.pi),
              HasDerivAt (fun t => Real.sin ((m : ℝ) * θ₁ + (n : ℝ) * t) / (n : ℝ))
                (Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) θ₂ := by
            intro θ₂ _
            have hd1 : HasDerivAt (fun t : ℝ => (m : ℝ) * θ₁ + (n : ℝ) * t) (n : ℝ) θ₂ := by
              have h := (hasDerivAt_const θ₂ ((m : ℝ) * θ₁)).add ((hasDerivAt_id θ₂).const_mul (n : ℝ))
              have hfn : ((fun _ : ℝ => (m : ℝ) * θ₁) + fun y => (n : ℝ) * id y) =
                  (fun t => (m : ℝ) * θ₁ + (n : ℝ) * t) := by funext t; rfl
              rw [hfn, zero_add, mul_one] at h
              exact h
            have hd2 := hd1.sin.div_const (n : ℝ)
            simpa [mul_div_cancel_right₀ _ hnR] using hd2
          have hCont : Continuous (fun t : ℝ => Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * t)) :=
            Real.continuous_cos.comp (continuous_const.add (continuous_const.mul continuous_id))
          rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hD (hCont.intervalIntegrable _ _)]
          have hPer : Real.sin ((m : ℝ) * θ₁ + (n : ℝ) * (2 * Real.pi)) =
              Real.sin ((m : ℝ) * θ₁ + (n : ℝ) * 0) := by
            have hEq : (m : ℝ) * θ₁ + (n : ℝ) * (2 * Real.pi) =
                ((m : ℝ) * θ₁ + (n : ℝ) * 0) + (n : ℤ) * (2 * Real.pi) := by ring
            rw [hEq, Real.sin_add_int_mul_two_pi]
          rw [hPer, sub_self]
        simp only [hIn, intervalIntegral.integral_zero]
      · push_neg at hn; subst hn
        have hm : m ≠ 0 := hmn.resolve_right (not_not.mpr rfl)
        have hmR : (m : ℝ) ≠ 0 := Int.cast_ne_zero.mpr hm
        have hIn : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂)) =
              (2 * Real.pi) * Real.cos ((m : ℝ) * θ₁) := by
          intro θ₁
          simp only [Int.cast_zero, zero_mul, add_zero, intervalIntegral.integral_const,
            sub_zero, smul_eq_mul]
        simp only [hIn, intervalIntegral.integral_const_mul]
        have hD : ∀ θ₁ ∈ Set.uIcc (0 : ℝ) (2 * Real.pi),
            HasDerivAt (fun t => Real.sin ((m : ℝ) * t) / (m : ℝ))
              (Real.cos ((m : ℝ) * θ₁)) θ₁ := by
          intro θ₁ _
          have hd1 : HasDerivAt (fun t : ℝ => (m : ℝ) * t) (m : ℝ) θ₁ := by
            simpa [mul_one] using (hasDerivAt_id θ₁).const_mul (m : ℝ)
          have hd2 := hd1.sin.div_const (m : ℝ)
          simpa [mul_div_cancel_right₀ _ hmR] using hd2
        have hCont : Continuous (fun t : ℝ => Real.cos ((m : ℝ) * t)) :=
          Real.continuous_cos.comp (continuous_const.mul continuous_id)
        rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hD (hCont.intervalIntegrable _ _)]
        have hPer : Real.sin ((m : ℝ) * (2 * Real.pi)) = Real.sin ((m : ℝ) * 0) := by
          have hEq : (m : ℝ) * (2 * Real.pi) = (m : ℝ) * 0 + (m : ℤ) * (2 * Real.pi) := by ring
          rw [hEq, Real.sin_add_int_mul_two_pi]
        rw [hPer, sub_self, mul_zero]
    -- Use 2π/3 center-shift periodicity to split χ_T2³ = (1/108) Re(t³) + (1/36) Re(t² t̄)
    -- Step 1: Center shift S(θ₁, θ₂) = (θ₁ + 2π/3, θ₂ + 2π/3) preserves J and multiplies z_k by ω!
    -- Even more directly: decompose 27 * χ_T2(θ₁, θ₂)³ = A(θ₁, θ₂) + B(θ₁, θ₂)
    -- where A = (1/4) Re(t³) = (3/2) + (3/2)(cos(θ₁-θ₂) + cos(θ₁+2θ₂) + cos(2θ₁+θ₂)) + (1/4)(cos(3θ₁)+cos(3θ₂)+cos(3θ₁+3θ₂))
    -- and B is a pure sum of harmonics whose frequencies satisfy m + n ≢ 0 (mod 3), hence ∫ B * J = 0!
    -- Wait: let's check B directly!
    -- (cos θ₁ + cos θ₂ + cos(θ₁+θ₂))³ =
    --   (1/4)(cos(3θ₁) + cos(3θ₂) + cos(3θ₁+3θ₂))
    -- + (3/2) + (3/2)(cos(θ₁-θ₂) + cos(θ₁+2θ₂) + cos(2θ₁+θ₂))
    -- + (3/4)(3 cos θ₁ + 3 cos θ₂ + 3 cos(θ₁+θ₂)
    --       + cos(2θ₁-θ₂) + cos(2θ₂-θ₁) + cos(2θ₁+2θ₂) + cos(θ₁+2θ₂)? wait: check exact coeff!)
    -- Better yet: verify the EXACT algebraic split on the 3 angles α=θ₁, β=θ₂, γ=-(θ₁+θ₂)!
    -- With x = e^{iα}+e^{iβ}+e^{iγ} (α+β+γ=0):
    -- cos α + cos β + cos γ = (x + x̄)/2, so
    -- (cos α + cos β + cos γ)³ = (1/8)(x³ + x̄³) + (3/8)(x² x̄ + x x̄²) = (1/4) Re(x³) + (3/4) Re(x² x̄)!
    -- Under α ↦ α + 2π/3, β ↦ β + 2π/3, γ ↦ γ + 2π/3:
    --   x ↦ ω x, x̄ ↦ ω² x̄, so x² x̄ ↦ ω (x² x̄)!
    -- Thus Re(x² x̄)(θ + 2π/3) + Re(x² x̄)(θ + 4π/3) + Re(x² x̄)(θ) = Re((1 + ω + ω²) x² x̄) = 0!!
    -- AND J(θ₁ + 2π/3, θ₂ + 2π/3) = J(θ₁, θ₂)!!
    -- OH!! THAT KILLS Re(x² x̄) * J IN 5 LINES BY 2π/3 PERIODICITY, LEAVING ONLY (1/4) Re(x³) * J!!
    let A : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      (3 / 2 : ℝ) +
      (3 / 2 : ℝ) * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ + 2 * θ₂) + Real.cos (2 * θ₁ + θ₂)) +
      (1 / 4 : ℝ) * (Real.cos (3 * θ₁) + Real.cos (3 * θ₂) + Real.cos (3 * θ₁ + 3 * θ₂))
    let B : ℝ → ℝ → ℝ := fun θ₁ θ₂ => (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) ^ 3 - A θ₁ θ₂
    -- Prove B(θ) + B(θ + 2π/3) + B(θ + 4π/3) = 0 identically!
    have hShift3_B : ∀ θ₁ θ₂ : ℝ,
        B θ₁ θ₂ + B (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) +
          B (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3) = 0 := by
      intro θ₁ θ₂
      have hCos23 : Real.cos (2 * Real.pi / 3) = -(1 / 2) := by
        have h : 2 * Real.pi / 3 = Real.pi - Real.pi / 3 := by ring
        rw [h, Real.cos_pi_sub, Real.cos_pi_div_three]
      have hSin23 : Real.sin (2 * Real.pi / 3) = Real.sqrt 3 / 2 := by
        have h : 2 * Real.pi / 3 = Real.pi - Real.pi / 3 := by ring
        rw [h, Real.sin_pi_sub, Real.sin_pi_div_three]
      have hCosShift : ∀ a : ℝ,
          Real.cos (a + 2 * Real.pi / 3) = -(1 / 2) * Real.cos a - (Real.sqrt 3 / 2) * Real.sin a := fun a => by
        rw [Real.cos_add, hCos23, hSin23]; ring
      have hCosShift2 : ∀ a : ℝ,
          Real.cos (a + 4 * Real.pi / 3) = -(1 / 2) * Real.cos a + (Real.sqrt 3 / 2) * Real.sin a := fun a => by
        have h43 : a + 4 * Real.pi / 3 = (a - 2 * Real.pi / 3) + 2 * Real.pi := by ring
        rw [h43, Real.cos_add_two_pi, Real.cos_sub, hCos23, hSin23]; ring
      have hCos2Shift : ∀ a : ℝ,
          Real.cos (a + 4 * Real.pi / 3) = -(1 / 2) * Real.cos a + (Real.sqrt 3 / 2) * Real.sin a := hCosShift2
      have hCos83 : ∀ a : ℝ,
          Real.cos (a + 8 * Real.pi / 3) = -(1 / 2) * Real.cos a - (Real.sqrt 3 / 2) * Real.sin a := fun a => by
        have h : a + 8 * Real.pi / 3 = (a + 2 * Real.pi / 3) + 2 * Real.pi := by ring
        rw [h, Real.cos_add_two_pi, hCosShift]
      have hCosInt : ∀ (a : ℝ) (k : ℤ), Real.cos (a + (k : ℝ) * (2 * Real.pi)) = Real.cos a :=
        fun a k => Real.cos_add_int_mul_two_pi a k
      have hA_inv1 : A (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) = A θ₁ θ₂ := by
        dsimp only [A]
        have e1 : (θ₁ + 2 * Real.pi / 3) - (θ₂ + 2 * Real.pi / 3) = θ₁ - θ₂ := by ring
        have e2 : (θ₁ + 2 * Real.pi / 3) + 2 * (θ₂ + 2 * Real.pi / 3) = (θ₁ + 2 * θ₂) + ((1 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e3 : 2 * (θ₁ + 2 * Real.pi / 3) + (θ₂ + 2 * Real.pi / 3) = (2 * θ₁ + θ₂) + ((1 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e4 : 3 * (θ₁ + 2 * Real.pi / 3) = 3 * θ₁ + ((1 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e5 : 3 * (θ₂ + 2 * Real.pi / 3) = 3 * θ₂ + ((1 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e6 : 3 * (θ₁ + 2 * Real.pi / 3) + 3 * (θ₂ + 2 * Real.pi / 3) =
            (3 * θ₁ + 3 * θ₂) + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        rw [e6, e5, e4, e3, e2, e1, hCosInt, hCosInt, hCosInt, hCosInt, hCosInt]
      have hA_inv2 : A (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3) = A θ₁ θ₂ := by
        dsimp only [A]
        have e1 : (θ₁ + 4 * Real.pi / 3) - (θ₂ + 4 * Real.pi / 3) = θ₁ - θ₂ := by ring
        have e2 : (θ₁ + 4 * Real.pi / 3) + 2 * (θ₂ + 4 * Real.pi / 3) = (θ₁ + 2 * θ₂) + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e3 : 2 * (θ₁ + 4 * Real.pi / 3) + (θ₂ + 4 * Real.pi / 3) = (2 * θ₁ + θ₂) + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e4 : 3 * (θ₁ + 4 * Real.pi / 3) = 3 * θ₁ + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e5 : 3 * (θ₂ + 4 * Real.pi / 3) = 3 * θ₂ + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e6 : 3 * (θ₁ + 4 * Real.pi / 3) + 3 * (θ₂ + 4 * Real.pi / 3) =
            (3 * θ₁ + 3 * θ₂) + ((4 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        rw [e6, e5, e4, e3, e2, e1, hCosInt, hCosInt, hCosInt, hCosInt, hCosInt]
      -- Now simplify the cube sum: c(θ)³ + c(θ+2π/3)³ + c(θ+4π/3)³ = 3 A(θ₁, θ₂)!
      have hCube :
          (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) ^ 3 +
          (Real.cos (θ₁ + 2 * Real.pi / 3) + Real.cos (θ₂ + 2 * Real.pi / 3) +
            Real.cos ((θ₁ + 2 * Real.pi / 3) + (θ₂ + 2 * Real.pi / 3))) ^ 3 +
          (Real.cos (θ₁ + 4 * Real.pi / 3) + Real.cos (θ₂ + 4 * Real.pi / 3) +
            Real.cos ((θ₁ + 4 * Real.pi / 3) + (θ₂ + 4 * Real.pi / 3))) ^ 3 =
          3 * A θ₁ θ₂ := by
        have h12 : (θ₁ + 2 * Real.pi / 3) + (θ₂ + 2 * Real.pi / 3) = (θ₁ + θ₂) + 4 * Real.pi / 3 := by ring
        have h24 : (θ₁ + 4 * Real.pi / 3) + (θ₂ + 4 * Real.pi / 3) = (θ₁ + θ₂) + 8 * Real.pi / 3 := by ring
        rw [h12, h24, hCosShift θ₁, hCosShift θ₂, hCos2Shift (θ₁ + θ₂),
          hCosShift2 θ₁, hCosShift2 θ₂, hCos83 (θ₁ + θ₂)]
        let u := Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)
        let v := Real.sin θ₁ + Real.sin θ₂ - Real.sin (θ₁ + θ₂)
        have hsq3 : (Real.sqrt 3) ^ 2 = 3 := Real.sq_sqrt (by norm_num)
        have hAlg : u ^ 3 + (-(1 / 2) * u - (Real.sqrt 3 / 2) * v) ^ 3 +
            (-(1 / 2) * u + (Real.sqrt 3 / 2) * v) ^ 3 = (3 / 4) * (u ^ 3 - 3 * u * v ^ 2) := by
          linear_combination ((3 / 4) * u * v ^ 2) * (-hsq3)
        -- And (u³ - 3 u v²) = Re((e^{iθ₁} + e^{iθ₂} + e^{-i(θ₁+θ₂)})³) = 4 A(θ₁, θ₂)!
        have hReCube : (u ^ 3 - 3 * u * v ^ 2) = 4 * A θ₁ θ₂ := by
          let z₁ : ℂ := Complex.exp ((θ₁ : ℂ) * Complex.I)
          let z₂ : ℂ := Complex.exp ((θ₂ : ℂ) * Complex.I)
          let z₃ : ℂ := Complex.exp (((-(θ₁ + θ₂) : ℝ) : ℂ) * Complex.I)
          have hu_eq : (z₁ + z₂ + z₃).re = u := by
            dsimp only [z₁, z₂, z₃, u]
            simp only [Complex.add_re, Complex.exp_ofReal_mul_I_re, Real.cos_neg]
          have hv_eq : (z₁ + z₂ + z₃).im = v := by
            dsimp only [z₁, z₂, z₃, v]
            simp only [Complex.add_im, Complex.exp_ofReal_mul_I_im, Real.sin_neg]
            ring
          have hC3 : ((z₁ + z₂ + z₃) ^ 3).re = u ^ 3 - 3 * u * v ^ 2 := by
            rw [← hu_eq, ← hv_eq]
            simp only [pow_three, Complex.mul_re, Complex.mul_im]
            ring
          have hProd : z₁ * z₂ * z₃ = 1 := by
            dsimp only [z₁, z₂, z₃]
            rw [← Complex.exp_add, ← Complex.exp_add]
            have h0 : (θ₁ : ℂ) * Complex.I + (θ₂ : ℂ) * Complex.I + ((-(θ₁ + θ₂) : ℝ) : ℂ) * Complex.I = 0 := by
              push_cast; ring
            rw [h0, Complex.exp_zero]
          have hExp3 : (z₁ + z₂ + z₃) ^ 3 =
              6 + z₁ ^ 3 + z₂ ^ 3 + z₃ ^ 3 +
              3 * (z₁ ^ 2 * z₂ + z₁ ^ 2 * z₃ + z₂ ^ 2 * z₁ + z₂ ^ 2 * z₃ + z₃ ^ 2 * z₁ + z₃ ^ 2 * z₂) := by
            linear_combination 6 * hProd
          have heMul : ∀ a b : ℝ,
              Complex.exp ((a : ℂ) * Complex.I) * Complex.exp ((b : ℂ) * Complex.I) =
              Complex.exp (((a + b : ℝ) : ℂ) * Complex.I) := fun a b => by
            rw [← Complex.exp_add]; congr 1; push_cast; ring
          have hePow : ∀ (k : ℕ) (a : ℝ),
              (Complex.exp ((a : ℂ) * Complex.I)) ^ k = Complex.exp ((((k : ℝ) * a : ℝ) : ℂ) * Complex.I) := by
            intro k a
            rw [← Complex.exp_nat_mul]; congr 1; push_cast; ring
          have hz13 : (z₁ ^ 3).re = Real.cos (3 * θ₁) := by
            dsimp only [z₁]; rw [hePow 3 θ₁, Complex.exp_ofReal_mul_I_re]; push_cast; rfl
          have hz23 : (z₂ ^ 3).re = Real.cos (3 * θ₂) := by
            dsimp only [z₂]; rw [hePow 3 θ₂, Complex.exp_ofReal_mul_I_re]; push_cast; rfl
          have hz33 : (z₃ ^ 3).re = Real.cos (3 * θ₁ + 3 * θ₂) := by
            dsimp only [z₃]; rw [hePow 3 (-(θ₁ + θ₂)), Complex.exp_ofReal_mul_I_re]
            have : (3 : ℝ) * -(θ₁ + θ₂) = -(3 * θ₁ + 3 * θ₂) := by ring
            push_cast; rw [this, Real.cos_neg]
          have h112 : (z₁ ^ 2 * z₂).re = Real.cos (2 * θ₁ + θ₂) := by
            dsimp only [z₁, z₂]; rw [hePow 2 θ₁, heMul, Complex.exp_ofReal_mul_I_re]
            have : (2 : ℝ) * θ₁ + θ₂ = 2 * θ₁ + θ₂ := by ring
            push_cast; rw [this]
          have h113 : (z₁ ^ 2 * z₃).re = Real.cos (θ₁ - θ₂) := by
            dsimp only [z₁, z₃]; rw [hePow 2 θ₁, heMul, Complex.exp_ofReal_mul_I_re]
            have : (2 : ℝ) * θ₁ + -(θ₁ + θ₂) = θ₁ - θ₂ := by ring
            push_cast; rw [this]
          have h221 : (z₂ ^ 2 * z₁).re = Real.cos (θ₁ + 2 * θ₂) := by
            dsimp only [z₂, z₁]; rw [hePow 2 θ₂, heMul, Complex.exp_ofReal_mul_I_re]
            have : (2 : ℝ) * θ₂ + θ₁ = θ₁ + 2 * θ₂ := by ring
            push_cast; rw [this]
          have h223 : (z₂ ^ 2 * z₃).re = Real.cos (θ₁ - θ₂) := by
            dsimp only [z₂, z₃]; rw [hePow 2 θ₂, heMul, Complex.exp_ofReal_mul_I_re]
            have : (2 : ℝ) * θ₂ + -(θ₁ + θ₂) = -(θ₁ - θ₂) := by ring
            push_cast; rw [this, Real.cos_neg]
          have h331 : (z₃ ^ 2 * z₁).re = Real.cos (θ₁ + 2 * θ₂) := by
            dsimp only [z₃, z₁]; rw [hePow 2 (-(θ₁ + θ₂)), heMul, Complex.exp_ofReal_mul_I_re]
            have : (2 : ℝ) * -(θ₁ + θ₂) + θ₁ = -(θ₁ + 2 * θ₂) := by ring
            push_cast; rw [this, Real.cos_neg]
          have h332 : (z₃ ^ 2 * z₂).re = Real.cos (2 * θ₁ + θ₂) := by
            dsimp only [z₃, z₂]; rw [hePow 2 (-(θ₁ + θ₂)), heMul, Complex.exp_ofReal_mul_I_re]
            have : (2 : ℝ) * -(θ₁ + θ₂) + θ₂ = -(2 * θ₁ + θ₂) := by ring
            push_cast; rw [this, Real.cos_neg]
          rw [← hC3, hExp3]
          simp only [Complex.add_re, Complex.mul_re, Complex.re_ofNat, Complex.im_ofNat,
            mul_zero, sub_zero, hz13, hz23, hz33, h112, h113, h221, h223, h331, h332]
          dsimp only [A]; ring
        have hStep :
            (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) ^ 3 +
            (-(1 / 2) * Real.cos θ₁ - Real.sqrt 3 / 2 * Real.sin θ₁ +
              (-(1 / 2) * Real.cos θ₂ - Real.sqrt 3 / 2 * Real.sin θ₂) +
              (-(1 / 2) * Real.cos (θ₁ + θ₂) + Real.sqrt 3 / 2 * Real.sin (θ₁ + θ₂))) ^ 3 +
            (-(1 / 2) * Real.cos θ₁ + Real.sqrt 3 / 2 * Real.sin θ₁ +
              (-(1 / 2) * Real.cos θ₂ + Real.sqrt 3 / 2 * Real.sin θ₂) +
              (-(1 / 2) * Real.cos (θ₁ + θ₂) - Real.sqrt 3 / 2 * Real.sin (θ₁ + θ₂))) ^ 3 =
            u ^ 3 + (-(1 / 2) * u - (Real.sqrt 3 / 2) * v) ^ 3 +
              (-(1 / 2) * u + (Real.sqrt 3 / 2) * v) ^ 3 := by
          dsimp only [u, v]; ring
        rw [hStep, hAlg, hReCube]; ring
      dsimp only [B]
      rw [hA_inv1, hA_inv2]
      linarith
    -- Step 2: 2π-periodicity of B * J implies ∫∫ (B * J) = 0!
    have hBJ_zero : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B θ₁ θ₂ * J θ₁ θ₂) = 0 := by
      have hJ_inv : ∀ s θ₁ θ₂ : ℝ, J (θ₁ + s) (θ₂ + s) =
          8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂ + 3 * s)) * (1 - Real.cos (2 * θ₁ + θ₂ + 3 * s)) := by
        intro s θ₁ θ₂; dsimp only [J]; ring_nf
      have hJ_s1 : ∀ θ₁ θ₂ : ℝ, J (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) = J θ₁ θ₂ := by
        intro θ₁ θ₂
        rw [hJ_inv]
        have e1 : θ₁ + 2 * θ₂ + 3 * (2 * Real.pi / 3) = (θ₁ + 2 * θ₂) + 2 * Real.pi := by ring
        have e2 : 2 * θ₁ + θ₂ + 3 * (2 * Real.pi / 3) = (2 * θ₁ + θ₂) + 2 * Real.pi := by ring
        rw [e1, e2, Real.cos_add_two_pi, Real.cos_add_two_pi]
      have hCosInt : ∀ (a : ℝ) (k : ℤ), Real.cos (a + (k : ℝ) * (2 * Real.pi)) = Real.cos a :=
        fun a k => Real.cos_add_int_mul_two_pi a k
      have hJ_s2 : ∀ θ₁ θ₂ : ℝ, J (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3) = J θ₁ θ₂ := by
        intro θ₁ θ₂
        rw [hJ_inv]
        have e1 : θ₁ + 2 * θ₂ + 3 * (4 * Real.pi / 3) = (θ₁ + 2 * θ₂) + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e2 : 2 * θ₁ + θ₂ + 3 * (4 * Real.pi / 3) = (2 * θ₁ + θ₂) + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        rw [e1, e2, hCosInt, hCosInt]
      have hShiftInt : ∀ s : ℝ,
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            B (θ₁ + s) (θ₂ + s) * J (θ₁ + s) (θ₂ + s)) =
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B θ₁ θ₂ * J θ₁ θ₂) := by
        intro s
        have hPer2 : ∀ θ₁ : ℝ, Function.Periodic (fun θ₂ => B (θ₁ + s) θ₂ * J (θ₁ + s) θ₂) (2 * Real.pi) := by
          intro θ₁ θ₂
          dsimp only [B, A, J]
          have e2 : (θ₁ + s) + (θ₂ + 2 * Real.pi) = ((θ₁ + s) + θ₂) + ((1 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
          have e3 : (θ₁ + s) - (θ₂ + 2 * Real.pi) = ((θ₁ + s) - θ₂) + ((-1 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
          have e4 : (θ₁ + s) + 2 * (θ₂ + 2 * Real.pi) = ((θ₁ + s) + 2 * θ₂) + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
          have e5 : 2 * (θ₁ + s) + (θ₂ + 2 * Real.pi) = (2 * (θ₁ + s) + θ₂) + ((1 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
          have e6 : 3 * (θ₂ + 2 * Real.pi) = 3 * θ₂ + ((3 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
          have e7 : 3 * (θ₁ + s) + 3 * (θ₂ + 2 * Real.pi) = (3 * (θ₁ + s) + 3 * θ₂) + ((3 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
          rw [e7, e6, e5, e4, e3, e2, Real.cos_add_two_pi, hCosInt, hCosInt, hCosInt, hCosInt, hCosInt, hCosInt]
        have hIn : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B (θ₁ + s) (θ₂ + s) * J (θ₁ + s) (θ₂ + s)) =
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B (θ₁ + s) θ₂ * J (θ₁ + s) θ₂) := by
          intro θ₁
          have h1 := intervalIntegral.integral_comp_add_right (f := fun t => B (θ₁ + s) t * J (θ₁ + s) t)
            (a := (0 : ℝ)) (b := 2 * Real.pi) s
          rw [zero_add, add_comm (2 * Real.pi) s] at h1
          rw [h1]
          have hP := (hPer2 θ₁).intervalIntegral_add_eq s 0
          rw [zero_add] at hP
          exact hP
        simp only [hIn]
        have hPer1 : Function.Periodic (fun θ₁ => ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B θ₁ θ₂ * J θ₁ θ₂) (2 * Real.pi) := by
          intro θ₁
          refine intervalIntegral.integral_congr fun θ₂ _ => ?_
          dsimp only [B, A, J]
          have e2 : (θ₁ + 2 * Real.pi) + θ₂ = (θ₁ + θ₂) + ((1 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
          have e3 : (θ₁ + 2 * Real.pi) - θ₂ = (θ₁ - θ₂) + ((1 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
          have e4 : (θ₁ + 2 * Real.pi) + 2 * θ₂ = (θ₁ + 2 * θ₂) + ((1 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
          have e5 : 2 * (θ₁ + 2 * Real.pi) + θ₂ = (2 * θ₁ + θ₂) + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
          have e6 : 3 * (θ₁ + 2 * Real.pi) = 3 * θ₁ + ((3 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
          have e7 : 3 * (θ₁ + 2 * Real.pi) + 3 * θ₂ = (3 * θ₁ + 3 * θ₂) + ((3 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
          rw [e7, e6, e5, e4, e3, e2, Real.cos_add_two_pi, hCosInt, hCosInt, hCosInt, hCosInt, hCosInt, hCosInt]
        have h2 := intervalIntegral.integral_comp_add_right
          (f := fun t => ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B t θ₂ * J t θ₂) (a := (0 : ℝ)) (b := 2 * Real.pi) s
        rw [zero_add, add_comm (2 * Real.pi) s] at h2
        rw [h2]
        have hP := hPer1.intervalIntegral_add_eq s 0
        rw [zero_add] at hP
        exact hP
      have hContB : ∀ s : ℝ, Continuous (fun p : ℝ × ℝ => B (p.1 + s) (p.2 + s) * J p.1 p.2) := by
        intro s
        dsimp only [B, A, J]
        fun_prop
      have hIntIn : ∀ s θ₁ : ℝ, IntervalIntegrable (fun θ₂ => B (θ₁ + s) (θ₂ + s) * J θ₁ θ₂) volume 0 (2 * Real.pi) :=
        fun s θ₁ => ((hContB s).comp (Continuous.prodMk_right θ₁)).intervalIntegrable _ _
      have hIntOut : ∀ s : ℝ, IntervalIntegrable (fun θ₁ => ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          B (θ₁ + s) (θ₂ + s) * J θ₁ θ₂) volume 0 (2 * Real.pi) := fun s =>
        (intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' (hContB s) 0 (2 * Real.pi)).intervalIntegrable _ _
      let I_BJ := ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B θ₁ θ₂ * J θ₁ θ₂
      have hSum3 : 3 * I_BJ = 0 := by
        have h1 := hShiftInt (2 * Real.pi / 3)
        have h2 := hShiftInt (4 * Real.pi / 3)
        have h1' : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            B (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) * J θ₁ θ₂) = I_BJ := by
          dsimp only [I_BJ]
          rw [← h1]
          refine intervalIntegral.integral_congr fun θ₁ _ => intervalIntegral.integral_congr fun θ₂ _ => ?_
          rw [hJ_s1]
        have h2' : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            B (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3) * J θ₁ θ₂) = I_BJ := by
          dsimp only [I_BJ]
          rw [← h2]
          refine intervalIntegral.integral_congr fun θ₁ _ => intervalIntegral.integral_congr fun θ₂ _ => ?_
          rw [hJ_s2]
        have hZeroIn : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B θ₁ θ₂ * J θ₁ θ₂) +
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) * J θ₁ θ₂) +
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3) * J θ₁ θ₂) = 0 := by
          intro θ₁
          have h0 : IntervalIntegrable (fun θ₂ => B θ₁ θ₂ * J θ₁ θ₂) volume 0 (2 * Real.pi) := by
            simpa only [add_zero] using hIntIn 0 θ₁
          rw [← intervalIntegral.integral_add h0 (hIntIn (2 * Real.pi / 3) θ₁),
            ← intervalIntegral.integral_add (h0.add (hIntIn (2 * Real.pi / 3) θ₁)) (hIntIn (4 * Real.pi / 3) θ₁)]
          have hpt : ∀ θ₂, B θ₁ θ₂ * J θ₁ θ₂ + B (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) * J θ₁ θ₂ +
              B (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3) * J θ₁ θ₂ = 0 := fun θ₂ => by
            have := hShift3_B θ₁ θ₂; linear_combination J θ₁ θ₂ * this
          simp only [hpt, intervalIntegral.integral_zero]
        have hOut0 : IntervalIntegrable (fun θ₁ => ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B θ₁ θ₂ * J θ₁ θ₂) volume 0 (2 * Real.pi) := by
          simpa only [add_zero] using hIntOut 0
        calc 3 * I_BJ
            = I_BJ + I_BJ + I_BJ := by ring
          _ = (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B θ₁ θ₂ * J θ₁ θ₂) +
              (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
                B (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) * J θ₁ θ₂) +
              (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
                B (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3) * J θ₁ θ₂) := by rw [h1', h2']
          _ = ∫ θ₁ in (0 : ℝ)..(2 * Real.pi),
                ((∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B θ₁ θ₂ * J θ₁ θ₂) +
                 (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) * J θ₁ θ₂) +
                 (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3) * J θ₁ θ₂)) := by
                rw [← intervalIntegral.integral_add hOut0 (hIntOut (2 * Real.pi / 3)),
                  ← intervalIntegral.integral_add (hOut0.add (hIntOut (2 * Real.pi / 3))) (hIntOut (4 * Real.pi / 3))]
          _ = 0 := by simp only [hZeroIn, intervalIntegral.integral_zero]
      linarith
    -- Step 3: Exact Fourier inner product ∫∫ A * J = (3/2) * (2π)²!
    -- Helper: ∫∫ cos(m₁ θ₁ + n₁ θ₂) * cos(m₂ θ₁ + n₂ θ₂) = 0 unless (m₁,n₁) = ±(m₂,n₂), and = (1/2)(2π)² when equal & nonzero!
    have hCosProd : ∀ (m₁ n₁ m₂ n₂ : ℤ),
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.cos ((m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂) * Real.cos ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂)) =
        (if (m₁ + m₂ = 0 ∧ n₁ + n₂ = 0) then (2 * Real.pi) ^ 2 / 2 else 0) +
        (if (m₁ - m₂ = 0 ∧ n₁ - n₂ = 0) then (2 * Real.pi) ^ 2 / 2 else 0) := by
      intro m₁ n₁ m₂ n₂
      have hTrig : ∀ θ₁ θ₂ : ℝ,
          Real.cos ((m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂) * Real.cos ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂) =
          (1 / 2 : ℝ) * Real.cos (((m₁ + m₂ : ℤ) : ℝ) * θ₁ + ((n₁ + n₂ : ℤ) : ℝ) * θ₂) +
          (1 / 2 : ℝ) * Real.cos (((m₁ - m₂ : ℤ) : ℝ) * θ₁ + ((n₁ - n₂ : ℤ) : ℝ) * θ₂) := by
        intro θ₁ θ₂
        have ha := Real.cos_add ((m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂) ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂)
        have hs := Real.cos_sub ((m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂) ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂)
        push_cast
        have h1 : (m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂ + ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂) =
            ((m₁ : ℝ) + m₂) * θ₁ + ((n₁ : ℝ) + n₂) * θ₂ := by ring
        have h2 : (m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂ - ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂) =
            ((m₁ : ℝ) - m₂) * θ₁ + ((n₁ : ℝ) - n₂) * θ₂ := by ring
        rw [h1] at ha; rw [h2] at hs; linarith
      have hMode : ∀ (a b : ℤ),
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            Real.cos ((a : ℝ) * θ₁ + (b : ℝ) * θ₂)) =
          if (a = 0 ∧ b = 0) then (2 * Real.pi) ^ 2 else 0 := by
        intro a b
        by_cases hab : a = 0 ∧ b = 0
        · rw [if_pos hab, hab.1, hab.2]
          simp only [Int.cast_zero, zero_mul, add_zero, Real.cos_zero,
            intervalIntegral.integral_const, sub_zero, smul_eq_mul, mul_one]
          ring
        · rw [if_neg hab]
          have hOr : a ≠ 0 ∨ b ≠ 0 := by
            by_cases ha : a = 0
            · exact Or.inr (fun hb => hab ⟨ha, hb⟩)
            · exact Or.inl ha
          exact hCosZero a b hOr
      have hSplitIn : ∀ θ₁ : ℝ,
          (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            Real.cos ((m₁ : ℝ) * θ₁ + (n₁ : ℝ) * θ₂) * Real.cos ((m₂ : ℝ) * θ₁ + (n₂ : ℝ) * θ₂)) =
          (1 / 2 : ℝ) * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            Real.cos (((m₁ + m₂ : ℤ) : ℝ) * θ₁ + ((n₁ + n₂ : ℤ) : ℝ) * θ₂)) +
          (1 / 2 : ℝ) * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            Real.cos (((m₁ - m₂ : ℤ) : ℝ) * θ₁ + ((n₁ - n₂ : ℤ) : ℝ) * θ₂)) := by
        intro θ₁
        simp_rw [hTrig θ₁]
        have hi1 : IntervalIntegrable (fun θ₂ => (1 / 2 : ℝ) *
            Real.cos (((m₁ + m₂ : ℤ) : ℝ) * θ₁ + ((n₁ + n₂ : ℤ) : ℝ) * θ₂)) volume 0 (2 * Real.pi) :=
          (by fun_prop : Continuous _).intervalIntegrable _ _
        have hi2 : IntervalIntegrable (fun θ₂ => (1 / 2 : ℝ) *
            Real.cos (((m₁ - m₂ : ℤ) : ℝ) * θ₁ + ((n₁ - n₂ : ℤ) : ℝ) * θ₂)) volume 0 (2 * Real.pi) :=
          (by fun_prop : Continuous _).intervalIntegrable _ _
        rw [intervalIntegral.integral_add hi1 hi2,
          intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
      simp_rw [hSplitIn]
      have ho1 : IntervalIntegrable (fun θ₁ => (1 / 2 : ℝ) * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.cos (((m₁ + m₂ : ℤ) : ℝ) * θ₁ + ((n₁ + n₂ : ℤ) : ℝ) * θ₂))) volume 0 (2 * Real.pi) :=
        ((intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
          (by fun_prop : Continuous (fun p : ℝ × ℝ =>
            Real.cos (((m₁ + m₂ : ℤ) : ℝ) * p.1 + ((n₁ + n₂ : ℤ) : ℝ) * p.2)))
          0 (2 * Real.pi)).const_mul (1 / 2)).intervalIntegrable _ _
      have ho2 : IntervalIntegrable (fun θ₁ => (1 / 2 : ℝ) * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.cos (((m₁ - m₂ : ℤ) : ℝ) * θ₁ + ((n₁ - n₂ : ℤ) : ℝ) * θ₂))) volume 0 (2 * Real.pi) :=
        ((intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
          (by fun_prop : Continuous (fun p : ℝ × ℝ =>
            Real.cos (((m₁ - m₂ : ℤ) : ℝ) * p.1 + ((n₁ - n₂ : ℤ) : ℝ) * p.2)))
          0 (2 * Real.pi)).const_mul (1 / 2)).intervalIntegrable _ _
      rw [intervalIntegral.integral_add ho1 ho2,
        intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
        hMode (m₁ + m₂) (n₁ + n₂), hMode (m₁ - m₂) (n₁ - n₂)]
      split_ifs <;> ring
    -- Compute ∫∫ cos(m θ₁ + n θ₂) * J(θ₁, θ₂) cleanly for any mode (m, n) using F5B's exact 10-mode Fourier expansion of J!
    have hModeJ : ∀ (m n : ℤ),
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂) * J θ₁ θ₂) =
        (if m = 0 ∧ n = 0 then 6 * (2 * Real.pi) ^ 2 else 0) +
        (-4) * ((if m + 1 = 0 ∧ n + (-1) = 0 then (2 * Real.pi) ^ 2 / 2 else 0) +
                (if m - 1 = 0 ∧ n - (-1) = 0 then (2 * Real.pi) ^ 2 / 2 else 0)) +
        (-4) * ((if m + 1 = 0 ∧ n + 2 = 0 then (2 * Real.pi) ^ 2 / 2 else 0) +
                (if m - 1 = 0 ∧ n - 2 = 0 then (2 * Real.pi) ^ 2 / 2 else 0)) +
        (-4) * ((if m + 2 = 0 ∧ n + 1 = 0 then (2 * Real.pi) ^ 2 / 2 else 0) +
                (if m - 2 = 0 ∧ n - 1 = 0 then (2 * Real.pi) ^ 2 / 2 else 0)) +
        (4) * ((if m + 0 = 0 ∧ n + (-3) = 0 then (2 * Real.pi) ^ 2 / 2 else 0) +
               (if m - 0 = 0 ∧ n - (-3) = 0 then (2 * Real.pi) ^ 2 / 2 else 0)) +
        (4) * ((if m + 3 = 0 ∧ n + 0 = 0 then (2 * Real.pi) ^ 2 / 2 else 0) +
               (if m - 3 = 0 ∧ n - 0 = 0 then (2 * Real.pi) ^ 2 / 2 else 0)) +
        (4) * ((if m + 3 = 0 ∧ n + 3 = 0 then (2 * Real.pi) ^ 2 / 2 else 0) +
               (if m - 3 = 0 ∧ n - 3 = 0 then (2 * Real.pi) ^ 2 / 2 else 0)) +
        (-2) * ((if m + 2 = 0 ∧ n + (-2) = 0 then (2 * Real.pi) ^ 2 / 2 else 0) +
                (if m - 2 = 0 ∧ n - (-2) = 0 then (2 * Real.pi) ^ 2 / 2 else 0)) +
        (-2) * ((if m + 2 = 0 ∧ n + 4 = 0 then (2 * Real.pi) ^ 2 / 2 else 0) +
                (if m - 2 = 0 ∧ n - 4 = 0 then (2 * Real.pi) ^ 2 / 2 else 0)) +
        (-2) * ((if m + 4 = 0 ∧ n + 2 = 0 then (2 * Real.pi) ^ 2 / 2 else 0) +
                (if m - 4 = 0 ∧ n - 2 = 0 then (2 * Real.pi) ^ 2 / 2 else 0)) := by
      intro m n
      let c0 : ℝ → ℝ → ℝ := fun θ₁ θ₂ => Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)
      let f_mode : ℤ → ℤ → ℝ → ℝ → ℝ := fun a b θ₁ θ₂ =>
        c0 θ₁ θ₂ * Real.cos ((a : ℝ) * θ₁ + (b : ℝ) * θ₂)
      have hSplit : ∀ θ₁ θ₂ : ℝ, c0 θ₁ θ₂ * J θ₁ θ₂ =
          6 * c0 θ₁ θ₂ + (-4) * f_mode 1 (-1) θ₁ θ₂ + (-4) * f_mode 1 2 θ₁ θ₂ +
          (-4) * f_mode 2 1 θ₁ θ₂ + 4 * f_mode 0 (-3) θ₁ θ₂ + 4 * f_mode 3 0 θ₁ θ₂ +
          4 * f_mode 3 3 θ₁ θ₂ + (-2) * f_mode 2 (-2) θ₁ θ₂ + (-2) * f_mode 2 4 θ₁ θ₂ +
          (-2) * f_mode 4 2 θ₁ θ₂ := by
        intro θ₁ θ₂
        have hF := hF5B_1.2.1 θ₁ θ₂
        change J θ₁ θ₂ = _ at hF
        rw [hF]
        dsimp only [f_mode]
        have e1 : ((1 : ℤ) : ℝ) * θ₁ + ((-1 : ℤ) : ℝ) * θ₂ = θ₁ - θ₂ := by push_cast; ring
        have e2 : ((1 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂ = θ₁ + 2 * θ₂ := by push_cast; ring
        have e3 : ((2 : ℤ) : ℝ) * θ₁ + ((1 : ℤ) : ℝ) * θ₂ = 2 * θ₁ + θ₂ := by push_cast; ring
        have e4 : ((0 : ℤ) : ℝ) * θ₁ + ((-3 : ℤ) : ℝ) * θ₂ = -(3 * θ₂) := by push_cast; ring
        have e5 : ((3 : ℤ) : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂ = 3 * θ₁ := by push_cast; ring
        have e6 : ((3 : ℤ) : ℝ) * θ₁ + ((3 : ℤ) : ℝ) * θ₂ = 3 * θ₁ + 3 * θ₂ := by push_cast; ring
        have e7 : ((2 : ℤ) : ℝ) * θ₁ + ((-2 : ℤ) : ℝ) * θ₂ = 2 * θ₁ - 2 * θ₂ := by push_cast; ring
        have e8 : ((2 : ℤ) : ℝ) * θ₁ + ((4 : ℤ) : ℝ) * θ₂ = 2 * θ₁ + 4 * θ₂ := by push_cast; ring
        have e9 : ((4 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂ = 4 * θ₁ + 2 * θ₂ := by push_cast; ring
        rw [e1, e2, e3, e4, e5, e6, e7, e8, e9]; ring
      -- Helper for linear combination of two 2D continuous integrands
      have hLin2D : ∀ (F₁ F₂ : ℝ → ℝ → ℝ),
          Continuous (fun p : ℝ × ℝ => F₁ p.1 p.2) → Continuous (fun p : ℝ × ℝ => F₂ p.1 p.2) →
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (F₁ θ₁ θ₂ + F₂ θ₁ θ₂)) =
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F₁ θ₁ θ₂) +
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F₂ θ₁ θ₂) := by
        intro F₁ F₂ hC1 hC2
        have hIn : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (F₁ θ₁ θ₂ + F₂ θ₁ θ₂)) =
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F₁ θ₁ θ₂) +
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F₂ θ₁ θ₂) := fun θ₁ =>
          intervalIntegral.integral_add
            ((hC1.comp (Continuous.prodMk_right θ₁)).intervalIntegrable _ _)
            ((hC2.comp (Continuous.prodMk_right θ₁)).intervalIntegrable _ _)
        simp_rw [hIn]
        exact intervalIntegral.integral_add
          ((intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' hC1 0 (2 * Real.pi)).intervalIntegrable _ _)
          ((intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' hC2 0 (2 * Real.pi)).intervalIntegrable _ _)
      have hSmul2D : ∀ (c : ℝ) (F : ℝ → ℝ → ℝ),
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), c * F θ₁ θ₂) =
          c * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F θ₁ θ₂) := by
        intro c F
        simp_rw [intervalIntegral.integral_const_mul]
      have hC0 : Continuous (fun p : ℝ × ℝ => c0 p.1 p.2) := by dsimp only [c0]; fun_prop
      have hCf : ∀ a b : ℤ, Continuous (fun p : ℝ × ℝ => f_mode a b p.1 p.2) := fun a b => by
        dsimp only [f_mode, c0]; fun_prop
      have hEq : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), c0 θ₁ θ₂ * J θ₁ θ₂) =
          6 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), c0 θ₁ θ₂) +
          (-4) * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f_mode 1 (-1) θ₁ θ₂) +
          (-4) * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f_mode 1 2 θ₁ θ₂) +
          (-4) * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f_mode 2 1 θ₁ θ₂) +
          4 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f_mode 0 (-3) θ₁ θ₂) +
          4 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f_mode 3 0 θ₁ θ₂) +
          4 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f_mode 3 3 θ₁ θ₂) +
          (-2) * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f_mode 2 (-2) θ₁ θ₂) +
          (-2) * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f_mode 2 4 θ₁ θ₂) +
          (-2) * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f_mode 4 2 θ₁ θ₂) := by
        simp_rw [hSplit]
        repeat rw [hLin2D _ _ (by fun_prop) (by fun_prop)]
        repeat rw [hSmul2D]
      rw [hEq]
      have h0 : 6 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), c0 θ₁ θ₂) =
          if m = 0 ∧ n = 0 then 6 * (2 * Real.pi) ^ 2 else 0 := by
        dsimp only [c0]
        by_cases hmn : m = 0 ∧ n = 0
        · rw [if_pos hmn, hmn.1, hmn.2]
          simp only [Int.cast_zero, zero_mul, add_zero, Real.cos_zero,
            intervalIntegral.integral_const, sub_zero, smul_eq_mul, mul_one]
          ring
        · rw [if_neg hmn]
          have hOr : m ≠ 0 ∨ n ≠ 0 := by
            by_cases hm : m = 0
            · exact Or.inr (fun hn => hmn ⟨hm, hn⟩)
            · exact Or.inl hm
          rw [hCosZero m n hOr, mul_zero]
      rw [h0]
      dsimp only [f_mode, c0]
      rw [hCosProd m n 1 (-1), hCosProd m n 1 2, hCosProd m n 2 1,
        hCosProd m n 0 (-3), hCosProd m n 3 0, hCosProd m n 3 3,
        hCosProd m n 2 (-2), hCosProd m n 2 4, hCosProd m n 4 2]
    -- Evaluate ∫∫ A * J = (3/2) * (2π)²!
    have hAJ : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), A θ₁ θ₂ * J θ₁ θ₂) =
        (3 / 2 : ℝ) * (2 * Real.pi) ^ 2 := by
      have hLin2D : ∀ (F₁ F₂ : ℝ → ℝ → ℝ),
          Continuous (fun p : ℝ × ℝ => F₁ p.1 p.2) → Continuous (fun p : ℝ × ℝ => F₂ p.1 p.2) →
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (F₁ θ₁ θ₂ + F₂ θ₁ θ₂)) =
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F₁ θ₁ θ₂) +
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F₂ θ₁ θ₂) := by
        intro F₁ F₂ hC1 hC2
        have hIn : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (F₁ θ₁ θ₂ + F₂ θ₁ θ₂)) =
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F₁ θ₁ θ₂) +
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F₂ θ₁ θ₂) := fun θ₁ =>
          intervalIntegral.integral_add
            ((hC1.comp (Continuous.prodMk_right θ₁)).intervalIntegrable _ _)
            ((hC2.comp (Continuous.prodMk_right θ₁)).intervalIntegrable _ _)
        simp_rw [hIn]
        exact intervalIntegral.integral_add
          ((intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' hC1 0 (2 * Real.pi)).intervalIntegrable _ _)
          ((intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' hC2 0 (2 * Real.pi)).intervalIntegrable _ _)
      have hSmul2D : ∀ (c : ℝ) (F : ℝ → ℝ → ℝ),
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), c * F θ₁ θ₂) =
          c * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F θ₁ θ₂) := by
        intro c F; simp_rw [intervalIntegral.integral_const_mul]
      have hASplit : ∀ θ₁ θ₂ : ℝ, A θ₁ θ₂ * J θ₁ θ₂ =
          (3 / 2 : ℝ) * (Real.cos (((0 : ℤ) : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂) * J θ₁ θ₂) +
          (3 / 2 : ℝ) * (Real.cos (((1 : ℤ) : ℝ) * θ₁ + ((-1 : ℤ) : ℝ) * θ₂) * J θ₁ θ₂) +
          (3 / 2 : ℝ) * (Real.cos (((1 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂) * J θ₁ θ₂) +
          (3 / 2 : ℝ) * (Real.cos (((2 : ℤ) : ℝ) * θ₁ + ((1 : ℤ) : ℝ) * θ₂) * J θ₁ θ₂) +
          (1 / 4 : ℝ) * (Real.cos (((3 : ℤ) : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂) * J θ₁ θ₂) +
          (1 / 4 : ℝ) * (Real.cos (((0 : ℤ) : ℝ) * θ₁ + ((3 : ℤ) : ℝ) * θ₂) * J θ₁ θ₂) +
          (1 / 4 : ℝ) * (Real.cos (((3 : ℤ) : ℝ) * θ₁ + ((3 : ℤ) : ℝ) * θ₂) * J θ₁ θ₂) := by
        intro θ₁ θ₂
        dsimp only [A]
        have e0 : ((0 : ℤ) : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂ = 0 := by push_cast; ring
        have e1 : ((1 : ℤ) : ℝ) * θ₁ + ((-1 : ℤ) : ℝ) * θ₂ = θ₁ - θ₂ := by push_cast; ring
        have e2 : ((1 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂ = θ₁ + 2 * θ₂ := by push_cast; ring
        have e3 : ((2 : ℤ) : ℝ) * θ₁ + ((1 : ℤ) : ℝ) * θ₂ = 2 * θ₁ + θ₂ := by push_cast; ring
        have e4 : ((3 : ℤ) : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂ = 3 * θ₁ := by push_cast; ring
        have e5 : ((0 : ℤ) : ℝ) * θ₁ + ((3 : ℤ) : ℝ) * θ₂ = 3 * θ₂ := by push_cast; ring
        have e6 : ((3 : ℤ) : ℝ) * θ₁ + ((3 : ℤ) : ℝ) * θ₂ = 3 * θ₁ + 3 * θ₂ := by push_cast; ring
        rw [e0, Real.cos_zero, e1, e2, e3, e4, e5, e6]; ring
      simp_rw [hASplit]
      have hJc : Continuous (fun p : ℝ × ℝ => J p.1 p.2) := by dsimp only [J]; fun_prop
      repeat rw [hLin2D _ _ (by fun_prop) (by fun_prop)]
      repeat rw [hSmul2D]
      rw [hModeJ 0 0, hModeJ 1 (-1), hModeJ 1 2, hModeJ 2 1, hModeJ 3 0, hModeJ 0 3, hModeJ 3 3]
      norm_num
      ring
    -- Combine: χ_T2³ = (1/27) * (A + B), so W_T2(χ_T2³) = (1/(6(2π)²)) * (1/27) * ((3/2)(2π)² + 0) = 1/108!
    dsimp only [W_T2, χ_T2]
    have hpt : ∀ θ₁ θ₂ : ℝ, ((Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) / 3) ^ 3 * J θ₁ θ₂ =
        (1 / 27 : ℝ) * (A θ₁ θ₂ * J θ₁ θ₂ + B θ₁ θ₂ * J θ₁ θ₂) := by
      intro θ₁ θ₂; dsimp only [B]; ring
    simp_rw [hpt, intervalIntegral.integral_const_mul]
    have hCA : Continuous (fun p : ℝ × ℝ => A p.1 p.2 * J p.1 p.2) := by dsimp only [A, J]; fun_prop
    have hCB : Continuous (fun p : ℝ × ℝ => B p.1 p.2 * J p.1 p.2) := by dsimp only [B, A, J]; fun_prop
    have hIn : ∀ θ₁ : ℝ,
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (A θ₁ θ₂ * J θ₁ θ₂ + B θ₁ θ₂ * J θ₁ θ₂)) =
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), A θ₁ θ₂ * J θ₁ θ₂) +
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), B θ₁ θ₂ * J θ₁ θ₂) := fun θ₁ =>
      intervalIntegral.integral_add
        ((hCA.comp (Continuous.prodMk_right θ₁)).intervalIntegrable _ _)
        ((hCB.comp (Continuous.prodMk_right θ₁)).intervalIntegrable _ _)
    simp_rw [hIn]
    rw [intervalIntegral.integral_add
      ((intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' hCA 0 (2 * Real.pi)).intervalIntegrable _ _)
      ((intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' hCB 0 (2 * Real.pi)).intervalIntegrable _ _),
      hAJ, hBJ_zero, add_zero]
    have hpi : (2 * Real.pi) ^ 2 ≠ 0 := pow_ne_zero 2 (mul_ne_zero (by norm_num) Real.pi_ne_zero)
    have hcalc : (1 / (6 * (2 * Real.pi) ^ 2)) * ((1 / 27 : ℝ) * ((3 / 2 : ℝ) * (2 * Real.pi) ^ 2)) =
        (1 / 108 : ℝ) * ((2 * Real.pi) ^ 2 / (2 * Real.pi) ^ 2) := by ring
    rw [hcalc, div_self hpi, mul_one]
  exact ⟨hZ, ⟨by rw [hH0, hW0], hW0⟩, ⟨by rw [hH1, hW1], hW1⟩,
    ⟨by rw [hH2, hW2], hW2⟩, ⟨by rw [hH3, hW3], hW3⟩⟩

/-! ## Theorem 4 — Unconditional Degree-3 Polynomial `H1a` Closure & Clean Continuous Coarea Seam -/

theorem su3_weyl_pushforward_cubic_polynomial_closure_and_coarea_seam_4d
    (L : ℕ) [NeZero L] (β c₀ c₁ c₂ c₃ : ℝ) (hβ : 0 ≤ β) :
    let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    let J : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
    let χ_T2 : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) / 3
    let P : ℝ → ℝ := fun u => c₀ + c₁ * u + c₂ * u ^ 2 + c₃ * u ^ 3
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- Unconditional exact Haar = T² Weyl pushforward for EVERY degree-3 polynomial P(χ₃)!
    (∫ U : SUNGroup 3, P (sunChar 3 U) ∂μ_SU3) =
      (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          P (χ_T2 θ₁ θ₂) * J θ₁ θ₂) ∧
    (∫ U : SUNGroup 3, P (sunChar 3 U) ∂μ_SU3) = c₀ + c₂ / 18 + c₃ / 108 := by
  intro μ_SU3 J χ_T2 P
  have hT3 := su3_haar_vs_weyl_torus_exact_degree_three_moment_equivalence_4d L β hβ
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hχ_cont : Continuous (sunChar 3) := h265.1
  have hProb : IsProbabilityMeasure μ_SU3 :=
    ⟨by dsimp only [μ_SU3]; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hI0 : Integrable (fun _ : SUNGroup 3 => (1 : ℝ)) μ_SU3 := integrable_const 1
  have hI1 : Integrable (fun U : SUNGroup 3 => sunChar 3 U) μ_SU3 :=
    hχ_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hI2 : Integrable (fun U : SUNGroup 3 => (sunChar 3 U) ^ 2) μ_SU3 :=
    (hχ_cont.pow 2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hI3 : Integrable (fun U : SUNGroup 3 => (sunChar 3 U) ^ 3) μ_SU3 :=
    (hχ_cont.pow 3).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hI01 : Integrable (fun U : SUNGroup 3 => c₀ * 1 + c₁ * sunChar 3 U) μ_SU3 :=
    (hI0.const_mul c₀).add (hI1.const_mul c₁)
  have hI012 : Integrable (fun U : SUNGroup 3 => (c₀ * 1 + c₁ * sunChar 3 U) + c₂ * (sunChar 3 U) ^ 2) μ_SU3 :=
    hI01.add (hI2.const_mul c₂)
  have hHaar : (∫ U : SUNGroup 3, P (sunChar 3 U) ∂μ_SU3) = c₀ + c₂ / 18 + c₃ / 108 := by
    have hpt : (fun U : SUNGroup 3 => P (sunChar 3 U)) =
        (fun U => ((c₀ * 1 + c₁ * sunChar 3 U) + c₂ * (sunChar 3 U) ^ 2) + c₃ * (sunChar 3 U) ^ 3) := by
      funext U; dsimp only [P]; ring
    rw [hpt, MeasureTheory.integral_add hI012 (hI3.const_mul c₃),
      MeasureTheory.integral_add hI01 (hI2.const_mul c₂),
      MeasureTheory.integral_add (hI0.const_mul c₀) (hI1.const_mul c₁),
      MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul,
      MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul]
    rw [hT3.2.1.1, hT3.2.1.2, hT3.2.2.1.1, hT3.2.2.1.2,
      hT3.2.2.2.1.1, hT3.2.2.2.1.2, hT3.2.2.2.2.1, hT3.2.2.2.2.2]
    ring
  have hWeyl : (1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), P (χ_T2 θ₁ θ₂) * J θ₁ θ₂) =
      c₀ + c₂ / 18 + c₃ / 108 := by
    have hLin2D : ∀ (F₁ F₂ : ℝ → ℝ → ℝ),
        Continuous (fun p : ℝ × ℝ => F₁ p.1 p.2) → Continuous (fun p : ℝ × ℝ => F₂ p.1 p.2) →
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (F₁ θ₁ θ₂ + F₂ θ₁ θ₂)) =
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F₁ θ₁ θ₂) +
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F₂ θ₁ θ₂) := by
      intro F₁ F₂ hC1 hC2
      have hIn : ∀ θ₁ : ℝ,
          (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (F₁ θ₁ θ₂ + F₂ θ₁ θ₂)) =
          (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F₁ θ₁ θ₂) +
          (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F₂ θ₁ θ₂) := fun θ₁ =>
        intervalIntegral.integral_add
          ((hC1.comp (Continuous.prodMk_right θ₁)).intervalIntegrable _ _)
          ((hC2.comp (Continuous.prodMk_right θ₁)).intervalIntegrable _ _)
      simp_rw [hIn]
      exact intervalIntegral.integral_add
        ((intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' hC1 0 (2 * Real.pi)).intervalIntegrable _ _)
        ((intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' hC2 0 (2 * Real.pi)).intervalIntegrable _ _)
    have hSmul2D : ∀ (c : ℝ) (F : ℝ → ℝ → ℝ),
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), c * F θ₁ θ₂) =
        c * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F θ₁ θ₂) := by
      intro c F; simp_rw [intervalIntegral.integral_const_mul]
    have hpt : ∀ θ₁ θ₂ : ℝ, P (χ_T2 θ₁ θ₂) * J θ₁ θ₂ =
        ((c₀ * ((1 : ℝ) * J θ₁ θ₂) + c₁ * (χ_T2 θ₁ θ₂ * J θ₁ θ₂)) +
          c₂ * ((χ_T2 θ₁ θ₂) ^ 2 * J θ₁ θ₂)) + c₃ * ((χ_T2 θ₁ θ₂) ^ 3 * J θ₁ θ₂) := by
      intro θ₁ θ₂; dsimp only [P]; ring
    simp_rw [hpt]
    have hJc : Continuous (fun p : ℝ × ℝ => J p.1 p.2) := by dsimp only [J]; fun_prop
    have hχc : Continuous (fun p : ℝ × ℝ => χ_T2 p.1 p.2) := by dsimp only [χ_T2]; fun_prop
    rw [hLin2D _ _ (by fun_prop) (by fun_prop), hLin2D _ _ (by fun_prop) (by fun_prop),
      hLin2D _ _ (by fun_prop) (by fun_prop),
      hSmul2D c₀ (fun θ₁ θ₂ => (1 : ℝ) * J θ₁ θ₂),
      hSmul2D c₁ (fun θ₁ θ₂ => χ_T2 θ₁ θ₂ * J θ₁ θ₂),
      hSmul2D c₂ (fun θ₁ θ₂ => (χ_T2 θ₁ θ₂) ^ 2 * J θ₁ θ₂),
      hSmul2D c₃ (fun θ₁ θ₂ => (χ_T2 θ₁ θ₂) ^ 3 * J θ₁ θ₂)]
    have hDist : ∀ a b c d k : ℝ,
        k * (((c₀ * a + c₁ * b) + c₂ * c) + c₃ * d) =
        c₀ * (k * a) + c₁ * (k * b) + c₂ * (k * c) + c₃ * (k * d) := fun _ _ _ _ _ => by ring
    rw [hDist]
    have hw0 : (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (1 : ℝ) * J θ₁ θ₂) = 1 :=
      hT3.2.1.2
    have hw1 : (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), χ_T2 θ₁ θ₂ * J θ₁ θ₂) = 0 :=
      hT3.2.2.1.2
    have hw2 : (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (χ_T2 θ₁ θ₂) ^ 2 * J θ₁ θ₂) = 1 / 18 :=
      hT3.2.2.2.1.2
    have hw3 : (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (χ_T2 θ₁ θ₂) ^ 3 * J θ₁ θ₂) = 1 / 108 :=
      hT3.2.2.2.2.2
    rw [hw0, hw1, hw2, hw3]
    ring
  exact ⟨hT3.1, by rw [hHaar, hWeyl], hHaar⟩

/-! ## Theorem 5 — Milestone F47 Capstone (`H1a` Fiber & Weyl Pushforward + Strict Tier-2 Lock) -/

theorem milestone_f47_su3_weyl_fiber_and_haar_pushforward_capstone_4d
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L) (β M_F : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_bound : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω| ≤ M_F) :
    (∀ V : SUNGroup 3, ‖(V.1 0 0 : ℂ)‖ ^ 2 + ‖(V.1 1 0 : ℂ)‖ ^ 2 + ‖(V.1 2 0 : ℂ)‖ ^ 2 = 1) ∧
    ((∫ V : SUNGroup 3, (sunChar 3 V) ^ 3 ∂(haarMeasure (⊤ : PositiveCompacts (SUNGroup 3)))) = 1 / 108) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h1 := su3_block_su2_embedding_and_s5_column_fibration_4d L β hβ
  have h3 := su3_haar_vs_weyl_torus_exact_degree_three_moment_equivalence_4d L β hβ
  have hF40 := milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
    L hL2 β M_F hβ g U F hF_cont hF_bound 1
  exact ⟨h1.2.1, by rw [h3.2.2.2.2.1, h3.2.2.2.2.2], hF40.2.2.1, hF40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF47SU3LieGroupWeylFiberAndHaarPushforwardBridge

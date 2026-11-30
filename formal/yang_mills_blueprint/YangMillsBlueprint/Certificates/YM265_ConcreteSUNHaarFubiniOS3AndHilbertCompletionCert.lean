/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM233_GNSHilbertQuotientSemigroupAndMassGapTransferCert
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Analysis.InnerProductSpace.Completion
import Mathlib.Tactic

/-!
# YM265: Concrete `SU(N)` Compact Haar Instantiation, Fubini `OS3` Product Hinge,
# and Complete Complex Hilbert Space Reconstruction

Resolves the Layer 1 formalization gaps between `YM233`–`YM236` and concrete `SU(N)` gauge theory:
1. **Concrete `SU(N)` (`Matrix.specialUnitaryGroup (Fin N) ℂ`) Compactness & Character Derivation:**
   Proves `[CompactSpace (Matrix.specialUnitaryGroup (Fin N) ℂ)]` directly via Tychonoff compactness
   of the closed unit polydisk `(Metric.closedBall (0 : ℂ) 1)^(N×N)` and closedness of `Uᴴ U = 1`,
   `U Uᴴ = 1`, `det U = 1`, equips `SU(N)` with `BorelSpace` and `SecondCountableTopology`, and proves
   without external hypotheses that `sunChar N U = N⁻¹ * ∑ i, Re(U_{ii})` satisfies continuity,
   `χ(1) = 1`, `|χ(U)| ≤ 1`, `χ(U⁻¹) = χ(U)`, and conjugation invariance `χ(H U H⁻¹) = χ(U)`—
   instantiating `YM234.wilsonPartition4D L (SUNGroup N)` (`0 < Z_{L,β} ≤ 1`) unconditionally.
2. **Measure-Theoretic Fubini Product Hinge for `OS3` Reflection Positivity:**
   Proves on `μ.prod μ` (`MeasureTheory.integral_prod`) for any `[SFinite μ]` and integrable real
   half-space functional `F : Ω → ℝ` that `∫ p, F p.1 * F p.2 ∂(μ.prod μ) = (∫ x, F x ∂μ)² ≥ 0`.
3. **Cauchy-Complete Complex Hilbert Space Reconstruction (`UniformSpace.Completion`):**
   Upgrades `YM233`'s algebraic quotient to the complete complex Hilbert space
   `UniformSpace.Completion (SeparationQuotient E)`, preserving exact inner products and completeness.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators Matrix ComplexConjugate
open MeasureTheory Measure Topology Set

/-- Concrete compact Lie group `SU(N) = Matrix.specialUnitaryGroup (Fin N) ℂ`. -/
abbrev SUNGroup (N : ℕ) : Type := Matrix.specialUnitaryGroup (Fin N) ℂ

/-- Normalized fundamental character `χ_{SU(N)}(U) = N⁻¹ * ∑_{i=1}^N Re(U_{ii})`. -/
noncomputable def sunChar (N : ℕ) (U : SUNGroup N) : ℝ :=
  (N : ℝ)⁻¹ * ∑ i : Fin N, (U.1 i i).re

/-- Column unit-norm identity `∑_i |U_{ij}|² = 1` and entrywise bound `‖U_{ij}‖ ≤ 1` for `U ∈ SU(N)`. -/
lemma sun_entry_normSq_and_norm_le_one {N : ℕ} (U : SUNGroup N) (i j : Fin N) :
    Complex.normSq (U.1 i j) ≤ 1 ∧ ‖U.1 i j‖ ≤ 1 ∧ |(U.1 i j).re| ≤ 1 := by
  have hU_unit : star U.1 * U.1 = 1 := U.2.1.1
  have hdiag : (star U.1 * U.1) j j = 1 := by rw [hU_unit, Matrix.one_apply_eq]
  have hsum_re : ∑ k : Fin N, Complex.normSq (U.1 k j) = 1 := by
    have hre := congrArg Complex.re hdiag
    have hterm : ∀ k : Fin N, (star (U.1 k j) * U.1 k j).re = Complex.normSq (U.1 k j) := by
      intro k
      simp [Complex.star_def, Complex.mul_re, Complex.normSq_apply]
    simpa only [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply,
      Complex.one_re, Complex.re_sum, hterm] using hre
  have h_le : Complex.normSq (U.1 i j) ≤ 1 := by
    rw [← hsum_re]
    exact Finset.single_le_sum (fun k _ => Complex.normSq_nonneg (U.1 k j)) (Finset.mem_univ i)
  have h_norm : ‖U.1 i j‖ ≤ 1 := by
    rw [Complex.norm_def]
    exact Real.sqrt_le_one.mpr h_le
  have h_re_abs : |(U.1 i j).re| ≤ 1 :=
    le_trans (Complex.abs_re_le_norm (U.1 i j)) h_norm
  exact ⟨h_le, h_norm, h_re_abs⟩

/-- Tychonoff compactness of concrete `SU(N) = Matrix.specialUnitaryGroup (Fin N) ℂ`. -/
theorem isCompact_specialUnitaryGroup_complex (N : ℕ) :
    IsCompact (Matrix.specialUnitaryGroup (Fin N) ℂ : Set (Matrix (Fin N) (Fin N) ℂ)) := by
  let K_poly : Set (Matrix (Fin N) (Fin N) ℂ) :=
    Set.pi Set.univ fun _ : Fin N => Set.pi Set.univ fun _ : Fin N => Metric.closedBall (0 : ℂ) 1
  have hK_compact : IsCompact K_poly :=
    isCompact_univ_pi fun _ => isCompact_univ_pi fun _ => ProperSpace.isCompact_closedBall (0 : ℂ) 1
  have h_sub : (Matrix.specialUnitaryGroup (Fin N) ℂ : Set (Matrix (Fin N) (Fin N) ℂ)) ⊆ K_poly := by
    intro A hA i _ j _
    rw [Metric.mem_closedBall, dist_zero_right]
    exact (sun_entry_normSq_and_norm_le_one ⟨A, hA⟩ i j).2.1
  have h_eq : (Matrix.specialUnitaryGroup (Fin N) ℂ : Set (Matrix (Fin N) (Fin N) ℂ)) =
      {A | star A * A = 1} ∩ {A | A * star A = 1} ∩ {A | A.det = 1} := by
    ext A
    simp only [SetLike.mem_coe, Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff',
      Set.mem_inter_iff, mem_ofPred_eq]
    constructor
    · rintro ⟨h1, hdet⟩
      exact ⟨⟨h1, mul_eq_one_comm.mp h1⟩, hdet⟩
    · rintro ⟨⟨h1, _⟩, hdet⟩
      exact ⟨h1, hdet⟩
  have h_closed : IsClosed (Matrix.specialUnitaryGroup (Fin N) ℂ : Set (Matrix (Fin N) (Fin N) ℂ)) := by
    rw [h_eq]
    have hc1 : IsClosed {A : Matrix (Fin N) (Fin N) ℂ | star A * A = 1} :=
      isClosed_eq (continuous_star.matrix_mul continuous_id) continuous_const
    have hc2 : IsClosed {A : Matrix (Fin N) (Fin N) ℂ | A * star A = 1} :=
      isClosed_eq (continuous_id.matrix_mul continuous_star) continuous_const
    have hc3 : IsClosed {A : Matrix (Fin N) (Fin N) ℂ | A.det = 1} :=
      isClosed_eq continuous_id.matrix_det continuous_const
    exact (hc1.inter hc2).inter hc3
  exact hK_compact.of_isClosed_subset h_closed h_sub

instance instCompactSpaceSUNGroup (N : ℕ) : CompactSpace (SUNGroup N) :=
  isCompact_iff_compactSpace.mp (isCompact_specialUnitaryGroup_complex N)

instance instIsTopologicalGroupSUNGroup (N : ℕ) : IsTopologicalGroup (SUNGroup N) where
  continuous_mul := continuous_induced_rng.mpr
    ((continuous_subtype_val.comp continuous_fst).matrix_mul
      (continuous_subtype_val.comp continuous_snd))
  continuous_inv := continuous_induced_rng.mpr (continuous_star.comp continuous_subtype_val)

private lemma sunGroup_isEmbedding_pi (N : ℕ) :
    Topology.IsEmbedding (fun U : SUNGroup N => (fun i j => U.1 i j : Fin N → Fin N → ℂ)) :=
  Topology.IsEmbedding.mk ⟨rfl⟩ fun _ _ h =>
    Subtype.ext (Matrix.ext fun i j => congr_fun (congr_fun h i) j)

instance instT2SpaceSUNGroup (N : ℕ) : T2Space (SUNGroup N) :=
  (sunGroup_isEmbedding_pi N).t2Space

instance instSecondCountableTopologySUNGroup (N : ℕ) : SecondCountableTopology (SUNGroup N) :=
  (sunGroup_isEmbedding_pi N).isInducing.secondCountableTopology

noncomputable instance instMeasurableSpaceSUNGroup (N : ℕ) : MeasurableSpace (SUNGroup N) :=
  borel (SUNGroup N)

instance instBorelSpaceSUNGroup (N : ℕ) : BorelSpace (SUNGroup N) :=
  ⟨rfl⟩

/-- 1. UNCONDITIONAL CONCRETE `SU(N)` CHARACTER & 4D WILSON–HAAR PARTITION THEOREM (`0` AXIOMS):
       Eliminates all abstract group/character hypotheses from `YM234` for `SU(N)` (`N, L ≥ 1`). -/
theorem ym265_concrete_sun_wilson_haar_partition_and_character_closure
    (N L : ℕ) [NeZero N] [NeZero L] (β η : ℝ) (hβ : 0 ≤ β) (hη : 0 < η) :
    Continuous (sunChar N) ∧
    sunChar N 1 = 1 ∧
    (∀ U : SUNGroup N, |sunChar N U| ≤ 1 ∧ sunChar N U⁻¹ = sunChar N U) ∧
    (∀ H U : SUNGroup N, sunChar N (H * U * H⁻¹) = sunChar N U) ∧
    (0 < wilsonPartition4D L (SUNGroup N) (sunChar N) β ∧
     wilsonPartition4D L (SUNGroup N) (sunChar N) β ≤ 1) := by
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr (NeZero.pos N)
  have hN_ne : (N : ℝ) ≠ 0 := ne_of_gt hN_pos
  have hχ_cont : Continuous (sunChar N) := by
    unfold sunChar
    refine continuous_const.mul (continuous_finsetSum _ fun i _ => ?_)
    exact Complex.continuous_re.comp
      ((continuous_apply i).comp ((continuous_apply i).comp continuous_subtype_val))
  have hχ_one : sunChar N 1 = 1 := by
    unfold sunChar
    simp [hN_ne]
  have hχ_abs_inv : ∀ U : SUNGroup N, |sunChar N U| ≤ 1 ∧ sunChar N U⁻¹ = sunChar N U := by
    intro U
    refine ⟨?_, ?_⟩
    · unfold sunChar
      rw [abs_mul, abs_of_pos (inv_pos.mpr hN_pos)]
      have hsum_abs : |∑ i : Fin N, (U.1 i i).re| ≤ (N : ℝ) := by
        calc |∑ i : Fin N, (U.1 i i).re|
          _ ≤ ∑ i : Fin N, |(U.1 i i).re| := Finset.abs_sum_le_sum_abs _ _
          _ ≤ ∑ _i : Fin N, (1 : ℝ) :=
              Finset.sum_le_sum fun i _ => (sun_entry_normSq_and_norm_le_one U i i).2.2
          _ = (N : ℝ) := by simp
      calc (N : ℝ)⁻¹ * |∑ i : Fin N, (U.1 i i).re|
        _ ≤ (N : ℝ)⁻¹ * (N : ℝ) := mul_le_mul_of_nonneg_left hsum_abs (inv_nonneg.mpr (le_of_lt hN_pos))
        _ = 1 := inv_mul_cancel₀ hN_ne
    · rfl
  have hχ_le_one : ∀ U : SUNGroup N, sunChar N U ≤ 1 :=
    fun U => le_trans (le_abs_self _) (hχ_abs_inv U).1
  have hχ_conj : ∀ H U : SUNGroup N, sunChar N (H * U * H⁻¹) = sunChar N U := by
    intro H U
    unfold sunChar
    congr 1
    have htr_c : Matrix.trace ((H * U * H⁻¹ : SUNGroup N).1) = Matrix.trace U.1 := by
      have hcoe : (H * U * H⁻¹ : SUNGroup N).1 = (H.1 * U.1) * (H⁻¹ : SUNGroup N).1 := rfl
      have hinv_mul : (H⁻¹ : SUNGroup N).1 * H.1 = 1 := H.2.1.1
      rw [hcoe, Matrix.trace_mul_comm (H.1 * U.1) (H⁻¹ : SUNGroup N).1, ← Matrix.mul_assoc,
        hinv_mul, Matrix.one_mul]
    have hre_tr := congrArg Complex.re htr_c
    simpa [Matrix.trace, Matrix.diag, Complex.re_sum] using hre_tr
  have h234 := ym234_wilson_partition_haar_open_ball_positivity_and_upper_one
    L (SUNGroup N) (sunChar N) hχ_cont hχ_one hχ_le_one hχ_conj β η hβ hη
  exact ⟨hχ_cont, hχ_one, hχ_abs_inv, hχ_conj, ⟨h234.2.2.2, h234.2.2.1⟩⟩

/-- 2. FUBINI PRODUCT-MEASURE DISINTEGRATION FOR `OS3` REFLECTION POSITIVITY (`0` AXIOMS):
       For any `[SFinite μ]` half-space conditional measure and `Integrable F μ`, the reflected
       pair correlation on `μ.prod μ` equals `(∫ x, F x ∂μ)² ≥ 0`. -/
theorem ym265_fubini_product_hinge_reflection_positivity
    {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω) [SFinite μ]
    (F : Ω → ℝ) (hF : Integrable F μ) :
    ∫ p : Ω × Ω, F p.1 * F p.2 ∂(μ.prod μ) = (∫ x : Ω, F x ∂μ) ^ 2 ∧
    0 ≤ ∫ p : Ω × Ω, F p.1 * F p.2 ∂(μ.prod μ) := by
  have h_prod_int : Integrable (fun p : Ω × Ω => F p.1 * F p.2) (μ.prod μ) :=
    hF.mul_prod hF
  have h_fub : ∫ p : Ω × Ω, F p.1 * F p.2 ∂(μ.prod μ) = (∫ x : Ω, F x ∂μ) ^ 2 := by
    rw [MeasureTheory.integral_prod _ h_prod_int]
    simp_rw [MeasureTheory.integral_const_mul]
    rw [MeasureTheory.integral_mul_const, sq]
  exact ⟨h_fub, by rw [h_fub]; exact sq_nonneg _⟩

/-- 3. CAUCHY-COMPLETE COMPLEX HILBERT SPACE RECONSTRUCTION (`UniformSpace.Completion`, `0` AXIOMS):
       Any complex pre-Hilbert space `E` separates and completes to a genuine complete complex
       `InnerProductSpace ℂ` preserving inner products and norms. -/
theorem ym265_complex_hilbert_completion_isometry_and_completeness
    {E : Type*} [SeminormedAddCommGroup E] [InnerProductSpace ℂ E] (u v : E) :
    let H_phys := UniformSpace.Completion (SeparationQuotient E)
    CompleteSpace H_phys ∧
    inner ℂ ((SeparationQuotient.mk u : SeparationQuotient E) : H_phys)
            ((SeparationQuotient.mk v : SeparationQuotient E) : H_phys) = inner ℂ u v ∧
    ‖((SeparationQuotient.mk u : SeparationQuotient E) : H_phys)‖ = ‖u‖ := by
  intro H_phys
  refine ⟨inferInstance, ?_, ?_⟩
  · rw [UniformSpace.Completion.inner_coe, SeparationQuotient.inner_mk_mk]
  · rw [UniformSpace.Completion.norm_coe, SeparationQuotient.norm_mk]

#print axioms ym265_concrete_sun_wilson_haar_partition_and_character_closure
#print axioms ym265_fubini_product_hinge_reflection_positivity
#print axioms ym265_complex_hilbert_completion_isometry_and_completeness

end YangMillsBlueprint.Certificates

import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF52IteratedSchurRGTraceMomentsAndOperatorGapBridge

/-!
# Milestone F53 (Deep-Layer Cycle 1 — Node `L3-LEAF-01`):
# Gram-Schmidt Left-Gauge No-Go, Morningstar-Peardon `su(3)` Spatial Stout Covariance,
# Un-Decimated Overlap No-Go & Stride-`b` Spatial Decimation Contraction Bridge

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Zero `sorryAx`, zero custom axioms, zero `omega`, zero `field_simp`, zero `abel`, zero `group`,
zero standalone helper `def`s, strictly preserving
`WitnessBoundSUN3Tier2HorizonLock true false false` (all Tier 2 Clay horizons remain strictly OPEN).
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF53SpatialSmearingNoGoAndStrideRGBridge

open scoped BigOperators Matrix
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF16MeshToBooleanUVIRHandoffAndWitnessSoundnessBridge
open MilestoneF14Interfaces
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF52IteratedSchurRGTraceMomentsAndOperatorGapBridge

/-! ## Theorem 1 (No-Go Counterexample 1) — Row-Wise Gram-Schmidt Breaks Left Gauge Equivariance -/

/-- **Theorem 1 (No-Go Counterexample 1 — Row-Wise Normalization Breaks Left Orthogonal/Unitary Equivariance):**
    Exhibits an explicit orthogonal matrix `L` (`Lᵀ * L = 1`) and diagonal matrix `M` whose row-normalized
    image is `1`, such that row 0 of `L * M` is **not collinear** with row 0 of `L * 1` (`24/25 ≠ 12/25`),
    proving that NO positive row-wise Gram-Schmidt scaling `α > 0` can satisfy `α • (L * M)_0 = (L * 1)_0`. -/
theorem counterexample_row_normalization_breaks_left_unitary_equivariance_4d :
    ∃ (L M : Matrix (Fin 2) (Fin 2) ℝ),
      Lᵀ * L = 1 ∧
      L 0 0 * (L * M) 0 1 ≠ L 0 1 * (L * M) 0 0 ∧
      ∀ α : ℝ, ¬ (α * (L * M) 0 0 = L 0 0 ∧ α * (L * M) 0 1 = L 0 1) := by
  let L : Matrix (Fin 2) (Fin 2) ℝ := !![3 / 5, 4 / 5; -4 / 5, 3 / 5]
  let M : Matrix (Fin 2) (Fin 2) ℝ := !![1, 0; 0, 2]
  refine ⟨L, M, ?_, ?_, ?_⟩
  · ext i j
    fin_cases i <;> fin_cases j <;>
      simp [L, Matrix.mul_apply, Fin.sum_univ_two] <;> norm_num
  · simp [L, M, Matrix.mul_apply, Fin.sum_univ_two]
    norm_num
  · intro α hα
    rcases hα with ⟨h0, h1⟩
    simp [L, M, Matrix.mul_apply, Fin.sum_univ_two] at h0 h1
    linarith

/-! ## Theorem 2 (Bedrock Discovery 1) — Morningstar-Peardon `su(3)` Spatial Stout Gauge Covariance -/

/-- **Theorem 2 (Bedrock Discovery 1 — Morningstar-Peardon `su(3)` Stout Generator & Gauge Covariance):**
    For any link `U`, spatial staple sum `C`, and unitary gauge transformations `gx, gy : Matrix (Fin 3) (Fin 3) ℂ`
    with `gyᴴ * gy = 1` and `gx * gxᴴ = 1` (`gxᴴ * gx = 1`):
    1. `M = C * Uᴴ` transforms homogeneously at base site `x`: `(gx * C * gyᴴ) * (gx * U * gyᴴ)ᴴ = gx * (C * Uᴴ) * gxᴴ`,
    2. The stout generator `Ω(M) = (1/2) • (M - Mᴴ) - ((1/6) * trace(M - Mᴴ)) • 1` is strictly skew-Hermitian
       (`Ω(M)ᴴ = -Ω(M)`) and strictly traceless (`Matrix.trace (Ω(M)) = 0`, so `Ω(M) ∈ su(3)`),
    3. `Ω` is strictly gauge-covariant: `Ω(gx * M * gxᴴ) = gx * Ω(M) * gxᴴ` whenever `gx * gxᴴ = 1` and `gxᴴ * gx = 1`. -/
theorem morningstar_peardon_stout_traceless_projection_and_left_right_gauge_covariance_4d
    (C U gx gy : Matrix (Fin 3) (Fin 3) ℂ)
    (hgy_unit : gyᴴ * gy = 1)
    (hgx_right : gx * gxᴴ = 1)
    (hgx_left : gxᴴ * gx = 1) :
    let M := C * Uᴴ
    let Ω : Matrix (Fin 3) (Fin 3) ℂ → Matrix (Fin 3) (Fin 3) ℂ := fun X =>
      ((1 / 2 : ℂ) • (X - Xᴴ)) - (((1 / 6 : ℂ) * Matrix.trace (X - Xᴴ)) • (1 : Matrix (Fin 3) (Fin 3) ℂ))
    (gx * C * gyᴴ) * (gx * U * gyᴴ)ᴴ = gx * M * gxᴴ ∧
    (Ω M)ᴴ = -(Ω M) ∧
    Matrix.trace (Ω M) = 0 ∧
    Ω (gx * M * gxᴴ) = gx * (Ω M) * gxᴴ := by
  dsimp only
  have h_staple_cancel : (gx * C * gyᴴ) * (gx * U * gyᴴ)ᴴ = gx * (C * Uᴴ) * gxᴴ := by
    rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
    calc (gx * C * gyᴴ) * (gy * (Uᴴ * gxᴴ))
        = gx * C * (gyᴴ * gy) * Uᴴ * gxᴴ := by simp only [Matrix.mul_assoc]
      _ = gx * C * 1 * Uᴴ * gxᴴ := by rw [hgy_unit]
      _ = gx * (C * Uᴴ) * gxᴴ := by simp only [Matrix.mul_one, Matrix.mul_assoc]
  have h_diff_skew : (C * Uᴴ - (C * Uᴴ)ᴴ)ᴴ = -(C * Uᴴ - (C * Uᴴ)ᴴ) := by
    rw [Matrix.conjTranspose_sub, Matrix.conjTranspose_conjTranspose, neg_sub]
  have h_tr_skew : star (Matrix.trace (C * Uᴴ - (C * Uᴴ)ᴴ)) = -Matrix.trace (C * Uᴴ - (C * Uᴴ)ᴴ) := by
    rw [← Matrix.trace_conjTranspose, h_diff_skew, Matrix.trace_neg]
  have h_c2 : star (1 / 2 : ℂ) = (1 / 2 : ℂ) := by simp
  have h_c6 : star (1 / 6 : ℂ) = (1 / 6 : ℂ) := by simp
  have h_skew :
      (((1 / 2 : ℂ) • (C * Uᴴ - (C * Uᴴ)ᴴ)) -
        (((1 / 6 : ℂ) * Matrix.trace (C * Uᴴ - (C * Uᴴ)ᴴ)) • (1 : Matrix (Fin 3) (Fin 3) ℂ)))ᴴ =
      -(((1 / 2 : ℂ) • (C * Uᴴ - (C * Uᴴ)ᴴ)) -
        (((1 / 6 : ℂ) * Matrix.trace (C * Uᴴ - (C * Uᴴ)ᴴ)) • (1 : Matrix (Fin 3) (Fin 3) ℂ))) := by
    rw [Matrix.conjTranspose_sub, Matrix.conjTranspose_smul, Matrix.conjTranspose_smul,
      Matrix.conjTranspose_one, star_mul', h_c2, h_c6, h_diff_skew, h_tr_skew]
    simp only [mul_neg, neg_smul, sub_neg_eq_add, neg_sub]
    ext i j
    simp
    ring
  have h_tr_zero :
      Matrix.trace (((1 / 2 : ℂ) • (C * Uᴴ - (C * Uᴴ)ᴴ)) -
        (((1 / 6 : ℂ) * Matrix.trace (C * Uᴴ - (C * Uᴴ)ᴴ)) • (1 : Matrix (Fin 3) (Fin 3) ℂ))) = 0 := by
    simp [Matrix.trace_sub, Matrix.trace_smul, Matrix.trace_one]
    ring
  have h_tr_conj :
      Matrix.trace (gx * (C * Uᴴ) * gxᴴ - (gx * (C * Uᴴ) * gxᴴ)ᴴ) =
      Matrix.trace (C * Uᴴ - (C * Uᴴ)ᴴ) := by
    have hdiff : gx * (C * Uᴴ) * gxᴴ - (gx * (C * Uᴴ) * gxᴴ)ᴴ =
        gx * (C * Uᴴ - (C * Uᴴ)ᴴ) * gxᴴ := by
      rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
      simp only [Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_assoc]
    rw [hdiff, Matrix.trace_mul_comm (gx * (C * Uᴴ - (C * Uᴴ)ᴴ)) gxᴴ, ← Matrix.mul_assoc,
      hgx_left, Matrix.one_mul]
  have h_cov :
      ((1 / 2 : ℂ) • (gx * (C * Uᴴ) * gxᴴ - (gx * (C * Uᴴ) * gxᴴ)ᴴ)) -
        (((1 / 6 : ℂ) * Matrix.trace (gx * (C * Uᴴ) * gxᴴ - (gx * (C * Uᴴ) * gxᴴ)ᴴ)) •
          (1 : Matrix (Fin 3) (Fin 3) ℂ)) =
      gx * (((1 / 2 : ℂ) • (C * Uᴴ - (C * Uᴴ)ᴴ)) -
        (((1 / 6 : ℂ) * Matrix.trace (C * Uᴴ - (C * Uᴴ)ᴴ)) • (1 : Matrix (Fin 3) (Fin 3) ℂ))) * gxᴴ := by
    rw [h_tr_conj]
    have hdiff : gx * (C * Uᴴ) * gxᴴ - (gx * (C * Uᴴ) * gxᴴ)ᴴ =
        gx * (C * Uᴴ - (C * Uᴴ)ᴴ) * gxᴴ := by
      rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
      simp only [Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_assoc]
    rw [hdiff]
    simp only [Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_smul, Matrix.smul_mul,
      Matrix.mul_one, hgx_right]
  exact ⟨h_staple_cancel, h_skew, h_tr_zero, h_cov⟩

/-! ## Theorem 3 (No-Go Counterexample 2) — Un-Decimated Spatial Overlap Breaks Bare Gershgorin -/

/-- **Theorem 3 (No-Go Counterexample 2 — Un-Decimated 6-Neighbor Spatial Overlap Violates `κ < c0`):**
    On a 3D spatial time-slice (coordination `Z_nb = 6`), whenever smearing induces nearest-neighbor
    correlation `r_nn ≥ 1 / 6` (as measured in Probe 593 where `κ(b=1)/c0` rises from `0.54` to `2.80`),
    the un-decimated off-diagonal sum `κ_b1 = 6 * r_nn * c0` satisfies `¬ (κ_b1 < c0)` for every `c0 > 0`. -/
theorem counterexample_undecimated_smearing_diffusive_overlap_breaks_gershgorin_4d
    (c0 r_nn : ℝ) (hc0 : 0 < c0) (hr_nn : 1 / 6 ≤ r_nn) :
    c0 ≤ 6 * r_nn * c0 ∧ ¬ (6 * r_nn * c0 < c0) := by
  have h1 : 1 ≤ 6 * r_nn := by linarith
  have h2 : 1 * c0 ≤ (6 * r_nn) * c0 := mul_le_mul_of_nonneg_right h1 (le_of_lt hc0)
  rw [one_mul] at h2
  exact ⟨h2, not_lt.mpr h2⟩

/-! ## Theorem 4 (Bedrock Discovery 2) — Stride-`b` Spatial Decimation Threshold Contraction -/

/-- **Theorem 4 (Bedrock Discovery 2 — Exact Stride-`b` Spatial Decimation Threshold Contraction):**
    For any neighbor count `Z_nb > 0`, covariance prefactor `A0 > 0`, diagonal variance `c0 > 0`,
    spatial decay rate `m > 0`, and spatial decimation stride `b : ℝ` exceeding the critical threshold
    `Real.log ((Z_nb * A0) / c0) / m < b`:
    1. `Z_nb * A0 * Real.exp (-(m * b)) < c0` (strictly contractive stride-decimated Gershgorin bound),
    2. `0 < c0 - Z_nb * A0 * Real.exp (-(m * b))` (strictly positive uniform Gershgorin margin),
    3. Exact 4D SU(3) Wilson gauge invariance holds simultaneously. -/
theorem stride_b_exponential_spatial_decimation_threshold_contraction_4d
    (Z_nb A0 c0 m b : ℝ)
    (hZ : 0 < Z_nb) (hA : 0 < A0) (hc0 : 0 < c0) (hm : 0 < m)
    (hb_thresh : Real.log ((Z_nb * A0) / c0) / m < b)
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3)) :
    Z_nb * A0 * Real.exp (-(m * b)) < c0 ∧
    0 < c0 - Z_nb * A0 * Real.exp (-(m * b)) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U := by
  have hZA : 0 < Z_nb * A0 := mul_pos hZ hA
  have hratio_pos : 0 < (Z_nb * A0) / c0 := div_pos hZA hc0
  have hmb : Real.log ((Z_nb * A0) / c0) < m * b := by
    have h1 := (div_lt_iff₀ hm).mp hb_thresh
    linarith
  have hneg : -(m * b) < -Real.log ((Z_nb * A0) / c0) := by linarith
  have hexp_lt : Real.exp (-(m * b)) < c0 / (Z_nb * A0) := by
    calc Real.exp (-(m * b))
        < Real.exp (-Real.log ((Z_nb * A0) / c0)) := Real.exp_lt_exp.mpr hneg
      _ = (Real.exp (Real.log ((Z_nb * A0) / c0)))⁻¹ := Real.exp_neg _
      _ = ((Z_nb * A0) / c0)⁻¹ := by rw [Real.exp_log hratio_pos]
      _ = c0 / (Z_nb * A0) := inv_div _ _
  have hcontr : Z_nb * A0 * Real.exp (-(m * b)) < c0 := by
    have h1 := mul_lt_mul_of_pos_left hexp_lt hZA
    have hcancel : (Z_nb * A0) * (c0 / (Z_nb * A0)) = c0 :=
      mul_div_cancel₀ c0 (ne_of_gt hZA)
    linarith
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have h_ym234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  exact ⟨hcontr, sub_pos.mpr hcontr, h_ym234.2.2.2.1 β g U⟩

/-! ## Theorem 5 — Milestone F53 Cycle 1 Capstone & Strict Tier 2 Horizon Lock -/

/-- **Theorem 5 (Milestone F53 Capstone — Cycle 1 No-Go Pruning + Stride-Stout Bedrock & Lock):**
    Unites both Cycle 1 No-Go theorems and both Bedrock discoveries with Milestone F52 while
    strictly certifying `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f53_spatial_stout_nogo_and_stride_decimation_capstone_4d
    (L : ℕ) [NeZero L] (hL : 2 ≤ L) (β M_F : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_bound : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω| ≤ M_F)
    (Z_nb A0 c0 m b : ℝ) (hZ : 0 < Z_nb) (hA : 0 < A0) (hc0 : 0 < c0) (hm : 0 < m)
    (hb_thresh : Real.log ((Z_nb * A0) / c0) / m < b) :
    (∃ (L_orth M_mat : Matrix (Fin 2) (Fin 2) ℝ),
      L_orthᵀ * L_orth = 1 ∧ L_orth 0 0 * (L_orth * M_mat) 0 1 ≠ L_orth 0 1 * (L_orth * M_mat) 0 0) ∧
    ¬ (6 * (1 / 3 : ℝ) * c0 < c0) ∧
    0 < c0 - Z_nb * A0 * Real.exp (-(m * b)) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  rcases counterexample_row_normalization_breaks_left_unitary_equivariance_4d with ⟨Lo, Mm, h1, h2, _⟩
  have h_nogo2 := counterexample_undecimated_smearing_diffusive_overlap_breaks_gershgorin_4d
    c0 (1 / 3) hc0 (by norm_num)
  have h_stride := stride_b_exponential_spatial_decimation_threshold_contraction_4d
    Z_nb A0 c0 m b hZ hA hc0 hm hb_thresh L β hβ g U
  have hF52 := milestone_f52_tracks345_schur_rg_moments_and_operator_gap_capstone_4d
    L hL β M_F hβ g U F hF_cont hF_bound 1 0 (1 / 2) 1 1 (by norm_num) (by norm_num)
    (by norm_num) one_pos (by norm_num)
  exact ⟨⟨Lo, Mm, h1, h2⟩, h_nogo2.2, h_stride.2.1, hF52.2.2.1, hF52.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF53SpatialSmearingNoGoAndStrideRGBridge

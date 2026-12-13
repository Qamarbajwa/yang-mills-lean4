import Mathlib.Tactic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-!
# Milestone F43: Difference-of-Grams ↔ Block Schur Positivity Equivalence,
# Gram Null-Space Characterization, Krein-vs-Hilbert Critical-Line Symmetry
# & Native 4D SU(3) Bochner Dominance Bridge

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Zero `sorryAx`, zero custom axioms, zero `omega`, zero `field_simp`, zero `abel`, zero `group`,
zero standalone helper `def`s, strictly preserving
`WitnessBoundSUN3Tier2HorizonLock true false false` (all Tier 2 Clay horizons remain strictly OPEN).
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF43DifferenceOfGramsSchurPositivityAndKreinHilbertBridge

open scoped BigOperators Matrix
open MeasureTheory
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF16MeshToBooleanUVIRHandoffAndWitnessSoundnessBridge
open MilestoneF14Interfaces
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-! ## Theorem 1 — Exact Difference-of-Grams ↔ Block Schur Positivity Equivalence -/

/-- **Theorem 1 (Difference-of-Grams `G_+ - Ω_-ᵀ Ω_- ≥ 0` ↔ Block Schur Positivity):**
    For any `r n : ℕ`, `G_plus : Matrix (Fin n) (Fin n) ℝ`, and `Ω_minus : Matrix (Fin r) (Fin n) ℝ`:
    the difference-of-Grams form `W = G_plus - Ω_minusᵀ * Ω_minus` is positive semi-definite
    **if and only if** the lifted coupled block quadratic form
    `E(u, v) = u ⬝ᵥ u + 2 * (u ⬝ᵥ (Ω_minus *ᵥ v)) + v ⬝ᵥ (G_plus *ᵥ v)` is positive semi-definite
    on all `(u, v)`. -/
theorem difference_of_grams_iff_block_schur_positivity_4d
    (r n : ℕ)
    (G_plus : Matrix (Fin n) (Fin n) ℝ)
    (Ω_minus : Matrix (Fin r) (Fin n) ℝ) :
    (∀ v : Fin n → ℝ, 0 ≤ v ⬝ᵥ ((G_plus - Ω_minusᵀ * Ω_minus) *ᵥ v)) ↔
    (∀ (u : Fin r → ℝ) (v : Fin n → ℝ),
      0 ≤ u ⬝ᵥ u + 2 * (u ⬝ᵥ (Ω_minus *ᵥ v)) + v ⬝ᵥ (G_plus *ᵥ v)) := by
  have h_identity : ∀ (u : Fin r → ℝ) (v : Fin n → ℝ),
      u ⬝ᵥ u + 2 * (u ⬝ᵥ (Ω_minus *ᵥ v)) + v ⬝ᵥ (G_plus *ᵥ v) =
        (u + Ω_minus *ᵥ v) ⬝ᵥ (u + Ω_minus *ᵥ v) +
        v ⬝ᵥ ((G_plus - Ω_minusᵀ * Ω_minus) *ᵥ v) := by
    intro u v
    have h_gram : v ⬝ᵥ ((Ω_minusᵀ * Ω_minus) *ᵥ v) = (Ω_minus *ᵥ v) ⬝ᵥ (Ω_minus *ᵥ v) := by
      rw [← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec, Matrix.vecMul_transpose]
    have h_sub : v ⬝ᵥ ((G_plus - Ω_minusᵀ * Ω_minus) *ᵥ v) =
        v ⬝ᵥ (G_plus *ᵥ v) - (Ω_minus *ᵥ v) ⬝ᵥ (Ω_minus *ᵥ v) := by
      rw [Matrix.sub_mulVec, dotProduct_sub, h_gram]
    have h_sq : (u + Ω_minus *ᵥ v) ⬝ᵥ (u + Ω_minus *ᵥ v) =
        u ⬝ᵥ u + 2 * (u ⬝ᵥ (Ω_minus *ᵥ v)) + (Ω_minus *ᵥ v) ⬝ᵥ (Ω_minus *ᵥ v) := by
      rw [add_dotProduct, dotProduct_add, dotProduct_add, dotProduct_comm (Ω_minus *ᵥ v) u]
      ring
    linarith
  constructor
  · intro hW u v
    rw [h_identity u v]
    have h_norm : 0 ≤ (u + Ω_minus *ᵥ v) ⬝ᵥ (u + Ω_minus *ᵥ v) := by
      unfold dotProduct
      exact Finset.sum_nonneg fun i _ => mul_self_nonneg _
    exact add_nonneg h_norm (hW v)
  · intro hBlock v
    have h_eval := hBlock (-(Ω_minus *ᵥ v)) v
    rw [h_identity (-(Ω_minus *ᵥ v)) v] at h_eval
    have h_zero : (-(Ω_minus *ᵥ v) + Ω_minus *ᵥ v) ⬝ᵥ (-(Ω_minus *ᵥ v) + Ω_minus *ᵥ v) = 0 := by
      simp
    linarith

/-! ## Theorem 2 — Gram Factorization Positivity & Exact Null-Space Characterization -/

/-- **Theorem 2 (Gram Matrix `Ωᵀ * Ω` Positivity & Exact Null-Space Kernel):**
    For any `m n : ℕ`, `Ω : Matrix (Fin m) (Fin n) ℝ`, and `v : Fin n → ℝ`:
    1. `v ⬝ᵥ ((Ωᵀ * Ω) *ᵥ v) = (Ω *ᵥ v) ⬝ᵥ (Ω *ᵥ v)`,
    2. `0 ≤ v ⬝ᵥ ((Ωᵀ * Ω) *ᵥ v)`,
    3. `v ⬝ᵥ ((Ωᵀ * Ω) *ᵥ v) = 0 ↔ Ω *ᵥ v = 0`. -/
theorem gram_factorization_implies_nonneg_and_null_space_iff_4d
    (m n : ℕ)
    (Ω : Matrix (Fin m) (Fin n) ℝ)
    (v : Fin n → ℝ) :
    v ⬝ᵥ ((Ωᵀ * Ω) *ᵥ v) = (Ω *ᵥ v) ⬝ᵥ (Ω *ᵥ v) ∧
    0 ≤ v ⬝ᵥ ((Ωᵀ * Ω) *ᵥ v) ∧
    (v ⬝ᵥ ((Ωᵀ * Ω) *ᵥ v) = 0 ↔ Ω *ᵥ v = 0) := by
  have h_eq : v ⬝ᵥ ((Ωᵀ * Ω) *ᵥ v) = (Ω *ᵥ v) ⬝ᵥ (Ω *ᵥ v) := by
    rw [← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec, Matrix.vecMul_transpose]
  have h_nonneg : 0 ≤ v ⬝ᵥ ((Ωᵀ * Ω) *ᵥ v) := by
    rw [h_eq]
    unfold dotProduct
    exact Finset.sum_nonneg fun i _ => mul_self_nonneg _
  have h_iff : v ⬝ᵥ ((Ωᵀ * Ω) *ᵥ v) = 0 ↔ Ω *ᵥ v = 0 := by
    rw [h_eq]
    constructor
    · intro h0
      funext i
      have hsum : ∀ j ∈ (Finset.univ : Finset (Fin m)), (Ω *ᵥ v) j * (Ω *ᵥ v) j = 0 :=
        (Finset.sum_eq_zero_iff_of_nonneg (fun j _ => mul_self_nonneg ((Ω *ᵥ v) j))).mp h0
      exact mul_self_eq_zero.mp (hsum i (Finset.mem_univ i))
    · intro h0
      rw [h0]
      simp
  exact ⟨h_eq, h_nonneg, h_iff⟩

/-! ## Theorem 3 — Krein-vs-Hilbert Reflection Symmetry Fixed Point ↔ Critical Line `Re(ρ) = 1/2` -/

/-- **Theorem 3 (Krein Reflection `1 - ρ̄ = ρ` ↔ Critical Line `Re(ρ) = 1/2` & Positive Square):**
    For any `ρ z : ℂ`:
    1. `1 - starRingEnd ℂ ρ = ρ ↔ ρ.re = 1 / 2`,
    2. `0 ≤ (z * starRingEnd ℂ z).re` and `(z * starRingEnd ℂ z).im = 0`. -/
theorem krein_reflection_fixed_point_iff_critical_line_and_positive_square_4d
    (ρ z : ℂ) :
    (1 - starRingEnd ℂ ρ = ρ ↔ ρ.re = 1 / 2) ∧
    0 ≤ (z * starRingEnd ℂ z).re ∧
    (z * starRingEnd ℂ z).im = 0 := by
  have h_iff : 1 - starRingEnd ℂ ρ = ρ ↔ ρ.re = 1 / 2 := by
    constructor
    · intro h
      have hre := congrArg Complex.re h
      simp only [Complex.sub_re, Complex.one_re, Complex.conj_re] at hre
      linarith
    · intro hre
      apply Complex.ext
      · simp only [Complex.sub_re, Complex.one_re, Complex.conj_re]
        linarith
      · simp only [Complex.sub_im, Complex.one_im, Complex.conj_im]
        ring
  have h_re : 0 ≤ (z * starRingEnd ℂ z).re := by
    simp only [Complex.mul_re, Complex.conj_re, Complex.conj_im]
    nlinarith [sq_nonneg z.re, sq_nonneg z.im]
  have h_im : (z * starRingEnd ℂ z).im = 0 := by
    simp only [Complex.mul_im, Complex.conj_re, Complex.conj_im]
    ring
  exact ⟨h_iff, h_re, h_im⟩

/-! ## Theorem 4 — Native 4D `wilsonExpect4D` Difference-of-Squares Dominance & Gauge Invariance -/

/-- **Theorem 4 (Native 4D SU(3) Bochner Difference-of-Squares Dominance & Gauge Invariance):**
    On `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β`, if `F_plus` dominates `F_minus` pointwise
    (`F_minus ω * F_minus ω ≤ F_plus ω * F_plus ω` for all `ω`), then the tared difference
    expectation is unconditionally non-negative, alongside exact 4D gauge invariance. -/
theorem wilson_expect4d_difference_of_grams_bochner_positivity_and_gauge_invariance_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (F_plus F_minus : GaugeField4D L (SUNGroup 3) → ℝ)
    (h_dom : ∀ ω : GaugeField4D L (SUNGroup 3),
      F_minus ω * F_minus ω ≤ F_plus ω * F_plus ω) :
    0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
          (fun ω => F_plus ω * F_plus ω - F_minus ω * F_minus ω) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) =
      wilsonAction4D L (sunChar 3) β U := by
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hZ_pos : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := h265.2.2.2.2.1
  have h_exp_nonneg :
      0 ≤ wilsonExpect4D L (SUNGroup 3) (sunChar 3) β
            (fun ω => F_plus ω * F_plus ω - F_minus ω * F_minus ω) := by
    unfold wilsonExpect4D
    exact div_nonneg
      (MeasureTheory.integral_nonneg fun ω =>
        mul_nonneg (sub_nonneg.mpr (h_dom ω)) (le_of_lt (Real.exp_pos _)))
      (le_of_lt hZ_pos)
  have h_ym234 := ym234_plaquette_gauge_covariance_and_action_invariance L (sunChar 3)
    h265.1 h265.2.1 (fun u => (abs_le.mp (h265.2.2.1 u).1).2) h265.2.2.2.1
  have h_gauge := h_ym234.2.2.2.1 β g U
  exact ⟨h_exp_nonneg, h_gauge⟩

/-! ## Theorem 5 — Milestone F43 Capstone & Strict Tier 2 Horizon Lock -/

/-- **Theorem 5 (Milestone F43 Capstone — Difference-of-Grams Schur Positivity, Krein Symmetry & Lock):**
    Unites Theorems 1–4 with Milestone F40 while strictly certifying
    `WitnessBoundSUN3Tier2HorizonLock true false false` (`FLAG1A = true`, `FLAG2 = false`, `FLAG3 = false`). -/
theorem milestone_f43_difference_of_grams_schur_and_krein_hilbert_capstone_4d
    (L : ℕ) [NeZero L] (hL : 2 ≤ L) (β M_F : ℝ) (hβ : 0 ≤ β)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_bound : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω| ≤ M_F)
    (M : Matrix (Fin 3) (Fin 3) ℂ)
    (r n : ℕ) (G_plus : Matrix (Fin n) (Fin n) ℝ) (Ω_minus : Matrix (Fin r) (Fin n) ℝ)
    (ρ z : ℂ) :
    ((∀ v : Fin n → ℝ, 0 ≤ v ⬝ᵥ ((G_plus - Ω_minusᵀ * Ω_minus) *ᵥ v)) ↔
      (∀ (u : Fin r → ℝ) (v : Fin n → ℝ),
        0 ≤ u ⬝ᵥ u + 2 * (u ⬝ᵥ (Ω_minus *ᵥ v)) + v ⬝ᵥ (G_plus *ᵥ v))) ∧
    (1 - starRingEnd ℂ ρ = ρ ↔ ρ.re = 1 / 2) ∧
    0 ≤ (z * starRingEnd ℂ z).re ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hT1 := difference_of_grams_iff_block_schur_positivity_4d r n G_plus Ω_minus
  have hT3 := krein_reflection_fixed_point_iff_critical_line_and_positive_square_4d ρ z
  have hF40 := milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
    L hL β M_F hβ g U F hF_cont hF_bound M
  exact ⟨hT1, hT3.1, hT3.2.1, hF40.2.2.1, hF40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF43DifferenceOfGramsSchurPositivityAndKreinHilbertBridge

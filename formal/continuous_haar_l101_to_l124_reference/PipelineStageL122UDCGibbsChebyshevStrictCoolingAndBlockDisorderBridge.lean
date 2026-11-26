import RiemannBlueprint.PipelineStageL121UDCCreutzPerimeterTareAndNonGaussianCumulant

/-!
Pipeline Stage L122 — Hop 115 (Item 1 Attack / Contract C125): Unconditional Gibbs-Chebyshev
Product-Integral Variance Cooling Lower Bound (`0` Custom Axioms), Positive Continuous-Haar Pair
Variance on `wilsonHaar4D L G` (`L >= 2`), Strict Monotone Plaquette Defect Cooling Across ALL
`0 <= beta_1 < beta_2` (Zero Crossover Plateau), and `Rung5CBlockDisorderGainCertificate` Reduction.

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.style.emptyLine false
set_option linter.style.show false

namespace RiemannBlueprint.PipelineStageL122UDCGibbsChebyshevStrictCoolingAndBlockDisorderBridge

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set
open RiemannBlueprint.PipelineStageL101UDCActual4DWilsonHaarPathIntegralAndGaugeInvariance
open RiemannBlueprint.PipelineStageL102UDCContinuousHaarSmallBallConcentrationAndContinuumLimit
open RiemannBlueprint.PipelineStageL104UDCUniformInfiniteVolumeHaarConcentrationAndContinuumUV
open RiemannBlueprint.PipelineStageL113UDCRung5CIntermediateCrossoverIntervalCoverAndDobrushinBridge

section GibbsChebyshevStrictCoolingAndBlockDisorder

/-- Pointwise symmetrized Chebyshev-Boltzmann kernel lower bound (`0` derivatives needed):
    For `0 <= β₁ <= β₂` and `0 <= s₁, s₂ <= M_S`,
      `(s₁ - s₂) * (exp(-β₁ s₁) * exp(-β₂ s₂) - exp(-β₂ s₁) * exp(-β₁ s₂))
         >= (β₂ - β₁) * (s₁ - s₂)^2 * exp(-(2 * β₂ * M_S))`. -/
lemma pointwise_chebyshev_boltzmann_kernel_lower_bound
    (β₁ β₂ M_S s₁ s₂ : ℝ)
    (hβ₁ : 0 ≤ β₁) (hle : β₁ ≤ β₂)
    (hs₁ : 0 ≤ s₁ ∧ s₁ ≤ M_S) (hs₂ : 0 ≤ s₂ ∧ s₂ ≤ M_S) :
    (β₂ - β₁) * (s₁ - s₂) ^ 2 * Real.exp (-(2 * β₂ * M_S)) ≤
      (s₁ - s₂) * (Real.exp (-(β₁ * s₁)) * Real.exp (-(β₂ * s₂)) -
        Real.exp (-(β₂ * s₁)) * Real.exp (-(β₁ * s₂))) := by
  have hβ₂ : 0 ≤ β₂ := le_trans hβ₁ hle
  have hΔ : 0 ≤ β₂ - β₁ := sub_nonneg.mpr hle
  -- Prove ordered case `a <= b` first, then apply symmetry!
  have h_ord : ∀ a b : ℝ, (0 ≤ a ∧ a ≤ M_S) → (0 ≤ b ∧ b ≤ M_S) → a ≤ b →
      (β₂ - β₁) * (a - b) ^ 2 * Real.exp (-(2 * β₂ * M_S)) ≤
        (a - b) * (Real.exp (-(β₁ * a)) * Real.exp (-(β₂ * b)) -
          Real.exp (-(β₂ * a)) * Real.exp (-(β₁ * b))) := by
    intro a b ha hb hab
    let d := b - a
    have hd : 0 ≤ d := sub_nonneg.mpr hab
    let u := (β₂ - β₁) * d
    have hu : 0 ≤ u := mul_nonneg hΔ hd
    -- `u * exp(-u) <= 1 - exp(-u)` from `(1 + u) * exp(-u) <= exp(u) * exp(-u) = 1`!
    have h_exp_lb : u * Real.exp (-u) ≤ 1 - Real.exp (-u) := by
      have h1 : 1 + u ≤ Real.exp u := by linarith [Real.add_one_le_exp u]
      have h2 : (1 + u) * Real.exp (-u) ≤ Real.exp u * Real.exp (-u) :=
        mul_le_mul_of_nonneg_right h1 (le_of_lt (Real.exp_pos (-u)))
      rw [← Real.exp_add, add_neg_cancel, Real.exp_zero] at h2
      linarith
    have h_ident : (a - b) * (Real.exp (-(β₁ * a)) * Real.exp (-(β₂ * b)) -
        Real.exp (-(β₂ * a)) * Real.exp (-(β₁ * b))) =
        d * Real.exp (-(β₂ * a) + -(β₁ * b)) * (1 - Real.exp (-u)) := by
      have he1 : Real.exp (-(β₁ * a)) * Real.exp (-(β₂ * b)) =
          Real.exp (-(β₂ * a) + -(β₁ * b)) * Real.exp (-u) := by
        rw [← Real.exp_add, ← Real.exp_add]
        congr 1; dsimp [u, d]; ring
      have he2 : Real.exp (-(β₂ * a)) * Real.exp (-(β₁ * b)) =
          Real.exp (-(β₂ * a) + -(β₁ * b)) := (Real.exp_add _ _).symm
      rw [he1, he2]
      dsimp [d]; ring
    rw [h_ident]
    have hm1 : d * Real.exp (-(β₂ * a) + -(β₁ * b)) * (u * Real.exp (-u)) ≤
        d * Real.exp (-(β₂ * a) + -(β₁ * b)) * (1 - Real.exp (-u)) :=
      mul_le_mul_of_nonneg_left h_exp_lb (mul_nonneg hd (le_of_lt (Real.exp_pos _)))
    have h_exp_comb : d * Real.exp (-(β₂ * a) + -(β₁ * b)) * (u * Real.exp (-u)) =
        (β₂ - β₁) * (a - b) ^ 2 * Real.exp (-(β₁ * a + β₂ * b)) := by
      have he : Real.exp (-(β₂ * a) + -(β₁ * b)) * Real.exp (-u) = Real.exp (-(β₁ * a + β₂ * b)) := by
        rw [← Real.exp_add]; congr 1; dsimp [u, d]; ring
      calc d * Real.exp (-(β₂ * a) + -(β₁ * b)) * (u * Real.exp (-u))
        _ = (d * u) * (Real.exp (-(β₂ * a) + -(β₁ * b)) * Real.exp (-u)) := by ring
        _ = (d * u) * Real.exp (-(β₁ * a + β₂ * b)) := by rw [he]
        _ = (β₂ - β₁) * (a - b) ^ 2 * Real.exp (-(β₁ * a + β₂ * b)) := by dsimp [u, d]; ring
    rw [h_exp_comb] at hm1
    have h_exp_floor : Real.exp (-(2 * β₂ * M_S)) ≤ Real.exp (-(β₁ * a + β₂ * b)) := by
      apply Real.exp_le_exp.mpr
      have hba : β₁ * a ≤ β₂ * M_S := le_trans (mul_le_mul_of_nonneg_right hle ha.1)
        (mul_le_mul_of_nonneg_left ha.2 hβ₂)
      have hbb : β₂ * b ≤ β₂ * M_S := mul_le_mul_of_nonneg_left hb.2 hβ₂
      linarith
    have hm2 : (β₂ - β₁) * (a - b) ^ 2 * Real.exp (-(2 * β₂ * M_S)) ≤
        (β₂ - β₁) * (a - b) ^ 2 * Real.exp (-(β₁ * a + β₂ * b)) :=
      mul_le_mul_of_nonneg_left h_exp_floor (mul_nonneg hΔ (sq_nonneg _))
    exact le_trans hm2 hm1
  rcases le_total s₁ s₂ with h12 | h21
  · exact h_ord s₁ s₂ hs₁ hs₂ h12
  · have h_sw := h_ord s₂ s₁ hs₂ hs₁ h21
    have hl : (β₂ - β₁) * (s₂ - s₁) ^ 2 * Real.exp (-(2 * β₂ * M_S)) =
        (β₂ - β₁) * (s₁ - s₂) ^ 2 * Real.exp (-(2 * β₂ * M_S)) := by ring
    have hr : (s₂ - s₁) * (Real.exp (-(β₁ * s₂)) * Real.exp (-(β₂ * s₁)) -
        Real.exp (-(β₂ * s₂)) * Real.exp (-(β₁ * s₁))) =
        (s₁ - s₂) * (Real.exp (-(β₁ * s₁)) * Real.exp (-(β₂ * s₂)) -
        Real.exp (-(β₂ * s₁)) * Real.exp (-(β₁ * s₂))) := by ring
    linarith

/-- 1. UNCONDITIONAL GIBBS-CHEBYSHEV PRODUCT-INTEGRAL COOLING LOWER BOUND (`0` CUSTOM AXIOMS):
       On ANY probability space `(Ω, μ)` with bounded continuous action `0 <= S(ω) <= M_S`,
       for ALL `0 <= β₁ <= β₂`, the Boltzmann expectation `E_S(β) = (∫ S e^{-β S} dμ) / (∫ e^{-β S} dμ)`
       satisfies the exact variance cooling inequality:
         `((β₂ - β₁) / 2) * exp(-(2 * β₂ * M_S)) * ∫ x, (∫ y, (S x - S y)^2 ∂μ) ∂μ <= E_S β₁ - E_S β₂`! -/
theorem gibbs_chebyshev_variance_cooling_lower_bound
    {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    (S : Ω → ℝ) (M_S : ℝ) (hMS : 0 ≤ M_S)
    (hS_meas : AEStronglyMeasurable S μ)
    (hS_bounds : ∀ x : Ω, 0 ≤ S x ∧ S x ≤ M_S)
    (β₁ β₂ : ℝ) (hβ₁ : 0 ≤ β₁) (hle : β₁ ≤ β₂) :
    let E_S := fun β : ℝ =>
      (∫ x, S x * Real.exp (-(β * S x)) ∂μ) / (∫ x, Real.exp (-(β * S x)) ∂μ)
    ((β₂ - β₁) / 2) * Real.exp (-(2 * β₂ * M_S)) * (∫ x, (∫ y, (S x - S y) ^ 2 ∂μ) ∂μ) ≤
      E_S β₁ - E_S β₂ := by
  intro E_S
  have hβ₂ : 0 ≤ β₂ := le_trans hβ₁ hle
  let w₁ : Ω → ℝ := fun x => Real.exp (-(β₁ * S x))
  let w₂ : Ω → ℝ := fun x => Real.exp (-(β₂ * S x))
  -- Integrability on probability space `μ`
  have hw_int : ∀ b : ℝ, 0 ≤ b → Integrable (fun x => Real.exp (-(b * S x))) μ := by
    intro b hb
    refine Integrable.of_bound ((Real.continuous_exp.comp continuous_neg).comp_aestronglyMeasurable
      (hS_meas.const_mul b)) 1 (Filter.Eventually.of_forall (fun x => ?_))
    rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
    exact Real.exp_le_one_iff.mpr (by nlinarith [(hS_bounds x).1])
  have hSw_int : ∀ b : ℝ, 0 ≤ b → Integrable (fun x => S x * Real.exp (-(b * S x))) μ := by
    intro b hb
    refine Integrable.of_bound (hS_meas.mul (hw_int b hb).aestronglyMeasurable) M_S
      (Filter.Eventually.of_forall (fun x => ?_))
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (hS_bounds x).1, abs_of_pos (Real.exp_pos _)]
    have he1 : Real.exp (-(b * S x)) ≤ 1 := Real.exp_le_one_iff.mpr (by nlinarith [(hS_bounds x).1])
    nlinarith [(hS_bounds x).1, (hS_bounds x).2]
  have hS_int : Integrable S μ := by
    refine Integrable.of_bound hS_meas M_S (Filter.Eventually.of_forall (fun x => ?_))
    rw [Real.norm_eq_abs, abs_of_nonneg (hS_bounds x).1]
    exact (hS_bounds x).2
  have hS2_int : Integrable (fun x => (S x) ^ 2) μ := by
    refine Integrable.of_bound (hS_meas.pow 2) (M_S ^ 2) (Filter.Eventually.of_forall (fun x => ?_))
    rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    exact pow_le_pow_left₀ (hS_bounds x).1 (hS_bounds x).2 2
  have hw1_int := hw_int β₁ hβ₁
  have hw2_int := hw_int β₂ hβ₂
  have hSw1_int := hSw_int β₁ hβ₁
  have hSw2_int := hSw_int β₂ hβ₂
  -- Partition bounds `0 < Z₁ <= 1` and `0 < Z₂ <= 1`
  have hZ_bounds : ∀ b : ℝ, 0 ≤ b →
      0 < (∫ x, Real.exp (-(b * S x)) ∂μ) ∧ (∫ x, Real.exp (-(b * S x)) ∂μ) ≤ 1 := by
    intro b hb
    have h_lb : Real.exp (-(b * M_S)) ≤ ∫ x, Real.exp (-(b * S x)) ∂μ := by
      have hm := integral_mono (integrable_const (Real.exp (-(b * M_S)))) (hw_int b hb) (fun x =>
        Real.exp_le_exp.mpr (by nlinarith [(hS_bounds x).2]))
      simpa [integral_const, Measure.real, measure_univ] using hm
    have h_ub : (∫ x, Real.exp (-(b * S x)) ∂μ) ≤ 1 := by
      have hm := integral_mono (hw_int b hb) (integrable_const (1 : ℝ)) (fun x =>
        Real.exp_le_one_iff.mpr (by nlinarith [(hS_bounds x).1]))
      simpa [integral_const, Measure.real, measure_univ] using hm
    exact ⟨lt_of_lt_of_le (Real.exp_pos _) h_lb, h_ub⟩
  let Z₁ := ∫ x, w₁ x ∂μ
  let Z₂ := ∫ x, w₂ x ∂μ
  let N₁ := ∫ x, S x * w₁ x ∂μ
  let N₂ := ∫ x, S x * w₂ x ∂μ
  have hZ₁ := hZ_bounds β₁ hβ₁
  have hZ₂ := hZ_bounds β₂ hβ₂
  let A := N₁ * Z₂ - N₂ * Z₁
  -- Express `2 * A` as iterated integral `∫ x, (∫ y, (S x - S y) * (w₁ x * w₂ y - w₂ x * w₁ y) ∂μ) ∂μ`!
  have h_way1 : A = ∫ x, (S x * w₁ x * Z₂ - S x * w₂ x * Z₁) ∂μ := by
    have h1 : N₁ * Z₂ = ∫ x, S x * w₁ x * Z₂ ∂μ := (integral_mul_const Z₂ _).symm
    have h2 : N₂ * Z₁ = ∫ x, S x * w₂ x * Z₁ ∂μ := (integral_mul_const Z₁ _).symm
    rw [show A = N₁ * Z₂ - N₂ * Z₁ from rfl, h1, h2,
        ← integral_sub (hSw1_int.mul_const Z₂) (hSw2_int.mul_const Z₁)]
  have h_way2 : A = ∫ x, (w₂ x * N₁ - w₁ x * N₂) ∂μ := by
    have h1 : N₁ * Z₂ = ∫ x, w₂ x * N₁ ∂μ := by
      rw [mul_comm N₁ Z₂]; exact (integral_mul_const N₁ _).symm
    have h2 : N₂ * Z₁ = ∫ x, w₁ x * N₂ ∂μ := by
      rw [mul_comm N₂ Z₁]; exact (integral_mul_const N₂ _).symm
    rw [show A = N₁ * Z₂ - N₂ * Z₁ from rfl, h1, h2,
        ← integral_sub (hw2_int.mul_const N₁) (hw1_int.mul_const N₂)]
  have h_2A : 2 * A = ∫ x, ((S x * w₁ x * Z₂ - S x * w₂ x * Z₁) + (w₂ x * N₁ - w₁ x * N₂)) ∂μ := by
    have hi1 : Integrable (fun x => S x * w₁ x * Z₂ - S x * w₂ x * Z₁) μ :=
      (hSw1_int.mul_const Z₂).sub (hSw2_int.mul_const Z₁)
    have hi2 : Integrable (fun x => w₂ x * N₁ - w₁ x * N₂) μ :=
      (hw2_int.mul_const N₁).sub (hw1_int.mul_const N₂)
    have h_sum := integral_add hi1 hi2
    linarith [h_way1, h_way2, h_sum]
  -- For each fixed `x`, expand the inner expression into `∫ y, (S x - S y) * (w₁ x * w₂ y - w₂ x * w₁ y) ∂μ`!
  have h_inner_eq : ∀ x : Ω,
      (S x * w₁ x * Z₂ - S x * w₂ x * Z₁) + (w₂ x * N₁ - w₁ x * N₂) =
        ∫ y, (S x - S y) * (w₁ x * w₂ y - w₂ x * w₁ y) ∂μ := by
    intro x
    have ht1 : S x * w₁ x * Z₂ = ∫ y, (S x * w₁ x) * w₂ y ∂μ := (integral_const_mul _ _).symm
    have ht2 : S x * w₂ x * Z₁ = ∫ y, (S x * w₂ x) * w₁ y ∂μ := (integral_const_mul _ _).symm
    have ht3 : w₂ x * N₁ = ∫ y, w₂ x * (S y * w₁ y) ∂μ := (integral_const_mul _ _).symm
    have ht4 : w₁ x * N₂ = ∫ y, w₁ x * (S y * w₂ y) ∂μ := (integral_const_mul _ _).symm
    have hj1 : Integrable (fun y => (S x * w₁ x) * w₂ y - (S x * w₂ x) * w₁ y) μ :=
      (hw2_int.const_mul (S x * w₁ x)).sub (hw1_int.const_mul (S x * w₂ x))
    have hj2 : Integrable (fun y => w₂ x * (S y * w₁ y) - w₁ x * (S y * w₂ y)) μ :=
      (hSw1_int.const_mul (w₂ x)).sub (hSw2_int.const_mul (w₁ x))
    calc (S x * w₁ x * Z₂ - S x * w₂ x * Z₁) + (w₂ x * N₁ - w₁ x * N₂)
      _ = ((∫ y, (S x * w₁ x) * w₂ y ∂μ) - (∫ y, (S x * w₂ x) * w₁ y ∂μ)) +
            ((∫ y, w₂ x * (S y * w₁ y) ∂μ) - (∫ y, w₁ x * (S y * w₂ y) ∂μ)) := by
          rw [ht1, ht2, ht3, ht4]
      _ = (∫ y, ((S x * w₁ x) * w₂ y - (S x * w₂ x) * w₁ y) ∂μ) +
            (∫ y, (w₂ x * (S y * w₁ y) - w₁ x * (S y * w₂ y)) ∂μ) := by
          rw [← integral_sub (hw2_int.const_mul (S x * w₁ x)) (hw1_int.const_mul (S x * w₂ x)),
              ← integral_sub (hSw1_int.const_mul (w₂ x)) (hSw2_int.const_mul (w₁ x))]
      _ = ∫ y, (((S x * w₁ x) * w₂ y - (S x * w₂ x) * w₁ y) +
            (w₂ x * (S y * w₁ y) - w₁ x * (S y * w₂ y))) ∂μ := (integral_add hj1 hj2).symm
      _ = ∫ y, (S x - S y) * (w₁ x * w₂ y - w₂ x * w₁ y) ∂μ :=
          integral_congr_ae (Filter.Eventually.of_forall (fun y => by ring))
  -- Inner integral lower bound for each fixed `x`:
  let c_pref := (β₂ - β₁) * Real.exp (-(2 * β₂ * M_S))
  have hc_pref : 0 ≤ c_pref := mul_nonneg (sub_nonneg.mpr hle) (le_of_lt (Real.exp_pos _))
  have h_sq_y_int : ∀ x : Ω, Integrable (fun y => (S x - S y) ^ 2) μ := by
    intro x
    have hexp : (fun y => (S x - S y) ^ 2) =
        (fun y => (S x) ^ 2 - 2 * S x * S y + (S y) ^ 2) := by funext y; ring
    rw [hexp]
    exact ((integrable_const ((S x) ^ 2)).sub (hS_int.const_mul (2 * S x))).add hS2_int
  have h_inner_lb : ∀ x : Ω,
      c_pref * (∫ y, (S x - S y) ^ 2 ∂μ) ≤
        (S x * w₁ x * Z₂ - S x * w₂ x * Z₁) + (w₂ x * N₁ - w₁ x * N₂) := by
    intro x
    rw [h_inner_eq x, ← integral_const_mul]
    have h_rhs_int : Integrable (fun y => (S x - S y) * (w₁ x * w₂ y - w₂ x * w₁ y)) μ := by
      have heq : (fun y => (S x - S y) * (w₁ x * w₂ y - w₂ x * w₁ y)) =
          (fun y => ((S x * w₁ x) * w₂ y - (S x * w₂ x) * w₁ y) +
            (w₂ x * (S y * w₁ y) - w₁ x * (S y * w₂ y))) := by funext y; ring
      rw [heq]
      exact ((hw2_int.const_mul _).sub (hw1_int.const_mul _)).add
        ((hSw1_int.const_mul _).sub (hSw2_int.const_mul _))
    refine integral_mono ((h_sq_y_int x).const_mul c_pref) h_rhs_int (fun y => ?_)
    have hpt := pointwise_chebyshev_boltzmann_kernel_lower_bound β₁ β₂ M_S (S x) (S y)
      hβ₁ hle (hS_bounds x) (hS_bounds y)
    dsimp [c_pref, w₁, w₂]
    linarith [show (β₂ - β₁) * Real.exp (-(2 * β₂ * M_S)) * (S x - S y) ^ 2 =
      (β₂ - β₁) * (S x - S y) ^ 2 * Real.exp (-(2 * β₂ * M_S)) by ring]
  -- Integrate `h_inner_lb` over `x : Ω`!
  have h_outer_sq_int : Integrable (fun x => ∫ y, (S x - S y) ^ 2 ∂μ) μ := by
    have h_fn : (fun x => ∫ y, (S x - S y) ^ 2 ∂μ) =
        (fun x => (S x) ^ 2 - (2 * (∫ y, S y ∂μ)) * S x + (∫ y, (S y) ^ 2 ∂μ)) := by
      funext x
      have h1 : Integrable (fun y : Ω => (S x) ^ 2 - (2 * S x) * S y) μ :=
        (integrable_const ((S x) ^ 2)).sub (hS_int.const_mul (2 * S x))
      calc (∫ y, (S x - S y) ^ 2 ∂μ)
        _ = ∫ y, (((S x) ^ 2 - (2 * S x) * S y) + (S y) ^ 2) ∂μ :=
          integral_congr_ae (Filter.Eventually.of_forall (fun y => by ring))
        _ = (∫ y, ((S x) ^ 2 - (2 * S x) * S y) ∂μ) + (∫ y, (S y) ^ 2 ∂μ) :=
          integral_add h1 hS2_int
        _ = (∫ _ : Ω, (S x) ^ 2 ∂μ) - (∫ y, (2 * S x) * S y ∂μ) + (∫ y, (S y) ^ 2 ∂μ) := by
          rw [integral_sub (integrable_const ((S x) ^ 2)) (hS_int.const_mul (2 * S x))]
        _ = (S x) ^ 2 - (2 * (∫ y, S y ∂μ)) * S x + (∫ y, (S y) ^ 2 ∂μ) := by
          rw [integral_const_mul]
          simp [integral_const, Measure.real, measure_univ]
          ring
    rw [h_fn]
    exact (hS2_int.sub (hS_int.const_mul _)).add (integrable_const _)
  have h_int_lb := integral_mono (h_outer_sq_int.const_mul c_pref)
    (((hSw1_int.mul_const Z₂).sub (hSw2_int.mul_const Z₁)).add
      ((hw2_int.mul_const N₁).sub (hw1_int.mul_const N₂))) h_inner_lb
  dsimp only [Pi.add_apply, Pi.sub_apply] at h_int_lb
  rw [integral_const_mul, ← h_2A] at h_int_lb
  -- Divide by `2` and use `0 < Z₁ * Z₂ <= 1` (`A <= A / (Z₁ * Z₂) = E_S β₁ - E_S β₂`)!
  have hA_nn : 0 ≤ A := by
    have hvar_nn : 0 ≤ ∫ x, (∫ y, (S x - S y) ^ 2 ∂μ) ∂μ :=
      integral_nonneg (fun x => integral_nonneg (fun y => sq_nonneg _))
    nlinarith [mul_nonneg hc_pref hvar_nn]
  have hZ12_pos : 0 < Z₁ * Z₂ := mul_pos hZ₁.1 hZ₂.1
  have hZ12_le1 : Z₁ * Z₂ ≤ 1 := by nlinarith [hZ₁.1, hZ₁.2, hZ₂.1, hZ₂.2]
  have hA_le_diff : A ≤ E_S β₁ - E_S β₂ := by
    have h_alg : ∀ n1 n2 z1 z2 : ℝ, z1 ≠ 0 → z2 ≠ 0 →
        n1 / z1 - n2 / z2 = (n1 * z2 - n2 * z1) / (z1 * z2) := by
      intro n1 n2 z1 z2 hz1 hz2; field_simp [hz1, hz2]
    have h_ediff : E_S β₁ - E_S β₂ = A / (Z₁ * Z₂) :=
      h_alg N₁ N₂ Z₁ Z₂ (ne_of_gt hZ₁.1) (ne_of_gt hZ₂.1)
    rw [h_ediff, le_div_iff₀ hZ12_pos]
    calc A * (Z₁ * Z₂) ≤ A * 1 := mul_le_mul_of_nonneg_left hZ12_le1 hA_nn
      _ = A := mul_one A
  dsimp [c_pref] at h_int_lb
  linarith

/-- 2. UNCONDITIONAL POSITIVE CONTINUOUS-HAAR PAIR VARIANCE & STRICT MONOTONE DEFECT COOLING
       ACROSS ALL `0 <= β₁ < β₂` ON `wilsonHaar4D L G` (`L >= 2`, `∃ g₀ : G, χ g₀ < 1`):
       Whenever `L >= 2` and `χ` is non-constant (`∃ g₀ : G, χ g₀ < 1`, true for ALL `SU(N)` with `N >= 2`!),
       `wilsonBaseDefect4D L χ` has strictly positive Haar pair variance (`0 < V_Haar`), and the
       intensive 4D plaquette defect `<d_bar_L>_{L, β}` cools **strictly monotonically** across
       ALL `0 <= β₁ < β₂` with **ZERO crossover plateau**! -/
theorem wilsonAvgDefect4D_strict_monotone_cooling_all_nonconstant_G
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L)
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    [CompactSpace G] [T2Space G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
    (χ : G → ℝ) (hχ_cont : Continuous χ) (hχ_one : χ 1 = 1)
    (hχ_ge_neg_one : ∀ u : G, -1 ≤ χ u)
    (hχ_le_one : ∀ u : G, χ u ≤ 1) (hχ_conj : ∀ h u : G, χ (h * u * h⁻¹) = χ u)
    (hχ_nonconst : ∃ g₀ : G, χ g₀ < 1) :
    let μ := wilsonHaar4D L G
    let S := wilsonBaseDefect4D L χ
    0 < (∫ x, (∫ y, (S x - S y) ^ 2 ∂μ) ∂μ) ∧
    (∀ β₁ β₂ : ℝ, 0 ≤ β₁ → β₁ < β₂ →
      wilsonBoltzmannExpectation4D L G χ β₂ (wilsonAvgPlaquetteDefect4D G L χ) <
        wilsonBoltzmannExpectation4D L G χ β₁ (wilsonAvgPlaquetteDefect4D G L χ)) := by
  intro μ S
  obtain ⟨g₀, hg₀⟩ := hχ_nonconst
  let δ₀ : ℝ := 1 - χ g₀
  have hδ₀ : 0 < δ₀ := sub_pos.mpr hg₀
  have hS_info := wilsonAction4D_gauge_invariant_and_continuous L χ hχ_cont hχ_one hχ_le_one hχ_conj
  have hS_one : S 1 = 0 := hS_info.1
  have hS_nn : ∀ ω, 0 ≤ S ω := hS_info.2.1
  have hS_cont : Continuous S := hS_info.2.2.2
  -- Single-link excited field `ω_exc` placing `g₀` on link `((0,0,0,0), 0)` and `1` everywhere else!
  let x₀ : Site4D L := (⟨0, by omega⟩, ⟨0, by omega⟩, ⟨0, by omega⟩, ⟨0, by omega⟩)
  let μ₀ : Fin 4 := ⟨0, by omega⟩
  let ν₁ : Fin 4 := ⟨1, by omega⟩
  let ω_exc : GaugeField4D L G := by
    classical
    exact fun ℓ => if ℓ = (x₀, μ₀) then g₀ else 1
  have h_hol_exc : plaquetteHolonomy4D L ω_exc x₀ μ₀ ν₁ = g₀ := by
    classical
    unfold plaquetteHolonomy4D
    have h1 : ω_exc (x₀, μ₀) = g₀ := by simp [ω_exc]
    have h2 : ω_exc (shiftSite4D L x₀ μ₀, ν₁) = 1 := by
      have hne : (shiftSite4D L x₀ μ₀, ν₁) ≠ (x₀, μ₀) := fun h => by
        have hm := congrArg Prod.snd h
        simp [μ₀, ν₁] at hm
      simp [ω_exc, hne]
    have h3 : ω_exc (shiftSite4D L x₀ ν₁, μ₀) = 1 := by
      have hne : (shiftSite4D L x₀ ν₁, μ₀) ≠ (x₀, μ₀) := fun h => by
        have hx := congrArg (fun p => p.1.2.1.val) h
        simp [shiftSite4D, x₀, ν₁, Nat.mod_eq_of_lt hL2] at hx
      simp [ω_exc, hne]
    have h4 : ω_exc (x₀, ν₁) = 1 := by
      have hne : (x₀, ν₁) ≠ (x₀, μ₀) := fun h => by
        have hm := congrArg Prod.snd h
        simp [μ₀, ν₁] at hm
      simp [ω_exc, hne]
    rw [h1, h2, h3, h4]
    group
  have hS_exc : δ₀ ≤ S ω_exc := by
    change δ₀ ≤ ∑ x : Site4D L, ∑ m : Fin 4, ∑ n : Fin 4, (1 - χ (plaquetteHolonomy4D L ω_exc x m n))
    have hx_le := Finset.single_le_sum
      (f := fun x : Site4D L => ∑ m : Fin 4, ∑ n : Fin 4, (1 - χ (plaquetteHolonomy4D L ω_exc x m n)))
      (fun x _ => Finset.sum_nonneg (fun m _ => Finset.sum_nonneg (fun n _ => sub_nonneg.mpr (hχ_le_one _))))
      (Finset.mem_univ x₀)
    have hm_le := Finset.single_le_sum
      (f := fun m : Fin 4 => ∑ n : Fin 4, (1 - χ (plaquetteHolonomy4D L ω_exc x₀ m n)))
      (fun m _ => Finset.sum_nonneg (fun n _ => sub_nonneg.mpr (hχ_le_one _)))
      (Finset.mem_univ μ₀)
    have hn_le := Finset.single_le_sum
      (f := fun n : Fin 4 => 1 - χ (plaquetteHolonomy4D L ω_exc x₀ μ₀ n))
      (fun n _ => sub_nonneg.mpr (hχ_le_one _))
      (Finset.mem_univ ν₁)
    rw [h_hol_exc] at hn_le
    exact le_trans hn_le (le_trans hm_le hx_le)
  -- Open sets `U₁ = {S < δ₀/3}` (`1 ∈ U₁`) and `U₂ = {2*δ₀/3 < S}` (`ω_exc ∈ U₂`) have positive Haar measure!
  let U₁ : Set (GaugeField4D L G) := {ω | S ω < δ₀ / 3}
  let U₂ : Set (GaugeField4D L G) := {ω | 2 * δ₀ / 3 < S ω}
  have hU₁_open : IsOpen U₁ := isOpen_Iio.preimage hS_cont
  have hU₂_open : IsOpen U₂ := isOpen_Ioi.preimage hS_cont
  have hU₁_ne : U₁.Nonempty := ⟨1, by show S 1 < δ₀ / 3; rw [hS_one]; linarith⟩
  have hU₂_ne : U₂.Nonempty := ⟨ω_exc, by show 2 * δ₀ / 3 < S ω_exc; linarith⟩
  have hμU₁_pos : 0 < μ.real U₁ := by
    rw [Measure.real]
    exact ENNReal.toReal_pos (ne_of_gt (hU₁_open.measure_pos μ hU₁_ne)) (measure_ne_top μ U₁)
  have hμU₂_pos : 0 < μ.real U₂ := by
    rw [Measure.real]
    exact ENNReal.toReal_pos (ne_of_gt (hU₂_open.measure_pos μ hU₂_ne)) (measure_ne_top μ U₂)
  -- Upper bound `M_S := 32 * L^4` for `S`
  let M_S : ℝ := 32 * ((L : ℝ) ^ 4)
  have hMS_nn : 0 ≤ M_S := by dsimp [M_S]; positivity
  have hS_bounds : ∀ ω : GaugeField4D L G, 0 ≤ S ω ∧ S ω ≤ M_S := by
    intro ω
    refine ⟨hS_nn ω, ?_⟩
    change (∑ x : Site4D L, ∑ m : Fin 4, ∑ n : Fin 4, (1 - χ (plaquetteHolonomy4D L ω x m n))) ≤ M_S
    have hp2 : ∀ (x : Site4D L) (m n : Fin 4), 1 - χ (plaquetteHolonomy4D L ω x m n) ≤ 2 :=
      fun x m n => by linarith [hχ_ge_neg_one (plaquetteHolonomy4D L ω x m n)]
    have hs := Finset.sum_le_sum (s := (Finset.univ : Finset (Site4D L))) (fun x _ =>
      Finset.sum_le_sum (s := (Finset.univ : Finset (Fin 4))) (fun m _ =>
        Finset.sum_le_sum (s := (Finset.univ : Finset (Fin 4))) (fun n _ => hp2 x m n)))
    simp only [Finset.sum_const, Finset.card_fin, nsmul_eq_mul] at hs
    have hcard_L4 : (Finset.univ : Finset (Site4D L)).card = L ^ 4 := by simp [Site4D]; ring
    rw [hcard_L4] at hs; push_cast at hs; dsimp [M_S]; linarith
  -- Lower bound `∫ x, (∫ y, (S x - S y)^2 ∂μ) ∂μ >= (δ₀/3)^2 * μ(U₂) * μ(U₁) > 0`!
  have h_var_pos : 0 < ∫ x, (∫ y, (S x - S y) ^ 2 ∂μ) ∂μ := by
    have h_y_int : ∀ x, Integrable (fun y => (S x - S y) ^ 2) μ := fun x =>
      ((continuous_const.sub hS_cont).pow 2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have h_inner_on_U₁ : ∀ x ∈ U₁, (δ₀ / 3) ^ 2 * μ.real U₂ ≤ ∫ y, (S x - S y) ^ 2 ∂μ := by
      intro x hx
      have h_sub : (∫ y in U₂, (S x - S y) ^ 2 ∂μ) ≤ ∫ y, (S x - S y) ^ 2 ∂μ :=
        setIntegral_le_integral (h_y_int x) (Filter.Eventually.of_forall (fun y => sq_nonneg _))
      have h_on_U₂ : ∀ y ∈ U₂, (δ₀ / 3) ^ 2 ≤ (S x - S y) ^ 2 := by
        intro y hy
        change S x < δ₀ / 3 at hx
        change 2 * δ₀ / 3 < S y at hy
        nlinarith
      have hm := setIntegral_mono_on integrableOn_const (h_y_int x).integrableOn hU₂_open.measurableSet h_on_U₂
      rw [setIntegral_const, smul_eq_mul, mul_comm] at hm
      exact le_trans hm h_sub
    have h_x_int : Integrable (fun x => ∫ y, (S x - S y) ^ 2 ∂μ) μ := by
      have hS_int : Integrable S μ := hS_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
      have hS2_int : Integrable (fun y => (S y) ^ 2) μ := (hS_cont.pow 2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
      have h_fn : (fun x => ∫ y, (S x - S y) ^ 2 ∂μ) =
          (fun x => (S x) ^ 2 - (2 * (∫ y, S y ∂μ)) * S x + (∫ y, (S y) ^ 2 ∂μ)) := by
        funext x
        have h1 : Integrable (fun y : GaugeField4D L G => (S x) ^ 2 - (2 * S x) * S y) μ :=
          (integrable_const ((S x) ^ 2)).sub (hS_int.const_mul (2 * S x))
        calc (∫ y, (S x - S y) ^ 2 ∂μ)
          _ = ∫ y, (((S x) ^ 2 - (2 * S x) * S y) + (S y) ^ 2) ∂μ :=
            integral_congr_ae (Filter.Eventually.of_forall (fun y => by ring))
          _ = (∫ y, ((S x) ^ 2 - (2 * S x) * S y) ∂μ) + (∫ y, (S y) ^ 2 ∂μ) :=
            integral_add h1 hS2_int
          _ = (∫ _ : GaugeField4D L G, (S x) ^ 2 ∂μ) - (∫ y, (2 * S x) * S y ∂μ) + (∫ y, (S y) ^ 2 ∂μ) := by
            rw [integral_sub (integrable_const ((S x) ^ 2)) (hS_int.const_mul (2 * S x))]
          _ = (S x) ^ 2 - (2 * (∫ y, S y ∂μ)) * S x + (∫ y, (S y) ^ 2 ∂μ) := by
            rw [integral_const_mul]
            simp [integral_const, Measure.real, measure_univ]
            ring
      rw [h_fn]
      exact (hS2_int.sub (hS_int.const_mul _)).add (integrable_const _)
    have h_outer_sub : (∫ x in U₁, (∫ y, (S x - S y) ^ 2 ∂μ) ∂μ) ≤ ∫ x, (∫ y, (S x - S y) ^ 2 ∂μ) ∂μ :=
      setIntegral_le_integral h_x_int (Filter.Eventually.of_forall (fun x => integral_nonneg (fun y => sq_nonneg _)))
    have hm_out := setIntegral_mono_on integrableOn_const h_x_int.integrableOn hU₁_open.measurableSet h_inner_on_U₁
    rw [setIntegral_const, smul_eq_mul, mul_comm] at hm_out
    have h_pos_const : 0 < ((δ₀ / 3) ^ 2 * μ.real U₂) * μ.real U₁ := by positivity
    exact lt_of_lt_of_le h_pos_const (le_trans hm_out h_outer_sub)
  refine ⟨h_var_pos, fun β₁ β₂ hβ₁ hlt => ?_⟩
  -- Apply `gibbs_chebyshev_variance_cooling_lower_bound` and divide by `16 * L^4 > 0`!
  have h_cool := gibbs_chebyshev_variance_cooling_lower_bound μ S M_S hMS_nn
    hS_cont.aestronglyMeasurable hS_bounds β₁ β₂ hβ₁ (le_of_lt hlt)
  dsimp at h_cool
  have h_lhs_pos : 0 < ((β₂ - β₁) / 2) * Real.exp (-(2 * β₂ * M_S)) *
      (∫ x, (∫ y, (S x - S y) ^ 2 ∂μ) ∂μ) := by
    have hΔ_pos : 0 < (β₂ - β₁) / 2 := by linarith
    exact mul_pos (mul_pos hΔ_pos (Real.exp_pos _)) h_var_pos
  have h_S_strict : (∫ x, S x * Real.exp (-(β₂ * S x)) ∂μ) / (∫ x, Real.exp (-(β₂ * S x)) ∂μ) <
      (∫ x, S x * Real.exp (-(β₁ * S x)) ∂μ) / (∫ x, Real.exp (-(β₁ * S x)) ∂μ) := by linarith
  have hL_pos : 0 < (16 * ((L : ℝ) ^ 4)) := by
    have hLp : (0 : ℝ) < (L : ℝ) := by exact_mod_cast (NeZero.pos L)
    positivity
  have h_avg_eq : ∀ b : ℝ,
      wilsonBoltzmannExpectation4D L G χ b (wilsonAvgPlaquetteDefect4D G L χ) =
        ((∫ x, S x * Real.exp (-(b * S x)) ∂μ) / (∫ x, Real.exp (-(b * S x)) ∂μ)) / (16 * ((L : ℝ) ^ 4)) := by
    intro b
    unfold wilsonBoltzmannExpectation4D wilsonAvgPlaquetteDefect4D wilsonPartition4D
      wilsonBoltzmannWeight4D wilsonAction4D
    have h_num : (∫ ω, (S ω / (16 * ((L : ℝ) ^ 4))) * Real.exp (-(b * S ω)) ∂μ) =
        (∫ ω, S ω * Real.exp (-(b * S ω)) ∂μ) / (16 * ((L : ℝ) ^ 4)) := by
      have hfn : (fun ω => (S ω / (16 * ((L : ℝ) ^ 4))) * Real.exp (-(b * S ω))) =
          (fun ω => (S ω * Real.exp (-(b * S ω))) / (16 * ((L : ℝ) ^ 4))) := by funext ω; ring
      rw [hfn, integral_div]
    change (∫ ω, (S ω / (16 * ((L : ℝ) ^ 4))) * Real.exp (-(b * S ω)) ∂μ) /
      (∫ ω, Real.exp (-(b * S ω)) ∂μ) = _
    rw [h_num, div_right_comm]
  rw [h_avg_eq β₂, h_avg_eq β₁]
  exact div_lt_div_of_pos_right h_S_strict hL_pos

/-- 3. ITEM 1 REDUCTION: COARSE-VS-FINE BLOCK DISORDER GAIN CERTIFICATE -> `Rung5COpenCrossoverCertificate`!
       Once coarse-vs-fine block disorder `<d_coarse(g)> - <d_fine(g)> >= 2 * η_block > 0` holds on a finite
       crossover mesh `grid` covering `[β_IR, β_UV_star]` with Lipschitz slack `L_gain * δ_mesh <= η_block`,
       `Rung5COpenCrossoverCertificate β_IR β_UV_star` is inhabited immediately! -/
structure Rung5CBlockDisorderGainCertificate (β_IR β_UV_star : ℝ) where
  d_fine : ℝ → ℝ
  d_coarse : ℝ → ℝ
  c_RG : ℝ
  η_block : ℝ
  hc_RG : 0 < c_RG
  hη_block : 0 < η_block
  grid : Finset ℝ
  δ_mesh : ℝ
  L_gain : ℝ
  hL_gain : 0 ≤ L_gain
  h_mesh_small : L_gain * δ_mesh ≤ η_block
  h_cover : ∀ β ∈ Set.Icc β_IR β_UV_star, ∃ g ∈ grid, |β - g| ≤ δ_mesh
  h_lip : ∀ β g : ℝ, |β - g| ≤ δ_mesh →
    |(d_coarse β - d_fine β) - (d_coarse g - d_fine g)| ≤ L_gain * |β - g|
  h_grid_gain : ∀ g ∈ grid, 2 * η_block ≤ d_coarse g - d_fine g

def rung5C_certificate_from_block_disorder_gain
    {β_IR β_UV_star : ℝ} (cert_gain : Rung5CBlockDisorderGainCertificate β_IR β_UV_star) :
    Rung5COpenCrossoverCertificate β_IR β_UV_star where
  η_min := cert_gain.c_RG * cert_gain.η_block
  hη_pos := mul_pos cert_gain.hc_RG cert_gain.hη_block
  grid := cert_gain.grid
  δ_mesh := cert_gain.δ_mesh
  L_lip := cert_gain.c_RG * cert_gain.L_gain
  hL_nonneg := mul_nonneg (le_of_lt cert_gain.hc_RG) cert_gain.hL_gain
  h_mesh_small := by
    calc (cert_gain.c_RG * cert_gain.L_gain) * cert_gain.δ_mesh
      _ = cert_gain.c_RG * (cert_gain.L_gain * cert_gain.δ_mesh) := by ring
      _ ≤ cert_gain.c_RG * cert_gain.η_block :=
        mul_le_mul_of_nonneg_left cert_gain.h_mesh_small (le_of_lt cert_gain.hc_RG)
  E_drift := fun β => cert_gain.c_RG * (cert_gain.d_coarse β - cert_gain.d_fine β)
  h_cover := cert_gain.h_cover
  h_lip := fun β g hbg => by
    have hsub : cert_gain.c_RG * (cert_gain.d_coarse β - cert_gain.d_fine β) -
        cert_gain.c_RG * (cert_gain.d_coarse g - cert_gain.d_fine g) =
        cert_gain.c_RG * ((cert_gain.d_coarse β - cert_gain.d_fine β) -
          (cert_gain.d_coarse g - cert_gain.d_fine g)) := by ring
    rw [hsub, abs_mul, abs_of_pos cert_gain.hc_RG, mul_assoc]
    exact mul_le_mul_of_nonneg_left (cert_gain.h_lip β g hbg) (le_of_lt cert_gain.hc_RG)
  h_grid_pos := fun g hg => by
    have hm := mul_le_mul_of_nonneg_left (cert_gain.h_grid_gain g hg) (le_of_lt cert_gain.hc_RG)
    linarith [show cert_gain.c_RG * (2 * cert_gain.η_block) = 2 * (cert_gain.c_RG * cert_gain.η_block) by ring]

end GibbsChebyshevStrictCoolingAndBlockDisorder

end RiemannBlueprint.PipelineStageL122UDCGibbsChebyshevStrictCoolingAndBlockDisorderBridge

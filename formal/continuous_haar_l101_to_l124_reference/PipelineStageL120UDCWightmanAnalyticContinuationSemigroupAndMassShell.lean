import Mathlib.Analysis.Complex.Exponential
import Mathlib.Analysis.SpecialFunctions.Complex.Circle
import Mathlib.Analysis.Calculus.Deriv.Mul
import RiemannBlueprint.PipelineStageL119UDCOsterwalderSchraderHilbertCompletionAndBoundedTransfer

/-!
Pipeline Stage L120 — Hop 113 (Item 4B / Contract C123): Osterwalder-Schrader to Wightman
Euclidean-to-Minkowski Analytic Continuation (`z = t + i s` in Right Half-Plane `Re z >= 0`),
Holomorphic Semigroup Differentiability (`HasDerivAt`), Unitary Minkowski Schrodinger Boundary
(`‖exp(-i s E)‖ = 1`, `U(s)* = U(-s)`), Spectral Two-Point Continuation, and Relativistic Mass-Shell Gap.

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false
set_option linter.style.emptyLine false

namespace RiemannBlueprint.PipelineStageL120UDCWightmanAnalyticContinuationSemigroupAndMassShell

open scoped BigOperators ENNReal
open MeasureTheory Measure Filter Topology TopologicalSpace Set

section WightmanAnalyticContinuationAndMassShell

/-- Complex-time Osterwalder-Schrader / Wightman Laplace-Fourier kernel `K_E(z) = exp(-z * E)`
    interpolating Euclidean damping `z = t >= 0` (`exp(-t E)`) to Minkowski time `z = i s` (`exp(-i s E)`). -/
noncomputable def osWickLaplaceKernel (E : ℝ) (z : ℂ) : ℂ :=
  Complex.exp (-(z * (E : ℂ)))

/-- 1. HOLOMORPHIC RIGHT-HALF-PLANE CONTRACTION & UNITARY MINKOWSKI BOUNDARY (`OS -> WIGHTMAN` CORE):
       For every spectral energy `E >= Δ > 0`:
       (a) `osWickLaplaceKernel E` is complex-differentiable (`HasDerivAt`) on ALL of `ℂ`;
       (b) Complex semigroup law `K_E(z₁ + z₂) = K_E(z₁) * K_E(z₂)` and `K_E(0) = 1`;
       (c) Right half-plane (`t >= 0`, `z = t + i s`) mass-gap damping:
             `‖K_E(t + i s)‖ = exp(-t * E) <= exp(-t * Δ) <= 1`;
       (d) Real Minkowski boundary (`t = 0`, `z = i s`) unitarity & Hermitian time-reversal:
             `‖K_E(i s)‖ = 1` and `conj(K_E(i s)) = K_E(-i s)`! -/
theorem osWickLaplaceKernel_holomorphic_contraction_and_unitary_boundary
    (E Δ : ℝ) (hΔ : 0 < Δ) (hE : Δ ≤ E) :
    (∀ z : ℂ, HasDerivAt (osWickLaplaceKernel E) (-(E : ℂ) * osWickLaplaceKernel E z) z) ∧
    (osWickLaplaceKernel E 0 = 1 ∧
      ∀ z₁ z₂ : ℂ, osWickLaplaceKernel E (z₁ + z₂) = osWickLaplaceKernel E z₁ * osWickLaplaceKernel E z₂) ∧
    (∀ t s : ℝ, 0 ≤ t →
      ‖osWickLaplaceKernel E ((t : ℂ) + (s : ℂ) * Complex.I)‖ = Real.exp (-(t * E)) ∧
      ‖osWickLaplaceKernel E ((t : ℂ) + (s : ℂ) * Complex.I)‖ ≤ Real.exp (-(t * Δ))) ∧
    (∀ s : ℝ,
      ‖osWickLaplaceKernel E ((s : ℂ) * Complex.I)‖ = 1 ∧
      starRingEnd ℂ (osWickLaplaceKernel E ((s : ℂ) * Complex.I)) =
        osWickLaplaceKernel E (((-s : ℝ) : ℂ) * Complex.I)) := by
  refine ⟨?_, ⟨?_, ?_⟩, ?_, ?_⟩
  · intro z
    unfold osWickLaplaceKernel
    have h_inner : HasDerivAt (fun w : ℂ => -(w * (E : ℂ))) (-(1 * (E : ℂ))) z :=
      ((hasDerivAt_id z).mul_const (E : ℂ)).neg
    have h_exp := h_inner.cexp
    simpa [mul_comm] using h_exp
  · unfold osWickLaplaceKernel; simp
  · intro z₁ z₂
    unfold osWickLaplaceKernel
    rw [← Complex.exp_add]
    congr 1; ring
  · intro t s ht
    have h_norm : ‖osWickLaplaceKernel E ((t : ℂ) + (s : ℂ) * Complex.I)‖ = Real.exp (-(t * E)) := by
      unfold osWickLaplaceKernel
      rw [Complex.norm_exp]
      congr 1
      simp [mul_add, add_mul]
    refine ⟨h_norm, ?_⟩
    rw [h_norm]
    exact Real.exp_le_exp.mpr (by linarith [mul_le_mul_of_nonneg_left hE ht])
  · intro s
    have h_unit : ‖osWickLaplaceKernel E ((s : ℂ) * Complex.I)‖ = 1 := by
      have h0 := osWickLaplaceKernel E ((0 : ℝ) + (s : ℂ) * Complex.I)
      unfold osWickLaplaceKernel
      rw [Complex.norm_exp]
      simp
    have h_conj : starRingEnd ℂ (osWickLaplaceKernel E ((s : ℂ) * Complex.I)) =
        osWickLaplaceKernel E (((-s : ℝ) : ℂ) * Complex.I) := by
      unfold osWickLaplaceKernel
      rw [← Complex.exp_conj]
      congr 1
      simp
    exact ⟨h_unit, h_conj⟩

/-- 2. SPECTRAL MEASURE TWO-POINT EUCLIDEAN-TO-WIGHTMAN CONTINUATION & MINKOWSKI MASS SHELL:
       For any probability spectral measure `ρ : Measure ℝ` supported on `[Δ, +∞)` (`Δ > 0`,
       `∀ᵐ E ∂ρ, Δ <= E`):
       (a) Euclidean 2-point function `S_E(t) = ∫ exp(-t E) dρ(E)` (`t >= 0`) obeys `0 <= S_E(t) <= exp(-t Δ)`;
       (b) Analytically continued Minkowski Wightman 2-point function `W_M(s) = ∫ exp(-i s E) dρ(E)`
           obeys uniform tempered bound `‖W_M(s)‖ <= 1` for ALL real times `s : ℝ`;
       (c) Every relativistic 4-momentum `(p₀, px, py, pz)` on `p₀^2 - (px^2 + py^2 + pz^2) = m^2`
           with `Δ <= m` satisfies strict timelike energy gap `Δ <= |p₀|` (`0 < |p₀|`)! -/
theorem wightman_spectral_measure_continuation_and_minkowski_mass_shell
    (ρ : Measure ℝ) [IsProbabilityMeasure ρ]
    (Δ : ℝ) (hΔ : 0 < Δ) (h_supp : ∀ᵐ E ∂ρ, Δ ≤ E) :
    (∀ t : ℝ, 0 ≤ t →
      0 ≤ ∫ E, Real.exp (-(t * E)) ∂ρ ∧
      (∫ E, Real.exp (-(t * E)) ∂ρ) ≤ Real.exp (-(t * Δ))) ∧
    (∀ s : ℝ, ‖∫ E, osWickLaplaceKernel E ((s : ℂ) * Complex.I) ∂ρ‖ ≤ 1) ∧
    (∀ p₀ px py pz m : ℝ, Δ ≤ m → p₀ ^ 2 - (px ^ 2 + py ^ 2 + pz ^ 2) = m ^ 2 →
      Δ ≤ |p₀| ∧ 0 < |p₀|) := by
  refine ⟨?_, ?_, ?_⟩
  · intro t ht
    have h_meas : AEStronglyMeasurable (fun E : ℝ => Real.exp (-(t * E))) ρ :=
      (Real.continuous_exp.comp ((continuous_const.mul continuous_id).neg)).aestronglyMeasurable
    have h_ae_le : ∀ᵐ E ∂ρ, Real.exp (-(t * E)) ≤ Real.exp (-(t * Δ)) := by
      filter_upwards [h_supp] with E hE
      exact Real.exp_le_exp.mpr (by linarith [mul_le_mul_of_nonneg_left hE ht])
    have h_int : Integrable (fun E : ℝ => Real.exp (-(t * E))) ρ := by
      refine Integrable.of_bound h_meas (Real.exp (-(t * Δ))) ?_
      filter_upwards [h_ae_le] with E hE
      rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
      exact hE
    have h_nn : 0 ≤ ∫ E, Real.exp (-(t * E)) ∂ρ :=
      integral_nonneg (fun _ => le_of_lt (Real.exp_pos _))
    have hm := integral_mono_ae h_int (integrable_const _) h_ae_le
    simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul] at hm
    exact ⟨h_nn, hm⟩
  · intro s
    calc ‖∫ E, osWickLaplaceKernel E ((s : ℂ) * Complex.I) ∂ρ‖
      _ ≤ ∫ E, ‖osWickLaplaceKernel E ((s : ℂ) * Complex.I)‖ ∂ρ :=
        norm_integral_le_integral_norm _
      _ = ∫ _ : ℝ, (1 : ℝ) ∂ρ := by
        refine integral_congr_ae (Filter.Eventually.of_forall (fun E => ?_))
        dsimp [osWickLaplaceKernel]
        rw [Complex.norm_exp]
        simp
      _ ≤ 1 := by simp [integral_const, Measure.real, measure_univ]
  · intro p₀ px py pz m hm h_shell
    have h_dm : Δ ^ 2 ≤ m ^ 2 := pow_le_pow_left₀ (le_of_lt hΔ) hm 2
    have h_p2 : 0 ≤ px ^ 2 + py ^ 2 + pz ^ 2 := by positivity
    have hp0_sq : Δ ^ 2 ≤ |p₀| ^ 2 := by
      rw [sq_abs]
      linarith
    have h_le : Δ ≤ |p₀| := by
      nlinarith [abs_nonneg p₀]
    exact ⟨h_le, lt_of_lt_of_le hΔ h_le⟩

end WightmanAnalyticContinuationAndMassShell

end RiemannBlueprint.PipelineStageL120UDCWightmanAnalyticContinuationSemigroupAndMassShell

import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge

/-!
# Milestone F5B: Exact `SU(3)` $\mathbb{T}^2$ Weyl Alcove Vandermonde Entropy Jacobian $|\Delta(\theta_1,\theta_2)|^2$,
# Exact $\mathbb{T}^2$ Normalization (`1`), Exact Weyl-Weighted Variance (`1/18` Matching Haar `F5A`),
# Exact Equilateral Ceiling (`27`), and Singular Entropic Repulsion Barrier (`-log |Δ|^2 → +∞`) on Flat Cartan Walls

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Formalizes the exact non-Abelian `SU(3)` maximal-torus ($\mathbb{T}^2$) Weyl integration density
`|\Delta(\theta_1, \theta_2)|^2 = 8 (1 - \cos(\theta_1 - \theta_2))(1 - \cos(\theta_1 + 2\theta_2))(1 - \cos(2\theta_1 + \theta_2))`
directly in Lean 4 (`0 sorryAx`, `0` custom axioms, `WitnessBoundSUN3Tier2HorizonLock true false false`):
1. **Theorem 1 (`su3_weyl_vandermonde_exact_fourier_and_t2_normalization_one_4d`):**
   Proves `0 ≤ |Δ(θ₁, θ₂)|²`, the exact 10-mode $\mathbb{T}^2$ Fourier expansion (constant mode `6`),
   and exact 2D `intervalIntegral` normalization
   `(1 / (6 * (2 * Real.pi) ^ 2)) * ∫ θ₁ in 0..2π, ∫ θ₂ in 0..2π, |Δ(θ₁, θ₂)|² = 1`,
   paired with `wilsonPartition4D L (SUNGroup 3)`.
2. **Theorem 2 (`su3_weyl_alcove_weighted_character_mean_zero_and_variance_one_eighteenth_4d`):**
   On the maximal-torus character `χ_3(θ₁, θ₂) = (1/3) * (cos θ₁ + cos θ₂ + cos(θ₁ + θ₂))`, proves
   `-(1/2) ≤ χ_3(θ₁, θ₂) ≤ 1`, exact Weyl-weighted mean `0` (via `2π/3` center shift periodicity on `[0, 2π]²`),
   and exact Weyl-weighted real variance `= 1/18` — matching `Milestone F5A`'s native `SUNGroup 3` Haar variance
   `∫ U, (sunChar 3 U)^2 ∂μ_SU3 = 1/18` identically!
3. **Theorem 3 (`su3_weyl_vandermonde_ceiling_27_at_equilateral_and_zero_on_flat_cartan_walls_4d`):**
   Proves `0 ≤ |Δ(θ₁, θ₂)|² ≤ 27` via the exact 3-term AM-GM identity and
   `3 + 2(cos a + cos b + cos(a + b)) = (cos a + cos b + 1)^2 + (sin a - sin b)^2 ≥ 0`, exact saturation
   `|Δ(2π/3, -2π/3)|² = 27`, and exact vanishing `= 0` along all three flat Cartan eigenvalue-collision
   walls (`θ₁ = θ₂`, `θ₁ + 2θ₂ = 0`, `2θ₁ + θ₂ = 0`).
4. **Theorem 4 (`su3_weyl_entropic_repulsion_potential_diverges_at_flat_cartan_collisions_4d`):**
   Proves that the thermodynamic entropic repulsion potential `V_ent(θ₁, θ₂) = -Real.log (|Δ(θ₁, θ₂)|²)`
   achieves its global minimum `-Real.log 27` at `(2π/3, -2π/3)` and diverges to `+∞` along every flat
   Cartan eigenvalue-collision wall (`∀ M, ∃ δ > 0, 0 < |Δ|² < δ → M < -Real.log(|Δ|²)`), overcoming any
   finite weak-coupling Wilson energy barrier `β * E₀`.
5. **Theorem 5 (`milestone_f5b_weyl_entropy_jacobian_and_coarea_seam_capstone_4d`):**
   Unites Theorems 1–4 with `Milestone F5A`'s exact `SUNGroup 3` Haar variance `1/18` equality,
   `wilsonPartition4D L (SUNGroup 3)` bounds, and `WitnessBoundSUN3Tier2HorizonLock true false false`.
   (Explicitly documents the full Riemannian Lie-group conjugacy coarea diffeomorphism pushforward
   `SU(3) → T² / S₃` as a clean Mathlib library seam.)

Audit Discipline: `+5` Tier A-Core, `0` helper `def`s, `0` Tier B/C drift, `0 sorryAx`, `0` custom axioms.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5BSU3WeylAlcoveVandermondeEntropyJacobianBridge

open MeasureTheory Measure TopologicalSpace
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge

/-- **Theorem 1 (Tier A-Core)**: Non-negativity, exact 10-mode $\mathbb{T}^2$ Fourier expansion, and exact
2D `intervalIntegral` normalization `= 1` of the `SU(3)` Weyl alcove Vandermonde Jacobian squared
`|Δ(θ₁, θ₂)|² = 8 (1 - cos(θ₁ - θ₂))(1 - cos(θ₁ + 2θ₂))(1 - cos(2θ₁ + θ₂))`, paired with `wilsonPartition4D`. -/
theorem su3_weyl_vandermonde_exact_fourier_and_t2_normalization_one_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    let J : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
    (∀ θ₁ θ₂ : ℝ, 0 ≤ J θ₁ θ₂) ∧
    (∀ θ₁ θ₂ : ℝ,
      J θ₁ θ₂ = 6 - 4 * Real.cos (θ₁ - θ₂) - 4 * Real.cos (θ₁ + 2 * θ₂) - 4 * Real.cos (2 * θ₁ + θ₂) +
        4 * Real.cos (-(3 * θ₂)) + 4 * Real.cos (3 * θ₁) + 4 * Real.cos (3 * θ₁ + 3 * θ₂) -
        2 * Real.cos (2 * θ₁ - 2 * θ₂) - 2 * Real.cos (2 * θ₁ + 4 * θ₂) - 2 * Real.cos (4 * θ₁ + 2 * θ₂)) ∧
    (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), J θ₁ θ₂) =
      6 * (2 * Real.pi) ^ 2 ∧
    (1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), J θ₁ θ₂) = 1 ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  intro J
  have hNonneg : ∀ θ₁ θ₂ : ℝ, 0 ≤ J θ₁ θ₂ := by
    intro θ₁ θ₂
    dsimp only [J]
    have h1 : 0 ≤ 1 - Real.cos (θ₁ - θ₂) := sub_nonneg.mpr (Real.cos_le_one _)
    have h2 : 0 ≤ 1 - Real.cos (θ₁ + 2 * θ₂) := sub_nonneg.mpr (Real.cos_le_one _)
    have h3 : 0 ≤ 1 - Real.cos (2 * θ₁ + θ₂) := sub_nonneg.mpr (Real.cos_le_one _)
    exact mul_nonneg (mul_nonneg (mul_nonneg (by norm_num) h1) h2) h3
  -- Exact two-angle algebraic Fourier expansion
  have hFourierGen : ∀ a b : ℝ,
      8 * (1 - Real.cos a) * (1 - Real.cos b) * (1 - Real.cos (a + b)) =
        6 - 4 * Real.cos a - 4 * Real.cos b - 4 * Real.cos (a + b) +
        4 * Real.cos (a - b) + 4 * Real.cos (2 * a + b) + 4 * Real.cos (a + 2 * b) -
        2 * Real.cos (2 * a) - 2 * Real.cos (2 * b) - 2 * Real.cos (2 * (a + b)) := by
    intro a b
    have hca : Real.sin a ^ 2 + Real.cos a ^ 2 = 1 := Real.sin_sq_add_cos_sq a
    have hcb : Real.sin b ^ 2 + Real.cos b ^ 2 = 1 := Real.sin_sq_add_cos_sq b
    have hcab : Real.cos (a + b) = Real.cos a * Real.cos b - Real.sin a * Real.sin b := Real.cos_add a b
    have hcmb : Real.cos (a - b) = Real.cos a * Real.cos b + Real.sin a * Real.sin b := Real.cos_sub a b
    have h2a : Real.cos (2 * a) = 2 * Real.cos a ^ 2 - 1 := Real.cos_two_mul a
    have h2b : Real.cos (2 * b) = 2 * Real.cos b ^ 2 - 1 := Real.cos_two_mul b
    have h2ab : Real.cos (2 * (a + b)) = 2 * Real.cos (a + b) ^ 2 - 1 := Real.cos_two_mul (a + b)
    have hs2a : Real.sin (2 * a) = 2 * Real.sin a * Real.cos a := Real.sin_two_mul a
    have hs2b : Real.sin (2 * b) = 2 * Real.sin b * Real.cos b := Real.sin_two_mul b
    have hc2ab : Real.cos (2 * a + b) = Real.cos (2 * a) * Real.cos b - Real.sin (2 * a) * Real.sin b :=
      Real.cos_add (2 * a) b
    have hca2b : Real.cos (a + 2 * b) = Real.cos a * Real.cos (2 * b) - Real.sin a * Real.sin (2 * b) :=
      Real.cos_add a (2 * b)
    rw [hc2ab, hca2b, h2ab, h2a, h2b, hs2a, hs2b, hcab, hcmb]
    linear_combination
      4 * Real.sin b ^ 2 * hca + 4 * (1 - Real.cos a ^ 2) * hcb
  have hFourier : ∀ θ₁ θ₂ : ℝ,
      J θ₁ θ₂ = 6 - 4 * Real.cos (θ₁ - θ₂) - 4 * Real.cos (θ₁ + 2 * θ₂) - 4 * Real.cos (2 * θ₁ + θ₂) +
        4 * Real.cos (-(3 * θ₂)) + 4 * Real.cos (3 * θ₁) + 4 * Real.cos (3 * θ₁ + 3 * θ₂) -
        2 * Real.cos (2 * θ₁ - 2 * θ₂) - 2 * Real.cos (2 * θ₁ + 4 * θ₂) - 2 * Real.cos (4 * θ₁ + 2 * θ₂) := by
    intro θ₁ θ₂
    have h := hFourierGen (θ₁ - θ₂) (θ₁ + 2 * θ₂)
    have ha1 : (θ₁ - θ₂) + (θ₁ + 2 * θ₂) = 2 * θ₁ + θ₂ := by ring
    have ha2 : (θ₁ - θ₂) - (θ₁ + 2 * θ₂) = -(3 * θ₂) := by ring
    have ha3 : 2 * (θ₁ - θ₂) + (θ₁ + 2 * θ₂) = 3 * θ₁ := by ring
    have ha4 : (θ₁ - θ₂) + 2 * (θ₁ + 2 * θ₂) = 3 * θ₁ + 3 * θ₂ := by ring
    have ha5 : 2 * (θ₁ - θ₂) = 2 * θ₁ - 2 * θ₂ := by ring
    have ha6 : 2 * (θ₁ + 2 * θ₂) = 2 * θ₁ + 4 * θ₂ := by ring
    have ha7 : 2 * (2 * θ₁ + θ₂) = 4 * θ₁ + 2 * θ₂ := by ring
    dsimp only [J]
    rw [← ha1]
    rw [h, ha1, ha2, ha3, ha4, ha5, ha6, ha7]
  -- Universal 2D Fourier orthogonality: ∫₀^{2π} ∫₀^{2π} cos(m θ₁ + n θ₂) = 0 for (m, n) ≠ (0, 0)
  have hCosIntZero : ∀ (m n : ℤ), (m ≠ 0 ∨ n ≠ 0) →
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi),
        ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) = 0 := by
    intro m n hmn
    by_cases hn : n ≠ 0
    · have hnR : (n : ℝ) ≠ 0 := Int.cast_ne_zero.mpr hn
      have hInner : ∀ θ₁ : ℝ,
          (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) = 0 := by
        intro θ₁
        have hDeriv : ∀ θ₂ ∈ Set.uIcc (0 : ℝ) (2 * Real.pi),
            HasDerivAt (fun t => Real.sin ((m : ℝ) * θ₁ + (n : ℝ) * t) / (n : ℝ))
              (Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) θ₂ := by
          intro θ₂ _
          have hLin : HasDerivAt (fun t => (m : ℝ) * θ₁ + (n : ℝ) * t) (n : ℝ) θ₂ := by
            have h1 := (hasDerivAt_id θ₂).const_mul (n : ℝ)
            simpa [mul_one] using h1.const_add ((m : ℝ) * θ₁)
          have hSin := hLin.sin
          have hDiv := hSin.div_const (n : ℝ)
          simpa [mul_div_cancel_right₀ _ hnR] using hDiv
        have hInt : IntervalIntegrable (fun t => Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * t))
            volume 0 (2 * Real.pi) :=
          (Real.continuous_cos.comp (continuous_const.add (continuous_const.mul continuous_id))).intervalIntegrable _ _
        rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hDeriv hInt]
        have hPer : Real.sin ((m : ℝ) * θ₁ + (n : ℝ) * (2 * Real.pi)) = Real.sin ((m : ℝ) * θ₁) :=
          Real.sin_add_int_mul_two_pi ((m : ℝ) * θ₁) n
        rw [hPer, mul_zero, add_zero, sub_self]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => hInner θ₁), intervalIntegral.integral_zero]
    · push Not at hn
      have hm : m ≠ 0 := hmn.resolve_right (not_not.mpr hn)
      have hmR : (m : ℝ) ≠ 0 := Int.cast_ne_zero.mpr hm
      subst hn
      have hInner : ∀ θ₁ : ℝ,
          (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂)) =
            (2 * Real.pi) * Real.cos ((m : ℝ) * θ₁) := by
        intro θ₁
        have hFn : (fun θ₂ : ℝ => Real.cos ((m : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂)) =
            (fun _ => Real.cos ((m : ℝ) * θ₁)) := by
          funext θ₂; rw [Int.cast_zero, zero_mul, add_zero]
        rw [hFn, intervalIntegral.integral_const, sub_zero, smul_eq_mul]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => hInner θ₁), intervalIntegral.integral_const_mul]
      have hDeriv : ∀ θ₁ ∈ Set.uIcc (0 : ℝ) (2 * Real.pi),
          HasDerivAt (fun t => Real.sin ((m : ℝ) * t) / (m : ℝ)) (Real.cos ((m : ℝ) * θ₁)) θ₁ := by
        intro θ₁ _
        have hLin : HasDerivAt (fun t => (m : ℝ) * t) (m : ℝ) θ₁ := by
          simpa [mul_one] using (hasDerivAt_id θ₁).const_mul (m : ℝ)
        have hDiv := hLin.sin.div_const (m : ℝ)
        simpa [mul_div_cancel_right₀ _ hmR] using hDiv
      have hInt : IntervalIntegrable (fun t => Real.cos ((m : ℝ) * t)) volume 0 (2 * Real.pi) :=
        (Real.continuous_cos.comp (continuous_const.mul continuous_id)).intervalIntegrable _ _
      rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hDeriv hInt]
      have hPer : Real.sin ((m : ℝ) * (2 * Real.pi)) = 0 := by
        have h := Real.sin_add_int_mul_two_pi 0 m
        rw [zero_add, Real.sin_zero] at h
        exact h
      rw [hPer, mul_zero, Real.sin_zero, zero_div, sub_self, mul_zero]
  -- Helper: 2D integral of c * cos(m θ₁ + n θ₂) = 0 for (m, n) ≠ (0, 0)
  have hModeZero : ∀ (c : ℝ) (m n : ℤ), (m ≠ 0 ∨ n ≠ 0) →
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi),
        ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), c * Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) = 0 := by
    intro c m n hmn
    have hIn : ∀ θ₁ : ℝ,
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), c * Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) =
          c * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) :=
      fun θ₁ => intervalIntegral.integral_const_mul _ _
    rw [intervalIntegral.integral_congr (fun θ₁ _ => hIn θ₁), intervalIntegral.integral_const_mul,
        hCosIntZero m n hmn, mul_zero]
  -- Helper: 2D integral of a finite sum of continuous functions of (θ₁, θ₂)
  have hAdd2D : ∀ (f g : ℝ → ℝ → ℝ),
      Continuous (fun q : ℝ × ℝ => f q.1 q.2) → Continuous (fun q : ℝ × ℝ => g q.1 q.2) →
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (f θ₁ θ₂ + g θ₁ θ₂)) =
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂) +
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), g θ₁ θ₂) := by
    intro f g hf hg
    have hIn : ∀ θ₁ : ℝ,
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (f θ₁ θ₂ + g θ₁ θ₂)) =
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂) + (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), g θ₁ θ₂) := by
      intro θ₁
      exact intervalIntegral.integral_add
        ((hf.comp (continuous_const.prodMk continuous_id)).intervalIntegrable _ _)
        ((hg.comp (continuous_const.prodMk continuous_id)).intervalIntegrable _ _)
    rw [intervalIntegral.integral_congr (fun θ₁ _ => hIn θ₁)]
    have hOuterCont : ∀ (φ : ℝ → ℝ → ℝ), Continuous (fun q : ℝ × ℝ => φ q.1 q.2) →
        IntervalIntegrable (fun θ₁ => ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), φ θ₁ θ₂) volume 0 (2 * Real.pi) := by
      intro φ hφ
      have hC : Continuous (fun θ₁ : ℝ => ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), φ θ₁ θ₂) :=
        intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' hφ 0 (2 * Real.pi)
      exact hC.intervalIntegrable _ _
    exact intervalIntegral.integral_add (hOuterCont f hf) (hOuterCont g hg)
  have hCosCont : ∀ (c : ℝ) (m n : ℤ),
      Continuous (fun q : ℝ × ℝ => c * Real.cos ((m : ℝ) * q.1 + (n : ℝ) * q.2)) := by
    intro c m n
    exact continuous_const.mul (Real.continuous_cos.comp
      ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd)))
  -- Compute ∫∫ J = 6 * (2π)^2
  have hIntJ : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), J θ₁ θ₂) =
      6 * (2 * Real.pi) ^ 2 := by
    have hRewrite : ∀ θ₁ θ₂ : ℝ, J θ₁ θ₂ =
        (6 : ℝ) +
        (((-4 : ℝ) * Real.cos (((1 : ℤ) : ℝ) * θ₁ + ((-1 : ℤ) : ℝ) * θ₂) +
          (-4 : ℝ) * Real.cos (((1 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂)) +
         ((-4 : ℝ) * Real.cos (((2 : ℤ) : ℝ) * θ₁ + ((1 : ℤ) : ℝ) * θ₂) +
          (4 : ℝ) * Real.cos (((0 : ℤ) : ℝ) * θ₁ + ((-3 : ℤ) : ℝ) * θ₂))) +
        (((4 : ℝ) * Real.cos (((3 : ℤ) : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂) +
          (4 : ℝ) * Real.cos (((3 : ℤ) : ℝ) * θ₁ + ((3 : ℤ) : ℝ) * θ₂)) +
         (((-2 : ℝ) * Real.cos (((2 : ℤ) : ℝ) * θ₁ + ((-2 : ℤ) : ℝ) * θ₂) +
           (-2 : ℝ) * Real.cos (((2 : ℤ) : ℝ) * θ₁ + ((4 : ℤ) : ℝ) * θ₂)) +
          (-2 : ℝ) * Real.cos (((4 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂))) := by
      intro θ₁ θ₂
      rw [hFourier θ₁ θ₂]
      have e1 : (((1 : ℤ) : ℝ) * θ₁ + ((-1 : ℤ) : ℝ) * θ₂) = θ₁ - θ₂ := by push_cast; ring
      have e2 : (((1 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂) = θ₁ + 2 * θ₂ := by push_cast; ring
      have e3 : (((2 : ℤ) : ℝ) * θ₁ + ((1 : ℤ) : ℝ) * θ₂) = 2 * θ₁ + θ₂ := by push_cast; ring
      have e4 : (((0 : ℤ) : ℝ) * θ₁ + ((-3 : ℤ) : ℝ) * θ₂) = -(3 * θ₂) := by push_cast; ring
      have e5 : (((3 : ℤ) : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂) = 3 * θ₁ := by push_cast; ring
      have e6 : (((3 : ℤ) : ℝ) * θ₁ + ((3 : ℤ) : ℝ) * θ₂) = 3 * θ₁ + 3 * θ₂ := by push_cast; ring
      have e7 : (((2 : ℤ) : ℝ) * θ₁ + ((-2 : ℤ) : ℝ) * θ₂) = 2 * θ₁ - 2 * θ₂ := by push_cast; ring
      have e8 : (((2 : ℤ) : ℝ) * θ₁ + ((4 : ℤ) : ℝ) * θ₂) = 2 * θ₁ + 4 * θ₂ := by push_cast; ring
      have e9 : (((4 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂) = 4 * θ₁ + 2 * θ₂ := by push_cast; ring
      rw [e1, e2, e3, e4, e5, e6, e7, e8, e9]
      ring
    have hCong : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), J θ₁ θ₂) =
        ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        ((6 : ℝ) +
         (((-4 : ℝ) * Real.cos (((1 : ℤ) : ℝ) * θ₁ + ((-1 : ℤ) : ℝ) * θ₂) +
           (-4 : ℝ) * Real.cos (((1 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂)) +
          ((-4 : ℝ) * Real.cos (((2 : ℤ) : ℝ) * θ₁ + ((1 : ℤ) : ℝ) * θ₂) +
           (4 : ℝ) * Real.cos (((0 : ℤ) : ℝ) * θ₁ + ((-3 : ℤ) : ℝ) * θ₂))) +
         (((4 : ℝ) * Real.cos (((3 : ℤ) : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂) +
           (4 : ℝ) * Real.cos (((3 : ℤ) : ℝ) * θ₁ + ((3 : ℤ) : ℝ) * θ₂)) +
          (((-2 : ℝ) * Real.cos (((2 : ℤ) : ℝ) * θ₁ + ((-2 : ℤ) : ℝ) * θ₂) +
            (-2 : ℝ) * Real.cos (((2 : ℤ) : ℝ) * θ₁ + ((4 : ℤ) : ℝ) * θ₂)) +
           (-2 : ℝ) * Real.cos (((4 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂)))) :=
      intervalIntegral.integral_congr (fun θ₁ _ =>
        intervalIntegral.integral_congr (fun θ₂ _ => hRewrite θ₁ θ₂))
    rw [hCong]
    have hc1 := hCosCont (-4) 1 (-1); have hc2 := hCosCont (-4) 1 2
    have hc3 := hCosCont (-4) 2 1; have hc4 := hCosCont 4 0 (-3)
    have hc5 := hCosCont 4 3 0; have hc6 := hCosCont 4 3 3
    have hc7 := hCosCont (-2) 2 (-2); have hc8 := hCosCont (-2) 2 4; have hc9 := hCosCont (-2) 4 2
    rw [hAdd2D _ _ (continuous_const.add ((hc1.add hc2).add (hc3.add hc4)))
            ((hc5.add hc6).add ((hc7.add hc8).add hc9)),
        hAdd2D _ _ continuous_const ((hc1.add hc2).add (hc3.add hc4)),
        hAdd2D _ _ (hc1.add hc2) (hc3.add hc4),
        hAdd2D _ _ hc1 hc2, hAdd2D _ _ hc3 hc4,
        hAdd2D _ _ (hc5.add hc6) ((hc7.add hc8).add hc9),
        hAdd2D _ _ hc5 hc6, hAdd2D _ _ (hc7.add hc8) hc9, hAdd2D _ _ hc7 hc8]
    rw [hModeZero (-4) 1 (-1) (Or.inl (by decide)),
        hModeZero (-4) 1 2 (Or.inl (by decide)),
        hModeZero (-4) 2 1 (Or.inl (by decide)),
        hModeZero 4 0 (-3) (Or.inr (by decide)),
        hModeZero 4 3 0 (Or.inl (by decide)),
        hModeZero 4 3 3 (Or.inl (by decide)),
        hModeZero (-2) 2 (-2) (Or.inl (by decide)),
        hModeZero (-2) 2 4 (Or.inl (by decide)),
        hModeZero (-2) 4 2 (Or.inl (by decide))]
    have hC6 : (∫ _ in (0 : ℝ)..(2 * Real.pi), ∫ _ in (0 : ℝ)..(2 * Real.pi), (6 : ℝ)) =
        6 * (2 * Real.pi) ^ 2 := by
      rw [intervalIntegral.integral_const, intervalIntegral.integral_const]
      simp only [sub_zero, smul_eq_mul]
      ring
    rw [hC6]
    ring
  have hDenNe : 6 * (2 * Real.pi) ^ 2 ≠ 0 := by
    have hPi := Real.pi_pos
    exact ne_of_gt (by positivity)
  have hNorm1 : (1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), J θ₁ θ₂) = 1 := by
    rw [hIntJ, one_div_mul_cancel hDenNe]
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  exact ⟨hNonneg, hFourier, hIntJ, hNorm1, h265.2.2.2.2⟩

/-- **Theorem 2 (Tier A-Core)**: On the `SU(3)` maximal torus $\mathbb{T}^2$, the real character
`χ(θ₁, θ₂) = (1/3) * (cos θ₁ + cos θ₂ + cos(θ₁ + θ₂))` satisfies `-(1/2) ≤ χ(θ₁, θ₂) ≤ 1`,
exact Weyl-weighted mean `0`, and exact Weyl-weighted variance `1/18` — matching `Milestone F5A`'s
native `SUNGroup 3` Haar variance identically! -/
theorem su3_weyl_alcove_weighted_character_mean_zero_and_variance_one_eighteenth_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    let J : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
    let χ : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      (1 / 3 : ℝ) * (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂))
    (∀ θ₁ θ₂ : ℝ, -(1 / 2 : ℝ) ≤ χ θ₁ θ₂ ∧ χ θ₁ θ₂ ≤ 1) ∧
    (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), χ θ₁ θ₂ * J θ₁ θ₂) = 0 ∧
    (1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (χ θ₁ θ₂) ^ 2 * J θ₁ θ₂) =
      (1 / 18 : ℝ) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  intro J χ
  have hT1 := su3_weyl_vandermonde_exact_fourier_and_t2_normalization_one_4d L β hβ
  have hFourier := hT1.2.1
  -- Step 1: -(1/2) ≤ χ(θ₁, θ₂) ≤ 1 via completing the square
  have hRange : ∀ θ₁ θ₂ : ℝ, -(1 / 2 : ℝ) ≤ χ θ₁ θ₂ ∧ χ θ₁ θ₂ ≤ 1 := by
    intro θ₁ θ₂
    dsimp only [χ]
    have h1 := Real.cos_le_one θ₁; have h2 := Real.cos_le_one θ₂; have h3 := Real.cos_le_one (θ₁ + θ₂)
    have hLo : (0 : ℝ) ≤ 3 + 2 * (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)) := by
      rw [Real.cos_add]
      have hId : 3 + 2 * (Real.cos θ₁ + Real.cos θ₂ + (Real.cos θ₁ * Real.cos θ₂ - Real.sin θ₁ * Real.sin θ₂)) =
          (Real.cos θ₁ + Real.cos θ₂ + 1) ^ 2 + (Real.sin θ₁ - Real.sin θ₂) ^ 2 -
          (Real.sin θ₁ ^ 2 + Real.cos θ₁ ^ 2 - 1) - (Real.sin θ₂ ^ 2 + Real.cos θ₂ ^ 2 - 1) := by ring
      rw [hId, Real.sin_sq_add_cos_sq θ₁, Real.sin_sq_add_cos_sq θ₂, sub_self, sub_zero, sub_zero]
      exact add_nonneg (sq_nonneg _) (sq_nonneg _)
    exact ⟨by linarith, by linarith⟩
  -- Step 2: 2D periodic shift invariance (θ₁, θ₂) ↦ (θ₁ + s, θ₂ + s) on [0, 2π]²
  have hShift2D : ∀ (F : ℝ → ℝ → ℝ) (s : ℝ),
      Continuous (fun q : ℝ × ℝ => F q.1 q.2) →
      (∀ θ₁ θ₂, F (θ₁ + 2 * Real.pi) θ₂ = F θ₁ θ₂) →
      (∀ θ₁ θ₂, F θ₁ (θ₂ + 2 * Real.pi) = F θ₁ θ₂) →
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F (θ₁ + s) (θ₂ + s)) =
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F θ₁ θ₂) := by
    intro F s hF hPer1 hPer2
    have hIn : ∀ θ₁ : ℝ,
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F (θ₁ + s) (θ₂ + s)) =
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F (θ₁ + s) θ₂) := by
      intro θ₁
      have hPerInner : Function.Periodic (fun t => F (θ₁ + s) t) (2 * Real.pi) :=
        fun t => hPer2 (θ₁ + s) t
      have hEq1 := intervalIntegral.integral_comp_add_right (f := fun t => F (θ₁ + s) t) (a := (0 : ℝ))
        (b := 2 * Real.pi) s
      rw [zero_add, add_comm (2 * Real.pi) s] at hEq1
      rw [hEq1]
      have hP := hPerInner.intervalIntegral_add_eq s 0
      rw [zero_add] at hP
      exact hP
    rw [intervalIntegral.integral_congr (fun θ₁ _ => hIn θ₁)]
    let G : ℝ → ℝ := fun θ₁ => ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), F θ₁ θ₂
    have hPerG : Function.Periodic G (2 * Real.pi) := by
      intro θ₁
      dsimp only [G]
      exact intervalIntegral.integral_congr (fun θ₂ _ => hPer1 θ₁ θ₂)
    have hEq2 := intervalIntegral.integral_comp_add_right (f := G) (a := (0 : ℝ)) (b := 2 * Real.pi) s
    rw [zero_add, add_comm (2 * Real.pi) s] at hEq2
    change (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), G (θ₁ + s)) = ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), G θ₁
    rw [hEq2]
    have hP := hPerG.intervalIntegral_add_eq s 0
    rw [zero_add] at hP
    exact hP
  -- Exact cos 3-phase cancellation: cos x + cos(x + 2π/3) + cos(x + 4π/3) = 0
  have hCos3Cancel : ∀ x : ℝ,
      Real.cos x + Real.cos (x + 2 * Real.pi / 3) + Real.cos (x + 4 * Real.pi / 3) = 0 := by
    intro x
    have h43 : x + 4 * Real.pi / 3 = (x - 2 * Real.pi / 3) + 2 * Real.pi := by ring
    rw [h43, Real.cos_add_two_pi, Real.cos_add, Real.cos_sub]
    have hc23 : Real.cos (2 * Real.pi / 3) = -(1 / 2 : ℝ) := by
      have hEq : 2 * Real.pi / 3 = Real.pi - Real.pi / 3 := by ring
      rw [hEq, Real.cos_pi_sub, Real.cos_pi_div_three]
    rw [hc23]
    ring
  -- J is invariant under (θ₁, θ₂) ↦ (θ₁ + 2π/3, θ₂ + 2π/3) and 2π-periodic
  have hJ_shift : ∀ θ₁ θ₂ : ℝ, J (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) = J θ₁ θ₂ := by
    intro θ₁ θ₂
    dsimp only [J]
    have e1 : (θ₁ + 2 * Real.pi / 3) - (θ₂ + 2 * Real.pi / 3) = θ₁ - θ₂ := by ring
    have e2 : (θ₁ + 2 * Real.pi / 3) + 2 * (θ₂ + 2 * Real.pi / 3) = (θ₁ + 2 * θ₂) + 2 * Real.pi := by ring
    have e3 : 2 * (θ₁ + 2 * Real.pi / 3) + (θ₂ + 2 * Real.pi / 3) = (2 * θ₁ + θ₂) + 2 * Real.pi := by ring
    rw [e1, e2, e3, Real.cos_add_two_pi, Real.cos_add_two_pi]
  have hJ_per1 : ∀ θ₁ θ₂ : ℝ, J (θ₁ + 2 * Real.pi) θ₂ = J θ₁ θ₂ := by
    intro θ₁ θ₂
    dsimp only [J]
    have e1 : (θ₁ + 2 * Real.pi) - θ₂ = (θ₁ - θ₂) + 2 * Real.pi := by ring
    have e2 : (θ₁ + 2 * Real.pi) + 2 * θ₂ = (θ₁ + 2 * θ₂) + 2 * Real.pi := by ring
    have e3 : 2 * (θ₁ + 2 * Real.pi) + θ₂ = (2 * θ₁ + θ₂) + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
    rw [e1, e2, e3, Real.cos_add_two_pi, Real.cos_add_two_pi, Real.cos_add_int_mul_two_pi]
  have hJ_per2 : ∀ θ₁ θ₂ : ℝ, J θ₁ (θ₂ + 2 * Real.pi) = J θ₁ θ₂ := by
    intro θ₁ θ₂
    dsimp only [J]
    have e1 : θ₁ - (θ₂ + 2 * Real.pi) = (θ₁ - θ₂) + ((-1 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
    have e2 : θ₁ + 2 * (θ₂ + 2 * Real.pi) = (θ₁ + 2 * θ₂) + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
    have e3 : 2 * θ₁ + (θ₂ + 2 * Real.pi) = (2 * θ₁ + θ₂) + 2 * Real.pi := by ring
    rw [e1, e2, e3, Real.cos_add_int_mul_two_pi, Real.cos_add_int_mul_two_pi, Real.cos_add_two_pi]
  have hJ_cont : Continuous (fun q : ℝ × ℝ => J q.1 q.2) := by
    dsimp only [J]
    exact (((continuous_const.mul (continuous_const.sub (Real.continuous_cos.comp
      (continuous_fst.sub continuous_snd)))).mul (continuous_const.sub (Real.continuous_cos.comp
      (continuous_fst.add (continuous_const.mul continuous_snd))))).mul
      (continuous_const.sub (Real.continuous_cos.comp
        ((continuous_const.mul continuous_fst).add continuous_snd))))
  have hχ_cont : Continuous (fun q : ℝ × ℝ => χ q.1 q.2) := by
    dsimp only [χ]
    exact continuous_const.mul (((Real.continuous_cos.comp continuous_fst).add
      (Real.continuous_cos.comp continuous_snd)).add
      (Real.continuous_cos.comp (continuous_fst.add continuous_snd)))
  -- Helper: 2D additivity of continuous functions on [0, 2π]²
  have hAdd2D : ∀ (f g : ℝ → ℝ → ℝ),
      Continuous (fun q : ℝ × ℝ => f q.1 q.2) → Continuous (fun q : ℝ × ℝ => g q.1 q.2) →
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (f θ₁ θ₂ + g θ₁ θ₂)) =
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂) +
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), g θ₁ θ₂) := by
    intro f g hf hg
    have hIn : ∀ θ₁ : ℝ,
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (f θ₁ θ₂ + g θ₁ θ₂)) =
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂) + (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), g θ₁ θ₂) :=
      fun θ₁ => intervalIntegral.integral_add
        ((hf.comp (continuous_const.prodMk continuous_id)).intervalIntegrable _ _)
        ((hg.comp (continuous_const.prodMk continuous_id)).intervalIntegrable _ _)
    rw [intervalIntegral.integral_congr (fun θ₁ _ => hIn θ₁)]
    exact intervalIntegral.integral_add
      ((intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' hf 0 (2 * Real.pi)).intervalIntegrable _ _)
      ((intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' hg 0 (2 * Real.pi)).intervalIntegrable _ _)
  -- General 3-phase cancellation lemma for any (p, q) with p + q ≡ 1 or 2 (mod 3)
  have hCenterKill : ∀ (G : ℝ → ℝ → ℝ),
      Continuous (fun q : ℝ × ℝ => G q.1 q.2) →
      (∀ θ₁ θ₂, G (θ₁ + 2 * Real.pi) θ₂ = G θ₁ θ₂) →
      (∀ θ₁ θ₂, G θ₁ (θ₂ + 2 * Real.pi) = G θ₁ θ₂) →
      (∀ θ₁ θ₂, G θ₁ θ₂ + G (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) +
        G (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3) = 0) →
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), G θ₁ θ₂ * J θ₁ θ₂) = 0 := by
    intro G hG hGp1 hGp2 hG3
    let F : ℝ → ℝ → ℝ := fun θ₁ θ₂ => G θ₁ θ₂ * J θ₁ θ₂
    have hFc : Continuous (fun q : ℝ × ℝ => F q.1 q.2) := hG.mul hJ_cont
    have hFp1 : ∀ θ₁ θ₂, F (θ₁ + 2 * Real.pi) θ₂ = F θ₁ θ₂ := fun θ₁ θ₂ => by
      dsimp only [F]; rw [hGp1, hJ_per1]
    have hFp2 : ∀ θ₁ θ₂, F θ₁ (θ₂ + 2 * Real.pi) = F θ₁ θ₂ := fun θ₁ θ₂ => by
      dsimp only [F]; rw [hGp2, hJ_per2]
    have hS1 := hShift2D F (2 * Real.pi / 3) hFc hFp1 hFp2
    have hS2 := hShift2D F (4 * Real.pi / 3) hFc hFp1 hFp2
    have hJ2 : ∀ θ₁ θ₂, J (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3) = J θ₁ θ₂ := by
      intro θ₁ θ₂
      have h1 : θ₁ + 4 * Real.pi / 3 = (θ₁ + 2 * Real.pi / 3) + 2 * Real.pi / 3 := by ring
      have h2 : θ₂ + 4 * Real.pi / 3 = (θ₂ + 2 * Real.pi / 3) + 2 * Real.pi / 3 := by ring
      rw [h1, h2, hJ_shift, hJ_shift]
    have hSumZero : ∀ θ₁ θ₂, F θ₁ θ₂ + F (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) +
        F (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3) = 0 := by
      intro θ₁ θ₂
      dsimp only [F]
      rw [hJ_shift, hJ2]
      calc G θ₁ θ₂ * J θ₁ θ₂ + G (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) * J θ₁ θ₂ +
            G (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3) * J θ₁ θ₂
        _ = (G θ₁ θ₂ + G (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3) +
              G (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3)) * J θ₁ θ₂ := by ring
        _ = 0 * J θ₁ θ₂ := by rw [hG3]
        _ = 0 := zero_mul _
    have hFc1 : Continuous (fun q : ℝ × ℝ => F (q.1 + 2 * Real.pi / 3) (q.2 + 2 * Real.pi / 3)) :=
      hFc.comp ((continuous_fst.add continuous_const).prodMk (continuous_snd.add continuous_const))
    have hFc2 : Continuous (fun q : ℝ × ℝ => F (q.1 + 4 * Real.pi / 3) (q.2 + 4 * Real.pi / 3)) :=
      hFc.comp ((continuous_fst.add continuous_const).prodMk (continuous_snd.add continuous_const))
    have hIntSum : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        ((F θ₁ θ₂ + F (θ₁ + 2 * Real.pi / 3) (θ₂ + 2 * Real.pi / 3)) +
          F (θ₁ + 4 * Real.pi / 3) (θ₂ + 4 * Real.pi / 3))) = 0 := by
      rw [intervalIntegral.integral_congr (fun θ₁ _ =>
            intervalIntegral.integral_congr (fun θ₂ _ => hSumZero θ₁ θ₂))]
      simp only [intervalIntegral.integral_zero]
    rw [hAdd2D _ _ (hFc.add hFc1) hFc2, hAdd2D _ _ hFc hFc1, hS1, hS2] at hIntSum
    linarith
  -- Step 3: Exact Weyl-weighted mean = 0
  have hMeanZero : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), χ θ₁ θ₂ * J θ₁ θ₂) = 0 := by
    refine hCenterKill χ hχ_cont ?_ ?_ ?_
    · intro θ₁ θ₂; dsimp only [χ]
      have e : (θ₁ + 2 * Real.pi) + θ₂ = (θ₁ + θ₂) + 2 * Real.pi := by ring
      rw [e, Real.cos_add_two_pi, Real.cos_add_two_pi]
    · intro θ₁ θ₂; dsimp only [χ]
      have e : θ₁ + (θ₂ + 2 * Real.pi) = (θ₁ + θ₂) + 2 * Real.pi := by ring
      rw [e, Real.cos_add_two_pi, Real.cos_add_two_pi]
    · intro θ₁ θ₂; dsimp only [χ]
      have h1 := hCos3Cancel θ₁
      have h2 := hCos3Cancel θ₂
      have h3 := hCos3Cancel (θ₁ + θ₂)
      have e1 : (θ₁ + 2 * Real.pi / 3) + (θ₂ + 2 * Real.pi / 3) = (θ₁ + θ₂) + 4 * Real.pi / 3 := by ring
      have e2 : (θ₁ + 4 * Real.pi / 3) + (θ₂ + 4 * Real.pi / 3) = ((θ₁ + θ₂) + 2 * Real.pi / 3) + 2 * Real.pi := by ring
      rw [e1, e2, Real.cos_add_two_pi]
      linarith
  -- Step 4: Exact Weyl-weighted variance = 1/18
  have hVar118 : (1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (χ θ₁ θ₂) ^ 2 * J θ₁ θ₂) =
      (1 / 18 : ℝ) := by
    let P : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      (3 / 2 : ℝ) + Real.cos (θ₁ - θ₂) + Real.cos (θ₁ + 2 * θ₂) + Real.cos (2 * θ₁ + θ₂)
    let R : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      (1 / 2 : ℝ) * Real.cos (2 * θ₁) + (1 / 2 : ℝ) * Real.cos (2 * θ₂) +
      (1 / 2 : ℝ) * Real.cos (2 * θ₁ + 2 * θ₂) + Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)
    have hChiSqSplit : ∀ θ₁ θ₂ : ℝ, (χ θ₁ θ₂) ^ 2 = (1 / 9 : ℝ) * (P θ₁ θ₂ + R θ₁ θ₂) := by
      intro θ₁ θ₂
      dsimp only [χ, P, R]
      have h1 : Real.cos (2 * θ₁) = 2 * Real.cos θ₁ ^ 2 - 1 := Real.cos_two_mul θ₁
      have h2 : Real.cos (2 * θ₂) = 2 * Real.cos θ₂ ^ 2 - 1 := Real.cos_two_mul θ₂
      have h3 : Real.cos (2 * θ₁ + 2 * θ₂) = 2 * Real.cos (θ₁ + θ₂) ^ 2 - 1 := by
        rw [show 2 * θ₁ + 2 * θ₂ = 2 * (θ₁ + θ₂) by ring]; exact Real.cos_two_mul (θ₁ + θ₂)
      have h4 : Real.cos (θ₁ - θ₂) + Real.cos (θ₁ + θ₂) = 2 * Real.cos θ₁ * Real.cos θ₂ := by
        rw [Real.cos_sub, Real.cos_add]; ring
      have h5 : Real.cos (2 * θ₁ + θ₂) + Real.cos θ₂ = 2 * Real.cos θ₁ * Real.cos (θ₁ + θ₂) := by
        have e1 : 2 * θ₁ + θ₂ = θ₁ + (θ₁ + θ₂) := by ring
        have e2 : θ₂ = (θ₁ + θ₂) - θ₁ := by ring
        rw [e1, e2, Real.cos_add, Real.cos_sub]; ring
      have h6 : Real.cos (θ₁ + 2 * θ₂) + Real.cos θ₁ = 2 * Real.cos θ₂ * Real.cos (θ₁ + θ₂) := by
        have e1 : θ₁ + 2 * θ₂ = θ₂ + (θ₁ + θ₂) := by ring
        have e2 : θ₁ = (θ₁ + θ₂) - θ₂ := by ring
        rw [e1, e2, Real.cos_add, Real.cos_sub]; ring
      linear_combination -(1 / 18 : ℝ) * h1 - (1 / 18 : ℝ) * h2 - (1 / 18 : ℝ) * h3 -
        (1 / 9 : ℝ) * h4 - (1 / 9 : ℝ) * h5 - (1 / 9 : ℝ) * h6
    have hP_cont : Continuous (fun q : ℝ × ℝ => P q.1 q.2) := by
      dsimp only [P]
      exact (((continuous_const.add (Real.continuous_cos.comp (continuous_fst.sub continuous_snd))).add
        (Real.continuous_cos.comp (continuous_fst.add (continuous_const.mul continuous_snd)))).add
        (Real.continuous_cos.comp ((continuous_const.mul continuous_fst).add continuous_snd)))
    have hR_cont : Continuous (fun q : ℝ × ℝ => R q.1 q.2) := by
      dsimp only [R]
      exact (((((continuous_const.mul (Real.continuous_cos.comp (continuous_const.mul continuous_fst))).add
        (continuous_const.mul (Real.continuous_cos.comp (continuous_const.mul continuous_snd)))).add
        (continuous_const.mul (Real.continuous_cos.comp
          ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd))))).add
        (Real.continuous_cos.comp continuous_fst)).add
        (Real.continuous_cos.comp continuous_snd)).add
        (Real.continuous_cos.comp (continuous_fst.add continuous_snd))
    -- Center shift kills ∫∫ R * J = 0!
    have hIntRJ : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), R θ₁ θ₂ * J θ₁ θ₂) = 0 := by
      refine hCenterKill R hR_cont ?_ ?_ ?_
      · intro θ₁ θ₂; dsimp only [R]
        have e2 : 2 * (θ₁ + 2 * Real.pi) + 2 * θ₂ = (2 * θ₁ + 2 * θ₂) + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e1 : 2 * (θ₁ + 2 * Real.pi) = 2 * θ₁ + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e3 : (θ₁ + 2 * Real.pi) + θ₂ = (θ₁ + θ₂) + 2 * Real.pi := by ring
        rw [e2, e1, e3, Real.cos_add_int_mul_two_pi, Real.cos_add_int_mul_two_pi,
            Real.cos_add_two_pi, Real.cos_add_two_pi]
      · intro θ₁ θ₂; dsimp only [R]
        have e2 : 2 * θ₁ + 2 * (θ₂ + 2 * Real.pi) = (2 * θ₁ + 2 * θ₂) + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e1 : 2 * (θ₂ + 2 * Real.pi) = 2 * θ₂ + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e3 : θ₁ + (θ₂ + 2 * Real.pi) = (θ₁ + θ₂) + 2 * Real.pi := by ring
        rw [e2, e1, e3, Real.cos_add_int_mul_two_pi, Real.cos_add_int_mul_two_pi,
            Real.cos_add_two_pi, Real.cos_add_two_pi]
      · intro θ₁ θ₂; dsimp only [R]
        have c1 := hCos3Cancel θ₁; have c2 := hCos3Cancel θ₂; have c3 := hCos3Cancel (θ₁ + θ₂)
        have c4 := hCos3Cancel (2 * θ₁); have c5 := hCos3Cancel (2 * θ₂); have c6 := hCos3Cancel (2 * θ₁ + 2 * θ₂)
        have e5 : 2 * (θ₁ + 2 * Real.pi / 3) + 2 * (θ₂ + 2 * Real.pi / 3) =
            ((2 * θ₁ + 2 * θ₂) + 2 * Real.pi / 3) + 2 * Real.pi := by ring
        have e6 : 2 * (θ₁ + 4 * Real.pi / 3) + 2 * (θ₂ + 4 * Real.pi / 3) =
            ((2 * θ₁ + 2 * θ₂) + 4 * Real.pi / 3) + ((2 : ℤ) : ℝ) * (2 * Real.pi) := by push_cast; ring
        have e7 : (θ₁ + 2 * Real.pi / 3) + (θ₂ + 2 * Real.pi / 3) = (θ₁ + θ₂) + 4 * Real.pi / 3 := by ring
        have e8 : (θ₁ + 4 * Real.pi / 3) + (θ₂ + 4 * Real.pi / 3) = ((θ₁ + θ₂) + 2 * Real.pi / 3) + 2 * Real.pi := by ring
        have e1 : 2 * (θ₁ + 2 * Real.pi / 3) = 2 * θ₁ + 4 * Real.pi / 3 := by ring
        have e2 : 2 * (θ₁ + 4 * Real.pi / 3) = (2 * θ₁ + 2 * Real.pi / 3) + 2 * Real.pi := by ring
        have e3 : 2 * (θ₂ + 2 * Real.pi / 3) = 2 * θ₂ + 4 * Real.pi / 3 := by ring
        have e4 : 2 * (θ₂ + 4 * Real.pi / 3) = (2 * θ₂ + 2 * Real.pi / 3) + 2 * Real.pi := by ring
        rw [e5, e6, e7, e8, e1, e2, e3, e4,
            Real.cos_add_two_pi, Real.cos_add_two_pi, Real.cos_add_two_pi,
            Real.cos_add_int_mul_two_pi, Real.cos_add_two_pi]
        linarith
    -- Universal 2D cosine orthogonality ∫∫ cos(m θ₁ + n θ₂) = 0 for (m, n) ≠ (0, 0)
    have hCosIntZero : ∀ (m n : ℤ), (m ≠ 0 ∨ n ≠ 0) →
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi),
          ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) = 0 := by
      intro m n hmn
      by_cases hn : n ≠ 0
      · have hnR : (n : ℝ) ≠ 0 := Int.cast_ne_zero.mpr hn
        have hInner : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) = 0 := by
          intro θ₁
          have hDeriv : ∀ θ₂ ∈ Set.uIcc (0 : ℝ) (2 * Real.pi),
              HasDerivAt (fun t => Real.sin ((m : ℝ) * θ₁ + (n : ℝ) * t) / (n : ℝ))
                (Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) θ₂ := by
            intro θ₂ _
            have hLin : HasDerivAt (fun t => (m : ℝ) * θ₁ + (n : ℝ) * t) (n : ℝ) θ₂ := by
              simpa [mul_one] using ((hasDerivAt_id θ₂).const_mul (n : ℝ)).const_add ((m : ℝ) * θ₁)
            simpa [mul_div_cancel_right₀ _ hnR] using hLin.sin.div_const (n : ℝ)
          have hInt : IntervalIntegrable (fun t => Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * t))
              volume 0 (2 * Real.pi) :=
            (Real.continuous_cos.comp (continuous_const.add (continuous_const.mul continuous_id))).intervalIntegrable _ _
          rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hDeriv hInt,
              Real.sin_add_int_mul_two_pi, mul_zero, add_zero, sub_self]
        rw [intervalIntegral.integral_congr (fun θ₁ _ => hInner θ₁), intervalIntegral.integral_zero]
      · push Not at hn
        have hm : m ≠ 0 := hmn.resolve_right (not_not.mpr hn)
        have hmR : (m : ℝ) ≠ 0 := Int.cast_ne_zero.mpr hm
        subst hn
        have hInner : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((m : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂)) =
              (2 * Real.pi) * Real.cos ((m : ℝ) * θ₁) := by
          intro θ₁
          have hFn : (fun θ₂ : ℝ => Real.cos ((m : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂)) =
              (fun _ => Real.cos ((m : ℝ) * θ₁)) := by
            funext θ₂; rw [Int.cast_zero, zero_mul, add_zero]
          rw [hFn, intervalIntegral.integral_const, sub_zero, smul_eq_mul]
        rw [intervalIntegral.integral_congr (fun θ₁ _ => hInner θ₁), intervalIntegral.integral_const_mul]
        have hDeriv : ∀ θ₁ ∈ Set.uIcc (0 : ℝ) (2 * Real.pi),
            HasDerivAt (fun t => Real.sin ((m : ℝ) * t) / (m : ℝ)) (Real.cos ((m : ℝ) * θ₁)) θ₁ := by
          intro θ₁ _
          have hLin : HasDerivAt (fun t => (m : ℝ) * t) (m : ℝ) θ₁ := by
            simpa [mul_one] using (hasDerivAt_id θ₁).const_mul (m : ℝ)
          simpa [mul_div_cancel_right₀ _ hmR] using hLin.sin.div_const (m : ℝ)
        have hInt : IntervalIntegrable (fun t => Real.cos ((m : ℝ) * t)) volume 0 (2 * Real.pi) :=
          (Real.continuous_cos.comp (continuous_const.mul continuous_id)).intervalIntegrable _ _
        rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hDeriv hInt]
        have hPer : Real.sin ((m : ℝ) * (2 * Real.pi)) = 0 := by
          have h := Real.sin_add_int_mul_two_pi 0 m
          rw [zero_add, Real.sin_zero] at h; exact h
        rw [hPer, mul_zero, Real.sin_zero, zero_div, sub_self, mul_zero]
    -- Product-of-cosines orthogonality: ∫∫ cos(p θ₁ + q θ₂) * cos(m θ₁ + n θ₂)
    have hCosProd : ∀ (p q m n : ℤ),
        (p ≠ m ∨ q ≠ n) → (p ≠ -m ∨ q ≠ -n) →
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) = 0 := by
      intro p q m n hNe1 hNe2
      have hPt : ∀ θ₁ θ₂ : ℝ,
          Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂) =
          (1 / 2 : ℝ) * Real.cos (((p - m : ℤ) : ℝ) * θ₁ + ((q - n : ℤ) : ℝ) * θ₂) +
          (1 / 2 : ℝ) * Real.cos (((p + m : ℤ) : ℝ) * θ₁ + ((q + n : ℤ) : ℝ) * θ₂) := by
        intro θ₁ θ₂
        have e1 : ((p - m : ℤ) : ℝ) * θ₁ + ((q - n : ℤ) : ℝ) * θ₂ =
            ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) - ((m : ℝ) * θ₁ + (n : ℝ) * θ₂) := by push_cast; ring
        have e2 : ((p + m : ℤ) : ℝ) * θ₁ + ((q + n : ℤ) : ℝ) * θ₂ =
            ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) + ((m : ℝ) * θ₁ + (n : ℝ) * θ₂) := by push_cast; ring
        rw [e1, e2, Real.cos_sub,
            Real.cos_add ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)]; ring
      have hC1 : Continuous (fun pt : ℝ × ℝ =>
          (1 / 2 : ℝ) * Real.cos (((p - m : ℤ) : ℝ) * pt.1 + ((q - n : ℤ) : ℝ) * pt.2)) :=
        continuous_const.mul (Real.continuous_cos.comp
          ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd)))
      have hC2 : Continuous (fun pt : ℝ × ℝ =>
          (1 / 2 : ℝ) * Real.cos (((p + m : ℤ) : ℝ) * pt.1 + ((q + n : ℤ) : ℝ) * pt.2)) :=
        continuous_const.mul (Real.continuous_cos.comp
          ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd)))
      rw [intervalIntegral.integral_congr (fun θ₁ _ =>
            intervalIntegral.integral_congr (fun θ₂ _ => hPt θ₁ θ₂)),
          hAdd2D _ _ hC1 hC2]
      have hZ1 : (p - m ≠ 0 ∨ q - n ≠ 0) := by
        rcases hNe1 with h | h
        · exact Or.inl (sub_ne_zero.mpr h)
        · exact Or.inr (sub_ne_zero.mpr h)
      have hZ2 : (p + m ≠ 0 ∨ q + n ≠ 0) := by
        rcases hNe2 with h | h
        · exact Or.inl (fun h0 => h (eq_neg_of_add_eq_zero_left h0))
        · exact Or.inr (fun h0 => h (eq_neg_of_add_eq_zero_left h0))
      have hI1 : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          (1 / 2 : ℝ) * Real.cos (((p - m : ℤ) : ℝ) * θ₁ + ((q - n : ℤ) : ℝ) * θ₂)) = 0 := by
        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul _ _),
            intervalIntegral.integral_const_mul, hCosIntZero (p - m) (q - n) hZ1, mul_zero]
      have hI2 : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          (1 / 2 : ℝ) * Real.cos (((p + m : ℤ) : ℝ) * θ₁ + ((q + n : ℤ) : ℝ) * θ₂)) = 0 := by
        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul _ _),
            intervalIntegral.integral_const_mul, hCosIntZero (p + m) (q + n) hZ2, mul_zero]
      rw [hI1, hI2, add_zero]
    have hCosSq : ∀ (p q : ℤ), (p ≠ 0 ∨ q ≠ 0) →
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂)) =
        (1 / 2 : ℝ) * (2 * Real.pi) ^ 2 := by
      intro p q hpq
      have hPt : ∀ θ₁ θ₂ : ℝ,
          Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) =
          (1 / 2 : ℝ) + (1 / 2 : ℝ) * Real.cos (((2 * p : ℤ) : ℝ) * θ₁ + ((2 * q : ℤ) : ℝ) * θ₂) := by
        intro θ₁ θ₂
        have e : ((2 * p : ℤ) : ℝ) * θ₁ + ((2 * q : ℤ) : ℝ) * θ₂ =
            2 * ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) := by push_cast; ring
        rw [e, Real.cos_two_mul]; ring
      have hC2 : Continuous (fun pt : ℝ × ℝ =>
          (1 / 2 : ℝ) * Real.cos (((2 * p : ℤ) : ℝ) * pt.1 + ((2 * q : ℤ) : ℝ) * pt.2)) :=
        continuous_const.mul (Real.continuous_cos.comp
          ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd)))
      rw [intervalIntegral.integral_congr (fun θ₁ _ =>
            intervalIntegral.integral_congr (fun θ₂ _ => hPt θ₁ θ₂)),
          hAdd2D _ _ continuous_const hC2]
      have hZ : (2 * p ≠ 0 ∨ 2 * q ≠ 0) := by
        rcases hpq with h | h
        · exact Or.inl (mul_ne_zero (by decide) h)
        · exact Or.inr (mul_ne_zero (by decide) h)
      have hI2 : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          (1 / 2 : ℝ) * Real.cos (((2 * p : ℤ) : ℝ) * θ₁ + ((2 * q : ℤ) : ℝ) * θ₂)) = 0 := by
        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul _ _),
            intervalIntegral.integral_const_mul, hCosIntZero (2 * p) (2 * q) hZ, mul_zero]
      have hI1 : (∫ _ in (0 : ℝ)..(2 * Real.pi), ∫ _ in (0 : ℝ)..(2 * Real.pi), (1 / 2 : ℝ)) =
          (1 / 2 : ℝ) * (2 * Real.pi) ^ 2 := by
        rw [intervalIntegral.integral_const, intervalIntegral.integral_const]
        simp only [sub_zero, smul_eq_mul]; ring
      rw [hI1, hI2, add_zero]
    -- Helper: ∫∫ cos(p θ₁ + q θ₂) * J(θ₁, θ₂) = -2 * (2π)^2 for each of the 3 root modes (1,-1), (1,2), (2,1)
    have hRootProj : ∀ (p q : ℤ),
        ((p = 1 ∧ q = -1) ∨ (p = 1 ∧ q = 2) ∨ (p = 2 ∧ q = 1)) →
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * J θ₁ θ₂) =
        (-2 : ℝ) * (2 * Real.pi) ^ 2 := by
      intro p q hpq
      have hModeProd : ∀ (c : ℝ) (m n : ℤ),
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * (c * Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂))) =
          c * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) := by
        intro c m n
        have hIn : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
              Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * (c * Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂))) =
            c * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
              Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * Real.cos ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)) := by
          intro θ₁
          rw [← intervalIntegral.integral_const_mul]
          exact intervalIntegral.integral_congr (fun θ₂ _ => by ring)
        rw [intervalIntegral.integral_congr (fun θ₁ _ => hIn θ₁), intervalIntegral.integral_const_mul]
      have hTermCont : ∀ (c : ℝ) (m n : ℤ),
          Continuous (fun pt : ℝ × ℝ =>
            Real.cos ((p : ℝ) * pt.1 + (q : ℝ) * pt.2) * (c * Real.cos ((m : ℝ) * pt.1 + (n : ℝ) * pt.2))) := by
        intro c m n
        exact (Real.continuous_cos.comp
            ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd))).mul
          (continuous_const.mul (Real.continuous_cos.comp
            ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd))))
      have hC0 : Continuous (fun pt : ℝ × ℝ =>
          Real.cos ((p : ℝ) * pt.1 + (q : ℝ) * pt.2) * (6 : ℝ)) :=
        (Real.continuous_cos.comp
          ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd))).mul continuous_const
      have hRewrite : ∀ θ₁ θ₂ : ℝ,
          Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * J θ₁ θ₂ =
          (Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * (6 : ℝ) +
           ((Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * ((-4 : ℝ) * Real.cos (((1 : ℤ) : ℝ) * θ₁ + ((-1 : ℤ) : ℝ) * θ₂)) +
             Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * ((-4 : ℝ) * Real.cos (((1 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂))) +
            (Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * ((-4 : ℝ) * Real.cos (((2 : ℤ) : ℝ) * θ₁ + ((1 : ℤ) : ℝ) * θ₂)) +
             Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * ((4 : ℝ) * Real.cos (((0 : ℤ) : ℝ) * θ₁ + ((-3 : ℤ) : ℝ) * θ₂))))) +
          ((Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * ((4 : ℝ) * Real.cos (((3 : ℤ) : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂)) +
            Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * ((4 : ℝ) * Real.cos (((3 : ℤ) : ℝ) * θ₁ + ((3 : ℤ) : ℝ) * θ₂))) +
           ((Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * ((-2 : ℝ) * Real.cos (((2 : ℤ) : ℝ) * θ₁ + ((-2 : ℤ) : ℝ) * θ₂)) +
             Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * ((-2 : ℝ) * Real.cos (((2 : ℤ) : ℝ) * θ₁ + ((4 : ℤ) : ℝ) * θ₂))) +
            Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * ((-2 : ℝ) * Real.cos (((4 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂)))) := by
        intro θ₁ θ₂
        have hF : J θ₁ θ₂ = 6 - 4 * Real.cos (θ₁ - θ₂) - 4 * Real.cos (θ₁ + 2 * θ₂) -
            4 * Real.cos (2 * θ₁ + θ₂) + 4 * Real.cos (-(3 * θ₂)) + 4 * Real.cos (3 * θ₁) +
            4 * Real.cos (3 * θ₁ + 3 * θ₂) - 2 * Real.cos (2 * θ₁ - 2 * θ₂) -
            2 * Real.cos (2 * θ₁ + 4 * θ₂) - 2 * Real.cos (4 * θ₁ + 2 * θ₂) := hFourier θ₁ θ₂
        rw [hF]
        have e1 : (((1 : ℤ) : ℝ) * θ₁ + ((-1 : ℤ) : ℝ) * θ₂) = θ₁ - θ₂ := by push_cast; ring
        have e2 : (((1 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂) = θ₁ + 2 * θ₂ := by push_cast; ring
        have e3 : (((2 : ℤ) : ℝ) * θ₁ + ((1 : ℤ) : ℝ) * θ₂) = 2 * θ₁ + θ₂ := by push_cast; ring
        have e4 : (((0 : ℤ) : ℝ) * θ₁ + ((-3 : ℤ) : ℝ) * θ₂) = -(3 * θ₂) := by push_cast; ring
        have e5 : (((3 : ℤ) : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂) = 3 * θ₁ := by push_cast; ring
        have e6 : (((3 : ℤ) : ℝ) * θ₁ + ((3 : ℤ) : ℝ) * θ₂) = 3 * θ₁ + 3 * θ₂ := by push_cast; ring
        have e7 : (((2 : ℤ) : ℝ) * θ₁ + ((-2 : ℤ) : ℝ) * θ₂) = 2 * θ₁ - 2 * θ₂ := by push_cast; ring
        have e8 : (((2 : ℤ) : ℝ) * θ₁ + ((4 : ℤ) : ℝ) * θ₂) = 2 * θ₁ + 4 * θ₂ := by push_cast; ring
        have e9 : (((4 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂) = 4 * θ₁ + 2 * θ₂ := by push_cast; ring
        rw [e1, e2, e3, e4, e5, e6, e7, e8, e9]
        ring
      rw [intervalIntegral.integral_congr (fun θ₁ _ =>
            intervalIntegral.integral_congr (fun θ₂ _ => hRewrite θ₁ θ₂))]
      have hc1 := hTermCont (-4) 1 (-1); have hc2 := hTermCont (-4) 1 2
      have hc3 := hTermCont (-4) 2 1; have hc4 := hTermCont 4 0 (-3)
      have hc5 := hTermCont 4 3 0; have hc6 := hTermCont 4 3 3
      have hc7 := hTermCont (-2) 2 (-2); have hc8 := hTermCont (-2) 2 4; have hc9 := hTermCont (-2) 4 2
      rw [hAdd2D _ _ (hC0.add ((hc1.add hc2).add (hc3.add hc4)))
              ((hc5.add hc6).add ((hc7.add hc8).add hc9)),
          hAdd2D _ _ hC0 ((hc1.add hc2).add (hc3.add hc4)),
          hAdd2D _ _ (hc1.add hc2) (hc3.add hc4),
          hAdd2D _ _ hc1 hc2, hAdd2D _ _ hc3 hc4,
          hAdd2D _ _ (hc5.add hc6) ((hc7.add hc8).add hc9),
          hAdd2D _ _ hc5 hc6, hAdd2D _ _ (hc7.add hc8) hc9, hAdd2D _ _ hc7 hc8]
      rw [hModeProd (-4) 1 (-1), hModeProd (-4) 1 2, hModeProd (-4) 2 1,
          hModeProd 4 0 (-3), hModeProd 4 3 0, hModeProd 4 3 3,
          hModeProd (-2) 2 (-2), hModeProd (-2) 2 4, hModeProd (-2) 4 2]
      have hZ0 : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * (6 : ℝ)) = 0 := by
        have hIn : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) * (6 : ℝ)) =
            6 * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos ((p : ℝ) * θ₁ + (q : ℝ) * θ₂)) := by
          intro θ₁; rw [← intervalIntegral.integral_const_mul]
          exact intervalIntegral.integral_congr (fun θ₂ _ => mul_comm _ _)
        rw [intervalIntegral.integral_congr (fun θ₁ _ => hIn θ₁), intervalIntegral.integral_const_mul]
        have hpq_ne : p ≠ 0 ∨ q ≠ 0 := by
          rcases hpq with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> exact Or.inl (by decide)
        rw [hCosIntZero p q hpq_ne, mul_zero]
      rw [hZ0]
      rcases hpq with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
      · rw [hCosSq 1 (-1) (Or.inl (by decide)),
            hCosProd 1 (-1) 1 2 (Or.inr (by decide)) (Or.inl (by decide)),
            hCosProd 1 (-1) 2 1 (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 1 (-1) 0 (-3) (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 1 (-1) 3 0 (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 1 (-1) 3 3 (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 1 (-1) 2 (-2) (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 1 (-1) 2 4 (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 1 (-1) 4 2 (Or.inl (by decide)) (Or.inl (by decide))]
        ring
      · rw [hCosProd 1 2 1 (-1) (Or.inr (by decide)) (Or.inl (by decide)),
            hCosSq 1 2 (Or.inl (by decide)),
            hCosProd 1 2 2 1 (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 1 2 0 (-3) (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 1 2 3 0 (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 1 2 3 3 (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 1 2 2 (-2) (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 1 2 2 4 (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 1 2 4 2 (Or.inl (by decide)) (Or.inl (by decide))]
        ring
      · rw [hCosProd 2 1 1 (-1) (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 2 1 1 2 (Or.inl (by decide)) (Or.inl (by decide)),
            hCosSq 2 1 (Or.inl (by decide)),
            hCosProd 2 1 0 (-3) (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 2 1 3 0 (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 2 1 3 3 (Or.inl (by decide)) (Or.inl (by decide)),
            hCosProd 2 1 2 (-2) (Or.inr (by decide)) (Or.inl (by decide)),
            hCosProd 2 1 2 4 (Or.inr (by decide)) (Or.inl (by decide)),
            hCosProd 2 1 4 2 (Or.inl (by decide)) (Or.inl (by decide))]
        ring
    -- Evaluate ∫∫ P * J = 3 * (2π)^2
    have hIntPJ : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), P θ₁ θ₂ * J θ₁ θ₂) =
        3 * (2 * Real.pi) ^ 2 := by
      have hPsplit : ∀ θ₁ θ₂ : ℝ, P θ₁ θ₂ * J θ₁ θ₂ =
          (((3 / 2 : ℝ) * J θ₁ θ₂ +
            Real.cos (((1 : ℤ) : ℝ) * θ₁ + ((-1 : ℤ) : ℝ) * θ₂) * J θ₁ θ₂) +
           (Real.cos (((1 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂) * J θ₁ θ₂ +
            Real.cos (((2 : ℤ) : ℝ) * θ₁ + ((1 : ℤ) : ℝ) * θ₂) * J θ₁ θ₂)) := by
        intro θ₁ θ₂; dsimp only [P]
        have e1 : (((1 : ℤ) : ℝ) * θ₁ + ((-1 : ℤ) : ℝ) * θ₂) = θ₁ - θ₂ := by push_cast; ring
        have e2 : (((1 : ℤ) : ℝ) * θ₁ + ((2 : ℤ) : ℝ) * θ₂) = θ₁ + 2 * θ₂ := by push_cast; ring
        have e3 : (((2 : ℤ) : ℝ) * θ₁ + ((1 : ℤ) : ℝ) * θ₂) = 2 * θ₁ + θ₂ := by push_cast; ring
        rw [e1, e2, e3]; ring
      have hc0 : Continuous (fun q : ℝ × ℝ => (3 / 2 : ℝ) * J q.1 q.2) :=
        continuous_const.mul hJ_cont
      have hc1 : Continuous (fun q : ℝ × ℝ =>
          Real.cos (((1 : ℤ) : ℝ) * q.1 + ((-1 : ℤ) : ℝ) * q.2) * J q.1 q.2) :=
        (Real.continuous_cos.comp
          ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd))).mul hJ_cont
      have hc2 : Continuous (fun q : ℝ × ℝ =>
          Real.cos (((1 : ℤ) : ℝ) * q.1 + ((2 : ℤ) : ℝ) * q.2) * J q.1 q.2) :=
        (Real.continuous_cos.comp
          ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd))).mul hJ_cont
      have hc3 : Continuous (fun q : ℝ × ℝ =>
          Real.cos (((2 : ℤ) : ℝ) * q.1 + ((1 : ℤ) : ℝ) * q.2) * J q.1 q.2) :=
        (Real.continuous_cos.comp
          ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd))).mul hJ_cont
      rw [intervalIntegral.integral_congr (fun θ₁ _ =>
            intervalIntegral.integral_congr (fun θ₂ _ => hPsplit θ₁ θ₂)),
          hAdd2D _ _ (hc0.add hc1) (hc2.add hc3),
          hAdd2D _ _ hc0 hc1, hAdd2D _ _ hc2 hc3]
      have hTerm0 : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (3 / 2 : ℝ) * J θ₁ θ₂) =
          9 * (2 * Real.pi) ^ 2 := by
        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul _ _),
            intervalIntegral.integral_const_mul, hT1.2.2.1]
        ring
      rw [hTerm0,
          hRootProj 1 (-1) (Or.inl ⟨rfl, rfl⟩),
          hRootProj 1 2 (Or.inr (Or.inl ⟨rfl, rfl⟩)),
          hRootProj 2 1 (Or.inr (Or.inr ⟨rfl, rfl⟩))]
      ring
    -- Assemble ∫∫ χ² * J = (1/9) * (3 * (2π)^2 + 0) = (1/3) * (2π)^2, divide by 6 * (2π)^2 = 1/18
    have hIntChi2 : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (χ θ₁ θ₂) ^ 2 * J θ₁ θ₂) =
        (1 / 3 : ℝ) * (2 * Real.pi) ^ 2 := by
      have hFn : ∀ θ₁ θ₂ : ℝ, (χ θ₁ θ₂) ^ 2 * J θ₁ θ₂ =
          (1 / 9 : ℝ) * (P θ₁ θ₂ * J θ₁ θ₂ + R θ₁ θ₂ * J θ₁ θ₂) := by
        intro θ₁ θ₂; rw [hChiSqSplit θ₁ θ₂]; ring
      rw [intervalIntegral.integral_congr (fun θ₁ _ =>
            intervalIntegral.integral_congr (fun θ₂ _ => hFn θ₁ θ₂)),
          intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul _ _),
          intervalIntegral.integral_const_mul,
          hAdd2D _ _ (hP_cont.mul hJ_cont) (hR_cont.mul hJ_cont),
          hIntPJ, hIntRJ]
      ring
    rw [hIntChi2]
    have hPi2_ne : (2 * Real.pi) ^ 2 ≠ 0 := ne_of_gt (pow_pos (by linarith [Real.pi_pos]) 2)
    calc (1 / (6 * (2 * Real.pi) ^ 2)) * ((1 / 3 : ℝ) * (2 * Real.pi) ^ 2)
      _ = ((1 / 18 : ℝ) * (2 * Real.pi) ^ 2) / (2 * Real.pi) ^ 2 := by ring
      _ = 1 / 18 := mul_div_cancel_right₀ (1 / 18 : ℝ) hPi2_ne
  exact ⟨hRange, hMeanZero, hVar118, hT1.2.2.2.2⟩

/-- **Theorem 3 (Tier A-Core)**: Exact `SU(3)` Weyl Vandermonde ceiling `0 ≤ |Δ(θ₁, θ₂)|² ≤ 27`,
exact saturation `|Δ(2π/3, -2π/3)|² = 27` at the maximally repelled equilateral center configuration,
and exact vanishing `|Δ|² = 0` on all three flat Cartan eigenvalue-collision walls (`θ₁ = θ₂`,
`θ₁ + 2θ₂ = 0`, `2θ₁ + θ₂ = 0`), paired with `wilsonPartition4D L (SUNGroup 3)`. -/
theorem su3_weyl_vandermonde_ceiling_27_at_equilateral_and_zero_on_flat_cartan_walls_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    let J : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
    (∀ θ₁ θ₂ : ℝ, 0 ≤ J θ₁ θ₂ ∧ J θ₁ θ₂ ≤ 27) ∧
    J (2 * Real.pi / 3) (-(2 * Real.pi / 3)) = 27 ∧
    (∀ θ : ℝ, J θ θ = 0 ∧ J (-(2 * θ)) θ = 0 ∧ J θ (-(2 * θ)) = 0) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  intro J
  have hBounds : ∀ θ₁ θ₂ : ℝ, 0 ≤ J θ₁ θ₂ ∧ J θ₁ θ₂ ≤ 27 := by
    intro θ₁ θ₂
    let a : ℝ := θ₁ - θ₂
    let b : ℝ := θ₁ + 2 * θ₂
    have hab : a + b = 2 * θ₁ + θ₂ := by dsimp only [a, b]; ring
    let u : ℝ := 1 - Real.cos a
    let v : ℝ := 1 - Real.cos b
    let w : ℝ := 1 - Real.cos (a + b)
    have hu : 0 ≤ u := sub_nonneg.mpr (Real.cos_le_one a)
    have hv : 0 ≤ v := sub_nonneg.mpr (Real.cos_le_one b)
    have hw : 0 ≤ w := sub_nonneg.mpr (Real.cos_le_one (a + b))
    have hJeq : J θ₁ θ₂ = 8 * u * v * w := by
      dsimp only [J, u, v, w, a, b]; rw [hab]
    have hNonneg : 0 ≤ J θ₁ θ₂ := by
      rw [hJeq]; exact mul_nonneg (mul_nonneg (mul_nonneg (by norm_num) hu) hv) hw
    -- 3-term AM-GM: 27 * u * v * w ≤ (u + v + w)^3
    have hAMGM3 : 27 * (u * v * w) ≤ (u + v + w) ^ 3 := by
      have hId : (u + v + w) ^ 3 - 27 * (u * v * w) =
          (1 / 2 : ℝ) * (u + v + w) * ((u - v) ^ 2 + (v - w) ^ 2 + (w - u) ^ 2) +
          3 * (u * (v - w) ^ 2 + v * (w - u) ^ 2 + w * (u - v) ^ 2) := by ring
      have h1 : 0 ≤ (1 / 2 : ℝ) * (u + v + w) * ((u - v) ^ 2 + (v - w) ^ 2 + (w - u) ^ 2) :=
        mul_nonneg (mul_nonneg (by norm_num) (by linarith))
          (add_nonneg (add_nonneg (sq_nonneg _) (sq_nonneg _)) (sq_nonneg _))
      have h2 : 0 ≤ 3 * (u * (v - w) ^ 2 + v * (w - u) ^ 2 + w * (u - v) ^ 2) :=
        mul_nonneg (by norm_num)
          (add_nonneg (add_nonneg (mul_nonneg hu (sq_nonneg _)) (mul_nonneg hv (sq_nonneg _)))
            (mul_nonneg hw (sq_nonneg _)))
      linarith
    -- Completing the square: cos a + cos b + cos(a + b) ≥ -3/2, so u + v + w ≤ 9/2
    have hCosSum : -(3 / 2 : ℝ) ≤ Real.cos a + Real.cos b + Real.cos (a + b) := by
      rw [Real.cos_add a b]
      have hId : 3 + 2 * (Real.cos a + Real.cos b + (Real.cos a * Real.cos b - Real.sin a * Real.sin b)) =
          (Real.cos a + Real.cos b + 1) ^ 2 + (Real.sin a - Real.sin b) ^ 2 -
          (Real.sin a ^ 2 + Real.cos a ^ 2 - 1) - (Real.sin b ^ 2 + Real.cos b ^ 2 - 1) := by ring
      have hPos : 0 ≤ 3 + 2 * (Real.cos a + Real.cos b + (Real.cos a * Real.cos b - Real.sin a * Real.sin b)) := by
        rw [hId, Real.sin_sq_add_cos_sq a, Real.sin_sq_add_cos_sq b, sub_self, sub_zero, sub_zero]
        exact add_nonneg (sq_nonneg _) (sq_nonneg _)
      linarith
    have hSumLe : u + v + w ≤ 9 / 2 := by dsimp only [u, v, w]; linarith
    have hSumNN : 0 ≤ u + v + w := by linarith
    have hCubeLe : (u + v + w) ^ 3 ≤ (9 / 2 : ℝ) ^ 3 :=
      pow_le_pow_left₀ hSumNN hSumLe 3
    have hLe27 : J θ₁ θ₂ ≤ 27 := by
      rw [hJeq]
      have h92 : (9 / 2 : ℝ) ^ 3 = 729 / 8 := by norm_num
      linarith
    exact ⟨hNonneg, hLe27⟩
  have hSat27 : J (2 * Real.pi / 3) (-(2 * Real.pi / 3)) = 27 := by
    dsimp only [J]
    have hc23 : Real.cos (2 * Real.pi / 3) = -(1 / 2 : ℝ) := by
      rw [show 2 * Real.pi / 3 = Real.pi - Real.pi / 3 by ring, Real.cos_pi_sub, Real.cos_pi_div_three]
    have e1 : 2 * Real.pi / 3 - -(2 * Real.pi / 3) = -(2 * Real.pi / 3) + 2 * Real.pi := by ring
    have e2 : 2 * Real.pi / 3 + 2 * -(2 * Real.pi / 3) = -(2 * Real.pi / 3) := by ring
    have e3 : 2 * (2 * Real.pi / 3) + -(2 * Real.pi / 3) = 2 * Real.pi / 3 := by ring
    rw [e1, e2, e3, Real.cos_add_two_pi, Real.cos_neg, hc23]
    norm_num
  have hWalls : ∀ θ : ℝ, J θ θ = 0 ∧ J (-(2 * θ)) θ = 0 ∧ J θ (-(2 * θ)) = 0 := by
    intro θ
    dsimp only [J]
    refine ⟨?_, ?_, ?_⟩
    · rw [sub_self, Real.cos_zero]; ring
    · have e : -(2 * θ) + 2 * θ = 0 := by ring
      rw [e, Real.cos_zero]; ring
    · have e : 2 * θ + -(2 * θ) = 0 := by ring
      rw [e, Real.cos_zero]; ring
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  exact ⟨hBounds, hSat27, hWalls, h265.2.2.2.2⟩

/-- **Theorem 4 (Tier A-Core)**: Thermodynamic entropic repulsion barrier `V_ent(θ₁, θ₂) = -Real.log (|Δ|²)`
has exact global minimum `-Real.log 27` (attained at `(2π/3, -2π/3)`) and diverges to `+∞` along every
flat Cartan eigenvalue-collision wall (`∀ M, ∃ δ > 0, 0 < |Δ|² < δ → M < -Real.log(|Δ|²)`), overcoming
any finite weak-coupling Wilson energy scale `β * E₀`, paired with `wilsonPartition4D L (SUNGroup 3)`. -/
theorem su3_weyl_entropic_repulsion_potential_diverges_at_flat_cartan_collisions_4d
    (L : ℕ) [NeZero L] (β E₀ : ℝ) (hβ : 0 ≤ β) :
    let J : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
    let V_ent : ℝ → ℝ → ℝ := fun θ₁ θ₂ => -Real.log (J θ₁ θ₂)
    (∀ θ₁ θ₂ : ℝ, 0 < J θ₁ θ₂ → -Real.log 27 ≤ V_ent θ₁ θ₂) ∧
    V_ent (2 * Real.pi / 3) (-(2 * Real.pi / 3)) = -Real.log 27 ∧
    (∀ M : ℝ, ∃ δ : ℝ, 0 < δ ∧
      ∀ θ₁ θ₂ : ℝ, 0 < J θ₁ θ₂ → J θ₁ θ₂ < δ → M < V_ent θ₁ θ₂) ∧
    (∃ δ : ℝ, 0 < δ ∧
      ∀ θ₁ θ₂ : ℝ, 0 < J θ₁ θ₂ → J θ₁ θ₂ < δ → β * E₀ < V_ent θ₁ θ₂) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  intro J V_ent
  have hT3 := su3_weyl_vandermonde_ceiling_27_at_equilateral_and_zero_on_flat_cartan_walls_4d L β hβ
  have hMin : ∀ θ₁ θ₂ : ℝ, 0 < J θ₁ θ₂ → -Real.log 27 ≤ V_ent θ₁ θ₂ := by
    intro θ₁ θ₂ hPos
    dsimp only [V_ent]
    have hLe : Real.log (J θ₁ θ₂) ≤ Real.log 27 := Real.log_le_log hPos (hT3.1 θ₁ θ₂).2
    linarith
  have hAtEq : V_ent (2 * Real.pi / 3) (-(2 * Real.pi / 3)) = -Real.log 27 := by
    dsimp only [V_ent]
    have h27 : J (2 * Real.pi / 3) (-(2 * Real.pi / 3)) = 27 := hT3.2.1
    rw [h27]
  have hDiv : ∀ M : ℝ, ∃ δ : ℝ, 0 < δ ∧
      ∀ θ₁ θ₂ : ℝ, 0 < J θ₁ θ₂ → J θ₁ θ₂ < δ → M < V_ent θ₁ θ₂ := by
    intro M
    refine ⟨Real.exp (-M), Real.exp_pos (-M), fun θ₁ θ₂ hPos hLt => ?_⟩
    dsimp only [V_ent]
    have hLogLt : Real.log (J θ₁ θ₂) < Real.log (Real.exp (-M)) := Real.log_lt_log hPos hLt
    rw [Real.log_exp] at hLogLt
    linarith
  exact ⟨hMin, hAtEq, hDiv, hDiv (β * E₀), hT3.2.2.2⟩

/-- **Theorem 5 (Tier A-Core)**: Milestone F5B grand capstone uniting the exact $\mathbb{T}^2$ `SU(3)` Weyl
Vandermonde normalization (`1`), exact Weyl-weighted character variance (`1/18`) identically matching
`Milestone F5A`'s native `SUNGroup 3` Haar variance, exact ceiling `27` vs. singular flat-Cartan-wall
entropic repulsion (`-log |Δ|² → +∞`), `wilsonPartition4D` bounds, and
`WitnessBoundSUN3Tier2HorizonLock true false false`. (Full Riemannian Lie-group conjugacy coarea
diffeomorphism `SU(3) → T² / S₃` is explicitly documented as a Mathlib library seam.) -/
theorem milestone_f5b_weyl_entropy_jacobian_and_coarea_seam_capstone_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    let J : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
    let χ : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      (1 / 3 : ℝ) * (Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂))
    (1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), J θ₁ θ₂) = 1 ∧
    (1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (χ θ₁ θ₂) ^ 2 * J θ₁ θ₂) =
      (∫ U : SUNGroup 3, (sunChar 3 U) ^ 2 ∂μ_SU3) ∧
    (∀ θ₁ θ₂ : ℝ, 0 ≤ J θ₁ θ₂ ∧ J θ₁ θ₂ ≤ 27) ∧
    J (2 * Real.pi / 3) (-(2 * Real.pi / 3)) = 27 ∧
    (∀ M : ℝ, ∃ δ : ℝ, 0 < δ ∧
      ∀ θ₁ θ₂ : ℝ, 0 < J θ₁ θ₂ → J θ₁ θ₂ < δ → M < -Real.log (J θ₁ θ₂)) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  intro μ_SU3 J χ
  have hT1 := su3_weyl_vandermonde_exact_fourier_and_t2_normalization_one_4d L β hβ
  have hT2 := su3_weyl_alcove_weighted_character_mean_zero_and_variance_one_eighteenth_4d L β hβ
  have hT3 := su3_weyl_vandermonde_ceiling_27_at_equilateral_and_zero_on_flat_cartan_walls_4d L β hβ
  have hT4 := su3_weyl_entropic_repulsion_potential_diverges_at_flat_cartan_collisions_4d L β 1 hβ
  have hF5A := su3_exact_haar_character_mean_zero_variance_one_eighteenth_and_cross_cov_4d L β hβ
  have hVarMatch :
      (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (χ θ₁ θ₂) ^ 2 * J θ₁ θ₂) =
      (∫ U : SUNGroup 3, (sunChar 3 U) ^ 2 ∂μ_SU3) := by
    rw [hT2.2.2.1, hF5A.2.1]
  refine ⟨hT1.2.2.2.1, hVarMatch, hT3.1, hT3.2.1, hT4.2.2.1, hT1.2.2.2.2,
          ⟨fun _ L' _ g' β' => ?_, rfl, rfl⟩⟩
  let y0 : Site4D L' := (⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩)
  exact (native_wilson_untruncated_mathlib_haar_bochner_partition_and_probability_equivalence_4d
    L' (fun _ => 1) g' β' y0 0 1).1

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5BSU3WeylAlcoveVandermondeEntropyJacobianBridge

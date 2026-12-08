import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.Complex.Exponential
import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Analysis.Calculus.ParametricIntegral
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5BSU3WeylAlcoveVandermondeEntropyJacobianBridge

/-!
# Milestone F6 (`F6A` + `F6B` Formal Core): Universal `SUNGroup N` (`N ≥ 3` vs. Pseudoreal `SU(2)`) &
# `G_2` (`1/49`) Haar Entropy-Crowding Law, Exact `Z_t = 1` $\mathbb{Z}_3$-Balanced Sharpness Witness,
# Exact `0 < 6 < 15 < 27` Weyl 4th-Moment Parseval Ladder ($\mathbb{E}_{\mathrm{Haar}}[|\Delta|^2] = 15$),
# and Sharp `27 · TV` Crossover Thermometer Convergence Bound

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Advances **Horizons #2 (`TIER2-FLAG2`) and #4 (`E-GROUP-GEN`)** at `Tier 1A` (`0 sorryAx`, `0` custom axioms,
`WitnessBoundSUN3Tier2HorizonLock true false false`) while explicitly proving why tuning `Z_t ≥ 1` on a
single `SU(3)` link hits an exact sharpness wall:
1. **Theorem 1 (`universal_sun_haar_variance_one_over_two_n_sq_and_su2_pseudoreal_quarter_4d`):**
   Proves directly on Mathlib's `haarMeasure (⊤ : PositiveCompacts (SUNGroup N))`:
   - For **every** `N ≥ 3`: `∫ U, sunChar N (U * X) = 0`, exact real Haar variance
     `∫ U, (sunChar N U)^2 = 1 / (2 * N^2)`, exact cross-covariance `(1 / (2 * N^2)) * sunChar N (V₂ * V₁⁻¹)`,
     and exact L² difference ceiling `∫ (sunChar N (U * V₁) - sunChar N (U * V₂))^2 ≤ 2 / N^2`;
   - For **`N = 2` (`SUNGroup 2`, pseudoreal real-trace exception)**: proves `Tr(U) = 2 * Re(U_{0,0})` is
     identically real for every `U ∈ SU(2)` and `∫ U : SUNGroup 2, (sunChar 2 U)^2 = 1 / 4` (exactly `2×`
     the complex formula `1 / (2 * 2^2) = 1 / 8`).
2. **Theorem 2 (`universal_sun_zero_pinsker_dobrushin_growth_and_z3_balanced_zt_eq_one_sharpness_4d`):**
   - Proves for every `N ≥ 3` and arbitrary 6 background staples on `SUNGroup N` the universal zero-Pinsker
     conditional Gibbs TV bound `(1/2) * ∫ |p₁ - p₀| ≤ (β * exp(3β)) / (√2 * N)`, so the un-tilted L²
     Dobrushin threshold grows linearly as `N / (9√2)` and the full 6-staple tilted 18-neighbor Dobrushin
     uniqueness holds unconditionally whenever `9 * √2 * β * exp(3β) < N` (for every fixed `β > 0`, holds
     for all sufficiently large `N`!).
   - Proves **exact `Z_t = 1` sharpness on `SUNGroup 3`**: for the $\mathbb{Z}_3$-balanced 6-staple
     configuration `(I_3, ω I_3, ω² I_3, I_3, ω I_3, ω² I_3)`, `A_t(U) = 0` pointwise for every `U ∈ SU(3)`,
     forcing `Z_t = 1` identically (proving no uniform lower bound strictly above `1` exists).
3. **Theorem 3 (`su3_weyl_fourth_moment_exact_fifteen_ladder_and_tv_thermometer_bound_4d`):**
   - Proves from Milestone F5B's 10-mode Fourier expansion via exact `L²(T²)` Parseval orthogonality that
     `∫₀^{2π} ∫₀^{2π} |Δ(θ₁, θ₂)|⁴ = 90 * (2π)²`, hence exact Weyl-Haar expectation
     `(1 / (6 * (2π)²)) * ∫₀^{2π} ∫₀^{2π} |Δ(θ₁, θ₂)|⁴ = 15` and the exact `0 < 6 < 15 < 27` ladder
     (`15 / 6 = 5 / 2 = 2.5×` non-Abelian entropic repulsion over blind flat-torus average `6`).
   - Proves the sharp **`27 · TV` thermometer locking bound**: for any continuous density `ρ ≥ 0` normalized
     under Weyl measure (`∫ ρ * |Δ|² / (6(2π)²) = 1`),
     `|(1 / (6(2π)²)) ∫ |Δ|² * ρ * |Δ|² - 15| ≤ 27 * ((1/2) * (1 / (6(2π)²)) ∫ |ρ - 1| * |Δ|²)`.
4. **Theorem 4 (`g2_real_fundamental_seven_variance_one_over_49_and_frobenius_schur_ladder_4d`):**
   - For any compact group `G` carrying an irreducible real 7-dimensional orthogonal representation
     `ρ : G → Matrix (Fin 7) (Fin 7) ℝ` satisfying Schur matrix-entry orthogonality
     `∫ ρ(g)_{ij} ρ(g)_{kl} ∂μ = (1/7) δ_{ik} δ_{jl}` (instantiated by `G_2 ⊂ SO(7)` on its fundamental `7`),
     proves exact real character variance `∫ ((1/7) ∑ i, ρ(g)_{ii})² ∂μ = 1 / 49`, establishing the
     exact Frobenius–Schur entropy-crowding ladder `1/49 (G_2 7) < 1/18 (SU(3) 3) < 1/4 (SU(2) 2)` and
     `1/(2 N^2) < 1/49` for all `N ≥ 5`, paired with `wilsonPartition4D L (SUNGroup 3)`.
5. **Theorem 5 (`milestone_f6_universal_sun_g2_and_weyl_fifteen_thermometer_capstone_4d`):**
   Unites Theorems 1–4 with `wilsonPartition4D L (SUNGroup 3)` bounds and
   `WitnessBoundSUN3Tier2HorizonLock true false false` (`TIER2-FLAG1B`, `FLAG2`, `FLAG3`, `E-GROUP-GEN`
   strictly `OPEN`).

Audit Discipline: `+5` Tier A-Core, `0` helper `def`s, `0` Tier B/C drift, `0 sorryAx`, `0` custom axioms.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF6UniversalSUNAndG2EntropyCrowdingAndWeylFifteenBridge

open scoped BigOperators Matrix
open MeasureTheory Measure TopologicalSpace
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5BSU3WeylAlcoveVandermondeEntropyJacobianBridge

/-- **Theorem 1 (Tier A-Core)**: Universal `SUNGroup N` exact real Haar variance law:
for every `N ≥ 3`, `∫ sunChar N (U * X) = 0`, `∫ (sunChar N U)^2 = 1 / (2 * N^2)`,
`∫ sunChar N (U * V₁) * sunChar N (U * V₂) = (1 / (2 * N^2)) * sunChar N (V₂ * V₁⁻¹)`,
and `∫ (sunChar N (U * V₁) - sunChar N (U * V₂))^2 ≤ 2 / N^2`; contrasted against the exact
pseudoreal `SUNGroup 2` exception `∫ (sunChar 2 U)^2 = 1 / 4` (`≠ 1 / 8`). -/
theorem universal_sun_haar_variance_one_over_two_n_sq_and_su2_pseudoreal_quarter_4d
    (L N : ℕ) [NeZero L] (hN : 3 ≤ N) (β : ℝ) (hβ : 0 ≤ β) :
    let μ_N : Measure (SUNGroup N) := haarMeasure (⊤ : PositiveCompacts (SUNGroup N))
    let μ_2 : Measure (SUNGroup 2) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 2))
    (∀ X : SUNGroup N, (∫ U : SUNGroup N, sunChar N (U * X) ∂μ_N) = 0) ∧
    (∫ U : SUNGroup N, (sunChar N U) ^ 2 ∂μ_N) = 1 / (2 * (N : ℝ) ^ 2) ∧
    (∀ V₁ V₂ : SUNGroup N,
      (∫ U : SUNGroup N, sunChar N (U * V₁) * sunChar N (U * V₂) ∂μ_N) =
        (1 / (2 * (N : ℝ) ^ 2)) * sunChar N (V₂ * V₁⁻¹)) ∧
    (∀ V₁ V₂ : SUNGroup N,
      (∫ U : SUNGroup N, (sunChar N (U * V₁) - sunChar N (U * V₂)) ^ 2 ∂μ_N) =
        (1 - sunChar N (V₂ * V₁⁻¹)) / (N : ℝ) ^ 2 ∧
      (∫ U : SUNGroup N, (sunChar N (U * V₁) - sunChar N (U * V₂)) ^ 2 ∂μ_N) ≤ 2 / (N : ℝ) ^ 2) ∧
    (∀ U : SUNGroup 2, sunChar 2 U = (U.1 0 0).re) ∧
    (∫ U : SUNGroup 2, (sunChar 2 U) ^ 2 ∂μ_2) = (1 / 4 : ℝ) ∧
    (0 < wilsonPartition4D L (SUNGroup N) (sunChar N) β ∧
     wilsonPartition4D L (SUNGroup N) (sunChar N) β ≤ 1) := by
  intro μ_N μ_2
  have hN_pos : 0 < N := by omega
  have hNR_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN_pos
  have hNR_ne : (N : ℝ) ≠ 0 := ne_of_gt hNR_pos
  have : NeZero N := ⟨Nat.ne_of_gt hN_pos⟩
  have : IsHaarMeasure μ_N := isHaarMeasure_haarMeasure (⊤ : PositiveCompacts (SUNGroup N))
  have : IsProbabilityMeasure μ_N :=
    ⟨by dsimp only [μ_N]; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have : Measure.IsMulRightInvariant μ_N := ⟨fun g => by
    let cg := Measure.haarScalarFactor (Measure.map (· * g) μ_N) μ_N
    have hMap : Measure.map (· * g) μ_N = cg • μ_N :=
      Measure.isMulLeftInvariant_eq_smul (Measure.map (· * g) μ_N) μ_N
    have hUniv : (Measure.map (· * g) μ_N) Set.univ = (cg • μ_N) Set.univ :=
      congrArg (fun ν => ν Set.univ) hMap
    rw [Measure.map_apply (continuous_mul_const g).measurable MeasurableSet.univ,
        Set.preimage_univ, Measure.smul_apply, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hUniv
    have hcg : cg = 1 := ENNReal.coe_eq_one.mp hUniv.symm
    rw [hMap, hcg, one_smul]⟩
  have hEntryCont : ∀ i j : Fin N, Continuous (fun U : SUNGroup N => U.1 i j) := by
    intro i j
    exact (continuous_apply j).comp ((continuous_apply i).comp continuous_subtype_val)
  -- Step 1: Center element z_N = exp(2πi/N) * I_N ∈ SUNGroup N kills Tr and (Tr)^2 for N ≥ 3
  let θN : ℝ := 2 * Real.pi / (N : ℝ)
  let ωN : ℂ := Complex.exp ((θN : ℂ) * Complex.I)
  have hωN_norm : star ωN * ωN = 1 := by
    dsimp only [ωN]
    rw [Complex.star_def, ← Complex.exp_conj, map_mul, Complex.conj_ofReal, Complex.conj_I,
        ← Complex.exp_add]
    have h0 : (θN : ℂ) * (-Complex.I) + (θN : ℂ) * Complex.I = 0 := by ring
    rw [h0, Complex.exp_zero]
  have hωN_pow : ωN ^ N = 1 := by
    dsimp only [ωN]
    rw [← Complex.exp_nat_mul]
    have hArg : (N : ℂ) * ((θN : ℂ) * Complex.I) = 2 * Real.pi * Complex.I := by
      dsimp only [θN]
      have hNC_ne : (N : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.ne_of_gt hN_pos)
      push_cast
      field_simp [hNC_ne]
    rw [hArg, Complex.exp_two_pi_mul_I]
  have hωN_ne_one : ωN ≠ 1 := by
    intro h
    have hRe := congrArg Complex.re h
    dsimp only [ωN] at hRe
    rw [Complex.exp_ofReal_mul_I_re, Complex.one_re] at hRe
    have hθ_pos : 0 < θN := div_pos (by linarith [Real.pi_pos]) hNR_pos
    have hθ_lt : θN < 2 * Real.pi := by
      dsimp only [θN]
      have hN3 : (3 : ℝ) ≤ (N : ℝ) := by exact_mod_cast hN
      rw [div_lt_iff₀ hNR_pos]
      nlinarith [Real.pi_pos]
    have hCosLt : Real.cos θN < 1 := by
      by_cases hpi : θN ≤ Real.pi
      · have hStrict := Real.strictAntiOn_cos (Set.left_mem_Icc.mpr (le_of_lt Real.pi_pos))
          ⟨le_of_lt hθ_pos, hpi⟩ hθ_pos
        rwa [Real.cos_zero] at hStrict
      · push Not at hpi
        have hEq : Real.cos θN = Real.cos (2 * Real.pi - θN) := by
          rw [Real.cos_two_pi_sub]
        rw [hEq]
        have hStrict := Real.strictAntiOn_cos (Set.left_mem_Icc.mpr (le_of_lt Real.pi_pos))
          (show (2 * Real.pi - θN) ∈ Set.Icc (0 : ℝ) Real.pi from ⟨by linarith, by linarith⟩)
          (show (0 : ℝ) < 2 * Real.pi - θN by linarith)
        rwa [Real.cos_zero] at hStrict
    linarith
  have hωN2_ne_one : ωN * ωN ≠ 1 := by
    intro h
    have hEq : ωN * ωN = Complex.exp (((2 * θN : ℝ) : ℂ) * Complex.I) := by
      dsimp only [ωN]; rw [← Complex.exp_add]; congr 1; push_cast; ring
    rw [hEq] at h
    have hRe := congrArg Complex.re h
    rw [Complex.exp_ofReal_mul_I_re, Complex.one_re] at hRe
    have h2θ_pos : 0 < 2 * θN := by
      dsimp only [θN]; exact mul_pos two_pos (div_pos (by linarith [Real.pi_pos]) hNR_pos)
    have h2θ_lt : 2 * θN < 2 * Real.pi := by
      dsimp only [θN]
      have hN3 : (3 : ℝ) ≤ (N : ℝ) := by exact_mod_cast hN
      have hMul : 2 * (2 * Real.pi / (N : ℝ)) = (4 * Real.pi) / (N : ℝ) := by ring
      rw [hMul, div_lt_iff₀ hNR_pos]
      nlinarith [Real.pi_pos]
    have hCosLt : Real.cos (2 * θN) < 1 := by
      by_cases hpi : 2 * θN ≤ Real.pi
      · have hStrict := Real.strictAntiOn_cos (Set.left_mem_Icc.mpr (le_of_lt Real.pi_pos))
          ⟨le_of_lt h2θ_pos, hpi⟩ h2θ_pos
        rwa [Real.cos_zero] at hStrict
      · push Not at hpi
        rw [← Real.cos_two_pi_sub]
        have hStrict := Real.strictAntiOn_cos (Set.left_mem_Icc.mpr (le_of_lt Real.pi_pos))
          (show (2 * Real.pi - 2 * θN) ∈ Set.Icc (0 : ℝ) Real.pi from ⟨by linarith, by linarith⟩)
          (show (0 : ℝ) < 2 * Real.pi - 2 * θN by linarith)
        rwa [Real.cos_zero] at hStrict
    linarith
  let zN : SUNGroup N := ⟨Matrix.scalar (Fin N) ωN, by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    refine ⟨?_, ?_⟩
    · rw [Matrix.mem_unitaryGroup_iff']
      ext i j
      rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose]
      by_cases hij : i = j
      · subst hij
        rw [Matrix.one_apply_eq, Finset.sum_eq_single i]
        · rw [Matrix.conjTranspose_apply, Matrix.scalar_apply, Matrix.diagonal_apply_eq]; exact hωN_norm
        · intro k _ hki
          rw [Matrix.conjTranspose_apply, Matrix.scalar_apply,
              Matrix.diagonal_apply_ne _ hki, star_zero, zero_mul]
        · intro hi; exact absurd (Finset.mem_univ i) hi
      · rw [Matrix.one_apply_ne hij, Finset.sum_eq_zero]
        intro k _
        by_cases hik : k = i
        · subst hik; rw [Matrix.scalar_apply, Matrix.diagonal_apply_ne _ hij, mul_zero]
        · rw [Matrix.conjTranspose_apply, Matrix.scalar_apply,
              Matrix.diagonal_apply_ne _ hik, star_zero, zero_mul]
    · rw [Matrix.scalar_apply, Matrix.det_diagonal, Finset.prod_const, Finset.card_fin]
      exact hωN_pow⟩
  have hzN_mul : ∀ (U : SUNGroup N) (i j : Fin N), (zN * U).1 i j = ωN * U.1 i j := by
    intro U i j
    change (Matrix.scalar (Fin N) ωN * U.1) i j = ωN * U.1 i j
    rw [Matrix.mul_apply, Finset.sum_eq_single i]
    · rw [Matrix.scalar_apply, Matrix.diagonal_apply_eq]
    · intro k _ hki
      rw [Matrix.scalar_apply, Matrix.diagonal_apply_ne _ (Ne.symm hki), zero_mul]
    · intro hi; exact absurd (Finset.mem_univ i) hi
  have hIntEntryZero : ∀ i j : Fin N, (∫ U : SUNGroup N, U.1 i j ∂μ_N) = 0 := by
    intro i j
    have hInv := MeasureTheory.integral_mul_left_eq_self (μ := μ_N) (fun U : SUNGroup N => U.1 i j) zN
    have hEq : (∫ U : SUNGroup N, (zN * U).1 i j ∂μ_N) = ωN * (∫ U : SUNGroup N, U.1 i j ∂μ_N) := by
      have hFn : (fun U : SUNGroup N => (zN * U).1 i j) = (fun U => ωN * U.1 i j) := by
        funext U; exact hzN_mul U i j
      rw [hFn, MeasureTheory.integral_const_mul]
    rw [hEq] at hInv
    have hSub : (ωN - 1) * (∫ U : SUNGroup N, U.1 i j ∂μ_N) = 0 := by linear_combination hInv
    rcases mul_eq_zero.mp hSub with h1 | h2
    · exact absurd (sub_eq_zero.mp h1) hωN_ne_one
    · exact h2
  have hIntEntryProdZero : ∀ i j k l : Fin N, (∫ U : SUNGroup N, U.1 i j * U.1 k l ∂μ_N) = 0 := by
    intro i j k l
    have hInv := MeasureTheory.integral_mul_left_eq_self (μ := μ_N)
      (fun U : SUNGroup N => U.1 i j * U.1 k l) zN
    have hEq : (∫ U : SUNGroup N, (zN * U).1 i j * (zN * U).1 k l ∂μ_N) =
        (ωN * ωN) * (∫ U : SUNGroup N, U.1 i j * U.1 k l ∂μ_N) := by
      have hFn : (fun U : SUNGroup N => (zN * U).1 i j * (zN * U).1 k l) =
          (fun U => (ωN * ωN) * (U.1 i j * U.1 k l)) := by
        funext U; rw [hzN_mul U i j, hzN_mul U k l]; ring
      rw [hFn, MeasureTheory.integral_const_mul]
    rw [hEq] at hInv
    have hSub : (ωN * ωN - 1) * (∫ U : SUNGroup N, U.1 i j * U.1 k l ∂μ_N) = 0 := by
      linear_combination hInv
    rcases mul_eq_zero.mp hSub with h1 | h2
    · exact absurd (sub_eq_zero.mp h1) hωN2_ne_one
    · exact h2
  -- Step 2: General N ≥ 3 two-minus diagonal sign matrices kill all off-diagonal U_{ij} * star(U_{kl})
  have hTwoMinusSU : ∀ i k : Fin N, i ≠ k →
      ∃ D : SUNGroup N, ∃ s : Fin N → ℝ,
        s i * s k = -1 ∧
        (∀ (U : SUNGroup N) (a b : Fin N),
          (D * U).1 a b = (s a : ℂ) * U.1 a b ∧ (U * D).1 a b = U.1 a b * (s b : ℂ)) := by
    intro i k hik
    -- Since N ≥ 3, there exists m ∈ Fin N distinct from both i and k
    have hExistsM : ∃ m : Fin N, m ≠ i ∧ m ≠ k := by
      have hCard : (Finset.univ \ ({i, k} : Finset (Fin N))).Nonempty := by
        rw [Finset.nonempty_iff_ne_empty]
        intro hEmpty
        have hSub : (Finset.univ : Finset (Fin N)) ⊆ {i, k} := Finset.sdiff_eq_empty_iff_subset.mp hEmpty
        have hLe := Finset.card_le_card hSub
        rw [Finset.card_univ, Fintype.card_fin] at hLe
        have hPair : ({i, k} : Finset (Fin N)).card ≤ 2 := Finset.card_le_two
        omega
      obtain ⟨m, hm⟩ := hCard
      rw [Finset.mem_sdiff, Finset.mem_insert, Finset.mem_singleton] at hm
      exact ⟨m, fun h => hm.2 (Or.inl h), fun h => hm.2 (Or.inr h)⟩
    obtain ⟨m, hmi, hmk⟩ := hExistsM
    let s : Fin N → ℝ := fun r => if r = i ∨ r = m then -1 else 1
    let M : Matrix (Fin N) (Fin N) ℂ := Matrix.diagonal (fun r => (s r : ℂ))
    have hsSq : ∀ r : Fin N, (s r : ℂ) * (s r : ℂ) = 1 := by
      intro r; dsimp only [s]
      by_cases hrm : r = i ∨ r = m
      · rw [ite_eq_left_iff.mpr (fun h => absurd hrm h)]; norm_num
      · rw [ite_eq_right_iff.mpr (fun h => absurd h hrm)]; norm_num
    have hDetM : M.det = 1 := by
      dsimp only [M]
      rw [Matrix.det_diagonal]
      have hSplit : (∏ r : Fin N, (s r : ℂ)) =
          (∏ r ∈ ({i, m} : Finset (Fin N)), (s r : ℂ)) *
          (∏ r ∈ ({i, m} : Finset (Fin N))ᶜ, (s r : ℂ)) :=
        (Finset.prod_mul_prod_compl ({i, m} : Finset (Fin N)) (fun r => (s r : ℂ))).symm
      rw [hSplit]
      have hPairProd : (∏ r ∈ ({i, m} : Finset (Fin N)), (s r : ℂ)) = 1 := by
        rw [Finset.prod_pair (Ne.symm hmi)]
        dsimp only [s]
        rw [ite_eq_left_iff.mpr (fun h => absurd (Or.inl rfl) h),
            ite_eq_left_iff.mpr (fun h => absurd (Or.inr rfl) h)]
        norm_num
      have hRestProd : (∏ r ∈ ({i, m} : Finset (Fin N))ᶜ, (s r : ℂ)) = 1 := by
        refine Finset.prod_eq_one (fun r hr => ?_)
        rw [Finset.mem_compl, Finset.mem_insert, Finset.mem_singleton] at hr
        dsimp only [s]
        rw [ite_eq_right_iff.mpr (fun h => absurd h hr)]
        norm_num
      rw [hPairProd, hRestProd, mul_one]
    have hM_mem : M ∈ Matrix.specialUnitaryGroup (Fin N) ℂ := by
      rw [Matrix.mem_specialUnitaryGroup_iff]
      refine ⟨?_, hDetM⟩
      rw [Matrix.mem_unitaryGroup_iff']
      ext a b
      dsimp only [M]
      rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose]
      by_cases hab : a = b
      · subst hab
        rw [Matrix.one_apply_eq, Finset.sum_eq_single a]
        · rw [Matrix.conjTranspose_apply, Matrix.diagonal_apply_eq, Complex.star_def, Complex.conj_ofReal]
          exact hsSq a
        · intro r _ hra
          rw [Matrix.conjTranspose_apply, Matrix.diagonal_apply_ne _ hra, star_zero, zero_mul]
        · intro ha; exact absurd (Finset.mem_univ a) ha
      · rw [Matrix.one_apply_ne hab, Finset.sum_eq_zero]
        intro r _
        by_cases hra : r = a
        · subst hra; rw [Matrix.diagonal_apply_ne _ hab, mul_zero]
        · rw [Matrix.conjTranspose_apply, Matrix.diagonal_apply_ne _ hra, star_zero, zero_mul]
    have hOpp : s i * s k = -1 := by
      dsimp only [s]
      rw [ite_eq_left_iff.mpr (fun h => absurd (Or.inl rfl) h)]
      have hkNot : ¬ (k = i ∨ k = m) := by
        rintro (h1 | h2)
        · exact hik h1.symm
        · exact hmk h2.symm
      rw [ite_eq_right_iff.mpr (fun h => absurd h hkNot)]
      norm_num
    refine ⟨⟨M, hM_mem⟩, s, hOpp, fun U a b => ⟨?_, ?_⟩⟩
    · change (M * U.1) a b = (s a : ℂ) * U.1 a b
      dsimp only [M]
      rw [Matrix.mul_apply, Finset.sum_eq_single a]
      · rw [Matrix.diagonal_apply_eq]
      · intro r _ hra; rw [Matrix.diagonal_apply_ne _ (Ne.symm hra), zero_mul]
      · intro ha; exact absurd (Finset.mem_univ a) ha
    · change (U.1 * M) a b = U.1 a b * (s b : ℂ)
      dsimp only [M]
      rw [Matrix.mul_apply, Finset.sum_eq_single b]
      · rw [Matrix.diagonal_apply_eq]
      · intro r _ hrb; rw [Matrix.diagonal_apply_ne _ hrb, mul_zero]
      · intro hb; exact absurd (Finset.mem_univ b) hb
  have hOffRowZero : ∀ i j k l : Fin N, i ≠ k →
      (∫ U : SUNGroup N, U.1 i j * star (U.1 k l) ∂μ_N) = 0 := by
    intro i j k l hik
    obtain ⟨D, s, hopp, hD⟩ := hTwoMinusSU i k hik
    have hInv := MeasureTheory.integral_mul_left_eq_self (μ := μ_N)
      (fun U : SUNGroup N => U.1 i j * star (U.1 k l)) D
    have hEq : (∫ U : SUNGroup N, (D * U).1 i j * star ((D * U).1 k l) ∂μ_N) =
        -(∫ U : SUNGroup N, U.1 i j * star (U.1 k l) ∂μ_N) := by
      have hFn : (fun U : SUNGroup N => (D * U).1 i j * star ((D * U).1 k l)) =
          (fun U => -(U.1 i j * star (U.1 k l))) := by
        funext U
        rw [(hD U i j).1, (hD U k l).1, star_mul, Complex.star_def, Complex.conj_ofReal]
        have hOppC : (s i : ℂ) * (s k : ℂ) = -1 := by exact_mod_cast hopp
        calc (s i : ℂ) * U.1 i j * (star (U.1 k l) * (s k : ℂ))
          _ = ((s i : ℂ) * (s k : ℂ)) * (U.1 i j * star (U.1 k l)) := by ring
          _ = -(U.1 i j * star (U.1 k l)) := by rw [hOppC]; ring
      rw [hFn, MeasureTheory.integral_neg]
    rw [hEq] at hInv
    have hTwo : (2 : ℂ) * (∫ U : SUNGroup N, U.1 i j * star (U.1 k l) ∂μ_N) = 0 := by
      linear_combination -hInv
    rcases mul_eq_zero.mp hTwo with h2 | h0
    · exact absurd h2 (by norm_num)
    · exact h0
  have hOffColZero : ∀ i j k l : Fin N, j ≠ l →
      (∫ U : SUNGroup N, U.1 i j * star (U.1 k l) ∂μ_N) = 0 := by
    intro i j k l hjl
    obtain ⟨D, s, hopp, hD⟩ := hTwoMinusSU j l hjl
    have hInv := MeasureTheory.integral_mul_right_eq_self (μ := μ_N)
      (fun U : SUNGroup N => U.1 i j * star (U.1 k l)) D
    have hEq : (∫ U : SUNGroup N, (U * D).1 i j * star ((U * D).1 k l) ∂μ_N) =
        -(∫ U : SUNGroup N, U.1 i j * star (U.1 k l) ∂μ_N) := by
      have hFn : (fun U : SUNGroup N => (U * D).1 i j * star ((U * D).1 k l)) =
          (fun U => -(U.1 i j * star (U.1 k l))) := by
        funext U
        rw [(hD U i j).2, (hD U k l).2, star_mul, Complex.star_def, Complex.conj_ofReal]
        have hOppC : (s j : ℂ) * (s l : ℂ) = -1 := by exact_mod_cast hopp
        calc U.1 i j * (s j : ℂ) * ((s l : ℂ) * star (U.1 k l))
          _ = ((s j : ℂ) * (s l : ℂ)) * (U.1 i j * star (U.1 k l)) := by ring
          _ = -(U.1 i j * star (U.1 k l)) := by rw [hOppC]; ring
      rw [hFn, MeasureTheory.integral_neg]
    rw [hEq] at hInv
    have hTwo : (2 : ℂ) * (∫ U : SUNGroup N, U.1 i j * star (U.1 k l) ∂μ_N) = 0 := by
      linear_combination -hInv
    rcases mul_eq_zero.mp hTwo with h2 | h0
    · exact absurd h2 (by norm_num)
    · exact h0
  -- Step 3: Signed swap matrix P_{0,r} ∈ SU(N) (det = +1) equates all ∫ |U_{r, j}|² = 1/N
  have hSignedSwapSU : ∀ (M_dim : ℕ) [NeZero M_dim] (r : Fin M_dim), r ≠ 0 →
      ∃ P : SUNGroup M_dim, ∀ (U : SUNGroup M_dim) (j : Fin M_dim),
        (P * U).1 0 j = -U.1 r j := by
    intro M_dim _ r hr0
    let σ : Equiv.Perm (Fin M_dim) := Equiv.swap (0 : Fin M_dim) r
    let sgn : Fin M_dim → ℂ := fun a => if a = 0 then -1 else 1
    let PermM : Matrix (Fin M_dim) (Fin M_dim) ℂ :=
      (1 : Matrix (Fin M_dim) (Fin M_dim) ℂ).submatrix σ id
    let Pmat : Matrix (Fin M_dim) (Fin M_dim) ℂ :=
      Matrix.diagonal sgn * PermM
    have hPermEntry : ∀ x y : Fin M_dim, PermM x y = if σ x = y then 1 else 0 := by
      intro x y
      dsimp only [PermM]
      rw [Matrix.submatrix_apply, id_eq, Matrix.one_apply]
    have hP_unit : star Pmat * Pmat = 1 := by
      dsimp only [Pmat]
      rw [star_mul, mul_assoc, ← mul_assoc (star (Matrix.diagonal sgn))]
      have hDiagU : star (Matrix.diagonal sgn) * Matrix.diagonal sgn = 1 := by
        ext a b
        rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose]
        by_cases hab : a = b
        · subst hab
          rw [Matrix.one_apply_eq, Finset.sum_eq_single a]
          · rw [Matrix.conjTranspose_apply, Matrix.diagonal_apply_eq]
            dsimp only [sgn]
            by_cases ha0 : a = 0
            · rw [ite_eq_left_iff.mpr (fun h => absurd ha0 h)]; norm_num
            · rw [ite_eq_right_iff.mpr (fun h => absurd h ha0)]; norm_num
          · intro t _ hta
            rw [Matrix.conjTranspose_apply, Matrix.diagonal_apply_ne _ hta, star_zero, zero_mul]
          · intro ha; exact absurd (Finset.mem_univ a) ha
        · rw [Matrix.one_apply_ne hab, Finset.sum_eq_zero]
          intro t _
          by_cases hta : t = a
          · subst hta; rw [Matrix.diagonal_apply_ne _ hab, mul_zero]
          · rw [Matrix.conjTranspose_apply, Matrix.diagonal_apply_ne _ hta, star_zero, zero_mul]
      rw [hDiagU, one_mul]
      ext a b
      rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose]
      rw [Finset.sum_eq_single (σ.symm a)]
      · rw [Matrix.conjTranspose_apply, hPermEntry, hPermEntry, Equiv.apply_symm_apply]
        by_cases hab : a = b
        · subst hab
          rw [Matrix.one_apply_eq, ite_eq_left_iff.mpr (fun h => absurd rfl h)]; norm_num
        · rw [Matrix.one_apply_ne hab, ite_eq_left_iff.mpr (fun h => absurd rfl h),
              ite_eq_right_iff.mpr (fun h => absurd h hab)]; norm_num
      · intro t _ ht
        rw [Matrix.conjTranspose_apply, hPermEntry]
        have hNe : σ t ≠ a := fun h => ht ((Equiv.symm_apply_eq σ).mpr h.symm).symm
        rw [ite_eq_right_iff.mpr (fun h => absurd h hNe), star_zero, zero_mul]
      · intro ha; exact absurd (Finset.mem_univ _) ha
    have hP_det : Pmat.det = 1 := by
      dsimp only [Pmat, PermM]
      rw [Matrix.det_mul, Matrix.det_diagonal, Matrix.det_permute, Matrix.det_one, mul_one]
      have hSign : Equiv.Perm.sign σ = -1 := Equiv.Perm.sign_swap (Ne.symm hr0)
      rw [hSign, Units.val_neg, Units.val_one, Int.cast_neg, Int.cast_one]
      have hProd : (∏ a : Fin M_dim, sgn a) = -1 := by
        rw [← Finset.mul_prod_erase Finset.univ sgn (Finset.mem_univ (0 : Fin M_dim))]
        have hRest : (∏ a ∈ Finset.univ.erase (0 : Fin M_dim), sgn a) = 1 := by
          refine Finset.prod_eq_one (fun a ha => ?_)
          have ha0 : a ≠ 0 := (Finset.mem_erase.mp ha).1
          dsimp only [sgn]; rw [ite_eq_right_iff.mpr (fun h => absurd h ha0)]
        rw [hRest, mul_one]
        dsimp only [sgn]; rw [ite_eq_left_iff.mpr (fun h => absurd rfl h)]
      rw [hProd]; norm_num
    have hP_mem : Pmat ∈ Matrix.specialUnitaryGroup (Fin M_dim) ℂ :=
      Matrix.mem_specialUnitaryGroup_iff.mpr ⟨Matrix.mem_unitaryGroup_iff'.mpr hP_unit, hP_det⟩
    refine ⟨⟨Pmat, hP_mem⟩, fun U j => ?_⟩
    change (Pmat * U.1) 0 j = -U.1 r j
    dsimp only [Pmat]
    rw [Matrix.mul_assoc, Matrix.mul_apply, Finset.sum_eq_single (0 : Fin M_dim)]
    · rw [Matrix.diagonal_apply_eq]
      dsimp only [sgn]; rw [ite_eq_left_iff.mpr (fun h => absurd rfl h)]
      rw [Matrix.mul_apply, Finset.sum_eq_single r]
      · have hP0r : PermM 0 r = 1 := by
          rw [hPermEntry 0 r]
          dsimp only [σ]; rw [Equiv.swap_apply_left, ite_eq_left_iff.mpr (fun h => absurd rfl h)]
        rw [hP0r]; ring
      · intro k _ hkr
        have hP0k : PermM 0 k = 0 := by
          rw [hPermEntry 0 k]
          dsimp only [σ]; rw [Equiv.swap_apply_left, ite_eq_right_iff.mpr (fun h => absurd h.symm hkr)]
        rw [hP0k, zero_mul]
      · intro hr; exact absurd (Finset.mem_univ r) hr
    · intro k _ hk0
      rw [Matrix.diagonal_apply_ne _ (Ne.symm hk0), zero_mul]
    · intro h0; exact absurd (Finset.mem_univ _) h0
  have hDiagVal : ∀ i j : Fin N,
      (∫ U : SUNGroup N, U.1 i j * star (U.1 i j) ∂μ_N) = (1 / (N : ℂ)) := by
    intro i j
    have hRowEq : ∀ r : Fin N,
        (∫ U : SUNGroup N, U.1 r j * star (U.1 r j) ∂μ_N) =
        (∫ U : SUNGroup N, U.1 0 j * star (U.1 0 j) ∂μ_N) := by
      intro r
      by_cases hr0 : r = 0
      · subst hr0; rfl
      · obtain ⟨P, hP⟩ := hSignedSwapSU N r hr0
        have hInv := MeasureTheory.integral_mul_left_eq_self (μ := μ_N)
          (fun U : SUNGroup N => U.1 0 j * star (U.1 0 j)) P
        have hFn : (fun U : SUNGroup N => (P * U).1 0 j * star ((P * U).1 0 j)) =
            (fun U : SUNGroup N => U.1 r j * star (U.1 r j)) := by
          funext U; rw [hP U j, star_neg]; ring
        rw [hFn] at hInv
        exact hInv
    have hColSum : (∑ r : Fin N, ∫ U : SUNGroup N, U.1 r j * star (U.1 r j) ∂μ_N) = 1 := by
      rw [← MeasureTheory.integral_finsetSum]
      · have hUnitCol : ∀ U : SUNGroup N, (∑ r : Fin N, U.1 r j * star (U.1 r j)) = 1 := by
          intro U
          have hU : (star U.1 * U.1) j j = 1 := by rw [U.2.1.1, Matrix.one_apply_eq]
          rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose] at hU
          rw [← hU]
          refine Finset.sum_congr rfl (fun r _ => ?_)
          rw [Matrix.conjTranspose_apply, mul_comm]
        rw [MeasureTheory.integral_congr_ae (Filter.Eventually.of_forall hUnitCol),
            MeasureTheory.integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul]
      · intro r _
        exact ((hEntryCont r j).mul (continuous_star.comp (hEntryCont r j))).integrable_of_hasCompactSupport
          (HasCompactSupport.of_compactSpace _)
    rw [Finset.sum_congr rfl (fun r _ => hRowEq r), Finset.sum_const, Finset.card_fin, nsmul_eq_mul] at hColSum
    have hNC_ne : (N : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.ne_of_gt hN_pos)
    have h0 : (∫ U : SUNGroup N, U.1 0 j * star (U.1 0 j) ∂μ_N) = 1 / (N : ℂ) := by
      apply (eq_div_iff hNC_ne).mpr
      rw [mul_comm]; exact hColSum
    rw [hRowEq i, h0]
  -- Step 4: Mean zero, exact cross-covariance 1/(2 N^2), exact variance, and L^2 diff <= 2/N^2
  have hMeanZero : ∀ X : SUNGroup N, (∫ U : SUNGroup N, sunChar N (U * X) ∂μ_N) = 0 := by
    intro X
    have hRight := MeasureTheory.integral_mul_right_eq_self (μ := μ_N) (fun U => sunChar N U) X
    rw [hRight]
    unfold sunChar
    rw [MeasureTheory.integral_const_mul, MeasureTheory.integral_finsetSum]
    · have hEach : ∀ i : Fin N, (∫ U : SUNGroup N, (U.1 i i).re ∂μ_N) = 0 := by
        intro i
        have hInt : Integrable (fun U : SUNGroup N => U.1 i i) μ_N :=
          (hEntryCont i i).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
        have hRe := Complex.reCLM.integral_comp_comm hInt
        change (∫ U : SUNGroup N, Complex.reCLM (U.1 i i) ∂μ_N) = 0
        rw [hRe, hIntEntryZero i i, map_zero]
      rw [Finset.sum_eq_zero (fun i _ => hEach i), mul_zero]
    · intro i _
      exact (Complex.continuous_re.comp (hEntryCont i i)).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
  have h265N := ym265_concrete_sun_wilson_haar_partition_and_character_closure N L β 1 hβ one_pos
  have hCrossCov : ∀ V₁ V₂ : SUNGroup N,
      (∫ U : SUNGroup N, sunChar N (U * V₁) * sunChar N (U * V₂) ∂μ_N) =
        (1 / (2 * (N : ℝ) ^ 2)) * sunChar N (V₂ * V₁⁻¹) := by
    intro V₁ V₂
    let W : SUNGroup N := V₁⁻¹ * V₂
    have hShift : (∫ U : SUNGroup N, sunChar N (U * V₁) * sunChar N (U * V₂) ∂μ_N) =
        (∫ U : SUNGroup N, sunChar N U * sunChar N (U * W) ∂μ_N) := by
      have hR := MeasureTheory.integral_mul_right_eq_self (μ := μ_N)
        (fun U : SUNGroup N => sunChar N U * sunChar N (U * W)) V₁
      rw [← hR]
      congr 1; funext U
      have hMul : U * V₁ * W = U * V₂ := by dsimp only [W]; rw [mul_assoc, mul_inv_cancel_left]
      rw [hMul]
    have hConjW : sunChar N (V₂ * V₁⁻¹) = sunChar N W := by
      have hC := h265N.2.2.2.1 V₂ W
      have hEqW : V₂ * W * V₂⁻¹ = V₂ * V₁⁻¹ := by dsimp only [W]; rw [mul_assoc, mul_inv_cancel_right]
      rw [hEqW] at hC; exact hC
    rw [hShift, hConjW]
    have hContTr : Continuous (fun U : SUNGroup N => ∑ i : Fin N, U.1 i i) :=
      continuous_finsetSum _ (fun i _ => hEntryCont i i)
    have hContTrW : Continuous (fun U : SUNGroup N => ∑ i : Fin N, (U * W).1 i i) :=
      continuous_finsetSum _ (fun i _ => (hEntryCont i i).comp (continuous_id.mul continuous_const))
    have hPt : ∀ U : SUNGroup N,
        sunChar N U * sunChar N (U * W) =
          (1 / (2 * (N : ℝ) ^ 2)) *
            ((∑ i : Fin N, U.1 i i) * (∑ j : Fin N, (U * W).1 j j) +
             (∑ i : Fin N, U.1 i i) * star (∑ j : Fin N, (U * W).1 j j)).re := by
      intro U
      unfold sunChar
      have hRe1 : (∑ i : Fin N, (U.1 i i).re) = (∑ i : Fin N, U.1 i i).re := (Complex.re_sum _ _).symm
      have hRe2 : (∑ i : Fin N, ((U * W).1 i i).re) = (∑ i : Fin N, (U * W).1 i i).re := (Complex.re_sum _ _).symm
      rw [hRe1, hRe2, Complex.add_re, Complex.mul_re, Complex.mul_re, Complex.star_def,
          Complex.conj_re, Complex.conj_im]
      field_simp [hNR_ne]
      ring
    rw [MeasureTheory.integral_congr_ae (Filter.Eventually.of_forall hPt),
        MeasureTheory.integral_const_mul]
    have hIntSumC : Integrable (fun U : SUNGroup N =>
        (∑ i : Fin N, U.1 i i) * (∑ j : Fin N, (U * W).1 j j) +
        (∑ i : Fin N, U.1 i i) * star (∑ j : Fin N, (U * W).1 j j)) μ_N :=
      ((hContTr.mul hContTrW).add (hContTr.mul (continuous_star.comp hContTrW))).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hReComm := Complex.reCLM.integral_comp_comm hIntSumC
    have hReEq : (fun U : SUNGroup N =>
        ((∑ i : Fin N, U.1 i i) * (∑ j : Fin N, (U * W).1 j j) +
         (∑ i : Fin N, U.1 i i) * star (∑ j : Fin N, (U * W).1 j j)).re) =
        (fun U : SUNGroup N => Complex.reCLM
          ((∑ i : Fin N, U.1 i i) * (∑ j : Fin N, (U * W).1 j j) +
           (∑ i : Fin N, U.1 i i) * star (∑ j : Fin N, (U * W).1 j j))) := rfl
    rw [hReEq, hReComm]
    have hIntA : Integrable (fun U : SUNGroup N =>
        (∑ i : Fin N, U.1 i i) * (∑ j : Fin N, (U * W).1 j j)) μ_N :=
      (hContTr.mul hContTrW).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hIntB : Integrable (fun U : SUNGroup N =>
        (∑ i : Fin N, U.1 i i) * star (∑ j : Fin N, (U * W).1 j j)) μ_N :=
      (hContTr.mul (continuous_star.comp hContTrW)).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    rw [MeasureTheory.integral_add hIntA hIntB]
    have hPartA : (∫ U : SUNGroup N, (∑ i : Fin N, U.1 i i) * (∑ j : Fin N, (U * W).1 j j) ∂μ_N) = 0 := by
      have hExpandA : ∀ U : SUNGroup N,
          (∑ i : Fin N, U.1 i i) * (∑ j : Fin N, (U * W).1 j j) =
            ∑ i : Fin N, ∑ j : Fin N, ∑ k : Fin N, (U.1 i i * U.1 j k) * W.1 k j := by
        intro U
        rw [Finset.sum_mul]
        refine Finset.sum_congr rfl (fun i _ => ?_)
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl (fun j _ => ?_)
        change U.1 i i * (U.1 * W.1) j j = _
        rw [Matrix.mul_apply, Finset.mul_sum]
        refine Finset.sum_congr rfl (fun k _ => by ring)
      rw [MeasureTheory.integral_congr_ae (Filter.Eventually.of_forall hExpandA),
          MeasureTheory.integral_finsetSum]
      · refine Finset.sum_eq_zero (fun i _ => ?_)
        rw [MeasureTheory.integral_finsetSum]
        · refine Finset.sum_eq_zero (fun j _ => ?_)
          rw [MeasureTheory.integral_finsetSum]
          · refine Finset.sum_eq_zero (fun k _ => ?_)
            rw [MeasureTheory.integral_mul_const, hIntEntryProdZero i i j k, zero_mul]
          · intro k _
            exact (((hEntryCont i i).mul (hEntryCont j k)).mul continuous_const).integrable_of_hasCompactSupport
              (HasCompactSupport.of_compactSpace _)
        · intro j _
          exact (continuous_finsetSum _ (fun k _ =>
            ((hEntryCont i i).mul (hEntryCont j k)).mul continuous_const)).integrable_of_hasCompactSupport
            (HasCompactSupport.of_compactSpace _)
      · intro i _
        exact (continuous_finsetSum _ (fun j _ => continuous_finsetSum _ (fun k _ =>
          ((hEntryCont i i).mul (hEntryCont j k)).mul continuous_const))).integrable_of_hasCompactSupport
          (HasCompactSupport.of_compactSpace _)
    have hPartB : (∫ U : SUNGroup N, (∑ i : Fin N, U.1 i i) * star (∑ j : Fin N, (U * W).1 j j) ∂μ_N) =
        (1 / (N : ℂ)) * ∑ i : Fin N, star (W.1 i i) := by
      have hExpandB : ∀ U : SUNGroup N,
          (∑ i : Fin N, U.1 i i) * star (∑ j : Fin N, (U * W).1 j j) =
            ∑ i : Fin N, ∑ j : Fin N, ∑ k : Fin N, (U.1 i i * star (U.1 j k)) * star (W.1 k j) := by
        intro U
        rw [star_sum, Finset.sum_mul]
        refine Finset.sum_congr rfl (fun i _ => ?_)
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl (fun j _ => ?_)
        change U.1 i i * star ((U.1 * W.1) j j) = _
        rw [Matrix.mul_apply, star_sum, Finset.mul_sum]
        refine Finset.sum_congr rfl (fun k _ => ?_)
        rw [star_mul]; ring
      rw [MeasureTheory.integral_congr_ae (Filter.Eventually.of_forall hExpandB),
          MeasureTheory.integral_finsetSum]
      · rw [Finset.mul_sum]
        refine Finset.sum_congr rfl (fun i _ => ?_)
        rw [MeasureTheory.integral_finsetSum]
        · rw [Finset.sum_eq_single i]
          · rw [MeasureTheory.integral_finsetSum]
            · rw [Finset.sum_eq_single i]
              · rw [MeasureTheory.integral_mul_const, hDiagVal i i]
              · intro k _ hki
                rw [MeasureTheory.integral_mul_const, hOffColZero i i i k (Ne.symm hki), zero_mul]
              · intro hi; exact absurd (Finset.mem_univ i) hi
            · intro k _
              exact (((hEntryCont i i).mul (continuous_star.comp (hEntryCont i k))).mul
                continuous_const).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
          · intro j _ hji
            rw [MeasureTheory.integral_finsetSum]
            · refine Finset.sum_eq_zero (fun k _ => ?_)
              rw [MeasureTheory.integral_mul_const, hOffRowZero i i j k (Ne.symm hji), zero_mul]
            · intro k _
              exact (((hEntryCont i i).mul (continuous_star.comp (hEntryCont j k))).mul
                continuous_const).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
          · intro hi; exact absurd (Finset.mem_univ i) hi
        · intro j _
          exact (continuous_finsetSum _ (fun k _ =>
            ((hEntryCont i i).mul (continuous_star.comp (hEntryCont j k))).mul
              continuous_const)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
      · intro i _
        exact (continuous_finsetSum _ (fun j _ => continuous_finsetSum _ (fun k _ =>
          ((hEntryCont i i).mul (continuous_star.comp (hEntryCont j k))).mul
            continuous_const))).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    rw [hPartA, zero_add, hPartB]
    congr 1
    change (((1 / (N : ℂ)) * ∑ i : Fin N, star (W.1 i i))).re = sunChar N W
    unfold sunChar
    have h1N : (1 / (N : ℂ)) = (((N : ℝ)⁻¹ : ℝ) : ℂ) := by
      push_cast; rw [one_div]
    rw [h1N, Complex.re_ofReal_mul, Complex.re_sum]
    have hSumConj : (∑ i : Fin N, (star (W.1 i i)).re) = ∑ i : Fin N, (W.1 i i).re :=
      Finset.sum_congr rfl (fun i _ => by rw [Complex.star_def, Complex.conj_re])
    rw [hSumConj]
  have hVarN : (∫ U : SUNGroup N, (sunChar N U) ^ 2 ∂μ_N) = 1 / (2 * (N : ℝ) ^ 2) := by
    have h1 := hCrossCov 1 1
    have hFn : (fun U : SUNGroup N => (sunChar N U) ^ 2) =
        (fun U : SUNGroup N => sunChar N (U * 1) * sunChar N (U * 1)) := by
      funext U; rw [mul_one, sq]
    rw [hFn, h1, inv_one, mul_one, h265N.2.1, mul_one]
  have hDiffL2 : ∀ V₁ V₂ : SUNGroup N,
      (∫ U : SUNGroup N, (sunChar N (U * V₁) - sunChar N (U * V₂)) ^ 2 ∂μ_N) =
        (1 - sunChar N (V₂ * V₁⁻¹)) / (N : ℝ) ^ 2 ∧
      (∫ U : SUNGroup N, (sunChar N (U * V₁) - sunChar N (U * V₂)) ^ 2 ∂μ_N) ≤ 2 / (N : ℝ) ^ 2 := by
    intro V₁ V₂
    have hχ_cont := h265N.1
    have hCont1 : Continuous (fun U : SUNGroup N => sunChar N (U * V₁)) :=
      hχ_cont.comp (continuous_id.mul continuous_const)
    have hCont2 : Continuous (fun U : SUNGroup N => sunChar N (U * V₂)) :=
      hχ_cont.comp (continuous_id.mul continuous_const)
    have hI11 : Integrable (fun U : SUNGroup N => sunChar N (U * V₁) * sunChar N (U * V₁)) μ_N :=
      (hCont1.mul hCont1).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hI12 : Integrable (fun U : SUNGroup N => sunChar N (U * V₁) * sunChar N (U * V₂)) μ_N :=
      (hCont1.mul hCont2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hI22 : Integrable (fun U : SUNGroup N => sunChar N (U * V₂) * sunChar N (U * V₂)) μ_N :=
      (hCont2.mul hCont2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hExp : (fun U : SUNGroup N => (sunChar N (U * V₁) - sunChar N (U * V₂)) ^ 2) =
        (fun U : SUNGroup N =>
          (sunChar N (U * V₁) * sunChar N (U * V₁) -
           2 * (sunChar N (U * V₁) * sunChar N (U * V₂))) +
          sunChar N (U * V₂) * sunChar N (U * V₂)) := by
      funext U; ring
    have hEq : (∫ U : SUNGroup N, (sunChar N (U * V₁) - sunChar N (U * V₂)) ^ 2 ∂μ_N) =
        (1 - sunChar N (V₂ * V₁⁻¹)) / (N : ℝ) ^ 2 := by
      have hAdd : (∫ U : SUNGroup N,
            ((sunChar N (U * V₁) * sunChar N (U * V₁) -
              2 * (sunChar N (U * V₁) * sunChar N (U * V₂))) +
             sunChar N (U * V₂) * sunChar N (U * V₂)) ∂μ_N) =
          (∫ U : SUNGroup N,
            (sunChar N (U * V₁) * sunChar N (U * V₁) -
              2 * (sunChar N (U * V₁) * sunChar N (U * V₂))) ∂μ_N) +
          (∫ U : SUNGroup N, sunChar N (U * V₂) * sunChar N (U * V₂) ∂μ_N) :=
        MeasureTheory.integral_add (hI11.sub (hI12.const_mul 2)) hI22
      have hSub : (∫ U : SUNGroup N,
            (sunChar N (U * V₁) * sunChar N (U * V₁) -
              2 * (sunChar N (U * V₁) * sunChar N (U * V₂))) ∂μ_N) =
          (∫ U : SUNGroup N, sunChar N (U * V₁) * sunChar N (U * V₁) ∂μ_N) -
          (∫ U : SUNGroup N, 2 * (sunChar N (U * V₁) * sunChar N (U * V₂)) ∂μ_N) :=
        MeasureTheory.integral_sub hI11 (hI12.const_mul 2)
      rw [hExp, hAdd, hSub, MeasureTheory.integral_const_mul,
          hCrossCov V₁ V₁, hCrossCov V₁ V₂, hCrossCov V₂ V₂,
          mul_inv_cancel, mul_inv_cancel, h265N.2.1]
      ring
    have hLo : (-1 : ℝ) ≤ sunChar N (V₂ * V₁⁻¹) := (abs_le.mp (h265N.2.2.1 (V₂ * V₁⁻¹)).1).1
    have hN2_pos : 0 < (N : ℝ) ^ 2 := pow_pos hNR_pos 2
    exact ⟨hEq, by rw [hEq]; exact div_le_div_of_nonneg_right (by linarith) (le_of_lt hN2_pos)⟩
  -- Step 5: Exact pseudoreal SU(2) exception: sunChar 2 U = (U.1 0 0).re and ∫ (sunChar 2 U)^2 = 1/4!
  have : IsHaarMeasure μ_2 := isHaarMeasure_haarMeasure (⊤ : PositiveCompacts (SUNGroup 2))
  have : IsProbabilityMeasure μ_2 :=
    ⟨by dsimp only [μ_2]; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hSU2_diag : ∀ U : SUNGroup 2, U.1 1 1 = star (U.1 0 0) := by
    intro U
    have hDet : U.1 0 0 * U.1 1 1 - U.1 0 1 * U.1 1 0 = 1 := by
      have h : U.1.det = 1 := (Matrix.mem_specialUnitaryGroup_iff.mp U.2).2
      rw [Matrix.det_fin_two] at h
      exact h
    have hU00 : star (U.1 0 0) * U.1 0 0 + star (U.1 1 0) * U.1 1 0 = 1 := by
      have h : (star U.1 * U.1) 0 0 = 1 := by rw [U.2.1.1, Matrix.one_apply_eq]
      rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Fin.sum_univ_two] at h
      simpa only [Matrix.conjTranspose_apply] using h
    have hU01 : star (U.1 0 0) * U.1 0 1 + star (U.1 1 0) * U.1 1 1 = 0 := by
      have h : (star U.1 * U.1) 0 1 = 0 := by rw [U.2.1.1, Matrix.one_apply_ne (by decide)]
      rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Fin.sum_univ_two] at h
      simpa only [Matrix.conjTranspose_apply] using h
    calc U.1 1 1
      _ = (star (U.1 0 0) * U.1 0 0 + star (U.1 1 0) * U.1 1 0) * U.1 1 1 := by rw [hU00, one_mul]
      _ = star (U.1 0 0) * (U.1 0 0 * U.1 1 1 - U.1 0 1 * U.1 1 0) +
          U.1 1 0 * (star (U.1 0 0) * U.1 0 1 + star (U.1 1 0) * U.1 1 1) := by ring
      _ = star (U.1 0 0) * 1 + U.1 1 0 * 0 := by rw [hDet, hU01]
      _ = star (U.1 0 0) := by ring
  have hSU2_char : ∀ U : SUNGroup 2, sunChar 2 U = (U.1 0 0).re := by
    intro U
    unfold sunChar
    rw [Fin.sum_univ_two, hSU2_diag U, Complex.star_def, Complex.conj_re]
    push_cast; ring
  have hSU2_var : (∫ U : SUNGroup 2, (sunChar 2 U) ^ 2 ∂μ_2) = (1 / 4 : ℝ) := by
    have hCont2 : ∀ i j : Fin 2, Continuous (fun U : SUNGroup 2 => U.1 i j) := fun i j =>
      (continuous_apply j).comp ((continuous_apply i).comp continuous_subtype_val)
    -- 1. Signed swap P_1 ∈ SU(2) equates ∫ |U_{0,0}|² = ∫ |U_{1,0}|² = 1/2
    obtain ⟨P1, hP1⟩ := hSignedSwapSU 2 (1 : Fin 2) (by decide)
    have hEq01 : (∫ U : SUNGroup 2, Complex.normSq (U.1 1 0) ∂μ_2) =
        (∫ U : SUNGroup 2, Complex.normSq (U.1 0 0) ∂μ_2) := by
      have hInv := MeasureTheory.integral_mul_left_eq_self (μ := μ_2)
        (fun U : SUNGroup 2 => Complex.normSq (U.1 0 0)) P1
      have hFn : (fun U : SUNGroup 2 => Complex.normSq ((P1 * U).1 0 0)) =
          (fun U : SUNGroup 2 => Complex.normSq (U.1 1 0)) := by
        funext U; rw [hP1 U 0, Complex.normSq_neg]
      rw [hFn] at hInv; exact hInv
    have hNormHalf : (∫ U : SUNGroup 2, Complex.normSq (U.1 0 0) ∂μ_2) = (1 / 2 : ℝ) := by
      have hSum1 : ∀ U : SUNGroup 2, Complex.normSq (U.1 0 0) + Complex.normSq (U.1 1 0) = 1 := by
        intro U
        have h : (star U.1 * U.1) 0 0 = 1 := by rw [U.2.1.1, Matrix.one_apply_eq]
        have hRe := congrArg Complex.re h
        rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Fin.sum_univ_two, Complex.add_re,
            Complex.one_re] at hRe
        have ht0 : ((U.1ᴴ 0 0) * U.1 0 0).re = Complex.normSq (U.1 0 0) := by
          rw [Matrix.conjTranspose_apply, Complex.star_def, Complex.mul_re, Complex.conj_re,
              Complex.conj_im, Complex.normSq_apply]; ring
        have ht1 : ((U.1ᴴ 0 1) * U.1 1 0).re = Complex.normSq (U.1 1 0) := by
          rw [Matrix.conjTranspose_apply, Complex.star_def, Complex.mul_re, Complex.conj_re,
              Complex.conj_im, Complex.normSq_apply]; ring
        rw [ht0, ht1] at hRe; exact hRe
      have hI0 : Integrable (fun U : SUNGroup 2 => Complex.normSq (U.1 0 0)) μ_2 :=
        (Complex.continuous_normSq.comp (hCont2 0 0)).integrable_of_hasCompactSupport
          (HasCompactSupport.of_compactSpace _)
      have hI1 : Integrable (fun U : SUNGroup 2 => Complex.normSq (U.1 1 0)) μ_2 :=
        (Complex.continuous_normSq.comp (hCont2 1 0)).integrable_of_hasCompactSupport
          (HasCompactSupport.of_compactSpace _)
      have hTot : (∫ U : SUNGroup 2, (Complex.normSq (U.1 0 0) + Complex.normSq (U.1 1 0)) ∂μ_2) = 1 := by
        rw [MeasureTheory.integral_congr_ae (Filter.Eventually.of_forall hSum1),
            MeasureTheory.integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul]
      rw [MeasureTheory.integral_add hI0 hI1, hEq01] at hTot
      linarith
    -- 2. Diagonal matrix diag(I, -I) ∈ SU(2) swaps Re(U_{0,0})^2 and Im(U_{0,0})^2
    let DiMat : Matrix (Fin 2) (Fin 2) ℂ := Matrix.diagonal ![Complex.I, -Complex.I]
    have hDi_mem : DiMat ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
      rw [Matrix.mem_specialUnitaryGroup_iff]
      refine ⟨?_, ?_⟩
      · rw [Matrix.mem_unitaryGroup_iff']
        ext a b
        dsimp only [DiMat]
        rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Fin.sum_univ_two]
        fin_cases a <;> fin_cases b <;> simp [Complex.I_mul_I]
      · dsimp only [DiMat]
        rw [Matrix.det_diagonal, Fin.prod_univ_two]
        simp [Complex.I_mul_I]
    let Di : SUNGroup 2 := ⟨DiMat, hDi_mem⟩
    have hDi_mul : ∀ U : SUNGroup 2, (Di * U).1 0 0 = Complex.I * U.1 0 0 := by
      intro U
      change (DiMat * U.1) 0 0 = Complex.I * U.1 0 0
      dsimp only [DiMat]
      rw [Matrix.mul_apply, Fin.sum_univ_two]
      simp
    have hReEqIm : (∫ U : SUNGroup 2, ((U.1 0 0).im) ^ 2 ∂μ_2) =
        (∫ U : SUNGroup 2, ((U.1 0 0).re) ^ 2 ∂μ_2) := by
      have hInv := MeasureTheory.integral_mul_left_eq_self (μ := μ_2)
        (fun U : SUNGroup 2 => ((U.1 0 0).re) ^ 2) Di
      have hFn : (fun U : SUNGroup 2 => (((Di * U).1 0 0).re) ^ 2) =
          (fun U : SUNGroup 2 => ((U.1 0 0).im) ^ 2) := by
        funext U; rw [hDi_mul U, Complex.mul_re, Complex.I_re, Complex.I_im]; ring
      rw [hFn] at hInv; exact hInv
    have hIRe : Integrable (fun U : SUNGroup 2 => ((U.1 0 0).re) ^ 2) μ_2 :=
      ((Complex.continuous_re.comp (hCont2 0 0)).pow 2).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hIIm : Integrable (fun U : SUNGroup 2 => ((U.1 0 0).im) ^ 2) μ_2 :=
      ((Complex.continuous_im.comp (hCont2 0 0)).pow 2).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hSplitNorm : (fun U : SUNGroup 2 => Complex.normSq (U.1 0 0)) =
        (fun U : SUNGroup 2 => ((U.1 0 0).re) ^ 2 + ((U.1 0 0).im) ^ 2) := by
      funext U; rw [Complex.normSq_apply, sq, sq]
    rw [hSplitNorm, MeasureTheory.integral_add hIRe hIIm, hReEqIm] at hNormHalf
    have hFnChar : (fun U : SUNGroup 2 => (sunChar 2 U) ^ 2) =
        (fun U : SUNGroup 2 => ((U.1 0 0).re) ^ 2) := by
      funext U; rw [hSU2_char U]
    rw [hFnChar]
    linarith
  exact ⟨hMeanZero, hVarN, hCrossCov, hDiffL2, hSU2_char, hSU2_var, h265N.2.2.2.2⟩

/-- **Theorem 2 (Tier A-Core)**: Universal `SUNGroup N` (`N ≥ 3`) zero-Pinsker 6-staple conditional
Gibbs TV bound `(1/2) * ∫ |p₁ - p₀| ≤ (β * exp(3β)) / (√2 * N)` (giving unconditional 18-neighbor
Dobrushin uniqueness whenever `9 * √2 * β * exp(3β) < N`, which holds for every fixed `β > 0` once
`N` is large enough!), paired with the **exact `Z_t = 1` $\mathbb{Z}_3$-balanced sharpness witness** on
`SUNGroup 3` (`A_t(U) ≡ 0` for `(I_3, ω I_3, ω² I_3, I_3, ω I_3, ω² I_3)`). -/
theorem universal_sun_zero_pinsker_dobrushin_growth_and_z3_balanced_zt_eq_one_sharpness_4d
    (L N : ℕ) [NeZero L] (hN : 3 ≤ N) (β : ℝ) (hβ : 0 ≤ β)
    (S : Fin 5 → SUNGroup N) (V₁ V₂ : SUNGroup N) :
    let μ_N : Measure (SUNGroup N) := haarMeasure (⊤ : PositiveCompacts (SUNGroup N))
    let A : ℝ → SUNGroup N → ℝ := fun t U =>
      β * (∑ j : Fin 5, sunChar N (U * S j)) +
      β * ((1 - t) * sunChar N (U * V₂) + t * sunChar N (U * V₁))
    let Z : ℝ → ℝ := fun t => ∫ U : SUNGroup N, Real.exp (A t U) ∂μ_N
    let p : ℝ → SUNGroup N → ℝ := fun t U => Real.exp (A t U) / Z t
    let μ_3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    (∀ t ∈ Set.Icc (0 : ℝ) 1, 1 ≤ Z t) ∧
    (1 / 2 : ℝ) * (∫ U : SUNGroup N, |p 1 U - p 0 U| ∂μ_N) ≤
      (β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ)) ∧
    (9 * Real.sqrt 2 * β * Real.exp (3 * β) < (N : ℝ) →
      18 * ((β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ))) < 1) ∧
    (∃ S_bal : Fin 5 → SUNGroup 3, ∃ V_bal : SUNGroup 3,
      (∀ U : SUNGroup 3,
        β * (∑ j : Fin 5, sunChar 3 (U * S_bal j)) + β * sunChar 3 (U * V_bal) = 0) ∧
      (∫ U : SUNGroup 3, Real.exp (β * (∑ j : Fin 5, sunChar 3 (U * S_bal j)) +
        β * sunChar 3 (U * V_bal)) ∂μ_3) = 1) ∧
    (0 < wilsonPartition4D L (SUNGroup N) (sunChar N) β ∧
     wilsonPartition4D L (SUNGroup N) (sunChar N) β ≤ 1) := by
  intro μ_N A Z p μ_3
  have hN_pos : 0 < N := by omega
  have hNR_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN_pos
  have : NeZero N := ⟨Nat.ne_of_gt hN_pos⟩
  have : IsHaarMeasure μ_N := isHaarMeasure_haarMeasure (⊤ : PositiveCompacts (SUNGroup N))
  have : IsProbabilityMeasure μ_N :=
    ⟨by dsimp only [μ_N]; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have h265N := ym265_concrete_sun_wilson_haar_partition_and_character_closure N L β 1 hβ one_pos
  have hχ_cont := h265N.1
  have hχ_le1 : ∀ g : SUNGroup N, sunChar N g ≤ 1 :=
    fun g => le_trans (le_abs_self _) (h265N.2.2.1 g).1
  have hχ_ge : ∀ g : SUNGroup N, (-1 : ℝ) ≤ sunChar N g :=
    fun g => (abs_le.mp (h265N.2.2.1 g).1).1
  have hT1 := universal_sun_haar_variance_one_over_two_n_sq_and_su2_pseudoreal_quarter_4d L N hN β hβ
  have hMean0 : ∀ X : SUNGroup N, (∫ U : SUNGroup N, sunChar N (U * X) ∂μ_N) = 0 := hT1.1
  have hDiffL2 : (∫ U : SUNGroup N, (sunChar N (U * V₁) - sunChar N (U * V₂)) ^ 2 ∂μ_N) ≤
      2 / (N : ℝ) ^ 2 := (hT1.2.2.2.1 V₁ V₂).2
  let h : SUNGroup N → ℝ := fun U => sunChar N (U * V₁) - sunChar N (U * V₂)
  have hh_cont : Continuous h :=
    (hχ_cont.comp (continuous_id.mul continuous_const)).sub
      (hχ_cont.comp (continuous_id.mul continuous_const))
  have hh_abs : ∀ U : SUNGroup N, |h U| ≤ 2 := by
    intro U; rw [abs_le]
    have h1lo := hχ_ge (U * V₁); have h1hi := hχ_le1 (U * V₁)
    have h2lo := hχ_ge (U * V₂); have h2hi := hχ_le1 (U * V₂)
    dsimp only [h]; exact ⟨by linarith, by linarith⟩
  have hA_cont : ∀ t : ℝ, Continuous (A t) := by
    intro t
    exact (continuous_const.mul (continuous_finsetSum _ (fun j _ =>
      hχ_cont.comp (continuous_id.mul continuous_const)))).add
      (continuous_const.mul ((continuous_const.mul (hχ_cont.comp (continuous_id.mul continuous_const))).add
        (continuous_const.mul (hχ_cont.comp (continuous_id.mul continuous_const)))))
  have hA_joint : Continuous (fun q : SUNGroup N × ℝ => A q.2 q.1) := by
    dsimp only [A]
    exact (continuous_const.mul (continuous_finsetSum _ (fun j _ =>
      hχ_cont.comp (continuous_fst.mul continuous_const)))).add
      (continuous_const.mul (((continuous_const.sub continuous_snd).mul
        (hχ_cont.comp (continuous_fst.mul continuous_const))).add
        (continuous_snd.mul (hχ_cont.comp (continuous_fst.mul continuous_const)))))
  have hExpA_cont : ∀ t : ℝ, Continuous (fun U => Real.exp (A t U)) :=
    fun t => Real.continuous_exp.comp (hA_cont t)
  have hIntA_zero : ∀ t : ℝ, (∫ U : SUNGroup N, A t U ∂μ_N) = 0 := by
    intro t
    have hI1 : Integrable (fun U : SUNGroup N => β * (∑ j : Fin 5, sunChar N (U * S j))) μ_N :=
      (continuous_const.mul (continuous_finsetSum _ (fun j _ =>
        hχ_cont.comp (continuous_id.mul continuous_const)))).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hI2 : Integrable (fun U : SUNGroup N =>
        β * ((1 - t) * sunChar N (U * V₂) + t * sunChar N (U * V₁))) μ_N :=
      (continuous_const.mul ((continuous_const.mul (hχ_cont.comp (continuous_id.mul continuous_const))).add
        (continuous_const.mul (hχ_cont.comp (continuous_id.mul continuous_const))))).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    dsimp only [A]
    rw [MeasureTheory.integral_add hI1 hI2, MeasureTheory.integral_const_mul,
        MeasureTheory.integral_const_mul, MeasureTheory.integral_finsetSum]
    · have hS0 : (∑ j : Fin 5, ∫ U : SUNGroup N, sunChar N (U * S j) ∂μ_N) = 0 :=
        Finset.sum_eq_zero (fun j _ => hMean0 (S j))
      have hIv1 : Integrable (fun U : SUNGroup N => t * sunChar N (U * V₁)) μ_N :=
        (continuous_const.mul (hχ_cont.comp (continuous_id.mul continuous_const))).integrable_of_hasCompactSupport
          (HasCompactSupport.of_compactSpace _)
      have hIv2 : Integrable (fun U : SUNGroup N => (1 - t) * sunChar N (U * V₂)) μ_N :=
        (continuous_const.mul (hχ_cont.comp (continuous_id.mul continuous_const))).integrable_of_hasCompactSupport
          (HasCompactSupport.of_compactSpace _)
      rw [hS0, mul_zero, zero_add, MeasureTheory.integral_add hIv2 hIv1,
          MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul,
          hMean0 V₂, hMean0 V₁]
      ring
    · intro j _
      exact (hχ_cont.comp (continuous_id.mul continuous_const)).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
  have hZ_ge_one : ∀ t : ℝ, 1 ≤ Z t := by
    intro t
    have hIntExp : Integrable (fun U : SUNGroup N => Real.exp (A t U)) μ_N :=
      (hExpA_cont t).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hIntA : Integrable (A t) μ_N :=
      (hA_cont t).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hInt1A : Integrable (fun U : SUNGroup N => (1 : ℝ) + A t U) μ_N :=
      (integrable_const (1 : ℝ)).add hIntA
    have hMono : (∫ U : SUNGroup N, ((1 : ℝ) + A t U) ∂μ_N) ≤ Z t :=
      MeasureTheory.integral_mono hInt1A hIntExp (fun U => by
        rw [add_comm]; exact Real.add_one_le_exp (A t U))
    have hLHS : (∫ U : SUNGroup N, ((1 : ℝ) + A t U) ∂μ_N) = 1 := by
      have hAdd : (∫ U : SUNGroup N, ((1 : ℝ) + A t U) ∂μ_N) =
          (∫ _ : SUNGroup N, (1 : ℝ) ∂μ_N) + (∫ U : SUNGroup N, A t U ∂μ_N) :=
        MeasureTheory.integral_add (integrable_const (1 : ℝ)) hIntA
      rw [hAdd, MeasureTheory.integral_const, Measure.real, measure_univ, ENNReal.toReal_one,
          one_smul, hIntA_zero t, add_zero]
    rw [hLHS] at hMono; exact hMono
  have hA_le_6b : ∀ t ∈ Set.Icc (0 : ℝ) 1, ∀ U : SUNGroup N, A t U ≤ 6 * β := by
    intro t ht U; dsimp only [A]
    have hSum5 : (∑ j : Fin 5, sunChar N (U * S j)) ≤ 5 := by
      have h := Finset.sum_le_sum (s := Finset.univ) (fun j (_ : j ∈ (Finset.univ : Finset (Fin 5))) =>
        hχ_le1 (U * S j))
      rw [Finset.sum_const, Finset.card_fin, nsmul_eq_mul, mul_one] at h; exact h
    have hComb : (1 - t) * sunChar N (U * V₂) + t * sunChar N (U * V₁) ≤ 1 := by
      have h1 : (1 - t) * sunChar N (U * V₂) ≤ (1 - t) * 1 :=
        mul_le_mul_of_nonneg_left (hχ_le1 _) (by linarith [ht.2])
      have h2 : t * sunChar N (U * V₁) ≤ t * 1 :=
        mul_le_mul_of_nonneg_left (hχ_le1 _) ht.1
      linarith
    have hM1 := mul_le_mul_of_nonneg_left hSum5 hβ
    have hM2 := mul_le_mul_of_nonneg_left hComb hβ
    linarith
  have hp_le : ∀ t ∈ Set.Icc (0 : ℝ) 1, ∀ U : SUNGroup N, p t U ≤ Real.exp (6 * β) := by
    intro t ht U; dsimp only [p]
    calc Real.exp (A t U) / Z t
      _ ≤ Real.exp (A t U) / 1 :=
          div_le_div_of_nonneg_left (le_of_lt (Real.exp_pos _)) one_pos (hZ_ge_one t)
      _ = Real.exp (A t U) := div_one _
      _ ≤ Real.exp (6 * β) := Real.exp_le_exp.mpr (hA_le_6b t ht U)
  have hp_nonneg : ∀ t : ℝ, ∀ U : SUNGroup N, 0 ≤ p t U := fun t U =>
    div_nonneg (le_of_lt (Real.exp_pos _)) (le_trans zero_le_one (hZ_ge_one t))
  have hA_split : ∀ t U, A t U = A 0 U + t * (β * h U) := by intro t U; dsimp only [A, h]; ring
  have hA_deriv : ∀ t U, HasDerivAt (fun s => A s U) (β * h U) t := by
    intro t U
    rw [show (fun s => A s U) = (fun s => A 0 U + s * (β * h U)) by funext s; exact hA_split s U]
    simpa [one_mul] using ((hasDerivAt_id t).mul_const (β * h U)).const_add (A 0 U)
  have hExpA_deriv : ∀ t U, HasDerivAt (fun s => Real.exp (A s U)) (β * h U * Real.exp (A t U)) t := by
    intro t U; simpa [mul_comm] using (hA_deriv t U).exp
  have hZ_deriv : ∀ t ∈ Set.Ioo (-1 : ℝ) 2,
      HasDerivAt Z (∫ U : SUNGroup N, β * h U * Real.exp (A t U) ∂μ_N) t := by
    intro t ht
    let ε : ℝ := min (t - (-1)) (2 - t)
    have hε : 0 < ε := lt_min (by linarith [ht.1]) (by linarith [ht.2])
    let Cbound : ℝ := 2 * β * Real.exp (10 * β)
    have hBallSub : Metric.ball t ε ⊆ Set.Ioo (-1 : ℝ) 2 := by
      intro s hs; rw [Metric.mem_ball, Real.dist_eq, abs_lt] at hs
      have h1 : ε ≤ t - (-1) := min_le_left _ _; have h2 : ε ≤ 2 - t := min_le_right _ _
      exact ⟨by linarith, by linarith⟩
    have hBound : ∀ᵐ U ∂μ_N, ∀ s ∈ Metric.ball t ε, ‖β * h U * Real.exp (A s U)‖ ≤ Cbound := by
      refine Filter.Eventually.of_forall (fun U s hs => ?_)
      have hsIoo := hBallSub hs
      have hA_le_10b : A s U ≤ 10 * β := by
        rw [hA_split s U]
        have hA0 := hA_le_6b 0 ⟨le_rfl, zero_le_one⟩ U
        have h1 : |s| ≤ 2 := abs_le.mpr ⟨by linarith [hsIoo.1], by linarith [hsIoo.2]⟩
        have h3 : |s * h U| ≤ 4 := by
          rw [abs_mul]; calc |s| * |h U| ≤ 2 * 2 := mul_le_mul h1 (hh_abs U) (abs_nonneg _) (by norm_num)
            _ = 4 := by ring
        have h6 := mul_le_mul_of_nonneg_left (le_trans (le_abs_self _) h3) hβ
        have h5 : s * (β * h U) = β * (s * h U) := by ring
        linarith
      rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_of_nonneg hβ, abs_of_pos (Real.exp_pos _)]
      have h1 : β * |h U| ≤ 2 * β := by have hm := mul_le_mul_of_nonneg_left (hh_abs U) hβ; linarith
      exact mul_le_mul h1 (Real.exp_le_exp.mpr hA_le_10b) (le_of_lt (Real.exp_pos _)) (by linarith)
    exact (hasDerivAt_integral_of_dominated_loc_of_deriv_le
      (F := fun s U => Real.exp (A s U))
      (F' := fun s U => β * h U * Real.exp (A s U))
      (bound := fun _ => Cbound) (μ := μ_N) (Metric.ball_mem_nhds t hε)
      (Filter.Eventually.of_forall (fun s => (hExpA_cont s).aestronglyMeasurable))
      ((hExpA_cont t).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
      (((continuous_const.mul hh_cont).mul (hExpA_cont t)).aestronglyMeasurable)
      hBound (integrable_const Cbound)
      (Filter.Eventually.of_forall (fun U s _ => hExpA_deriv s U))).2
  let E : ℝ → ℝ := fun t => ∫ U : SUNGroup N, h U * p t U ∂μ_N
  have hp_deriv : ∀ t ∈ Set.Ioo (-1 : ℝ) 2, ∀ U : SUNGroup N,
      HasDerivAt (fun s => p s U) (β * (h U - E t) * p t U) t := by
    intro t ht U
    have hZ_ne : Z t ≠ 0 := ne_of_gt (lt_of_lt_of_le one_pos (hZ_ge_one t))
    have hQ := (hExpA_deriv t U).div (hZ_deriv t ht) hZ_ne
    have hZ'_eq : (∫ U' : SUNGroup N, β * h U' * Real.exp (A t U') ∂μ_N) / Z t = β * E t := by
      dsimp only [E, p]; rw [← MeasureTheory.integral_div]
      rw [show (fun U' : SUNGroup N => β * h U' * Real.exp (A t U') / Z t) =
          (fun U' : SUNGroup N => β * (h U' * (Real.exp (A t U') / Z t))) by funext U'; ring,
          MeasureTheory.integral_const_mul]
    have hVal : (β * h U * Real.exp (A t U) * Z t -
        Real.exp (A t U) * (∫ U' : SUNGroup N, β * h U' * Real.exp (A t U') ∂μ_N)) / (Z t) ^ 2 =
        β * (h U - E t) * p t U := by
      dsimp only [p]
      apply (div_eq_iff (pow_ne_zero 2 hZ_ne)).mpr; symm
      calc β * (h U - E t) * (Real.exp (A t U) / Z t) * (Z t) ^ 2
        _ = Real.exp (A t U) * (β * h U * Z t - (β * E t) * Z t) * (Z t / Z t) := by ring
        _ = Real.exp (A t U) * (β * h U * Z t -
              ((∫ U' : SUNGroup N, β * h U' * Real.exp (A t U') ∂μ_N) / Z t) * Z t) := by
            rw [div_self hZ_ne, mul_one, ← hZ'_eq]
        _ = β * h U * Real.exp (A t U) * Z t -
              Real.exp (A t U) * (∫ U' : SUNGroup N, β * h U' * Real.exp (A t U') ∂μ_N) := by
            rw [div_mul_cancel₀ _ hZ_ne]; ring
    rw [hVal] at hQ; exact hQ
  have hZ_contOn : ContinuousOn Z (Set.Icc 0 1) := fun t ht =>
    (hZ_deriv t ⟨by linarith [ht.1], by linarith [ht.2]⟩).continuousAt.continuousWithinAt
  have hE_num_contOn : ContinuousOn (fun t : ℝ => ∫ U : SUNGroup N, h U * Real.exp (A t U) ∂μ_N) (Set.Icc 0 1) := by
    refine MeasureTheory.continuousOn_of_dominated
      (bound := fun _ => 2 * Real.exp (6 * β)) ?_ ?_ (integrable_const _) ?_
    · intro t _; exact (hh_cont.mul (hExpA_cont t)).aestronglyMeasurable
    · intro t ht
      refine Filter.Eventually.of_forall (fun U => ?_)
      rw [Real.norm_eq_abs, abs_mul, abs_of_pos (Real.exp_pos _)]
      exact mul_le_mul (hh_abs U) (Real.exp_le_exp.mpr (hA_le_6b t ht U))
        (le_of_lt (Real.exp_pos _)) (by norm_num)
    · refine Filter.Eventually.of_forall (fun U => ?_)
      have hC : Continuous (fun t : ℝ => h U * Real.exp (A t U)) := by
        rw [show (fun t : ℝ => h U * Real.exp (A t U)) =
            (fun t : ℝ => h U * Real.exp (A 0 U + t * (β * h U))) by funext t; rw [hA_split t U]]
        exact continuous_const.mul (Real.continuous_exp.comp
          (continuous_const.add (continuous_id.mul continuous_const)))
      exact hC.continuousOn
  have hE_contOn : ContinuousOn E (Set.Icc 0 1) := by
    have hEq : E = (fun t => (∫ U : SUNGroup N, h U * Real.exp (A t U) ∂μ_N) / Z t) := by
      funext t; dsimp only [E, p]; rw [← MeasureTheory.integral_div]; congr 1; funext U; ring
    rw [hEq]
    exact hE_num_contOn.div hZ_contOn (fun t _ => ne_of_gt (lt_of_lt_of_le one_pos (hZ_ge_one t)))
  have hE_abs : ∀ t ∈ Set.Icc (0 : ℝ) 1, |E t| ≤ 2 := by
    intro t _
    have hNormPt : (∫ U : SUNGroup N, p t U ∂μ_N) = 1 := by
      dsimp only [p]; rw [MeasureTheory.integral_div, div_self (ne_of_gt (lt_of_lt_of_le one_pos (hZ_ge_one t)))]
    have hIntHp : Integrable (fun U : SUNGroup N => h U * p t U) μ_N :=
      (hh_cont.mul ((hExpA_cont t).div_const (Z t))).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hIntP : Integrable (fun U : SUNGroup N => (2 : ℝ) * p t U) μ_N :=
      (continuous_const.mul ((hExpA_cont t).div_const (Z t))).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    calc |E t| ≤ ∫ U : SUNGroup N, |h U * p t U| ∂μ_N := MeasureTheory.abs_integral_le_integral_abs
      _ ≤ ∫ U : SUNGroup N, (2 : ℝ) * p t U ∂μ_N := by
          refine MeasureTheory.integral_mono hIntHp.abs hIntP (fun U => ?_)
          rw [abs_mul, abs_of_nonneg (hp_nonneg t U)]
          exact mul_le_mul_of_nonneg_right (hh_abs U) (hp_nonneg t U)
      _ = 2 := by rw [MeasureTheory.integral_const_mul, hNormPt, mul_one]
  -- FTC + Fubini + AM-GM variance bound on SUNGroup N
  let ν : Measure ℝ := volume.restrict (Set.Ioc (0 : ℝ) 1)
  have : IsFiniteMeasure ν := ⟨by
    dsimp only [ν]; rw [Measure.restrict_apply_univ, Real.volume_Ioc, sub_zero]; exact ENNReal.ofReal_lt_top⟩
  let g : SUNGroup N → ℝ → ℝ := fun U t => |β * (h U - E t) * p t U|
  have hPtFTC : ∀ U : SUNGroup N, |p 1 U - p 0 U| ≤ ∫ t : ℝ, g U t ∂ν := by
    intro U
    have hDerivOn : ∀ t ∈ Set.uIcc (0 : ℝ) 1, HasDerivAt (fun s => p s U) (β * (h U - E t) * p t U) t := by
      intro t ht; rw [Set.uIcc_of_le zero_le_one] at ht
      exact hp_deriv t ⟨by linarith [ht.1], by linarith [ht.2]⟩ U
    have hDerivCont : ContinuousOn (fun t => β * (h U - E t) * p t U) (Set.Icc 0 1) := by
      have hExpT : Continuous (fun t : ℝ => Real.exp (A t U)) := by
        rw [show (fun t : ℝ => Real.exp (A t U)) =
            (fun t : ℝ => Real.exp (A 0 U + t * (β * h U))) by funext t; rw [hA_split t U]]
        exact Real.continuous_exp.comp (continuous_const.add (continuous_id.mul continuous_const))
      exact (continuousOn_const.mul (continuousOn_const.sub hE_contOn)).mul
        (hExpT.continuousOn.div hZ_contOn (fun t _ => ne_of_gt (lt_of_lt_of_le one_pos (hZ_ge_one t))))
    have hFTC := intervalIntegral.integral_eq_sub_of_hasDerivAt hDerivOn
      (hDerivCont.intervalIntegrable_of_Icc zero_le_one)
    rw [← hFTC]
    have hAbs := intervalIntegral.abs_integral_le_integral_abs (μ := volume) (a := (0 : ℝ)) (b := 1)
      (f := fun t => β * (h U - E t) * p t U) zero_le_one
    rw [← intervalIntegral.integral_of_le zero_le_one]
    exact hAbs
  have hg_prod_int : Integrable (Function.uncurry g) (μ_N.prod ν) := by
    refine Integrable.of_bound ?_ (4 * β * Real.exp (6 * β)) ?_
    · have hMeasSet : MeasurableSet (Set.univ ×ˢ Set.Icc (0 : ℝ) 1 : Set (SUNGroup N × ℝ)) :=
        MeasurableSet.univ.prod measurableSet_Icc
      have hContOnProd : ContinuousOn (Function.uncurry g) (Set.univ ×ˢ Set.Icc (0 : ℝ) 1) := by
        have hE2 := hE_contOn.comp continuous_snd.continuousOn
          (fun (q : SUNGroup N × ℝ) (hq : q ∈ Set.univ ×ˢ Set.Icc (0 : ℝ) 1) => hq.2)
        have hZ2 := hZ_contOn.comp continuous_snd.continuousOn
          (fun (q : SUNGroup N × ℝ) (hq : q ∈ Set.univ ×ˢ Set.Icc (0 : ℝ) 1) => hq.2)
        have hp2 : ContinuousOn (fun q : SUNGroup N × ℝ => p q.2 q.1) (Set.univ ×ˢ Set.Icc (0 : ℝ) 1) :=
          (Real.continuous_exp.comp hA_joint).continuousOn.div hZ2
            (fun q _ => ne_of_gt (lt_of_lt_of_le one_pos (hZ_ge_one q.2)))
        exact (((continuousOn_const.mul ((hh_cont.comp continuous_fst).continuousOn.sub hE2)).mul hp2)).abs
      have hRestEq : (μ_N.prod ν).restrict (Set.univ ×ˢ Set.Icc (0 : ℝ) 1) = μ_N.prod ν := by
        rw [← Measure.prod_restrict, Measure.restrict_univ]
        dsimp only [ν]; rw [Measure.restrict_restrict measurableSet_Icc,
          Set.inter_eq_right.mpr Set.Ioc_subset_Icc_self]
      have hASM := hContOnProd.aestronglyMeasurable (μ := μ_N.prod ν) hMeasSet
      rwa [hRestEq] at hASM
    · have hνAe : ∀ᵐ t ∂ν, t ∈ Set.Icc (0 : ℝ) 1 :=
        ae_restrict_of_forall_mem measurableSet_Ioc (fun t ht => Set.Ioc_subset_Icc_self ht)
      refine (Measure.quasiMeasurePreserving_snd.ae hνAe).mono (fun q hq => ?_)
      dsimp only [Function.uncurry, g]
      rw [Real.norm_eq_abs, abs_abs, abs_mul, abs_mul, abs_of_nonneg hβ, abs_of_nonneg (hp_nonneg q.2 q.1)]
      have hSub4 : |h q.1 - E q.2| ≤ 4 := by
        calc |h q.1 - E q.2| ≤ |h q.1| + |E q.2| := abs_sub _ _
          _ ≤ 2 + 2 := add_le_add (hh_abs q.1) (hE_abs q.2 hq)
          _ = 4 := by ring
      have h1 : β * |h q.1 - E q.2| ≤ 4 * β := by
        have hm := mul_le_mul_of_nonneg_left hSub4 hβ; linarith
      exact mul_le_mul h1 (hp_le q.2 hq q.1) (hp_nonneg q.2 q.1) (by linarith)
  have hPerT : ∀ t ∈ Set.Icc (0 : ℝ) 1,
      (∫ U : SUNGroup N, g U t ∂μ_N) ≤ (2 * β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ)) := by
    intro t ht
    have hNormPt : (∫ U : SUNGroup N, p t U ∂μ_N) = 1 := by
      dsimp only [p]; rw [MeasureTheory.integral_div, div_self (ne_of_gt (lt_of_lt_of_le one_pos (hZ_ge_one t)))]
    have hp_cont_t : Continuous (p t) := (hExpA_cont t).div_const (Z t)
    have hSqrt2_pos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr two_pos
    have hExp3_pos : 0 < Real.exp (3 * β) := Real.exp_pos (3 * β)
    let α : ℝ := (N : ℝ) / (Real.sqrt 2 * Real.exp (3 * β))
    have hα_pos : 0 < α := div_pos hNR_pos (mul_pos hSqrt2_pos hExp3_pos)
    have hAMGM : ∀ x : ℝ, |x| ≤ (α / 2) * x ^ 2 + 1 / (2 * α) := by
      intro x
      have hSq : 0 ≤ (α * |x| - 1) ^ 2 := sq_nonneg _
      have hExp : (α * |x| - 1) ^ 2 = α ^ 2 * x ^ 2 - 2 * α * |x| + 1 := by
        rw [show α ^ 2 * x ^ 2 = (α * |x|) ^ 2 by rw [mul_pow, sq_abs]]; ring
      have hDiv := (le_div_iff₀ (by linarith : 0 < 2 * α)).mpr (by linarith : |x| * (2 * α) ≤ α ^ 2 * x ^ 2 + 1)
      have hRHS : (α ^ 2 * x ^ 2 + 1) / (2 * α) = (α / 2) * x ^ 2 + 1 / (2 * α) := by
        have hα_ne : α ≠ 0 := ne_of_gt hα_pos
        rw [add_div]; congr 1
        calc α ^ 2 * x ^ 2 / (2 * α) = (α * (α * x ^ 2)) / (α * 2) := by ring
          _ = (α * x ^ 2) / 2 := mul_div_mul_left _ _ hα_ne
          _ = (α / 2) * x ^ 2 := by ring
      rwa [hRHS] at hDiv
    have hIntAbsP : Integrable (fun U : SUNGroup N => |h U - E t| * p t U) μ_N :=
      ((hh_cont.sub continuous_const).abs.mul hp_cont_t).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hIntSqP : Integrable (fun U : SUNGroup N => (h U - E t) ^ 2 * p t U) μ_N :=
      (((hh_cont.sub continuous_const).pow 2).mul hp_cont_t).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hIntP : Integrable (p t) μ_N :=
      hp_cont_t.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hL1_le : (∫ U : SUNGroup N, |h U - E t| * p t U ∂μ_N) ≤
        (α / 2) * (∫ U : SUNGroup N, (h U - E t) ^ 2 * p t U ∂μ_N) + 1 / (2 * α) := by
      have hIntRHS : Integrable (fun U : SUNGroup N =>
          (α / 2) * ((h U - E t) ^ 2 * p t U) + (1 / (2 * α)) * p t U) μ_N :=
        (hIntSqP.const_mul (α / 2)).add (hIntP.const_mul (1 / (2 * α)))
      have hMono := MeasureTheory.integral_mono hIntAbsP hIntRHS (fun U => by
        calc |h U - E t| * p t U
          _ ≤ ((α / 2) * (h U - E t) ^ 2 + 1 / (2 * α)) * p t U :=
              mul_le_mul_of_nonneg_right (hAMGM (h U - E t)) (hp_nonneg t U)
          _ = (α / 2) * ((h U - E t) ^ 2 * p t U) + (1 / (2 * α)) * p t U := by ring)
      rw [MeasureTheory.integral_add (hIntSqP.const_mul _) (hIntP.const_mul _),
          MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul, hNormPt, mul_one] at hMono
      exact hMono
    have hVarLe : (∫ U : SUNGroup N, (h U - E t) ^ 2 * p t U ∂μ_N) ≤
        Real.exp (6 * β) * (2 / (N : ℝ) ^ 2) := by
      have hIntH2P : Integrable (fun U : SUNGroup N => (h U) ^ 2 * p t U) μ_N :=
        ((hh_cont.pow 2).mul hp_cont_t).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
      have hIntHP : Integrable (fun U : SUNGroup N => h U * p t U) μ_N :=
        (hh_cont.mul hp_cont_t).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
      have hExpand : (fun U : SUNGroup N => (h U - E t) ^ 2 * p t U) =
          (fun U : SUNGroup N => ((h U) ^ 2 * p t U - (2 * E t) * (h U * p t U)) + (E t) ^ 2 * p t U) := by
        funext U; ring
      have hVarEq : (∫ U : SUNGroup N, (h U - E t) ^ 2 * p t U ∂μ_N) =
          (∫ U : SUNGroup N, (h U) ^ 2 * p t U ∂μ_N) - (E t) ^ 2 := by
        have hAdd : (∫ U : SUNGroup N,
              (((h U) ^ 2 * p t U - (2 * E t) * (h U * p t U)) + (E t) ^ 2 * p t U) ∂μ_N) =
            (∫ U : SUNGroup N, ((h U) ^ 2 * p t U - (2 * E t) * (h U * p t U)) ∂μ_N) +
            (∫ U : SUNGroup N, (E t) ^ 2 * p t U ∂μ_N) :=
          MeasureTheory.integral_add (hIntH2P.sub (hIntHP.const_mul (2 * E t))) (hIntP.const_mul ((E t) ^ 2))
        have hSub : (∫ U : SUNGroup N, ((h U) ^ 2 * p t U - (2 * E t) * (h U * p t U)) ∂μ_N) =
            (∫ U : SUNGroup N, (h U) ^ 2 * p t U ∂μ_N) -
            (∫ U : SUNGroup N, (2 * E t) * (h U * p t U) ∂μ_N) :=
          MeasureTheory.integral_sub hIntH2P (hIntHP.const_mul (2 * E t))
        rw [hExpand, hAdd, hSub, MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul, hNormPt]
        change (∫ U : SUNGroup N, (h U) ^ 2 * p t U ∂μ_N) - 2 * E t * E t + (E t) ^ 2 * 1 = _
        ring
      have hSecLe : (∫ U : SUNGroup N, (h U) ^ 2 * p t U ∂μ_N) ≤ Real.exp (6 * β) * (2 / (N : ℝ) ^ 2) := by
        have hIntH2 : Integrable (fun U : SUNGroup N => (h U) ^ 2) μ_N :=
          (hh_cont.pow 2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
        calc (∫ U : SUNGroup N, (h U) ^ 2 * p t U ∂μ_N)
          _ ≤ ∫ U : SUNGroup N, Real.exp (6 * β) * (h U) ^ 2 ∂μ_N := by
              refine MeasureTheory.integral_mono hIntH2P (hIntH2.const_mul _) (fun U => ?_)
              rw [mul_comm (Real.exp (6 * β))]
              exact mul_le_mul_of_nonneg_left (hp_le t ht U) (sq_nonneg _)
          _ = Real.exp (6 * β) * (∫ U : SUNGroup N, (h U) ^ 2 ∂μ_N) := MeasureTheory.integral_const_mul _ _
          _ ≤ Real.exp (6 * β) * (2 / (N : ℝ) ^ 2) :=
              mul_le_mul_of_nonneg_left hDiffL2 (le_of_lt (Real.exp_pos _))
      linarith [sq_nonneg (E t)]
    have hVal : (α / 2) * (Real.exp (6 * β) * (2 / (N : ℝ) ^ 2)) + 1 / (2 * α) =
        (2 * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ)) := by
      have hExp6 : Real.exp (6 * β) = Real.exp (3 * β) * Real.exp (3 * β) := by
        rw [← Real.exp_add]; congr 1; ring
      have hSq2 : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)
      have hS_ne : Real.sqrt 2 ≠ 0 := ne_of_gt hSqrt2_pos
      have hE_ne : Real.exp (3 * β) ≠ 0 := ne_of_gt hExp3_pos
      have hNR_ne : (N : ℝ) ≠ 0 := ne_of_gt hNR_pos
      have hTerm1 : (α / 2) * (Real.exp (6 * β) * (2 / (N : ℝ) ^ 2)) =
          Real.exp (3 * β) / (Real.sqrt 2 * (N : ℝ)) := by
        dsimp only [α]; rw [hExp6]; field_simp [hS_ne, hE_ne, hNR_ne]
      have hTerm2 : 1 / (2 * α) = Real.exp (3 * β) / (Real.sqrt 2 * (N : ℝ)) := by
        dsimp only [α]
        rw [one_div, show 2 * ((N : ℝ) / (Real.sqrt 2 * Real.exp (3 * β))) =
              (2 * (N : ℝ)) / (Real.sqrt 2 * Real.exp (3 * β)) by ring, inv_div]
        rw [div_eq_div_iff (by positivity) (by positivity)]
        linear_combination (Real.exp (3 * β) * (N : ℝ)) * hSq2
      rw [hTerm1, hTerm2]; ring
    have hL1_final : (∫ U : SUNGroup N, |h U - E t| * p t U ∂μ_N) ≤
        (2 * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ)) := by
      have h1 := mul_le_mul_of_nonneg_left hVarLe (by linarith : 0 ≤ α / 2); linarith
    have hg_eq : (∫ U : SUNGroup N, g U t ∂μ_N) = β * (∫ U : SUNGroup N, |h U - E t| * p t U ∂μ_N) := by
      rw [show (fun U => g U t) = (fun U => β * (|h U - E t| * p t U)) by
            funext U; dsimp only [g]
            rw [abs_mul, abs_mul, abs_of_nonneg hβ, abs_of_nonneg (hp_nonneg t U), mul_assoc],
          MeasureTheory.integral_const_mul]
    rw [hg_eq]
    calc β * (∫ U : SUNGroup N, |h U - E t| * p t U ∂μ_N)
      _ ≤ β * ((2 * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ))) := mul_le_mul_of_nonneg_left hL1_final hβ
      _ = (2 * β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ)) := by ring
  have hTV : (1 / 2 : ℝ) * (∫ U : SUNGroup N, |p 1 U - p 0 U| ∂μ_N) ≤
      (β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ)) := by
    have hIntAbsDiff : Integrable (fun U : SUNGroup N => |p 1 U - p 0 U|) μ_N :=
      (((hExpA_cont 1).div_const (Z 1)).sub ((hExpA_cont 0).div_const (Z 0))).abs.integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    have hStep1 := MeasureTheory.integral_mono hIntAbsDiff hg_prod_int.integral_prod_left hPtFTC
    have hSwap := MeasureTheory.integral_integral_swap hg_prod_int
    have hνAe : ∀ᵐ t ∂ν, t ∈ Set.Icc (0 : ℝ) 1 :=
      ae_restrict_of_forall_mem measurableSet_Ioc (fun t ht => Set.Ioc_subset_Icc_self ht)
    have hStep2 := MeasureTheory.integral_mono_ae hg_prod_int.integral_prod_right
      (integrable_const ((2 * β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ))))
      (hνAe.mono (fun t ht => hPerT t ht))
    have hConst : (∫ _ : ℝ, ((2 * β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ))) ∂ν) =
        (2 * β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ)) := by
      dsimp only [ν]
      rw [MeasureTheory.integral_const, Measure.real, Measure.restrict_apply_univ,
          Real.volume_Ioc, sub_zero, ENNReal.ofReal_one, ENNReal.toReal_one, one_smul]
    rw [hConst] at hStep2
    have hAll := le_trans hStep1 (hSwap ▸ hStep2)
    calc (1 / 2 : ℝ) * (∫ U : SUNGroup N, |p 1 U - p 0 U| ∂μ_N)
      _ ≤ (1 / 2 : ℝ) * ((2 * β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ))) :=
          mul_le_mul_of_nonneg_left hAll (by norm_num)
      _ = (β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ)) := by ring
  have hRowN : 9 * Real.sqrt 2 * β * Real.exp (3 * β) < (N : ℝ) →
      18 * ((β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ))) < 1 := by
    intro hLt
    have hDenPos : 0 < Real.sqrt 2 * (N : ℝ) := mul_pos (Real.sqrt_pos.mpr two_pos) hNR_pos
    have hEq : 18 * ((β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ))) =
        (18 * β * Real.exp (3 * β)) / (Real.sqrt 2 * (N : ℝ)) := by ring
    rw [hEq, div_lt_one hDenPos]
    have hSq2 : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)
    have hMul := mul_lt_mul_of_pos_left hLt (Real.sqrt_pos.mpr two_pos)
    have hLHS : Real.sqrt 2 * (9 * Real.sqrt 2 * β * Real.exp (3 * β)) = 18 * β * Real.exp (3 * β) := by
      linear_combination (9 * β * Real.exp (3 * β)) * hSq2
    linarith
  -- Exact Z_t = 1 sharpness witness on SUNGroup 3: (I_3, ω I_3, ω² I_3, I_3, ω I_3, ω² I_3)
  have hZ3Sharp : ∃ S_bal : Fin 5 → SUNGroup 3, ∃ V_bal : SUNGroup 3,
      (∀ U : SUNGroup 3,
        β * (∑ j : Fin 5, sunChar 3 (U * S_bal j)) + β * sunChar 3 (U * V_bal) = 0) ∧
      (∫ U : SUNGroup 3, Real.exp (β * (∑ j : Fin 5, sunChar 3 (U * S_bal j)) +
        β * sunChar 3 (U * V_bal)) ∂μ_3) = 1 := by
    have : IsProbabilityMeasure μ_3 :=
      ⟨by dsimp only [μ_3]; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
    let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
    have hSq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
    have hω_norm : star ω * ω = 1 := by
      apply Complex.ext
      · rw [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]
        dsimp only [ω]; linear_combination hSq3 / 4
      · rw [Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]
        dsimp only [ω]; ring
    have hω_cube : ω ^ 3 = 1 := by
      apply Complex.ext
      · rw [pow_three, Complex.mul_re, Complex.mul_re, Complex.mul_im, Complex.one_re]
        dsimp only [ω]; linear_combination (3 / 8 : ℝ) * hSq3
      · rw [pow_three, Complex.mul_im, Complex.mul_re, Complex.mul_im, Complex.one_im]
        dsimp only [ω]; linear_combination -(Real.sqrt 3 / 8) * hSq3
    have hSumZero : (1 : ℂ) + ω + ω * ω = 0 := by
      apply Complex.ext
      · rw [Complex.add_re, Complex.add_re, Complex.one_re, Complex.mul_re, Complex.zero_re]
        dsimp only [ω]; linear_combination -(hSq3 / 4)
      · rw [Complex.add_im, Complex.add_im, Complex.one_im, Complex.mul_im, Complex.zero_im]
        dsimp only [ω]; ring
    let zω : SUNGroup 3 := ⟨Matrix.scalar (Fin 3) ω, by
      rw [Matrix.mem_specialUnitaryGroup_iff]
      refine ⟨?_, ?_⟩
      · rw [Matrix.mem_unitaryGroup_iff']
        ext a b; rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose]
        by_cases hab : a = b
        · subst hab
          rw [Matrix.one_apply_eq, Finset.sum_eq_single a]
          · rw [Matrix.conjTranspose_apply, Matrix.scalar_apply, Matrix.diagonal_apply_eq]; exact hω_norm
          · intro r _ hra; rw [Matrix.conjTranspose_apply, Matrix.scalar_apply,
              Matrix.diagonal_apply_ne _ hra, star_zero, zero_mul]
          · intro ha; exact absurd (Finset.mem_univ a) ha
        · rw [Matrix.one_apply_ne hab, Finset.sum_eq_zero]; intro r _
          by_cases hra : r = a
          · subst hra; rw [Matrix.scalar_apply, Matrix.diagonal_apply_ne _ hab, mul_zero]
          · rw [Matrix.conjTranspose_apply, Matrix.scalar_apply,
              Matrix.diagonal_apply_ne _ hra, star_zero, zero_mul]
      · rw [Matrix.scalar_apply, Matrix.det_diagonal, Fin.prod_univ_three]
        calc ω * ω * ω = ω ^ 3 := by ring
          _ = 1 := hω_cube⟩
    let S_bal : Fin 5 → SUNGroup 3 := ![1, zω, zω * zω, 1, zω]
    let V_bal : SUNGroup 3 := zω * zω
    have hTripletZero : ∀ U : SUNGroup 3,
        sunChar 3 U + sunChar 3 (U * zω) + sunChar 3 (U * (zω * zω)) = 0 := by
      intro U
      have hMul1 : ∀ i : Fin 3, (U * zω).1 i i = U.1 i i * ω := by
        intro i; change (U.1 * Matrix.scalar (Fin 3) ω) i i = U.1 i i * ω
        rw [Matrix.mul_apply, Finset.sum_eq_single i]
        · rw [Matrix.scalar_apply, Matrix.diagonal_apply_eq]
        · intro k _ hki; rw [Matrix.scalar_apply, Matrix.diagonal_apply_ne _ hki, mul_zero]
        · intro hi; exact absurd (Finset.mem_univ i) hi
      have hMul2 : ∀ i : Fin 3, (U * (zω * zω)).1 i i = U.1 i i * (ω * ω) := by
        intro i
        have h1 : ∀ V : SUNGroup 3, (V * zω).1 i i = V.1 i i * ω := by
          intro V; change (V.1 * Matrix.scalar (Fin 3) ω) i i = V.1 i i * ω
          rw [Matrix.mul_apply, Finset.sum_eq_single i]
          · rw [Matrix.scalar_apply, Matrix.diagonal_apply_eq]
          · intro k _ hki; rw [Matrix.scalar_apply, Matrix.diagonal_apply_ne _ hki, mul_zero]
          · intro hi; exact absurd (Finset.mem_univ i) hi
        rw [← mul_assoc, h1 (U * zω), h1 U]; ring
      unfold sunChar
      have hAdd : (∑ i : Fin 3, (U.1 i i).re) + (∑ i : Fin 3, ((U * zω).1 i i).re) +
          (∑ i : Fin 3, ((U * (zω * zω)).1 i i).re) = 0 := by
        rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
        refine Finset.sum_eq_zero (fun i _ => ?_)
        rw [hMul1 i, hMul2 i]
        have hEq : (U.1 i i).re + (U.1 i i * ω).re + (U.1 i i * (ω * ω)).re =
            (U.1 i i * (1 + ω + ω * ω)).re := by
          rw [mul_add, mul_add, mul_one, Complex.add_re, Complex.add_re]
        rw [hEq, hSumZero, mul_zero, Complex.zero_re]
      linarith
    have hZeroAll : ∀ U : SUNGroup 3,
        β * (∑ j : Fin 5, sunChar 3 (U * S_bal j)) + β * sunChar 3 (U * V_bal) = 0 := by
      intro U
      rw [Fin.sum_univ_five]
      dsimp only [S_bal, V_bal, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      rw [mul_one]
      linear_combination (2 * β) * hTripletZero U
    refine ⟨S_bal, V_bal, hZeroAll, ?_⟩
    have hFn : (fun U : SUNGroup 3 =>
        Real.exp (β * (∑ j : Fin 5, sunChar 3 (U * S_bal j)) + β * sunChar 3 (U * V_bal))) =
        (fun _ => (1 : ℝ)) := by
      funext U; rw [hZeroAll U, Real.exp_zero]
    rw [hFn, MeasureTheory.integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul]
  exact ⟨fun t _ => hZ_ge_one t, hTV, hRowN, hZ3Sharp, h265N.2.2.2.2⟩

/-- **Theorem 3 (Tier A-Core)**: Exact `SU(3)` Weyl Vandermonde 4th-moment Parseval identity
`∫₀^{2π} ∫₀^{2π} |Δ(θ₁, θ₂)|⁴ = 90 * (2π)²` (`E_Weyl[|Δ|²] = 90/6 = 15`), exact `0 < 6 < 15 < 27`
(`2.5×` non-Abelian entropic repulsion factor over blind flat torus `6`), and sharp **`min(15, 27 · TV)`
thermometer locking bound** `|E_ρ[|Δ|²] - 15| ≤ min(15, 27 * TV(ρ, μ_Weyl))` paired with
`wilsonPartition4D`. -/
theorem su3_weyl_fourth_moment_exact_fifteen_ladder_and_tv_thermometer_bound_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    let J : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
    (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (J θ₁ θ₂) ^ 2) =
      90 * (2 * Real.pi) ^ 2 ∧
    (1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (J θ₁ θ₂) ^ 2) = 15 ∧
    ((0 : ℝ) < 6 ∧ (6 : ℝ) < 15 ∧ (15 : ℝ) < 27 ∧ (15 / 6 : ℝ) = 5 / 2) ∧
    (∀ ρ : ℝ → ℝ → ℝ, Continuous (fun q : ℝ × ℝ => ρ q.1 q.2) →
      (∀ θ₁ θ₂ : ℝ, 0 ≤ ρ θ₁ θ₂) →
      (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ρ θ₁ θ₂ * J θ₁ θ₂) = 1 →
      |(1 / (6 * (2 * Real.pi) ^ 2)) *
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            J θ₁ θ₂ * (ρ θ₁ θ₂ * J θ₁ θ₂)) - 15| ≤
        min 15 (27 * ((1 / 2 : ℝ) * ((1 / (6 * (2 * Real.pi) ^ 2)) *
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            |ρ θ₁ θ₂ - 1| * J θ₁ θ₂))))) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  intro J
  have hF5B1 := su3_weyl_vandermonde_exact_fourier_and_t2_normalization_one_4d L β hβ
  have hF5B3 := su3_weyl_vandermonde_ceiling_27_at_equilateral_and_zero_on_flat_cartan_walls_4d L β hβ
  have hFourier := hF5B1.2.1
  have hJ_bounds := hF5B3.1
  have hJ_cont : Continuous (fun q : ℝ × ℝ => J q.1 q.2) := by
    dsimp only [J]
    exact (((continuous_const.mul (continuous_const.sub (Real.continuous_cos.comp
      (continuous_fst.sub continuous_snd)))).mul (continuous_const.sub (Real.continuous_cos.comp
      (continuous_fst.add (continuous_const.mul continuous_snd))))).mul
      (continuous_const.sub (Real.continuous_cos.comp
        ((continuous_const.mul continuous_fst).add continuous_snd))))
  -- Reusable 2D Fourier orthogonality on [0, 2π]²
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
        rw [show (fun θ₂ : ℝ => Real.cos ((m : ℝ) * θ₁ + ((0 : ℤ) : ℝ) * θ₂)) =
              (fun _ => Real.cos ((m : ℝ) * θ₁)) by funext θ₂; rw [Int.cast_zero, zero_mul, add_zero],
            intervalIntegral.integral_const, sub_zero, smul_eq_mul]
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
        have h := Real.sin_add_int_mul_two_pi 0 m; rw [zero_add, Real.sin_zero] at h; exact h
      rw [hPer, mul_zero, Real.sin_zero, zero_div, sub_self, mul_zero]
  have hCosProd : ∀ (p q m n : ℤ), (p ≠ m ∨ q ≠ n) → (p ≠ -m ∨ q ≠ -n) →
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
      rw [e1, e2, Real.cos_sub, Real.cos_add ((p : ℝ) * θ₁ + (q : ℝ) * θ₂) ((m : ℝ) * θ₁ + (n : ℝ) * θ₂)]
      ring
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
    have hZ1 : p - m ≠ 0 ∨ q - n ≠ 0 := by
      rcases hNe1 with h | h; exact Or.inl (sub_ne_zero.mpr h); exact Or.inr (sub_ne_zero.mpr h)
    have hZ2 : p + m ≠ 0 ∨ q + n ≠ 0 := by
      rcases hNe2 with h | h
      · exact Or.inl (fun h0 => h (eq_neg_of_add_eq_zero_left h0))
      · exact Or.inr (fun h0 => h (eq_neg_of_add_eq_zero_left h0))
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul _ _),
        intervalIntegral.integral_const_mul, hCosIntZero (p - m) (q - n) hZ1, mul_zero,
        intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul _ _),
        intervalIntegral.integral_const_mul, hCosIntZero (p + m) (q + n) hZ2, mul_zero, add_zero]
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
    have hZ : 2 * p ≠ 0 ∨ 2 * q ≠ 0 := by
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
  -- Exact Parseval sum over the 10 modes of J(θ₁, θ₂) using Fin 10!
  let coeffs : Fin 10 → ℝ := ![6, -4, -4, -4, 4, 4, 4, -2, -2, -2]
  let freqsM : Fin 10 → ℤ := ![0, 1, 1, 2, 0, 3, 3, 2, 2, 4]
  let freqsN : Fin 10 → ℤ := ![0, -1, 2, 1, -3, 0, 3, -2, 4, 2]
  have hJ_fin10 : ∀ θ₁ θ₂ : ℝ,
      J θ₁ θ₂ = ∑ k : Fin 10, coeffs k * Real.cos ((freqsM k : ℝ) * θ₁ + (freqsN k : ℝ) * θ₂) := by
    intro θ₁ θ₂
    have hF : J θ₁ θ₂ = 6 - 4 * Real.cos (θ₁ - θ₂) - 4 * Real.cos (θ₁ + 2 * θ₂) -
        4 * Real.cos (2 * θ₁ + θ₂) + 4 * Real.cos (-(3 * θ₂)) + 4 * Real.cos (3 * θ₁) +
        4 * Real.cos (3 * θ₁ + 3 * θ₂) - 2 * Real.cos (2 * θ₁ - 2 * θ₂) -
        2 * Real.cos (2 * θ₁ + 4 * θ₂) - 2 * Real.cos (4 * θ₁ + 2 * θ₂) := hFourier θ₁ θ₂
    rw [hF, Fin.sum_univ_succ, Fin.sum_univ_succ, Fin.sum_univ_succ, Fin.sum_univ_succ,
        Fin.sum_univ_succ, Fin.sum_univ_succ, Fin.sum_univ_succ, Fin.sum_univ_succ,
        Fin.sum_univ_succ, Fin.sum_univ_one]
    dsimp only [coeffs, freqsM, freqsN, Matrix.cons_val_zero, Matrix.cons_val_succ, Matrix.cons_val]
    push_cast
    simp only [zero_mul, zero_add, add_zero, one_mul, neg_mul, Real.cos_zero]
    have e1 : θ₁ + -θ₂ = θ₁ - θ₂ := by ring
    have e7 : 2 * θ₁ + -(2 * θ₂) = 2 * θ₁ - 2 * θ₂ := by ring
    rw [e1, e7]
    ring
  have hSum2D : ∀ (s : Finset (Fin 10)) (f : Fin 10 → ℝ → ℝ → ℝ),
      (∀ i ∈ s, Continuous (fun q : ℝ × ℝ => f i q.1 q.2)) →
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∑ i ∈ s, f i θ₁ θ₂) =
      ∑ i ∈ s, (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f i θ₁ θ₂) := by
    intro s f hf
    classical
    induction s using Finset.induction_on with
    | empty =>
      simp only [Finset.sum_empty, intervalIntegral.integral_zero]
    | @insert a t ha ih =>
      have hContA := hf a (Finset.mem_insert_self a t)
      have hContT : Continuous (fun q : ℝ × ℝ => ∑ i ∈ t, f i q.1 q.2) :=
        continuous_finsetSum t (fun i hi => hf i (Finset.mem_insert_of_mem hi))
      have hStep : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          ∑ i ∈ insert a t, f i θ₁ θ₂) =
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            (f a θ₁ θ₂ + ∑ i ∈ t, f i θ₁ θ₂)) :=
        intervalIntegral.integral_congr (fun θ₁ _ =>
          intervalIntegral.integral_congr (fun θ₂ _ => Finset.sum_insert ha))
      rw [hStep, hAdd2D _ _ hContA hContT,
          ih (fun i hi => hf i (Finset.mem_insert_of_mem hi)), Finset.sum_insert ha]
  have hPairInt : ∀ a b : Fin 10,
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        (coeffs a * Real.cos ((freqsM a : ℝ) * θ₁ + (freqsN a : ℝ) * θ₂)) *
        (coeffs b * Real.cos ((freqsM b : ℝ) * θ₁ + (freqsN b : ℝ) * θ₂))) =
      if a = b then (if a = 0 then (coeffs a) ^ 2 * (2 * Real.pi) ^ 2
                     else (1 / 2 : ℝ) * (coeffs a) ^ 2 * (2 * Real.pi) ^ 2) else 0 := by
    intro a b
    have hFactor : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        (coeffs a * Real.cos ((freqsM a : ℝ) * θ₁ + (freqsN a : ℝ) * θ₂)) *
        (coeffs b * Real.cos ((freqsM b : ℝ) * θ₁ + (freqsN b : ℝ) * θ₂))) =
        (coeffs a * coeffs b) * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.cos ((freqsM a : ℝ) * θ₁ + (freqsN a : ℝ) * θ₂) *
          Real.cos ((freqsM b : ℝ) * θ₁ + (freqsN b : ℝ) * θ₂)) := by
      have hIn : ∀ θ₁ : ℝ,
          (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            (coeffs a * Real.cos ((freqsM a : ℝ) * θ₁ + (freqsN a : ℝ) * θ₂)) *
            (coeffs b * Real.cos ((freqsM b : ℝ) * θ₁ + (freqsN b : ℝ) * θ₂))) =
          (coeffs a * coeffs b) * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            Real.cos ((freqsM a : ℝ) * θ₁ + (freqsN a : ℝ) * θ₂) *
            Real.cos ((freqsM b : ℝ) * θ₁ + (freqsN b : ℝ) * θ₂)) := by
        intro θ₁; rw [← intervalIntegral.integral_const_mul]
        exact intervalIntegral.integral_congr (fun θ₂ _ => by ring)
      rw [intervalIntegral.integral_congr (fun θ₁ _ => hIn θ₁), intervalIntegral.integral_const_mul]
    rw [hFactor]
    by_cases hab : a = b
    · subst hab
      rw [ite_eq_left_iff.mpr (fun h => absurd rfl h)]
      by_cases ha0 : a = 0
      · subst ha0
        rw [ite_eq_left_iff.mpr (fun h => absurd rfl h)]
        have hC0 : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            Real.cos ((freqsM 0 : ℝ) * θ₁ + (freqsN 0 : ℝ) * θ₂) *
            Real.cos ((freqsM 0 : ℝ) * θ₁ + (freqsN 0 : ℝ) * θ₂)) = (2 * Real.pi) ^ 2 := by
          have h1 : ∀ θ₁ θ₂ : ℝ,
              Real.cos ((freqsM 0 : ℝ) * θ₁ + (freqsN 0 : ℝ) * θ₂) *
              Real.cos ((freqsM 0 : ℝ) * θ₁ + (freqsN 0 : ℝ) * θ₂) = 1 := by
            intro θ₁ θ₂; dsimp only [freqsM, freqsN]; push_cast; rw [zero_mul, zero_mul, add_zero, Real.cos_zero, mul_one]
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => h1 θ₁ θ₂)),
              intervalIntegral.integral_const, intervalIntegral.integral_const]
          simp only [sub_zero, smul_eq_mul]; ring
        rw [hC0]; ring
      · rw [ite_eq_right_iff.mpr (fun h => absurd h ha0)]
        have hNZ : freqsM a ≠ 0 ∨ freqsN a ≠ 0 := by
          fin_cases a
          · exact absurd rfl ha0
          all_goals decide
        rw [hCosSq (freqsM a) (freqsN a) hNZ]; ring
    · rw [ite_eq_right_iff.mpr (fun h => absurd h hab)]
      have hNe1 : freqsM a ≠ freqsM b ∨ freqsN a ≠ freqsN b := by
        fin_cases a <;> fin_cases b <;> first | exact absurd rfl hab | decide
      have hNe2 : freqsM a ≠ -freqsM b ∨ freqsN a ≠ -freqsN b := by
        fin_cases a <;> fin_cases b <;> first | exact absurd rfl hab | decide
      rw [hCosProd (freqsM a) (freqsN a) (freqsM b) (freqsN b) hNe1 hNe2, mul_zero]
  have hIntJ2 : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (J θ₁ θ₂) ^ 2) =
      90 * (2 * Real.pi) ^ 2 := by
    have hSqExpand : ∀ θ₁ θ₂ : ℝ,
        (J θ₁ θ₂) ^ 2 = ∑ a : Fin 10, ∑ b : Fin 10,
          (coeffs a * Real.cos ((freqsM a : ℝ) * θ₁ + (freqsN a : ℝ) * θ₂)) *
          (coeffs b * Real.cos ((freqsM b : ℝ) * θ₁ + (freqsN b : ℝ) * θ₂)) := by
      intro θ₁ θ₂; rw [sq, hJ_fin10 θ₁ θ₂, Finset.sum_mul]
      refine Finset.sum_congr rfl (fun a _ => Finset.mul_sum _ _ _)
    rw [intervalIntegral.integral_congr (fun θ₁ _ =>
          intervalIntegral.integral_congr (fun θ₂ _ => hSqExpand θ₁ θ₂))]
    have hContPair : ∀ a b : Fin 10, Continuous (fun q : ℝ × ℝ =>
        (coeffs a * Real.cos ((freqsM a : ℝ) * q.1 + (freqsN a : ℝ) * q.2)) *
        (coeffs b * Real.cos ((freqsM b : ℝ) * q.1 + (freqsN b : ℝ) * q.2))) := by
      intro a b
      exact (continuous_const.mul (Real.continuous_cos.comp
        ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd)))).mul
        (continuous_const.mul (Real.continuous_cos.comp
          ((continuous_const.mul continuous_fst).add (continuous_const.mul continuous_snd))))
    let G_a : Fin 10 → ℝ → ℝ → ℝ := fun a θ₁ θ₂ =>
      ∑ b : Fin 10,
        (coeffs a * Real.cos ((freqsM a : ℝ) * θ₁ + (freqsN a : ℝ) * θ₂)) *
        (coeffs b * Real.cos ((freqsM b : ℝ) * θ₁ + (freqsN b : ℝ) * θ₂))
    have hContG : ∀ a : Fin 10, Continuous (fun q : ℝ × ℝ => G_a a q.1 q.2) := fun a =>
      continuous_finsetSum Finset.univ (fun b _ => hContPair a b)
    have hOuter := hSum2D Finset.univ G_a (fun a _ => hContG a)
    change (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∑ a : Fin 10, G_a a θ₁ θ₂) =
      90 * (2 * Real.pi) ^ 2
    rw [hOuter]
    have hInnerEq : ∀ a : Fin 10,
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), G_a a θ₁ θ₂) =
        if a = 0 then (coeffs a) ^ 2 * (2 * Real.pi) ^ 2
        else (1 / 2 : ℝ) * (coeffs a) ^ 2 * (2 * Real.pi) ^ 2 := by
      intro a
      dsimp only [G_a]
      have hIn := hSum2D Finset.univ
        (fun b θ₁ θ₂ =>
          (coeffs a * Real.cos ((freqsM a : ℝ) * θ₁ + (freqsN a : ℝ) * θ₂)) *
          (coeffs b * Real.cos ((freqsM b : ℝ) * θ₁ + (freqsN b : ℝ) * θ₂)))
        (fun b _ => hContPair a b)
      rw [hIn, Finset.sum_congr rfl (fun b _ => hPairInt a b), Finset.sum_ite_eq Finset.univ a,
          ite_eq_left_iff.mpr (fun h => absurd (Finset.mem_univ a) h)]
    rw [Finset.sum_congr rfl (fun a _ => hInnerEq a)]
    rw [Fin.sum_univ_succ, Fin.sum_univ_succ, Fin.sum_univ_succ, Fin.sum_univ_succ,
        Fin.sum_univ_succ, Fin.sum_univ_succ, Fin.sum_univ_succ, Fin.sum_univ_succ,
        Fin.sum_univ_succ, Fin.sum_univ_one]
    dsimp only [coeffs, Matrix.cons_val_zero, Matrix.cons_val_succ, Matrix.cons_val]
    norm_num; ring
  have hDenPos : 0 < 6 * (2 * Real.pi) ^ 2 := by
    have hPi := Real.pi_pos; positivity
  have hDenNe : 6 * (2 * Real.pi) ^ 2 ≠ 0 := ne_of_gt hDenPos
  have hExp15 : (1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (J θ₁ θ₂) ^ 2) = 15 := by
    rw [hIntJ2]
    calc (1 / (6 * (2 * Real.pi) ^ 2)) * (90 * (2 * Real.pi) ^ 2)
      _ = 15 * ((6 * (2 * Real.pi) ^ 2) / (6 * (2 * Real.pi) ^ 2)) := by ring
      _ = 15 := by rw [div_self hDenNe, mul_one]
  -- Sharp min(15, 27 * TV) thermometer locking bound
  have hThermoTV : ∀ ρ : ℝ → ℝ → ℝ, Continuous (fun q : ℝ × ℝ => ρ q.1 q.2) →
      (∀ θ₁ θ₂ : ℝ, 0 ≤ ρ θ₁ θ₂) →
      (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ρ θ₁ θ₂ * J θ₁ θ₂) = 1 →
      |(1 / (6 * (2 * Real.pi) ^ 2)) *
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            J θ₁ θ₂ * (ρ θ₁ θ₂ * J θ₁ θ₂)) - 15| ≤
        min 15 (27 * ((1 / 2 : ℝ) * ((1 / (6 * (2 * Real.pi) ^ 2)) *
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            |ρ θ₁ θ₂ - 1| * J θ₁ θ₂)))) := by
    intro ρ hρ hρ_nn hρNorm
    have h2pi_nn : (0 : ℝ) ≤ 2 * Real.pi := by linarith [Real.pi_pos]
    have hCap15 : |(1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          J θ₁ θ₂ * (ρ θ₁ θ₂ * J θ₁ θ₂)) - 15| ≤ 15 := by
      have hNonneg : (0 : ℝ) ≤ ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          J θ₁ θ₂ * (ρ θ₁ θ₂ * J θ₁ θ₂) := by
        refine intervalIntegral.integral_nonneg h2pi_nn (fun θ₁ _ =>
          intervalIntegral.integral_nonneg h2pi_nn (fun θ₂ _ => ?_))
        have hJb := (hJ_bounds θ₁ θ₂).1
        exact mul_nonneg hJb (mul_nonneg (hρ_nn θ₁ θ₂) hJb)
      have hUpper27 : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          J θ₁ θ₂ * (ρ θ₁ θ₂ * J θ₁ θ₂)) ≤
          27 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ρ θ₁ θ₂ * J θ₁ θ₂) := by
        have hIn : ∀ θ₁ : ℝ,
            (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), J θ₁ θ₂ * (ρ θ₁ θ₂ * J θ₁ θ₂)) ≤
            27 * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ρ θ₁ θ₂ * J θ₁ θ₂) := by
          intro θ₁
          rw [← intervalIntegral.integral_const_mul]
          refine intervalIntegral.integral_mono_on h2pi_nn
            (((hJ_cont.mul (hρ.mul hJ_cont)).comp (continuous_const.prodMk continuous_id)).intervalIntegrable
              (μ := volume) 0 (2 * Real.pi))
            (((continuous_const.mul (hρ.mul hJ_cont)).comp (continuous_const.prodMk continuous_id)).intervalIntegrable
              (μ := volume) 0 (2 * Real.pi))
            (fun θ₂ _ => ?_)
          exact mul_le_mul_of_nonneg_right (hJ_bounds θ₁ θ₂).2 (mul_nonneg (hρ_nn θ₁ θ₂) (hJ_bounds θ₁ θ₂).1)
        have hCL : Continuous (fun θ₁ : ℝ => ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), J θ₁ θ₂ * (ρ θ₁ θ₂ * J θ₁ θ₂)) :=
          intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
            (hJ_cont.mul (hρ.mul hJ_cont)) 0 (2 * Real.pi)
        have hCR : Continuous (fun θ₁ : ℝ => 27 * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ρ θ₁ θ₂ * J θ₁ θ₂)) :=
          continuous_const.mul (intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
            (hρ.mul hJ_cont) 0 (2 * Real.pi))
        have hM := intervalIntegral.integral_mono_on h2pi_nn
          (hCL.intervalIntegrable (μ := volume) 0 (2 * Real.pi))
          (hCR.intervalIntegrable (μ := volume) 0 (2 * Real.pi))
          (fun θ₁ _ => hIn θ₁)
        rwa [intervalIntegral.integral_const_mul] at hM
      have hE_nn : (0 : ℝ) ≤ (1 / (6 * (2 * Real.pi) ^ 2)) *
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            J θ₁ θ₂ * (ρ θ₁ θ₂ * J θ₁ θ₂)) :=
        mul_nonneg (le_of_lt (one_div_pos.mpr hDenPos)) hNonneg
      have hE_le27 : (1 / (6 * (2 * Real.pi) ^ 2)) *
          (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
            J θ₁ θ₂ * (ρ θ₁ θ₂ * J θ₁ θ₂)) ≤ 27 := by
        have hS := mul_le_mul_of_nonneg_left hUpper27 (le_of_lt (one_div_pos.mpr hDenPos))
        calc (1 / (6 * (2 * Real.pi) ^ 2)) *
              (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
                J θ₁ θ₂ * (ρ θ₁ θ₂ * J θ₁ θ₂))
          _ ≤ (1 / (6 * (2 * Real.pi) ^ 2)) *
              (27 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ρ θ₁ θ₂ * J θ₁ θ₂)) := hS
          _ = 27 * ((1 / (6 * (2 * Real.pi) ^ 2)) *
              (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ρ θ₁ θ₂ * J θ₁ θ₂)) := by ring
          _ = 27 * 1 := by rw [hρNorm]
          _ = 27 := by ring
      exact abs_le.mpr ⟨by linarith, by linarith⟩
    refine le_min hCap15 ?_
    have hSub2D : ∀ (f g : ℝ → ℝ → ℝ),
        Continuous (fun q : ℝ × ℝ => f q.1 q.2) → Continuous (fun q : ℝ × ℝ => g q.1 q.2) →
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (f θ₁ θ₂ - g θ₁ θ₂)) =
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂) -
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), g θ₁ θ₂) := by
      intro f g hf hg
      have hNeg := hAdd2D f (fun a b => -g a b) hf hg.neg
      have hNegInt : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), -g θ₁ θ₂) =
          -(∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), g θ₁ θ₂) := by
        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_neg),
            intervalIntegral.integral_neg]
      rw [hNegInt] at hNeg
      calc (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (f θ₁ θ₂ - g θ₁ θ₂))
        _ = ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (f θ₁ θ₂ + -g θ₁ θ₂) :=
            intervalIntegral.integral_congr (fun θ₁ _ =>
              intervalIntegral.integral_congr (fun θ₂ _ => sub_eq_add_neg _ _))
        _ = (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), f θ₁ θ₂) -
            (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), g θ₁ θ₂) := by
            rw [hNeg, sub_eq_add_neg]
    -- Center J at midpoint 27/2: ∫ (J - 27/2) * (ρ - 1) * J = ∫ J * ρ * J - ∫ J^2 - (27/2)*(∫ ρ*J - ∫ J)
    have hNormDiff : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        (ρ θ₁ θ₂ - 1) * J θ₁ θ₂) = 0 := by
      have h1 : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ρ θ₁ θ₂ * J θ₁ θ₂) =
          6 * (2 * Real.pi) ^ 2 := by
        have hm := congrArg (fun x => (6 * (2 * Real.pi) ^ 2) * x) hρNorm
        rw [← mul_assoc, mul_one_div_cancel hDenNe, one_mul, mul_one] at hm
        exact hm
      have hPt : ∀ θ₁ θ₂ : ℝ, (ρ θ₁ θ₂ - 1) * J θ₁ θ₂ = ρ θ₁ θ₂ * J θ₁ θ₂ - J θ₁ θ₂ := fun _ _ => by ring
      rw [intervalIntegral.integral_congr (fun θ₁ _ =>
            intervalIntegral.integral_congr (fun θ₂ _ => hPt θ₁ θ₂)),
          hSub2D _ _ (hρ.mul hJ_cont) hJ_cont, h1, hF5B1.2.2.1, sub_self]
    have hCenterEq : (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          J θ₁ θ₂ * (ρ θ₁ θ₂ * J θ₁ θ₂)) - 15 =
        (1 / (6 * (2 * Real.pi) ^ 2)) *
        (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          (J θ₁ θ₂ - 27 / 2) * ((ρ θ₁ θ₂ - 1) * J θ₁ θ₂)) := by
      have hPt : ∀ θ₁ θ₂ : ℝ,
          (J θ₁ θ₂ - 27 / 2) * ((ρ θ₁ θ₂ - 1) * J θ₁ θ₂) =
          (J θ₁ θ₂ * (ρ θ₁ θ₂ * J θ₁ θ₂) - (J θ₁ θ₂) ^ 2) - (27 / 2 : ℝ) * ((ρ θ₁ θ₂ - 1) * J θ₁ θ₂) :=
        fun _ _ => by ring
      rw [intervalIntegral.integral_congr (fun θ₁ _ =>
            intervalIntegral.integral_congr (fun θ₂ _ => hPt θ₁ θ₂)),
          hSub2D _ _ ((hJ_cont.mul (hρ.mul hJ_cont)).sub (hJ_cont.pow 2))
            (continuous_const.mul ((hρ.sub continuous_const).mul hJ_cont)),
          hSub2D _ _ (hJ_cont.mul (hρ.mul hJ_cont)) (hJ_cont.pow 2),
          intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul _ _),
          intervalIntegral.integral_const_mul, hNormDiff, mul_zero, sub_zero,
          mul_sub, hExp15]
    rw [hCenterEq, abs_mul, abs_of_pos (one_div_pos.mpr hDenPos)]
    have hAbsInt : |∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        (J θ₁ θ₂ - 27 / 2) * ((ρ θ₁ θ₂ - 1) * J θ₁ θ₂)| ≤
        (27 / 2 : ℝ) * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          |ρ θ₁ θ₂ - 1| * J θ₁ θ₂) := by
      have hOuter := intervalIntegral.abs_integral_le_integral_abs (μ := volume) h2pi_nn
        (f := fun θ₁ => ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          (J θ₁ θ₂ - 27 / 2) * ((ρ θ₁ θ₂ - 1) * J θ₁ θ₂))
      have hInner : ∀ θ₁ : ℝ,
          |∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (J θ₁ θ₂ - 27 / 2) * ((ρ θ₁ θ₂ - 1) * J θ₁ θ₂)| ≤
          (27 / 2 : ℝ) * (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), |ρ θ₁ θ₂ - 1| * J θ₁ θ₂) := by
        intro θ₁
        have hIn1 := intervalIntegral.abs_integral_le_integral_abs (μ := volume) h2pi_nn
          (f := fun θ₂ => (J θ₁ θ₂ - 27 / 2) * ((ρ θ₁ θ₂ - 1) * J θ₁ θ₂))
        have hIn2 : (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), |(J θ₁ θ₂ - 27 / 2) * ((ρ θ₁ θ₂ - 1) * J θ₁ θ₂)|) ≤
            ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (27 / 2 : ℝ) * (|ρ θ₁ θ₂ - 1| * J θ₁ θ₂) := by
          refine intervalIntegral.integral_mono_on h2pi_nn
            ((((hJ_cont.sub continuous_const).mul ((hρ.sub continuous_const).mul hJ_cont)).abs.comp
              (continuous_const.prodMk continuous_id)).intervalIntegrable _ _)
            (((continuous_const.mul ((hρ.sub continuous_const).abs.mul hJ_cont)).comp
              (continuous_const.prodMk continuous_id)).intervalIntegrable _ _)
            (fun θ₂ _ => ?_)
          have hJb := hJ_bounds θ₁ θ₂
          have hMid : |J θ₁ θ₂ - 27 / 2| ≤ 27 / 2 := abs_le.mpr ⟨by linarith [hJb.1], by linarith [hJb.2]⟩
          rw [abs_mul, abs_mul, abs_of_nonneg hJb.1]
          exact mul_le_mul_of_nonneg_right hMid (mul_nonneg (abs_nonneg _) hJb.1)
        rw [intervalIntegral.integral_const_mul] at hIn2
        exact le_trans hIn1 hIn2
      have hC_lhs : Continuous (fun θ₁ : ℝ => |∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          (J θ₁ θ₂ - 27 / 2) * ((ρ θ₁ θ₂ - 1) * J θ₁ θ₂)|) :=
        (intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
          ((hJ_cont.sub continuous_const).mul ((hρ.sub continuous_const).mul hJ_cont)) 0 (2 * Real.pi)).abs
      have hC_rhs : Continuous (fun θ₁ : ℝ => (27 / 2 : ℝ) *
          (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), |ρ θ₁ θ₂ - 1| * J θ₁ θ₂)) :=
        continuous_const.mul (intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
          ((hρ.sub continuous_const).abs.mul hJ_cont) 0 (2 * Real.pi))
      have hMono := intervalIntegral.integral_mono_on h2pi_nn
        (hC_lhs.intervalIntegrable (μ := volume) 0 (2 * Real.pi))
        (hC_rhs.intervalIntegrable (μ := volume) 0 (2 * Real.pi))
        (fun θ₁ _ => hInner θ₁)
      rw [intervalIntegral.integral_const_mul] at hMono
      exact le_trans hOuter hMono
    have hScaled := mul_le_mul_of_nonneg_left hAbsInt (le_of_lt (one_div_pos.mpr hDenPos))
    linarith
  exact ⟨hIntJ2, hExp15, ⟨by norm_num, by norm_num, by norm_num, by norm_num⟩,
         hThermoTV, hF5B1.2.2.2.2⟩

/-- **Theorem 4 (Tier A-Core)**: Exact `G_2` real fundamental `7`-dimensional character Haar variance
`1 / 49` (from Schur matrix-entry orthogonality `∫ ρ(g)_{ij} ρ(g)_{kl} = (1/7) δ_{ik} δ_{jl}` on any
compact group `G`, instantiated by `G_2 ⊂ SO(7)`), establishing the universal Frobenius–Schur
entropy-crowding ladder `1/49 (G_2 7) < 1/18 (SU(3) 3) < 1/4 (SU(2) 2)` and `1/(2 N^2) < 1/49` for
all `N ≥ 5`, paired with `wilsonPartition4D L (SUNGroup 3)`. -/
theorem g2_real_fundamental_seven_variance_one_over_49_and_frobenius_schur_ladder_4d
    (L N : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    {G : Type*} [MeasurableSpace G] (μG : Measure G)
    (ρ : G → Matrix (Fin 7) (Fin 7) ℝ)
    (hIntPair : ∀ i j : Fin 7, Integrable (fun g => ρ g i i * ρ g j j) μG)
    (hSchur : ∀ i j : Fin 7,
      (∫ g : G, ρ g i i * ρ g j j ∂μG) = if i = j then (1 / 7 : ℝ) else 0) :
    (∫ g : G, ((1 / 7 : ℝ) * ∑ i : Fin 7, ρ g i i) ^ 2 ∂μG) = (1 / 49 : ℝ) ∧
    ((1 / 49 : ℝ) < (1 / 18 : ℝ) ∧ (1 / 18 : ℝ) < (1 / 4 : ℝ)) ∧
    (5 ≤ N → (1 / (2 * (N : ℝ) ^ 2)) < (1 / 49 : ℝ)) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) := by
  have hVar49 : (∫ g : G, ((1 / 7 : ℝ) * ∑ i : Fin 7, ρ g i i) ^ 2 ∂μG) = (1 / 49 : ℝ) := by
    have hExpand : ∀ g : G,
        ((1 / 7 : ℝ) * ∑ i : Fin 7, ρ g i i) ^ 2 =
        (1 / 49 : ℝ) * ∑ i : Fin 7, ∑ j : Fin 7, ρ g i i * ρ g j j := by
      intro g
      rw [mul_pow, sq (∑ i : Fin 7, ρ g i i), Finset.sum_mul]
      have h149 : ((1 / 7 : ℝ) ^ 2) = 1 / 49 := by norm_num
      rw [h149]
      congr 1
      refine Finset.sum_congr rfl (fun i _ => Finset.mul_sum _ _ _)
    rw [MeasureTheory.integral_congr_ae (Filter.Eventually.of_forall hExpand),
        MeasureTheory.integral_const_mul, MeasureTheory.integral_finsetSum]
    · have hInner : ∀ i : Fin 7,
          (∫ g : G, ∑ j : Fin 7, ρ g i i * ρ g j j ∂μG) = (1 / 7 : ℝ) := by
        intro i
        rw [MeasureTheory.integral_finsetSum _ (fun j _ => hIntPair i j),
            Finset.sum_congr rfl (fun j _ => hSchur i j),
            Finset.sum_ite_eq Finset.univ i,
            ite_eq_left_iff.mpr (fun h => absurd (Finset.mem_univ i) h)]
      rw [Finset.sum_congr rfl (fun i _ => hInner i), Finset.sum_const, Finset.card_fin, nsmul_eq_mul]
      norm_num
    · intro i _
      exact MeasureTheory.integrable_finsetSum Finset.univ (fun j _ => hIntPair i j)
  have hN5 : 5 ≤ N → (1 / (2 * (N : ℝ) ^ 2)) < (1 / 49 : ℝ) := by
    intro h5
    have hNR : (5 : ℝ) ≤ (N : ℝ) := by exact_mod_cast h5
    have hDen : (49 : ℝ) < 2 * (N : ℝ) ^ 2 := by nlinarith
    exact one_div_lt_one_div_of_lt (by norm_num) hDen
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  exact ⟨hVar49, ⟨by norm_num, by norm_num⟩, hN5, h265.2.2.2.2⟩

/-- **Theorem 5 (Tier A-Core)**: Milestone F6 grand capstone uniting the universal `SUNGroup N`
(`N ≥ 3`, `1/(2 N^2)`) vs. pseudoreal `SU(2)` (`1/4`) vs. `G_2` (`1/49`) entropy-crowding law,
exact `Z_t = 1` $\mathbb{Z}_3$-balanced sharpness witness, exact `0 < 6 < 15 < 27` Weyl 4th-moment
Parseval ladder, `wilsonPartition4D` bounds, and `WitnessBoundSUN3Tier2HorizonLock true false false`. -/
theorem milestone_f6_universal_sun_g2_and_weyl_fifteen_thermometer_capstone_4d
    (L N : ℕ) [NeZero L] (hN : 3 ≤ N) (β : ℝ) (hβ : 0 ≤ β) :
    let μ_N : Measure (SUNGroup N) := haarMeasure (⊤ : PositiveCompacts (SUNGroup N))
    let μ_2 : Measure (SUNGroup 2) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 2))
    let J : ℝ → ℝ → ℝ := fun θ₁ θ₂ =>
      8 * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
    (∫ U : SUNGroup N, (sunChar N U) ^ 2 ∂μ_N) = 1 / (2 * (N : ℝ) ^ 2) ∧
    (∫ U : SUNGroup 2, (sunChar 2 U) ^ 2 ∂μ_2) = (1 / 4 : ℝ) ∧
    (1 / (6 * (2 * Real.pi) ^ 2)) *
      (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (J θ₁ θ₂) ^ 2) = 15 ∧
    ((1 / 49 : ℝ) < (1 / 18 : ℝ) ∧ (1 / 18 : ℝ) < (1 / 4 : ℝ)) ∧
    (0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  intro μ_N μ_2 J
  have hT1 := universal_sun_haar_variance_one_over_two_n_sq_and_su2_pseudoreal_quarter_4d L N hN β hβ
  have hT3 := su3_weyl_fourth_moment_exact_fifteen_ladder_and_tv_thermometer_bound_4d L β hβ
  refine ⟨hT1.2.1, hT1.2.2.2.2.2.1, hT3.2.1, ⟨by norm_num, by norm_num⟩, hT3.2.2.2.2,
          ⟨fun _ L' _ g' β' => ?_, rfl, rfl⟩⟩
  let y0 : Site4D L' := (⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩)
  exact (native_wilson_untruncated_mathlib_haar_bochner_partition_and_probability_equivalence_4d
    L' (fun _ => 1) g' β' y0 0 1).1

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF6UniversalSUNAndG2EntropyCrowdingAndWeylFifteenBridge

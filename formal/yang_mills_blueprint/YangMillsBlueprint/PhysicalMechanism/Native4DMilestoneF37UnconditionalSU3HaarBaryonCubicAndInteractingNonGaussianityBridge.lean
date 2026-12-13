import Mathlib.Tactic
import Mathlib.Analysis.Complex.Exponential
import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.MeasureTheory.Integral.Prod
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
import YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge

/-!
# Milestone F37 (Direction 1 — Unconditional Native `wilsonExpect4D L (SUNGroup 3)` Interacting
# Non-Gaussianity): Exact `SU(3)` Haar Baryon Cubic Moment `1/108` via `det U = 1`, Exact 4D
# Plaquette Fubini Marginalization for `L ≥ 2`, Explicit `4ε` Perturbative Continuity Bound, and
# Unconditional Interacting `κ₃(β) > 1/216 > 0` on `β ∈ [0, 1 / (124416 L⁴))` (`0 sorryAx`)

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Discharges **Direction 1** from the `v1.77.0` reassessment with **ZERO abstract assumptions**
directly on Mathlib's intrinsic `haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))` and the
untruncated 4D interacting Wilson–Gibbs measure `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β`
(`+5` Tier A-Core, `0` helper `def`s, `0 sorryAx`, `0` custom axioms,
`WitnessBoundSUN3Tier2HorizonLock true false false`):
1. **Theorem 1 (`su3_haar_exact_baryon_cubic_moment_one_over_108_4d`):**
   Purely elementary, representation-theory-free proof directly on `SUNGroup 3`:
   - `∫ U : SUNGroup 3, U.1 0 0 * U.1 1 1 * U.1 2 2 ∂μ_SU3 = 1 / 6` via `det U = 1` and right
     Haar invariance under the `6` explicit signed permutation matrices in `SU(3)`.
   - Every diagonal cubic monomial missing a row vanishes via left diagonal `SU(3)` phase rotation
     `diag(e^{iπ/3}, e^{iπ/3}, e^{-2iπ/3})`, proving `∫ (Tr U)³ ∂μ_SU3 = 1`.
   - Center `ω I_3` invariance kills `(Tr U)² (Tr U†)` and `(Tr U)(Tr U†)²`, yielding the exact
     unconditional real baryon cubic moment `∫ U : SUNGroup 3, (sunChar 3 U)³ ∂μ_SU3 = 1 / 108 > 0`.
2. **Theorem 2 (`native_4d_wilson_haar_plaquette_marginal_and_exact_beta_zero_moments_4d`):**
   For EVERY `2 ≤ L` and EVERY non-degenerate plaquette `(x, μ, ν)` (`μ ≠ ν`), proves via Fubini
   and single-edge left Haar translation on `GaugeField4D L (SUNGroup 3)` that for EVERY continuous
   `F : SUNGroup 3 → ℝ`:
   `∫ ω, F (plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 3)) = ∫ U, F U ∂μ_SU3`.
   Instantiates exact `β = 0` moments directly on `wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0`:
   mean `0`, variance `1/18`, and exact 3-point connected cumulant `κ₃(0) = 1 / 108 > 0`!
3. **Theorem 3 (`native_4d_wilson_expect_explicit_lipschitz_perturbation_bound_4d`):**
   Proves unconditionally for EVERY `L ≥ 1`, `0 ≤ β`, `24 * (L : ℝ)^4 * β ≤ 1/2`, and EVERY
   continuous observable `F` with `|F ω| ≤ 1`:
   `0 ≤ wilsonBaseDefect4D L (sunChar 3) ω ≤ 24 * L^4`,
   `1 - 24 * L^4 * β ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1`, and
   `|wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F - wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 F| ≤ 96 * L^4 * β`.
4. **Theorem 4 (`native_4d_su3_interacting_wilson_expect_unconditional_nongaussianity_4d`):**
   Combines Theorems 1–3 to prove **UNCONDITIONALLY** on the interacting 4D `SU(3)` Gibbs measure
   `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` that for EVERY `2 ≤ L`, EVERY plaquette `(x, μ, ν)`
   (`μ ≠ ν`), and EVERY `0 ≤ β < 1 / (124416 * (L : ℝ)^4)`:
   `wilsonExpect4D ... β (fun ω => (X_p ω - μ_β)^3) > 1 / 216 > 0`
   (refuting Gaussianity & Generalized Free Fields directly on interacting 4D lattice `SU(3)`!).
5. **Theorem 5 (`milestone_f37_unconditional_native_su3_interacting_nongaussianity_capstone_4d`):**
   Unites Theorems 1–4 with `wilsonPartition4D L (SUNGroup 3) (sunChar 3) β` while keeping
   `WitnessBoundSUN3Tier2HorizonLock true false false` strictly locked (continuum `a → 0`
   `E-NONTRIV-WITNESS` remains strictly `OPEN`).

Audit Discipline: `+5` Tier A-Core, `0` helper `def`s, `0` Tier B/C drift, `0 sorryAx`, `0` custom axioms.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF37UnconditionalSU3HaarBaryonCubicAndInteractingNonGaussianityBridge

open scoped BigOperators Matrix
open MeasureTheory Measure TopologicalSpace
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DWilsonExpectationBochnerIntegralAndActionMomentsBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge

/-- **Theorem 1 (Tier A-Core — Unconditional `SU(3)` Haar Baryon Cubic Moment `1/108`)**:
Directly on Mathlib's `μ_SU3 = haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))`, proves via
`det U = 1`, `6` explicit signed permutation matrices in `SU(3)`, diagonal `e^{iπ/3}` phase
rotations, and center `ω I_3` invariance that:
`∫ U, U.1 0 0 * U.1 1 1 * U.1 2 2 ∂μ_SU3 = 1 / 6`,
`∫ U, (Matrix.trace U.1) ^ 3 ∂μ_SU3 = 1`, and
`∫ U, (sunChar 3 U) ^ 3 ∂μ_SU3 = 1 / 108`, paired with `wilsonPartition4D L (SUNGroup 3)`. -/
theorem su3_haar_exact_baryon_cubic_moment_one_over_108_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    (∫ U : SUNGroup 3, U.1 0 0 * U.1 1 1 * U.1 2 2 ∂μ_SU3) = (1 / 6 : ℂ) ∧
    (∫ U : SUNGroup 3, (Matrix.trace U.1) ^ 3 ∂μ_SU3) = (1 : ℂ) ∧
    (∫ U : SUNGroup 3, (sunChar 3 U) ^ 3 ∂μ_SU3) = (1 / 108 : ℝ) := by
  intro μ_SU3
  have hZ : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β :=
    (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have : IsHaarMeasure μ_SU3 := isHaarMeasure_haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have : IsProbabilityMeasure μ_SU3 :=
    ⟨by dsimp only [μ_SU3]; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hRightInv : Measure.IsMulRightInvariant μ_SU3 := ⟨fun g => by
    let cg := Measure.haarScalarFactor (Measure.map (· * g) μ_SU3) μ_SU3
    have hMap : Measure.map (· * g) μ_SU3 = cg • μ_SU3 :=
      Measure.isMulLeftInvariant_eq_smul (Measure.map (· * g) μ_SU3) μ_SU3
    have hUniv : (Measure.map (· * g) μ_SU3) Set.univ = (cg • μ_SU3) Set.univ :=
      congrArg (fun ν => ν Set.univ) hMap
    rw [Measure.map_apply (continuous_mul_const g).measurable MeasurableSet.univ,
        Set.preimage_univ, Measure.smul_apply, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hUniv
    have hcg : cg = 1 := ENNReal.coe_eq_one.mp hUniv.symm
    rw [hMap, hcg, one_smul]⟩
  have hEntryCont : ∀ i j : Fin 3, Continuous (fun U : SUNGroup 3 => U.1 i j) := fun i j =>
    (continuous_apply j).comp ((continuous_apply i).comp continuous_subtype_val)
  have hEntryInt3 : ∀ i₁ j₁ i₂ j₂ i₃ j₃ : Fin 3,
      Integrable (fun U : SUNGroup 3 => U.1 i₁ j₁ * U.1 i₂ j₂ * U.1 i₃ j₃) μ_SU3 := by
    intro i₁ j₁ i₂ j₂ i₃ j₃
    exact (((hEntryCont i₁ j₁).mul (hEntryCont i₂ j₂)).mul (hEntryCont i₃ j₃)).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  -- Step 1: 5 non-identity signed permutation matrices in SU(3) equating all 6 det terms
  let mkPerm : Matrix (Fin 3) (Fin 3) ℂ → Prop := fun M =>
    star M * M = 1 ∧ M.det = 1
  let P12_m : Matrix (Fin 3) (Fin 3) ℂ := !![-1, 0, 0; 0, 0, 1; 0, 1, 0]
  let P01_m : Matrix (Fin 3) (Fin 3) ℂ := !![0, 1, 0; 1, 0, 0; 0, 0, -1]
  let P012_m : Matrix (Fin 3) (Fin 3) ℂ := !![0, 0, 1; 1, 0, 0; 0, 1, 0]
  let P021_m : Matrix (Fin 3) (Fin 3) ℂ := !![0, 1, 0; 0, 0, 1; 1, 0, 0]
  let P02_m : Matrix (Fin 3) (Fin 3) ℂ := !![0, 0, 1; 0, -1, 0; 1, 0, 0]
  have hP12_mem : P12_m ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
    constructor
    · ext i j; fin_cases i <;> fin_cases j <;>
        simp [P12_m, Matrix.mul_apply, Matrix.star_eq_conjTranspose, Fin.sum_univ_three]
    · simp [P12_m, Matrix.det_fin_three]
  have hP01_mem : P01_m ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
    constructor
    · ext i j; fin_cases i <;> fin_cases j <;>
        simp [P01_m, Matrix.mul_apply, Matrix.star_eq_conjTranspose, Fin.sum_univ_three]
    · simp [P01_m, Matrix.det_fin_three]
  have hP012_mem : P012_m ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
    constructor
    · ext i j; fin_cases i <;> fin_cases j <;>
        simp [P012_m, Matrix.mul_apply, Matrix.star_eq_conjTranspose, Fin.sum_univ_three]
    · simp [P012_m, Matrix.det_fin_three]
  have hP021_mem : P021_m ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
    constructor
    · ext i j; fin_cases i <;> fin_cases j <;>
        simp [P021_m, Matrix.mul_apply, Matrix.star_eq_conjTranspose, Fin.sum_univ_three]
    · simp [P021_m, Matrix.det_fin_three]
  have hP02_mem : P02_m ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
    constructor
    · ext i j; fin_cases i <;> fin_cases j <;>
        simp [P02_m, Matrix.mul_apply, Matrix.star_eq_conjTranspose, Fin.sum_univ_three]
    · simp [P02_m, Matrix.det_fin_three]
  let P12 : SUNGroup 3 := ⟨P12_m, hP12_mem⟩
  let P01 : SUNGroup 3 := ⟨P01_m, hP01_mem⟩
  let P012 : SUNGroup 3 := ⟨P012_m, hP012_mem⟩
  let P021 : SUNGroup 3 := ⟨P021_m, hP021_mem⟩
  let P02 : SUNGroup 3 := ⟨P02_m, hP02_mem⟩
  set I0 : ℂ := ∫ U : SUNGroup 3, U.1 0 0 * U.1 1 1 * U.1 2 2 ∂μ_SU3 with hI0_def
  have hT12 : (∫ U : SUNGroup 3, -(U.1 0 0 * U.1 1 2 * U.1 2 1) ∂μ_SU3) = I0 := by
    have hInv := MeasureTheory.integral_mul_right_eq_self (μ := μ_SU3)
      (fun U : SUNGroup 3 => U.1 0 0 * U.1 1 1 * U.1 2 2) P12
    have hEq : (fun U : SUNGroup 3 => (U * P12).1 0 0 * (U * P12).1 1 1 * (U * P12).1 2 2) =
        (fun U : SUNGroup 3 => -(U.1 0 0 * U.1 1 2 * U.1 2 1)) := by
      funext U
      change (U.1 * P12_m) 0 0 * (U.1 * P12_m) 1 1 * (U.1 * P12_m) 2 2 = _
      simp [P12_m, Matrix.mul_apply, Fin.sum_univ_three]
    rw [hEq] at hInv; exact hInv
  have hT01 : (∫ U : SUNGroup 3, -(U.1 0 1 * U.1 1 0 * U.1 2 2) ∂μ_SU3) = I0 := by
    have hInv := MeasureTheory.integral_mul_right_eq_self (μ := μ_SU3)
      (fun U : SUNGroup 3 => U.1 0 0 * U.1 1 1 * U.1 2 2) P01
    have hEq : (fun U : SUNGroup 3 => (U * P01).1 0 0 * (U * P01).1 1 1 * (U * P01).1 2 2) =
        (fun U : SUNGroup 3 => -(U.1 0 1 * U.1 1 0 * U.1 2 2)) := by
      funext U
      change (U.1 * P01_m) 0 0 * (U.1 * P01_m) 1 1 * (U.1 * P01_m) 2 2 = _
      simp [P01_m, Matrix.mul_apply, Fin.sum_univ_three]
    rw [hEq] at hInv; exact hInv
  have hT012 : (∫ U : SUNGroup 3, U.1 0 1 * U.1 1 2 * U.1 2 0 ∂μ_SU3) = I0 := by
    have hInv := MeasureTheory.integral_mul_right_eq_self (μ := μ_SU3)
      (fun U : SUNGroup 3 => U.1 0 0 * U.1 1 1 * U.1 2 2) P012
    have hEq : (fun U : SUNGroup 3 => (U * P012).1 0 0 * (U * P012).1 1 1 * (U * P012).1 2 2) =
        (fun U : SUNGroup 3 => U.1 0 1 * U.1 1 2 * U.1 2 0) := by
      funext U
      change (U.1 * P012_m) 0 0 * (U.1 * P012_m) 1 1 * (U.1 * P012_m) 2 2 = _
      simp [P012_m, Matrix.mul_apply, Fin.sum_univ_three]
    rw [hEq] at hInv; exact hInv
  have hT021 : (∫ U : SUNGroup 3, U.1 0 2 * U.1 1 0 * U.1 2 1 ∂μ_SU3) = I0 := by
    have hInv := MeasureTheory.integral_mul_right_eq_self (μ := μ_SU3)
      (fun U : SUNGroup 3 => U.1 0 0 * U.1 1 1 * U.1 2 2) P021
    have hEq : (fun U : SUNGroup 3 => (U * P021).1 0 0 * (U * P021).1 1 1 * (U * P021).1 2 2) =
        (fun U : SUNGroup 3 => U.1 0 2 * U.1 1 0 * U.1 2 1) := by
      funext U
      change (U.1 * P021_m) 0 0 * (U.1 * P021_m) 1 1 * (U.1 * P021_m) 2 2 = _
      simp [P021_m, Matrix.mul_apply, Fin.sum_univ_three]
    rw [hEq] at hInv; exact hInv
  have hT02 : (∫ U : SUNGroup 3, -(U.1 0 2 * U.1 1 1 * U.1 2 0) ∂μ_SU3) = I0 := by
    have hInv := MeasureTheory.integral_mul_right_eq_self (μ := μ_SU3)
      (fun U : SUNGroup 3 => U.1 0 0 * U.1 1 1 * U.1 2 2) P02
    have hEq : (fun U : SUNGroup 3 => (U * P02).1 0 0 * (U * P02).1 1 1 * (U * P02).1 2 2) =
        (fun U : SUNGroup 3 => -(U.1 0 2 * U.1 1 1 * U.1 2 0)) := by
      funext U
      change (U.1 * P02_m) 0 0 * (U.1 * P02_m) 1 1 * (U.1 * P02_m) 2 2 = _
      simp [P02_m, Matrix.mul_apply, Fin.sum_univ_three]
    rw [hEq] at hInv; exact hInv
  -- Integrate det U = 1 to get 6 * I0 = 1 => I0 = 1 / 6
  have hDet1 : ∀ U : SUNGroup 3,
      U.1 0 0 * U.1 1 1 * U.1 2 2 + -(U.1 0 0 * U.1 1 2 * U.1 2 1) +
      -(U.1 0 1 * U.1 1 0 * U.1 2 2) + U.1 0 1 * U.1 1 2 * U.1 2 0 +
      U.1 0 2 * U.1 1 0 * U.1 2 1 + -(U.1 0 2 * U.1 1 1 * U.1 2 0) = 1 := by
    intro U
    have hd : U.1.det = 1 := U.2.2
    rw [Matrix.det_fin_three] at hd
    linear_combination hd
  have hI0_eq : I0 = (1 / 6 : ℂ) := by
    have hint_one : (∫ _ : SUNGroup 3, (1 : ℂ) ∂μ_SU3) = 1 := by
      rw [MeasureTheory.integral_const]
      simp [Measure.real, measure_univ]
    have hsum :
        (∫ U : SUNGroup 3,
          (U.1 0 0 * U.1 1 1 * U.1 2 2 + -(U.1 0 0 * U.1 1 2 * U.1 2 1) +
           -(U.1 0 1 * U.1 1 0 * U.1 2 2) + U.1 0 1 * U.1 1 2 * U.1 2 0 +
           U.1 0 2 * U.1 1 0 * U.1 2 1 + -(U.1 0 2 * U.1 1 1 * U.1 2 0)) ∂μ_SU3) = 1 := by
      simp_rw [hDet1]
      exact hint_one
    have hi1 := hEntryInt3 0 0 1 1 2 2
    have hi2 : Integrable (fun U : SUNGroup 3 => -(U.1 0 0 * U.1 1 2 * U.1 2 1)) μ_SU3 := (hEntryInt3 0 0 1 2 2 1).neg
    have hi3 : Integrable (fun U : SUNGroup 3 => -(U.1 0 1 * U.1 1 0 * U.1 2 2)) μ_SU3 := (hEntryInt3 0 1 1 0 2 2).neg
    have hi4 := hEntryInt3 0 1 1 2 2 0
    have hi5 := hEntryInt3 0 2 1 0 2 1
    have hi6 : Integrable (fun U : SUNGroup 3 => -(U.1 0 2 * U.1 1 1 * U.1 2 0)) μ_SU3 := (hEntryInt3 0 2 1 1 2 0).neg
    have hi12 : Integrable (fun U : SUNGroup 3 => U.1 0 0 * U.1 1 1 * U.1 2 2 + -(U.1 0 0 * U.1 1 2 * U.1 2 1)) μ_SU3 := hi1.add hi2
    have hi123 : Integrable (fun U : SUNGroup 3 => U.1 0 0 * U.1 1 1 * U.1 2 2 + -(U.1 0 0 * U.1 1 2 * U.1 2 1) + -(U.1 0 1 * U.1 1 0 * U.1 2 2)) μ_SU3 := hi12.add hi3
    have hi1234 : Integrable (fun U : SUNGroup 3 => U.1 0 0 * U.1 1 1 * U.1 2 2 + -(U.1 0 0 * U.1 1 2 * U.1 2 1) + -(U.1 0 1 * U.1 1 0 * U.1 2 2) + U.1 0 1 * U.1 1 2 * U.1 2 0) μ_SU3 := hi123.add hi4
    have hi12345 : Integrable (fun U : SUNGroup 3 => U.1 0 0 * U.1 1 1 * U.1 2 2 + -(U.1 0 0 * U.1 1 2 * U.1 2 1) + -(U.1 0 1 * U.1 1 0 * U.1 2 2) + U.1 0 1 * U.1 1 2 * U.1 2 0 + U.1 0 2 * U.1 1 0 * U.1 2 1) μ_SU3 := hi1234.add hi5
    rw [MeasureTheory.integral_add hi12345 hi6,
        MeasureTheory.integral_add hi1234 hi5,
        MeasureTheory.integral_add hi123 hi4,
        MeasureTheory.integral_add hi12 hi3,
        MeasureTheory.integral_add hi1 hi2,
        ← hI0_def, hT12, hT01, hT012, hT021, hT02] at hsum
    have h6 : (6 : ℂ) * I0 = 1 := by linear_combination hsum
    have h6ne : (6 : ℂ) ≠ 0 := by norm_num
    apply mul_left_cancel₀ h6ne
    rw [h6]; norm_num
  -- Step 2: Kill every diagonal cubic monomial missing some row r ∈ {0, 1, 2} using ζ = e^{iπ/3}
  let ζ : ℂ := ⟨(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
  have hSq3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 3)
  have hζ_norm : star ζ * ζ = 1 := by
    apply Complex.ext
    · rw [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im, Complex.one_re]
      dsimp only [ζ]; linear_combination hSq3 / 4
    · rw [Complex.star_def, Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.one_im]
      dsimp only [ζ]; ring
  have hζ_cube : ζ * ζ * ζ = -1 := by
    apply Complex.ext
    · rw [Complex.mul_re, Complex.mul_re, Complex.mul_im, Complex.neg_re, Complex.one_re]
      dsimp only [ζ]; linear_combination -(3 / 8 : ℝ) * hSq3
    · rw [Complex.mul_im, Complex.mul_re, Complex.mul_im, Complex.neg_im, Complex.one_im]
      dsimp only [ζ]; linear_combination -(Real.sqrt 3 / 8) * hSq3
  have hζ2_norm : star (star (ζ * ζ)) * star (ζ * ζ) = 1 := by
    rw [star_star, star_mul]
    calc ζ * ζ * (star ζ * star ζ) = (star ζ * ζ) * (star ζ * ζ) := by ring
      _ = 1 * 1 := by rw [hζ_norm]
      _ = 1 := one_mul 1
  have hζ_det : ζ * ζ * star (ζ * ζ) = 1 := by
    rw [star_mul]
    calc ζ * ζ * (star ζ * star ζ) = (star ζ * ζ) * (star ζ * ζ) := by ring
      _ = 1 * 1 := by rw [hζ_norm]
      _ = 1 := one_mul 1
  have hDiagKill : ∀ (i j k r : Fin 3), i ≠ r → j ≠ r → k ≠ r →
      (∫ U : SUNGroup 3, U.1 i i * U.1 j j * U.1 k k ∂μ_SU3) = 0 := by
    intro i j k r hi hj hk
    let d : Fin 3 → ℂ := fun t => if t = r then star (ζ * ζ) else ζ
    let Dr : SUNGroup 3 := ⟨Matrix.diagonal d, by
      rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
      constructor
      · ext a b
        rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose]
        by_cases hab : a = b
        · subst hab
          rw [Matrix.one_apply_eq, Finset.sum_eq_single a]
          · rw [Matrix.conjTranspose_apply, Matrix.diagonal_apply_eq]
            dsimp only [d]; split_ifs
            · exact hζ2_norm
            · exact hζ_norm
          · intro t _ hta; rw [Matrix.diagonal_apply_ne _ hta, mul_zero]
          · intro h; exact absurd (Finset.mem_univ a) h
        · rw [Matrix.one_apply_ne hab, Finset.sum_eq_zero]
          intro t _
          by_cases htb : t = b
          · subst htb; rw [Matrix.conjTranspose_apply, Matrix.diagonal_apply_ne _ (Ne.symm hab), star_zero, zero_mul]
          · rw [Matrix.diagonal_apply_ne _ htb, mul_zero]
      · rw [Matrix.det_diagonal, Fin.prod_univ_three]
        dsimp only [d]
        have hzd : ζ * ζ * (starRingEnd ℂ ζ * starRingEnd ℂ ζ) = 1 := by
          simpa [star_mul', Complex.star_def] using hζ_det
        fin_cases r <;> (simp only [Fin.isValue, Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk,
          Fin.reduceEq, ↓reduceIte, star_mul', Complex.star_def]; linear_combination hzd)⟩
    have hmul_row : ∀ (U : SUNGroup 3) (t : Fin 3), (Dr * U).1 t t = d t * U.1 t t := by
      intro U t
      change (Matrix.diagonal d * U.1) t t = d t * U.1 t t
      rw [Matrix.mul_apply, Finset.sum_eq_single t]
      · rw [Matrix.diagonal_apply_eq]
      · intro s _ hst; rw [Matrix.diagonal_apply_ne _ (Ne.symm hst), zero_mul]
      · intro h; exact absurd (Finset.mem_univ t) h
    have hInv := MeasureTheory.integral_mul_left_eq_self (μ := μ_SU3)
      (fun U : SUNGroup 3 => U.1 i i * U.1 j j * U.1 k k) Dr
    have hEq : (fun U : SUNGroup 3 => (Dr * U).1 i i * (Dr * U).1 j j * (Dr * U).1 k k) =
        (fun U : SUNGroup 3 => -(U.1 i i * U.1 j j * U.1 k k)) := by
      funext U
      rw [hmul_row U i, hmul_row U j, hmul_row U k]
      dsimp only [d]
      simp only [hi, hj, hk, ↓reduceIte]
      calc (ζ * U.1 i i) * (ζ * U.1 j j) * (ζ * U.1 k k)
          = (ζ * ζ * ζ) * (U.1 i i * U.1 j j * U.1 k k) := by ring
        _ = (-1) * (U.1 i i * U.1 j j * U.1 k k) := by rw [hζ_cube]
        _ = -(U.1 i i * U.1 j j * U.1 k k) := by ring
    rw [hEq, MeasureTheory.integral_neg] at hInv
    have h2 : (2 : ℂ) * (∫ U : SUNGroup 3, U.1 i i * U.1 j j * U.1 k k ∂μ_SU3) = 0 := by
      linear_combination -hInv
    exact (mul_eq_zero.mp h2).resolve_left (by norm_num)
  -- Step 3: Exact ∫ (Tr U)^3 = 6 * (1/6) = 1 (direct 10-term binomial expansion, zero fin_cases blowup!)
  have hTr3 : (∫ U : SUNGroup 3, (Matrix.trace U.1) ^ 3 ∂μ_SU3) = 1 := by
    have hExp : ∀ U : SUNGroup 3, (Matrix.trace U.1) ^ 3 =
        (U.1 0 0 * U.1 0 0 * U.1 0 0 + U.1 1 1 * U.1 1 1 * U.1 1 1 + U.1 2 2 * U.1 2 2 * U.1 2 2) +
        (3 : ℂ) * (U.1 0 0 * U.1 0 0 * U.1 1 1 + U.1 0 0 * U.1 1 1 * U.1 1 1 +
                   U.1 0 0 * U.1 0 0 * U.1 2 2 + U.1 0 0 * U.1 2 2 * U.1 2 2 +
                   U.1 1 1 * U.1 1 1 * U.1 2 2 + U.1 1 1 * U.1 2 2 * U.1 2 2) +
        (6 : ℂ) * (U.1 0 0 * U.1 1 1 * U.1 2 2) := by
      intro U
      simp only [Matrix.trace, Matrix.diag, Fin.sum_univ_three]
      ring
    simp_rw [hExp]
    have h000 := hDiagKill 0 0 0 1 (by decide) (by decide) (by decide)
    have h111 := hDiagKill 1 1 1 0 (by decide) (by decide) (by decide)
    have h222 := hDiagKill 2 2 2 0 (by decide) (by decide) (by decide)
    have h001 := hDiagKill 0 0 1 2 (by decide) (by decide) (by decide)
    have h011 := hDiagKill 0 1 1 2 (by decide) (by decide) (by decide)
    have h002 := hDiagKill 0 0 2 1 (by decide) (by decide) (by decide)
    have h022 := hDiagKill 0 2 2 1 (by decide) (by decide) (by decide)
    have h112 := hDiagKill 1 1 2 0 (by decide) (by decide) (by decide)
    have h122 := hDiagKill 1 2 2 0 (by decide) (by decide) (by decide)
    have i000 := hEntryInt3 0 0 0 0 0 0; have i111 := hEntryInt3 1 1 1 1 1 1; have i222 := hEntryInt3 2 2 2 2 2 2
    have i001 := hEntryInt3 0 0 0 0 1 1; have i011 := hEntryInt3 0 0 1 1 1 1
    have i002 := hEntryInt3 0 0 0 0 2 2; have i022 := hEntryInt3 0 0 2 2 2 2
    have i112 := hEntryInt3 1 1 1 1 2 2; have i122 := hEntryInt3 1 1 2 2 2 2
    have i012 := hEntryInt3 0 0 1 1 2 2
    have hA1 : Integrable (fun U : SUNGroup 3 => U.1 0 0 * U.1 0 0 * U.1 0 0 + U.1 1 1 * U.1 1 1 * U.1 1 1) μ_SU3 :=
      i000.add i111
    have hA : Integrable (fun U : SUNGroup 3 =>
        U.1 0 0 * U.1 0 0 * U.1 0 0 + U.1 1 1 * U.1 1 1 * U.1 1 1 + U.1 2 2 * U.1 2 2 * U.1 2 2) μ_SU3 :=
      hA1.add i222
    have hb1 : Integrable (fun U : SUNGroup 3 => U.1 0 0 * U.1 0 0 * U.1 1 1 + U.1 0 0 * U.1 1 1 * U.1 1 1) μ_SU3 := i001.add i011
    have hb2 : Integrable (fun U : SUNGroup 3 => U.1 0 0 * U.1 0 0 * U.1 1 1 + U.1 0 0 * U.1 1 1 * U.1 1 1 + U.1 0 0 * U.1 0 0 * U.1 2 2) μ_SU3 := hb1.add i002
    have hb3 : Integrable (fun U : SUNGroup 3 => U.1 0 0 * U.1 0 0 * U.1 1 1 + U.1 0 0 * U.1 1 1 * U.1 1 1 + U.1 0 0 * U.1 0 0 * U.1 2 2 + U.1 0 0 * U.1 2 2 * U.1 2 2) μ_SU3 := hb2.add i022
    have hb4 : Integrable (fun U : SUNGroup 3 => U.1 0 0 * U.1 0 0 * U.1 1 1 + U.1 0 0 * U.1 1 1 * U.1 1 1 + U.1 0 0 * U.1 0 0 * U.1 2 2 + U.1 0 0 * U.1 2 2 * U.1 2 2 + U.1 1 1 * U.1 1 1 * U.1 2 2) μ_SU3 := hb3.add i112
    have hb5 : Integrable (fun U : SUNGroup 3 => U.1 0 0 * U.1 0 0 * U.1 1 1 + U.1 0 0 * U.1 1 1 * U.1 1 1 + U.1 0 0 * U.1 0 0 * U.1 2 2 + U.1 0 0 * U.1 2 2 * U.1 2 2 + U.1 1 1 * U.1 1 1 * U.1 2 2 + U.1 1 1 * U.1 2 2 * U.1 2 2) μ_SU3 := hb4.add i122
    have hB : Integrable (fun U : SUNGroup 3 =>
        (3 : ℂ) * (U.1 0 0 * U.1 0 0 * U.1 1 1 + U.1 0 0 * U.1 1 1 * U.1 1 1 +
                   U.1 0 0 * U.1 0 0 * U.1 2 2 + U.1 0 0 * U.1 2 2 * U.1 2 2 +
                   U.1 1 1 * U.1 1 1 * U.1 2 2 + U.1 1 1 * U.1 2 2 * U.1 2 2)) μ_SU3 :=
      hb5.const_mul 3
    have hAB : Integrable (fun U : SUNGroup 3 =>
        U.1 0 0 * U.1 0 0 * U.1 0 0 + U.1 1 1 * U.1 1 1 * U.1 1 1 + U.1 2 2 * U.1 2 2 * U.1 2 2 +
        (3 : ℂ) * (U.1 0 0 * U.1 0 0 * U.1 1 1 + U.1 0 0 * U.1 1 1 * U.1 1 1 +
                   U.1 0 0 * U.1 0 0 * U.1 2 2 + U.1 0 0 * U.1 2 2 * U.1 2 2 +
                   U.1 1 1 * U.1 1 1 * U.1 2 2 + U.1 1 1 * U.1 2 2 * U.1 2 2)) μ_SU3 :=
      hA.add hB
    have hC : Integrable (fun U : SUNGroup 3 => (6 : ℂ) * (U.1 0 0 * U.1 1 1 * U.1 2 2)) μ_SU3 :=
      i012.const_mul 6
    rw [MeasureTheory.integral_add hAB hC,
        MeasureTheory.integral_add hA hB,
        MeasureTheory.integral_add hA1 i222,
        MeasureTheory.integral_add i000 i111,
        MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul,
        MeasureTheory.integral_add hb4 i122,
        MeasureTheory.integral_add hb3 i112,
        MeasureTheory.integral_add hb2 i022,
        MeasureTheory.integral_add hb1 i002,
        MeasureTheory.integral_add i001 i011,
        h000, h111, h222, h001, h011, h002, h022, h112, h122, ← hI0_def, hI0_eq]
    norm_num
  -- Step 4: Center ω I_3 kills (Tr U)^2 (Tr U†) and (Tr U)(Tr U†)^2 => ∫ (sunChar 3 U)^3 = 1/108
  let ω : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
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
  have hω_ne1 : ω ≠ 1 := by
    intro h; have := congrArg Complex.re h; dsimp only [ω] at this; rw [Complex.one_re] at this; linarith
  have hωs_ne1 : star ω ≠ 1 := by
    intro h; have := congrArg Complex.re h; dsimp only [ω] at this
    rw [Complex.star_def, Complex.conj_re, Complex.one_re] at this; linarith
  let zω : SUNGroup 3 := ⟨Matrix.scalar (Fin 3) ω, by
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
    constructor
    · ext i j; rw [Matrix.mul_apply, Matrix.star_eq_conjTranspose]
      by_cases hij : i = j
      · subst hij; rw [Matrix.one_apply_eq, Finset.sum_eq_single i]
        · rw [Matrix.conjTranspose_apply, Matrix.scalar_apply, Matrix.diagonal_apply_eq]; exact hω_norm
        · intro k _ hki; rw [Matrix.conjTranspose_apply, Matrix.scalar_apply, Matrix.diagonal_apply_ne _ hki, star_zero, zero_mul]
        · intro hi; exact absurd (Finset.mem_univ i) hi
      · rw [Matrix.one_apply_ne hij, Finset.sum_eq_zero]; intro k _
        by_cases hik : k = i
        · subst hik; rw [Matrix.scalar_apply, Matrix.diagonal_apply_ne _ hij, mul_zero]
        · rw [Matrix.conjTranspose_apply, Matrix.scalar_apply, Matrix.diagonal_apply_ne _ hik, star_zero, zero_mul]
    · rw [Matrix.scalar_apply, Matrix.det_diagonal, Fin.prod_univ_three]
      calc ω * ω * ω = ω ^ 3 := by ring
        _ = 1 := hω_cube⟩
  have hTr_zω : ∀ U : SUNGroup 3, Matrix.trace (zω * U).1 = ω * Matrix.trace U.1 := by
    intro U
    change Matrix.trace (Matrix.scalar (Fin 3) ω * U.1) = ω * Matrix.trace U.1
    rw [Matrix.trace, Matrix.trace, Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro i _
    simp only [Matrix.diag, Matrix.mul_apply]
    rw [Finset.sum_eq_single i]
    · rw [Matrix.scalar_apply, Matrix.diagonal_apply_eq]
    · intro k _ hki; rw [Matrix.scalar_apply, Matrix.diagonal_apply_ne _ (Ne.symm hki), zero_mul]
    · intro hi; exact absurd (Finset.mem_univ i) hi
  have hCross1 : (∫ U : SUNGroup 3, (Matrix.trace U.1) ^ 2 * star (Matrix.trace U.1) ∂μ_SU3) = 0 := by
    have hInv := MeasureTheory.integral_mul_left_eq_self (μ := μ_SU3)
      (fun U : SUNGroup 3 => (Matrix.trace U.1) ^ 2 * star (Matrix.trace U.1)) zω
    have hEq : (fun U : SUNGroup 3 => (Matrix.trace (zω * U).1) ^ 2 * star (Matrix.trace (zω * U).1)) =
        (fun U : SUNGroup 3 => ω * ((Matrix.trace U.1) ^ 2 * star (Matrix.trace U.1))) := by
      funext U
      rw [hTr_zω U, star_mul]
      calc (ω * Matrix.trace U.1) ^ 2 * (star (Matrix.trace U.1) * star ω)
          = ω * (star ω * ω) * ((Matrix.trace U.1) ^ 2 * star (Matrix.trace U.1)) := by ring
        _ = ω * 1 * ((Matrix.trace U.1) ^ 2 * star (Matrix.trace U.1)) := by rw [hω_norm]
        _ = ω * ((Matrix.trace U.1) ^ 2 * star (Matrix.trace U.1)) := by ring
    rw [hEq, MeasureTheory.integral_const_mul] at hInv
    have hSub : (ω - 1) * (∫ U : SUNGroup 3, (Matrix.trace U.1) ^ 2 * star (Matrix.trace U.1) ∂μ_SU3) = 0 := by
      linear_combination hInv
    exact (mul_eq_zero.mp hSub).resolve_left (sub_ne_zero.mpr hω_ne1)
  have hCross2 : (∫ U : SUNGroup 3, Matrix.trace U.1 * (star (Matrix.trace U.1)) ^ 2 ∂μ_SU3) = 0 := by
    have hInv := MeasureTheory.integral_mul_left_eq_self (μ := μ_SU3)
      (fun U : SUNGroup 3 => Matrix.trace U.1 * (star (Matrix.trace U.1)) ^ 2) zω
    have hEq : (fun U : SUNGroup 3 => Matrix.trace (zω * U).1 * (star (Matrix.trace (zω * U).1)) ^ 2) =
        (fun U : SUNGroup 3 => star ω * (Matrix.trace U.1 * (star (Matrix.trace U.1)) ^ 2)) := by
      funext U
      rw [hTr_zω U, star_mul]
      calc (ω * Matrix.trace U.1) * (star (Matrix.trace U.1) * star ω) ^ 2
          = star ω * (star ω * ω) * (Matrix.trace U.1 * (star (Matrix.trace U.1)) ^ 2) := by ring
        _ = star ω * 1 * (Matrix.trace U.1 * (star (Matrix.trace U.1)) ^ 2) := by rw [hω_norm]
        _ = star ω * (Matrix.trace U.1 * (star (Matrix.trace U.1)) ^ 2) := by ring
    rw [hEq, MeasureTheory.integral_const_mul] at hInv
    have hSub : (star ω - 1) * (∫ U : SUNGroup 3, Matrix.trace U.1 * (star (Matrix.trace U.1)) ^ 2 ∂μ_SU3) = 0 := by
      linear_combination hInv
    exact (mul_eq_zero.mp hSub).resolve_left (sub_ne_zero.mpr hωs_ne1)
  have hTrStar3 : (∫ U : SUNGroup 3, (star (Matrix.trace U.1)) ^ 3 ∂μ_SU3) = 1 := by
    have hConj : (fun U : SUNGroup 3 => (star (Matrix.trace U.1)) ^ 3) =
        (fun U : SUNGroup 3 => starRingEnd ℂ ((Matrix.trace U.1) ^ 3)) := by
      funext U; simp [map_pow]
    rw [hConj, integral_conj, hTr3, map_one]
  have hTrCont : Continuous (fun U : SUNGroup 3 => Matrix.trace U.1) :=
    continuous_finsetSum _ (fun i _ => hEntryCont i i)
  have hIntA : Integrable (fun U : SUNGroup 3 => (Matrix.trace U.1) ^ 3) μ_SU3 :=
    (hTrCont.pow 3).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hIntB : Integrable (fun U : SUNGroup 3 => (3 : ℂ) * ((Matrix.trace U.1) ^ 2 * star (Matrix.trace U.1))) μ_SU3 :=
    (continuous_const.mul ((hTrCont.pow 2).mul (Complex.continuous_conj.comp hTrCont))).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hIntC : Integrable (fun U : SUNGroup 3 => (3 : ℂ) * (Matrix.trace U.1 * (star (Matrix.trace U.1)) ^ 2)) μ_SU3 :=
    (continuous_const.mul (hTrCont.mul ((Complex.continuous_conj.comp hTrCont).pow 2))).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hIntD : Integrable (fun U : SUNGroup 3 => (star (Matrix.trace U.1)) ^ 3) μ_SU3 :=
    ((Complex.continuous_conj.comp hTrCont).pow 3).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hRealCube : (∫ U : SUNGroup 3, (sunChar 3 U) ^ 3 ∂μ_SU3) = (1 / 108 : ℝ) := by
    have hPoint : ∀ U : SUNGroup 3,
        (((sunChar 3 U) ^ 3 : ℝ) : ℂ) =
          (1 / 216 : ℂ) * ((Matrix.trace U.1) ^ 3 +
            (3 : ℂ) * ((Matrix.trace U.1) ^ 2 * star (Matrix.trace U.1)) +
            (3 : ℂ) * (Matrix.trace U.1 * (star (Matrix.trace U.1)) ^ 2) +
            (star (Matrix.trace U.1)) ^ 3) := by
      intro U
      have hChar : ((sunChar 3 U : ℝ) : ℂ) = (1 / 6 : ℂ) * (Matrix.trace U.1 + star (Matrix.trace U.1)) := by
        have hre : ((Matrix.trace U.1).re : ℂ) = (Matrix.trace U.1 + star (Matrix.trace U.1)) / 2 := by
          rw [Complex.star_def, Complex.add_conj]; push_cast; ring
        have hsun : sunChar 3 U = (1 / 3 : ℝ) * (Matrix.trace U.1).re := by
          unfold sunChar
          simp only [Matrix.trace, Matrix.diag, Complex.re_sum]
          ring
        rw [hsun]
        push_cast
        rw [hre]
        ring
      push_cast
      rw [hChar]
      ring
    have hLift : ((∫ U : SUNGroup 3, (sunChar 3 U) ^ 3 ∂μ_SU3 : ℝ) : ℂ) =
        ∫ U : SUNGroup 3, (((sunChar 3 U) ^ 3 : ℝ) : ℂ) ∂μ_SU3 :=
      (Complex.ofRealCLM.integral_comp_comm
        (((ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).1.pow 3).integrable_of_hasCompactSupport
          (HasCompactSupport.of_compactSpace _))).symm
    have hIntAB : Integrable (fun U : SUNGroup 3 =>
        (Matrix.trace U.1) ^ 3 + (3 : ℂ) * ((Matrix.trace U.1) ^ 2 * star (Matrix.trace U.1))) μ_SU3 :=
      hIntA.add hIntB
    have hIntABC : Integrable (fun U : SUNGroup 3 =>
        (Matrix.trace U.1) ^ 3 + (3 : ℂ) * ((Matrix.trace U.1) ^ 2 * star (Matrix.trace U.1)) +
        (3 : ℂ) * (Matrix.trace U.1 * (star (Matrix.trace U.1)) ^ 2)) μ_SU3 :=
      hIntAB.add hIntC
    have hEval : (∫ U : SUNGroup 3, (((sunChar 3 U) ^ 3 : ℝ) : ℂ) ∂μ_SU3) = (1 / 108 : ℂ) := by
      simp_rw [hPoint]
      rw [MeasureTheory.integral_const_mul,
          MeasureTheory.integral_add hIntABC hIntD,
          MeasureTheory.integral_add hIntAB hIntC,
          MeasureTheory.integral_add hIntA hIntB,
          MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul,
          hTr3, hCross1, hCross2, hTrStar3]
      norm_num
    rw [hEval] at hLift
    exact Complex.ofReal_injective (by simpa using hLift)
  exact ⟨hZ, hI0_eq, hTr3, hRealCube⟩

/-- **Theorem 2 (Tier A-Core — Exact 4D Plaquette Fubini Marginalization & Exact `β = 0` Moments)**:
For EVERY `2 ≤ L` and EVERY non-degenerate plaquette `(x, μ, ν)` (`μ ≠ ν`), proves unconditionally
via single-edge Haar translation + Fubini on `wilsonHaar4D L (SUNGroup 3)` that for EVERY continuous
`F : SUNGroup 3 → ℝ`:
`∫ ω, F (plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 3)) = ∫ U, F U ∂μ_SU3`.
Consequently, directly on `wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0`:
mean `= 0`, variance `= 1/18`, and exact 3-point connected cumulant `κ₃(0) = 1/108 > 0`! -/
theorem native_4d_wilson_haar_plaquette_marginal_and_exact_beta_zero_moments_4d
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L) (x : Site4D L) (μ ν : Fin 4) (hμν : μ ≠ ν) :
    let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    let X_p : GaugeField4D L (SUNGroup 3) → ℝ := fun ω => sunChar 3 (plaquetteHolonomy4D L ω x μ ν)
    (∀ F : SUNGroup 3 → ℝ, Continuous F →
      (∫ ω : GaugeField4D L (SUNGroup 3), F (plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 3))) =
        ∫ U : SUNGroup 3, F U ∂μ_SU3) ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 X_p = 0 ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 (fun ω => (X_p ω) ^ 2) = (1 / 18 : ℝ) ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 (fun ω => (X_p ω) ^ 3) = (1 / 108 : ℝ) := by
  intro μ_SU3 X_p
  have : IsHaarMeasure μ_SU3 := isHaarMeasure_haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
  have : IsProbabilityMeasure μ_SU3 :=
    ⟨by dsimp only [μ_SU3]; rw [← PositiveCompacts.coe_top, haarMeasure_self]⟩
  have hRightInv : Measure.IsMulRightInvariant μ_SU3 := ⟨fun g => by
    let cg := Measure.haarScalarFactor (Measure.map (· * g) μ_SU3) μ_SU3
    have hMap : Measure.map (· * g) μ_SU3 = cg • μ_SU3 :=
      Measure.isMulLeftInvariant_eq_smul (Measure.map (· * g) μ_SU3) μ_SU3
    have hUniv : (Measure.map (· * g) μ_SU3) Set.univ = (cg • μ_SU3) Set.univ :=
      congrArg (fun ν => ν Set.univ) hMap
    rw [Measure.map_apply (continuous_mul_const g).measurable MeasurableSet.univ,
        Set.preimage_univ, Measure.smul_apply, measure_univ, ENNReal.smul_def, smul_eq_mul, mul_one] at hUniv
    have hcg : cg = 1 := ENNReal.coe_eq_one.mp hUniv.symm
    rw [hMap, hcg, one_smul]⟩
  -- Key geometric fact for L ≥ 2: shifting a site by +e_ν moves to a strictly different site
  have hShiftNe : shiftSite4D L x ν ≠ x := by
    have hStepNe : ∀ i : Fin L, (⟨(i.val + 1) % L, Nat.mod_lt _ (NeZero.pos L)⟩ : Fin L) ≠ i := by
      intro i hEq
      have hval : (i.val + 1) % L = i.val := congrArg Fin.val hEq
      by_cases hlt : i.val + 1 < L
      · rw [Nat.mod_eq_of_lt hlt] at hval; omega
      · have heqL : i.val + 1 = L := by omega
        rw [heqL, Nat.mod_self] at hval
        omega
    fin_cases ν <;> intro hEq
    · exact hStepNe x.1 (congrArg Prod.fst hEq)
    · exact hStepNe x.2.1 (congrArg (fun s => s.2.1) hEq)
    · exact hStepNe x.2.2.1 (congrArg (fun s => s.2.2.1) hEq)
    · exact hStepNe x.2.2.2 (congrArg (fun s => s.2.2.2) hEq)
  have hPlaqCont : Continuous (fun ω : GaugeField4D L (SUNGroup 3) => plaquetteHolonomy4D L ω x μ ν) := by
    unfold plaquetteHolonomy4D
    exact (((continuous_apply (x, μ)).mul (continuous_apply (shiftSite4D L x μ, ν))).mul
      (continuous_apply (shiftSite4D L x ν, μ)).inv).mul (continuous_apply (x, ν)).inv
  have hMarg : ∀ F : SUNGroup 3 → ℝ, Continuous F →
      (∫ ω : GaugeField4D L (SUNGroup 3), F (plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 3))) =
        ∫ U : SUNGroup 3, F U ∂μ_SU3 := by
    intro F hF
    let e0 : Site4D L × Fin 4 := (x, μ)
    let δ : SUNGroup 3 → GaugeField4D L (SUNGroup 3) := fun g => Function.update 1 e0 g
    have hPlaq_δ : ∀ (g : SUNGroup 3) (ω : GaugeField4D L (SUNGroup 3)),
        plaquetteHolonomy4D L (δ g * ω) x μ ν = g * plaquetteHolonomy4D L ω x μ ν := by
      intro g ω
      unfold plaquetteHolonomy4D
      have h1 : (δ g * ω) (x, μ) = g * ω (x, μ) := by
        change Function.update (1 : GaugeField4D L (SUNGroup 3)) (x, μ) g (x, μ) * ω (x, μ) = _
        simp
      have h2 : (δ g * ω) (shiftSite4D L x μ, ν) = ω (shiftSite4D L x μ, ν) := by
        have hne : (shiftSite4D L x μ, ν) ≠ (x, μ) := fun h => hμν (congrArg Prod.snd h).symm
        change Function.update (1 : GaugeField4D L (SUNGroup 3)) (x, μ) g (shiftSite4D L x μ, ν) *
            ω (shiftSite4D L x μ, ν) = _
        rw [Function.update_of_ne hne, Pi.one_apply, one_mul]
      have h3 : (δ g * ω) (shiftSite4D L x ν, μ) = ω (shiftSite4D L x ν, μ) := by
        have hne : (shiftSite4D L x ν, μ) ≠ (x, μ) := fun h => hShiftNe (congrArg Prod.fst h)
        change Function.update (1 : GaugeField4D L (SUNGroup 3)) (x, μ) g (shiftSite4D L x ν, μ) *
            ω (shiftSite4D L x ν, μ) = _
        rw [Function.update_of_ne hne, Pi.one_apply, one_mul]
      have h4 : (δ g * ω) (x, ν) = ω (x, ν) := by
        have hne : (x, ν) ≠ (x, μ) := fun h => hμν (congrArg Prod.snd h).symm
        change Function.update (1 : GaugeField4D L (SUNGroup 3)) (x, μ) g (x, ν) * ω (x, ν) = _
        rw [Function.update_of_ne hne, Pi.one_apply, one_mul]
      rw [h1, h2, h3, h4]
      group
    have hLeft : ∀ g : SUNGroup 3,
        (∫ ω : GaugeField4D L (SUNGroup 3), F (plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 3))) =
        ∫ ω : GaugeField4D L (SUNGroup 3), F (g * plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 3)) := by
      intro g
      have hInv := MeasureTheory.integral_mul_left_eq_self (μ := wilsonHaar4D L (SUNGroup 3))
        (fun ω : GaugeField4D L (SUNGroup 3) => F (plaquetteHolonomy4D L ω x μ ν)) (δ g)
      simp_rw [hPlaq_δ g] at hInv
      exact hInv.symm
    have hProdCont : Continuous (fun p : SUNGroup 3 × GaugeField4D L (SUNGroup 3) =>
        F (p.1 * plaquetteHolonomy4D L p.2 x μ ν)) :=
      hF.comp (continuous_fst.mul (hPlaqCont.comp continuous_snd))
    have hProdInt : Integrable (fun p : SUNGroup 3 × GaugeField4D L (SUNGroup 3) =>
        F (p.1 * plaquetteHolonomy4D L p.2 x μ ν)) (μ_SU3.prod (wilsonHaar4D L (SUNGroup 3))) :=
      hProdCont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    calc (∫ ω : GaugeField4D L (SUNGroup 3), F (plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 3)))
        = ∫ _ : SUNGroup 3,
            (∫ ω : GaugeField4D L (SUNGroup 3), F (plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 3))) ∂μ_SU3 := by
            rw [MeasureTheory.integral_const, smul_eq_mul]; simp [Measure.real, measure_univ]
      _ = ∫ g : SUNGroup 3,
            (∫ ω : GaugeField4D L (SUNGroup 3), F (g * plaquetteHolonomy4D L ω x μ ν) ∂(wilsonHaar4D L (SUNGroup 3))) ∂μ_SU3 := by
            apply MeasureTheory.integral_congr_ae; exact Filter.Eventually.of_forall hLeft
      _ = ∫ ω : GaugeField4D L (SUNGroup 3),
            (∫ g : SUNGroup 3, F (g * plaquetteHolonomy4D L ω x μ ν) ∂μ_SU3) ∂(wilsonHaar4D L (SUNGroup 3)) :=
            MeasureTheory.integral_integral_swap hProdInt
      _ = ∫ _ : GaugeField4D L (SUNGroup 3), (∫ U : SUNGroup 3, F U ∂μ_SU3) ∂(wilsonHaar4D L (SUNGroup 3)) := by
            apply MeasureTheory.integral_congr_ae
            exact Filter.Eventually.of_forall (fun ω =>
              MeasureTheory.integral_mul_right_eq_self (μ := μ_SU3) F (plaquetteHolonomy4D L ω x μ ν))
      _ = ∫ U : SUNGroup 3, F U ∂μ_SU3 := by
            rw [MeasureTheory.integral_const, smul_eq_mul]; simp [Measure.real, measure_univ]
  have hExpect0 : ∀ F : GaugeField4D L (SUNGroup 3) → ℝ,
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 F = ∫ ω, F ω ∂(wilsonHaar4D L (SUNGroup 3)) := by
    intro F
    unfold wilsonExpect4D wilsonPartition4D wilsonBoltzmannWeight4D wilsonAction4D
    simp only [zero_mul, neg_zero, Real.exp_zero, mul_one]
    have hZ0 : (∫ _ : GaugeField4D L (SUNGroup 3), (1 : ℝ) ∂(wilsonHaar4D L (SUNGroup 3))) = 1 := by
      rw [MeasureTheory.integral_const, smul_eq_mul, mul_one]; simp [Measure.real, measure_univ]
    rw [hZ0, div_one]
  have hχ_cont := (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L 0 1 le_rfl one_pos).1
  have hF5A := su3_exact_haar_character_mean_zero_variance_one_eighteenth_and_cross_cov_4d L 0 le_rfl
  have hT1 := su3_haar_exact_baryon_cubic_moment_one_over_108_4d L 0 le_rfl
  have hM1 : wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 X_p = 0 := by
    rw [hExpect0, hMarg (sunChar 3) hχ_cont]
    have := hF5A.1 1
    simpa using this
  have hM2 : wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 (fun ω => (X_p ω) ^ 2) = (1 / 18 : ℝ) := by
    rw [hExpect0, hMarg (fun U => (sunChar 3 U) ^ 2) (hχ_cont.pow 2)]
    exact hF5A.2.1
  have hM3 : wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 (fun ω => (X_p ω) ^ 3) = (1 / 108 : ℝ) := by
    rw [hExpect0, hMarg (fun U => (sunChar 3 U) ^ 3) (hχ_cont.pow 3)]
    exact hT1.2.2.2
  exact ⟨hMarg, hM1, hM2, hM3⟩

/-- **Theorem 3 (Tier A-Core — Explicit `96 L⁴ β` Perturbation Bound on `wilsonExpect4D`)**:
Proves unconditionally for EVERY `L ≥ 1`, `0 ≤ β`, `24 * L⁴ * β ≤ 1/2`, and EVERY continuous
bounded observable `|F ω| ≤ 1`:
`0 ≤ wilsonBaseDefect4D L (sunChar 3) ω ≤ 24 * L⁴`,
`1 - 24 * L⁴ * β ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1`, and
`|wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F - wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 F| ≤ 96 * L⁴ * β`. -/
theorem native_4d_wilson_expect_explicit_lipschitz_perturbation_bound_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) (hβ_small : 24 * (L : ℝ) ^ 4 * β ≤ 1 / 2)
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F) (hF_bd : ∀ ω, |F ω| ≤ 1) :
    let M_L : ℝ := 24 * (L : ℝ) ^ 4
    (∀ ω : GaugeField4D L (SUNGroup 3),
      0 ≤ wilsonBaseDefect4D L (sunChar 3) ω ∧ wilsonBaseDefect4D L (sunChar 3) ω ≤ M_L) ∧
    (1 - M_L * β ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
     wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1) ∧
    |wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F -
     wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 F| ≤ 4 * M_L * β := by
  intro M_L
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hF5A_1 := su3_character_sharp_lower_bound_neg_half_and_tanh_three_quarters_dobrushin_4d
    L β 1 hβ one_pos (⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩, ⟨0, NeZero.pos L⟩)
    0 1 1 (fun _ => 1) continuous_const (fun _ => le_rfl)
  have hCharRange : ∀ U : SUNGroup 3, -(1 / 2 : ℝ) ≤ sunChar 3 U ∧ sunChar 3 U ≤ 1 := hF5A_1.1
  have hDefectBounds : ∀ ω : GaugeField4D L (SUNGroup 3),
      0 ≤ wilsonBaseDefect4D L (sunChar 3) ω ∧ wilsonBaseDefect4D L (sunChar 3) ω ≤ M_L := by
    intro ω
    unfold wilsonBaseDefect4D
    constructor
    · exact Finset.sum_nonneg (fun x _ => Finset.sum_nonneg (fun μ _ =>
        Finset.sum_nonneg (fun ν _ => sub_nonneg.mpr (hCharRange _).2)))
    · have hsum_le :
          (∑ x : Site4D L, ∑ μ : Fin 4, ∑ ν : Fin 4, (1 - sunChar 3 (plaquetteHolonomy4D L ω x μ ν))) ≤
          ∑ _x : Site4D L, ∑ _μ : Fin 4, ∑ _ν : Fin 4, (3 / 2 : ℝ) := by
        apply Finset.sum_le_sum; intro x _
        apply Finset.sum_le_sum; intro μ _
        apply Finset.sum_le_sum; intro ν _
        linarith [(hCharRange (plaquetteHolonomy4D L ω x μ ν)).1]
      have hcard : (∑ _x : Site4D L, ∑ _μ : Fin 4, ∑ _ν : Fin 4, (3 / 2 : ℝ)) = M_L := by
        simp only [Finset.sum_const, Finset.card_univ, Fintype.card_prod, Fintype.card_fin,
          nsmul_eq_mul, Nat.cast_mul, M_L]
        ring
      linarith
  have hw_diff : ∀ ω : GaugeField4D L (SUNGroup 3),
      0 ≤ 1 - wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω ∧
      1 - wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω ≤ M_L * β := by
    intro ω
    unfold wilsonBoltzmannWeight4D wilsonAction4D
    have hD := hDefectBounds ω
    have h1 : Real.exp (-(β * wilsonBaseDefect4D L (sunChar 3) ω)) ≤ 1 := by
      calc Real.exp (-(β * wilsonBaseDefect4D L (sunChar 3) ω))
          ≤ Real.exp 0 := Real.exp_le_exp.mpr (by nlinarith)
        _ = 1 := Real.exp_zero
    have h2 : 1 - β * wilsonBaseDefect4D L (sunChar 3) ω ≤
        Real.exp (-(β * wilsonBaseDefect4D L (sunChar 3) ω)) := by
      linarith [Real.add_one_le_exp (-(β * wilsonBaseDefect4D L (SUNGroup 3 |> fun _ => sunChar 3) ω))]
    exact ⟨by linarith, by nlinarith [hD.2]⟩
  have hw_cont : Continuous (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β) :=
    (wilsonBoltzmannWeight4D_integrable L (SUNGroup 3) (sunChar 3)
      h265.1 h265.2.1 (fun u => (hCharRange u).2) h265.2.2.2.1 β).1
  have hw_int : Integrable (wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β) (wilsonHaar4D L (SUNGroup 3)) :=
    hw_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hF_int : Integrable F (wilsonHaar4D L (SUNGroup 3)) :=
    hF_cont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hFw_int : Integrable (fun ω => F ω * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω)
      (wilsonHaar4D L (SUNGroup 3)) :=
    (hF_cont.mul hw_cont).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h1_int : (∫ _ : GaugeField4D L (SUNGroup 3), (1 : ℝ) ∂(wilsonHaar4D L (SUNGroup 3))) = 1 := by
    rw [MeasureTheory.integral_const, smul_eq_mul, mul_one]; simp [Measure.real, measure_univ]
  have hZ_lo : 1 - M_L * β ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := by
    unfold wilsonPartition4D
    have hmono := MeasureTheory.integral_mono (integrable_const (1 - M_L * β)) hw_int
      (fun ω => by linarith [(hw_diff ω).2])
    rw [MeasureTheory.integral_const, smul_eq_mul] at hmono
    have : (wilsonHaar4D L (SUNGroup 3)).real Set.univ = 1 := by simp [Measure.real, measure_univ]
    rw [this, one_mul] at hmono
    exact hmono
  have hZ_hi : wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ≤ 1 := h265.2.2.2.2.2
  have hZ_pos : (1 / 2 : ℝ) ≤ wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := by linarith
  have hZ_gt0 : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := by linarith
  -- Bound |E_β[F] - E_0[F]| ≤ 2 * (M_L * β) / Z_β ≤ 4 * M_L * β
  have hE0_eq : wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 F = ∫ ω, F ω ∂(wilsonHaar4D L (SUNGroup 3)) := by
    unfold wilsonExpect4D wilsonPartition4D wilsonBoltzmannWeight4D wilsonAction4D
    simp only [zero_mul, neg_zero, Real.exp_zero, mul_one]
    rw [h1_int, div_one]
  have hE0_abs : |∫ ω, F ω ∂(wilsonHaar4D L (SUNGroup 3))| ≤ 1 := by
    calc |∫ ω, F ω ∂(wilsonHaar4D L (SUNGroup 3))|
        ≤ ∫ ω, |F ω| ∂(wilsonHaar4D L (SUNGroup 3)) := MeasureTheory.abs_integral_le_integral_abs
      _ ≤ ∫ _ : GaugeField4D L (SUNGroup 3), (1 : ℝ) ∂(wilsonHaar4D L (SUNGroup 3)) :=
          MeasureTheory.integral_mono hF_int.abs (integrable_const 1) hF_bd
      _ = 1 := h1_int
  have hNum_diff :
      |(∫ ω, F ω * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω ∂(wilsonHaar4D L (SUNGroup 3))) -
       (∫ ω, F ω ∂(wilsonHaar4D L (SUNGroup 3)))| ≤ M_L * β := by
    rw [← MeasureTheory.integral_sub hFw_int hF_int]
    calc |∫ ω, (F ω * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω - F ω) ∂(wilsonHaar4D L (SUNGroup 3))|
        ≤ ∫ ω, |F ω * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω - F ω| ∂(wilsonHaar4D L (SUNGroup 3)) :=
          MeasureTheory.abs_integral_le_integral_abs
      _ ≤ ∫ _ : GaugeField4D L (SUNGroup 3), (M_L * β) ∂(wilsonHaar4D L (SUNGroup 3)) := by
          apply MeasureTheory.integral_mono (hFw_int.sub hF_int).abs (integrable_const (M_L * β))
          intro ω
          change |F ω * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω - F ω| ≤ M_L * β
          have hfac : F ω * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω - F ω =
              -F ω * (1 - wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω) := by ring
          rw [hfac, abs_mul, abs_neg, abs_of_nonneg (hw_diff ω).1]
          have h1 := mul_le_mul_of_nonneg_right (hF_bd ω) (hw_diff ω).1
          linarith [(hw_diff ω).2]
      _ = M_L * β := by
          rw [MeasureTheory.integral_const, smul_eq_mul]; simp [Measure.real, measure_univ]
  have hDiff :
      |wilsonExpect4D L (SUNGroup 3) (sunChar 3) β F - wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 F| ≤
        4 * M_L * β := by
    rw [hE0_eq]
    unfold wilsonExpect4D
    set Z := wilsonPartition4D L (SUNGroup 3) (sunChar 3) β
    set I_β := ∫ ω, F ω * wilsonBoltzmannWeight4D L (SUNGroup 3) (sunChar 3) β ω ∂(wilsonHaar4D L (SUNGroup 3))
    set I_0 := ∫ ω, F ω ∂(wilsonHaar4D L (SUNGroup 3))
    have hfrac : I_β / Z - I_0 = ((I_β - I_0) + (1 - Z) * I_0) / Z := by
      field_simp [ne_of_gt hZ_gt0]; ring
    rw [hfrac, abs_div, abs_of_pos hZ_gt0, div_le_iff₀ hZ_gt0]
    have h1mZ_nn : 0 ≤ 1 - Z := by linarith
    have htri : |(I_β - I_0) + (1 - Z) * I_0| ≤ |I_β - I_0| + (1 - Z) * |I_0| := by
      calc |(I_β - I_0) + (1 - Z) * I_0|
          ≤ |I_β - I_0| + |(1 - Z) * I_0| := abs_add_le _ _
        _ = |I_β - I_0| + (1 - Z) * |I_0| := by rw [abs_mul, abs_of_nonneg h1mZ_nn]
    have h1mZ_le : 1 - Z ≤ M_L * β := by linarith
    have hprod_le : (1 - Z) * |I_0| ≤ M_L * β := by
      have := mul_le_mul_of_nonneg_left hE0_abs h1mZ_nn
      linarith
    have hMLβ_nn : 0 ≤ M_L * β := by dsimp only [M_L]; positivity
    nlinarith
  exact ⟨hDefectBounds, ⟨hZ_lo, hZ_hi⟩, hDiff⟩

/-- **Theorem 4 (Tier A-Core — Unconditional Interacting 4D `SU(3)` Non-Gaussianity Witness)**:
For EVERY lattice size `2 ≤ L`, EVERY non-degenerate plaquette `(x, μ, ν)` (`μ ≠ ν`), and EVERY
interacting coupling `0 ≤ β < 1 / (124416 * (L : ℝ)^4)`, proves **UNCONDITIONALLY** directly on
Mathlib's untruncated 4D `SU(3)` Wilson–Gibbs measure `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β`
that the centered 3-point connected plaquette cumulant satisfies:
`1 / 216 < wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω - μ_β) ^ 3)`
(strictly refuting Gaussianity & Generalized Free Fields directly on interacting 4D lattice `SU(3)`!). -/
theorem native_4d_su3_interacting_wilson_expect_unconditional_nongaussianity_4d
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L) (x : Site4D L) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (β : ℝ) (hβ : 0 ≤ β) (hβ_rad : β < 1 / (124416 * (L : ℝ) ^ 4)) :
    let X_p : GaugeField4D L (SUNGroup 3) → ℝ := fun ω => sunChar 3 (plaquetteHolonomy4D L ω x μ ν)
    let μ_β : ℝ := wilsonExpect4D L (SUNGroup 3) (sunChar 3) β X_p
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    (1 / 216 : ℝ) < wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω - μ_β) ^ 3) ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω - μ_β) ^ 3) ≠ 0 := by
  intro X_p μ_β
  have h265 := ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos
  have hZ : 0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β := h265.2.2.2.2.1
  have hL_pos : (0 : ℝ) < (L : ℝ) := by exact_mod_cast (lt_of_lt_of_le (by norm_num : 0 < 2) hL2)
  set ε : ℝ := 24 * (L : ℝ) ^ 4 * β with hε_def
  have hε_nn : 0 ≤ ε := by rw [hε_def]; positivity
  have hε_lt : ε < 1 / 5184 := by
    rw [hε_def]
    have hmul := mul_lt_mul_of_pos_left hβ_rad (by positivity : 0 < 24 * (L : ℝ) ^ 4)
    have hrhs : 24 * (L : ℝ) ^ 4 * (1 / (124416 * (L : ℝ) ^ 4)) = 1 / 5184 := by
      have hL4ne : (L : ℝ) ^ 4 ≠ 0 := pow_ne_zero 4 (ne_of_gt hL_pos)
      field_simp [hL4ne]; norm_num
    linarith
  have hε_half : 24 * (L : ℝ) ^ 4 * β ≤ 1 / 2 := by linarith
  have hPlaqCont : Continuous (fun ω : GaugeField4D L (SUNGroup 3) => plaquetteHolonomy4D L ω x μ ν) := by
    unfold plaquetteHolonomy4D
    exact (((continuous_apply (x, μ)).mul (continuous_apply (shiftSite4D L x μ, ν))).mul
      (continuous_apply (shiftSite4D L x ν, μ)).inv).mul (continuous_apply (x, ν)).inv
  have hX_cont : Continuous X_p := h265.1.comp hPlaqCont
  have hX_bd : ∀ ω, |X_p ω| ≤ 1 := fun ω => (h265.2.2.1 (plaquetteHolonomy4D L ω x μ ν)).1
  have hX2_bd : ∀ ω, |(X_p ω) ^ 2| ≤ 1 := fun ω => by
    rw [abs_pow]; exact pow_le_one₀ (abs_nonneg _) (hX_bd ω)
  have hX3_bd : ∀ ω, |(X_p ω) ^ 3| ≤ 1 := fun ω => by
    rw [abs_pow]; exact pow_le_one₀ (abs_nonneg _) (hX_bd ω)
  have hT2 := native_4d_wilson_haar_plaquette_marginal_and_exact_beta_zero_moments_4d L hL2 x μ ν hμν
  have hP1 := (native_4d_wilson_expect_explicit_lipschitz_perturbation_bound_4d L β hβ hε_half X_p hX_cont hX_bd).2.2
  have hP2 := (native_4d_wilson_expect_explicit_lipschitz_perturbation_bound_4d L β hβ hε_half
    (fun ω => (X_p ω) ^ 2) (hX_cont.pow 2) hX2_bd).2.2
  have hP3 := (native_4d_wilson_expect_explicit_lipschitz_perturbation_bound_4d L β hβ hε_half
    (fun ω => (X_p ω) ^ 3) (hX_cont.pow 3) hX3_bd).2.2
  rw [hT2.2.1, sub_zero] at hP1
  rw [hT2.2.2.1] at hP2
  rw [hT2.2.2.2] at hP3
  -- Expand E_β[(X_p - μ_β)^3] = E_β[X_p^3] - 3 μ_β E_β[X_p^2] + 2 μ_β^3 by exact Bochner linearity
  set m₂ : ℝ := wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω) ^ 2)
  set m₃ : ℝ := wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω) ^ 3)
  have hExpand :
      wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω - μ_β) ^ 3) =
        m₃ - 3 * μ_β * m₂ + 2 * μ_β ^ 3 := by
    have hpt : (fun ω => (X_p ω - μ_β) ^ 3) =
        (fun ω => (1 : ℝ) * (X_p ω) ^ 3 + (-3 * μ_β) * (X_p ω) ^ 2 +
          ((3 * μ_β ^ 2) * X_p ω + (-μ_β ^ 3) * (1 : ℝ))) := by
      funext ω; ring
    have hL1 := native_wilson_expect_4d_linear L β 1 1 hβ
      (fun ω => (1 : ℝ) * (X_p ω) ^ 3 + (-3 * μ_β) * (X_p ω) ^ 2)
      (fun ω => (3 * μ_β ^ 2) * X_p ω + (-μ_β ^ 3) * (1 : ℝ))
      ((continuous_const.mul (hX_cont.pow 3)).add (continuous_const.mul (hX_cont.pow 2)))
      ((continuous_const.mul hX_cont).add continuous_const)
    have hL2' := native_wilson_expect_4d_linear L β 1 (-3 * μ_β) hβ
      (fun ω => (X_p ω) ^ 3) (fun ω => (X_p ω) ^ 2) (hX_cont.pow 3) (hX_cont.pow 2)
    have hL3 := native_wilson_expect_4d_linear L β (3 * μ_β ^ 2) (-μ_β ^ 3) hβ
      X_p (fun _ => 1) hX_cont continuous_const
    have hC1 := (native_wilson_expect_4d_const_eq L β 1 hβ).2
    rw [hpt]
    have hrew : (fun ω => (1 : ℝ) * (X_p ω) ^ 3 + (-3 * μ_β) * (X_p ω) ^ 2 +
          ((3 * μ_β ^ 2) * X_p ω + (-μ_β ^ 3) * (1 : ℝ))) =
        (fun ω => 1 * ((1 : ℝ) * (X_p ω) ^ 3 + (-3 * μ_β) * (X_p ω) ^ 2) +
          1 * ((3 * μ_β ^ 2) * X_p ω + (-μ_β ^ 3) * (1 : ℝ))) := by
      funext ω; ring
    rw [hrew, hL1, one_mul, one_mul, hL2', hL3, hC1]
    change 1 * m₃ + (-3 * μ_β) * m₂ + ((3 * μ_β ^ 2) * μ_β + (-μ_β ^ 3) * 1) = _
    ring
  rw [hExpand]
  have hμ1_abs : |μ_β| ≤ 4 * ε := by simpa [hε_def, mul_assoc] using hP1
  have hm2_diff : |m₂ - 1 / 18| ≤ 4 * ε := by simpa [hε_def, mul_assoc] using hP2
  have hm3_diff : |m₃ - 1 / 108| ≤ 4 * ε := by simpa [hε_def, mul_assoc] using hP3
  have hμ1_lo : -(4 * ε) ≤ μ_β := (abs_le.mp hμ1_abs).1
  have hμ1_hi : μ_β ≤ 4 * ε := (abs_le.mp hμ1_abs).2
  have hm2_lo : 1 / 18 - 4 * ε ≤ m₂ := by linarith [(abs_le.mp hm2_diff).1]
  have hm2_hi : m₂ ≤ 1 / 18 + 4 * ε := by linarith [(abs_le.mp hm2_diff).2]
  have hm3_lo : 1 / 108 - 4 * ε ≤ m₃ := by linarith [(abs_le.mp hm3_diff).1]
  have h4ε_lt1 : 4 * ε < 1 := by linarith
  have hm2_abs : |m₂| ≤ 1 := abs_le.mpr ⟨by linarith, by linarith⟩
  have hterm2 : |3 * μ_β * m₂| ≤ 12 * ε := by
    have h1 : |3 * μ_β * m₂| = 3 * |μ_β| * |m₂| := by
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 3)]
    rw [h1]
    have h2 : 3 * |μ_β| * |m₂| ≤ 3 * (4 * ε) * 1 := by
      have ha : 3 * |μ_β| ≤ 3 * (4 * ε) := by linarith
      nlinarith [abs_nonneg μ_β, abs_nonneg m₂]
    linarith
  have hterm3 : |2 * μ_β ^ 3| ≤ 8 * ε := by
    have h1 : |2 * μ_β ^ 3| = 2 * |μ_β| ^ 3 := by
      rw [abs_mul, abs_pow, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
    rw [h1]
    have hcube : |μ_β| ^ 3 ≤ |μ_β| := by
      have hle1 : |μ_β| ≤ 1 := by linarith
      nlinarith [abs_nonneg μ_β, sq_nonneg |μ_β|]
    linarith
  have hgt : (1 / 216 : ℝ) < m₃ - 3 * μ_β * m₂ + 2 * μ_β ^ 3 := by
    have h2lo := (abs_le.mp hterm2).2
    have h3lo := (abs_le.mp hterm3).1
    linarith
  exact ⟨hZ, hgt, ne_of_gt (lt_trans (by norm_num) hgt)⟩

/-- **Theorem 5 (Tier A-Core Capstone — Direction 1 Unconditional Non-Gaussianity Capstone)**:
Unites the exact `SU(3)` Haar baryon cubic moment `1/108`, exact 4D plaquette marginalization,
explicit `96 L⁴ β` perturbation bound, and unconditional interacting non-Gaussianity
`κ₃(β) > 1/216 > 0` directly on `wilsonExpect4D L (SUNGroup 3) (sunChar 3) β` (`β ∈ [0, 1/(124416 L⁴))`)
while keeping `WitnessBoundSUN3Tier2HorizonLock true false false` strictly locked. -/
theorem milestone_f37_unconditional_native_su3_interacting_nongaussianity_capstone_4d
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L) (x : Site4D L) (μ ν : Fin 4) (hμν : μ ≠ ν)
    (β : ℝ) (hβ : 0 ≤ β) (hβ_rad : β < 1 / (124416 * (L : ℝ) ^ 4)) :
    let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    let X_p : GaugeField4D L (SUNGroup 3) → ℝ := fun ω => sunChar 3 (plaquetteHolonomy4D L ω x μ ν)
    let μ_β : ℝ := wilsonExpect4D L (SUNGroup 3) (sunChar 3) β X_p
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    (∫ U : SUNGroup 3, (sunChar 3 U) ^ 3 ∂μ_SU3) = (1 / 108 : ℝ) ∧
    wilsonExpect4D L (SUNGroup 3) (sunChar 3) 0 (fun ω => (X_p ω) ^ 3) = (1 / 108 : ℝ) ∧
    (1 / 216 : ℝ) < wilsonExpect4D L (SUNGroup 3) (sunChar 3) β (fun ω => (X_p ω - μ_β) ^ 3) ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have h1 := su3_haar_exact_baryon_cubic_moment_one_over_108_4d L β hβ
  have h2 := native_4d_wilson_haar_plaquette_marginal_and_exact_beta_zero_moments_4d L hL2 x μ ν hμν
  have h4 := native_4d_su3_interacting_wilson_expect_unconditional_nongaussianity_4d L hL2 x μ ν hμν β hβ hβ_rad
  have hlock : WitnessBoundSUN3Tier2HorizonLock true false false := by
    refine ⟨fun _ L' _ g' β' => ?_, rfl, rfl⟩
    let y0 : Site4D L' := (⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩, ⟨0, NeZero.pos L'⟩)
    exact (native_wilson_untruncated_mathlib_haar_bochner_partition_and_probability_equivalence_4d
      L' (fun _ => 1) g' β' y0 0 1).1
  exact ⟨h1.1, h1.2.2.2, h2.2.2.2, h4.2.1, hlock⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF37UnconditionalSU3HaarBaryonCubicAndInteractingNonGaussianityBridge

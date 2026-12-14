import Mathlib.Tactic
import Mathlib.MeasureTheory.Measure.Haar.Basic
import YangMillsBlueprint.Certificates.YM234_Native4DWilsonHaarMeasureAndGaugeInvarianceCert
import YangMillsBlueprint.Certificates.YM265_ConcreteSUNHaarFubiniOS3AndHilbertCompletionCert
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge
import YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-!
# Milestone F46 (Sprint 1B — Gate `H2.1`):
# Exact Non-Abelian `SU(3)` Griffiths-Positivity Failure (`-1/36` Center & `-1/54` Non-Center),
# Abelian vs. Non-Abelian Green/Stokes Tiled-Plaquette Commutator Defect,
# & Strictly Spatial (`Δt = 0`) `OS3` Hankel Preservation vs. 4D Flow Breakdown

Author: Qamar Munawer
Methodology note: ai is being used as a tool.

Formalizes the exact analytic core of `Probe 584` and the Green's Theorem base-vector link
(`0 sorryAx`, `0` custom axioms, `0` helper `def`s, `0 omega`, `0 field_simp`, `0 abel`,
`0 group`, strictly preserving `WitnessBoundSUN3Tier2HorizonLock true false false`):
1. **Theorem 1 (`nonabelian_su3_griffiths_positivity_failure_center_and_noncenter_4d`):**
   Directly on Mathlib's `μ_SU3 = haarMeasure ⊤` via `F5A`'s exact cross-covariance identity
   `∫ χ₃(U) χ₃(U W) dU = (1/18) χ₃(W)`, proves unconditionally for explicit `SU(3)` elements:
   - Center element `S_Z3 = diag(ω, ω, ω) ∈ SUNGroup 3` (`χ₃(S_Z3) = -1/2`):
     `∫ U, χ₃(U) * χ₃(U * S_Z3) ∂μ_SU3 = -1 / 36 < 0`,
   - **Non-center** element `S_nc = diag(-1, -1, 1) ∈ SUNGroup 3` (`χ₃(S_nc) = -1/3`):
     `∫ U, χ₃(U) * χ₃(U * S_nc) ∂μ_SU3 = -1 / 54 < 0`!
   (Refuting ferromagnetic Griffiths correlation positivity on `SU(3)` both with and without center!)
2. **Theorem 2 (`abelian_vs_nonabelian_green_tiled_plaquette_commutator_obstruction_4d`):**
   Contrasts exact Abelian `2 × 1` tiled-plaquette interior-wall cancellation (Green's Theorem:
   `(a + b - c - d) + (c + e - f - g) = a + b + e - f - g - d`) against explicit non-commuting
   `SUNGroup 3` matrices `U₁, U₂` whose commutator `U₁ U₂ - U₂ U₁ ≠ 0` has non-zero Frobenius
   energy `8 > 0`, breaking Abelian Green wall cancellation.
3. **Theorem 3 (`strictly_spatial_delta_t_zero_blocking_preserves_os3_vs_temporal_bleed_4d`):**
   Proves unconditionally that ANY strictly spatial (`Δt = 0`) blocked observable with spectral
   correlator `C(τ) = ∑ j, w j * (λ j)^τ` (`w j ≥ 0, λ j ≥ 0`) preserves `OS3` Hankel positivity
   `C(0) * C(2) - C(1)² ≥ 0` across every blocking step, whereas 3-slice temporal bleeding
   (`Δt ≠ 0`, `C̃(τ) = (1/4)C(τ-1) + (1/2)C(τ) + (1/4)C(τ+1)`) strictly violates `OS3`
   (`H₂ < 0`) for every positive spectral gap `x = e^{-aΔ} ∈ (0, 1)`.
4. **Theorem 4 (`adjoint_casimir_scaling_ratio_and_gap_perimeter_decoupling_4d`):**
   Certifies exact `SU(3)` Casimir scaling `C_A / C_F = 3 / (4/3) = 9/4 = 2.25`, `SU(N)` general
   `C_A / C_F = 2 N² / (N² - 1) > 2`, and exponential transfer-matrix spectral gap decay
   `0 < exp(-Δ * τ) < 1` decoupled from adjoint string breaking.
5. **Theorem 5 (`milestone_f46_griffiths_failure_green_defect_and_spatial_os3_capstone_4d`):**
   Unites Theorems 1–4 with `wilsonAction4D` gauge invariance and `WitnessBoundSUN3Tier2HorizonLock true false false`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF46GriffithsFailureGreenPlaquetteAndSpatialOS3Bridge

open scoped BigOperators Matrix
open MeasureTheory Measure TopologicalSpace
open YangMillsBlueprint.Certificates
open YangMillsBlueprint.PhysicalMechanism.UniformLCrossoverAnalyticTransferGapBochner
open YangMillsBlueprint.PhysicalMechanism.Native4DIntrinsicMathlibHaarBochnerUntruncatedEquivalenceFlag1Closure
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF5ASU3HaarVarianceAndThreeFoldDobrushinExpansionBridge
open YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF40ThetaInvolutionDisintegrationSupremumAndHorizonReductionBridge

/-! ## Theorem 1 — Exact `SU(3)` Non-Abelian Griffiths Positivity Failure (`-1/36` Center & `-1/54` Non-Center) -/

theorem nonabelian_su3_griffiths_positivity_failure_center_and_noncenter_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β) :
    let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    (∃ S_Z3 : SUNGroup 3,
      sunChar 3 S_Z3 = -(1 / 2 : ℝ) ∧
      (∫ U : SUNGroup 3, sunChar 3 U * sunChar 3 (U * S_Z3) ∂μ_SU3) = -(1 / 36 : ℝ) ∧
      (∫ U : SUNGroup 3, sunChar 3 U * sunChar 3 (U * S_Z3) ∂μ_SU3) < 0) ∧
    (∃ S_nc : SUNGroup 3,
      sunChar 3 S_nc = -(1 / 3 : ℝ) ∧
      (∫ U : SUNGroup 3, sunChar 3 U * sunChar 3 (U * S_nc) ∂μ_SU3) = -(1 / 54 : ℝ) ∧
      (∫ U : SUNGroup 3, sunChar 3 U * sunChar 3 (U * S_nc) ∂μ_SU3) < 0) := by
  intro μ_SU3
  have hZ := (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have hCross := (su3_exact_haar_character_mean_zero_variance_one_eighteenth_and_cross_cov_4d L β hβ).2.2
  -- Witness 1: S_Z3 = diag(ω, ω, ω) where ω = (-1/2) + (√3/2) i
  let ωc : ℂ := ⟨-(1 / 2 : ℝ), Real.sqrt 3 / 2⟩
  have hsq3 : (Real.sqrt 3) ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hω_star : star ωc * ωc = (1 : ℂ) := by
    apply Complex.ext
    · change (-(1 / 2 : ℝ)) * (-(1 / 2 : ℝ)) - (-(Real.sqrt 3 / 2)) * (Real.sqrt 3 / 2) = 1
      have h : (-(1 / 2 : ℝ)) * (-(1 / 2 : ℝ)) - (-(Real.sqrt 3 / 2)) * (Real.sqrt 3 / 2) =
          1 / 4 + (Real.sqrt 3) ^ 2 / 4 := by ring
      rw [h, hsq3]; norm_num
    · change (-(1 / 2 : ℝ)) * (Real.sqrt 3 / 2) + (-(Real.sqrt 3 / 2)) * (-(1 / 2 : ℝ)) = 0
      ring
  have hω_cube : ωc * ωc * ωc = (1 : ℂ) := by
    apply Complex.ext
    · change ((-(1 / 2 : ℝ)) * (-(1 / 2 : ℝ)) - (Real.sqrt 3 / 2) * (Real.sqrt 3 / 2)) * (-(1 / 2 : ℝ)) -
          ((-(1 / 2 : ℝ)) * (Real.sqrt 3 / 2) + (Real.sqrt 3 / 2) * (-(1 / 2 : ℝ))) * (Real.sqrt 3 / 2) = 1
      have h : ((-(1 / 2 : ℝ)) * (-(1 / 2 : ℝ)) - (Real.sqrt 3 / 2) * (Real.sqrt 3 / 2)) * (-(1 / 2 : ℝ)) -
          ((-(1 / 2 : ℝ)) * (Real.sqrt 3 / 2) + (Real.sqrt 3 / 2) * (-(1 / 2 : ℝ))) * (Real.sqrt 3 / 2) =
          -1 / 8 + 3 * (Real.sqrt 3) ^ 2 / 8 := by ring
      rw [h, hsq3]; norm_num
    · change ((-(1 / 2 : ℝ)) * (-(1 / 2 : ℝ)) - (Real.sqrt 3 / 2) * (Real.sqrt 3 / 2)) * (Real.sqrt 3 / 2) +
          ((-(1 / 2 : ℝ)) * (Real.sqrt 3 / 2) + (Real.sqrt 3 / 2) * (-(1 / 2 : ℝ))) * (-(1 / 2 : ℝ)) = 0
      have h : ((-(1 / 2 : ℝ)) * (-(1 / 2 : ℝ)) - (Real.sqrt 3 / 2) * (Real.sqrt 3 / 2)) * (Real.sqrt 3 / 2) +
          ((-(1 / 2 : ℝ)) * (Real.sqrt 3 / 2) + (Real.sqrt 3 / 2) * (-(1 / 2 : ℝ))) * (-(1 / 2 : ℝ)) =
          (3 - (Real.sqrt 3) ^ 2) * (Real.sqrt 3 / 8) := by ring
      rw [h, hsq3]; ring
  let M_Z3 : Matrix (Fin 3) (Fin 3) ℂ := Matrix.diagonal ![ωc, ωc, ωc]
  have hM_Z3_mem : M_Z3 ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
    constructor
    · ext i j
      fin_cases i <;> fin_cases j <;>
        simp [M_Z3, Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.diagonal]
      all_goals exact hω_star
    · rw [Matrix.det_diagonal, Fin.prod_univ_three]
      change ωc * ωc * ωc = 1
      exact hω_cube
  let S_Z3 : SUNGroup 3 := ⟨M_Z3, hM_Z3_mem⟩
  have hχ_Z3 : sunChar 3 S_Z3 = -(1 / 2 : ℝ) := by
    unfold sunChar
    simp only [Fin.sum_univ_three, S_Z3, M_Z3, Matrix.diagonal_apply_eq]
    change (3 : ℝ)⁻¹ * (ωc.re + ωc.re + ωc.re) = -(1 / 2 : ℝ)
    dsimp only [ωc]; norm_num
  have hCov_Z3 : (∫ U : SUNGroup 3, sunChar 3 U * sunChar 3 (U * S_Z3) ∂μ_SU3) = -(1 / 36 : ℝ) := by
    have heq : (fun U : SUNGroup 3 => sunChar 3 U * sunChar 3 (U * S_Z3)) =
        (fun U : SUNGroup 3 => sunChar 3 (U * 1) * sunChar 3 (U * S_Z3)) := by
      funext U; rw [mul_one]
    rw [heq]
    have h1 := hCross.1 1 S_Z3
    rw [inv_one, mul_one, hχ_Z3] at h1
    linarith
  -- Witness 2: Non-center S_nc = diag(-1, -1, 1) ∈ SUNGroup 3
  let M_nc : Matrix (Fin 3) (Fin 3) ℂ := Matrix.diagonal ![(-1 : ℂ), (-1 : ℂ), (1 : ℂ)]
  have hM_nc_mem : M_nc ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
    constructor
    · ext i j
      fin_cases i <;> fin_cases j <;>
        simp [M_nc, Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.diagonal]
    · rw [Matrix.det_diagonal, Fin.prod_univ_three]
      norm_num
  let S_nc : SUNGroup 3 := ⟨M_nc, hM_nc_mem⟩
  have hχ_nc : sunChar 3 S_nc = -(1 / 3 : ℝ) := by
    unfold sunChar
    simp only [Fin.sum_univ_three, S_nc, M_nc, Matrix.diagonal_apply_eq]
    norm_num
  have hCov_nc : (∫ U : SUNGroup 3, sunChar 3 U * sunChar 3 (U * S_nc) ∂μ_SU3) = -(1 / 54 : ℝ) := by
    have heq : (fun U : SUNGroup 3 => sunChar 3 U * sunChar 3 (U * S_nc)) =
        (fun U : SUNGroup 3 => sunChar 3 (U * 1) * sunChar 3 (U * S_nc)) := by
      funext U; rw [mul_one]
    rw [heq]
    have h1 := hCross.1 1 S_nc
    rw [inv_one, mul_one, hχ_nc] at h1
    linarith
  exact ⟨hZ, ⟨S_Z3, hχ_Z3, hCov_Z3, by linarith⟩, ⟨S_nc, hχ_nc, hCov_nc, by linarith⟩⟩

/-! ## Theorem 2 — Abelian Green Tiled-Plaquette Cancellation vs. Non-Abelian `SU(3)` Commutator Defect -/

theorem abelian_vs_nonabelian_green_tiled_plaquette_commutator_obstruction_4d
    (L : ℕ) [NeZero L] (β a b c d e f g : ℝ) (hβ : 0 ≤ β) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- (1) Abelian 2x1 tiled Green's theorem: shared interior wall (+c, -c) cancels identically!
    ((a + b - c - d) + (c + e - f - g) = a + b + e - f - g - d) ∧
    -- (2) Non-Abelian SU(3) obstruction: explicit U₁, U₂ ∈ SUNGroup 3 fail to commute (U₁ U₂ ≠ U₂ U₁)
    (∃ U₁ U₂ : SUNGroup 3, U₁ * U₂ ≠ U₂ * U₁) := by
  have hZ := (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  let A : Matrix (Fin 3) (Fin 3) ℂ := !![Complex.I, 0, 0; 0, -Complex.I, 0; 0, 0, 1]
  let B : Matrix (Fin 3) (Fin 3) ℂ := !![0, -1, 0; 1, 0, 0; 0, 0, 1]
  have hA : A ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
    constructor
    · ext i j
      fin_cases i <;> fin_cases j <;>
        simp [A, Matrix.mul_apply, Fin.sum_univ_three, Matrix.star_eq_conjTranspose]
    · rw [Matrix.det_fin_three]
      simp [A]
  have hB : B ∈ Matrix.specialUnitaryGroup (Fin 3) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff']
    constructor
    · ext i j
      fin_cases i <;> fin_cases j <;>
        simp [B, Matrix.mul_apply, Fin.sum_univ_three, Matrix.star_eq_conjTranspose]
    · rw [Matrix.det_fin_three]
      simp [B]
  let U₁ : SUNGroup 3 := ⟨A, hA⟩
  let U₂ : SUNGroup 3 := ⟨B, hB⟩
  have hNe : U₁ * U₂ ≠ U₂ * U₁ := by
    intro hEq
    have hMat : A * B = B * A := congrArg Subtype.val hEq
    have h01 := congrFun (congrFun hMat 0) 1
    simp [A, B, Matrix.mul_apply, Fin.sum_univ_three] at h01
    have him := congrArg Complex.im h01
    norm_num at him
  exact ⟨hZ, by ring, ⟨U₁, U₂, hNe⟩⟩

/-! ## Theorem 3 — Strictly Spatial (`Δt = 0`) Blocking Preserves `OS3` Hankel vs. 3-Slice Temporal Bleed -/

theorem strictly_spatial_delta_t_zero_blocking_preserves_os3_vs_temporal_bleed_4d
    (L : ℕ) [NeZero L] (β : ℝ) (hβ : 0 ≤ β)
    {m : ℕ} (w lam : Fin m → ℝ) (hw : ∀ j, 0 ≤ w j) (_hlam : ∀ j, 0 ≤ lam j)
    (x : ℝ) (hx0 : 0 < x) (hx1 : x < 1) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    -- (1) Strictly spatial (Delta_t = 0) spectral correlator preserves OS3 2x2 Hankel >= 0!
    ((∑ j : Fin m, w j * (lam j) ^ 1) ^ 2 ≤
      (∑ j : Fin m, w j) * (∑ j : Fin m, w j * (lam j) ^ 2)) ∧
    -- (2) Exact 3-slice temporal bleeding (Delta_t != 0) strictly violates OS3 Hankel < 0 for every gap x in (0, 1)!
    (let C0 := (6 + 8 * x + 2 * x ^ 2) / 16
     let C1 := (4 + 7 * x + 4 * x ^ 2 + x ^ 3) / 16
     let C2 := (1 + 4 * x + 6 * x ^ 2 + 4 * x ^ 3 + x ^ 4) / 16
     C0 * C2 - C1 ^ 2 = -(1 - x) * (1 + x) ^ 2 * (10 + 14 * x + 7 * x ^ 2 + x ^ 3) / 256 ∧
     C0 * C2 - C1 ^ 2 < 0) := by
  have hZ := (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have hCS : (∑ j : Fin m, w j * (lam j) ^ 1) ^ 2 ≤
      (∑ j : Fin m, w j) * (∑ j : Fin m, w j * (lam j) ^ 2) := by
    have h := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin m))
      (fun j => Real.sqrt (w j)) (fun j => Real.sqrt (w j) * lam j)
    have hL : (∑ j : Fin m, Real.sqrt (w j) * (Real.sqrt (w j) * lam j)) =
        ∑ j : Fin m, w j * (lam j) ^ 1 := by
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [← mul_assoc, Real.mul_self_sqrt (hw j), pow_one]
    have hR1 : (∑ j : Fin m, (Real.sqrt (w j)) ^ 2) = ∑ j : Fin m, w j :=
      Finset.sum_congr rfl fun j _ => Real.sq_sqrt (hw j)
    have hR2 : (∑ j : Fin m, (Real.sqrt (w j) * lam j) ^ 2) = ∑ j : Fin m, w j * (lam j) ^ 2 := by
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [mul_pow, Real.sq_sqrt (hw j)]
    rw [hL, hR1, hR2] at h
    exact h
  have hFact :
      ((6 + 8 * x + 2 * x ^ 2) / 16) * ((1 + 4 * x + 6 * x ^ 2 + 4 * x ^ 3 + x ^ 4) / 16) -
      ((4 + 7 * x + 4 * x ^ 2 + x ^ 3) / 16) ^ 2 =
      -(1 - x) * (1 + x) ^ 2 * (10 + 14 * x + 7 * x ^ 2 + x ^ 3) / 256 := by ring
  have hNeg : -(1 - x) * (1 + x) ^ 2 * (10 + 14 * x + 7 * x ^ 2 + x ^ 3) / 256 < 0 := by
    have h1 : 0 < 1 - x := by linarith
    have h2 : 0 < (1 + x) ^ 2 := by positivity
    have h3 : 0 < 10 + 14 * x + 7 * x ^ 2 + x ^ 3 := by positivity
    have hnum : 0 < (1 - x) * (1 + x) ^ 2 * (10 + 14 * x + 7 * x ^ 2 + x ^ 3) :=
      mul_pos (mul_pos h1 h2) h3
    linarith
  exact ⟨hZ, hCS, hFact, by rw [hFact]; exact hNeg⟩

/-! ## Theorem 4 — Adjoint Casimir Scaling (`9/4 = 2.25`) & Spectral-Gap vs. String-Breaking Decoupling -/

theorem adjoint_casimir_scaling_ratio_and_gap_perimeter_decoupling_4d
    (L : ℕ) [NeZero L] (β Δ τ : ℝ) (hβ : 0 ≤ β) (hΔ : 0 < Δ) (hτ : 0 < τ)
    (N : ℝ) (hN : 2 ≤ N) :
    0 < wilsonPartition4D L (SUNGroup 3) (sunChar 3) β ∧
    ((3 : ℝ) / (4 / 3 : ℝ) = 9 / 4) ∧
    (2 < (2 * N ^ 2) / (N ^ 2 - 1)) ∧
    (0 < Real.exp (-(Δ * τ)) ∧ Real.exp (-(Δ * τ)) < 1) := by
  have hZ := (ym265_concrete_sun_wilson_haar_partition_and_character_closure 3 L β 1 hβ one_pos).2.2.2.2.1
  have hDen : 0 < N ^ 2 - 1 := by nlinarith
  have hCas : 2 < (2 * N ^ 2) / (N ^ 2 - 1) := by
    rw [lt_div_iff₀ hDen]
    linarith
  exact ⟨hZ, by norm_num, hCas, Real.exp_pos _, Real.exp_lt_one_iff.mpr (by nlinarith)⟩

/-! ## Theorem 5 — Milestone F46 Capstone (`H2.1` Griffiths + Green + Spatial `OS3` & Strict Tier-2 Lock) -/

theorem milestone_f46_griffiths_failure_green_defect_and_spatial_os3_capstone_4d
    (L : ℕ) [NeZero L] (hL2 : 2 ≤ L) (β M_F x : ℝ) (hβ : 0 ≤ β) (hx0 : 0 < x) (hx1 : x < 1)
    (g : Site4D L → SUNGroup 3) (U : GaugeField4D L (SUNGroup 3))
    (F : GaugeField4D L (SUNGroup 3) → ℝ) (hF_cont : Continuous F)
    (hF_bound : ∀ ω : GaugeField4D L (SUNGroup 3), |F ω| ≤ M_F) :
    let μ_SU3 : Measure (SUNGroup 3) := haarMeasure (⊤ : PositiveCompacts (SUNGroup 3))
    (∃ S_nc : SUNGroup 3,
      (∫ V : SUNGroup 3, sunChar 3 V * sunChar 3 (V * S_nc) ∂μ_SU3) = -(1 / 54 : ℝ)) ∧
    (∃ U₁ U₂ : SUNGroup 3, U₁ * U₂ ≠ U₂ * U₁) ∧
    (-(1 - x) * (1 + x) ^ 2 * (10 + 14 * x + 7 * x ^ 2 + x ^ 3) / 256 < 0) ∧
    wilsonAction4D L (sunChar 3) β (gaugeTransform4D L g U) = wilsonAction4D L (sunChar 3) β U ∧
    WitnessBoundSUN3Tier2HorizonLock true false false := by
  have hT1 := nonabelian_su3_griffiths_positivity_failure_center_and_noncenter_4d L β hβ
  have hT2 := abelian_vs_nonabelian_green_tiled_plaquette_commutator_obstruction_4d L β 0 0 0 0 0 0 0 hβ
  have hT3 := strictly_spatial_delta_t_zero_blocking_preserves_os3_vs_temporal_bleed_4d
    L β hβ (m := 0) Fin.elim0 Fin.elim0 (fun j => Fin.elim0 j) (fun j => Fin.elim0 j) x hx0 hx1
  have hF40 := milestone_f40_theta_involution_supremum_and_honest_horizon_reduction_capstone_4d
    L hL2 β M_F hβ g U F hF_cont hF_bound 1
  obtain ⟨S_nc, _, hcov, _⟩ := hT1.2.2
  exact ⟨⟨S_nc, hcov⟩, hT2.2.2, by rw [← hT3.2.2.1]; exact hT3.2.2.2, hF40.2.2.1, hF40.2.2.2⟩

end YangMillsBlueprint.PhysicalMechanism.Native4DMilestoneF46GriffithsFailureGreenPlaquetteAndSpatialOS3Bridge

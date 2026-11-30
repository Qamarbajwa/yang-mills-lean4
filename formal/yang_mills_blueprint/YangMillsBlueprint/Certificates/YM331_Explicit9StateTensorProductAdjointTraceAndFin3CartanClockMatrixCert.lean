/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM330_MilestoneTriDecalogueJointContinuumThermodynamicLimitAndMassGapSynthesisCert

/-!
# YM331: Explicit 9-State Tensor Product Adjoint Trace (`U ⊗ U†`) and `Fin 3` Cartan Clock Matrix

Formalizes the finite-dimensional linear-algebraic foundation of `3 ⊗ 3̄ = 8 ⊕ 1` on `Fin 3 × Fin 3`:
1. `ym331_nine_state_color_anticolor_tensor_trace_factorization_and_imag_time_zero`:
   For any 3 eigenphases `z_i = re i + I * im i` (`i : Fin 3`), proves over all 9 states `(i, j)`:
   - Universal imaginary 4D time trace cancellation: `∑ i, ∑ j, (im i * re j - re i * im j) = 0`.
   - Exact real 9-state tensor trace factorization:
     `∑ i, ∑ j, (re i * re j + im i * im j) = (∑ i, re i)^2 + (∑ i, im i)^2 >= 0`.
   - First-principles derivation of `su3AdjointRibbonCharacter chi_fund = (Tr_{3⊗3̄}(U ⊗ U†) - 1) / 8`
     when `∑ i, im i = 0` and `chi_fund = (∑ i, re i) / 3`.
2. `ym331_explicit_fin3_cartan_clock_matrix_unitarity_cube_identity_and_minus_one_eighth`:
   Constructs the explicit `120°` `Fin 3` Cartan clock diagonal entries (`cartanClockRe`, `cartanClockIm`)
   and scalar center entries (`scalarCenterRe`, `scalarCenterIm`), proving for all `i : Fin 3`:
   - `|z_i|^2 = 1`, `Re(z_i^3) = 1`, `Im(z_i^3) = 0`.
   - The 9-state Cartan clock trace is `0`, yielding adjoint character `-1 / 8`.
   - In contrast, the scalar center matrix `omega * I_3` has 9-state trace `9` and adjoint character `1`.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/-- Real diagonal entries `(1, -1/2, -1/2)` of the `120°` `Fin 3` Cartan clock matrix. -/
noncomputable def cartanClockRe : Fin 3 → ℝ
  | ⟨0, _⟩ => 1
  | ⟨1, _⟩ => -(1 / 2 : ℝ)
  | ⟨2, _⟩ => -(1 / 2 : ℝ)

/-- Imaginary diagonal entries `(0, sqrt(3)/2, -sqrt(3)/2)` of the `120°` `Fin 3` Cartan clock matrix. -/
noncomputable def cartanClockIm : Fin 3 → ℝ
  | ⟨0, _⟩ => 0
  | ⟨1, _⟩ => Real.sqrt 3 / 2
  | ⟨2, _⟩ => -(Real.sqrt 3 / 2)

/-- Real diagonal entries of the scalar center matrix `omega * I_3` on `Fin 3`. -/
noncomputable def scalarCenterRe : Fin 3 → ℝ := fun _ => -(1 / 2 : ℝ)

/-- Imaginary diagonal entries of the scalar center matrix `omega * I_3` on `Fin 3`. -/
noncomputable def scalarCenterIm : Fin 3 → ℝ := fun _ => Real.sqrt 3 / 2

/--
**Theorem 1 (`YM331` Nine-State Color-Anticolor Tensor Trace Factorization & Imaginary Cancellation):**
-/
theorem ym331_nine_state_color_anticolor_tensor_trace_factorization_and_imag_time_zero
    (re im : Fin 3 → ℝ) :
    ((∑ i : Fin 3, ∑ j : Fin 3, (im i * re j - re i * im j)) = 0) ∧
    ((∑ i : Fin 3, ∑ j : Fin 3, (re i * re j + im i * im j)) =
      (∑ i : Fin 3, re i) ^ 2 + (∑ i : Fin 3, im i) ^ 2 ∧
     0 ≤ ∑ i : Fin 3, ∑ j : Fin 3, (re i * re j + im i * im j)) ∧
    (((∑ i : Fin 3, im i) = 0) →
      ((∑ i : Fin 3, ∑ j : Fin 3, (re i * re j + im i * im j)) - 1) / 8 =
        su3AdjointRibbonCharacter ((∑ i : Fin 3, re i) / 3)) := by
  have h_imag : (∑ i : Fin 3, ∑ j : Fin 3, (im i * re j - re i * im j)) = 0 := by
    simp only [Fin.sum_univ_three]
    ring
  have h_real :
      (∑ i : Fin 3, ∑ j : Fin 3, (re i * re j + im i * im j)) =
        (∑ i : Fin 3, re i) ^ 2 + (∑ i : Fin 3, im i) ^ 2 := by
    simp only [Fin.sum_univ_three]
    ring
  have h_nonneg : 0 ≤ ∑ i : Fin 3, ∑ j : Fin 3, (re i * re j + im i * im j) := by
    rw [h_real]
    positivity
  refine ⟨h_imag, ⟨h_real, h_nonneg⟩, ?_⟩
  intro h_im_zero
  rw [h_real, h_im_zero]
  dsimp [su3AdjointRibbonCharacter]
  ring

/--
**Theorem 2 (`YM331` Explicit `Fin 3` Cartan Clock Matrix Unitarity, Cube Identity, and `-1/8` Character):**
-/
theorem ym331_explicit_fin3_cartan_clock_matrix_unitarity_cube_identity_and_minus_one_eighth :
    (∀ i : Fin 3,
      cartanClockRe i ^ 2 + cartanClockIm i ^ 2 = 1 ∧
      cartanClockRe i ^ 3 - 3 * cartanClockRe i * (cartanClockIm i ^ 2) = 1 ∧
      3 * (cartanClockRe i ^ 2) * cartanClockIm i - cartanClockIm i ^ 3 = 0) ∧
    ((∑ i : Fin 3, ∑ j : Fin 3,
        (cartanClockRe i * cartanClockRe j + cartanClockIm i * cartanClockIm j)) = 0 ∧
     ((∑ i : Fin 3, ∑ j : Fin 3,
        (cartanClockRe i * cartanClockRe j + cartanClockIm i * cartanClockIm j)) - 1) / 8 =
      -(1 / 8 : ℝ)) ∧
    ((∀ i : Fin 3, scalarCenterRe i ^ 2 + scalarCenterIm i ^ 2 = 1) ∧
     (∑ i : Fin 3, ∑ j : Fin 3,
        (scalarCenterRe i * scalarCenterRe j + scalarCenterIm i * scalarCenterIm j)) = 9 ∧
     ((∑ i : Fin 3, ∑ j : Fin 3,
        (scalarCenterRe i * scalarCenterRe j + scalarCenterIm i * scalarCenterIm j)) - 1) / 8 = 1) := by
  have h_sq3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have h_cu3 : Real.sqrt 3 ^ 3 = 3 * Real.sqrt 3 := by
    rw [pow_succ, h_sq3]
  have h_cartan_i : ∀ i : Fin 3,
      cartanClockRe i ^ 2 + cartanClockIm i ^ 2 = 1 ∧
      cartanClockRe i ^ 3 - 3 * cartanClockRe i * (cartanClockIm i ^ 2) = 1 ∧
      3 * (cartanClockRe i ^ 2) * cartanClockIm i - cartanClockIm i ^ 3 = 0 := by
    intro i
    fin_cases i
    · simp [cartanClockRe, cartanClockIm]
    · simp only [cartanClockRe, cartanClockIm]
      refine ⟨?_, ?_, ?_⟩
      · nlinarith [h_sq3]
      · nlinarith [h_sq3]
      · have h_sub : (Real.sqrt 3 / 2) ^ 3 = (Real.sqrt 3 ^ 3) / 8 := by ring
        rw [h_sub, h_cu3]
        ring
    · simp only [cartanClockRe, cartanClockIm]
      refine ⟨?_, ?_, ?_⟩
      · nlinarith [h_sq3]
      · nlinarith [h_sq3]
      · have h_sub : (-(Real.sqrt 3 / 2)) ^ 3 = -(Real.sqrt 3 ^ 3) / 8 := by ring
        rw [h_sub, h_cu3]
        ring
  have h_cartan_tr :
      (∑ i : Fin 3, ∑ j : Fin 3,
        (cartanClockRe i * cartanClockRe j + cartanClockIm i * cartanClockIm j)) = 0 := by
    have h_fact :=
      (ym331_nine_state_color_anticolor_tensor_trace_factorization_and_imag_time_zero
        cartanClockRe cartanClockIm).2.1.1
    rw [h_fact]
    have h_re_sum : (∑ i : Fin 3, cartanClockRe i) = 0 := by
      simp [Fin.sum_univ_three, cartanClockRe]
      norm_num
    have h_im_sum : (∑ i : Fin 3, cartanClockIm i) = 0 := by
      simp [Fin.sum_univ_three, cartanClockIm]
    rw [h_re_sum, h_im_sum]
    norm_num
  have h_cartan_adj :
      ((∑ i : Fin 3, ∑ j : Fin 3,
        (cartanClockRe i * cartanClockRe j + cartanClockIm i * cartanClockIm j)) - 1) / 8 =
        -(1 / 8 : ℝ) := by
    rw [h_cartan_tr]
    norm_num
  have h_scalar_i : ∀ i : Fin 3, scalarCenterRe i ^ 2 + scalarCenterIm i ^ 2 = 1 := by
    intro i
    dsimp [scalarCenterRe, scalarCenterIm]
    nlinarith [h_sq3]
  have h_scalar_tr :
      (∑ i : Fin 3, ∑ j : Fin 3,
        (scalarCenterRe i * scalarCenterRe j + scalarCenterIm i * scalarCenterIm j)) = 9 := by
    have h_fact :=
      (ym331_nine_state_color_anticolor_tensor_trace_factorization_and_imag_time_zero
        scalarCenterRe scalarCenterIm).2.1.1
    rw [h_fact]
    have h_re_sum : (∑ i : Fin 3, scalarCenterRe i) = -(3 / 2 : ℝ) := by
      simp [scalarCenterRe]
      norm_num
    have h_im_sum : (∑ i : Fin 3, scalarCenterIm i) = 3 * (Real.sqrt 3 / 2) := by
      simp [scalarCenterIm]
    rw [h_re_sum, h_im_sum]
    nlinarith [h_sq3]
  have h_scalar_adj :
      ((∑ i : Fin 3, ∑ j : Fin 3,
        (scalarCenterRe i * scalarCenterRe j + scalarCenterIm i * scalarCenterIm j)) - 1) / 8 = 1 := by
    rw [h_scalar_tr]
    norm_num
  exact ⟨h_cartan_i, ⟨h_cartan_tr, h_cartan_adj⟩, ⟨h_scalar_i, h_scalar_tr, h_scalar_adj⟩⟩

#print axioms ym331_nine_state_color_anticolor_tensor_trace_factorization_and_imag_time_zero
#print axioms ym331_explicit_fin3_cartan_clock_matrix_unitarity_cube_identity_and_minus_one_eighth

end YangMillsBlueprint.Certificates

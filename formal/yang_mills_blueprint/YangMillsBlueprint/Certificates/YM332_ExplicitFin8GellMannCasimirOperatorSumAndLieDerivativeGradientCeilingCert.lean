/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer
Methodology Note: ai is being used as a tool.
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN.
-/
import YangMillsBlueprint.Certificates.YM331_Explicit9StateTensorProductAdjointTraceAndFin3CartanClockMatrixCert

/-!
# YM332: Explicit `Fin 8 × Fin 3` Gell-Mann Casimir Operator Sum and Lie-Derivative Gradient Ceiling

Formalizes the finite-dimensional `su(3)` Lie-algebra operator sum on `Fin 8 × Fin 3`:
1. `ym332_explicit_fin8_gell_mann_trace_orthonormality_and_casimir_four_thirds`:
   Constructs the explicit 24-component `Fin 8 → Fin 3 → ℝ` squared Gell-Mann generator
   diagonal matrix `gellMannSqDiag a i = (T_a^2)_{ii}` (`T_a = λ_a / 2`), proving:
   - Generator trace orthonormality: `∑ i : Fin 3, gellMannSqDiag a i = 1 / 2` for all `a : Fin 8`.
   - Color-isotropic quadratic Casimir eigenvalue: `∑ a : Fin 8, gellMannSqDiag a i = 4 / 3` for all `i : Fin 3`.
   - Total trace conservation: `∑ a : Fin 8, ∑ i : Fin 3, gellMannSqDiag a i = 4`.
2. `ym332_fin8_lie_derivative_gradient_ceiling_and_cartan_bakry_emery_ratio`:
   Constructs the explicit `Fin 8` Lie derivative `gellMannLieDeriv s a` of `χ₃(U) = (1/3) Re Tr(U)`, proving:
   - Exact equivalence `∑ a : Fin 8, (gellMannLieDeriv s a)^2 = su3CasimirGradSq (s 0) (s 1) (s 2)`.
   - Universal ceiling `0 ≤ ∑ a : Fin 8, (gellMannLieDeriv s a)^2 ≤ 4 / 27` for all `|s i| ≤ 1`.
   - Exact `Fin 8` Cartan-clock gradient norm `1 / 12` whose Milnor–Ricci Bakry–Émery ratio
     `(1 / 12) / (3 / 2) = 1 / 18` matches the Peter–Weyl `SU(3)` Haar variance `1 / (2 * 3^2)` of `Re(χ₃)`.

Epistemic Lock: `status: verified-finite` | `open_horizon_lock: STRICTLY OPEN`.
-/

set_option linter.style.longLine false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators
open Real Finset

/-- Explicit 24-component `Fin 8 × Fin 3` diagonal table `(T_a^2)_{ii}` for Gell-Mann
    generators `T_a = λ_a / 2` (`a = 0..7` indexing `λ_1..λ_8`). -/
noncomputable def gellMannSqDiag : Fin 8 → Fin 3 → ℝ
  | ⟨0, _⟩, ⟨0, _⟩ => 1 / 4
  | ⟨0, _⟩, ⟨1, _⟩ => 1 / 4
  | ⟨0, _⟩, ⟨2, _⟩ => 0
  | ⟨1, _⟩, ⟨0, _⟩ => 1 / 4
  | ⟨1, _⟩, ⟨1, _⟩ => 1 / 4
  | ⟨1, _⟩, ⟨2, _⟩ => 0
  | ⟨2, _⟩, ⟨0, _⟩ => 1 / 4
  | ⟨2, _⟩, ⟨1, _⟩ => 1 / 4
  | ⟨2, _⟩, ⟨2, _⟩ => 0
  | ⟨3, _⟩, ⟨0, _⟩ => 1 / 4
  | ⟨3, _⟩, ⟨1, _⟩ => 0
  | ⟨3, _⟩, ⟨2, _⟩ => 1 / 4
  | ⟨4, _⟩, ⟨0, _⟩ => 1 / 4
  | ⟨4, _⟩, ⟨1, _⟩ => 0
  | ⟨4, _⟩, ⟨2, _⟩ => 1 / 4
  | ⟨5, _⟩, ⟨0, _⟩ => 0
  | ⟨5, _⟩, ⟨1, _⟩ => 1 / 4
  | ⟨5, _⟩, ⟨2, _⟩ => 1 / 4
  | ⟨6, _⟩, ⟨0, _⟩ => 0
  | ⟨6, _⟩, ⟨1, _⟩ => 1 / 4
  | ⟨6, _⟩, ⟨2, _⟩ => 1 / 4
  | ⟨7, _⟩, ⟨0, _⟩ => 1 / 12
  | ⟨7, _⟩, ⟨1, _⟩ => 1 / 12
  | ⟨7, _⟩, ⟨2, _⟩ => 1 / 3

/-- Diagonal generator coefficients `(T_a)_{ii}` (`a = 2` for `λ_3 / 2`, `a = 7` for `λ_8 / 2`). -/
noncomputable def gellMannDiagCoeff (a : Fin 8) (i : Fin 3) : ℝ :=
  if a.val = 2 then
    if i.val = 0 then 1 / 2
    else if i.val = 1 then -(1 / 2 : ℝ)
    else 0
  else if a.val = 7 then
    if i.val = 0 then 1 / (2 * Real.sqrt 3)
    else if i.val = 1 then 1 / (2 * Real.sqrt 3)
    else -(1 / Real.sqrt 3)
  else 0

/-- Explicit `Fin 8` Lie derivative `(L_{T_a} χ₃)(U) = -(1/3) ∑_i (T_a)_{ii} s_i`
    (sign omitted since squared norm is invariant) for eigenphase imaginary parts `s : Fin 3 → ℝ`. -/
noncomputable def gellMannLieDeriv (s : Fin 3 → ℝ) (a : Fin 8) : ℝ :=
  (∑ i : Fin 3, gellMannDiagCoeff a i * s i) / 3

/--
**Theorem 1 (`YM332` Explicit `Fin 8 × Fin 3` Gell-Mann Orthonormality & `4/3` Casimir Eigenvalue):**
Proves generator trace orthonormality `∑ i, (T_a^2)_{ii} = 1/2` for all `a : Fin 8`, color-isotropic
Casimir eigenvalue `∑ a, (T_a^2)_{ii} = 4/3` for all `i : Fin 3`, and total Casimir trace `4`.
-/
theorem ym332_explicit_fin8_gell_mann_trace_orthonormality_and_casimir_four_thirds :
    (∀ a : Fin 8, (∑ i : Fin 3, gellMannSqDiag a i) = 1 / 2) ∧
    (∀ i : Fin 3, (∑ a : Fin 8, gellMannSqDiag a i) = 4 / 3) ∧
    ((∑ a : Fin 8, ∑ i : Fin 3, gellMannSqDiag a i) = 4) := by
  have h_row : ∀ a : Fin 8, (∑ i : Fin 3, gellMannSqDiag a i) = 1 / 2 := by
    intro a
    fin_cases a <;> simp [Fin.sum_univ_three, gellMannSqDiag] <;> norm_num
  have h_col : ∀ i : Fin 3, (∑ a : Fin 8, gellMannSqDiag a i) = 4 / 3 := by
    intro i
    fin_cases i <;> simp [Fin.sum_univ_eight, gellMannSqDiag] <;> norm_num
  have h_tot : (∑ a : Fin 8, ∑ i : Fin 3, gellMannSqDiag a i) = 4 := by
    simp_rw [h_row]
    norm_num
  exact ⟨h_row, h_col, h_tot⟩

/--
**Theorem 2 (`YM332` `Fin 8` Lie-Derivative Gradient Ceiling `4/27` & Cartan Bakry–Émery Ratio `1/18`):**
Proves `∑ a : Fin 8, (gellMannLieDeriv s a)^2 = su3CasimirGradSq (s 0) (s 1) (s 2) ≤ 4/27`
for all `|s i| ≤ 1`, and evaluates the explicit Cartan clock gradient norm `1/12` whose
Bakry–Émery ratio `(1/12) / (3/2) = 1/18` matches the Peter–Weyl `SU(3)` Haar variance `1/(2*3^2)`.
-/
theorem ym332_fin8_lie_derivative_gradient_ceiling_and_cartan_bakry_emery_ratio :
    (∀ s : Fin 3 → ℝ,
      (∑ a : Fin 8, gellMannLieDeriv s a ^ 2) = su3CasimirGradSq (s 0) (s 1) (s 2)) ∧
    (∀ s : Fin 3 → ℝ, (∀ i : Fin 3, |s i| ≤ 1) →
      0 ≤ (∑ a : Fin 8, gellMannLieDeriv s a ^ 2) ∧
      (∑ a : Fin 8, gellMannLieDeriv s a ^ 2) ≤ 4 / 27) ∧
    ((∑ a : Fin 8, gellMannLieDeriv cartanClockIm a ^ 2) = 1 / 12 ∧
     (1 / 12 : ℝ) / (3 / 2 : ℝ) = 1 / 18 ∧
     (1 / 18 : ℝ) = 1 / (2 * (3 : ℝ) ^ 2)) := by
  have h_sq3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have h_eq : ∀ s : Fin 3 → ℝ,
      (∑ a : Fin 8, gellMannLieDeriv s a ^ 2) = su3CasimirGradSq (s 0) (s 1) (s 2) := by
    intro s
    have h0 : gellMannLieDeriv s 0 = 0 := by simp [gellMannLieDeriv, gellMannDiagCoeff]
    have h1 : gellMannLieDeriv s 1 = 0 := by simp [gellMannLieDeriv, gellMannDiagCoeff]
    have h3 : gellMannLieDeriv s 3 = 0 := by simp [gellMannLieDeriv, gellMannDiagCoeff]
    have h4 : gellMannLieDeriv s 4 = 0 := by simp [gellMannLieDeriv, gellMannDiagCoeff]
    have h5 : gellMannLieDeriv s 5 = 0 := by simp [gellMannLieDeriv, gellMannDiagCoeff]
    have h6 : gellMannLieDeriv s 6 = 0 := by simp [gellMannLieDeriv, gellMannDiagCoeff]
    have h2 : gellMannLieDeriv s 2 ^ 2 = (s 0 - s 1) ^ 2 / 36 := by
      simp [gellMannLieDeriv, Fin.sum_univ_three, gellMannDiagCoeff]
      ring
    have h7 : gellMannLieDeriv s 7 ^ 2 = (s 0 + s 1 - 2 * s 2) ^ 2 / 108 := by
      have h_lin : gellMannLieDeriv s 7 = (s 0 + s 1 - 2 * s 2) / (6 * Real.sqrt 3) := by
        simp [gellMannLieDeriv, Fin.sum_univ_three, gellMannDiagCoeff]
        ring
      rw [h_lin, div_pow, mul_pow, h_sq3]
      ring
    simp only [Fin.sum_univ_eight]
    change gellMannLieDeriv s 0 ^ 2 + gellMannLieDeriv s 1 ^ 2 + gellMannLieDeriv s 2 ^ 2 +
        gellMannLieDeriv s 3 ^ 2 + gellMannLieDeriv s 4 ^ 2 + gellMannLieDeriv s 5 ^ 2 +
        gellMannLieDeriv s 6 ^ 2 + gellMannLieDeriv s 7 ^ 2 =
      su3CasimirGradSq (s 0) (s 1) (s 2)
    rw [h0, h1, h3, h4, h5, h6, h2, h7]
    dsimp [su3CasimirGradSq, su3FrobeniusGradSq]
    ring
  have h_bound : ∀ s : Fin 3 → ℝ, (∀ i : Fin 3, |s i| ≤ 1) →
      0 ≤ (∑ a : Fin 8, gellMannLieDeriv s a ^ 2) ∧
      (∑ a : Fin 8, gellMannLieDeriv s a ^ 2) ≤ 4 / 27 := by
    intro s hs
    rw [h_eq s]
    have h_ym322 := ym322_su3_casimir_and_eigenvalue_gradient_norm_bound
      (s 0) (s 1) (s 2) (hs 0) (hs 1) (hs 2)
    exact ⟨h_ym322.2.1, h_ym322.2.2.1⟩
  have h_cartan : (∑ a : Fin 8, gellMannLieDeriv cartanClockIm a ^ 2) = 1 / 12 := by
    rw [h_eq cartanClockIm]
    dsimp [su3CasimirGradSq, su3FrobeniusGradSq, cartanClockIm]
    nlinarith [h_sq3]
  refine ⟨h_eq, h_bound, h_cartan, ?_, ?_⟩ <;> norm_num

#print axioms ym332_explicit_fin8_gell_mann_trace_orthonormality_and_casimir_four_thirds
#print axioms ym332_fin8_lie_derivative_gradient_ceiling_and_cartan_bakry_emery_ratio

end YangMillsBlueprint.Certificates

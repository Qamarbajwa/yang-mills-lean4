/-
Copyright (c) 2026 Qamar Munawer. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Qamar Munawer

Methodology note: ai is being used as a tool.
-/
import Mathlib.Analysis.Complex.Basic
import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic.Group
import YangMillsBlueprint.Certificates.YM195_SixAryParentChildTreeAndZ3TriangleCert

/-!
# YM-196: Exact Bridge Between Non-Abelian Matrix Multiplication (`Stage L126`) and the
# Parent-Child `27 - 2|Z|^2` Weyl-Deltoid Triangle Wall (`Stage L128`) + Protein Hinge Folding

EPISTEMIC BOUNDARY:
`status: verified-finite` | `open_horizon_lock: STRICTLY OPEN` (4D continuum mass gap remains open).
-/

set_option linter.unusedSimpArgs false

namespace YangMillsBlueprint.Certificates

open scoped BigOperators Matrix

/-- Squared Frobenius norm `∑_{i,j} |M_{i,j}|^2` on `3x3` complex matrices. -/
noncomputable def frobNormSq3 (M : Matrix (Fin 3) (Fin 3) ℂ) : ℝ :=
  ∑ i : Fin 3, ∑ j : Fin 3, Complex.normSq (M i j)

/-- Matrix trace `M_{0,0} + M_{1,1} + M_{2,2}` on `3x3` complex matrices. -/
def tr3 (M : Matrix (Fin 3) (Fin 3) ℂ) : ℂ :=
  ∑ i : Fin 3, M i i

/-- Unitary `3x3` matrix predicate `U^H * U = I_3`. -/
def IsUnitary3 (U : Matrix (Fin 3) (Fin 3) ℂ) : Prop :=
  U.conjTranspose * U = 1

/-- **Theorem 1 (Exact Non-Abelian `2x2` Lasso Parent Factorization on Any `[Group G]`):** -/
theorem ym196_nonabelian_2x2_lasso_plaquette_factorization
    {G : Type*} [Group G]
    (χ : G → ℂ) (h_conj : ∀ g u : G, χ (g * u * g⁻¹) = χ u)
    (a0 a1 h0 h1 c0 c1 d0 d1 v0 v1 b0 b1 : G) :
    let P00 := a0 * v0 * h0⁻¹ * d0⁻¹
    let P10 := a1 * b0 * h1⁻¹ * v0⁻¹
    let P01 := h0 * v1 * c0⁻¹ * d1⁻¹
    let P11 := h1 * b1 * c1⁻¹ * v1⁻¹
    let γ_top := a0 * a1 * b0 * (h0 * h1)⁻¹
    let L1 := (γ_top * h0) * P11 * (γ_top * h0)⁻¹
    let L2 := γ_top * P01 * γ_top⁻¹
    let L3 := a0 * P10 * a0⁻¹
    let L4 := P00
    L1 * L2 * L3 * L4 = (a0 * a1) * (b0 * b1) * (c0 * c1)⁻¹ * (d0 * d1)⁻¹ ∧
    χ L1 = χ P11 ∧ χ L2 = χ P01 ∧ χ L3 = χ P10 ∧ χ L4 = χ P00 := by
  intro P00 P10 P01 P11 γ_top L1 L2 L3 L4
  refine ⟨?_, h_conj (γ_top * h0) P11, h_conj γ_top P01, h_conj a0 P10, rfl⟩
  dsimp [L1, L2, L3, L4, γ_top, P00, P10, P01, P11]
  group

/-- Helper: every `IsUnitary3 U` has `frobNormSq3 U = 3`. -/
lemma frobNormSq3_eq_three_of_unitary {U : Matrix (Fin 3) (Fin 3) ℂ} (hU : IsUnitary3 U) :
    frobNormSq3 U = 3 := by
  have hcol : ∀ j : Fin 3, ∑ i : Fin 3, Complex.normSq (U i j) = 1 := by
    intro j
    have hjj : (U.conjTranspose * U) j j = (1 : Matrix (Fin 3) (Fin 3) ℂ) j j := by rw [hU]
    have hre := congrArg Complex.re hjj
    simp only [Matrix.mul_apply, Matrix.conjTranspose_apply, Matrix.one_apply_eq,
      Fin.sum_univ_three, Complex.add_re, Complex.mul_re,
      Complex.star_def, Complex.conj_re, Complex.conj_im, Complex.one_re,
      Complex.normSq_apply] at hre ⊢
    linarith
  have h0 := hcol 0
  have h1 := hcol 1
  have h2 := hcol 2
  simp only [frobNormSq3, Fin.sum_univ_three] at h0 h1 h2 ⊢
  linarith

/-- Helper: `IsUnitary3` is closed under matrix multiplication. -/
lemma isUnitary3_mul {A B : Matrix (Fin 3) (Fin 3) ℂ} (hA : IsUnitary3 A) (hB : IsUnitary3 B) :
    IsUnitary3 (A * B) := by
  unfold IsUnitary3 at *
  rw [Matrix.conjTranspose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc A.conjTranspose A B, hA, Matrix.one_mul, hB]

/-- Helper: Lagrange Cauchy-Schwarz `|tr3 M|^2 <= 3 * frobNormSq3 M` on `3x3` complex matrices. -/
lemma normSq_tr3_le_three_frob (M : Matrix (Fin 3) (Fin 3) ℂ) :
    Complex.normSq (tr3 M) ≤ 3 * frobNormSq3 M := by
  have h_lag : 3 * frobNormSq3 M - Complex.normSq (tr3 M) =
      Complex.normSq (M 0 0 - M 1 1) + Complex.normSq (M 1 1 - M 2 2) + Complex.normSq (M 2 2 - M 0 0) +
      3 * (Complex.normSq (M 0 1) + Complex.normSq (M 0 2) + Complex.normSq (M 1 0) +
           Complex.normSq (M 1 2) + Complex.normSq (M 2 0) + Complex.normSq (M 2 1)) := by
    simp only [frobNormSq3, tr3, Fin.sum_univ_three, Complex.normSq_apply,
      Complex.add_re, Complex.add_im, Complex.sub_re, Complex.sub_im]
    ring
  linarith [h_lag,
    Complex.normSq_nonneg (M 0 0 - M 1 1), Complex.normSq_nonneg (M 1 1 - M 2 2),
    Complex.normSq_nonneg (M 2 2 - M 0 0), Complex.normSq_nonneg (M 0 1),
    Complex.normSq_nonneg (M 0 2), Complex.normSq_nonneg (M 1 0),
    Complex.normSq_nonneg (M 1 2), Complex.normSq_nonneg (M 2 0),
    Complex.normSq_nonneg (M 2 1)]

/-- **Theorem 2 (Cyclic-Parallelogram Non-Abelian Twist Contraction Into the `27 - 2|Z|^2` Wall):** -/
theorem ym196_unitary3_cyclic_parallelogram_twist_contraction
    (A B : Matrix (Fin 3) (Fin 3) ℂ) (hA : IsUnitary3 A) (hB : IsUnitary3 B) :
    IsUnitary3 (A * B) ∧
    frobNormSq3 (A * B - B * A) =
      6 - 2 * (tr3 ((A * B) * (B * A).conjTranspose)).re ∧
    Complex.normSq (tr3 (A * B)) ≤ 9 - (3 / 4 : ℝ) * frobNormSq3 (A * B - B * A) ∧
    9 + (3 / 2 : ℝ) * frobNormSq3 (A * B - B * A) ≤
      27 - 2 * Complex.normSq (tr3 (A * B)) := by
  have hAB : IsUnitary3 (A * B) := isUnitary3_mul hA hB
  have hBA : IsUnitary3 (B * A) := isUnitary3_mul hB hA
  have h_nX : frobNormSq3 (A * B) = 3 := frobNormSq3_eq_three_of_unitary hAB
  have h_nY : frobNormSq3 (B * A) = 3 := frobNormSq3_eq_three_of_unitary hBA
  set X := A * B
  set Y := B * A
  have h_comm_frob : frobNormSq3 (X - Y) = 6 - 2 * (tr3 (X * Y.conjTranspose)).re := by
    have h_alg : frobNormSq3 (X - Y) =
        frobNormSq3 X + frobNormSq3 Y - 2 * (tr3 (X * Y.conjTranspose)).re := by
      simp only [frobNormSq3, tr3, Matrix.sub_apply, Matrix.mul_apply, Matrix.conjTranspose_apply,
        Fin.sum_univ_three, Complex.normSq_apply, Complex.sub_re, Complex.sub_im,
        Complex.add_re, Complex.mul_re, Complex.star_def,
        Complex.conj_re, Complex.conj_im]
      ring
    rw [h_alg, h_nX, h_nY]; ring
  have h_cyc : tr3 X = tr3 Y := by
    dsimp [X, Y]
    simp only [tr3, Matrix.mul_apply, Fin.sum_univ_three]
    ring
  let M : Matrix (Fin 3) (Fin 3) ℂ := ((1 / 2 : ℝ) : ℂ) • (X + Y)
  have h_trM : tr3 M = tr3 X := by
    have h_sum : tr3 M = (1 / 2 : ℂ) * (tr3 X + tr3 Y) := by
      simp only [M, tr3, Matrix.smul_apply, Matrix.add_apply, smul_eq_mul, Fin.sum_univ_three]
      push_cast; ring
    rw [h_sum, h_cyc]; ring
  have h_para : frobNormSq3 M + (1 / 4 : ℝ) * frobNormSq3 (X - Y) = 3 := by
    have hp_alg : frobNormSq3 M + (1 / 4 : ℝ) * frobNormSq3 (X - Y) =
        (1 / 2 : ℝ) * (frobNormSq3 X + frobNormSq3 Y) := by
      simp only [M, frobNormSq3, Matrix.smul_apply, Matrix.add_apply, Matrix.sub_apply,
        smul_eq_mul, Fin.sum_univ_three, Complex.normSq_apply, Complex.add_re, Complex.add_im,
        Complex.sub_re, Complex.sub_im, Complex.mul_re, Complex.mul_im, Complex.ofReal_re,
        Complex.ofReal_im]
      ring
    rw [hp_alg, h_nX, h_nY]; norm_num
  have h_cs := normSq_tr3_le_three_frob M
  have h_tr_bound : Complex.normSq (tr3 X) ≤ 9 - (3 / 4 : ℝ) * frobNormSq3 (X - Y) := by
    rw [← h_trM]
    linarith
  exact ⟨hAB, h_comm_frob, h_tr_bound, by linarith⟩

/-- **Theorem 3 (Explicit `SU(3)` Clock-Shift Benchmark Attaining Sharp Twist `||PQ - QP||_F^2 = 9`):** -/
theorem ym196_su3_clock_shift_sharp_nine_benchmark :
    let ω₃ : ℂ := ⟨-1 / 2, Real.sqrt 3 / 2⟩
    let P : Matrix (Fin 3) (Fin 3) ℂ := Matrix.of ![![1, 0, 0], ![0, ω₃, 0], ![0, 0, ω₃ ^ 2]]
    let Q : Matrix (Fin 3) (Fin 3) ℂ := Matrix.of ![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]]
    P.det = 1 ∧ Q.det = 1 ∧
    frobNormSq3 (P * Q - Q * P) = 9 ∧
    Complex.normSq (tr3 (P * Q)) = 0 ∧
    27 - 2 * Complex.normSq (tr3 (P * Q)) = 27 := by
  intro ω₃ P Q
  have hs3 : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hs3' : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num)
  have hω_cube : ω₃ ^ 3 = 1 := by
    apply Complex.ext
    · simp only [ω₃, pow_three, Complex.mul_re, Complex.mul_im, Complex.one_re]
      linear_combination (3 / 8 : ℝ) * hs3
    · simp only [ω₃, pow_three, Complex.mul_re, Complex.mul_im, Complex.one_im]
      linear_combination -(Real.sqrt 3 / 8) * hs3
  have hP_det : P.det = 1 := by
    rw [Matrix.det_fin_three]
    simp only [P, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons,
      Matrix.cons_val_two, Matrix.tail_cons, mul_zero, zero_mul, add_zero, sub_zero, one_mul]
    rw [← pow_succ', hω_cube]
  have hQ_det : Q.det = 1 := by
    rw [Matrix.det_fin_three]
    simp only [Q, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons,
      Matrix.cons_val_two, Matrix.tail_cons]
    norm_num
  have h_frob9 : frobNormSq3 (P * Q - Q * P) = 9 := by
    simp only [frobNormSq3, P, Q, Matrix.sub_apply, Matrix.mul_apply, Matrix.of_apply,
      Fin.sum_univ_three, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons,
      Matrix.cons_val_two, Matrix.tail_cons]
    simp only [ω₃, sq, Complex.normSq_apply, Complex.sub_re, Complex.sub_im,
      Complex.add_re, Complex.add_im, Complex.mul_re, Complex.mul_im,
      Complex.one_re, Complex.one_im, Complex.zero_re, Complex.zero_im]
    nlinarith [hs3]
  have h_tr0 : Complex.normSq (tr3 (P * Q)) = 0 := by
    simp [tr3, P, Q, Matrix.mul_apply, Matrix.of_apply, Fin.sum_univ_three]
  exact ⟨hP_det, hQ_det, h_frob9, h_tr0, by rw [h_tr0]; norm_num⟩

/-- **Theorem 4 (Protein-Folding Backbone Chain `List.prod`, Hinged Plaquette Identity & Folding Funnel):** -/
theorem ym196_protein_hinge_folding_chain_and_funnel_contraction :
    (∀ (L : List (Matrix (Fin 3) (Fin 3) ℂ)),
      (∀ U ∈ L, IsUnitary3 U ∧ U.det = 1) →
      IsUnitary3 L.prod ∧ L.prod.det = 1 ∧ Complex.normSq (tr3 L.prod) ≤ 9) ∧
    (∀ {G : Type*} [Group G] (A U_hinge B : G),
      (A * U_hinge) * (U_hinge⁻¹ * B) = A * B) ∧
    (∀ (U₁ U₂ : Matrix (Fin 3) (Fin 3) ℂ),
      IsUnitary3 U₁ → IsUnitary3 U₂ →
      frobNormSq3 (U₁ * U₂ - 1) = frobNormSq3 (U₁ - U₂.conjTranspose) ∧
      frobNormSq3 (U₁ - U₂.conjTranspose) = 6 - 2 * (tr3 (U₁ * U₂)).re) ∧
    (∀ (ρ : ℝ) (D : ℕ → ℝ), 0 ≤ ρ → (∀ k : ℕ, D (k + 1) ≤ ρ * D k) →
      ∀ m : ℕ, D m ≤ (ρ ^ m) * D 0) := by
  refine ⟨?_, fun A U_hinge B => by group, ?_, ?_⟩
  · intro L
    induction L with
    | nil =>
      intro _
      rw [List.prod_nil]
      have h1_unit : IsUnitary3 (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
        unfold IsUnitary3; rw [Matrix.conjTranspose_one, Matrix.mul_one]
      have hf : frobNormSq3 (1 : Matrix (Fin 3) (Fin 3) ℂ) = 3 := frobNormSq3_eq_three_of_unitary h1_unit
      have hcs := normSq_tr3_le_three_frob (1 : Matrix (Fin 3) (Fin 3) ℂ)
      exact ⟨h1_unit, Matrix.det_one, by linarith⟩
    | cons U Us ih =>
      intro hAll
      have hU := hAll U List.mem_cons_self
      have hUs := ih (fun V hV => hAll V (List.mem_cons_of_mem U hV))
      rw [List.prod_cons]
      have h_prod_unit : IsUnitary3 (U * Us.prod) := isUnitary3_mul hU.1 hUs.1
      have h_prod_det : (U * Us.prod).det = 1 := by rw [Matrix.det_mul, hU.2, hUs.2.1, mul_one]
      have hf : frobNormSq3 (U * Us.prod) = 3 := frobNormSq3_eq_three_of_unitary h_prod_unit
      have hcs := normSq_tr3_le_three_frob (U * Us.prod)
      exact ⟨h_prod_unit, h_prod_det, by linarith⟩
  · intro U₁ U₂ hU₁ hU₂
    have hP : IsUnitary3 (U₁ * U₂) := isUnitary3_mul hU₁ hU₂
    have hn1 : frobNormSq3 U₁ = 3 := frobNormSq3_eq_three_of_unitary hU₁
    have hn2 : frobNormSq3 U₂ = 3 := frobNormSq3_eq_three_of_unitary hU₂
    have hnP : frobNormSq3 (U₁ * U₂) = 3 := frobNormSq3_eq_three_of_unitary hP
    have h_lhs : frobNormSq3 (U₁ * U₂ - 1) = 6 - 2 * (tr3 (U₁ * U₂)).re := by
      have ha : frobNormSq3 (U₁ * U₂ - 1) = frobNormSq3 (U₁ * U₂) + 3 - 2 * (tr3 (U₁ * U₂)).re := by
        simp only [frobNormSq3, tr3, Matrix.sub_apply, Matrix.one_apply, Fin.sum_univ_three,
          Fin.isValue, Complex.normSq_apply, Complex.sub_re, Complex.sub_im, Complex.add_re]
        norm_num
        ring
      rw [ha, hnP]; ring
    have h_rhs : frobNormSq3 (U₁ - U₂.conjTranspose) = 6 - 2 * (tr3 (U₁ * U₂)).re := by
      have hb : frobNormSq3 (U₁ - U₂.conjTranspose) =
          frobNormSq3 U₁ + frobNormSq3 U₂ - 2 * (tr3 (U₁ * U₂)).re := by
        simp only [frobNormSq3, tr3, Matrix.sub_apply, Matrix.mul_apply, Matrix.conjTranspose_apply,
          Fin.sum_univ_three, Complex.normSq_apply, Complex.sub_re, Complex.sub_im,
          Complex.add_re, Complex.mul_re, Complex.star_def,
          Complex.conj_re, Complex.conj_im]
        ring
      rw [hb, hn1, hn2]; ring
    exact ⟨by rw [h_lhs, h_rhs], h_rhs⟩
  · intro ρ D hρ h_step m
    induction m with
    | zero => simp
    | succ k ih =>
      calc D (k + 1) ≤ ρ * D k := h_step k
        _ ≤ ρ * ((ρ ^ k) * D 0) := mul_le_mul_of_nonneg_left ih hρ
        _ = (ρ ^ (k + 1)) * D 0 := by rw [pow_succ']; ring

end YangMillsBlueprint.Certificates

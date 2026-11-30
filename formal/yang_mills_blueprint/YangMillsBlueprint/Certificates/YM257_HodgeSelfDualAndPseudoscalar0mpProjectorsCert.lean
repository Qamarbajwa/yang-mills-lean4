import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic

/-!
# YM257: 4D Hodge Star `6 = 3_SD ⊕ 3_ASD` Split and Parity-Odd `0-+` Pseudoscalar Glueball Channel

Pairs with `YM250`'s parity-even `0++ / 2++` chromomagnetic projectors (`6 = 1_{A₁⁺} ⊕ 2_{E⁺} ⊕ 3_{T₂⁺}`)
by formalizing the 4D Euclidean Hodge star involution on `Λ²(ℝ⁴) ≅ ℝ³_E ⊕ ℝ³_B ≅ ℝ⁶` and the
parity-odd `0-+` Pontryagin pseudoscalar glueball channel:
1. `ym257_hodge_star_self_dual_and_anti_self_dual_six_projectors`:
   Constructs `hodgeStar6` swapping `(E, B) ↔ (B, E)`, `projSD6 = (1/2)(I₆ + ⋆₆)`, and
   `projASD6 = (1/2)(I₆ - ⋆₆)`, proving `⋆₆² = I₆`, symmetry, idempotence (`P² = P`), mutual
   orthogonality (`P_SD P_ASD = 0`), completeness (`P_SD + P_ASD = I₆`), spectral difference
   (`P_SD - P_ASD = ⋆₆`), and exact `6 = 3 ⊕ 3` chiral trace dimensions.
2. `ym257_pseudoscalar_0mp_parity_odd_pontryagin_and_bogomolnyi_bound`:
   Under 3D spatial parity `parityOp6 : (E, B) ↦ (-E, +B)` (`E` polar vector, `B` axial vector),
   proves:
   - `parityOp6 * hodgeStar6 * parityOp6 = -hodgeStar6` and `parityOp6 * projSD6 * parityOp6 = projASD6`,
   - Exact Pontryagin `0-+` bilinear identity `v ⬝ᵥ (⋆₆ v) = 2(E · B) = ‖P_SD v‖² - ‖P_ASD v‖²`,
   - Parity-even invariance of `0++` action density `(P v) ⬝ᵥ (P v) = v ⬝ᵥ v` vs. strict parity-odd
     sign flip `(P v) ⬝ᵥ (⋆₆ (P v)) = -(v ⬝ᵥ (⋆₆ v))` certifying `P = -1` (`0-+`),
   - Exact Bogomol'nyi topological bound `|v ⬝ᵥ (⋆₆ v)| ≤ v ⬝ᵥ v` (`2 |E · B| ≤ ‖E‖² + ‖B‖²`).

Author: Qamar Munawer
Date: November 28, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

open scoped Matrix BigOperators

private lemma sum_fin6 (f : Fin 6 → ℝ) :
    (∑ i : Fin 6, f i) = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 := by
  simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero]
  change f 0 + (f 1 + (f 2 + (f 3 + (f 4 + f 5)))) = f 0 + f 1 + f 2 + f 3 + f 4 + f 5
  ring

/-- `6×6` 4D Hodge star matrix on `(E₀, E₁, E₂, B₀, B₁, B₂)` swapping `E ↔ B`. -/
def hodgeStar6 : Matrix (Fin 6) (Fin 6) ℝ :=
  Matrix.of fun i j => if i.val + 3 = j.val ∨ j.val + 3 = i.val then (1 : ℝ) else 0

/-- `6×6` self-dual projector `P_SD = (1/2)(I₆ + ⋆₆)` (rank `3`). -/
noncomputable def projSD6 : Matrix (Fin 6) (Fin 6) ℝ :=
  ((1 : ℝ) / 2) • ((1 : Matrix (Fin 6) (Fin 6) ℝ) + hodgeStar6)

/-- `6×6` anti-self-dual projector `P_ASD = (1/2)(I₆ - ⋆₆)` (rank `3`). -/
noncomputable def projASD6 : Matrix (Fin 6) (Fin 6) ℝ :=
  ((1 : ℝ) / 2) • ((1 : Matrix (Fin 6) (Fin 6) ℝ) - hodgeStar6)

/-- `6×6` 3D spatial parity operator `(E, B) ↦ (-E, +B)` (`diag(-1,-1,-1,+1,+1,+1)`). -/
def parityOp6 : Matrix (Fin 6) (Fin 6) ℝ :=
  Matrix.of fun i j => if i = j then (if i.val < 3 then -(1 : ℝ) else 1) else 0

private lemma hodgeStar6_sq : hodgeStar6 * hodgeStar6 = 1 := by
  ext i j
  rw [Matrix.mul_apply, sum_fin6]
  fin_cases i <;> fin_cases j <;> simp [hodgeStar6]

private lemma parityOp6_sq : parityOp6 * parityOp6 = 1 := by
  ext i j
  rw [Matrix.mul_apply, sum_fin6]
  fin_cases i <;> fin_cases j <;> simp [parityOp6]

private lemma parityOp6_mul_hodgeStar6 :
    parityOp6 * hodgeStar6 = -(hodgeStar6 * parityOp6) := by
  ext i j
  rw [Matrix.mul_apply, Matrix.neg_apply, Matrix.mul_apply, sum_fin6, sum_fin6]
  fin_cases i <;> fin_cases j <;> simp [parityOp6, hodgeStar6]

private lemma hodgeStar6_mulVec_vals (v : Fin 6 → ℝ) :
    (hodgeStar6.mulVec v) 0 = v 3 ∧ (hodgeStar6.mulVec v) 1 = v 4 ∧
    (hodgeStar6.mulVec v) 2 = v 5 ∧ (hodgeStar6.mulVec v) 3 = v 0 ∧
    (hodgeStar6.mulVec v) 4 = v 1 ∧ (hodgeStar6.mulVec v) 5 = v 2 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
  · rw [Matrix.mulVec, dotProduct, sum_fin6]
    simp [hodgeStar6]

private lemma parityOp6_mulVec_vals (v : Fin 6 → ℝ) :
    (parityOp6.mulVec v) 0 = -v 0 ∧ (parityOp6.mulVec v) 1 = -v 1 ∧
    (parityOp6.mulVec v) 2 = -v 2 ∧ (parityOp6.mulVec v) 3 = v 3 ∧
    (parityOp6.mulVec v) 4 = v 4 ∧ (parityOp6.mulVec v) 5 = v 5 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
  · rw [Matrix.mulVec, dotProduct, sum_fin6]
    simp [parityOp6]

/-- 1. 4D HODGE STAR INVOLUTION & `6 = 3_SD ⊕ 3_ASD` CHIRAL PROJECTORS (`0` AXIOMS): -/
theorem ym257_hodge_star_self_dual_and_anti_self_dual_six_projectors :
    (hodgeStar6ᵀ = hodgeStar6 ∧ hodgeStar6 * hodgeStar6 = 1 ∧ Matrix.trace hodgeStar6 = 0) ∧
    (projSD6ᵀ = projSD6 ∧ projASD6ᵀ = projASD6) ∧
    (projSD6 * projSD6 = projSD6 ∧
     projASD6 * projASD6 = projASD6 ∧
     projSD6 * projASD6 = 0) ∧
    (projSD6 + projASD6 = 1 ∧ projSD6 - projASD6 = hodgeStar6) ∧
    (Matrix.trace projSD6 = 3 ∧ Matrix.trace projASD6 = 3) := by
  have hstar_sym : hodgeStar6ᵀ = hodgeStar6 := by
    ext i j; fin_cases i <;> fin_cases j <;> simp [hodgeStar6]
  have hstar_tr : Matrix.trace hodgeStar6 = 0 := by
    rw [Matrix.trace, sum_fin6]
    simp [Matrix.diag, hodgeStar6]
  have hone_tr : Matrix.trace (1 : Matrix (Fin 6) (Fin 6) ℝ) = 6 := by
    rw [Matrix.trace, sum_fin6]
    norm_num
  refine ⟨⟨hstar_sym, hodgeStar6_sq, hstar_tr⟩, ⟨?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · unfold projSD6
    rw [Matrix.transpose_smul, Matrix.transpose_add, Matrix.transpose_one, hstar_sym]
  · unfold projASD6
    rw [Matrix.transpose_smul, Matrix.transpose_sub, Matrix.transpose_one, hstar_sym]
  · unfold projSD6
    simp only [smul_mul_assoc, mul_smul_comm, mul_add, add_mul, mul_one, one_mul, hodgeStar6_sq]
    ext i j
    simp only [Matrix.smul_apply, Matrix.add_apply, smul_eq_mul]
    ring
  · unfold projASD6
    simp only [smul_mul_assoc, mul_smul_comm, mul_sub, sub_mul, mul_one, one_mul, hodgeStar6_sq]
    ext i j
    simp only [Matrix.smul_apply, Matrix.sub_apply, smul_eq_mul]
    ring
  · unfold projSD6 projASD6
    simp only [smul_mul_assoc, mul_smul_comm, mul_sub, add_mul, mul_one, one_mul, hodgeStar6_sq]
    ext i j
    simp only [Matrix.smul_apply, Matrix.add_apply, Matrix.sub_apply, Matrix.zero_apply, smul_eq_mul]
    ring
  · unfold projSD6 projASD6
    ext i j
    simp only [Matrix.add_apply, Matrix.smul_apply, Matrix.sub_apply, smul_eq_mul]
    ring
  · unfold projSD6 projASD6
    ext i j
    simp only [Matrix.sub_apply, Matrix.smul_apply, Matrix.add_apply, smul_eq_mul]
    ring
  · unfold projSD6
    rw [Matrix.trace_smul, Matrix.trace_add, hone_tr, hstar_tr, smul_eq_mul]
    norm_num
  · unfold projASD6
    rw [Matrix.trace_smul, Matrix.trace_sub, hone_tr, hstar_tr, smul_eq_mul]
    norm_num

/-- 2. PARITY-ODD `0-+` PONTRYAGIN PSEUDOSCALAR CHANNEL & BOGOMOL'NYI TOPOLOGICAL BOUND (`0` AXIOMS): -/
theorem ym257_pseudoscalar_0mp_parity_odd_pontryagin_and_bogomolnyi_bound
    (v : Fin 6 → ℝ) :
    (parityOp6 * parityOp6 = 1 ∧
     parityOp6 * hodgeStar6 * parityOp6 = -hodgeStar6 ∧
     parityOp6 * projSD6 * parityOp6 = projASD6) ∧
    (dotProduct v (hodgeStar6.mulVec v) = 2 * (v 0 * v 3 + v 1 * v 4 + v 2 * v 5) ∧
     dotProduct (projSD6.mulVec v) (projSD6.mulVec v) +
       dotProduct (projASD6.mulVec v) (projASD6.mulVec v) = dotProduct v v ∧
     dotProduct (projSD6.mulVec v) (projSD6.mulVec v) -
       dotProduct (projASD6.mulVec v) (projASD6.mulVec v) = dotProduct v (hodgeStar6.mulVec v)) ∧
    (dotProduct (parityOp6.mulVec v) (parityOp6.mulVec v) = dotProduct v v ∧
     dotProduct (parityOp6.mulVec v) (hodgeStar6.mulVec (parityOp6.mulVec v)) =
       -dotProduct v (hodgeStar6.mulVec v) ∧
     |dotProduct v (hodgeStar6.mulVec v)| ≤ dotProduct v v) := by
  have hpar_conj : parityOp6 * hodgeStar6 * parityOp6 = -hodgeStar6 := by
    rw [parityOp6_mul_hodgeStar6, Matrix.neg_mul, mul_assoc, parityOp6_sq, mul_one]
  obtain ⟨hs0, hs1, hs2, hs3, hs4, hs5⟩ := hodgeStar6_mulVec_vals v
  obtain ⟨hp0, hp1, hp2, hp3, hp4, hp5⟩ := parityOp6_mulVec_vals v
  obtain ⟨hps0, hps1, hps2, hps3, hps4, hps5⟩ := hodgeStar6_mulVec_vals (parityOp6.mulVec v)
  have hsd_vec : projSD6.mulVec v = ((1 : ℝ) / 2) • (v + hodgeStar6.mulVec v) := by
    ext i
    fin_cases i <;> simp [projSD6, Matrix.mulVec, dotProduct, sum_fin6] <;> ring
  have hasd_vec : projASD6.mulVec v = ((1 : ℝ) / 2) • (v - hodgeStar6.mulVec v) := by
    ext i
    fin_cases i <;> simp [projASD6, Matrix.mulVec, dotProduct, sum_fin6] <;> ring
  have hsum :
      dotProduct (projSD6.mulVec v) (projSD6.mulVec v) +
        dotProduct (projASD6.mulVec v) (projASD6.mulVec v) = dotProduct v v := by
    rw [hsd_vec, hasd_vec, dotProduct, dotProduct, dotProduct, sum_fin6, sum_fin6, sum_fin6]
    simp only [Pi.smul_apply, Pi.add_apply, Pi.sub_apply, smul_eq_mul,
      hs0, hs1, hs2, hs3, hs4, hs5]
    ring
  have hdiff :
      dotProduct (projSD6.mulVec v) (projSD6.mulVec v) -
        dotProduct (projASD6.mulVec v) (projASD6.mulVec v) =
        dotProduct v (hodgeStar6.mulVec v) := by
    rw [hsd_vec, hasd_vec, dotProduct, dotProduct, dotProduct, sum_fin6, sum_fin6, sum_fin6]
    simp only [Pi.smul_apply, Pi.add_apply, Pi.sub_apply, smul_eq_mul,
      hs0, hs1, hs2, hs3, hs4, hs5]
    ring
  refine ⟨⟨parityOp6_sq, hpar_conj, ?_⟩, ⟨?_, hsum, hdiff⟩, ⟨?_, ?_, ?_⟩⟩
  · unfold projSD6 projASD6
    rw [Matrix.mul_smul, Matrix.smul_mul, mul_add, add_mul, mul_one,
      parityOp6_sq, hpar_conj]
    ext i j
    simp only [Matrix.smul_apply, Matrix.add_apply, Matrix.sub_apply, Matrix.neg_apply, smul_eq_mul]
    ring
  · rw [dotProduct, sum_fin6, hs0, hs1, hs2, hs3, hs4, hs5]
    ring
  · rw [dotProduct, dotProduct, sum_fin6, sum_fin6, hp0, hp1, hp2, hp3, hp4, hp5]
    ring
  · rw [dotProduct, dotProduct, sum_fin6, sum_fin6,
      hps0, hps1, hps2, hps3, hps4, hps5,
      hp0, hp1, hp2, hp3, hp4, hp5,
      hs0, hs1, hs2, hs3, hs4, hs5]
    ring
  · have hsd_nn : 0 ≤ dotProduct (projSD6.mulVec v) (projSD6.mulVec v) :=
      Finset.sum_nonneg fun i _ => mul_self_nonneg _
    have hasd_nn : 0 ≤ dotProduct (projASD6.mulVec v) (projASD6.mulVec v) :=
      Finset.sum_nonneg fun i _ => mul_self_nonneg _
    exact abs_le.mpr ⟨by linarith, by linarith⟩

end YangMillsBlueprint.Certificates

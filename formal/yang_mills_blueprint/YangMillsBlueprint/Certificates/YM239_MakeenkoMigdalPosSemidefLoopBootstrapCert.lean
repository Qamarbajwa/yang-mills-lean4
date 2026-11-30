import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Symmetric
import Mathlib.Tactic

/-!
# YM239 (Phase 4A): Makeenko-Migdal Loop-Moment Positive-Semidefinite Cone Feasibility
# and `3×3` Plaquette-Chair Bootstrap Bounds

Closes `YM-010` Phase 2 (`SDP Loop Moment Positivity`) over real symmetric matrices:
1. `ym239_identity_posdef_interior_and_convex_cone_closure`: Proves that the strong-coupling vacuum
   identity matrix `(1 : Matrix (Fin n) (Fin n) ℝ)` is strictly positive-definite (`IsQuadPosDef`)
   and `IsQuadPosSemidef`, and that non-negative conic combinations `a • M₁ + b • M₂` preserve
   `IsQuadPosSemidef`.
2. `ym239_three_loop_moment_determinant_and_plaquette_bootstrap`: For the symmetric `3×3` Wilson
   loop moment matrix `M_loop(u_p, u_{2p})`, proves `det M_loop = (1 - u_{2p})(1 + u_{2p} - 2 u_p²)`
   and derives the non-perturbative bootstrap lower bound `2 u_p² - 1 ≤ u_{2p}` whenever `u_{2p} < 1`
   and `det M_loop ≥ 0`.

Author: Qamar Munawer
Date: November 27, 2026
Methodology Note: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

namespace YangMillsBlueprint.Certificates

open scoped BigOperators

/-- Real symmetric positive-semidefinite quadratic-form predicate `Mᵀ = M ∧ ∀ v, 0 ≤ v ⬝ᵥ (M v)`. -/
def IsQuadPosSemidef {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) : Prop :=
  M.IsSymm ∧ ∀ v : Fin n → ℝ, 0 ≤ dotProduct v (M.mulVec v)

/-- Real symmetric strictly positive-definite predicate `Mᵀ = M ∧ ∀ v ≠ 0, 0 < v ⬝ᵥ (M v)`. -/
def IsQuadPosDef {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) : Prop :=
  M.IsSymm ∧ ∀ v : Fin n → ℝ, v ≠ 0 → 0 < dotProduct v (M.mulVec v)

/-- Symmetric `3×3` Wilson plaquette / two-plaquette loop moment matrix. -/
def loopMoment3x3 (u_p u_2p : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![1, u_p, u_p; u_p, 1, u_2p; u_p, u_2p, 1]

/-- 1. IDENTITY INTERIOR FEASIBILITY & `IsQuadPosSemidef` CONIC CLOSURE (`YM-010` PHASE 2, `0` AXIOMS): -/
theorem ym239_identity_posdef_interior_and_convex_cone_closure
    (n : ℕ) {M₁ M₂ : Matrix (Fin n) (Fin n) ℝ} {a b : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hM₁ : IsQuadPosSemidef M₁) (hM₂ : IsQuadPosSemidef M₂) :
    IsQuadPosDef (1 : Matrix (Fin n) (Fin n) ℝ) ∧
    IsQuadPosSemidef (1 : Matrix (Fin n) (Fin n) ℝ) ∧
    IsQuadPosSemidef (a • M₁ + b • M₂) := by
  refine ⟨⟨Matrix.isSymm_one, ?_⟩, ⟨Matrix.isSymm_one, ?_⟩, ⟨?_, ?_⟩⟩
  · intro v hv
    rw [Matrix.one_mulVec]
    obtain ⟨i0, hi0⟩ : ∃ i : Fin n, v i ≠ 0 := by
      by_contra hall
      apply hv
      ext i
      by_contra hvi
      exact hall ⟨i, hvi⟩
    have hpos : 0 < v i0 * v i0 := mul_self_pos.mpr hi0
    have hle : v i0 * v i0 ≤ ∑ i : Fin n, v i * v i :=
      Finset.single_le_sum (fun i _ => mul_self_nonneg (v i)) (Finset.mem_univ i0)
    change 0 < ∑ i : Fin n, v i * v i
    linarith
  · intro v
    rw [Matrix.one_mulVec]
    exact Finset.sum_nonneg (fun i _ => mul_self_nonneg (v i))
  · exact (hM₁.1.smul a).add (hM₂.1.smul b)
  · intro v
    have hexp : dotProduct v ((a • M₁ + b • M₂).mulVec v) =
        a * dotProduct v (M₁.mulVec v) + b * dotProduct v (M₂.mulVec v) := by
      simp only [Matrix.add_mulVec, dotProduct_add]
      congr 1
      · simp only [Matrix.mulVec, dotProduct, Matrix.smul_apply, smul_eq_mul, Finset.mul_sum]
        refine Finset.sum_congr rfl (fun i _ => ?_)
        exact Finset.sum_congr rfl (fun j _ => by ring)
      · simp only [Matrix.mulVec, dotProduct, Matrix.smul_apply, smul_eq_mul, Finset.mul_sum]
        refine Finset.sum_congr rfl (fun i _ => ?_)
        exact Finset.sum_congr rfl (fun j _ => by ring)
    rw [hexp]
    exact add_nonneg (mul_nonneg ha (hM₁.2 v)) (mul_nonneg hb (hM₂.2 v))

/-- 2. EXACT `3×3` LOOP-BOOTSTRAP DETERMINANT & PLAQUETTE-CORRELATOR LOWER BOUND (`0` AXIOMS): -/
theorem ym239_three_loop_moment_determinant_and_plaquette_bootstrap
    (u_p u_2p : ℝ)
    (hminor2 : 0 ≤ 1 - u_p ^ 2)
    (hu2_lt : u_2p < 1)
    (hdet_nonneg : 0 ≤ (loopMoment3x3 u_p u_2p).det) :
    (loopMoment3x3 u_p u_2p).det = (1 - u_2p) * (1 + u_2p - 2 * u_p ^ 2) ∧
    |u_p| ≤ 1 ∧
    2 * u_p ^ 2 - 1 ≤ u_2p := by
  have hdet : (loopMoment3x3 u_p u_2p).det = (1 - u_2p) * (1 + u_2p - 2 * u_p ^ 2) := by
    unfold loopMoment3x3
    simp [Matrix.det_fin_three]
    ring
  have habs : |u_p| ≤ 1 := by
    rw [abs_le]
    constructor <;> nlinarith
  have hpos_fac : 0 < 1 - u_2p := by linarith
  have hprod : 0 ≤ (1 - u_2p) * (1 + u_2p - 2 * u_p ^ 2) := by
    rw [← hdet]
    exact hdet_nonneg
  have hinner : 0 ≤ 1 + u_2p - 2 * u_p ^ 2 := by nlinarith
  exact ⟨hdet, habs, by linarith⟩

end YangMillsBlueprint.Certificates

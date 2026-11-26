import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import RiemannBlueprint.PipelineStageL14YangMillsPolymerAndInstantonFloor

/-!
# Pipeline Stage L15: Euclidean SO(4) Rotational Defect & Wick-Rotated Relativistic Mass Shell

Hop 10 of the Stitch-CoScience Baton Kernel (`YM-HOP10-SO4-ROTATIONAL-AND-WICK-SHELL`),
paired with `scripts/pipeline/stage2m_ym_4d_cuda_so4_rotational_restoration.py` on `RTX A2000 8GB`.

Adapted from local repositories:
- `WickSemigroupMassShell.lean` (`massShellFourMom_quad`, `massShell_boost_invariant_gap`)
- `SymanzikRotationalBound.lean` (`symanzikBound_le_linear`)

Proves:
1. `ym_lorentz_boost_mass_shell_invariance`: Relativistic 4-momentum `(E, p1, p2, p3)` with
   `E^2 = m^2 + p1^2 + p2^2 + p3^2` preserves `E'^2 - p1'^2 - p2^2 - p3^2 = m^2 ≥ Δ^2`
   under any rapidity boost `φ : ℝ`.
2. `ym_euclidean_wick_decay_envelope`: For `0 ≤ tE` and `0 < Δ ≤ E`,
   `Real.exp (-(tE * E)) ≤ Real.exp (-(tE * Δ))`.
3. `ym_hypercubic_rotational_defect_contraction`: Quadratic Symanzik rotational anisotropy
   `C * a^2` shrinks strictly by `1 / k^2` under `a ↦ a / k` (`1 < k`).

Author: Qamar Munawer
Institution: Brandenburg University of Technology Cottbus-Senftenberg
Disclosure: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
-/

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.style.openClassical false

namespace RiemannBlueprint.PipelineStageL15YangMillsSO4AndWickMassShell

/-- 1. Exact Minkowski mass-shell hyperboloid invariance under Lorentz rapidity boost `φ`. -/
theorem ym_lorentz_boost_mass_shell_invariance {E p1 p2 p3 m Δ : ℝ} (φ : ℝ)
    (h_shell : E ^ 2 = m ^ 2 + p1 ^ 2 + p2 ^ 2 + p3 ^ 2)
    (hΔ0 : 0 ≤ Δ) (hΔm : Δ ≤ m) :
    let E' := E * Real.cosh φ + p1 * Real.sinh φ;
    let p1' := E * Real.sinh φ + p1 * Real.cosh φ;
    E' ^ 2 - p1' ^ 2 - p2 ^ 2 - p3 ^ 2 = m ^ 2 ∧
      Δ ^ 2 ≤ E' ^ 2 - p1' ^ 2 - p2 ^ 2 - p3 ^ 2 := by
  intro E' p1'
  have hhyp : Real.cosh φ ^ 2 - Real.sinh φ ^ 2 = 1 := Real.cosh_sq_sub_sinh_sq φ
  have hdiff : E' ^ 2 - p1' ^ 2 = E ^ 2 - p1 ^ 2 := by
    dsimp [E', p1']
    calc
      (E * Real.cosh φ + p1 * Real.sinh φ) ^ 2 - (E * Real.sinh φ + p1 * Real.cosh φ) ^ 2
          = (E ^ 2 - p1 ^ 2) * (Real.cosh φ ^ 2 - Real.sinh φ ^ 2) := by ring
      _ = (E ^ 2 - p1 ^ 2) * 1 := by rw [hhyp]
      _ = E ^ 2 - p1 ^ 2 := by ring
  have hinv : E' ^ 2 - p1' ^ 2 - p2 ^ 2 - p3 ^ 2 = m ^ 2 := by linarith
  refine ⟨hinv, ?_⟩
  rw [hinv]
  nlinarith

/-- 2. Euclidean Wick semigroup spectral-gap bound `exp(-tE * E) ≤ exp(-tE * Δ)` for `Δ ≤ E`. -/
theorem ym_euclidean_wick_decay_envelope {tE Δ E : ℝ}
    (ht : 0 ≤ tE) (hΔE : Δ ≤ E) :
    Real.exp (-(tE * E)) ≤ Real.exp (-(tE * Δ)) := by
  apply Real.exp_le_exp.mpr
  nlinarith

/-- 3. Symanzik `O(a^2)` rotational anisotropy contraction under lattice refinement `a / k`. -/
theorem ym_hypercubic_rotational_defect_contraction {C a k : ℝ}
    (hC : 0 < C) (ha : 0 < a) (hk : 1 < k) :
    C * (a / k) ^ 2 < C * a ^ 2 := by
  have hk2 : 1 < k ^ 2 := one_lt_pow₀ hk (by norm_num)
  have ha2 : 0 < a ^ 2 := sq_pos_of_pos ha
  have hdiv : (a / k) ^ 2 = a ^ 2 / k ^ 2 := div_pow a k 2
  rw [hdiv]
  have hlt : a ^ 2 / k ^ 2 < a ^ 2 := div_lt_self ha2 hk2
  exact mul_lt_mul_of_pos_left hlt hC

#print axioms ym_lorentz_boost_mass_shell_invariance
#print axioms ym_euclidean_wick_decay_envelope
#print axioms ym_hypercubic_rotational_defect_contraction

end RiemannBlueprint.PipelineStageL15YangMillsSO4AndWickMassShell
